import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // 1. استيراد المكتبة

// استيراد الثوابت والصفحات الأخرى
import 'package:hireup/service/ApiConstants.dart';
import 'package:hireup/organization/Jops.dart';
import 'package:hireup/organization/candaite.dart';
import 'package:hireup/organization/companymenu.dart';
import 'package:hireup/organization/post.dart';
import '../constant.dart';

// --- 1. Data Models ---
class CompanyHomeModel {
  final String companyName;
  final String? companyLogoUrl;
  final int activeJobsCount;
  final int totalApplicantsCount;
  final List<RecentApplicant> recentApplicants;

  CompanyHomeModel({
    required this.companyName,
    this.companyLogoUrl,
    required this.activeJobsCount,
    required this.totalApplicantsCount,
    required this.recentApplicants,
  });

  factory CompanyHomeModel.fromJson(Map<String, dynamic> json) {
    return CompanyHomeModel(
      companyName: json['companyName'] ?? json['name'] ?? 'HireUP Business',
      companyLogoUrl: json['companyLogoUrl'] ?? json['logoUrl'],
      activeJobsCount: json['activeJobsCount'] ?? 0,
      totalApplicantsCount: json['totalApplicantsCount'] ?? 0,
      recentApplicants:
          (json['recentApplicants'] as List?)
              ?.map((i) => RecentApplicant.fromJson(i))
              .toList() ??
          [],
    );
  }
}

class RecentApplicant {
  final int id;
  final String applicantName;
  final String? applicantProfilePictureUrl;
  final String appliedJobTitle;
  final String appliedAt;

  RecentApplicant({
    required this.id,
    required this.applicantName,
    this.applicantProfilePictureUrl,
    required this.appliedJobTitle,
    required this.appliedAt,
  });

  factory RecentApplicant.fromJson(Map<String, dynamic> json) {
    return RecentApplicant(
      id: json['id'] ?? 0,
      applicantName: json['applicantName'] ?? 'Unknown',
      applicantProfilePictureUrl: json['applicantProfilePictureUrl'],
      appliedJobTitle: json['appliedJobTitle'] ?? '',
      appliedAt: json['appliedAt'] ?? '',
    );
  }
}

// --- 2. Main Widget ---
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  int _currentIndex = 0;

  Future<CompanyHomeModel>? _homeDataFuture;

  @override
  void initState() {
    super.initState();
    // 2. استدعاء جلب البيانات عند تشغيل الصفحة
    _homeDataFuture = fetchHomeData();
  }

  // 3. ميثود جلب البيانات مع إدارة التوكن تلقائياً
  Future<CompanyHomeModel> fetchHomeData() async {
    final String apiUrl = "${ApiConstants.baseUrl}/api/Company/home";

    try {
      // الحصول على التوكن المخزن في الجهاز
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString(
        'token',
      ); // تأكد أن الاسم مطابق لما في صفحة الـ Login

      if (token == null || token.isEmpty) {
        throw Exception('Token not found. Please login again.');
      }

      final response = await http
          .get(
            Uri.parse(apiUrl),
            headers: {
              'Authorization': 'Bearer $token', // إرسال التوكن تلقائياً
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        return CompanyHomeModel.fromJson(jsonDecode(decodedBody));
      } else if (response.statusCode == 401) {
        throw Exception('Session expired (401). Please login again.');
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Connection Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);

    final List<Widget> screens = [
      _buildFutureWrapper(isDark, bgColor, cardColor, textPrimary),
      const ManageJobsScreen(),
      // ملاحظة: الـ CandidatesScreen تتطلب jobId، لذا هنا تم استدعاؤها افتراضياً أو تحتاج منطق اختيار الوظيفة
      const Center(child: Text("Select a job to view candidates")),
      const Center(child: Text("Notifications")),
      const Center(child: Text("Settings")),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: screens[_currentIndex],
      bottomNavigationBar: _buildBottomBar(isDark, cardColor),
    );
  }

  Widget _buildFutureWrapper(
    bool isDark,
    Color bgColor,
    Color cardColor,
    Color textPrimary,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        // تحديث البيانات عند السحب لأسفل
        setState(() {
          _homeDataFuture = fetchHomeData();
        });
      },
      child: FutureBuilder<CompanyHomeModel>(
        future: _homeDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0C7779)),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        "Error: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _homeDataFuture = fetchHomeData()),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(child: Text("No Data Found"));
          }

          return _buildHomeContent(
            isDark,
            bgColor,
            cardColor,
            textPrimary,
            snapshot.data!,
          );
        },
      ),
    );
  }

  Widget _buildHomeContent(
    bool isDark,
    Color bgColor,
    Color cardColor,
    Color textPrimary,
    CompanyHomeModel data,
  ) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 35.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1A1A1A), const Color(0xFF003D46)]
                    : [navyColor, const Color(0xFF2A2E5D)],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recruitment Dashboard 👋',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            data.companyName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => CompanyMenu.show(context),
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white24,
                        backgroundImage:
                            (data.companyLogoUrl != null &&
                                data.companyLogoUrl!.isNotEmpty)
                            ? NetworkImage(data.companyLogoUrl!)
                            : const AssetImage('assets/images/Ellipse.png')
                                  as ImageProvider,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 35.h),
                Row(
                  children: [
                    _buildQuickStat(
                      '${data.activeJobsCount}',
                      'Jobs',
                      Icons.work_outline,
                    ),
                    SizedBox(width: 15.w),
                    _buildQuickStat(
                      '${data.totalApplicantsCount}',
                      'Applicants',
                      Icons.people_outline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  'Post New Job',
                  textPrimary,
                  hasSeeAll: false,
                ),
                SizedBox(height: 16.h),
                _buildPostJobBanner(context),
                SizedBox(height: 32.h),
                _buildSectionHeader('Recent Applicants', textPrimary),
                SizedBox(height: 16.h),
                if (data.recentApplicants.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text("No applicants yet"),
                    ),
                  )
                else
                  ...data.recentApplicants.map(
                    (applicant) => _buildApplicantItem(
                      applicant.applicantName,
                      applicant.appliedJobTitle,
                      applicant.appliedAt.contains('T')
                          ? applicant.appliedAt.split('T')[0]
                          : applicant.appliedAt,
                      cardColor,
                      textPrimary,
                      isDark,
                      applicant.applicantProfilePictureUrl,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(bool isDark, Color cardColor) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black45 : Colors.black12,
            blurRadius: 10,
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: isDark ? const Color(0xFF0C7779) : darkGreen,
        backgroundColor: cardColor,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() {
          _currentIndex = index;
          // التعديل: عند الضغط على أي تاب، نقوم بتحديث البيانات فوراً
          _homeDataFuture = fetchHomeData();
        }),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_rounded),
            label: 'Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_rounded),
            label: 'Candidates',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_rounded),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24.sp),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostJobBanner(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const post()),
        );
        if (result == true) {
          setState(() {
            _homeDataFuture = fetchHomeData();
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF005461), Color(0xFF0C7779)],
          ),
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Post a Vacancy 🚀',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Icon(Icons.add_circle_outline, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicantItem(
    String name,
    String role,
    String time,
    Color cardColor,
    Color textPrimary,
    bool isDark,
    String? img,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: isDark
            ? []
            : [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: navyColor.withOpacity(0.1),
            backgroundImage: (img != null && img.isNotEmpty)
                ? NetworkImage(img)
                : null,
            child: (img == null || img.isEmpty)
                ? Text(name[0], style: TextStyle(color: navyColor))
                : null,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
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
          Text(
            time,
            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    Color textPrimary, {
    bool hasSeeAll = true,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        if (hasSeeAll)
          const Text('View All', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
