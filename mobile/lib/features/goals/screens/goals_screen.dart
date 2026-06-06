import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/goals_cubit.dart';
import '../widgets/circular_progress_indicator_widget.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../widgets/common/error_state_widget.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});
  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  @override
  void initState() { super.initState(); context.read<GoalsCubit>().loadGoals(); }

  Color _parseColor(String hex) {
    try { return Color(int.parse(hex.replaceFirst('#', '0xFF'))); }
    catch (_) { return AppColors.primary; }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Financial Goals', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<GoalsCubit, GoalsState>(
                  builder: (context, state) {
                    if (state.errorMessage != null && state.goals.isEmpty) {
                      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => context.read<GoalsCubit>().loadGoals());
                    }
                    if (state.goals.isEmpty && !state.isLoading) {
                      return EmptyStateWidget(title: 'No goals yet', subtitle: 'Set a financial goal to start saving', actionLabel: 'Add Goal', onAction: () {});
                    }
                    if (state.isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

                    return ListView.builder(
                      itemCount: state.goals.length,
                      itemBuilder: (context, index) {
                        final goal = state.goals[index];
                        final color = _parseColor(goal.goalColor);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.surfaceLight.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              CircularProgressIndicatorWidget(
                                percentage: goal.percentage,
                                size: 80, strokeWidth: 8,
                                color: color,
                                label: 'saved',
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(goal.goalName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('${formatter.format(goal.savedAmount)} / ${formatter.format(goal.targetAmount)}',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text('${goal.daysRemaining} days remaining', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      height: 36,
                                      child: ElevatedButton(
                                        onPressed: () => _showContributeDialog(goal.id),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: color.withOpacity(0.2),
                                          foregroundColor: color,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: const Text('Add Contribution', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContributeDialog(String goalId) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Add Contribution', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: controller, keyboardType: TextInputType.number, autofocus: true,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Amount', prefixText: '₹ ',
                labelStyle: const TextStyle(color: AppColors.textMuted),
                filled: true, fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text);
                if (amount != null && amount > 0) {
                  context.read<GoalsCubit>().contributeToGoal(goalId, amount);
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
