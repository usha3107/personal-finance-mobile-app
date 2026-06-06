import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubit/profile_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/router/route_names.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() { super.initState(); context.read<ProfileCubit>().loadProfile(); }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profile', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              // User card
              Container(
                width: double.infinity, padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32, backgroundColor: Colors.white24,
                      child: Text(user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.fullName ?? 'User', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(user?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildMenuItem(Icons.analytics_outlined, 'Analytics', () => context.push(kAnalyticsRoute)),
              _buildMenuItem(Icons.file_download_outlined, 'Export Data', () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exporting transactions...')));
              }),
              _buildMenuItem(Icons.fingerprint, 'Biometric Settings', () {}),
              _buildMenuItem(Icons.sync, 'Sync Status', () {}),
              _buildMenuItem(Icons.settings_outlined, 'Settings', () {}),
              const SizedBox(height: 16),
              _buildMenuItem(Icons.logout, 'Sign Out', () {
                context.read<AuthCubit>().logout();
              }, isDestructive: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, VoidCallback onTap, {bool isDestructive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: isDestructive ? AppColors.error : AppColors.textSecondary, size: 22),
            const SizedBox(width: 14),
            Text(label, style: TextStyle(color: isDestructive ? AppColors.error : AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
            const Spacer(),
            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
