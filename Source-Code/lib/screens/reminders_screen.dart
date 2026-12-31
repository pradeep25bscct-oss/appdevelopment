import 'package:material_ui/material_ui.dart';

import '../core/pregnancy_calculator.dart';
import '../models/antenatal_models.dart';
import '../providers/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    final reminders = controller.reminders;
    final activeCount = controller.activeRemindersCount;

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
                        'Reminders',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        '$activeCount active alerts keeping you on track',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  borderRadius: 16,
                  tint: AppColors.amber.withValues(alpha: 0.24),
                  borderColor: AppColors.amber.withValues(alpha: 0.55),
                  onTap: () => _showAddReminderSheet(context),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_alert_rounded, size: 17, color: AppColors.textPrimary),
                      SizedBox(width: 4),
                      Text(
                        'New',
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

          // Smart Sync Card
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 18,
              tint: AppColors.mint.withValues(alpha: 0.16),
              borderColor: AppColors.mint.withValues(alpha: 0.40),
              onTap: () async {
                final added = await controller.syncRemindersFromSchedule();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added > 0
                          ? 'Synced $added reminder${added == 1 ? '' : 's'} from your overdue & upcoming schedule.'
                          : 'All overdue and soon-due items already have reminders.',
                    ),
                  ),
                );
              },
              child: const Row(
                children: [
                  Icon(Icons.sync_rounded, color: AppColors.mint, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smart Sync from Schedule',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Auto-add alerts for overdue or soon-due visits & tests',
                          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.textPrimary),
                ],
              ),
            ),
          ),

          // Preview Pop-Up Alert Button
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  final msgs = reminders
                      .where((r) => !r.isDone)
                      .take(4)
                      .map((r) => '${r.title} (${r.timeLabel})')
                      .toList();
                  showReminderPopupDialog(
                    context,
                    title: 'AntenatalVault Reminder',
                    messages: msgs.isEmpty
                        ? ['All reminders are completed! Great job staying on track.']
                        : msgs,
                    onViewAlerts: () {},
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.amber,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Preview Reminder Pop-Up'),
              ),
            ),
          ),

          Expanded(
            child: reminders.isEmpty
                ? const Center(
                    child: GlassCard(
                      margin: EdgeInsets.all(24),
                      child: Text('No reminders yet. Tap New or Smart Sync above.'),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 110),
                    itemCount: reminders.length,
                    itemBuilder: (context, index) {
                      final r = reminders[index];
                      return _ReminderCard(reminder: r, controller: controller);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddReminderSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '09:00 AM');
    String category = 'Visit';
    DateTime pickedDate = DateTime.now().add(const Duration(days: 1));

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
                    Text('Create Reminder', style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Reminder title',
                        hintText: 'e.g., Book Glucose Test',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: bodyCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Short note (optional)',
                        hintText: 'e.g., Fast 8 hours before lab visit',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: const InputDecoration(labelText: 'Type'),
                            dropdownColor: const Color(0xFF3A4A60),
                            items: const ['Visit', 'Test', 'Medicine', 'Custom']
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setModalState(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: timeCtrl,
                            decoration: const InputDecoration(labelText: 'Time'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderRadius: 14,
                      onTap: () async {
                        final selected = await showDatePicker(
                          context: ctx,
                          initialDate: pickedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 320)),
                        );
                        if (selected != null) {
                          setModalState(() => pickedDate = selected);
                        }
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 17, color: AppColors.amber),
                          const SizedBox(width: 10),
                          Text(
                            'Date: ${PregnancyCalculator.formatDate(pickedDate)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) return;
                          controller.addReminder(
                            title: title,
                            body: bodyCtrl.text,
                            dueDate: pickedDate,
                            timeLabel: timeCtrl.text,
                            category: category,
                          );
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.notifications_active_rounded),
                        label: const Text('Save Reminder'),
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

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.controller,
  });

  final VaultReminder reminder;
  final VaultController controller;

  Color _accentForCategory(String category) {
    switch (category) {
      case 'Visit':
        return AppColors.rose;
      case 'Test':
        return AppColors.mint;
      case 'Medicine':
        return AppColors.amber;
      default:
        return AppColors.lavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentForCategory(reminder.category);
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      tint: reminder.isDone ? AppColors.glassFillSubtle : AppColors.glassFill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlassPill(label: reminder.category, color: accent),
              const SizedBox(width: 6),
              GlassPill(
                label: '${PregnancyCalculator.formatShortDate(reminder.dueDate)} · ${reminder.timeLabel}',
                color: AppColors.textSecondary,
              ),
              const Spacer(),
              Switch.adaptive(
                value: reminder.isEnabled,
                onChanged: (_) => controller.toggleReminderEnabled(reminder.id),
                activeTrackColor: accent.withValues(alpha: 0.65),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            reminder.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  decoration: reminder.isDone ? TextDecoration.lineThrough : null,
                ),
          ),
          const SizedBox(height: 3),
          Text(reminder.body, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => controller.toggleReminderDone(reminder.id),
                style: TextButton.styleFrom(
                  foregroundColor: reminder.isDone ? AppColors.amber : AppColors.mint,
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  reminder.isDone ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
                  size: 16,
                ),
                label: Text(reminder.isDone ? 'Undo' : 'Mark Done'),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => controller.deleteReminder(reminder.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                color: AppColors.textMuted,
                visualDensity: VisualDensity.compact,
                tooltip: 'Delete reminder',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
