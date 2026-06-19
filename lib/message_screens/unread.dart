import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UnreadMessagesScreen extends StatelessWidget {
  const UnreadMessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // تعريف متغيرات الألوان للدارك مود
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFB);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final subTextColor = isDark ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor, // استخدام اللون المتغير للخلفية
      appBar: AppBar(
        backgroundColor: cardColor, // الـ AppBar يتبع لون الكارت
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: textColor, // لون السهم يتغير مع الثيم
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Unread Messages',
          style: TextStyle(
            color: textColor, // لون النص الأساسي
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildUnreadTile(
            'Google',
            'Are you available for an intervi...',
            '11:45 am',
            4,
            'assets/images/search.png',
            cardColor, // تمرير لون الكارت
            textColor, // تمرير لون النص
            subTextColor, // تمرير لون النص الفرعي
          ),
          _buildUnreadTile(
            'HP',
            'We are looking forward to takin...',
            '10:20 am',
            1,
            'assets/images/hpp.png',
            cardColor,
            textColor,
            subTextColor,
          ),
          _buildUnreadTile(
            'Erik John',
            'We are looking for a web develo...',
            '11:45 am',
            7,
            'assets/images/preson1.png',
            cardColor,
            textColor,
            subTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildUnreadTile(
    String name,
    String sub,
    String time,
    int unread,
    String imagePath,
    Color cardColor, // باراميتر جديد
    Color textColor, // باراميتر جديد
    Color subTextColor, // باراميتر جديد
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: cardColor, // استخدام لون الكارت الديناميكي
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 55.w,
            height: 55.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {},
              ),
              color: Colors.grey.shade200,
            ),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: textColor, // لون الاسم
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(
                        color: const Color(
                          0xFF5E8D5E,
                        ), // اللون الأخضر ثابت لأنه براند
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: subTextColor, // لون نص الرسالة الفرعي
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5E8D5E),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        '$unread',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
}
