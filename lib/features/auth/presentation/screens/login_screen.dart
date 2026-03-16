import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/widgets/animated_entrance.dart';
import 'package:upskil_ai/core/widgets/upskil_logo.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:upskil_ai/features/auth/presentation/widgets/social_auth_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).signInWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    ref.listen(authNotifierProvider, (_, next) {
      if (next.hasError) {
        final msg = next.error?.toString() ?? 'Sign-in failed';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: AnimatedEntrance.staggered(
                children: [
                  const SizedBox(height: 32),
                  // Brand mark
                  const Center(
                    child: UpSkilLogoFull(markSize: 32, fontSize: 18),
                  ),
                  const SizedBox(height: 40),
                  // Heading
                  Text(
                    'Welcome back',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to continue learning',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  // Email field
                  AuthTextField(
                    label: 'Email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        v == null || !v.contains('@') ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 16),
                  // Password field
                  AuthTextField(
                    label: 'Password',
                    controller: _passwordCtrl,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _signIn(),
                    validator: (v) =>
                        v == null || v.length < 6 ? 'Min 6 characters' : null,
                  ),
                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {}, // TODO: forgot password flow
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Sign In button
                  ElevatedButton(
                    onPressed: isLoading ? null : _signIn,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Sign In'),
                  ),
                  const SizedBox(height: 24),
                  // Or divider
                  const _OrDivider(),
                  const SizedBox(height: 24),
                  // Social auth
                  SocialAuthButton(
                    label: 'Continue with Google',
                    icon: const Icon(Icons.g_mobiledata, size: 24),
                    isLoading: isLoading,
                    onPressed: () =>
                        ref.read(authNotifierProvider.notifier).signInWithGoogle(),
                  ),
                  const SizedBox(height: 12),
                  SocialAuthButton(
                    label: 'Continue with Apple',
                    icon: const Icon(Icons.apple, size: 24),
                    isLoading: isLoading,
                    onPressed: () =>
                        ref.read(authNotifierProvider.notifier).signInWithApple(),
                  ),
                  const SizedBox(height: 12),
                  SocialAuthButton(
                    label: 'Continue with GitHub',
                    icon: const Icon(Icons.code, size: 24),
                    isLoading: isLoading,
                    onPressed: () =>
                        ref.read(authNotifierProvider.notifier).signInWithGitHub(),
                  ),
                  const SizedBox(height: 32),
                  // Sign up link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.signup),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.border, thickness: 0.5),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const Expanded(
          child: Divider(color: AppColors.border, thickness: 0.5),
        ),
      ],
    );
  }
}
