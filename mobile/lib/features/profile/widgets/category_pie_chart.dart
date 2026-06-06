import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';

class CategoryChartData {
  final String categoryName;
  final double total;
  final String color;
  const CategoryChartData({required this.categoryName, required this.total, required this.color});
}

class CategoryPieChart extends StatelessWidget {
  final List<CategoryChartData> data;
  const CategoryPieChart({super.key, required this.data});

  Color _parseColor(String hex) {
    try { return Color(int.parse(hex.replaceFirst('#', '0xFF'))); }
    catch (_) { return AppColors.primary; }
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 200, child: Center(child: Text('No data', style: TextStyle(color: AppColors.textMuted))));

    final total = data.fold<double>(0, (sum, d) => sum + d.total);

    return SizedBox(
      height: 220,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: data.map((d) {
                  final percentage = total > 0 ? (d.total / total * 100) : 0;
                  return PieChartSectionData(
                    color: _parseColor(d.color),
                    value: d.total,
                    title: '${percentage.toInt()}%',
                    radius: 50,
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.take(5).map((d) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: _parseColor(d.color), borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 6),
                    Text(d.categoryName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
