import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/job_model.dart';

class JobService {
  static const String baseUrl = 'http://10.0.2.2:8089/api/joblistings';

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    // تنظيف التوكن: لو كان التوكن متخزن فيه "Bearer " هنشيلها عشان ما تتكررش
    final cleanToken = token.startsWith('Bearer ')
        ? token.replaceFirst('Bearer ', '')
        : token;

    // طباعة للتحقق من الشكل النهائي للهيدرز
    print("DEBUG_HEADERS: Authorization: Bearer $cleanToken");

    return {
      "Authorization": "Bearer $cleanToken",
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
  }

  static Future<List<Job>> getFeaturedJobs() async {
    try {
      final url = Uri.parse('$baseUrl/featured');
      final headers = await _getHeaders();

      final res = await http.get(url, headers: headers);

      print("DEBUG_STATUS: ${res.statusCode}");
      print("DEBUG_RESPONSE: ${res.body}");

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Job.fromJson(e)).toList();
      } else {
        print("Featured Jobs Error: ${res.statusCode} - ${res.body}");
      }
    } catch (e) {
      print("Error: $e");
    }
    return [];
  }

  static Future<List<Job>> getPopularJobs() async {
    try {
      final url = Uri.parse('$baseUrl/popular');
      final headers = await _getHeaders();
      final res = await http.get(url, headers: headers);

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Job.fromJson(e)).toList();
      } else {
        // تم إضافة الـ body هنا للتحقق من تفاصيل الخطأ كما طلبتِ
        print("Popular Jobs Error: ${res.statusCode} - ${res.body}");
      }
    } catch (e) {
      print("Error: $e");
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getJobDetails(int id) async {
    try {
      final url = Uri.parse('$baseUrl/$id');
      final headers = await _getHeaders();
      final res = await http.get(url, headers: headers);

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (e) {
      print("Error fetching job details: $e");
    }
    return null;
  }
}
