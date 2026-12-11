import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'common.dart';

// Дәрі карточкасы: уақыт | белгіше | атауы | белгі батырмасы
class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onToggle; // "Қабылдадым" белгісі
  final VoidCallback onTap; // Толық ақпаратты ашу

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = medStyle(medicine.form);
    final overdue = isOverdue(medicine);
    final taken = medicine.takenToday;

    final statusText = taken ? 'ішілді' : (overdue ? 'кешікті' : 'күтуде');
    final statusColor = taken
        ? AppColors.success
        : (overdue ? AppColors.danger : AppColors.textMuted);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Уақыт бағаны
          SizedBox(
            width: 54,
            child: Column(
              children: [
                Text(
                  medicine.time,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: taken ? AppColors.textMuted : AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: AppColors.border,
          ),
          IconTile(
            icon: style.icon,
            color: style.color,
            background: style.background,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: taken ? AppColors.textMuted : AppColors.text,
                    decoration: taken ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${medicine.dosage} • ${medicine.form}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: taken ? 'Белгіні алып тастау' : 'Қабылдадым',
            child: CheckCircleButton(checked: taken, onTap: onToggle),
          ),
        ],
      ),
    );
  }
}
