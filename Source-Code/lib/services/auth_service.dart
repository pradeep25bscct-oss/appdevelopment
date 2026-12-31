import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Authenticated user representation designed to map directly to Supabase Auth
/// (`supabase.auth.currentUser`) when connected in the next step.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.isGuest = false,
  });

  final String id;
  final String email;
  final String fullName;
  final bool isGuest;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'isGuest': isGuest,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? 'Expectant Mom',
      isGuest: (json['isGuest'] as bool?) ?? false,
    );
  }
}

class AuthResult {
  const AuthResult._({this.user, this.error});

  factory AuthResult.success(AuthUser user) => AuthResult._(user: user);
  factory AuthResult.failure(String message) => AuthResult._(error: message);

  final AuthUser? user;
  final String? error;
  bool get isSuccess => user != null && error == null;
}

/// Offline-first authentication service with a clean Supabase-ready contract.
/// Replace the local SharedPreferences backing with `Supabase.instance.client.auth`
/// when connecting your Supabase project.
class AuthService {
  static const _kCurrentUser = 'av_auth_user_v1';
  static const _kAccounts = 'av_auth_accounts_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<AuthUser?> restoreSession() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kCurrentUser);
      if (raw == null || raw.isEmpty) return null;
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = fullName.trim();
    if (cleanName.isEmpty) {
      return AuthResult.failure('Please enter your full name.');
    }
    if (!_looksLikeEmail(cleanEmail)) {
      return AuthResult.failure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      return AuthResult.failure('Password must be at least 6 characters.');
    }

    final prefs = await _instance();
    final accounts = _readAccounts(prefs);
    if (accounts.containsKey(cleanEmail)) {
      return AuthResult.failure('An account with this email already exists.');
    }

    final user = AuthUser(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      email: cleanEmail,
      fullName: cleanName,
    );

    accounts[cleanEmail] = {
      'user': user.toJson(),
      'secret': _simpleTag(password),
    };
    await prefs.setString(_kAccounts, jsonEncode(accounts));
    await prefs.setString(_kCurrentUser, jsonEncode(user.toJson()));
    return AuthResult.success(user);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!_looksLikeEmail(cleanEmail)) {
      return AuthResult.failure('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      return AuthResult.failure('Please enter your password.');
    }

    final prefs = await _instance();
    final accounts = _readAccounts(prefs);
    final record = accounts[cleanEmail] as Map<String, dynamic>?;
    if (record == null) {
      return AuthResult.failure('No local account found. Try Sign Up or Guest.');
    }
    if (record['secret'] != _simpleTag(password)) {
      return AuthResult.failure('Incorrect password. Please try again.');
    }

    final user = AuthUser.fromJson(record['user'] as Map<String, dynamic>);
    await prefs.setString(_kCurrentUser, jsonEncode(user.toJson()));
    return AuthResult.success(user);
  }

  Future<AuthUser> continueAsGuest() async {
    const guest = AuthUser(
      id: 'guest_local',
      email: 'guest@antenatalvault.local',
      fullName: 'Ananya Sharma',
      isGuest: true,
    );
    final prefs = await _instance();
    await prefs.setString(_kCurrentUser, jsonEncode(guest.toJson()));
    return guest;
  }

  Future<void> signOut() async {
    final prefs = await _instance();
    await prefs.remove(_kCurrentUser);
  }

  Map<String, dynamic> _readAccounts(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(_kAccounts);
      if (raw == null || raw.isEmpty) return <String, dynamic>{};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  bool _looksLikeEmail(String email) {
    return email.contains('@') && email.contains('.') && email.length >= 5;
  }

  /// Lightweight local-only placeholder check before Supabase Auth is wired.
  String _simpleTag(String input) {
    return base64Encode(utf8.encode('av::$input'));
  }
}
