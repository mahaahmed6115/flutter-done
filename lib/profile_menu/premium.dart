import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/profile_menu/payment.dart';
import 'package:hireup/main.dart'; // عشان الـ themeNotifier

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xff35CA60);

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

        // ألوان الشاشة (الخلفية تظل داكنة للفخامة ولكن درجة السواد تختلف)
        final Color darkBlue = isDark
            ? const Color(0xFF121212)
            : const Color(0xFF1A1D3D);
        final Color cardColor = Colors.white.withOpacity(0.08);

        return Scaffold(
          backgroundColor: darkBlue,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back arrow
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: primaryGreen,
                      size: 22.sp,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(height: 20.h),

                  // Header
                  Center(
                    child: Column(
                      children: [
                        Container(
                          height: 90.h,
                          width: 90.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                primaryGreen.withOpacity(0.8),
                                primaryGreen.withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.stars_rounded,
                            size: 45.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          'HireUp Premium',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Get noticed faster and reach your dream job with AI-powered tools.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),

                  // Features
                  _featureCard(
                    icon: Icons.auto_awesome,
                    title: 'AI Job Matching',
                    desc: 'Get jobs that match 99% of your skills.',
                    primaryGreen: primaryGreen,
                    cardColor: cardColor,
                  ),
                  _featureCard(
                    icon: Icons.bolt,
                    title: 'Instant Apply',
                    desc:
                        'Apply to jobs with one click without re-uploading CV.',
                    primaryGreen: primaryGreen,
                    cardColor: cardColor,
                  ),
                  _featureCard(
                    icon: Icons.visibility,
                    title: 'Priority Profile',
                    desc: 'Appear at the top of the recruiter\'s list.',
                    primaryGreen: primaryGreen,
                    cardColor: cardColor,
                  ),
                  _featureCard(
                    icon: Icons.chat_bubble_outline,
                    title: 'Direct Message',
                    desc: 'Chat directly with HR and Hiring Managers.',
                    primaryGreen: primaryGreen,
                    cardColor: cardColor,
                  ),

                  SizedBox(height: 30.h),

                  // Card Price
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Premium Member',
                          style: TextStyle(
                            color: primaryGreen,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Full access to all features',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        SizedBox(
                          width: double.infinity,
                          height: 56.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PaymentScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Get Started Now',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String desc,
    required Color primaryGreen,
    required Color cardColor,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 18.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            height: 42.h,
            width: 42.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryGreen.withOpacity(0.15),
            ),
            child: Icon(icon, color: primaryGreen, size: 20.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  desc,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13.sp,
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
