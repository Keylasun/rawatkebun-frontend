class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
  });

  final int id;
  final String username;
  final String email;
  final String fullName;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: (json['username'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'full_name': fullName,
    };
  }
}
