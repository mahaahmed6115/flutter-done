import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Notificationspage extends StatefulWidget {
  const Notificationspage({super.key});

  @override
  State<Notificationspage> createState() => _NotificationspageState();
}

class _NotificationspageState extends State<Notificationspage> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  final Color lightGreen = const Color(0xFF35CA60); // لون أخضر أوضح للدارك مود

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف الألوان بناءً على المود
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF8FAF9);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Notifications',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 22.sp,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.done_all_rounded,
              color: isDark ? lightGreen : darkGreen,
              size: 24.sp,
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildTimelineHeader('Today', isDark, textPrimary),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildAdvancedNotificationCard(
                index,
                isNew: true,
                isDark: isDark,
                cardColor: cardColor,
                textPrimary: textPrimary,
              ),
              childCount: 3,
            ),
          ),
          _buildTimelineHeader('Yesterday', isDark, textPrimary),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildAdvancedNotificationCard(
                index + 3,
                isNew: false,
                isDark: isDark,
                cardColor: cardColor,
                textPrimary: textPrimary,
              ),
              childCount: 5,
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 30.h)),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader(String title, bool isDark, Color textPrimary) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(25.w, 20.h, 25.w, 10.h),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: textPrimary.withOpacity(0.5),
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Divider(
                color: isDark ? Colors.white10 : Colors.grey.shade200,
                thickness: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedNotificationCard(
    int index, {
    required bool isNew,
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
  }) {
    return Dismissible(
      key: Key(index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
      ),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(25.r),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Icon مع تأثير التدرج
            Container(
              height: 50.h,
              width: 50.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isNew
                      ? [navyColor, darkGreen]
                      : [
                          isDark ? Colors.white10 : Colors.grey.shade300,
                          isDark ? Colors.white12 : Colors.grey.shade400,
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: (isNew && !isDark)
                    ? [
                        BoxShadow(
                          color: darkGreen.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Icon(
                _getIcon(index),
                color: isNew ? Colors.white : Colors.grey,
                size: 22.sp,
              ),
            ),
            SizedBox(width: 15.w),
            // 2. المحتوى النصي
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getTitle(index),
                        style: TextStyle(
                          color: textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15.sp,
                        ),
                      ),
                      if (isNew)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: (isDark ? lightGreen : darkGreen)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            'NEW',
                            style: TextStyle(
                              color: isDark ? lightGreen : darkGreen,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    _getSubtitle(index),
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey.shade600,
                      fontSize: 12.sp,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    '10:30 AM',
                    style: TextStyle(
                      color: isDark ? Colors.white24 : Colors.grey.shade400,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Data Helpers
  IconData _getIcon(int i) {
    if (i % 3 == 0) return Icons.auto_awesome_rounded;
    if (i % 3 == 1) return Icons.person_add_rounded;
    return Icons.notifications_active_rounded;
  }

  String _getTitle(int i) {
    if (i % 3 == 0) return 'AI Analysis Ready';
    if (i % 3 == 1) return 'Candidate Applied';
    return 'System Update';
  }

  String _getSubtitle(int i) {
    if (i % 3 == 0)
      return 'Your CV Classifications for "Flutter Developer" is done.';
    if (i % 3 == 1)
      return 'Maha Ahmed just applied for the Senior Developer role.';
    return 'New features have been added to your dashboard.';
  }
}
