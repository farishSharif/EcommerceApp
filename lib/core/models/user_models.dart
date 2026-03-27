class UserDataModel {
  String userId, firstName, lastName, email;
  String role;
  bool isBlocked;

  UserDataModel({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.role = 'user',
    this.isBlocked = false,
  });

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel(
      userId: json['id'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      isBlocked: json['is_blocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': userId,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'role': role,
    'is_blocked': isBlocked,
  };
}
