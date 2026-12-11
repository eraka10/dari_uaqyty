import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// "Профиль" бөлімі: пайдаланушы, статистика, тарих, шығу
class ProfileTab extends StatelessWidget {
  final String email;
  final DateTime? createdAt;
  final int medicinesCount;
  final int appointmentsCount;
  final int takenToday;
  final VoidCallback onOpenHistory;
  final VoidCallback onResetPassword;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.email,
    required this.createdAt,
    required this.medicinesCount,
    required this.appointmentsCount,
    required this.takenToday,
    required this.onOpenHistory,
    required this.onResetPassword,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final letter = email.isEmpty ? '?' : email[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        // Пайдаланушы карточкасы
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Text(
                  letter,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      createdAt == null
                          ? 'Firebase аккаунты'
                          : 'Тіркелген күні: ${formatDate(createdAt!)}',
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _Stat(value: '$medicinesCount', label: 'Дәрі')),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '$takenToday', label: 'Бүгін ішілді')),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '$appointmentsCount', label: 'Кездесу')),
          ],
        ),
        const SectionHeader(title: 'Баптаулар'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              _MenuItem(
                icon: Icons.history_rounded,
                title: 'Қабылдау тарихы',
                onTap: onOpenHistory,
              ),
              const Divider(indent: 70),
              _MenuItem(
                icon: Icons.lock_reset_rounded,
                title: 'Құпиясөзді өзгерту',
                onTap: onResetPassword,
              ),
              const Divider(indent: 70),
              _MenuItem(
                icon: Icons.logout_rounded,
                title: 'Жүйеден шығу',
                onTap: onLogout,
                danger: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Dari Uaqyty • деректер Cloud Firestore-да сақталады',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.text)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool danger;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.primary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconTile(
              icon: icon,
              color: color,
              background: danger ? AppColors.dangerBg : AppColors.primarySoft,
              size: 40,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: danger ? AppColors.danger : AppColors.text,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
