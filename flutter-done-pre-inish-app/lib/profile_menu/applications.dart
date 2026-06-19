import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart'; // ستحتاجين لإضافة حزمة intl في pubspec.yaml لتنسيق التاريخ

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  List<dynamic> _applications = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchApplications();
  }

  // دالة جلب البيانات من الـ API
  Future<void> _fetchApplications() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');
      final String? userId = prefs.getString('userId');

      if (token == null || userId == null) {
        setState(() {
          _errorMessage = "جلسة العمل منتهية، يرجى إعادة تسجيل الدخول.";
          _isLoading = false;
        });
        return;
      }

      // بناء رابط الـ API وتمرير الـ userId كـ Path Parameter
      final url = Uri.parse('http://10.0.2.2:8089/api/JobApplications/track-my-apps/$userId');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _applications = json.decode(response.body);
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        setState(() {
          _errorMessage = "غير مصرح لك بالدخول (401)";
          _isLoading = false;
        });
      } else if (response.statusCode == 403) {
        setState(() {
          _errorMessage = "ليس لديك الصلاحية لعرض هذه البيانات (403)";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "حدث خطأ غير متوقع: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "تأكد من اتصالك بالإنترنت: $e";
        _isLoading = false;
      });
    }
  }

  // دالة مساعدة لتحديد لون الحالة القادمة من السيرفر
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xff35CA60);
      case 'pending':
        return Colors.orange;
      case 'under review':
        return Colors.blue;
      case 'rejected':
        return Colors.redAccent;
      case 'withdrawn':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  // دالة مساعدة لتنسيق تاريخ السيرفر ليكون مقروءاً
  String _formatDate(String dateStr) {
    try {
      DateTime dateTime = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(dateTime); // مثال: 19 Jun 2026
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const Color primaryGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

    final Color scaffoldBg = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color primaryTextColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180.h,
            pinned: true,
            elevation: 0,
            backgroundColor: darkGreen,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20.sp),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                "My Applications",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18.sp),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [darkGreen, primaryGreen],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 80.sp,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
              ),
            ),
          ),

          // عرض المحتوى بناءً على حالة الـ API
          SliverPadding(
            padding: EdgeInsets.all(20.w),
            sliver: _isLoading
                ? const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: primaryGreen)),
            )
                : _errorMessage != null
                ? SliverFillRemaining(
              child: Center(child: Text(_errorMessage!, style: TextStyle(color: Colors.red, fontSize: 16.sp))),
            )
                : _applications.isEmpty
                ? SliverFillRemaining(
              child: Center(child: Text("No applications submitted yet.", style: TextStyle(color: primaryTextColor, fontSize: 16.sp))),
            )
                : SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  // إضافة زر البحث عن وظائف أسفل القائمة
                  if (index == _applications.length) {
                    return Padding(
                      padding: EdgeInsets.only(top: 15.h),
                      child: _buildGradientButton("Find More Jobs", darkGreen, primaryGreen),
                    );
                  }

                  final app = _applications[index];
                  final statusColor = _getStatusColor(app['status'] ?? 'Pending');

                  return _buildApplicationCard(
                    companyName: "Company Partner", // يمكنك استبدالها باسم الشركة إذا كان متوفراً في الـ Object القادم من السيرفر
                    jobTitle: app['jobTitle'] ?? 'Unknown Role',
                    status: app['status'] ?? 'Pending',
                    date: _formatDate(app['appliedAt'] ?? ''),
                    logo: Icons.business, // أصبحت الأيقونة موحدة للشركات بشكل احترافي
                    statusColor: statusColor,
                    cardColor: cardColor,
                    textColor: primaryTextColor,
                    subTextColor: secondaryTextColor,
                  );
                },
                childCount: _applications.length + 1, // +1 من أجل زر الـ Button في النهاية
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationCard({
    required String companyName,
    required String jobTitle,
    required String status,
    required String date,
    required IconData logo,
    required Color statusColor,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 55.w,
            height: 55.h,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Icon(logo, color: statusColor, size: 28.sp),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jobTitle,
                  style: TextStyle(color: textColor, fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4.h),
                Text(
                  companyName,
                  style: TextStyle(color: subTextColor, fontSize: 14.sp),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 12.sp, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                date,
                style: TextStyle(color: Colors.grey, fontSize: 11.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradientButton(String text, Color dark, Color light) {
    return Container(
      width: double.infinity,
      height: 55.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        gradient: LinearGradient(colors: [dark, light]),
        boxShadow: [
          BoxShadow(
            color: light.withOpacity(0.3),
            blurRadius: 10.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
      ),
    );
  }
}