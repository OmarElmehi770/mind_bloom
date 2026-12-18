import '../../domain/entities/app_user.dart';

/// Wire format for a user, mirroring the future REST payload.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.createdAt,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now().toUtc(),
      );

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'createdAt': createdAt.toIso8601String(),
      };

  AppUser toEntity() => AppUser(
        id: id,
        fullName: fullName,
        email: email,
        phone: phone,
        createdAt: createdAt,
      );
}

/// Response of login/register endpoints.
class AuthResponseModel {
  const AuthResponseModel({required this.token, required this.user});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final rawUser = (json['mother'] ?? json['user']) as Map<String, dynamic>;
    return AuthResponseModel(
      token: json['token'] as String,
      user: UserModel.fromJson(rawUser),
    );
  }

  final String token;
  final UserModel user;

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}
