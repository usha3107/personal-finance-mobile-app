import 'package:equatable/equatable.dart';

class GoalModel extends Equatable {
  final String id;
  final String userId;
  final String goalName;
  final double targetAmount;
  final double savedAmount;
  final DateTime targetDate;
  final String goalColor;
  final String goalIcon;
  final bool isCompleted;

  const GoalModel({
    required this.id,
    required this.userId,
    required this.goalName,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    required this.goalColor,
    required this.goalIcon,
    this.isCompleted = false,
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      goalName: json['goal_name'] as String,
      targetAmount: (json['target_amount'] as num).toDouble(),
      savedAmount: (json['saved_amount'] as num?)?.toDouble() ?? 0,
      targetDate: DateTime.parse(json['target_date'] as String),
      goalColor: json['goal_color'] as String,
      goalIcon: json['goal_icon'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'goal_name': goalName,
    'target_amount': targetAmount,
    'target_date': targetDate.toIso8601String(),
    'goal_color': goalColor,
    'goal_icon': goalIcon,
  };

  double get percentage => targetAmount > 0 ? (savedAmount / targetAmount * 100).clamp(0, 100) : 0;
  double get remainingAmount => (targetAmount - savedAmount).clamp(0, double.infinity);
  int get daysRemaining => targetDate.difference(DateTime.now()).inDays.clamp(0, 9999);

  @override
  List<Object?> get props => [id, userId, goalName, targetAmount, savedAmount, targetDate, isCompleted];
}
