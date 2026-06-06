import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:go_router/go_router.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/auth_repository.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/validators.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final FormGroup form = FormGroup({
    'full_name': FormControl<String>(validators: [Validators.required, Validators.minLength(2), Validators.maxLength(50)]),
    'email': FormControl<String>(validators: [Validators.required, Validators.email]),
    'password': FormControl<String>(validators: [Validators.required, Validators.minLength(8), AppValidators.passwordStrength]),
    'confirm_password': FormControl<String>(validators: [Validators.required]),
  }, validators: [AppValidators.mustMatch('password', 'confirm_password')]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.paddingLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24)),
                  child: const Icon(Icons.person_add, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 32),
                const Text('Create Account', style: TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Start tracking your finances today', style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
                const SizedBox(height: 36),
                ReactiveForm(
                  formGroup: form,
                  child: Column(
                    children: [
                      _buildField('full_name', 'Full Name', Icons.person_outline, false),
                      const SizedBox(height: 16),
                      _buildField('email', 'Email', Icons.email_outlined, false),
                      const SizedBox(height: 16),
                      _buildField('password', 'Password', Icons.lock_outlined, true),
                      const SizedBox(height: 16),
                      _buildField('confirm_password', 'Confirm Password', Icons.lock_outlined, true),
                      const SizedBox(height: 32),
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return SizedBox(
                            width: double.infinity, height: 56,
                            child: ElevatedButton(
                              onPressed: state.isLoading ? null : () {
                                if (form.valid) {
                                  context.read<AuthCubit>().register(RegisterFormData(
                                    email: form.control('email').value as String,
                                    password: form.control('password').value as String,
                                    fullName: form.control('full_name').value as String,
                                  ));
                                } else { form.markAllAsTouched(); }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 0,
                              ),
                              child: state.isLoading
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ', style: TextStyle(color: AppColors.textMuted)),
                    GestureDetector(
                      onTap: () => context.go(kLoginRoute),
                      child: const Text('Sign In', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String name, String label, IconData icon, bool obscure) {
    return ReactiveTextField(
      formControlName: name, obscureText: obscure,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label, labelStyle: const TextStyle(color: AppColors.textMuted),
        prefixIcon: Icon(icon, color: AppColors.textMuted),
        filled: true, fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.error)),
      ),
    );
  }
}
