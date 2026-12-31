import 'package:material_ui/material_ui.dart';

import '../core/pregnancy_calculator.dart';
import '../models/antenatal_models.dart';
import '../providers/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  String _categoryFilter = 'All';

  static const _categories = ['All', 'Blood', 'Scan', 'Urine', 'Screening', 'Due'];

  List<AntenatalTest> _filteredTests() {
    final all = widget.controller.tests;
    final cw = widget.controller.currentWeek;
    if (_categoryFilter == 'All') return all;
    if (_categoryFilter == 'Due') {
      return all
          .where((t) =>
              PregnancyCalculator.statusForDueWeek(
                isCompleted: t.isCompleted,
                dueWeek: t.weekDue,
                currentWeek: cw,
              ) ==
              ScheduleStatus.overdue)
          .toList();
    }
    return all.where((t) => t.category == _categoryFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tests = _filteredTests();
    final done = widget.controller.completedTestsCount;
    final total = widget.controller.tests.length;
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
                        'Test Checklist',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        '$done of $total lab tests & scans completed',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  borderRadius: 16,
                  tint: AppColors.mint.withValues(alpha: 0.22),
                  borderColor: AppColors.mint.withValues(alpha: 0.55),
                  onTap: _showAddTestSheet,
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
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = _categories[idx];
                return GlassFilterChip(
                  label: cat,
                  selected: _categoryFilter == cat,
                  badgeCount: cat == 'Due' ? widget.controller.overdueTestsCount : null,
                  onTap: () => setState(() => _categoryFilter = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: tests.isEmpty
                ? const Center(
                    child: GlassCard(
                      margin: EdgeInsets.all(24),
                      child: Text('No tests match this filter.'),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 110),
                    itemCount: tests.length,
                    itemBuilder: (context, index) {
                      final test = tests[index];
                      return _TestTile(
                        test: test,
                        controller: widget.controller,
                        onOpenDetails: () => _showTestDetails(test),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTestDetails(AntenatalTest test) async {
    final resultCtrl = TextEditingController(text: test.resultNote);
    final targetDate = PregnancyCalculator.dueDateForWeek(
      widget.controller.profile.lmpDate,
      test.weekDue,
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
                  GlassPill(label: test.category, color: AppColors.mint),
                  const SizedBox(width: 8),
                  GlassPill(label: 'Week ${test.weekDue}', color: AppColors.lavender),
                ],
              ),
              const SizedBox(height: 12),
              Text(test.title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Recommended around ${PregnancyCalculator.formatDate(targetDate)}',
                style: const TextStyle(color: AppColors.amber, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(test.description, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 14),
              TextField(
                controller: resultCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Result / lab note',
                  hintText: 'e.g., Hb 12.2 g/dL, Normal',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.controller.toggleTest(test.id);
                        Navigator.pop(ctx);
                      },
                      icon: Icon(
                        test.isCompleted
                            ? Icons.undo_rounded
                            : Icons.check_circle_outline_rounded,
                      ),
                      label: Text(test.isCompleted ? 'Mark Pending' : 'Mark Done'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        widget.controller.updateTestResult(test.id, resultCtrl.text);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Result'),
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

  Future<void> _showAddTestSheet() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final weekCtrl = TextEditingController(text: '${widget.controller.currentWeek}');
    String selectedCategory = 'Blood';
    bool isCritical = true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                    Text('Add Lab Test / Scan', style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Test name',
                        hintText: 'e.g., Vitamin D3 Level',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      dropdownColor: const Color(0xFF3A4A60),
                      items: const ['Blood', 'Scan', 'Urine', 'Screening']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedCategory = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: weekCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Due week (1–42)'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Purpose / notes (optional)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mark as essential'),
                      value: isCritical,
                      onChanged: (v) => setModalState(() => isCritical = v),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          final week = int.tryParse(weekCtrl.text.trim()) ??
                              widget.controller.currentWeek;
                          if (title.isEmpty) return;
                          widget.controller.addTest(
                            title: title,
                            category: selectedCategory,
                            weekDue: week,
                            description: descCtrl.text,
                            isCritical: isCritical,
                          );
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Save Test'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TestTile extends StatelessWidget {
  const _TestTile({
    required this.test,
    required this.controller,
    required this.onOpenDetails,
  });

  final AntenatalTest test;
  final VaultController controller;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final status = PregnancyCalculator.statusForDueWeek(
      isCompleted: test.isCompleted,
      dueWeek: test.weekDue,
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
          GestureDetector(
            onTap: () => controller.toggleTest(test.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(top: 2),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: test.isCompleted
                    ? AppColors.mint.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: test.isCompleted ? AppColors.mint : statusColor,
                  width: 1.8,
                ),
              ),
              child: test.isCompleted
                  ? const Icon(Icons.check_rounded, size: 17, color: AppColors.mint)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    GlassPill(label: test.category, color: AppColors.mint),
                    GlassPill(label: 'Wk ${test.weekDue}', color: AppColors.lavender),
                    GlassPill(
                      label: PregnancyCalculator.statusLabel(status),
                      color: statusColor,
                    ),
                    if (test.isCritical && !test.isCompleted)
                      const GlassPill(label: 'Essential', color: AppColors.rose),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  test.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: test.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
                const SizedBox(height: 3),
                Text(test.description, style: Theme.of(context).textTheme.bodySmall),
                if (test.resultNote.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Result: ${test.resultNote}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.mint,
                      fontWeight: FontWeight.w600,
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
