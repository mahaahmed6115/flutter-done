import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/service/ApiConstants.dart';

// موديل المتقدم
class Candidate {
  final int id;
  final String applicantName;
  final String appliedJobTitle;
  final String matchScore;
  final String status;

  Candidate({
    required this.id,
    required this.applicantName,
    required this.appliedJobTitle,
    required this.matchScore,
    required this.status,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      id: json['id'] ?? 0,
      applicantName: json['applicantName'] ?? 'Unknown',
      appliedJobTitle: json['appliedJobTitle'] ?? 'No Job Title',
      matchScore: json['matchScore'] ?? '0%',
      status: json['status'] ?? 'New',
    );
  }
}

class CandidatesScreen extends StatefulWidget {
  final int jobId; // استلام الـ ID الخاص بالوظيفة
  const CandidatesScreen({super.key, required this.jobId});

  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  final Color lightGreen = const Color(0xFF35CA60);

  Future<List<Candidate>>? _candidatesFuture;

  @override
  void initState() {
    super.initState();
    _candidatesFuture = fetchCandidates();
  }

  Future<List<Candidate>> fetchCandidates() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final url =
        "${ApiConstants.baseUrl}/api/joblistings/${widget.jobId}/applicants";

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );

    // طباعة الرد للتأكد من سبب الخطأ في التيرمنال
    print("Candidates API Response (${response.statusCode}): ${response.body}");

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
      return jsonResponse.map((c) => Candidate.fromJson(c)).toList();
    } else {
      throw Exception('Failed to load candidates: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: isDark ? 0 : 0.5,
        title: Text(
          'Applicants',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Candidate>>(
        future: _candidatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  "Error: ${snapshot.error}",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No applicants yet"));
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final candidate = snapshot.data![index];
              return _buildCandidateCard(
                name: candidate.applicantName,
                role: candidate.appliedJobTitle,
                match: candidate.matchScore,
                status: candidate.status,
                isDark: isDark,
                cardColor: cardColor,
                textPrimary: textPrimary,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCandidateCard({
    required String name,
    required String role,
    required String match,
    required String status,
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
  }) {
    bool isShortlisted = status == 'Shortlisted';
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                ),
              ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: navyColor.withOpacity(0.1),
            child: Text(name[0], style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                Text(
                  role,
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                isShortlisted
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: isShortlisted ? lightGreen : Colors.orange,
                size: 22.sp,
              ),
              Text(
                status,
                style: TextStyle(
                  color: lightGreen,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
