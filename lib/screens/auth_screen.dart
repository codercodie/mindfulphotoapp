import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/auth_store.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isCreatingAccount = false;
  bool _passwordVisible = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final authStore = ref.read(authStoreProvider.notifier);

    if (_isCreatingAccount) {
      await authStore.createAccount(
        email: _emailController.text,
        password: _passwordController.text,
        username: _usernameController.text,
        displayName: _displayNameController.text,
      );
      return;
    }

    await authStore.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _toggleMode(bool createAccount) {
    setState(() {
      _isCreatingAccount = createAccount;
    });

    ref.read(authStoreProvider.notifier).clearError();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStoreProvider);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          children: [
            Text(
              'Mymo',
              style: text.screenTitle.copyWith(
                fontSize: 30,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'For my moments',
              style: text.appBody.copyWith(
                color: colors.onSurface.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.large,
                border: Border.all(
                  color: colors.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeButton(
                      label: 'Log in',
                      selected: !_isCreatingAccount,
                      onTap: () => _toggleMode(false),
                    ),
                  ),
                  Expanded(
                    child: _ModeButton(
                      label: 'Create account',
                      selected: _isCreatingAccount,
                      onTap: () => _toggleMode(true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _isCreatingAccount
                  ? _CreateAccountFields(
                      key: const ValueKey('create'),
                      emailController: _emailController,
                      passwordController: _passwordController,
                      usernameController: _usernameController,
                      displayNameController: _displayNameController,
                      passwordVisible: _passwordVisible,
                      onPasswordVisibilityChanged: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                      onSubmitted: _submit,
                    )
                  : _LoginFields(
                      key: const ValueKey('login'),
                      emailController: _emailController,
                      passwordController: _passwordController,
                      passwordVisible: _passwordVisible,
                      onPasswordVisibilityChanged: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                      onSubmitted: _submit,
                    ),
            ),
            if (authState.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: AppRadius.medium,
                ),
                child: Text(
                  authState.errorMessage!,
                  style: text.appBody.copyWith(color: colors.onErrorContainer),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: authState.isLoading ? null : _submit,
              icon: authState.isLoading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : Icon(
                      _isCreatingAccount
                          ? Icons.person_add_alt_1_outlined
                          : Icons.login_outlined,
                    ),
              label: Text(
                _isCreatingAccount ? 'Create your account' : 'Log in',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Prototype auth for now. Later this can plug into AWS Cognito without changing the flow.',
              textAlign: TextAlign.center,
              style: text.meta.copyWith(
                color: colors.onSurface.withValues(alpha: 0.58),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginFields extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool passwordVisible;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onSubmitted;

  const _LoginFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.passwordVisible,
    required this.onPasswordVisibilityChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return _AuthCard(
      children: [
        _AuthTextField(
          controller: emailController,
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        _AuthTextField(
          controller: passwordController,
          label: 'Password',
          icon: Icons.lock_outline,
          obscureText: !passwordVisible,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmitted(),
          suffixIcon: IconButton(
            onPressed: onPasswordVisibilityChanged,
            icon: Icon(
              passwordVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ),
      ],
    );
  }
}

class _CreateAccountFields extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController usernameController;
  final TextEditingController displayNameController;
  final bool passwordVisible;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onSubmitted;

  const _CreateAccountFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.usernameController,
    required this.displayNameController,
    required this.passwordVisible,
    required this.onPasswordVisibilityChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return _AuthCard(
      children: [
        _AuthTextField(
          controller: displayNameController,
          label: 'Display name',
          icon: Icons.badge_outlined,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        _AuthTextField(
          controller: usernameController,
          label: 'Username',
          icon: Icons.alternate_email,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        _AuthTextField(
          controller: emailController,
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        _AuthTextField(
          controller: passwordController,
          label: 'Password',
          icon: Icons.lock_outline,
          obscureText: !passwordVisible,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmitted(),
          suffixIcon: IconButton(
            onPressed: onPasswordVisibilityChanged,
            icon: Icon(
              passwordVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthCard extends StatelessWidget {
  final List<Widget> children;

  const _AuthCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.large,
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.08)),
      ),
      child: Column(children: children),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        labelText: label,
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.medium,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primary : Colors.transparent,
          borderRadius: AppRadius.medium,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: text.label.copyWith(
            color: selected ? colors.onPrimary : colors.onSurface,
          ),
        ),
      ),
    );
  }
}
