import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/appointment_card.dart';
import '../widgets/common.dart';

// Кездесу туралы толық ақпарат. 'edit' немесе 'delete' қайтарады
class AppointmentDetailScreen extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetailScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final a = appointment;

    return Scaffold(
      appBar: AppBar(title: const Text('Кездесу туралы')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Басты блок
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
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
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    size: 44,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  a.doctor,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  a.specialty,
                  style: const TextStyle(fontSize: 15, color: Colors.white70),
                ),
                const SizedBox(height: 14),
                appointmentPill(a),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.calendar_month_rounded,
                  label: 'Күні',
                  value: '${formatLongDate(a.dateTime)}, ${a.dateTime.year}',
                ),
                const Divider(indent: 70),
                InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Уақыты',
                  value: formatTime(a.dateTime),
                ),
                const Divider(indent: 70),
                InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Емхана / кабинет',
                  value: a.clinic,
                ),
                const Divider(indent: 70),
                InfoRow(
                  icon: Icons.notes_rounded,
                  label: 'Ескертпе',
                  value: a.note.isEmpty ? '—' : a.note,
                ),
              ],
            ),
          ),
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
}
