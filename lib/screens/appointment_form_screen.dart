import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// Дәрігерге жазылу формасы
class AppointmentFormScreen extends StatefulWidget {
  final Appointment? appointment; // null болса — жаңа кездесу

  const AppointmentFormScreen({super.key, this.appointment});

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController doctorController;
  late final TextEditingController clinicController;
  late final TextEditingController noteController;

  String selectedSpecialty = specialties.first;
  late DateTime selectedDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);

  bool get isEdit => widget.appointment != null;

  @override
  void initState() {
    super.initState();
    final a = widget.appointment;
    doctorController = TextEditingController(text: a?.doctor ?? '');
    clinicController = TextEditingController(text: a?.clinic ?? '');
    noteController = TextEditingController(text: a?.note ?? '');
    if (a != null) {
      selectedSpecialty = a.specialty;
      selectedDate = a.dateTime;
      selectedTime = TimeOfDay(hour: a.dateTime.hour, minute: a.dateTime.minute);
    } else {
      selectedDate = DateTime.now().add(const Duration(days: 1)); // Әдепкі: ертең
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 3),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(context: context, initialTime: selectedTime);
    if (time != null) setState(() => selectedTime = time);
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;

    final dateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    // Жаңа кездесу өткен уақытқа жазылмауы тиіс
    if (!isEdit && dateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Кездесу уақыты өткен уақыт бола алмайды')),
      );
      return;
    }

    final old = widget.appointment;
    final result = Appointment(
      id: old?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      doctor: doctorController.text.trim(),
      specialty: selectedSpecialty,
      clinic: clinicController.text.trim(),
      dateTime: dateTime,
      note: noteController.text.trim(),
      isDone: old?.isDone ?? false,
    );
    Navigator.pop(context, result);
  }

  @override
  void dispose() {
    doctorController.dispose();
    clinicController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Widget _pickerTile({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconTile(
            icon: icon,
            color: AppColors.primary,
            background: AppColors.primaryLight,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Кездесуді өзгерту' : 'Дәрігерге жазылу')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const FieldLabel('Дәрігердің аты-жөні'),
            TextFormField(
              controller: doctorController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Мысалы: Ахметова Г.С.',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Дәрігердің атын енгізіңіз';
                if (text.length < 3) return 'Кемінде 3 таңба енгізіңіз';
                return null;
              },
            ),
            const SizedBox(height: 18),
            const FieldLabel('Мамандығы'),
            DropdownButtonFormField<String>(
              initialValue: selectedSpecialty,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.medical_services_outlined),
              ),
              items: specialties.map((s) {
                return DropdownMenuItem(value: s, child: Text(s));
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedSpecialty = value);
              },
              validator: (value) => value == null ? 'Мамандықты таңдаңыз' : null,
            ),
            const SizedBox(height: 18),
            const FieldLabel('Емхана / кабинет'),
            TextFormField(
              controller: clinicController,
              decoration: const InputDecoration(
                hintText: 'Мысалы: №3 емхана, 214 кабинет',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) return 'Емхананы енгізіңіз';
                return null;
              },
            ),
            const SizedBox(height: 22),
            const FieldLabel('Күні мен уақыты'),
            Row(
              children: [
                Expanded(
                  child: _pickerTile(
                    icon: Icons.calendar_month_rounded,
                    label: 'Күні',
                    value: formatDate(selectedDate),
                    onTap: pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _pickerTile(
                    icon: Icons.schedule_rounded,
                    label: 'Уақыты',
                    value: timeToString(selectedTime),
                    onTap: pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const FieldLabel('Ескертпе (міндетті емес)'),
            TextFormField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Мысалы: анализ нәтижесін ала бару',
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Өзгерістерді сақтау' : 'Жазылу'),
            ),
          ],
        ),
      ),
    );
  }
}
