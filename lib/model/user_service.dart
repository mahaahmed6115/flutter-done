import 'dart:convert';
import 'user_model.dart';
import 'package:http/http.dart' as http;

class UserService {
  // ملحوظة: لو جربتي من موبايل حقيقي استخدمي الـ IP بتاع جهازك
  final String baseUrl = "http://10.0.2.2:8089/user";

  // 1. جلب بيانات البروفايل (GET /user)
  Future<UserProfileModel?> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return UserProfileModel.fromJson(jsonDecode(response.body));
      } else {
        print("Error fetching profile: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception while fetching profile: $e");
      return null;
    }
  }

  // 2. تحديث البيانات النصية (PUT /user/me)
  Future<bool> updateUserProfile(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/me"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );
      // الـ API بيرجع 204 لو التحديث نجح
      return response.statusCode == 204;
    } catch (e) {
      print("Exception while updating profile: $e");
      return false;
    }
  }

  // 3. رفع الصورة الشخصية (POST /user/me/profile-picture)
  Future<String?> uploadProfilePicture(String token, String filePath) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/me/profile-picture"),
      );

      request.headers['Authorization'] = 'Bearer $token';
      // الـ API مستني الملف في حقل اسمه 'file'
      request.files.add(await http.MultipartFile.fromPath('Image', filePath));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);
        return json['profilePictureUrl']; // هيرجع رابط الصورة الجديد من الـ API
      } else {
        print("Upload failed with status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Exception while uploading image: $e");
      return null;
    }
  }
}
