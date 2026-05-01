import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/job_model.dart';

class JobService {
  static const String baseUrl = 'http://10.0.2.2:8089/api/joblistings';

  static Future<List<Job>> getFeaturedJobs() async {
    final res = await http.get(Uri.parse('$baseUrl/featured'));
    final List data = jsonDecode(res.body);
    return data.map((e) => Job.fromJson(e)).toList();
  }

  static Future<List<Job>> getPopularJobs() async {
    final res = await http.get(Uri.parse('$baseUrl/popular'));
    final List data = jsonDecode(res.body);
    return data.map((e) => Job.fromJson(e)).toList();
  }

  /// ✅ تفاصيل وظيفة واحدة
  static Future<Map<String, dynamic>> getJobDetails(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/$id'));
    return jsonDecode(res.body);
  }
}
