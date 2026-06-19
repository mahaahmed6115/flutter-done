import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_model.dart';

class UserService {
  final String baseUrl = "http://10.0.2.2:8089";

  // 1️⃣ جلب بيانات المستخدم النصية
  Future<UserProfileModel?> getUserProfile(String token) async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/User"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      if (res.statusCode == 200) {
        return UserProfileModel.fromJson(jsonDecode(res.body));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 2️⃣ جلب رابط الصورة (لحل مشكلة الـ null في الـ GET العادية)
  Future<String?> getProfileImage(String token) async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/User/me/profile-picture"),
        headers: {"Authorization": "Bearer $token"},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data["profilePictureUrl"];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 3️⃣ تحديث البيانات (تقسيم الاسم لـ firstName و lastName)
  Future<bool> updateUserProfile(String token, Map<String, dynamic> data) async {
    try {
      final res = await http.put(
        Uri.parse("$baseUrl/User/me"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  // 4️⃣ رفع الصورة للسيرفر
  Future<String?> uploadProfilePicture(String token, String path) async {
    try {
      var req = http.MultipartRequest("POST", Uri.parse("$baseUrl/User/me/profile-picture"));
      req.headers["Authorization"] = "Bearer $token";
      req.files.add(await http.MultipartFile.fromPath("profilePicture", path));

      final streamedRes = await req.send();
      final res = await http.Response.fromStream(streamedRes);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(res.body);
        return responseData["profilePictureUrl"];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}