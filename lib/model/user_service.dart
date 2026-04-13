import 'dart:convert';
import 'user_model.dart';
import 'package:http/http.dart' as http;

class UserService {
  // التعديل: تحديث البورت لـ 5278 بناءً على تشغيل السيرفر الأخير
  // التعديل: إضافة سلاش في آخر الرابط لضمان وصول الـ Request للمسار الصح
  final String baseUrl = "http://10.0.2.2:8089/User/";

  // 1. جلب بيانات البروفايل (GET /User)
  // حسب السواجر والكونترولر: الـ GET للمعلومات الكاملة ملوش me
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

  // 2. تحديث البيانات النصية (PUT /User/me)
  // السواجر والكونترولر طالبين me في الـ PUT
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
      // الـ API في UserController بيرجع NoContent (204) لو التحديث نجح
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (e) {
      print("Exception while updating profile: $e");
      return false;
    }
  }

  // 3. رفع الصورة الشخصية (POST /User/me/profile-picture)
  // المسار متوافق مع تعديلات الباك إند الأخيرة
  Future<String?> uploadProfilePicture(String token, String filePath) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/me/profile-picture"),
      );

      request.headers['Authorization'] = 'Bearer $token';
      // التأكد من إرسال الملف باسم 'profilePicture' كما هو متوقع في IUserService
      request.files.add(
        await http.MultipartFile.fromPath('profilePicture', filePath),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);
        return json['profilePictureUrl'];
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
