import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/profile_menu/setting.dart';
import 'package:hireup/main.dart'; // مهم عشان themeNotifier

class ViewProfile extends StatelessWidget {
  const ViewProfile({super.key});

  @override
  Widget build(BuildContext context) {
    const Color themeGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        // اكتشاف حالة الدارك مود
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        // تحديد الألوان الديناميكية
        final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.grey[200];
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final primaryTextColor = isDark
            ? Colors.white
            : const Color(0xFF1A1D3D);
        final secondaryTextColor = isDark ? Colors.white70 : Colors.grey[700];

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    /// Gradient background (يفضل كما هو ليعطي هوية التطبيق)
                    Container(
                      height: 200.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [themeGreen, darkGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(40.r),
                        ),
                      ),
                    ),

                    /// Back and Settings buttons
                    Positioned(
                      top: 40.h,
                      left: 20.w,
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28.sp,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Positioned(
                      top: 40.h,
                      right: 20.w,
                      child: IconButton(
                        icon: Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 28.sp,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),

                    /// Profile Image
                    Positioned(
                      bottom: -50.h,
                      left: MediaQuery.of(context).size.width / 2 - 50.w,
                      child: CircleAvatar(
                        radius: 50.r,
                        backgroundImage: const AssetImage(
                          'assets/images/Ellipse.png',
                        ),
                        backgroundColor: cardColor, // يتغير مع الثيم
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 60.h),

                /// Name
                Text(
                  'Haley Jessica',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                SizedBox(height: 5.h),

                /// Role
                Text(
                  'UX Designer | AI Enthusiast',
                  style: TextStyle(fontSize: 14.sp, color: secondaryTextColor),
                ),
                SizedBox(height: 20.h),

                /// Stats Card
                _buildProfileCard(
                  isDark,
                  cardColor,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Projects', '24', themeGreen, isDark),
                      _buildStatItem('Followers', '1.2k', themeGreen, isDark),
                      _buildStatItem('Rating', '4.8', themeGreen, isDark),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                /// About Me Card
                _buildProfileCard(
                  isDark,
                  cardColor,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About Me',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'Passionate UX Designer with experience building scalable and responsive mobile applications. Loves AI, design, and clean code.',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                /// Skills Card
                _buildProfileCard(
                  isDark,
                  cardColor,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Skills',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: [
                          _buildSkillChip('Flutter', themeGreen, isDark),
                          _buildSkillChip('Dart', themeGreen, isDark),
                          _buildSkillChip('Firebase', themeGreen, isDark),
                          _buildSkillChip('AI', themeGreen, isDark),
                          _buildSkillChip('UI/UX Design', themeGreen, isDark),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Helper لتجنب تكرار كود الـ Card
  Widget _buildProfileCard(bool isDark, Color cardColor, Widget child) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Card(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        elevation: isDark ? 2 : 5, // تقليل الظل في الدارك مود لشكل أرقى
        child: Padding(padding: EdgeInsets.all(20.w), child: child),
      ),
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    Color themeColor,
    bool isDark,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: themeColor,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          title,
          style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSkillChip(String skill, Color themeColor, bool isDark) {
    return Chip(
      label: Text(skill),
      backgroundColor: themeColor.withOpacity(isDark ? 0.15 : 0.2),
      labelStyle: TextStyle(
        color: themeColor,
        fontWeight: FontWeight.w600,
        fontSize: 12.sp,
      ),
      side: BorderSide.none, // إزالة الحدود الافتراضية
      shape: StadiumBorder(),
    );
  }
}
