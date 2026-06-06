import 'package:flutter/material.dart';
import '../widgets/monthly_bar_chart.dart';
import '../widgets/category_pie_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Demo data - in production this comes from API
    final monthlyData = [
      const MonthlyChartData(month: 'Jan', income: 50000, expense: 35000),
      const MonthlyChartData(month: 'Feb', income: 55000, expense: 40000),
      const MonthlyChartData(month: 'Mar', income: 52000, expense: 38000),
      const MonthlyChartData(month: 'Apr', income: 48000, expense: 42000),
      const MonthlyChartData(month: 'May', income: 60000, expense: 45000),
      const MonthlyChartData(month: 'Jun', income: 58000, expense: 36000),
    ];

    final categoryData = [
      const CategoryChartData(categoryName: 'Food & Dining', total: 12000, color: '#FF6B6B'),
      const CategoryChartData(categoryName: 'Transportation', total: 8000, color: '#4ECDC4'),
      const CategoryChartData(categoryName: 'Shopping', total: 6000, color: '#45B7D1'),
      const CategoryChartData(categoryName: 'Entertainment', total: 4000, color: '#96CEB4'),
      const CategoryChartData(categoryName: 'Utilities', total: 3000, color: '#DDA0DD'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
        title: const Text('Analytics', style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Highest Category', 'Food & Dining', Icons.restaurant, AppColors.expense)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Daily Average', '₹1,200', Icons.trending_down, AppColors.warning)),
              ],
            ),
            const SizedBox(height: 12),
            _buildSummaryCard('Savings Rate', '32%', Icons.savings, AppColors.income),
            const SizedBox(height: 24),

            // Monthly Income vs Expense
            const Text('Income vs Expense', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Last 6 months', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
              child: MonthlyBarChart(data: monthlyData),
            ),
            const SizedBox(height: 24),

            // Category Breakdown
            const Text('Category Breakdown', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Current month expenses', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
              child: CategoryPieChart(data: categoryData),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          )),
        ],
      ),
    );
  }
}
