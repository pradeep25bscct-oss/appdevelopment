import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';

/// Authenticated user representation mapped cleanly to Supabase Auth.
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

  factory AuthUser.fromSupabaseUser(User user) {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final name = (meta['full_name'] as String?)?.trim();
    final fallback = (user.email ?? 'Mom').split('@').first;
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: (name != null && name.isNotEmpty) ? name : fallback,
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

/// Authentication service backed by Supabase Auth with offline Guest fallback.
class AuthService {
  static const _kGuestUser = 'av_auth_guest_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<AuthUser?> restoreSession() async {
    if (SupabaseConfig.isInitialized) {
      final supaUser = Supabase.instance.client.auth.currentUser;
      if (supaUser != null) {
        return AuthUser.fromSupabaseUser(supaUser);
      }
    }
    try {
      final prefs = await _instance();
      final raw = prefs.getString(_kGuestUser);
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

    if (!SupabaseConfig.isInitialized) {
      return AuthResult.failure(
        'Supabase is not initialized. Check your connection or try Guest mode.',
      );
    }

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {'full_name': cleanName},
      );
      final user = response.user;
      if (user == null) {
        return AuthResult.failure('Could not create account. Please try again.');
      }
      if (response.session == null) {
        return AuthResult.failure(
          'Account created! Please check your email to confirm, then Sign In.',
        );
      }
      final prefs = await _instance();
      await prefs.remove(_kGuestUser);
      return AuthResult.success(AuthUser.fromSupabaseUser(user));
    } on AuthException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Network error. Please try again or use Guest.');
    }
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

    if (!SupabaseConfig.isInitialized) {
      return AuthResult.failure(
        'Supabase is not initialized. Check your connection or try Guest mode.',
      );
    }

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return AuthResult.failure('Sign in failed. Please check your details.');
      }
      final prefs = await _instance();
      await prefs.remove(_kGuestUser);
      return AuthResult.success(AuthUser.fromSupabaseUser(user));
    } on AuthException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Network error. Please try again or use Guest.');
    }
  }

  Future<AuthUser> continueAsGuest() async {
    const guest = AuthUser(
      id: 'guest_local',
      email: 'guest@antenatalvault.local',
      fullName: 'Ananya Sharma',
      isGuest: true,
    );
    final prefs = await _instance();
    await prefs.setString(_kGuestUser, jsonEncode(guest.toJson()));
    return guest;
  }

  Future<void> signOut() async {
    if (SupabaseConfig.isInitialized) {
      try {
        await Supabase.instance.client.auth.signOut();
      } catch (_) {
        // Ignore sign-out network errors and clear local session state.
      }
    }
    final prefs = await _instance();
    await prefs.remove(_kGuestUser);
  }

  bool _looksLikeEmail(String email) {
    return email.contains('@') && email.contains('.') && email.length >= 5;
  }
}
