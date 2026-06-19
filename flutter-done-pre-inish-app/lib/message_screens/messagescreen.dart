import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/message_screens/archive.dart';
import 'package:hireup/message_screens/interview.dart';
import 'package:hireup/message_screens/unread.dart';

import '../Homepage.dart';

// القوائم العامة لضمان الربط الفعلي
List<Map<String, dynamic>> companyMessages = [
  {
    'name': 'Google',
    'sub': 'Are you available for an intervi...',
    'time': '11:45 am',
    'unread': 4,
    'isCompany': true,
    'img': 'assets/images/search.png',
  },
  {
    'name': 'HP',
    'sub': 'We are looking forward to takin...',
    'time': '10:20 am',
    'unread': 1,
    'isCompany': true,
    'img': 'assets/images/hpp.png',
  },
];

List<Map<String, dynamic>> individualMessages = [
  {
    'name': 'Erik John',
    'sub': 'We are looking for a web develo...',
    'time': '11:45 am',
    'unread': 7,
    'isCompany': false,
    'img': 'assets/images/preson1.png',
  },
  {
    'name': 'Jessica Jenith',
    'sub': 'Are you available for an interview...',
    'time': '09:12 am',
    'unread': 0,
    'isCompany': false,
    'img': 'assets/images/person2.png',
  },
];

List<Map<String, dynamic>> archiveList = []; // قائمة الأرشيف العامة

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  Widget build(BuildContext context) {
    // تعريف متغيرات الألوان للدارك مود
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFB);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final subTextColor = isDark ? Colors.white70 : Colors.grey;
    final searchBarColor = isDark
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFF4F6F8);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20.w),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Homepage()),
            );
          },
        ),
        title: Text(
          'Messages',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(cardColor, searchBarColor, textColor),
          _buildQuickFilters(context, cardColor),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              children: [
                _buildHeaderSection('Companies', textColor),
                ...companyMessages
                    .map(
                      (msg) => _buildDismissibleTile(
                        msg,
                        companyMessages,
                        cardColor,
                        textColor,
                        subTextColor,
                        isDark,
                      ),
                    )
                    .toList(),
                SizedBox(height: 20.h),
                _buildHeaderSection('Individual Messages', textColor),
                ...individualMessages
                    .map(
                      (msg) => _buildDismissibleTile(
                        msg,
                        individualMessages,
                        cardColor,
                        textColor,
                        subTextColor,
                        isDark,
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDismissibleTile(
    Map<String, dynamic> msg,
    List list,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    bool isDark,
  ) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction) {
        setState(() {
          archiveList.add(msg);
          list.remove(msg);
        });
        // تعديل الـ SnackBar عشان يظهر في الدارك مود
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${msg['name']} moved to Archive",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            backgroundColor: isDark
                ? const Color(0xFF333333)
                : const Color(0xFF1A1D3D), // لون ديناميكي للسناك بار
          ),
        );
      },
      background: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF5E8D5E),
          borderRadius: BorderRadius.circular(16.r),
        ),
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 25.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.archive_outlined, color: Colors.white, size: 28.sp),
            SizedBox(height: 4.h),
            Text(
              "Swipe to Archive",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: _buildMessageTile(msg, cardColor, textColor, subTextColor),
    );
  }

  Widget _buildQuickFilters(BuildContext context, Color barColor) {
    return Container(
      height: 50.h,
      color: barColor,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: 16.w, bottom: 10.h),
        children: [
          _filterChip(context, 'All', true),
          _filterChip(context, 'Unread', false),
          _filterChip(context, 'Interviews', false),
          _filterChip(context, 'Archive', false),
        ],
      ),
    );
  }

  Widget _filterChip(BuildContext context, String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        if (label == 'Archive') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const ArchiveScreen()),
          ).then((_) => setState(() {}));
        } else if (label == 'Unread') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const UnreadMessagesScreen()),
          );
        } else if (label == 'Interviews') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const InterviewScreen()),
          );
        }
      },
      child: Container(
        margin: EdgeInsets.only(right: 8.w),
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5E8D5E) : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageTile(
    Map<String, dynamic> msg,
    Color cardColor,
    Color textColor,
    Color subTextColor,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 55.w,
            height: 55.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              image: DecorationImage(
                image: AssetImage(msg['img']),
                fit: BoxFit.cover,
              ),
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
                      msg['name'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: textColor,
                      ),
                    ),
                    Text(
                      msg['time'],
                      style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  msg['sub'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: subTextColor, fontSize: 13.sp),
                ),
              ],
            ),
          ),
          if (msg['unread'] != null && msg['unread'] > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFF5E8D5E),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '${msg['unread']}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(Color barColor, Color fieldColor, Color textColor) {
    return Container(
      color: barColor,
      padding: EdgeInsets.all(16.w),
      child: Container(
        decoration: BoxDecoration(
          color: fieldColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: TextField(
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12.h),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(String title, Color textColor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
