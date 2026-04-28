import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../../../shared/widgets/bemaxo_button.dart';
import '../../../shared/widgets/bemaxo_text_field.dart';
import '../../../shared/widgets/bemaxo_snackbar.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_emailCtrl.text.trim().isEmpty) {
      BemaxoSnackbar.error(context, 'Please enter your email');
      return;
    }
    final ok = await ref
        .read(authProvider.notifier)
        .forgotPassword(_emailCtrl.text.trim());
    if (ok && mounted) {
      context.push('/reset-password',
          extra: _emailCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider).status == AuthStatus.loading;
    final colors  = Theme.of(context).colorScheme;

    ref.listen(authProvider, (_, next) {
      if (next.error != null && mounted) {
        BemaxoSnackbar.error(context, next.error!);
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Icon(Icons.lock_reset_outlined,
                size: 48, color: colors.primary),
            const SizedBox(height: 16),
            Text('Forgot Password?',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter your email and we\'ll send you a reset code.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            BemaxoTextField(
              hint:        'Email',
              controller:  _emailCtrl,
              prefixIcon:  Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 24),
            BemaxoButton(
              label:     'Send Reset Code',
              isLoading: loading,
              onTap:     loading ? null : _send,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Back to Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}