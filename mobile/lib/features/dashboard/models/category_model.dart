import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final String id;
  final String userId;
  final String categoryName;
  final String categoryType;
  final String color;
  final String icon;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.categoryName,
    required this.categoryType,
    required this.color,
    required this.icon,
    this.isDefault = false,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryName: json['category_name'] as String,
      categoryType: json['category_type'] as String,
      color: json['color'] as String,
      icon: json['icon'] as String,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'category_name': categoryName,
    'category_type': categoryType,
    'color': color,
    'icon': icon,
  };

  bool get isIncome => categoryType == 'income';
  bool get isExpense => categoryType == 'expense';

  @override
  List<Object?> get props => [id, userId, categoryName, categoryType, color, icon, isDefault];
}
