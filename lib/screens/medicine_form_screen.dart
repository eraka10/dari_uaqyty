import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// Дәрі қосу / өзгерту формасы (№6 практика: Form, TextFormField, validator)
class MedicineFormScreen extends StatefulWidget {
  final Medicine? medicine; // null болса — жаңа дәрі, әйтпесе — өзгерту

  const MedicineFormScreen({super.key, this.medicine});

  @override
  State<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends State<MedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController latinController;
  late final TextEditingController dosageController;
  late final TextEditingController noteController;

  String selectedForm = 'Таблетка';
  TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);

  bool get isEdit => widget.medicine != null;

  @override
  void initState() {
    super.initState();
    final m = widget.medicine;
    nameController = TextEditingController(text: m?.name ?? '');
    latinController = TextEditingController(text: m?.latinName ?? '');
    dosageController = TextEditingController(text: m?.dosage ?? '');
    noteController = TextEditingController(text: m?.note ?? '');
    if (m != null) {
      selectedForm = m.form;
      selectedTime = stringToTime(m.time);
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(context: context, initialTime: selectedTime);
    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  void save() {
    if (!_formKey.currentState!.validate()) return; // Тексеру

    final old = widget.medicine;
    final result = Medicine(
      id: old?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      latinName: latinController.text.trim(),
      dosage: dosageController.text.trim(),
      form: selectedForm,
      time: timeToString(selectedTime),
      note: noteController.text.trim(),
      isTaken: old?.isTaken ?? false,
      takenDate: old?.takenDate ?? '',
    );
    Navigator.pop(context, result); // Нәтижені алдыңғы экранға қайтару
  }

  @override
  void dispose() {
    nameController.dispose();
    latinController.dispose();
    dosageController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Дәріні өзгерту' : 'Жаңа дәрі')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const FieldLabel('Дәрі атауы'),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Мысалы: Парацетамол',
                prefixIcon: Icon(Icons.medication_outlined),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Дәрі атауын енгізіңіз';
                if (text.length < 2) return 'Кемінде 2 таңба енгізіңіз';
                return null;
              },
            ),
            const SizedBox(height: 18),
            const FieldLabel('Халықаралық атауы (латынша, міндетті емес)'),
            TextFormField(
              controller: latinController,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'Мысалы: ibuprofen, paracetamol',
                prefixIcon: Icon(Icons.language_rounded),
                helperText: 'Осы атау бойынша интернеттен анықтама жүктеледі',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isNotEmpty && !isLatin(text)) return 'Тек латын әріптерін енгізіңіз';
                return null;
              },
            ),
            const SizedBox(height: 18),
            const FieldLabel('Мөлшері'),
            TextFormField(
              controller: dosageController,
              decoration: const InputDecoration(
                hintText: 'Мысалы: 1 таблетка, 5 мл',
                prefixIcon: Icon(Icons.scale_outlined),
              ),
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) return 'Мөлшерін енгізіңіз';
                return null;
              },
            ),
            const SizedBox(height: 22),
            const FieldLabel('Дәрі түрі'),
            PillSelector(
              options: medicineForms
                  .map((f) => PillOption(f, f, icon: medStyle(f).icon))
                  .toList(),
              selected: selectedForm,
              onSelected: (value) => setState(() => selectedForm = value),
            ),
            const SizedBox(height: 22),
            const FieldLabel('Қабылдау уақыты'),
            AppCard(
              onTap: pickTime,
              child: Row(
                children: [
                  const IconTile(
                    icon: Icons.alarm_rounded,
                    color: AppColors.primary,
                    background: AppColors.primaryLight,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timeToString(selectedTime),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const Text(
                          'Күн сайын • өзгерту үшін басыңыз',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const FieldLabel('Ескертпе (міндетті емес)'),
            TextFormField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Мысалы: тамақтан кейін ішу',
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Өзгерістерді сақтау' : 'Дәріні қосу'),
            ),
          ],
        ),
      ),
    );
  }
}
