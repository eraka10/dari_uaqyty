import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'common.dart';

// Кездесу күйіне сәйкес белгі
StatusPill appointmentPill(Appointment a) {
  if (a.isDone) {
    return const StatusPill(
      text: 'Өтті',
      color: AppColors.success,
      background: AppColors.successBg,
      icon: Icons.check_rounded,
    );
  }
  final text = daysLeftText(a.dateTime);
  if (text == 'Өтіп кетті') {
    return StatusPill(text: text, color: AppColors.textMuted, background: AppColors.greyBg);
  }
  if (text == 'Бүгін') {
    return StatusPill(text: text, color: AppColors.danger, background: AppColors.dangerBg);
  }
  if (text == 'Ертең') {
    return StatusPill(text: text, color: AppColors.warning, background: AppColors.warningBg);
  }
  return StatusPill(text: text, color: AppColors.primary, background: AppColors.primaryLight);
}

// Кездесу карточкасы
class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onToggle; // "Өтті" белгісі (міндетті емес)
  final VoidCallback onTap;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final past = a.isDone || a.dateTime.isBefore(DateTime.now());

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          DateBadge(date: a.dateTime, muted: past),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.doctor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: past ? AppColors.textMuted : AppColors.text,
                    decoration: a.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  a.specialty,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: past ? AppColors.textMuted : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      formatTime(a.dateTime),
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        a.clinic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              appointmentPill(a),
              if (onToggle != null) ...[
                const SizedBox(height: 10),
                CheckCircleButton(checked: a.isDone, onTap: onToggle!, size: 32),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
