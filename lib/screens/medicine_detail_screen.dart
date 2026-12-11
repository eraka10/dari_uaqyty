import 'package:flutter/material.dart';
import '../models/drug_info.dart';
import '../models/medicine.dart';
import '../services/drug_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// Дәрі туралы толық ақпарат (№5 практика: объектіні экранға беру)
// + REST API арқылы анықтама (№9 практика: FutureBuilder)
// Экран жабылғанда 'edit' немесе 'delete' әрекетін қайтарады
class MedicineDetailScreen extends StatefulWidget {
  final Medicine medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  final api = DrugApiService();
  Future<DrugInfo>? drugFuture;

  @override
  void initState() {
    super.initState();
    final latin = widget.medicine.latinName;
    if (latin.isNotEmpty) drugFuture = api.fetchDrugInfo(latin);
  }

  // Қайта сұрау ("Қайталау" батырмасы)
  void loadInfo() {
    final latin = widget.medicine.latinName;
    if (latin.isEmpty) return;
    setState(() => drugFuture = api.fetchDrugInfo(latin));
  }

  @override
  Widget build(BuildContext context) {
    final medicine = widget.medicine;
    final style = medStyle(medicine.form);

    return Scaffold(
      appBar: AppBar(title: const Text('Дәрі туралы')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Басты блок
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(style.icon, size: 44, color: style.color),
                ),
                const SizedBox(height: 16),
                Text(
                  medicine.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  medicine.latinName.isEmpty
                      ? '${medicine.dosage} • ${medicine.form}'
                      : '${medicine.latinName} • ${medicine.dosage}',
                  style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
                ),
                const SizedBox(height: 14),
                medicine.takenToday
                    ? const StatusPill(
                        text: 'Бүгін қабылданды',
                        icon: Icons.check_rounded,
                        color: AppColors.success,
                        background: Colors.white,
                      )
                    : const StatusPill(
                        text: 'Бүгін әлі қабылданбады',
                        icon: Icons.schedule_rounded,
                        color: AppColors.warning,
                        background: Colors.white,
                      ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.alarm_rounded,
                  label: 'Қабылдау уақыты',
                  value: 'Күн сайын, ${medicine.time}',
                ),
                const Divider(indent: 70),
                InfoRow(icon: Icons.scale_outlined, label: 'Мөлшері', value: medicine.dosage),
                const Divider(indent: 70),
                InfoRow(icon: Icons.category_outlined, label: 'Түрі', value: medicine.form),
                const Divider(indent: 70),
                InfoRow(
                  icon: Icons.notes_rounded,
                  label: 'Ескертпе',
                  value: medicine.note.isEmpty ? '—' : medicine.note,
                ),
              ],
            ),
          ),

          // REST API анықтамасы
          const SectionHeader(title: 'Анықтама (openFDA)'),
          buildDrugInfo(),

          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Өзгерту'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                  onPressed: () => Navigator.pop(context, 'delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Жою'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDrugInfo() {
    if (drugFuture == null) {
      return const _MessageCard(
        icon: Icons.info_outline_rounded,
        color: AppColors.primary,
        background: AppColors.primaryLight,
        text: 'Анықтама алу үшін дәріні өзгертіп, халықаралық атауын латынша енгізіңіз '
            '(мысалы: ibuprofen).',
      );
    }

    return FutureBuilder<DrugInfo>(
      future: drugFuture,
      builder: (context, snapshot) {
        // Жүктелу күйі
        if (snapshot.connectionState != ConnectionState.done) {
          return const AppCard(
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                SizedBox(width: 14),
                Text('Серверден анықтама жүктелуде...'),
              ],
            ),
          );
        }

        // Қате күйі (интернет жоқ, табылмады, сервер қатесі)
        if (snapshot.hasError) {
          return AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: AppColors.danger),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        snapshot.error.toString(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: loadInfo,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Қайталау'),
                ),
              ],
            ),
          );
        }

        // Сәтті жауап
        final info = snapshot.data!;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (info.brandName.isNotEmpty || info.genericName.isNotEmpty)
                Text(
                  [info.brandName, info.genericName].where((t) => t.isNotEmpty).join(' • '),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              if (info.manufacturer.isNotEmpty)
                Text(
                  'Өндіруші: ${info.manufacturer}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              _InfoBlock(title: 'Мақсаты', text: info.purpose),
              _InfoBlock(title: 'Қолдану көрсеткіштері', text: info.indications),
              _InfoBlock(title: 'Қолдану тәсілі', text: info.dosage),
              _InfoBlock(title: 'Сақтандырулар', text: info.warnings),
              const SizedBox(height: 12),
              const Text(
                'Дереккөз: api.fda.gov (ағылшынша). Ақпарат анықтама үшін ғана, '
                'дәрігер кеңесін алмастырмайды.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final String text;

  const _InfoBlock({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.text, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  const _MessageCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          IconTile(icon: icon, color: color, background: background, size: 40),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
