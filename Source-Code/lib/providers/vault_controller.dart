import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/default_antenatal_data.dart';
import '../core/pregnancy_calculator.dart';
import '../core/supabase_config.dart';
import '../models/antenatal_models.dart';
import '../services/vault_storage.dart';

/// Central reactive state controller for AntenatalVault.
class VaultController extends ChangeNotifier {
  VaultController({VaultStorage? storage})
      : _storage = storage ?? VaultStorage() {
    _profile = DefaultAntenatalData.defaultProfile();
    _visits = List<AntenatalVisit>.from(DefaultAntenatalData.defaultVisits());
    _tests = List<AntenatalTest>.from(DefaultAntenatalData.defaultTests());
    _reminders = DefaultAntenatalData.defaultReminders(_profile.lmpDate);
    _vitals = DefaultAntenatalData.defaultVitals(_profile.lmpDate);
    _supplements = List<SupplementItem>.from(DefaultAntenatalData.defaultSupplements());
    _bagItems = List<BagItem>.from(DefaultAntenatalData.defaultBagItems());
  }

  final VaultStorage _storage;

  late PregnancyProfile _profile;
  late List<AntenatalVisit> _visits;
  late List<AntenatalTest> _tests;
  late List<VaultReminder> _reminders;
  late List<VitalLog> _vitals;
  late List<SupplementItem> _supplements;
  late List<BagItem> _bagItems;
  int _todayKicks = 0;
  bool _isLoaded = false;

  PregnancyProfile get profile => _profile;
  List<AntenatalVisit> get visits => List.unmodifiable(_visits);
  List<AntenatalTest> get tests => List.unmodifiable(_tests);
  List<VaultReminder> get reminders => List.unmodifiable(_reminders);
  List<VitalLog> get vitals => List.unmodifiable(_vitals);
  List<SupplementItem> get supplements => List.unmodifiable(_supplements);
  List<BagItem> get bagItems => List.unmodifiable(_bagItems);
  int get takenSupplementsCount => _supplements.where((s) => s.takenToday).length;
  int get packedBagItemsCount => _bagItems.where((b) => b.isPacked).length;
  int get todayKicks => _todayKicks;
  bool get isLoaded => _isLoaded;

  // Derived pregnancy metrics
  int get currentWeek => PregnancyCalculator.currentWeek(_profile.lmpDate);
  int get extraDays => PregnancyCalculator.extraDays(_profile.lmpDate);
  DateTime get dueDate => PregnancyCalculator.estimatedDueDate(_profile.lmpDate);
  int get daysRemaining => PregnancyCalculator.daysRemaining(_profile.lmpDate);
  double get progress => PregnancyCalculator.progress(_profile.lmpDate);
  int get trimester => PregnancyCalculator.trimesterForWeek(currentWeek);
  BabyMilestone get milestone => PregnancyCalculator.milestoneForWeek(currentWeek);

  int get completedVisitsCount => _visits.where((v) => v.isCompleted).length;
  int get completedTestsCount => _tests.where((t) => t.isCompleted).length;

  int get overdueVisitsCount => _visits
      .where((v) =>
          PregnancyCalculator.statusForDueWeek(
            isCompleted: v.isCompleted,
            dueWeek: v.weekDue,
            currentWeek: currentWeek,
          ) ==
          ScheduleStatus.overdue)
      .length;

  int get overdueTestsCount => _tests
      .where((t) =>
          PregnancyCalculator.statusForDueWeek(
            isCompleted: t.isCompleted,
            dueWeek: t.weekDue,
            currentWeek: currentWeek,
          ) ==
          ScheduleStatus.overdue)
      .length;

  int get totalOverdueCount => overdueVisitsCount + overdueTestsCount;

  int get activeRemindersCount =>
      _reminders.where((r) => r.isEnabled && !r.isDone).length;

  AntenatalVisit? get nextVisit {
    final pending = _visits.where((v) => !v.isCompleted).toList()
      ..sort((a, b) => a.weekDue.compareTo(b.weekDue));
    return pending.isEmpty ? null : pending.first;
  }

  AntenatalTest? get nextTest {
    final pending = _tests.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.weekDue.compareTo(b.weekDue));
    return pending.isEmpty ? null : pending.first;
  }

  Future<void> load() async {
    final savedProfile = await _storage.loadProfile();
    final savedVisits = await _storage.loadVisits();
    final savedTests = await _storage.loadTests();
    final savedReminders = await _storage.loadReminders();
    final savedVitals = await _storage.loadVitals();
    final savedKicks = await _storage.loadTodayKickCount();
    final savedSupplements = await _storage.loadSupplements();
    final savedBagItems = await _storage.loadBagItems();

    if (savedProfile != null) _profile = savedProfile;
    if (savedVisits != null && savedVisits.isNotEmpty) _visits = savedVisits;
    if (savedTests != null && savedTests.isNotEmpty) _tests = savedTests;
    if (savedReminders != null) _reminders = savedReminders;
    if (savedVitals != null) _vitals = savedVitals;
    if (savedSupplements != null && savedSupplements.isNotEmpty) {
      _supplements = savedSupplements;
    }
    if (savedBagItems != null && savedBagItems.isNotEmpty) {
      _bagItems = savedBagItems;
    }
    _todayKicks = savedKicks;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateProfile(PregnancyProfile updated, {String? userId}) async {
    _profile = updated;
    notifyListeners();
    await _storage.saveProfile(_profile);
    await _syncProfileToSupabase(_profile, userId: userId);
  }

  Future<void> _syncProfileToSupabase(
    PregnancyProfile profile, {
    String? userId,
  }) async {
    if (!SupabaseConfig.isInitialized) return;
    final uid = userId ?? Supabase.instance.client.auth.currentUser?.id;
    if (uid == null || uid.isEmpty || uid == 'guest_local') return;
    try {
      final lmp = profile.lmpDate;
      final lmpIso =
          '${lmp.year.toString().padLeft(4, '0')}-${lmp.month.toString().padLeft(2, '0')}-${lmp.day.toString().padLeft(2, '0')}';
      await Supabase.instance.client.from('pregnancy_profiles').upsert({
        'user_id': uid,
        'mother_name': profile.motherName,
        'lmp_date': lmpIso,
        'baby_nickname': profile.babyNickname,
        'baby_count': profile.babyCount,
        'account_email': profile.accountEmail,
        'mother_phone': profile.motherPhone,
        'husband_name': profile.husbandName,
        'husband_phone': profile.husbandPhone,
        'doctor_name': profile.doctorName,
        'clinic_name': profile.clinicName,
        'emergency_contact': profile.emergencyContact,
        'blood_group': profile.bloodGroup,
        'onboarding_completed': profile.onboardingCompleted,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Keep local save successful even if network/Supabase is temporarily offline.
    }
  }

  Future<void> pullProfileFromSupabase(String userId) async {
    if (!SupabaseConfig.isInitialized || userId == 'guest_local') return;
    try {
      final row = await Supabase.instance.client
          .from('pregnancy_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) return;
      _profile = _profile.copyWith(
        motherName: (row['mother_name'] as String?) ?? _profile.motherName,
        lmpDate: DateTime.tryParse((row['lmp_date'] as String?) ?? '') ??
            _profile.lmpDate,
        babyNickname: (row['baby_nickname'] as String?) ?? _profile.babyNickname,
        babyCount: (row['baby_count'] as String?) ?? _profile.babyCount,
        accountEmail: (row['account_email'] as String?) ?? _profile.accountEmail,
        motherPhone: (row['mother_phone'] as String?) ?? _profile.motherPhone,
        husbandName: (row['husband_name'] as String?) ?? _profile.husbandName,
        husbandPhone: (row['husband_phone'] as String?) ?? _profile.husbandPhone,
        doctorName: (row['doctor_name'] as String?) ?? _profile.doctorName,
        clinicName: (row['clinic_name'] as String?) ?? _profile.clinicName,
        emergencyContact:
            (row['emergency_contact'] as String?) ?? _profile.emergencyContact,
        bloodGroup: (row['blood_group'] as String?) ?? _profile.bloodGroup,
        onboardingCompleted:
            (row['onboarding_completed'] as bool?) ?? _profile.onboardingCompleted,
      );
      notifyListeners();
      await _storage.saveProfile(_profile);
    } catch (_) {
      // Fallback cleanly to locally stored profile.
    }
  }

  Future<void> updateLmpDate(DateTime newLmp) async {
    _profile = _profile.copyWith(lmpDate: PregnancyCalculator.dateOnly(newLmp));
    notifyListeners();
    await _storage.saveProfile(_profile);
    await _syncProfileToSupabase(_profile);
  }

  Future<void> toggleVisit(String id) async {
    final idx = _visits.indexWhere((v) => v.id == id);
    if (idx == -1) return;
    final current = _visits[idx];
    final nextDone = !current.isCompleted;
    _visits[idx] = current.copyWith(
      isCompleted: nextDone,
      completedDate: nextDone ? DateTime.now() : null,
      clearCompletedDate: !nextDone,
    );
    notifyListeners();
    await _storage.saveVisits(_visits);
  }

  Future<void> updateVisitNotes(String id, String notes) async {
    final idx = _visits.indexWhere((v) => v.id == id);
    if (idx == -1) return;
    _visits[idx] = _visits[idx].copyWith(notes: notes.trim());
    notifyListeners();
    await _storage.saveVisits(_visits);
  }

  Future<void> addVisit({
    required String title,
    required String subtitle,
    required int weekDue,
    required String purpose,
  }) async {
    final visit = AntenatalVisit(
      id: 'vc_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Custom antenatal visit' : subtitle.trim(),
      weekDue: weekDue.clamp(1, 42),
      trimester: PregnancyCalculator.trimesterForWeek(weekDue),
      purpose: purpose.trim().isEmpty
          ? 'Scheduled checkup added in AntenatalVault.'
          : purpose.trim(),
    );
    _visits = [..._visits, visit]..sort((a, b) => a.weekDue.compareTo(b.weekDue));
    notifyListeners();
    await _storage.saveVisits(_visits);
  }

  Future<void> toggleTest(String id) async {
    final idx = _tests.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final current = _tests[idx];
    _tests[idx] = current.copyWith(isCompleted: !current.isCompleted);
    notifyListeners();
    await _storage.saveTests(_tests);
  }

  Future<void> updateTestResult(String id, String resultNote) async {
    final idx = _tests.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tests[idx] = _tests[idx].copyWith(resultNote: resultNote.trim());
    notifyListeners();
    await _storage.saveTests(_tests);
  }

  Future<void> addTest({
    required String title,
    required String category,
    required int weekDue,
    required String description,
    required bool isCritical,
  }) async {
    final test = AntenatalTest(
      id: 'tc_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      weekDue: weekDue.clamp(1, 42),
      trimester: PregnancyCalculator.trimesterForWeek(weekDue),
      description: description.trim().isEmpty
          ? 'Custom lab test or scan added to your checklist.'
          : description.trim(),
      isCritical: isCritical,
    );
    _tests = [..._tests, test]..sort((a, b) => a.weekDue.compareTo(b.weekDue));
    notifyListeners();
    await _storage.saveTests(_tests);
  }

  Future<void> addReminder({
    required String title,
    required String body,
    required DateTime dueDate,
    required String timeLabel,
    required String category,
  }) async {
    final reminder = VaultReminder(
      id: 'rc_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim().isEmpty ? 'Antenatal care reminder' : body.trim(),
      dueDate: PregnancyCalculator.dateOnly(dueDate),
      timeLabel: timeLabel.trim().isEmpty ? '09:00 AM' : timeLabel.trim(),
      category: category,
    );
    _reminders = [..._reminders, reminder]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    notifyListeners();
    await _storage.saveReminders(_reminders);
  }

  Future<void> toggleReminderEnabled(String id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final current = _reminders[idx];
    _reminders[idx] = current.copyWith(isEnabled: !current.isEnabled);
    notifyListeners();
    await _storage.saveReminders(_reminders);
  }

  Future<void> toggleReminderDone(String id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final current = _reminders[idx];
    _reminders[idx] = current.copyWith(isDone: !current.isDone);
    notifyListeners();
    await _storage.saveReminders(_reminders);
  }

  Future<void> deleteReminder(String id) async {
    _reminders = _reminders.where((r) => r.id != id).toList();
    notifyListeners();
    await _storage.saveReminders(_reminders);
  }

  /// Smartly generates reminders for overdue or soon-due visits & tests.
  Future<int> syncRemindersFromSchedule() async {
    int added = 0;
    final existingTitles = _reminders.map((r) => r.title.toLowerCase()).toSet();
    final updated = List<VaultReminder>.from(_reminders);

    for (final v in _visits) {
      final status = PregnancyCalculator.statusForDueWeek(
        isCompleted: v.isCompleted,
        dueWeek: v.weekDue,
        currentWeek: currentWeek,
      );
      if (status == ScheduleStatus.overdue || status == ScheduleStatus.dueNow) {
        final title = '${v.title} (Wk ${v.weekDue})';
        if (!existingTitles.contains(title.toLowerCase())) {
          updated.add(
            VaultReminder(
              id: 'sync_v_${v.id}',
              title: title,
              body: v.subtitle,
              dueDate: PregnancyCalculator.dueDateForWeek(_profile.lmpDate, v.weekDue),
              timeLabel: '09:30 AM',
              category: 'Visit',
            ),
          );
          existingTitles.add(title.toLowerCase());
          added++;
        }
      }
    }

    for (final t in _tests) {
      final status = PregnancyCalculator.statusForDueWeek(
        isCompleted: t.isCompleted,
        dueWeek: t.weekDue,
        currentWeek: currentWeek,
      );
      if (status == ScheduleStatus.overdue || status == ScheduleStatus.dueNow) {
        final title = '${t.title} (Wk ${t.weekDue})';
        if (!existingTitles.contains(title.toLowerCase())) {
          updated.add(
            VaultReminder(
              id: 'sync_t_${t.id}',
              title: title,
              body: t.description,
              dueDate: PregnancyCalculator.dueDateForWeek(_profile.lmpDate, t.weekDue),
              timeLabel: '08:30 AM',
              category: 'Test',
            ),
          );
          existingTitles.add(title.toLowerCase());
          added++;
        }
      }
    }

    if (added > 0) {
      updated.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      _reminders = updated;
      notifyListeners();
      await _storage.saveReminders(_reminders);
    }
    return added;
  }

  Future<void> addVitalLog({
    required double weightKg,
    required int systolicBp,
    required int diastolicBp,
    String note = '',
  }) async {
    final log = VitalLog(
      id: 'vl_${DateTime.now().microsecondsSinceEpoch}',
      date: DateTime.now(),
      weekNumber: currentWeek,
      weightKg: weightKg,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      note: note.trim(),
    );
    _vitals = [log, ..._vitals];
    notifyListeners();
    await _storage.saveVitals(_vitals);
  }

  Future<void> incrementKick() async {
    _todayKicks++;
    notifyListeners();
    await _storage.saveTodayKickCount(_todayKicks);
  }

  Future<void> resetKicks() async {
    _todayKicks = 0;
    notifyListeners();
    await _storage.saveTodayKickCount(0);
  }

  Future<void> toggleSupplement(String id) async {
    final idx = _supplements.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final current = _supplements[idx];
    _supplements[idx] = current.copyWith(takenToday: !current.takenToday);
    notifyListeners();
    await _storage.saveSupplements(_supplements);
  }

  Future<void> addSupplement({
    required String name,
    required String dosage,
    required String timeSlot,
  }) async {
    final item = SupplementItem(
      id: 'sc_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      dosage: dosage.trim().isEmpty ? 'As prescribed' : dosage.trim(),
      timeSlot: timeSlot,
    );
    _supplements = [..._supplements, item];
    notifyListeners();
    await _storage.saveSupplements(_supplements);
  }

  Future<void> deleteSupplement(String id) async {
    _supplements = _supplements.where((s) => s.id != id).toList();
    notifyListeners();
    await _storage.saveSupplements(_supplements);
  }

  Future<void> toggleBagItem(String id) async {
    final idx = _bagItems.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final current = _bagItems[idx];
    _bagItems[idx] = current.copyWith(isPacked: !current.isPacked);
    notifyListeners();
    await _storage.saveBagItems(_bagItems);
  }

  Future<void> addBagItem({
    required String title,
    required String category,
  }) async {
    final item = BagItem(
      id: 'bc_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
    );
    _bagItems = [..._bagItems, item];
    notifyListeners();
    await _storage.saveBagItems(_bagItems);
  }

  Future<void> deleteBagItem(String id) async {
    _bagItems = _bagItems.where((b) => b.id != id).toList();
    notifyListeners();
    await _storage.saveBagItems(_bagItems);
  }

  /// Builds a clean, doctor-ready plain-text summary for clipboard export.
  String buildAppointmentSummaryText() {
    final buf = StringBuffer()
      ..writeln('ANTENATALVAULT — APPOINTMENT SUMMARY')
      ..writeln('Mother: ${_profile.motherName} (Blood Group: ${_profile.bloodGroup})')
      ..writeln('Doctor: ${_profile.doctorName} · ${_profile.clinicName}')
      ..writeln('LMP: ${PregnancyCalculator.formatDate(_profile.lmpDate)}')
      ..writeln('EDD: ${PregnancyCalculator.formatDate(dueDate)}')
      ..writeln(
        'Current Gestation: Week $currentWeek + $extraDays days (${PregnancyCalculator.trimesterLabel(trimester)})',
      )
      ..writeln('Visits Done: $completedVisitsCount / ${_visits.length}')
      ..writeln('Tests Done: $completedTestsCount / ${_tests.length}')
      ..writeln('Kicks Today: $_todayKicks / 10')
      ..writeln();

    final overdueVisits = _visits.where(
      (v) =>
          PregnancyCalculator.statusForDueWeek(
            isCompleted: v.isCompleted,
            dueWeek: v.weekDue,
            currentWeek: currentWeek,
          ) ==
          ScheduleStatus.overdue,
    );
    final overdueTests = _tests.where(
      (t) =>
          PregnancyCalculator.statusForDueWeek(
            isCompleted: t.isCompleted,
            dueWeek: t.weekDue,
            currentWeek: currentWeek,
          ) ==
          ScheduleStatus.overdue,
    );

    if (overdueVisits.isNotEmpty || overdueTests.isNotEmpty) {
      buf.writeln('MISSED / DUE SOON:');
      for (final v in overdueVisits) {
        buf.writeln('  - [Visit Wk ${v.weekDue}] ${v.title}');
      }
      for (final t in overdueTests) {
        buf.writeln('  - [Test Wk ${t.weekDue}] ${t.title}');
      }
      buf.writeln();
    }

    final recordedTests = _tests.where((t) => t.resultNote.isNotEmpty);
    if (recordedTests.isNotEmpty) {
      buf.writeln('RECORDED TEST RESULTS:');
      for (final t in recordedTests) {
        buf.writeln('  - ${t.title} (Wk ${t.weekDue}): ${t.resultNote}');
      }
      buf.writeln();
    }

    if (_vitals.isNotEmpty) {
      final latest = _vitals.first;
      buf.writeln(
        'LATEST VITALS (Wk ${latest.weekNumber}): ${latest.weightKg.toStringAsFixed(1)} kg, BP ${latest.systolicBp}/${latest.diastolicBp}',
      );
    }

    if (_supplements.isNotEmpty) {
      buf.writeln();
      buf.writeln('DAILY SUPPLEMENTS:');
      for (final s in _supplements) {
        final mark = s.takenToday ? 'Taken' : 'Pending';
        buf.writeln('  - ${s.name} (${s.dosage}, ${s.timeSlot}): $mark');
      }
    }

    return buf.toString().trim();
  }

  Future<void> resetAllToDefault() async {
    _profile = DefaultAntenatalData.defaultProfile();
    _visits = List<AntenatalVisit>.from(DefaultAntenatalData.defaultVisits());
    _tests = List<AntenatalTest>.from(DefaultAntenatalData.defaultTests());
    _reminders = DefaultAntenatalData.defaultReminders(_profile.lmpDate);
    _vitals = DefaultAntenatalData.defaultVitals(_profile.lmpDate);
    _supplements = List<SupplementItem>.from(DefaultAntenatalData.defaultSupplements());
    _bagItems = List<BagItem>.from(DefaultAntenatalData.defaultBagItems());
    _todayKicks = 0;
    notifyListeners();
    await _storage.saveProfile(_profile);
    await _storage.saveVisits(_visits);
    await _storage.saveTests(_tests);
    await _storage.saveReminders(_reminders);
    await _storage.saveVitals(_vitals);
    await _storage.saveSupplements(_supplements);
    await _storage.saveBagItems(_bagItems);
    await _storage.saveTodayKickCount(0);
  }

  /// Permanently deletes all pregnancy records for this user (local + Supabase),
  /// designed for privacy and convenience after the baby's birth.
  Future<void> deleteAllUserData({String? userId}) async {
    if (SupabaseConfig.isInitialized) {
      final uid = userId ?? Supabase.instance.client.auth.currentUser?.id;
      if (uid != null && uid.isNotEmpty && uid != 'guest_local') {
        const tables = [
          'antenatal_visits',
          'antenatal_tests',
          'vault_reminders',
          'vital_logs',
          'supplements',
          'hospital_bag_items',
          'kick_logs',
          'pregnancy_profiles',
        ];
        for (final table in tables) {
          try {
            await Supabase.instance.client
                .from(table)
                .delete()
                .eq('user_id', uid);
          } catch (_) {
            // Continue deleting remaining tables even if one fails.
          }
        }
      }
    }

    await _storage.clearAllLocalData();

    _profile = DefaultAntenatalData.defaultProfile();
    _visits = List<AntenatalVisit>.from(DefaultAntenatalData.defaultVisits());
    _tests = List<AntenatalTest>.from(DefaultAntenatalData.defaultTests());
    _reminders = DefaultAntenatalData.defaultReminders(_profile.lmpDate);
    _vitals = DefaultAntenatalData.defaultVitals(_profile.lmpDate);
    _supplements =
        List<SupplementItem>.from(DefaultAntenatalData.defaultSupplements());
    _bagItems = List<BagItem>.from(DefaultAntenatalData.defaultBagItems());
    _todayKicks = 0;
    notifyListeners();
  }
}
