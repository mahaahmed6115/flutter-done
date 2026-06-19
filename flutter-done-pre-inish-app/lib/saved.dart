import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/homepage.dart';
import 'package:hireup/model/job_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SavedJobsScreen extends StatefulWidget {
  const SavedJobsScreen({super.key});

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  bool _isProcessing = false;

  // 🌟 تحديث الدالة لتمرير الـ userId المفروم في الـ Query Parameter
  Future<void> _removeFromSaved(int index, int jobId, bool isDark) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');
      final String? userId = prefs.getString('userId'); // 🌟 جلب الـ userId

      if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
        _showSnackBar('جلسة العمل منتهية، يرجى إعادة تسجيل الدخول', Colors.red);
        return;
      }

      // 🌟 الرابط المحدث بناءً على مواصفات الـ Swagger الخاص بكِ لـ Unsave
      final url = Uri.parse('http://10.0.2.2:8089/api/joblistings/$jobId/unsave?userId=$userId');

      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          savedJobs.removeAt(index);
        });
        _showSnackBar('Removed from Saved', isDark ? const Color(0xFF333333) : const Color(0xFF1A1D3D));
      } else {
        _showSnackBar('فشل إلغاء الحفظ: ${response.statusCode}', Colors.red);
      }
    } catch (e) {
      _showSnackBar('حدث خطأ في الاتصال بالخادم: $e', Colors.red);
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F9);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0.5,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: textColor,
            size: 20.w,
          ),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Homepage()),
            );
          },
        ),
        title: Text(
          'Saved Jobs',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _isProcessing,
        child: savedJobs.isEmpty
            ? _buildEmptyState(textColor)
            : ListView.builder(
          padding: EdgeInsets.all(20.w),
          itemCount: savedJobs.length,
          itemBuilder: (context, index) {
            final job = savedJobs[index];
            return _buildSavedJobCard(job, index, cardColor, textColor, isDark);
          },
        ),
      ),
    );
  }

  Widget _buildSavedJobCard(
      Job job, int index, Color cardColor, Color textColor, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          job.companyLogoUrl != null
              ? Image.network(
            job.companyLogoUrl!.replaceFirst('localhost', '10.0.2.2'),
            width: 50.w,
            height: 50.h,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.business, color: Colors.grey, size: 50.w),
          )
              : Icon(Icons.business, color: Colors.grey, size: 50.w),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  job.companyName,
                  style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  job.location ?? "Remote / Not Specified",
                  style: TextStyle(
                    color: const Color(0xFF5E8D5E),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  job.salaryDisplay,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.bookmark, color: Colors.yellow, size: 28.r),
            onPressed: () => _removeFromSaved(index, job.id, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: 80.r,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 20.h),
          Text(
            'Your list is empty',
            style: TextStyle(
              color: textColor,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Saved jobs will appear here.',
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}