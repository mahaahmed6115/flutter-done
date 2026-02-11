import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ManageJobsScreen extends StatefulWidget {
  const ManageJobsScreen({super.key});

  @override
  State<ManageJobsScreen> createState() => _ManageJobsScreenState();
}

class _ManageJobsScreenState extends State<ManageJobsScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف الألوان بناءً على المود
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: isDark ? 0 : 0.5,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark ? Colors.white : navyColor,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Manage My Jobs',
          style: TextStyle(
            color: isDark ? Colors.white : navyColor,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(20.w),
        itemCount: 5,
        itemBuilder: (context, index) {
          return _buildJobManagementCard(
            title: index == 0 ? 'Senior Flutter Developer' : 'UI/UX Designer',
            applicants: index == 0 ? '45' : '12',
            status: index % 2 == 0 ? 'Active' : 'Expired',
            date: 'Posted 2 days ago',
            isDark: isDark,
            cardColor: cardColor,
            textPrimary: textPrimary,
          );
        },
      ),
    );
  }

  Widget _buildJobManagementCard({
    required String title,
    required String applicants,
    required String status,
    required String date,
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
  }) {
    bool isActive = status == 'Active';

    return Container(
      margin: EdgeInsets.only(bottom: 18.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white10
                        : navyColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Icon(
                    Icons.work_rounded,
                    color: isDark ? const Color(0xFF35CA60) : navyColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        date,
                        style: TextStyle(
                          color: isDark ? Colors.white38 : Colors.grey,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF35CA60).withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isActive ? const Color(0xFF35CA60) : Colors.red,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? Colors.white10 : Colors.grey.shade200,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      color: isDark ? Colors.white38 : Colors.grey,
                      size: 18.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '$applicants Applicants',
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _buildActionButton(
                      Icons.edit_note_rounded,
                      Colors.blue,
                      isDark,
                    ),
                    SizedBox(width: 10.w),
                    _buildActionButton(
                      Icons.delete_outline_rounded,
                      Colors.red,
                      isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, bool isDark) {
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20.sp),
    );
  }
}
