import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/model/job_model.dart';
// تأكدي من ضبط مسار الاستيراد الخاص بصفحة HomeDisable لديكِ
import 'HomeDisable.dart';

class AccessibleSavedJobsScreen extends StatefulWidget {
  const AccessibleSavedJobsScreen({super.key});

  @override
  State<AccessibleSavedJobsScreen> createState() => _AccessibleSavedJobsScreenState();
}

class _AccessibleSavedJobsScreenState extends State<AccessibleSavedJobsScreen> {
  // القائمة التي يتم عرضها (محلية فقط)
  List<Job> savedJobs = [];

  // دالة الحذف المحلية
  void _removeFromSaved(int index) {
    setState(() {
      savedJobs.removeAt(index);
    });

    // رسالة تأكيد للمستخدم
    _showAccessibleSnackBar("Job removed from saved list");
  }

  void _showAccessibleSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Saved Jobs", style: TextStyle(color: Colors.black, fontSize: 22.sp, fontWeight: FontWeight.w900)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: 30.sp),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeDisable()),
                  (route) => false,
            );
          },
        ),
      ),
      body: savedJobs.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: EdgeInsets.all(20.r),
        itemCount: savedJobs.length,
        itemBuilder: (context, index) => _buildAccessibleCard(savedJobs[index], index),
      ),
    );
  }

  Widget _buildAccessibleCard(Job job, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(job.title, style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: Colors.black)),
          SizedBox(height: 8.h),
          Text(job.companyName, style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade700)),
          SizedBox(height: 15.h),
          ElevatedButton.icon(
            onPressed: () => _removeFromSaved(index),
            icon: Icon(Icons.bookmark_remove, size: 24.sp),
            label: Text("Remove from Saved", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 60.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border, size: 100.sp, color: Colors.grey.shade400),
          SizedBox(height: 20.h),
          Text("No saved jobs", style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}