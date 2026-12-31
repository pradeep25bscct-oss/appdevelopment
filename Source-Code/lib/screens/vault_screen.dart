import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/default_antenatal_data.dart';
import '../core/pregnancy_calculator.dart';
import '../providers/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class VaultScreen extends StatelessWidget {
  const VaultScreen({
    super.key,
    required this.controller,
    this.userEmail,
    this.onSignOut,
    this.onDeleteAccount,
  });

  final VaultController controller;
  final String? userEmail;
  final VoidCallback? onSignOut;
  final VoidCallback? onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
        children: [
          Text(
            'Health Vault',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            'Week calculator, kick counter, vitals & safety guide',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          // 1. Pregnancy Week Calculator Card
          const GlassSectionHeader(title: 'Pregnancy Week Calculator'),
          const SizedBox(height: 8),
          GlassCard(
            tint: AppColors.rose.withValues(alpha: 0.16),
            borderColor: AppColors.rose.withValues(alpha: 0.40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Last Menstrual Period (LMP)',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            PregnancyCalculator.formatDate(profile.lmpDate),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _pickLmpDate(context),
                      icon: const Icon(Icons.edit_calendar_rounded, size: 17),
                      label: const Text('Change'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _MiniMetric(
                        label: 'Current Age',
                        value: 'Wk ${controller.currentWeek} + ${controller.extraDays}d',
                        color: AppColors.rose,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniMetric(
                        label: 'Due Date (EDD)',
                        value: PregnancyCalculator.formatShortDate(controller.dueDate),
                        color: AppColors.mint,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniMetric(
                        label: 'Trimester',
                        value: '${controller.trimester}',
                        color: AppColors.amber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _pickKnownEdd(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.mint,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.calculate_outlined, size: 16),
                  label: const Text('Know your Due Date instead? Calculate from EDD'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Daily Baby Kick Counter
          const GlassSectionHeader(title: 'Daily Baby Kick Counter'),
          const SizedBox(height: 8),
          GlassCard(
            tint: AppColors.lavender.withValues(alpha: 0.16),
            borderColor: AppColors.lavender.withValues(alpha: 0.42),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${controller.todayKicks} / 10 kicks today',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.todayKicks >= 10
                            ? 'Goal reached! Baby is active and healthy.'
                            : 'Tap + every time you feel a gentle movement.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: controller.resetKicks,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textMuted,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Reset today'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: controller.incrementKick,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.rose, AppColors.lavender],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.rose.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 32,
                      color: Color(0xFF281E30),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. Daily Medicine & Supplement Tracker
          GlassSectionHeader(
            title: 'Daily Supplements (${controller.takenSupplementsCount}/${controller.supplements.length})',
            actionLabel: '+ Add',
            onAction: () => _showAddSupplementSheet(context),
          ),
          const SizedBox(height: 8),
          if (controller.supplements.isEmpty)
            const GlassCard(child: Text('No supplements added yet.'))
          else
            ...controller.supplements.map(
              (item) => GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                borderRadius: 18,
                tint: item.takenToday
                    ? AppColors.mint.withValues(alpha: 0.16)
                    : AppColors.glassFill,
                onTap: () => controller.toggleSupplement(item.id),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.takenToday
                            ? AppColors.mint.withValues(alpha: 0.30)
                            : Colors.white.withValues(alpha: 0.08),
                        border: Border.all(
                          color: item.takenToday ? AppColors.mint : AppColors.amber,
                          width: 1.6,
                        ),
                      ),
                      child: item.takenToday
                          ? const Icon(Icons.check_rounded, size: 15, color: AppColors.mint)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                              decoration: item.takenToday
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            item.dosage,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    GlassPill(label: item.timeSlot, color: AppColors.amber),
                    IconButton(
                      onPressed: () => controller.deleteSupplement(item.id),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      color: AppColors.textMuted,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove supplement',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 4. Hospital Bag Checklist
          GlassSectionHeader(
            title: 'Hospital Bag (${controller.packedBagItemsCount}/${controller.bagItems.length})',
            actionLabel: '+ Add',
            onAction: () => _showAddBagItemSheet(context),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: controller.bagItems.isEmpty
                  ? 0
                  : controller.packedBagItemsCount / controller.bagItems.length,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lavender),
            ),
          ),
          const SizedBox(height: 10),
          if (controller.bagItems.isEmpty)
            const GlassCard(child: Text('No hospital bag items yet.'))
          else
            ...controller.bagItems.map(
              (bag) => GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                borderRadius: 16,
                tint: bag.isPacked
                    ? AppColors.lavender.withValues(alpha: 0.16)
                    : AppColors.glassFill,
                onTap: () => controller.toggleBagItem(bag.id),
                child: Row(
                  children: [
                    Icon(
                      bag.isPacked
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 21,
                      color: bag.isPacked ? AppColors.mint : AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bag.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          decoration: bag.isPacked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    GlassPill(
                      label: bag.category,
                      color: bag.category == 'Documents'
                          ? AppColors.amber
                          : bag.category == 'Baby'
                              ? AppColors.mint
                              : AppColors.rose,
                    ),
                    IconButton(
                      onPressed: () => controller.deleteBagItem(bag.id),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      color: AppColors.textMuted,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove item',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 5. Vitals Log (Weight & Blood Pressure)
          GlassSectionHeader(
            title: 'Vitals Log (Weight & BP)',
            actionLabel: '+ Log',
            onAction: () => _showAddVitalSheet(context),
          ),
          const SizedBox(height: 8),
          if (controller.vitals.isEmpty)
            const GlassCard(child: Text('No vitals logged yet.'))
          else
            ...controller.vitals.take(4).map(
                  (log) => GlassCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    borderRadius: 18,
                    child: Row(
                      children: [
                        GlassPill(label: 'Wk ${log.weekNumber}', color: AppColors.mint),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${log.weightKg.toStringAsFixed(1)} kg  ·  BP ${log.systolicBp}/${log.diastolicBp}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                '${PregnancyCalculator.formatDate(log.date)}${log.note.isNotEmpty ? ' · ${log.note}' : ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 18),

          // 4. Mother & Doctor Profile Card
          GlassSectionHeader(
            title: 'Care Team & Profile',
            actionLabel: 'Edit',
            onAction: () => _showEditProfileSheet(context),
          ),
          const SizedBox(height: 8),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  Icons.person_outline_rounded,
                  'Mother',
                  profile.motherName.isEmpty ? 'Tap Edit to add' : profile.motherName,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.child_care_rounded,
                  'Baby',
                  profile.babyNickname.isEmpty
                      ? '${profile.babyCount} (Tap Edit to name)'
                      : '${profile.babyNickname} · ${profile.babyCount}',
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.phone_outlined,
                  'Mother Phone',
                  profile.motherPhone.isEmpty ? 'Tap Edit to add' : profile.motherPhone,
                ),
                const SizedBox(height: 8),
                _InfoRow(Icons.bloodtype_outlined, 'Blood Group', profile.bloodGroup),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.family_restroom_rounded,
                  'Husband',
                  profile.husbandName.isEmpty ? 'Tap Edit to add' : profile.husbandName,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.call_outlined,
                  'Husband Phone',
                  profile.husbandPhone.isEmpty ? 'Tap Edit to add' : profile.husbandPhone,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.local_hospital_outlined,
                  'Doctor',
                  profile.doctorName.isEmpty ? 'Tap Edit to add' : profile.doctorName,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.apartment_rounded,
                  'Clinic',
                  profile.clinicName.isEmpty ? 'Tap Edit to add' : profile.clinicName,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  Icons.phone_in_talk_outlined,
                  'Emergency',
                  profile.emergencyContact.isEmpty
                      ? 'Tap Edit to add'
                      : profile.emergencyContact,
                ),
                if (userEmail != null && userEmail!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _InfoRow(Icons.mail_outline_rounded, 'Account', userEmail!),
                ] else if (profile.accountEmail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _InfoRow(Icons.mail_outline_rounded, 'Account', profile.accountEmail),
                ],
                if (onSignOut != null || onDeleteAccount != null) ...[
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.glassBorderSoft, height: 1),
                  const SizedBox(height: 14),
                  if (onSignOut != null)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Log out?'),
                              content: const Text(
                                'You can sign back in anytime to continue tracking your visits and tests.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Log Out'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) onSignOut!();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.glassBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Log Out'),
                      ),
                    ),
                  if (onDeleteAccount != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete account & all data?'),
                              content: const Text(
                                'Congratulations on your baby! If you are ready to close this vault, this will permanently delete your profile, visits, tests, reminders, vitals, supplements, hospital bag, and kick logs from this device and Supabase.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Keep Data'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.coral,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete Everything'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) onDeleteAccount!();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.coral,
                          side: BorderSide(
                            color: AppColors.coral.withValues(alpha: 0.65),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.delete_forever_outlined, size: 19),
                        label: const Text('Delete Account & Data'),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 6. Appointment Summary Export
          const GlassSectionHeader(title: 'Doctor Visit Summary'),
          const SizedBox(height: 8),
          GlassCard(
            tint: AppColors.mint.withValues(alpha: 0.16),
            borderColor: AppColors.mint.withValues(alpha: 0.42),
            onTap: () => _showSummaryExportSheet(context),
            child: const Row(
              children: [
                Icon(Icons.description_outlined, color: AppColors.mint, size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export Appointment Notes',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Copy week, visits, test results, vitals & medicines for your doctor',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.ios_share_rounded, color: AppColors.textPrimary, size: 19),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 7. Warning Signs Quick Reference
          const GlassSectionHeader(title: 'Warning Signs (Seek Care)'),
          const SizedBox(height: 8),
          ...DefaultAntenatalData.dangerSigns.map(
            (sign) => GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              tint: AppColors.coral.withValues(alpha: 0.14),
              borderColor: AppColors.coral.withValues(alpha: 0.35),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.coral, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                sign.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            GlassPill(label: sign.urgency, color: AppColors.coral),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(sign.description, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Center(
            child: TextButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset checklist progress?'),
                    content: const Text(
                      'This clears your saved entries and resets the standard antenatal visit, test, supplement, and hospital bag checklists.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await controller.resetAllToDefault();
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Reset checklist progress'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLmpDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.profile.lmpDate,
      firstDate: now.subtract(const Duration(days: 300)),
      lastDate: now,
    );
    if (picked != null) {
      await controller.updateLmpDate(picked);
    }
  }

  Future<void> _pickKnownEdd(BuildContext context) async {
    final now = DateTime.now();
    final pickedEdd = await showDatePicker(
      context: context,
      initialDate: controller.dueDate,
      firstDate: now.subtract(const Duration(days: 14)),
      lastDate: now.add(const Duration(days: 300)),
    );
    if (pickedEdd != null) {
      final estimatedLmp = PregnancyCalculator.lmpFromDueDate(pickedEdd);
      await controller.updateLmpDate(estimatedLmp);
    }
  }

  Future<void> _showAddSupplementSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    String timeSlot = 'Morning';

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
                    Text('Add Daily Supplement', style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Medicine / supplement name',
                        hintText: 'e.g., Prenatal Multivitamin',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: doseCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Dosage & instruction',
                        hintText: 'e.g., 1 tablet after breakfast',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: timeSlot,
                      decoration: const InputDecoration(labelText: 'Time slot'),
                      dropdownColor: const Color(0xFF3A4A60),
                      items: const ['Morning', 'Afternoon', 'Evening', 'Night']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => timeSlot = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          controller.addSupplement(
                            name: name,
                            dosage: doseCtrl.text,
                            timeSlot: timeSlot,
                          );
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.medication_outlined),
                        label: const Text('Save Supplement'),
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

  Future<void> _showAddBagItemSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    String category = 'Mother';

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Hospital Bag Item', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item name',
                      hintText: 'e.g., Warm Socks',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    dropdownColor: const Color(0xFF3A4A60),
                    items: const ['Mother', 'Baby', 'Documents']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        controller.addBagItem(title: title, category: category);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.luggage_outlined),
                      label: const Text('Add Item'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showSummaryExportSheet(BuildContext context) async {
    final summary = controller.buildAppointmentSummaryText();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appointment Summary', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Ready to share on WhatsApp, Email, or print before your visit.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.glassBorderSoft),
                    ),
                    child: SelectableText(
                      summary,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AppColors.textPrimary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: summary));
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Appointment summary copied to clipboard!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy Summary'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddVitalSheet(BuildContext context) async {
    final weightCtrl = TextEditingController();
    final sysCtrl = TextEditingController(text: '118');
    final diaCtrl = TextEditingController(text: '76');
    final noteCtrl = TextEditingController();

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
                Text('Log Today’s Vitals', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: 'e.g., 61.5',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sysCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Systolic BP'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: diaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Diastolic BP'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'e.g., After clinic visit',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final w = double.tryParse(weightCtrl.text.trim()) ?? 60.0;
                      final s = int.tryParse(sysCtrl.text.trim()) ?? 118;
                      final d = int.tryParse(diaCtrl.text.trim()) ?? 76;
                      controller.addVitalLog(
                        weightKg: w,
                        systolicBp: s,
                        diastolicBp: d,
                        note: noteCtrl.text,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save Vitals'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditProfileSheet(BuildContext context) async {
    final p = controller.profile;
    final nameCtrl = TextEditingController(text: p.motherName);
    final babyNameCtrl = TextEditingController(text: p.babyNickname);
    String babyCount = const ['Single', 'Twins', 'Triplets'].contains(p.babyCount)
        ? p.babyCount
        : 'Single';
    final emailCtrl = TextEditingController(
      text: p.accountEmail.isEmpty ? (userEmail ?? '') : p.accountEmail,
    );
    final motherPhoneCtrl = TextEditingController(text: p.motherPhone);
    final husbandNameCtrl = TextEditingController(text: p.husbandName);
    final husbandPhoneCtrl = TextEditingController(text: p.husbandPhone);
    final bloodCtrl = TextEditingController(text: p.bloodGroup);
    final docCtrl = TextEditingController(text: p.doctorName);
    final clinicCtrl = TextEditingController(text: p.clinicName);
    final phoneCtrl = TextEditingController(text: p.emergencyContact);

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
                Text('Edit Care Team Profile', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Mother Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: babyNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Baby Nickname / Name (Optional)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: babyCount,
                  dropdownColor: const Color(0xFF3A4A60),
                  decoration: const InputDecoration(labelText: 'Expecting'),
                  items: const ['Single', 'Twins', 'Triplets']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) babyCount = v;
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Account Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: motherPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mother Phone Number'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bloodCtrl,
                  decoration: const InputDecoration(labelText: 'Blood Group'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: husbandNameCtrl,
                  decoration: const InputDecoration(labelText: 'Husband / Partner Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: husbandPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Husband / Partner Phone'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: docCtrl,
                  decoration: const InputDecoration(labelText: 'Doctor Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: clinicCtrl,
                  decoration: const InputDecoration(labelText: 'Clinic / Hospital'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Emergency Contact'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      controller.updateProfile(
                        p.copyWith(
                          motherName: nameCtrl.text.trim().isEmpty
                              ? p.motherName
                              : nameCtrl.text.trim(),
                          babyNickname: babyNameCtrl.text.trim(),
                          babyCount: babyCount,
                          accountEmail: emailCtrl.text.trim(),
                          motherPhone: motherPhoneCtrl.text.trim(),
                          husbandName: husbandNameCtrl.text.trim(),
                          husbandPhone: husbandPhoneCtrl.text.trim(),
                          bloodGroup: bloodCtrl.text.trim(),
                          doctorName: docCtrl.text.trim(),
                          clinicName: clinicCtrl.text.trim(),
                          emergencyContact: phoneCtrl.text.trim(),
                          onboardingCompleted: true,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save Profile'),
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

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.rose),
        const SizedBox(width: 10),
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
