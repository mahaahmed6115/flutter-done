import 'dart:async'; // ضروري عشان التايمر
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/disable_people/homedisable.dart';
import 'package:lottie/lottie.dart';
// تأكدي من مسار الهوم سكرين الصحيح في مشروعك
// import 'package:hireup/disable_people/home_screen.dart';

class AccountCreatedScreen extends StatefulWidget {
  const AccountCreatedScreen({super.key});

  @override
  State<AccountCreatedScreen> createState() => _AccountCreatedScreenState();
}

class _AccountCreatedScreenState extends State<AccountCreatedScreen> {
  @override
  void initState() {
    super.initState();
    // تفعيل التايمر لمدة 3 ثواني
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            // هنا تكتبي اسم كلاس الهوم سكرين بتاعك
            builder: (context) => const HomeScreenn(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF35CA60);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAF9),
      body: SafeArea(
        child: Center(
          // استخدمنا Center عشان العناصر تكون في المنتصف تماماً
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // أنيميشن النجاح
                Lottie.asset(
                  'assets/images/success.json',
                  height: 280.h,
                  repeat: false,
                ),

                SizedBox(height: 30.h),

                Text(
                  "تم إنشاء الحساب بنجاح",
                  style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B4332),
                  ),
                ),

                SizedBox(height: 15.h),

                Text(
                  "جاري توجيهك إلى الصفحة الرئيسية...",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                ),

                SizedBox(height: 20.h),

                // إضافة مؤشر تحميل بسيط يعطي شكل جمالي
                SizedBox(
                  width: 40.w,
                  child: LinearProgressIndicator(
                    backgroundColor: primaryColor.withOpacity(0.1),
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
