import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String currencyCode;
  final String? avatarUrl;
  final double monthlyIncome;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.currencyCode,
    this.avatarUrl,
    this.monthlyIncome = 0,
    this.isVerified = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      currencyCode: json['currency_code'] as String? ?? 'INR',
      avatarUrl: json['avatar_url'] as String?,
      monthlyIncome: (json['monthly_income'] as num?)?.toDouble() ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'currency_code': currencyCode,
      'avatar_url': avatarUrl,
      'monthly_income': monthlyIncome,
      'is_verified': isVerified,
    };
  }

  String get firstName => fullName.split(' ').first;

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? currencyCode,
    String? avatarUrl,
    double? monthlyIncome,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      currencyCode: currencyCode ?? this.currencyCode,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  @override
  List<Object?> get props => [id, email, fullName, currencyCode, avatarUrl, monthlyIncome, isVerified];
}
