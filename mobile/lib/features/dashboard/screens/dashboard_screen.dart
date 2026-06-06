import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/dashboard_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../transactions/widgets/transaction_list_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../widgets/charts/spending_line_chart.dart';
import '../../../widgets/common/shimmer_loader.dart';
import '../../../widgets/common/error_state_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state.errorMessage != null) {
            return ErrorStateWidget(message: state.errorMessage!, onRetry: () => context.read<DashboardCubit>().loadDashboard());
          }

          return RefreshIndicator(
            onRefresh: () => context.read<DashboardCubit>().loadDashboard(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.paddingMD),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Greeting
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Hello, ${authState.user?.firstName ?? 'User'} 👋',
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(DateFormat('EEEE, d MMMM').format(DateTime.now()),
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                                ],
                              ),
                              CircleAvatar(
                                radius: 24, backgroundColor: AppColors.surfaceLight,
                                child: Text(authState.user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Total Balance Card
                          state.isLoading
                              ? const ShimmerLoader(height: 160, width: double.infinity)
                              : Container(
                                  width: double.infinity, padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
                                      const SizedBox(height: 8),
                                      Text(formatter.format(state.totalBalance), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          _buildSummaryChip('Income', formatter.format(state.totalIncome), AppColors.income),
                                          const SizedBox(width: 16),
                                          _buildSummaryChip('Expense', formatter.format(state.totalExpense), AppColors.expense),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                          const SizedBox(height: 24),

                          // Accounts
                          const Text('Accounts', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          state.isLoading
                              ? const ShimmerLoader(height: 90, width: double.infinity)
                              : SizedBox(
                                  height: 100,
                                  child: state.accounts.isEmpty
                                      ? const Center(child: Text('No accounts yet', style: TextStyle(color: AppColors.textMuted)))
                                      : ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: state.accounts.length,
                                          itemBuilder: (context, index) {
                                            final account = state.accounts[index];
                                            Color color;
                                            try { color = Color(int.parse(account.color.replaceFirst('#', '0xFF'))); }
                                            catch (_) { color = AppColors.primary; }
                                            return Container(
                                              width: 150, margin: const EdgeInsets.only(right: 12),
                                              padding: const EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: AppColors.surface,
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(color: color.withOpacity(0.3)),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(children: [
                                                    Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                                      child: Icon(Icons.account_balance, color: color, size: 16)),
                                                    const SizedBox(width: 8),
                                                    Expanded(child: Text(account.accountName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                                  ]),
                                                  Text(formatter.format(account.balance), style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                ),
                          const SizedBox(height: 24),

                          // Spending Chart
                          const Text('Weekly Spending', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          state.isLoading
                              ? const ShimmerLoader(height: 200, width: double.infinity)
                              : SpendingLineChart(data: _generateSpendingData(state)),
                          const SizedBox(height: 24),

                          // Recent Transactions
                          const Text('Recent Transactions', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          if (state.isLoading)
                            ...List.generate(3, (_) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: const ShimmerLoader(height: 72, width: double.infinity),
                            ))
                          else if (state.recentTransactions.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: Text('No transactions yet', style: TextStyle(color: AppColors.textMuted))),
                            )
                          else
                            ...state.recentTransactions.map((txn) => TransactionListItem(
                              transaction: txn,
                              onTap: () {},
                              onDelete: () {},
                            )),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<SpendingDataPoint> _generateSpendingData(DashboardState state) {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      final dayTxns = state.recentTransactions.where((t) =>
        t.isExpense &&
        t.transactionDate.year == date.year &&
        t.transactionDate.month == date.month &&
        t.transactionDate.day == date.day
      );
      final amount = dayTxns.fold<double>(0, (sum, t) => sum + t.amount);
      return SpendingDataPoint(date: date, amount: amount);
    });
  }

  Widget _buildSummaryChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(label == 'Income' ? Icons.arrow_downward : Icons.arrow_upward, color: color, size: 14),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
