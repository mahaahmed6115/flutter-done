import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/Homepage.dart';
import 'package:hireup/main.dart'; // مهم عشان themeNotifier

class SuccessScreen extends StatelessWidget {
  final String companyName;
  final String jobRole;

  const SuccessScreen({
    super.key,
    required this.companyName,
    required this.jobRole,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF5E8D5E);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        // ألوان ديناميكية بناءً على حالة الثيم
        final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.white;
        final titleColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
        final bodyTextColor = isDark ? Colors.white70 : Colors.grey;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  Image.asset(
                    'assets/images/Done.png',
                    height: 250.h,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 30.h),

                  Text(
                    'Successful',
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  SizedBox(height: 15.h),

                  Text(
                    'You\'ve successfully applied to $companyName\n$jobRole role.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: bodyTextColor,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),




                  // زرار العودة للوظائف
                  SizedBox(
                    width: double.infinity,
                    height: 55.h,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Homepage(),
                          ),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Browse Jobs',
                        style: TextStyle(
                          color: primaryGreen,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 25.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
