
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/input_validator.dart';
import '../../../../core/utils/toast_utils.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../data/models/auth_model.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return GradientScaffold(
      isDarkMode: isDarkMode,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AnimatedLogo(icon: Icons.location_on).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 48),
            Text(
              'Welcome back',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
            const SizedBox(height: 8),
            Text(
              'Login to continue',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 32),
            AuthFormField(
              controller: _emailController,
              labelText: 'Email',
              hintText: 'your@email.com',
              prefixIcon: Icons.email_outlined,
              validator: InputValidator.validateEmail,
              keyboardType: TextInputType.emailAddress,
            ).animate().fadeIn(delay: 500.ms),
            const SizedBox(height: 16),
            AuthFormField(
              controller: _passwordController,
              labelText: 'Password',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
              validator: InputValidator.validatePassword,
            ).animate().fadeIn(delay: 600.ms),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: Text(
                  'Forgot password?',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 650.ms),
            const SizedBox(height: 24),
            BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthError) {
                  ToastUtils.showError(state.message);
                } else if (state is AuthSuccess) {
                  ToastUtils.showSuccess('Login successful!');
                  context.go('/home');
                }
              },
              builder: (context, state) {
                return AnimatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      context.read<AuthBloc>().add(
                        LoginEvent(
                          AuthModel(
                            email: _emailController.text,
                            password: _passwordController.text,
                          ),
                        ),
                      );
                    }
                  },
                  isLoading: state is AuthLoading,
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms);
              },
            ),
            const SizedBox(height: 24),
            const DividerWithText().animate().fadeIn(delay: 750.ms),
            const SizedBox(height: 24),
            const NavigationRow(
              text: 'Don\'t have an account? ',
              buttonText: 'Sign Up',
              route: '/register',
            ).animate().fadeIn(delay: 800.ms),
          ],
        ),
      ),
    );
  }
}