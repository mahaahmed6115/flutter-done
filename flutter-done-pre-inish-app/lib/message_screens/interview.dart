import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InterviewScreen extends StatelessWidget {
  const InterviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // تعريف متغيرات الألوان للدارك مود
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFB);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final subTextColor = isDark ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor, // استخدام لون الخلفية المتغير
      appBar: AppBar(
        backgroundColor: cardColor, // الـ AppBar يتبع لون الكارت
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: textColor, // لون السهم يتغير مع الثيم
            size: 20.w,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Job Interviews',
          style: TextStyle(
            color: textColor, // لون النص الأساسي
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildInterviewCard(
            context,
            'Google',
            'Senior Flutter Developer',
            'Today, 02:00 PM',
            'Online - Google Meet',
            'assets/images/search.png',
            Colors.blue,
            cardColor, // تمرير لون الكارت
            textColor, // تمرير لون النص
            subTextColor, // تمرير لون النص الفرعي
          ),
          _buildInterviewCard(
            context,
            'HP',
            'Mobile App Engineer',
            'Tomorrow, 10:00 AM',
            'At Company Office',
            'assets/images/hpp.png',
            Colors.indigo,
            cardColor,
            textColor,
            subTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInterviewCard(
    BuildContext context,
    String company,
    String role,
    String time,
    String location,
    String img,
    Color accentColor,
    Color cardColor, // باراميتر جديد
    Color textColor, // باراميتر جديد
    Color subTextColor, // باراميتر جديد
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: cardColor, // استخدام لون الكارت الديناميكي
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.all(16.w),
            leading: Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                image: DecorationImage(
                  image: AssetImage(img),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            title: Text(
              company,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
                color: textColor, // لون اسم الشركة
              ),
            ),
            subtitle: Text(
              role,
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
            trailing: Icon(
              Icons.videocam_outlined,
              color: Colors.grey,
              size: 22.sp,
            ),
          ),
          Divider(
            height: 1.h,
            thickness: 1.h,
            color: Colors.grey.withOpacity(0.2),
          ), // تعديل لون الفاصل
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: subTextColor, // لون الوقت والتاريخ
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8D5E).withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Join Now',
                    style: TextStyle(
                      color: const Color(0xFF5E8D5E),
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
