import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:telecom_app/core/constants/app_colors.dart';
import 'package:telecom_app/core/constants/app_dimensions.dart';
import 'package:telecom_app/core/constants/app_strings.dart';
import 'package:telecom_app/core/routing/route_names.dart';
import 'package:telecom_app/core/utils/validators.dart';
import 'package:telecom_app/core/widgets/tc_button.dart';
import 'package:telecom_app/core/widgets/tc_snackbar.dart';
import 'package:telecom_app/core/widgets/tc_text_field.dart';
import 'package:telecom_app/features/auth/domain/auth_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authNotifierProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;

    if (success) {
      context.go(RouteNames.feed);
    } else {
      final error = ref.read(authNotifierProvider).error;
      TcSnackbar.error(context, error ?? AppStrings.genericError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingLG),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.cell_tower,
                      size: 44,
                      color: AppColors.primary,
                    ),
                  ).animate().fadeIn(duration: 500.ms).scale(
                        begin: const Offset(0.8, 0.8),
                      ),
                  const SizedBox(height: AppDimensions.paddingMD),

                  // Title
                  Text(
                    AppStrings.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                  ).animate().fadeIn(delay: 200.ms, duration: 500.ms),

                  const SizedBox(height: 4),
                  Text(
                    AppStrings.appSlogan,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).animate().fadeIn(delay: 300.ms, duration: 500.ms),

                  const SizedBox(height: AppDimensions.paddingXL),

                  // Email
                  TcTextField(
                    label: AppStrings.email,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.email,
                  ).animate().fadeIn(delay: 400.ms, duration: 400.ms).slideX(
                        begin: -0.1,
                        end: 0,
                      ),

                  const SizedBox(height: AppDimensions.paddingMD),

                  // Password
                  TcTextField(
                    label: AppStrings.password,
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.lock_outlined,
                    validator: Validators.password,
                    onEditingComplete: _login,
                  ).animate().fadeIn(delay: 500.ms, duration: 400.ms).slideX(
                        begin: -0.1,
                        end: 0,
                      ),

                  const SizedBox(height: AppDimensions.paddingLG),

                  // Login button
                  TcButton(
                    text: AppStrings.login,
                    onPressed: _login,
                    isLoading: authState.isLoading,
                  ).animate().fadeIn(delay: 600.ms, duration: 400.ms),

                  const SizedBox(height: AppDimensions.paddingMD),

                  // Register link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.noAccount,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.go(RouteNames.register),
                        child: const Text(
                          AppStrings.registerHere,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 700.ms, duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
