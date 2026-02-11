import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/organization/Jops.dart';
import 'package:hireup/organization/candaite.dart';
import 'package:hireup/organization/companymenu.dart';
import 'package:hireup/organization/post.dart';
import 'package:hireup/organization/setting.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف الألوان الأساسية بناءً على المود
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);

    final List<Widget> screens = [
      _buildHomeContent(isDark, bgColor, cardColor, textPrimary),
      const ManageJobsScreen(),
      const CandidatesScreen(),
      const Notificationspage(),
      const Center(child: Text("Settings")),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: screens[_currentIndex],
      bottomNavigationBar: _buildBottomBar(isDark, cardColor),
    );
  }

  Widget _buildHomeContent(
    bool isDark,
    Color bgColor,
    Color cardColor,
    Color textPrimary,
  ) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 35.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF1A1A1A),
                        const Color(0xFF003D46),
                      ] // ألوان أغمق في الدارك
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, Recruitment Team! 👋',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'HireUP Business',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => CompanyMenu.show(context),
                      child: Container(
                        padding: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: darkGreen, width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 25,
                          backgroundImage: AssetImage(
                            'assets/images/Ellipse.png',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 35.h),
                Row(
                  children: [
                    _buildQuickStat(
                      '12',
                      'Active Jobs',
                      Icons.work_history_rounded,
                      isDark,
                    ),
                    SizedBox(width: 15.w),
                    _buildQuickStat(
                      '85',
                      'Applicants',
                      Icons.groups_rounded,
                      isDark,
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
                  'Quick Actions',
                  textPrimary,
                  hasSeeAll: false,
                ),
                SizedBox(height: 16.h),
                _buildPostJobBanner(context),
                SizedBox(height: 32.h),
                _buildSectionHeader('Recent Applicants', textPrimary),
                SizedBox(height: 16.h),
                _buildApplicantItem(
                  'Maha Ahmed',
                  'Flutter Developer',
                  '10m ago',
                  cardColor,
                  textPrimary,
                  isDark,
                ),
                _buildApplicantItem(
                  'Noha Ahmed',
                  'UI/UX Designer',
                  '2h ago',
                  cardColor,
                  textPrimary,
                  isDark,
                ),
                _buildApplicantItem(
                  'Amera Mostafa',
                  'Product Manager',
                  '5h ago',
                  cardColor,
                  textPrimary,
                  isDark,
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
        unselectedItemColor: isDark ? Colors.white24 : Colors.grey[400],
        backgroundColor: cardColor,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_rounded),
            label: 'Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.supervised_user_circle_rounded),
            label: 'Candidates',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notification_add_rounded),
            label: 'Notif',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(
    String value,
    String label,
    IconData icon,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: isDark ? Colors.white10 : Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: darkGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: Colors.white, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(22.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [navyColor, const Color(0xFF3949AB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: navyColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Need New Talent? 🚀',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                const Text(
                  'Post a vacancy and find your next star.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const post()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: darkGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: const Text(
                    'Post Now',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.rocket_launch_rounded,
            color: Colors.white24,
            size: 80,
          ),
        ],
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
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: darkGreen.withOpacity(0.1),
            child: Text(
              name[0],
              style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  role,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[600],
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: isDark ? Colors.white38 : Colors.grey[400],
              fontSize: 11.sp,
            ),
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
            fontSize: 19.sp,
            fontWeight: FontWeight.w800,
            color: textPrimary,
          ),
        ),
        if (hasSeeAll)
          TextButton(
            onPressed: () {},
            child: Text(
              'View All',
              style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}
