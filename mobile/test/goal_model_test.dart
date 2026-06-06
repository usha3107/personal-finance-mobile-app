import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/goals/models/goal_model.dart';

void main() {
  group('GoalModel', () {
    test('percentage is calculated correctly', () {
      final goal = GoalModel(
        id: '1',
        userId: 'u1',
        goalName: 'Vacation',
        targetAmount: 100000,
        savedAmount: 40000,
        targetDate: DateTime(2025, 12, 31),
        goalColor: '#6366F1',
        goalIcon: 'flight',
      );

      expect(goal.percentage, 40.0);
    });

    test('remainingAmount is correct', () {
      final goal = GoalModel(
        id: '1',
        userId: 'u1',
        goalName: 'Vacation',
        targetAmount: 100000,
        savedAmount: 40000,
        targetDate: DateTime(2025, 12, 31),
        goalColor: '#6366F1',
        goalIcon: 'flight',
      );

      expect(goal.remainingAmount, 60000);
    });

    test('percentage clamps at 100 when fully saved', () {
      final goal = GoalModel(
        id: '1',
        userId: 'u1',
        goalName: 'Vacation',
        targetAmount: 100000,
        savedAmount: 150000,
        targetDate: DateTime(2025, 12, 31),
        goalColor: '#6366F1',
        goalIcon: 'flight',
      );

      expect(goal.percentage, 100.0);
    });

    test('fromJson creates correct model', () {
      final json = {
        'id': 'goal-1',
        'user_id': 'u1',
        'goal_name': 'New Car',
        'target_amount': 500000,
        'saved_amount': 100000,
        'target_date': '2025-12-31T00:00:00.000Z',
        'goal_color': '#4CAF50',
        'goal_icon': 'car',
        'is_completed': false,
      };

      final goal = GoalModel.fromJson(json);
      expect(goal.goalName, 'New Car');
      expect(goal.targetAmount, 500000);
      expect(goal.savedAmount, 100000);
      expect(goal.isCompleted, false);
    });

    test('toJson produces correct map', () {
      final goal = GoalModel(
        id: '1',
        userId: 'u1',
        goalName: 'Test',
        targetAmount: 50000,
        savedAmount: 10000,
        targetDate: DateTime(2025, 12, 31),
        goalColor: '#6366F1',
        goalIcon: 'star',
      );

      final json = goal.toJson();
      expect(json['goal_name'], 'Test');
      expect(json['target_amount'], 50000);
      expect(json['goal_color'], '#6366F1');
    });

    test('remainingAmount is 0 when fully saved', () {
      final goal = GoalModel(
        id: '1',
        userId: 'u1',
        goalName: 'Test',
        targetAmount: 100000,
        savedAmount: 120000,
        targetDate: DateTime(2025, 12, 31),
        goalColor: '#6366F1',
        goalIcon: 'star',
      );

      expect(goal.remainingAmount, 0);
    });
  });
}
