import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Homepage.dart';
import 'package:hireup/constant.dart'; // للتأكد من قراءة التوكن المميز للمستخدم AppConstants.userToken

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<dynamic>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _notificationsFuture = _fetchNotifications();
  }

  // 🌟 دالة جلب الإشعارات مباشرة من الـ API الخاص بك
  Future<List<dynamic>> _fetchNotifications() async {
    final url = Uri.parse('http://10.0.2.2:8089/User/me/notifications');
    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer ${AppConstants.userToken}',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      });

      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      } else {
        debugPrint("Notifications Error Status: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      debugPrint("Notifications Exception: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F9);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0.5,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: primaryTextColor,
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
          'Notifications',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5E8D5E)));
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No notifications found',
                style: TextStyle(color: Colors.grey, fontSize: 16.sp),
              ),
            );
          }

          final allNotifications = snapshot.data!;

          // 🌟 تقسيم الإشعارات ديناميكياً بناءً على حقل الـ 'type' أو الـ 'category' القادم من السيرفر
          // (إذا لم يقم السيرفر بتقسيمهم، سيعرضهم الكود تحت تصنيفات افتراضية ذكية)
          final newActivity = allNotifications.where((n) => n['type'] == 'activity' || n['type'] == 'new').toList();
          final applications = allNotifications.where((n) => n['type'] == 'application' || n['type'] == 'apply').toList();
          final interviews = allNotifications.where((n) => n['type'] == 'interview').toList();

          // حالة احتياطية: إذا كان السيرفر يرسل قائمة مسطحة بدون تحديد نوع، نضعها في قسم النشاط الجديد كنوع من الحماية للكود
          final displayActivity = newActivity.isEmpty && applications.isEmpty && interviews.isEmpty ? allNotifications : newActivity;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. قسم الأنشطة الجديدة
                if (displayActivity.isNotEmpty) ...[
                  _buildSectionHeader('New activity', primaryTextColor),
                  SizedBox(height: 15.h),
                  ...displayActivity.map((notif) => _buildNotificationItem(notif, cardColor, secondaryTextColor)),
                  SizedBox(height: 25.h),
                ],

                // 2. قسم طلبات التوظيف
                if (applications.isNotEmpty) ...[
                  _buildSectionHeader('Applications', primaryTextColor, hasSeeAll: true),
                  SizedBox(height: 15.h),
                  ...applications.map((notif) => _buildNotificationItem(notif, cardColor, secondaryTextColor)),
                  SizedBox(height: 25.h),
                ],

                // 3. قسم المقابلات الشخصية
                if (interviews.isNotEmpty) ...[
                  _buildSectionHeader('Interview', primaryTextColor, hasSeeAll: true),
                  SizedBox(height: 15.h),
                  ...interviews.map((notif) => _buildNotificationItem(notif, cardColor, secondaryTextColor)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor, {bool hasSeeAll = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        if (hasSeeAll)
          Text(
            'See all',
            style: TextStyle(color: Colors.grey, fontSize: 13.sp),
          ),
      ],
    );
  }

  // 🌟 ويدجت موحد يقوم بقراءة تفاصيل الـ Map القادمة من السيرفر وعرضها طبقاً للهيكل الخاص بك
  Widget _buildNotificationItem(Map<String, dynamic> notif, Color cardColor, Color textColor) {
    final String title = notif['title'] ?? 'HireUP Update';
    final String body = notif['body'] ?? notif['message'] ?? '';
    final String time = notif['timeAgo'] ?? notif['createdAt'] ?? 'Just now';
    final String? logoUrl = notif['logoUrl'] ?? notif['imageUrl'];
    final bool isUnread = notif['isNew'] ?? notif['unread'] ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 25.r,
            backgroundImage: (logoUrl != null && logoUrl.isNotEmpty)
                ? NetworkImage(logoUrl.replaceFirst('localhost', '10.0.2.2')) as ImageProvider
                : const AssetImage('assets/images/image 8.png'), // أيقونة افتراضية عند غياب الصورة
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: textColor, fontSize: 14.sp),
                    children: [
                      TextSpan(
                        text: '$title ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: body),
                    ],
                  ),
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Text(
                      time,
                      style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                    ),
                    if (isUnread) ...[
                      SizedBox(width: 8.w),
                      CircleAvatar(radius: 4.r, backgroundColor: Colors.green),
                    ],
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