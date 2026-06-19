import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthServiceLogin {
  static const String baseUrl = "http://10.0.2.2:8089";

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/Auth"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
          "firstName": "", // إرسال حقل فارغ كما يتوقع السيرفر
          "lastName": ""   // إرسال حقل فارغ كما يتوقع السيرفر
        }),
      );

      // طباعة الـ Response للتأكد مما يرجعه السيرفر فعلياً
      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        String token = data["token"];

        // حفظ التوكن في ذاكرة الهاتف
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        return {
          "success": true,
          "token": token,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "بيانات الدخول غير صحيحة"
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "خطأ في الشبكة: تأكد من تشغيل السيرفر"
      };
    }
  }
}