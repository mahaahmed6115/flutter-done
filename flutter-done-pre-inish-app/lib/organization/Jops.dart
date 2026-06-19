import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/organization/organizationJobdetails.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/service/ApiConstants.dart';
import 'package:hireup/organization/candaite.dart';
import '../constant.dart';

// --- 1. Data Model ---
class PostedJob {
  final int id;
  final String title;
  final String postedAt;
  final bool isActive;
  final int applicantsCount;

  PostedJob({
    required this.id,
    required this.title,
    required this.postedAt,
    required this.isActive,
    required this.applicantsCount,
  });

  factory PostedJob.fromJson(Map<String, dynamic> json) {
    return PostedJob(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      postedAt:
          (json['postedAt'] != null &&
              json['postedAt'].toString().contains('T'))
          ? json['postedAt'].toString().split('T')[0]
          : (json['postedAt'] ?? ''),
      isActive: json['isActive'] ?? false,
      applicantsCount: json['applicantsCount'] ?? 0,
    );
  }
}

class ManageJobsScreen extends StatefulWidget {
  const ManageJobsScreen({super.key});

  @override
  State<ManageJobsScreen> createState() => _ManageJobsScreenState();
}

class _ManageJobsScreenState extends State<ManageJobsScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);

  Future<List<PostedJob>>? _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = fetchPostedJobs();
  }

  Future<List<PostedJob>> fetchPostedJobs() async {
    final String url = "${ApiConstants.baseUrl}/api/joblistings/posted-jobs";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        List jsonResponse = json.decode(decodedBody);
        return jsonResponse.map((job) => PostedJob.fromJson(job)).toList();
      } else {
        throw Exception('Failed to load jobs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Connection Error: $e');
    }
  }

  Future<void> deleteJob(int jobId) async {
    final String url = "${ApiConstants.baseUrl}/api/joblistings/$jobId";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (mounted) {
          setState(() {
            _jobsFuture = fetchPostedJobs();
          });
        }
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        title: Text(
          'Manage My Jobs',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<PostedJob>>(
        future: _jobsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return const Center(child: Text("No jobs found."));

          return ListView.builder(
            padding: EdgeInsets.all(20.w),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final job = snapshot.data![index];
              return GestureDetector(
                onTap: () {
                  // هنا التأكد من استدعاء الكلاس الصحيح
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => orgJobDetailsScreen(jobId: job.id),
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.work_rounded, color: navyColor, size: 40.sp),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              "${job.applicantsCount} Applicants",
                              style: TextStyle(color: darkGreen),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteJob(job.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
