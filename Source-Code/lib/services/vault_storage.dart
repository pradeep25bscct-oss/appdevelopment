import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/antenatal_models.dart';

/// Offline-first local persistence using SharedPreferences + JSON encoding.
class VaultStorage {
  static const _kProfile = 'av_profile_v1';
  static const _kVisits = 'av_visits_v1';
  static const _kTests = 'av_tests_v1';
  static const _kReminders = 'av_reminders_v1';
  static const _kVitals = 'av_vitals_v1';
  static const _kKickCount = 'av_kick_count_v1';
  static const _kKickDate = 'av_kick_date_v1';
  static const _kSupplements = 'av_supplements_v1';
  static const _kSupplementsDate = 'av_supplements_date_v1';
  static const _kBagItems = 'av_bag_items_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<PregnancyProfile?> loadProfile() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kProfile);
      if (raw == null || raw.isEmpty) return null;
      return PregnancyProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(PregnancyProfile profile) async {
    final prefs = await _instance();
    await prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<List<AntenatalVisit>?> loadVisits() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kVisits);
      if (raw == null || raw.isEmpty) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AntenatalVisit.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveVisits(List<AntenatalVisit> visits) async {
    final prefs = await _instance();
    await prefs.setString(
      _kVisits,
      jsonEncode(visits.map((v) => v.toJson()).toList()),
    );
  }

  Future<List<AntenatalTest>?> loadTests() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kTests);
      if (raw == null || raw.isEmpty) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AntenatalTest.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTests(List<AntenatalTest> tests) async {
    final prefs = await _instance();
    await prefs.setString(
      _kTests,
      jsonEncode(tests.map((t) => t.toJson()).toList()),
    );
  }

  Future<List<VaultReminder>?> loadReminders() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kReminders);
      if (raw == null || raw.isEmpty) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => VaultReminder.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveReminders(List<VaultReminder> reminders) async {
    final prefs = await _instance();
    await prefs.setString(
      _kReminders,
      jsonEncode(reminders.map((r) => r.toJson()).toList()),
    );
  }

  Future<List<VitalLog>?> loadVitals() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kVitals);
      if (raw == null || raw.isEmpty) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => VitalLog.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveVitals(List<VitalLog> vitals) async {
    final prefs = await _instance();
    await prefs.setString(
      _kVitals,
      jsonEncode(vitals.map((v) => v.toJson()).toList()),
    );
  }

  Future<int> loadTodayKickCount() async {
    try {
      final prefs = await _instance();
      final todayKey = _todayKey();
      final savedDate = prefs.getString(_kKickDate);
      if (savedDate != todayKey) return 0;
      return prefs.getInt(_kKickCount) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveTodayKickCount(int count) async {
    final prefs = await _instance();
    await prefs.setString(_kKickDate, _todayKey());
    await prefs.setInt(_kKickCount, count);
  }

  Future<List<SupplementItem>?> loadSupplements() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kSupplements);
      if (raw == null || raw.isEmpty) return null;
      final savedDate = prefs.getString(_kSupplementsDate);
      final isToday = savedDate == _todayKey();
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) {
        final item = SupplementItem.fromJson(e as Map<String, dynamic>);
        return isToday ? item : item.copyWith(takenToday: false);
      }).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSupplements(List<SupplementItem> items) async {
    final prefs = await _instance();
    await prefs.setString(_kSupplementsDate, _todayKey());
    await prefs.setString(
      _kSupplements,
      jsonEncode(items.map((s) => s.toJson()).toList()),
    );
  }

  Future<List<BagItem>?> loadBagItems() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kBagItems);
      if (raw == null || raw.isEmpty) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => BagItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBagItems(List<BagItem> items) async {
    final prefs = await _instance();
    await prefs.setString(
      _kBagItems,
      jsonEncode(items.map((b) => b.toJson()).toList()),
    );
  }

  Future<void> clearAllLocalData() async {
    final prefs = await _instance();
    await prefs.remove(_kProfile);
    await prefs.remove(_kVisits);
    await prefs.remove(_kTests);
    await prefs.remove(_kReminders);
    await prefs.remove(_kVitals);
    await prefs.remove(_kKickCount);
    await prefs.remove(_kKickDate);
    await prefs.remove(_kSupplements);
    await prefs.remove(_kSupplementsDate);
    await prefs.remove(_kBagItems);
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}
