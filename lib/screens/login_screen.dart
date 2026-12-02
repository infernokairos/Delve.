import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/vocab_providers.dart';
import '../themes/app_themes.dart';

enum _LoginMode { signIn, signUp, resetPassword }

/// First-screen Firebase Authentication workflow:
/// Sign In, Create Account, Reset Password, Google Sign-In, and offline local entry.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  _LoginMode _mode = _LoginMode.signIn;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(_LoginMode next) {
    ref.read(authProvider.notifier).clearMessages();
    setState(() => _mode = next);
  }

  Future<void> _submit() async {
    final notifier = ref.read(authProvider.notifier);
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty || !email.contains('@')) {
      notifier.setValidationError('Enter a valid email address.');
      return;
    }

    if (_mode == _LoginMode.resetPassword) {
      await notifier.sendPasswordReset(email);
      return;
    }

    if (password.length < 6) {
      notifier.setValidationError('Password must be at least 6 characters.');
      return;
    }

    if (_mode == _LoginMode.signUp) {
      if (password != _confirmCtrl.text) {
        notifier.setValidationError('Passwords do not match.');
        return;
      }
      final ok = await notifier.createAccountWithEmail(
        email: email,
        password: password,
        displayName: _nameCtrl.text.trim(),
      );
      if (ok) {
        await ref.read(delveProvider.notifier).syncWithCloud();
      }
      return;
    }

    final ok = await notifier.signInWithEmail(email, password);
    if (ok) {
      await ref.read(delveProvider.notifier).syncWithCloud();
    }
  }

  Future<void> _signInGoogle() async {
    final ok = await ref.read(authProvider.notifier).signInWithGoogle();
    if (ok) {
      await ref.read(delveProvider.notifier).syncWithCloud();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 880;

    final brandColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text.rich(
          TextSpan(
            text: 'delve',
            style: GoogleFonts.inter(
              fontSize: isWide ? 48 : 38,
              fontWeight: FontWeight.w700,
              letterSpacing: -2.0,
              color: colorScheme.onSurface,
            ),
            children: [
              TextSpan(
                text: '.',
                style: TextStyle(color: colorScheme.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Focused paper-slip vocabulary with spaced 2 • 3 • 5 • 9 day decks.',
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 15.5,
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        if (isWide) ...[
          const SizedBox(height: 28),
          const _FeatureRow(
            icon: Icons.layers_outlined,
            text: '6-word decks synced to your account',
          ),
          const SizedBox(height: 12),
          const _FeatureRow(
            icon: Icons.verified_outlined,
            text: 'Daily deck habit tracker & streak calendar',
          ),
          const SizedBox(height: 12),
          const _FeatureRow(
            icon: Icons.inventory_2_outlined,
            text: 'Archive check after completing Day 9',
          ),
        ],
      ],
    );

    final authCard = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colorScheme.toneSurface(0.08),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_mode != _LoginMode.resetPassword) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: 'Sign in',
                      selected: _mode == _LoginMode.signIn,
                      onTap: () => _switchMode(_LoginMode.signIn),
                    ),
                  ),
                  Expanded(
                    child: _ModeTab(
                      label: 'Create account',
                      selected: _mode == _LoginMode.signUp,
                      onTap: () => _switchMode(_LoginMode.signUp),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
          ] else ...[
            Row(
              children: [
                IconButton(
                  onPressed: () => _switchMode(_LoginMode.signIn),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  tooltip: 'Back to Sign in',
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Reset password',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your email and we will send a Firebase password reset link.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (auth.errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                auth.errorMessage!,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
          if (auth.infoMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                auth.infoMessage!,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
          if (_mode == _LoginMode.signUp) ...[
            TextField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name (optional)',
                hintText: 'Your name',
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: _mode == _LoginMode.resetPassword
                ? TextInputAction.done
                : TextInputAction.next,
            onSubmitted: _mode == _LoginMode.resetPassword
                ? (_) => _submit()
                : null,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'you@example.com',
            ),
          ),
          if (_mode != _LoginMode.resetPassword) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              autofillHints: _mode == _LoginMode.signUp
                  ? const [AutofillHints.newPassword]
                  : const [AutofillHints.password],
              textInputAction: _mode == _LoginMode.signUp
                  ? TextInputAction.next
                  : TextInputAction.done,
              onSubmitted: _mode == _LoginMode.signIn ? (_) => _submit() : null,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Minimum 6 characters',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                  ),
                ),
              ),
            ),
          ],
          if (_mode == _LoginMode.signUp) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _confirmCtrl,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Confirm password',
                hintText: 'Re-enter password',
              ),
            ),
          ],
          if (_mode == _LoginMode.signIn) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: auth.isBusy
                    ? null
                    : () => _switchMode(_LoginMode.resetPassword),
                child: const Text('Forgot password?'),
              ),
            ),
          ] else
            const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: auth.isBusy ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: auth.isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _mode == _LoginMode.signUp
                          ? 'Create account'
                          : _mode == _LoginMode.resetPassword
                              ? 'Send reset link'
                              : 'Sign in',
                    ),
            ),
          ),
          if (_mode != _LoginMode.resetPassword) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: auth.isBusy ? null : _signInGoogle,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.account_circle_outlined, size: 20),
                label: const Text('Continue with Google'),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: auth.isBusy
                  ? null
                  : () => ref.read(authProvider.notifier).continueLocally(),
              child: Text(
                'Continue locally without account',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 940 : 440),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: brandColumn),
                        const SizedBox(width: 48),
                        Expanded(flex: 5, child: authCard),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        brandColumn,
                        const SizedBox(height: 28),
                        authCard,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colorScheme.toneContainer(0.42),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: colorScheme.onSurface.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );
  }
}
