/// Тело запроса POST /api/user/login.
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

/// Тело запроса POST /api/user/registration.
/// `role` намеренно не передаётся — публичная регистрация создаёт только USER.
class RegisterRequest {
  const RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
  });

  final String username;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
      };
}
