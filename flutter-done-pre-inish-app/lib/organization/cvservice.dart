import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:http_parser/http_parser.dart'; // لتحديد نوع الملف بدقة

class CVClassificationService {
  // تأكد إن البورت 9000 مفتوح على السيرفر، وإنك بتستخدم Emulator مش موبايل حقيقي
  final String baseUrl = "http://10.0.2.2:9000";

  Future<Map<String, dynamic>> uploadCV(File file) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/classify_resume/file/'),
      );

      // 1. استخراج صيغة الملف (pdf أو docx)
      String extension = file.path.split('.').last.toLowerCase();
      String contentType = 'application/pdf'; // الافتراضي

      if (extension == 'docx') {
        contentType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      }

      // 2. إضافة الملف مع تحديد الـ Content-Type عشان الـ FastAPI
      request.files.add(
        await http.MultipartFile.fromPath(
          'file', // الاسم المطابق للـ Swagger
          file.path,
          contentType: MediaType.parse(contentType),
        ),
      );

      // 3. إرسال الطلب مع وضع حد أقصى للانتظار (Timeout) 30 ثانية
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );

      var response = await http.Response.fromStream(streamedResponse);

      // 4. قراءة الاستجابة
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 422) {
        // خطأ الـ Validation الشهير في FastAPI
        print("FastAPI Validation Error: ${response.body}");
        throw Exception("السيرفر رفض الملف، تأكد من الصيغة (PDF/DOCX)");
      } else {
        throw Exception("فشل في تصنيف الملف: ${response.statusCode}\n${response.body}");
      }
    } catch (e) {
      // لو حصل Timeout أو السيرفر مش مقروء هيجيب الـ Error هنا فوراً والـ UI هيفك التعليق
      throw Exception("خطأ في الاتصال بالسيرفر: $e");
    }
  }
}