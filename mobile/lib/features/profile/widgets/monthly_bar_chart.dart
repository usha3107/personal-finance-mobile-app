import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';

class MonthlyChartData {
  final String month;
  final double income;
  final double expense;
  const MonthlyChartData({required this.month, required this.income, required this.expense});
}

class MonthlyBarChart extends StatelessWidget {
  final List<MonthlyChartData> data;
  const MonthlyBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 200, child: Center(child: Text('No data', style: TextStyle(color: AppColors.textMuted))));

    final maxY = data.fold<double>(0, (max, d) {
      final m = d.income > d.expense ? d.income : d.expense;
      return m > max ? m : max;
    }) * 1.2;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY > 0 ? maxY : 100,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final label = rodIndex == 0 ? 'Income' : 'Expense';
                return BarTooltipItem('$label\n₹${rod.toY.toStringAsFixed(0)}', const TextStyle(color: Colors.white, fontSize: 12));
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(data[idx].month, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(toY: e.value.income, color: AppColors.income, width: 12, borderRadius: BorderRadius.circular(4)),
                BarChartRodData(toY: e.value.expense, color: AppColors.expense, width: 12, borderRadius: BorderRadius.circular(4)),
              ],
              barsSpace: 4,
            );
          }).toList(),
        ),
      ),
    );
  }
}
