import 'package:material_ui/material_ui.dart';

import 'providers/vault_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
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
  });

  final VaultController? controller;
  final AuthService? authService;
  final AuthUser? initialUser;
  final bool skipInitialAuthRestore;

  @override
  State<AntenatalVaultApp> createState() => _AntenatalVaultAppState();
}

class _AntenatalVaultAppState extends State<AntenatalVaultApp> {
  late final VaultController _controller;
  late final AuthService _authService;
  late final bool _ownsController;

  AuthUser? _currentUser;
  bool _authChecked = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? VaultController();
    _authService = widget.authService ?? AuthService();
    _currentUser = widget.initialUser;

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
    if (!mounted) return;
    setState(() {
      _currentUser = results[1] as AuthUser?;
      _authChecked = true;
    });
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

  Future<void> _handleAuthenticated(AuthUser user) async {
    if (!user.isGuest && user.fullName.trim().isNotEmpty) {
      await _controller.updateProfile(
        _controller.profile.copyWith(motherName: user.fullName.trim()),
      );
    }
    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _selectedIndex = 0;
    });
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _authChecked && (_controller.isLoaded || widget.controller != null);
    final isSignedIn = _currentUser != null;

    return MaterialApp(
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
              bottomNavigationBar: isReady && isSignedIn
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
