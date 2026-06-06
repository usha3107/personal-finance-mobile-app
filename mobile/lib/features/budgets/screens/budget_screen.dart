import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/budgets_cubit.dart';
import '../widgets/budget_progress_bar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../widgets/common/error_state_widget.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  @override
  void initState() { super.initState(); context.read<BudgetsCubit>().loadBudgets(); }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBudgetDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Budgets', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<BudgetsCubit, BudgetsState>(
                  builder: (context, state) {
                    if (state.errorMessage != null && state.budgets.isEmpty) {
                      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => context.read<BudgetsCubit>().loadBudgets());
                    }
                    if (state.budgets.isEmpty && !state.isLoading) {
                      return EmptyStateWidget(title: 'No budgets', subtitle: 'Create a budget to track your spending', actionLabel: 'Add Budget', onAction: _showAddBudgetDialog);
                    }
                    if (state.isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

                    return ListView.builder(
                      itemCount: state.budgets.length,
                      itemBuilder: (context, index) {
                        final budget = state.budgets[index];
                        Color catColor;
                        try { catColor = Color(int.parse((budget.categoryColor ?? '#6366F1').replaceFirst('#', '0xFF'))); }
                        catch (_) { catColor = AppColors.primary; }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.surfaceLight.withOpacity(0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: catColor.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                                    child: Icon(Icons.pie_chart, color: catColor, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(budget.budgetName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                                      Text(budget.categoryName ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                    ],
                                  )),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(8)),
                                    child: Text('${budget.daysRemaining}d left', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              BudgetProgressBar(spent: budget.spentAmount, limit: budget.amountLimit, alertThreshold: budget.alertThreshold),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Spent: ${formatter.format(budget.spentAmount)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                  Text('Remaining: ${formatter.format(budget.remainingAmount)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ],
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

  void _showAddBudgetDialog() {
    // Simple bottom sheet for adding budgets
    showModalBottomSheet(
      context: context, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Add Budget form coming soon', style: TextStyle(color: AppColors.textPrimary)),
      ),
    );
  }
}
