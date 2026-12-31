import 'package:material_ui/material_ui.dart';

import 'core/pregnancy_calculator.dart';
import 'models/antenatal_models.dart';
import 'providers/vault_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/tests_screen.dart';
import 'screens/vault_screen.dart';
import 'screens/visits_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/glass_widgets.dart';

class AntenatalVaultApp extends StatefulWidget {
  const AntenatalVaultApp({
    super.key,
    this.controller,
    this.authService,
    this.initialUser,
    this.skipInitialAuthRestore = false,
    this.skipOnboarding = false,
  });

  final VaultController? controller;
  final AuthService? authService;
  final AuthUser? initialUser;
  final bool skipInitialAuthRestore;
  final bool skipOnboarding;

  @override
  State<AntenatalVaultApp> createState() => _AntenatalVaultAppState();
}

class _AntenatalVaultAppState extends State<AntenatalVaultApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  late final VaultController _controller;
  late final AuthService _authService;
  late final bool _ownsController;

  AuthUser? _currentUser;
  bool _authChecked = false;
  bool _needsOnboardingAfterSignUp = false;
  bool _reminderPopupShown = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? VaultController();
    _authService = widget.authService ?? AuthService();
    _currentUser = widget.initialUser;
    _needsOnboardingAfterSignUp = false;

    if (widget.skipInitialAuthRestore) {
      _authChecked = true;
    } else {
      _bootstrap();
    }
  }

  Future<void> _bootstrap() async {
    final results = await Future.wait<dynamic>([
      if (_ownsController) _controller.load() else Future<void>.value(),
      _authService.restoreSession(),
    ]);
    final restoredUser = results[1] as AuthUser?;
    if (restoredUser != null && !restoredUser.isGuest) {
      await _controller.pullProfileFromSupabase(restoredUser.id);
    }
    if (!mounted) return;
    setState(() {
      _currentUser = restoredUser;
      _authChecked = true;
    });
    _maybeScheduleReminderPopup();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _navigate(int index) {
    setState(() => _selectedIndex = index.clamp(0, 4));
  }

  Future<void> _handleAuthenticated(
    AuthUser user, {
    required bool isNewAccount,
  }) async {
    if (!user.isGuest) {
      await _controller.pullProfileFromSupabase(user.id);
      await _controller.updateProfile(
        _controller.profile.copyWith(
          motherName: (_controller.profile.motherName == 'Expectant Mom' ||
                  _controller.profile.motherName.trim().isEmpty)
              ? user.fullName.trim()
              : _controller.profile.motherName,
          accountEmail: user.email,
        ),
        userId: user.id,
      );
    } else {
      await _controller.updateProfile(
        _controller.profile.copyWith(accountEmail: user.email),
      );
    }

    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _selectedIndex = 0;
      _needsOnboardingAfterSignUp = isNewAccount ||
          (!user.isGuest && !_controller.profile.onboardingCompleted);
      _reminderPopupShown = false;
    });
    _maybeScheduleReminderPopup();
  }

  Future<void> _handleOnboardingComplete(PregnancyProfile profile) async {
    await _controller.updateProfile(profile, userId: _currentUser?.id);
    if (!mounted) return;
    setState(() {
      _needsOnboardingAfterSignUp = false;
      _selectedIndex = 0;
    });
    _maybeScheduleReminderPopup();
  }

  void _handleOnboardingSkip() {
    setState(() {
      _needsOnboardingAfterSignUp = false;
      _selectedIndex = 0;
    });
    _maybeScheduleReminderPopup();
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _selectedIndex = 0;
      _needsOnboardingAfterSignUp = false;
      _reminderPopupShown = false;
    });
  }

  Future<void> _handleDeleteAccount() async {
    final uid = _currentUser?.id;
    await _controller.deleteAllUserData(userId: uid);
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _selectedIndex = 0;
      _needsOnboardingAfterSignUp = false;
      _reminderPopupShown = false;
    });
  }

  void _maybeScheduleReminderPopup() {
    if (_reminderPopupShown || widget.skipInitialAuthRestore) return;
    if (_currentUser == null || _needsOnboardingAfterSignUp) return;

    final messages = <String>[];
    for (final v in _controller.visits) {
      if (PregnancyCalculator.statusForDueWeek(
            isCompleted: v.isCompleted,
            dueWeek: v.weekDue,
            currentWeek: _controller.currentWeek,
          ) ==
          ScheduleStatus.overdue) {
        messages.add('Missed Visit (Wk ${v.weekDue}): ${v.title}');
      }
    }
    for (final t in _controller.tests) {
      if (PregnancyCalculator.statusForDueWeek(
            isCompleted: t.isCompleted,
            dueWeek: t.weekDue,
            currentWeek: _controller.currentWeek,
          ) ==
          ScheduleStatus.overdue) {
        messages.add('Pending Test (Wk ${t.weekDue}): ${t.title}');
      }
    }
    if (messages.isEmpty) return;

    _reminderPopupShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _navKey.currentContext;
      if (ctx == null) return;
      showReminderPopupDialog(
        ctx,
        title: 'Upcoming & Missed Reminders',
        messages: messages,
        onViewAlerts: () => _navigate(3),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isReady =
        _authChecked && (_controller.isLoaded || widget.controller != null);
    final isSignedIn = _currentUser != null;
    final needsOnboarding = isSignedIn && _needsOnboardingAfterSignUp;

    return MaterialApp(
      navigatorKey: _navKey,
      title: 'AntenatalVault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final screens = <Widget>[
            HomeScreen(controller: _controller, onNavigate: _navigate),
            VisitsScreen(controller: _controller),
            TestsScreen(controller: _controller),
            RemindersScreen(controller: _controller),
            VaultScreen(
              controller: _controller,
              userEmail: _currentUser?.email,
              onSignOut: _handleSignOut,
              onDeleteAccount: _handleDeleteAccount,
            ),
          ];

          Widget activeChild;
          if (!isReady) {
            activeChild = const KeyedSubtree(
              key: ValueKey<String>('loading'),
              child: GlassLoadingView(),
            );
          } else if (!isSignedIn) {
            activeChild = KeyedSubtree(
              key: const ValueKey<String>('auth'),
              child: AuthScreen(
                authService: _authService,
                onAuthenticated: _handleAuthenticated,
              ),
            );
          } else if (needsOnboarding) {
            activeChild = KeyedSubtree(
              key: const ValueKey<String>('onboarding'),
              child: OnboardingScreen(
                initialProfile: _controller.profile.copyWith(
                  accountEmail: _controller.profile.accountEmail.isEmpty
                      ? (_currentUser?.email ?? '')
                      : _controller.profile.accountEmail,
                ),
                onComplete: _handleOnboardingComplete,
                onSkip: _handleOnboardingSkip,
              ),
            );
          } else {
            activeChild = KeyedSubtree(
              key: ValueKey<int>(_selectedIndex),
              child: screens[_selectedIndex],
            );
          }

          return GlassBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: activeChild,
              ),
              bottomNavigationBar: isReady && isSignedIn && !needsOnboarding
                  ? GlassBottomBar(
                      selectedIndex: _selectedIndex,
                      onSelected: _navigate,
                      overdueBadge: _controller.totalOverdueCount,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
