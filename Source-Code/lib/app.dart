import 'package:material_ui/material_ui.dart';

import 'providers/vault_controller.dart';
import 'screens/home_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/tests_screen.dart';
import 'screens/vault_screen.dart';
import 'screens/visits_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/glass_widgets.dart';

class AntenatalVaultApp extends StatefulWidget {
  const AntenatalVaultApp({super.key, this.controller});

  final VaultController? controller;

  @override
  State<AntenatalVaultApp> createState() => _AntenatalVaultAppState();
}

class _AntenatalVaultAppState extends State<AntenatalVaultApp> {
  late final VaultController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? VaultController();
    if (_ownsController) {
      _controller.load();
    }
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

  @override
  Widget build(BuildContext context) {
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
            VaultScreen(controller: _controller),
          ];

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
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: _controller.isLoaded || widget.controller != null
                    ? KeyedSubtree(
                        key: ValueKey<int>(_selectedIndex),
                        child: screens[_selectedIndex],
                      )
                    : const KeyedSubtree(
                        key: ValueKey<String>('loading'),
                        child: GlassLoadingView(),
                      ),
              ),
              bottomNavigationBar: _controller.isLoaded || widget.controller != null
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
