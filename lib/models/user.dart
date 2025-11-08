import 'dart:convert';

class User {
  String email;
  String password;
  String userType; // "admin" ou "common"
  String turma;

  User({
    required this.email,
    required this.password,
    required this.userType,
    required this.turma,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'password': password,
      'userType': userType,
      'turma': turma,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      userType: map['userType'] ?? 'common',
      turma: map['turma'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}