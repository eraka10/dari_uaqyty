import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/medicine.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/appointment_card.dart';
import '../widgets/common.dart';
import '../widgets/medicine_card.dart';

// "Бүгін" бөлімі: күндік прогресс, келесі дәрі, жақын кездесу, кесте
class TodayTab extends StatelessWidget {
  final List<Medicine> medicines;
  final List<Appointment> appointments;
  final void Function(Medicine) onToggle;
  final void Function(Medicine) onOpenMedicine;
  final void Function(Appointment) onOpenAppointment;
  final VoidCallback onOpenHistory;

  const TodayTab({
    super.key,
    required this.medicines,
    required this.appointments,
    required this.onToggle,
    required this.onOpenMedicine,
    required this.onOpenAppointment,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = sortByTime(medicines);
    final taken = takenCount(medicines);
    final total = medicines.length;
    final left = total - taken;
    final progress = total == 0 ? 0.0 : taken / total;
    final next = nextMedicine(medicines);
    final upcoming = upcomingAppointments(appointments);
    final nearest = upcoming.isEmpty ? null : upcoming.first;
    final overdue = overdueMedicines(medicines); // Ескертулер
    final soon = soonAppointments(appointments);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Сәлемдесу
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Сәлеметсіз бе! 👋',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatLongDate(DateTime.now()),
                      style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const IconTile(
                icon: Icons.health_and_safety_rounded,
                color: Colors.white,
                background: AppColors.primary,
                size: 50,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Прогресс карточкасы
          _ProgressHero(taken: taken, total: total, left: left, progress: progress),
          const SizedBox(height: 12),

          // Статистика
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.check_circle_rounded,
                  value: '$taken',
                  label: 'Қабылданды',
                  color: AppColors.success,
                  background: AppColors.successBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.hourglass_bottom_rounded,
                  value: '$left',
                  label: 'Қалды',
                  color: AppColors.warning,
                  background: AppColors.warningBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.event_rounded,
                  value: '${upcoming.length}',
                  label: 'Кездесу',
                  color: AppColors.primary,
                  background: AppColors.primaryLight,
                ),
              ),
            ],
          ),

          // Ескертулер: кешіккен дәрілер және жақын кездесулер
          if (overdue.isNotEmpty || soon.isNotEmpty) ...[
            const SectionHeader(title: 'Ескертулер'),
            ...overdue.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AlertCard(
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  background: AppColors.dangerBg,
                  title: '${m.name} — уақыты өтті (${m.time})',
                  subtitle: 'Дәріні қабылдап, белгілеп қойыңыз',
                  onTap: () => onToggle(m),
                  actionIcon: Icons.check_rounded,
                ),
              ),
            ),
            ...soon.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AlertCard(
                  icon: Icons.notifications_active_rounded,
                  color: AppColors.warning,
                  background: AppColors.warningBg,
                  title: '${daysLeftText(a.dateTime)} ${formatTime(a.dateTime)} — ${a.specialty}',
                  subtitle: '${a.doctor} • ${a.clinic}',
                  onTap: () => onOpenAppointment(a),
                  actionIcon: Icons.chevron_right_rounded,
                ),
              ),
            ),
          ],

          // Келесі дәрі
          const SectionHeader(title: 'Келесі дәрі'),
          if (next == null)
            _InfoCard(
              icon: total == 0 ? Icons.add_circle_outline_rounded : Icons.celebration_rounded,
              color: total == 0 ? AppColors.primary : AppColors.success,
              background: total == 0 ? AppColors.primaryLight : AppColors.successBg,
              text: total == 0
                  ? 'Дәрі әлі қосылмаған. «Дәрілер» бөлімінде қосыңыз'
                  : 'Бүгінгі дәрілердің бәрі қабылданды!',
            )
          else
            _NextMedicineCard(
              medicine: next,
              onToggle: () => onToggle(next),
              onTap: () => onOpenMedicine(next),
            ),

          // Жақын кездесу
          const SectionHeader(title: 'Жақын кездесу'),
          if (nearest == null)
            const _InfoCard(
              icon: Icons.event_available_rounded,
              color: AppColors.primary,
              background: AppColors.primaryLight,
              text: 'Жоспарланған кездесу жоқ',
            )
          else
            AppointmentCard(
              appointment: nearest,
              onTap: () => onOpenAppointment(nearest),
            ),

          // Күндік кесте
          SectionHeader(title: 'Бүгінгі кесте', trailing: '$total дәрі'),
          if (sorted.isEmpty)
            const _InfoCard(
              icon: Icons.medication_outlined,
              color: AppColors.textMuted,
              background: AppColors.greyBg,
              text: 'Кесте бос',
            )
          else
            ...sorted.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MedicineCard(
                  medicine: m,
                  onToggle: () => onToggle(m),
                  onTap: () => onOpenMedicine(m),
                ),
              ),
            ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: onOpenHistory,
            icon: const Icon(Icons.history_rounded),
            label: const Text('Қабылдау тарихы'),
          ),
        ],
      ),
    );
  }
}

// Ескерту карточкасы
class _AlertCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData actionIcon;

  const _AlertCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: AppColors.text),
                    ),
                  ],
                ),
              ),
              Icon(actionIcon, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

// Градиентті прогресс карточкасы
class _ProgressHero extends StatelessWidget {
  final int taken;
  final int total;
  final int left;
  final double progress;

  const _ProgressHero({
    required this.taken,
    required this.total,
    required this.left,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final message = total == 0
        ? 'Дәрілерді қосып, кесте құрыңыз'
        : left == 0
            ? 'Барлығы қабылданды! Керемет 🎉'
            : 'Тағы $left дәрі қалды';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(color: Color(0x400F766E), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Бүгінгі прогресс',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$taken / $total',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 90,
            height: 90,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  backgroundColor: const Color(0x33FFFFFF),
                  color: Colors.white,
                ),
                Center(
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Шағын статистика тақтасы
class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, color: color, background: background, size: 36),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// Келесі дәрі: үлкен карточка + "Қабылдадым" батырмасы
class _NextMedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _NextMedicineCard({
    required this.medicine,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = medStyle(medicine.form);
    final overdue = isOverdue(medicine);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: style.icon, color: style.color, background: style.background, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${medicine.dosage} • ${medicine.form}',
                      style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              StatusPill(
                text: medicine.time,
                icon: Icons.schedule_rounded,
                color: overdue ? AppColors.danger : AppColors.primary,
                background: overdue ? AppColors.dangerBg : AppColors.primaryLight,
              ),
            ],
          ),
          if (medicine.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.greyBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                medicine.note,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onToggle,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Қабылдадым'),
          ),
        ],
      ),
    );
  }
}

// Қарапайым ақпарат карточкасы
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  const _InfoCard({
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
          IconTile(icon: icon, color: color, background: background, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
