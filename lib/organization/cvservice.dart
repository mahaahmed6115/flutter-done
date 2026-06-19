import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CVClassificationService {
  // حطي هنا الـ IP بتاع السيرفر بتاعك (لو شغال Local هيبقي الـ IP بتاع الجهاز)
  final String baseUrl = "http://10.0.2.2:8000";

  Future<Map<String, dynamic>> uploadCV(File file) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/classify_resume/file/'),
    );

    // إضافة الملف للطلب
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("فشل في تصنيف الملف: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("خطأ في الاتصال بالسيرفر: $e");
    }
  }
}
