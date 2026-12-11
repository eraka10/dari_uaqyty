import 'package:flutter/material.dart';
import '../models/intake.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// Қабылдау тарихы: Firestore-дан күндер бойынша топтастырылған жазбалар
class HistoryScreen extends StatelessWidget {
  final FirestoreService db;

  const HistoryScreen({super.key, required this.db});

  // Жазбаларды күн бойынша топтау: {"2026-11-18": [...], ...}
  Map<String, List<Intake>> groupByDate(List<Intake> list) {
    final result = <String, List<Intake>>{};
    for (final item in list) {
      result.putIfAbsent(item.date, () => []).add(item);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Қабылдау тарихы')),
      body: StreamBuilder<List<Intake>>(
        stream: db.watchHistory(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Тарихты жүктеу қатесі',
              subtitle: 'Интернетті тексеріп, экранды қайта ашыңыз',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: 'Тарих әзірге бос',
              subtitle: 'Дәріні «Қабылдадым» деп белгілегенде\nосында жазба пайда болады',
            );
          }

          final groups = groupByDate(items);
          final weekAgo = DateTime.now().subtract(const Duration(days: 7));
          final lastWeek = items.where((i) => i.takenAt.isAfter(weekAgo)).length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Summary(
                      value: '${items.length}',
                      label: 'Барлық жазба',
                      icon: Icons.checklist_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Summary(
                      value: '$lastWeek',
                      label: 'Соңғы 7 күнде',
                      icon: Icons.date_range_rounded,
                    ),
                  ),
                ],
              ),
              for (final entry in groups.entries) ...[
                SectionHeader(
                  title: formatLongDate(DateTime.parse(entry.key)),
                  trailing: '${entry.value.length} дәрі',
                  top: 20,
                ),
                ...entry.value.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HistoryTile(item: item),
                    )),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _Summary({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text)),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Intake item;

  const _HistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final style = medStyle(item.form);
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconTile(icon: style.icon, color: style.color, background: style.background, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.medicineName,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                Text('${item.dosage} • ${item.form}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
          ),
          StatusPill(
            text: formatTime(item.takenAt),
            icon: Icons.check_rounded,
            color: AppColors.success,
            background: AppColors.successBg,
          ),
        ],
      ),
    );
  }
}
