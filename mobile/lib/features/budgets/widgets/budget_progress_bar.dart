import 'package:flutter/material.dart';

class BudgetProgressBar extends StatefulWidget {
  final double spent;
  final double limit;
  final double alertThreshold;

  const BudgetProgressBar({
    super.key,
    required this.spent,
    required this.limit,
    required this.alertThreshold,
  });

  @override
  State<BudgetProgressBar> createState() => _BudgetProgressBarState();
}

class _BudgetProgressBarState extends State<BudgetProgressBar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    final percentage = widget.limit > 0 ? (widget.spent / widget.limit).clamp(0.0, 1.0) : 0.0;
    _animation = Tween<double>(begin: 0, end: percentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant BudgetProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spent != widget.spent || oldWidget.limit != widget.limit) {
      final percentage = widget.limit > 0 ? (widget.spent / widget.limit).clamp(0.0, 1.0) : 0.0;
      _animation = Tween<double>(begin: _animation.value, end: percentage).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColor(double percentage) {
    final percent = percentage * 100;
    if (percent >= widget.alertThreshold) {
      return const Color(0xFFF44336); // red
    } else if (percent >= 60) {
      return const Color(0xFFFF9800); // orange
    } else {
      return const Color(0xFF4CAF50); // green
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final color = _getColor(_animation.value);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: _animation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.8)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
