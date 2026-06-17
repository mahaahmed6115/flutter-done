import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/service/ApiConstants.dart';

class orgJobDetailsScreen extends StatefulWidget {
  final int jobId;
  const orgJobDetailsScreen({super.key, required this.jobId});

  @override
  State<orgJobDetailsScreen> createState() => _orgJobDetailsScreenState();
}

class _orgJobDetailsScreenState extends State<orgJobDetailsScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);

  Future<Map<String, dynamic>>? _jobDetailsFuture;

  @override
  void initState() {
    super.initState();
    _jobDetailsFuture = fetchJobDetails();
  }

  Future<Map<String, dynamic>> fetchJobDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/api/joblistings/${widget.jobId}"),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to load job details');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: Text(
          "Manage Job",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: navyColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _jobDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: navyColor));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error loading details"));
          }

          final job = snapshot.data!;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // هيدر ملون بشكل انسيابي
              Container(
                padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 30.h),
                decoration: BoxDecoration(
                  color: navyColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40.r),
                    bottomRight: Radius.circular(40.r),
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 35.r,
                      backgroundColor: Colors.white12,
                      child: Icon(
                        Icons.business,
                        size: 40.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Text(
                      job['title'] ?? "Job Title",
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Job ID: #${widget.jobId}",
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),

              // جسم الصفحة بـ Card نظيف
              Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoCard(
                      "Job Description",
                      job['description'] ?? "No description.",
                    ),
                    SizedBox(height: 15.h),
                    _buildInfoCard(
                      "Requirements",
                      job['requirements'] ?? "No requirements.",
                    ),

                    SizedBox(height: 30.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionBtn(
                            "Edit Job",
                            navyColor,
                            Icons.edit,
                          ),
                        ),
                        SizedBox(width: 15.w),
                        Expanded(
                          child: _buildActionBtn(
                            "Close Job",
                            Colors.redAccent,
                            Icons.lock_outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            content,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(String text, Color color, IconData icon) {
    return ElevatedButton.icon(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(vertical: 14.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      icon: Icon(icon, color: Colors.white),
      label: Text(
        text,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
