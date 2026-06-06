import 'package:equatable/equatable.dart';

class AccountModel extends Equatable {
  final String id;
  final String userId;
  final String accountName;
  final String accountType;
  final double balance;
  final String color;
  final String icon;
  final bool isPrimary;
  final DateTime? createdAt;

  const AccountModel({
    required this.id,
    required this.userId,
    required this.accountName,
    required this.accountType,
    this.balance = 0,
    required this.color,
    required this.icon,
    this.isPrimary = false,
    this.createdAt,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      accountName: json['account_name'] as String,
      accountType: json['account_type'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      color: json['color'] as String,
      icon: json['icon'] as String,
      isPrimary: json['is_primary'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'account_name': accountName,
    'account_type': accountType,
    'balance': balance,
    'color': color,
    'icon': icon,
    'is_primary': isPrimary,
  };

  @override
  List<Object?> get props => [id, userId, accountName, accountType, balance, color, icon, isPrimary];
}
