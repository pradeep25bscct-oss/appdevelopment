import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  final AuthService authService;
  final ValueChanged<AuthUser> onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _isBusy = true;
    });

    AuthResult result;
    if (_isSignUp) {
      if (_passwordCtrl.text != _confirmCtrl.text) {
        setState(() {
          _error = 'Passwords do not match.';
          _isBusy = false;
        });
        return;
      }
      result = await widget.authService.signUp(
        fullName: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    } else {
      result = await widget.authService.signIn(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }

    if (!mounted) return;
    if (result.isSuccess && result.user != null) {
      widget.onAuthenticated(result.user!);
    } else {
      setState(() {
        _error = result.error ?? 'Authentication failed. Please try again.';
        _isBusy = false;
      });
    }
  }

  Future<void> _continueAsGuest() async {
    setState(() {
      _error = null;
      _isBusy = true;
    });
    final user = await widget.authService.continueAsGuest();
    if (!mounted) return;
    widget.onAuthenticated(user);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Brand hero glass badge
                GlassReveal(
                  delayMs: 0,
                  child: Column(
                    children: [
                      GlassCard(
                        borderRadius: 30,
                        padding: const EdgeInsets.all(18),
                        tint: AppColors.rose.withValues(alpha: 0.22),
                        borderColor: AppColors.glassBorder,
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 38,
                          color: AppColors.rose,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'AntenatalVault',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your calm companion for every checkup & test',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Main Frosted Glass Auth Card
                GlassReveal(
                  delayMs: 80,
                  child: GlassCard(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(20),
                    tint: const Color(0x30FFFFFF),
                    borderColor: AppColors.glassBorder,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Segmented Sign In / Sign Up switcher
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.black.withValues(alpha: 0.18),
                            border: Border.all(color: AppColors.glassBorderSoft),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _AuthModeTab(
                                  label: 'Sign In',
                                  selected: !_isSignUp,
                                  onTap: () => setState(() {
                                    _isSignUp = false;
                                    _error = null;
                                  }),
                                ),
                              ),
                              Expanded(
                                child: _AuthModeTab(
                                  label: 'Sign Up',
                                  selected: _isSignUp,
                                  onTap: () => setState(() {
                                    _isSignUp = true;
                                    _error = null;
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Animated form fields
                        AnimatedSize(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          child: Column(
                            children: [
                              if (_isSignUp) ...[
                                TextField(
                                  controller: _nameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Full Name',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                      size: 20,
                                      color: AppColors.rose,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  prefixIcon: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 20,
                                    color: AppColors.mint,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 20,
                                    color: AppColors.amber,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 19,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              if (_isSignUp) ...[
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _confirmCtrl,
                                  obscureText: _obscureConfirm,
                                  decoration: InputDecoration(
                                    labelText: 'Confirm Password',
                                    prefixIcon: const Icon(
                                      Icons.verified_user_outlined,
                                      size: 20,
                                      color: AppColors.lavender,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscureConfirm = !_obscureConfirm,
                                      ),
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.coral.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.coral.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),

                        // Primary Glass CTA Button
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: _isBusy ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.rose,
                              foregroundColor: const Color(0xFF2B2130),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isBusy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Color(0xFF2B2130),
                                    ),
                                  )
                                : Text(
                                    _isSignUp ? 'Create Account' : 'Sign In',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Secondary Guest Demo Option
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: _isBusy ? null : _continueAsGuest,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.glassBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.explore_outlined, size: 18),
                            label: const Text(
                              'Continue as Guest',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Subtle Supabase-ready indicator
                const GlassReveal(
                  delayMs: 160,
                  child: GlassPill(
                    label: 'Local Mode · Ready for Supabase Sync',
                    color: AppColors.mint,
                    icon: Icons.cloud_outlined,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  const _AuthModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? AppColors.rose.withValues(alpha: 0.30)
              : Colors.transparent,
          border: selected
              ? Border.all(color: AppColors.rose.withValues(alpha: 0.65))
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
