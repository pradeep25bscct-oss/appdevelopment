import 'package:material_ui/material_ui.dart';

import '../core/pregnancy_calculator.dart';
import '../providers/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/baby_growth_widget.dart';
import '../widgets/cute_cat.dart';
import '../widgets/glass_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final VaultController controller;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final milestone = controller.milestone;
    final nextVisit = controller.nextVisit;
    final nextTest = controller.nextTest;
    final overdue = controller.totalOverdueCount;
    final rawName = controller.profile.motherName.trim();
    final firstName = rawName.isEmpty ? 'Mama' : rawName.split(' ').first;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
        children: [
          // Top greeting header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AntenatalVault',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.rose,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hello, $firstName',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              GlassUserButton(
                name: controller.profile.motherName,
                onTap: () => onNavigate(4),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Hero Glass Baby Growth & Pregnancy Progress Card
          GlassReveal(
            delayMs: 30,
            child: GlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 26,
              tint: const Color(0x32FFFFFF),
              child: Row(
                children: [
                  // Growing baby illustration on the LEFT of the bar
                  BabyGrowthIllustration(
                    week: controller.currentWeek,
                    size: 112,
                    babyCount: controller.profile.babyCount,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            GlassPill(
                              label: 'Week ${controller.currentWeek} · +${controller.extraDays}d',
                              color: AppColors.rose,
                            ),
                            GlassPill(
                              label: PregnancyCalculator.trimesterLabel(
                                controller.trimester,
                              ),
                              color: AppColors.mint,
                            ),
                            if (controller.profile.babyCount != 'Single')
                              GlassPill(
                                label: controller.profile.babyCount,
                                color: AppColors.lavender,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.profile.babyNickname.trim().isEmpty
                              ? 'Your Little One'
                              : controller.profile.babyNickname.trim(),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${controller.daysRemaining} days left · EDD ${PregnancyCalculator.formatShortDate(controller.dueDate)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Size of a ${milestone.sizeLabel} · ${milestone.lengthCm}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.amber,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: controller.progress,
                            minHeight: 5.5,
                            backgroundColor: Colors.white.withValues(alpha: 0.16),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.rose,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Interactive cute kitten encouragement pop-up banner
          GlassReveal(
            delayMs: 70,
            child: CatComfortBanner(motherFirstName: firstName),
          ),
          const SizedBox(height: 14),

          // Overdue warning banner if mother has missed any visit/test
          if (overdue > 0) ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              borderRadius: 18,
              tint: AppColors.coral.withValues(alpha: 0.22),
              borderColor: AppColors.coral.withValues(alpha: 0.55),
              onTap: () => onNavigate(3),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withValues(alpha: 0.28),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.event_busy_rounded,
                      color: AppColors.textPrimary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$overdue checkup/test ${overdue == 1 ? 'item needs' : 'items need'} attention',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 4-tile Stats Grid
          Row(
            children: [
              Expanded(
                child: _StatGlassTile(
                  label: 'Visits Done',
                  value:
                      '${controller.completedVisitsCount}/${controller.visits.length}',
                  icon: Icons.calendar_today_rounded,
                  accent: AppColors.rose,
                  onTap: () => onNavigate(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatGlassTile(
                  label: 'Tests Done',
                  value:
                      '${controller.completedTestsCount}/${controller.tests.length}',
                  icon: Icons.biotech_rounded,
                  accent: AppColors.mint,
                  onTap: () => onNavigate(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatGlassTile(
                  label: 'Active Alerts',
                  value: '${controller.activeRemindersCount}',
                  icon: Icons.notifications_active_rounded,
                  accent: AppColors.amber,
                  onTap: () => onNavigate(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatGlassTile(
                  label: 'Kicks Today',
                  value: '${controller.todayKicks}/10',
                  icon: Icons.favorite_rounded,
                  accent: AppColors.lavender,
                  onTap: () => onNavigate(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Next Antenatal Visit
          GlassSectionHeader(
            title: 'Next Antenatal Visit',
            actionLabel: 'See schedule',
            onAction: () => onNavigate(1),
          ),
          const SizedBox(height: 8),
          if (nextVisit != null)
            _NextItemCard(
              title: nextVisit.title,
              subtitle: nextVisit.subtitle,
              weekDue: nextVisit.weekDue,
              lmp: controller.profile.lmpDate,
              currentWeek: controller.currentWeek,
              icon: Icons.medical_services_outlined,
              accent: AppColors.rose,
              onTap: () => onNavigate(1),
            )
          else
            const GlassCard(
              child: Text('All scheduled visits are completed! Great job.'),
            ),
          const SizedBox(height: 18),

          // Next Lab Test / Scan
          GlassSectionHeader(
            title: 'Next Essential Test',
            actionLabel: 'Open checklist',
            onAction: () => onNavigate(2),
          ),
          const SizedBox(height: 8),
          if (nextTest != null)
            _NextItemCard(
              title: nextTest.title,
              subtitle: nextTest.description,
              weekDue: nextTest.weekDue,
              lmp: controller.profile.lmpDate,
              currentWeek: controller.currentWeek,
              icon: Icons.science_outlined,
              accent: AppColors.mint,
              onTap: () => onNavigate(2),
            )
          else
            const GlassCard(
              child: Text('All antenatal tests are marked complete!'),
            ),
          const SizedBox(height: 18),

          // Weekly Care Tip
          const GlassSectionHeader(title: 'This Week’s Care Tip'),
          const SizedBox(height: 8),
          GlassCard(
            tint: AppColors.lavender.withValues(alpha: 0.16),
            borderColor: AppColors.lavender.withValues(alpha: 0.40),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Week ${controller.currentWeek} Focus',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        milestone.tip,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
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

class _StatGlassTile extends StatelessWidget {
  const _StatGlassTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextItemCard extends StatelessWidget {
  const _NextItemCard({
    required this.title,
    required this.subtitle,
    required this.weekDue,
    required this.lmp,
    required this.currentWeek,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final int weekDue;
  final DateTime lmp;
  final int currentWeek;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final targetDate = PregnancyCalculator.dueDateForWeek(lmp, weekDue);
    final status = PregnancyCalculator.statusForDueWeek(
      isCompleted: false,
      dueWeek: weekDue,
      currentWeek: currentWeek,
    );
    final statusColor = status == ScheduleStatus.overdue
        ? AppColors.coral
        : status == ScheduleStatus.dueNow
            ? AppColors.amber
            : AppColors.mint;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GlassPill(
                      label: 'Week $weekDue',
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    GlassPill(
                      label: PregnancyCalculator.statusLabel(status),
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '${PregnancyCalculator.formatDate(targetDate)} · ${PregnancyCalculator.daysAwayLabel(targetDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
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
