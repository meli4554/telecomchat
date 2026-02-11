import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:telecom_app/core/constants/app_dimensions.dart';
import 'package:telecom_app/core/constants/app_strings.dart';
import 'package:telecom_app/core/routing/route_names.dart';
import 'package:telecom_app/core/utils/validators.dart';
import 'package:telecom_app/core/widgets/tc_button.dart';
import 'package:telecom_app/core/widgets/tc_snackbar.dart';
import 'package:telecom_app/core/widgets/tc_text_field.dart';
import 'package:telecom_app/features/auth/domain/auth_state.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _cityController = TextEditingController();
  final _companyController = TextEditingController();

  String _selectedState = AppStrings.states.first;
  String _selectedSpecialty = AppStrings.specialties.first;

  int _currentStep = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authNotifierProvider.notifier).register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          city: _cityController.text.trim(),
          state_: _selectedState,
          specialty: _selectedSpecialty,
          company: _companyController.text.trim(),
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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RouteNames.login),
        ),
        title: const Text(AppStrings.register),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Stepper(
            currentStep: _currentStep,
            onStepContinue: () {
              if (_currentStep < 2) {
                setState(() => _currentStep++);
              } else {
                _register();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep--);
              }
            },
            controlsBuilder: (context, details) {
              final isLast = _currentStep == 2;
              return Padding(
                padding: const EdgeInsets.only(top: AppDimensions.paddingMD),
                child: Row(
                  children: [
                    Expanded(
                      child: TcButton(
                        text: isLast ? AppStrings.register : 'Próximo',
                        onPressed: details.onStepContinue,
                        isLoading: isLast && authState.isLoading,
                      ),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: AppDimensions.paddingSM),
                      Expanded(
                        child: TcButton(
                          text: 'Voltar',
                          isOutlined: true,
                          onPressed: details.onStepCancel,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
            steps: [
              // Step 1 - Personal info
              Step(
                title: const Text('Dados Pessoais'),
                subtitle: const Text('Nome, e-mail e telefone'),
                isActive: _currentStep >= 0,
                state: _currentStep > 0
                    ? StepState.complete
                    : StepState.indexed,
                content: Column(
                  children: [
                    TcTextField(
                      label: AppStrings.name,
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.person_outlined,
                      validator: Validators.required,
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),
                    TcTextField(
                      label: AppStrings.email,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.email_outlined,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),
                    TcTextField(
                      label: AppStrings.phone,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.phone_outlined,
                      validator: Validators.phone,
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms),
              ),

              // Step 2 - Location & work
              Step(
                title: const Text('Trabalho'),
                subtitle: const Text('Cidade, estado e especialidade'),
                isActive: _currentStep >= 1,
                state: _currentStep > 1
                    ? StepState.complete
                    : StepState.indexed,
                content: Column(
                  children: [
                    TcTextField(
                      label: AppStrings.city,
                      controller: _cityController,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.location_city_outlined,
                      validator: Validators.required,
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),

                    // State dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedState,
                      decoration: InputDecoration(
                        labelText: AppStrings.state,
                        prefixIcon: const Icon(Icons.map_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMD),
                        ),
                      ),
                      items: AppStrings.states
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedState = v);
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),

                    // Specialty dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSpecialty,
                      decoration: InputDecoration(
                        labelText: AppStrings.specialty,
                        prefixIcon: const Icon(Icons.work_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMD),
                        ),
                      ),
                      isExpanded: true,
                      items: AppStrings.specialties
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedSpecialty = v);
                        }
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),

                    TcTextField(
                      label: '${AppStrings.company} (opcional)',
                      controller: _companyController,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.business_outlined,
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms),
              ),

              // Step 3 - Password
              Step(
                title: const Text('Senha'),
                subtitle: const Text('Crie sua senha'),
                isActive: _currentStep >= 2,
                content: Column(
                  children: [
                    TcTextField(
                      label: AppStrings.password,
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.lock_outlined,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: AppDimensions.paddingMD),
                    TcTextField(
                      label: AppStrings.confirmPassword,
                      controller: _confirmPasswordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      prefixIcon: Icons.lock_outlined,
                      validator: Validators.confirmPassword(
                          _passwordController.text),
                      onEditingComplete: _register,
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMD),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppStrings.hasAccount,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: () => context.go(RouteNames.login),
                child: const Text(
                  AppStrings.loginHere,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
