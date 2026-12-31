import 'package:material_ui/material_ui.dart';

import '../core/pregnancy_calculator.dart';
import '../models/antenatal_models.dart';
import '../providers/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  // 0 = All, 1 = T1, 2 = T2, 3 = T3, 4 = Missed
  int _filter = 0;

  List<AntenatalVisit> _filteredVisits() {
    final all = widget.controller.visits;
    final cw = widget.controller.currentWeek;
    if (_filter == 0) return all;
    if (_filter == 4) {
      return all
          .where((v) =>
              PregnancyCalculator.statusForDueWeek(
                isCompleted: v.isCompleted,
                dueWeek: v.weekDue,
                currentWeek: cw,
              ) ==
              ScheduleStatus.overdue)
          .toList();
    }
    return all.where((v) => v.trimester == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visits = _filteredVisits();
    final done = widget.controller.completedVisitsCount;
    final total = widget.controller.visits.length;
    final ratio = total == 0 ? 0.0 : done / total;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Visit Schedule',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        '$done of $total antenatal visits completed',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  borderRadius: 16,
                  tint: AppColors.rose.withValues(alpha: 0.25),
                  borderColor: AppColors.rose.withValues(alpha: 0.55),
                  onTap: _showAddVisitSheet,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 18, color: AppColors.textPrimary),
                      SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 7,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.rose),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filter chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                GlassFilterChip(
                  label: 'All',
                  selected: _filter == 0,
                  onTap: () => setState(() => _filter = 0),
                ),
                const SizedBox(width: 8),
                GlassFilterChip(
                  label: '1st Tri',
                  selected: _filter == 1,
                  onTap: () => setState(() => _filter = 1),
                ),
                const SizedBox(width: 8),
                GlassFilterChip(
                  label: '2nd Tri',
                  selected: _filter == 2,
                  onTap: () => setState(() => _filter = 2),
                ),
                const SizedBox(width: 8),
                GlassFilterChip(
                  label: '3rd Tri',
                  selected: _filter == 3,
                  onTap: () => setState(() => _filter = 3),
                ),
                const SizedBox(width: 8),
                GlassFilterChip(
                  label: 'Missed',
                  selected: _filter == 4,
                  badgeCount: widget.controller.overdueVisitsCount,
                  onTap: () => setState(() => _filter = 4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: visits.isEmpty
                ? const Center(
                    child: GlassCard(
                      margin: EdgeInsets.all(24),
                      child: Text('No visits match this filter.'),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 110),
                    itemCount: visits.length,
                    itemBuilder: (context, index) {
                      final visit = visits[index];
                      return _VisitTile(
                        visit: visit,
                        controller: widget.controller,
                        onOpenDetails: () => _showVisitDetails(visit),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showVisitDetails(AntenatalVisit visit) async {
    final notesCtrl = TextEditingController(text: visit.notes);
    final dueDate = PregnancyCalculator.dueDateForWeek(
      widget.controller.profile.lmpDate,
      visit.weekDue,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlassPill(
                    label: 'Week ${visit.weekDue}',
                    color: AppColors.rose,
                  ),
                  const SizedBox(width: 8),
                  GlassPill(
                    label: PregnancyCalculator.trimesterLabel(visit.trimester),
                    color: AppColors.mint,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(visit.title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Target Date: ${PregnancyCalculator.formatDate(dueDate)}',
                style: const TextStyle(color: AppColors.amber, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(visit.purpose, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 16),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Doctor notes / BP / prescriptions',
                  hintText: 'Add notes after your visit...',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.controller.toggleVisit(visit.id);
                        Navigator.pop(ctx);
                      },
                      icon: Icon(
                        visit.isCompleted
                            ? Icons.undo_rounded
                            : Icons.check_circle_outline_rounded,
                      ),
                      label: Text(
                        visit.isCompleted ? 'Mark Pending' : 'Mark Done',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        widget.controller.updateVisitNotes(visit.id, notesCtrl.text);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Notes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddVisitSheet() async {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    final weekCtrl = TextEditingController(text: '${widget.controller.currentWeek}');
    final purposeCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add Custom Visit', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Visit title',
                    hintText: 'e.g., Nutrition Consultation',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subtitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Short summary',
                    hintText: 'e.g., Diet & iron review',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: weekCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target pregnancy week (1–42)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: purposeCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes / purpose (optional)',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final week = int.tryParse(weekCtrl.text.trim()) ??
                          widget.controller.currentWeek;
                      if (title.isEmpty) return;
                      widget.controller.addVisit(
                        title: title,
                        subtitle: subtitleCtrl.text,
                        weekDue: week,
                        purpose: purposeCtrl.text,
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Save Visit'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.visit,
    required this.controller,
    required this.onOpenDetails,
  });

  final AntenatalVisit visit;
  final VaultController controller;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final targetDate = PregnancyCalculator.dueDateForWeek(
      controller.profile.lmpDate,
      visit.weekDue,
    );
    final status = PregnancyCalculator.statusForDueWeek(
      isCompleted: visit.isCompleted,
      dueWeek: visit.weekDue,
      currentWeek: controller.currentWeek,
    );
    final statusColor = status == ScheduleStatus.completed
        ? AppColors.mint
        : status == ScheduleStatus.overdue
            ? AppColors.coral
            : status == ScheduleStatus.dueNow
                ? AppColors.amber
                : AppColors.lavender;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      borderColor: status == ScheduleStatus.overdue
          ? AppColors.coral.withValues(alpha: 0.55)
          : AppColors.glassBorderSoft,
      onTap: onOpenDetails,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle check circle
          GestureDetector(
            onTap: () => controller.toggleVisit(visit.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(top: 2),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: visit.isCompleted
                    ? AppColors.mint.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: visit.isCompleted ? AppColors.mint : statusColor,
                  width: 1.8,
                ),
              ),
              child: visit.isCompleted
                  ? const Icon(Icons.check_rounded, size: 17, color: AppColors.mint)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GlassPill(
                      label: 'Wk ${visit.weekDue}',
                      color: AppColors.rose,
                    ),
                    const SizedBox(width: 6),
                    GlassPill(
                      label: PregnancyCalculator.statusLabel(status),
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  visit.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: visit.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  visit.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${PregnancyCalculator.formatDate(targetDate)} · ${PregnancyCalculator.daysAwayLabel(targetDate)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (visit.notes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Note: ${visit.notes}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.mint,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
