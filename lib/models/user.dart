class User {
  final int userId;
  final String username;
  final String email;
  final String fullName;
  final String? phone;
  final String status;
  final String createdAt;

  User({
    required this.userId,
    required this.username,
    required this.email,
    required this.fullName,
    this.phone,
    required this.status,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: int.parse(map['user_id'].toString()),
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      fullName: map['full_name'] ?? '',
      phone: map['phone'],
      status: map['status'] ?? 'active',
      createdAt: map['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'status': status,
      'created_at': createdAt,
    };
  }

  Map<String, dynamic> toRegisterMap() {
    return {
      'username': username,
      'email': email,
      'password': '', // Password will be handled separately
      'full_name': fullName,
      'phone': phone,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'full_name': fullName,
      'phone': phone,
      'email': email,
    };
  }

}

class LoginRequest {
  final String username;
  final String password;

  LoginRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
    };
  }
}

class LoginResponse {
  final String message;
  final String token;
  final User user;
  final String expiresAt;

  LoginResponse({
    required this.message,
    required this.token,
    required this.user,
    required this.expiresAt,
  });

  factory LoginResponse.fromMap(Map<String, dynamic> map) {
    return LoginResponse(
      message: map['message'] ?? '',
      token: map['token'] ?? '',
      user: User.fromMap(map['user'] ?? {}),
      expiresAt: map['expires_at'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'token': token,
      'user': user.toMap(),
      'expires_at': expiresAt,
    };
  }
}

class UserStatistics {
  final int totalBorrows;
  final int currentBorrows;
  final int completedBorrows;
  final int overdueBorrows;

  UserStatistics({
    required this.totalBorrows,
    required this.currentBorrows,
    required this.completedBorrows,
    required this.overdueBorrows,
  });

  factory UserStatistics.fromMap(Map<String, dynamic> map) {
    return UserStatistics(
      totalBorrows: int.parse(map['total_borrows'].toString()),
      currentBorrows: int.parse(map['current_borrows'].toString()),
      completedBorrows: int.parse(map['completed_borrows'].toString()),
      overdueBorrows: int.parse(map['overdue_borrows'].toString()),
    );
  }
}
