import 'package:material_ui/material_ui.dart';

import '../core/pregnancy_calculator.dart';
import '../models/antenatal_models.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

/// Frosted-glass onboarding form asking for mother, husband/partner, doctor,
/// clinic, blood group, account email, and emergency contact details.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.initialProfile,
    required this.onComplete,
    required this.onSkip,
  });

  final PregnancyProfile initialProfile;
  final ValueChanged<PregnancyProfile> onComplete;
  final VoidCallback onSkip;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _bloodGroups = [
    'O+',
    'O-',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _babyNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _motherPhoneCtrl;
  late final TextEditingController _husbandNameCtrl;
  late final TextEditingController _husbandPhoneCtrl;
  late final TextEditingController _doctorCtrl;
  late final TextEditingController _clinicCtrl;
  late final TextEditingController _emergencyCtrl;

  late String _bloodGroup;
  late String _babyCount;
  late DateTime _lmpDate;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _nameCtrl = TextEditingController(
      text: p.motherName == 'Expectant Mom' ? '' : p.motherName,
    );
    _babyNameCtrl = TextEditingController(text: p.babyNickname);
    _emailCtrl = TextEditingController(text: p.accountEmail);
    _motherPhoneCtrl = TextEditingController(text: p.motherPhone);
    _husbandNameCtrl = TextEditingController(text: p.husbandName);
    _husbandPhoneCtrl = TextEditingController(text: p.husbandPhone);
    _doctorCtrl = TextEditingController(text: p.doctorName);
    _clinicCtrl = TextEditingController(text: p.clinicName);
    _emergencyCtrl = TextEditingController(text: p.emergencyContact);
    _bloodGroup = _bloodGroups.contains(p.bloodGroup) ? p.bloodGroup : 'O+';
    _babyCount = const ['Single', 'Twins', 'Triplets'].contains(p.babyCount)
        ? p.babyCount
        : 'Single';
    _lmpDate = p.lmpDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _babyNameCtrl.dispose();
    _emailCtrl.dispose();
    _motherPhoneCtrl.dispose();
    _husbandNameCtrl.dispose();
    _husbandPhoneCtrl.dispose();
    _doctorCtrl.dispose();
    _clinicCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter the mother’s name to continue.');
      return;
    }

    final emergency = _emergencyCtrl.text.trim().isNotEmpty
        ? _emergencyCtrl.text.trim()
        : _husbandPhoneCtrl.text.trim();

    widget.onComplete(
      widget.initialProfile.copyWith(
        motherName: name,
        lmpDate: PregnancyCalculator.dateOnly(_lmpDate),
        babyNickname: _babyNameCtrl.text.trim(),
        babyCount: _babyCount,
        accountEmail: _emailCtrl.text.trim(),
        motherPhone: _motherPhoneCtrl.text.trim(),
        husbandName: _husbandNameCtrl.text.trim(),
        husbandPhone: _husbandPhoneCtrl.text.trim(),
        doctorName: _doctorCtrl.text.trim(),
        clinicName: _clinicCtrl.text.trim(),
        emergencyContact: emergency,
        bloodGroup: _bloodGroup,
        onboardingCompleted: true,
      ),
    );
  }

  Future<void> _pickLmp() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lmpDate,
      firstDate: now.subtract(const Duration(days: 300)),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _lmpDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          GlassReveal(
            delayMs: 0,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const GlassPill(
                        label: 'Quick Setup',
                        color: AppColors.mint,
                        icon: Icons.favorite_outline_rounded,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Personalize Your Vault',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add your family, doctor & emergency details so reminders and summaries are ready when you need them.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: widget.onSkip,
                  style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Section 1: Mother Details
          GlassReveal(
            delayMs: 60,
            child: GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mother Details',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.rose,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Account Email',
                      prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _motherPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Your Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodGroup,
                    dropdownColor: const Color(0xFF3A4A60),
                    decoration: const InputDecoration(
                      labelText: 'Blood Group',
                      prefixIcon: Icon(Icons.bloodtype_outlined, size: 19),
                    ),
                    items: _bloodGroups
                        .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _bloodGroup = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    borderRadius: 14,
                    tint: AppColors.rose.withValues(alpha: 0.14),
                    onTap: _pickLmp,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_calendar_rounded,
                          size: 18,
                          color: AppColors.rose,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'LMP Date: ${PregnancyCalculator.formatDate(_lmpDate)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mint,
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

          // Section 2: Your Little One (Baby Details)
          GlassReveal(
            delayMs: 90,
            child: GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(16),
              tint: AppColors.lavender.withValues(alpha: 0.14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Baby Details',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.lavender,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _babyNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Baby Nickname / Name (Optional)',
                      hintText: 'e.g., Little Star, Cookie',
                      prefixIcon: Icon(Icons.child_care_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _babyCount,
                    dropdownColor: const Color(0xFF3A4A60),
                    decoration: const InputDecoration(
                      labelText: 'Expecting',
                      prefixIcon: Icon(Icons.favorite_outline_rounded, size: 19),
                    ),
                    items: const ['Single', 'Twins', 'Triplets']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _babyCount = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Section 3: Husband / Partner & Emergency
          GlassReveal(
            delayMs: 110,
            child: GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Husband / Partner & Emergency',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _husbandNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Husband / Partner Name',
                      prefixIcon: Icon(Icons.family_restroom_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _husbandPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Husband / Partner Phone',
                      prefixIcon: Icon(Icons.call_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _emergencyCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Emergency Contact Number',
                      hintText: 'Defaults to partner phone if left blank',
                      prefixIcon: Icon(Icons.emergency_outlined, size: 19),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Section 3: Doctor & Clinic
          GlassReveal(
            delayMs: 150,
            child: GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Doctor & Clinic',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _doctorCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Doctor Name',
                      hintText: 'e.g., Dr. Meera Nair',
                      prefixIcon: Icon(Icons.local_hospital_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _clinicCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Clinic / Hospital Name',
                      hintText: 'e.g., Sunrise Women & Child Care',
                      prefixIcon: Icon(Icons.apartment_rounded, size: 19),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              borderRadius: 14,
              tint: AppColors.coral.withValues(alpha: 0.24),
              borderColor: AppColors.coral.withValues(alpha: 0.55),
              child: Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),

          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.rose,
                foregroundColor: const Color(0xFF2B2130),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text(
                'Save & Start AntenatalVault',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
