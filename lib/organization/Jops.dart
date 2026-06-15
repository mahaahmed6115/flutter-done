import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// استيراد الثوابت (تأكدي من المسارات)
import 'package:hireup/service/ApiConstants.dart';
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
      // معالجة التاريخ ليظهر بشكل جميل YYYY-MM-DD
      postedAt: (json['postedAt'] != null && json['postedAt'].toString().contains('T'))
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

  // --- 2. جلب البيانات من السيرفر ---
  Future<List<PostedJob>> fetchPostedJobs() async {
    final String url = "${ApiConstants.baseUrl}/api/joblistings/posted-jobs";

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          // تصحيح استدعاء التوكن
          'Authorization': 'Bearer ${AppConstants.orgToken}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        // فك تشفير UTF-8 لدعم اللغة العربية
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

  // --- 3. حذف وظيفة ---
  Future<void> deleteJob(int jobId) async {
    final String url = "${ApiConstants.baseUrl}/api/joblistings/$jobId";
    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${AppConstants.orgToken}',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Job deleted successfully"), backgroundColor: Colors.green),
          );
          setState(() {
            _jobsFuture = fetchPostedJobs(); // تحديث القائمة تلقائياً
          });
        }
      } else {
        throw Exception("Failed to delete");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF4F7F5);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        title: Text('Manage My Jobs',
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 20.sp)),
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() { _jobsFuture = fetchPostedJobs(); });
        },
        child: FutureBuilder<List<PostedJob>>(
          future: _jobsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, color: Colors.red, size: 50),
                      SizedBox(height: 10.h),
                      Text("Error: ${snapshot.error}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red)),
                      TextButton(
                        onPressed: () => setState(() => _jobsFuture = fetchPostedJobs()),
                        child: const Text("Try Again"),
                      )
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyState(textPrimary);
            }

            return ListView.builder(
              padding: EdgeInsets.all(20.w),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                return _buildJobCard(snapshot.data![index], isDark, cardColor, textPrimary);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color textPrimary) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_off_outlined, size: 80.sp, color: Colors.grey.withOpacity(0.5)),
          SizedBox(height: 16.h),
          Text("No jobs found in your account.",
              style: TextStyle(color: textPrimary.withOpacity(0.6), fontSize: 16.sp)),
        ],
      ),
    );
  }

  Widget _buildJobCard(PostedJob job, bool isDark, Color cardColor, Color textPrimary) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: isDark ? [] : [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              children: [
                _buildIcon(isDark),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title,
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: textPrimary)),
                      SizedBox(height: 4.h),
                      Text("📅 Posted on: ${job.postedAt}",
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
                    ],
                  ),
                ),
                _buildStatusBadge(job.isActive),
              ],
            ),
          ),
          Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade100),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 18.sp, color: darkGreen),
                    SizedBox(width: 6.w),
                    Text("${job.applicantsCount} Applicants",
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: textPrimary)),
                  ],
                ),
                Row(
                  children: [
                    _actionBtn(Icons.edit_note_rounded, Colors.blue, () {
                      // هنا يمكنك إضافة كود الانتقال لصفحة التعديل
                    }),
                    SizedBox(width: 12.w),
                    _actionBtn(Icons.delete_outline_rounded, Colors.red, () => _confirmDelete(job.id)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this job posting permanently?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                deleteJob(id);
              },
              child: const Text("Delete")
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12.r)
        ),
        child: Icon(icon, color: color, size: 22.sp),
      ),
    );
  }

  Widget _buildIcon(bool isDark) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
          color: isDark ? Colors.white10 : navyColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12.r)
      ),
      child: Icon(Icons.work_rounded, color: isDark ? Colors.tealAccent : navyColor, size: 24.sp),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(isActive ? "Active" : "Closed",
          style: TextStyle(
              color: isActive ? Colors.green : Colors.red,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold
          )),
    );
  }
}