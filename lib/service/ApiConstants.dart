class ApiConstants {
  // رابط السيرفر الأساسي
  // لو على Android Emulator: localhost -> 10.0.2.2
  static const String baseUrl = "http://10.0.2.2:8089";

  static const String register = "$baseUrl/Auth/register";

  static const String login = "$baseUrl/Auth";

  static const String forgetPassword = "$baseUrl/Auth/forget-password";

  static const String aiBaseUrl =
      'http://10.0.2.2:8000'; // 10.0.2.2 هو الـ Localhost للمحاكي
}
