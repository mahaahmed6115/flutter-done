import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/sign_in_screens/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'accessibility_need.dart'; // تأكدي من عمل Import لصفحة AccessibilityNeed

class AccessibleCompanyMenu extends StatelessWidget {
  const AccessibleCompanyMenu({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF108A50);
    final Color backgroundColor = const Color(0xFFF7F9F7);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text("Settings", style: TextStyle(color: Colors.black, fontSize: 18.sp, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(3.r),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: primaryGreen, width: 2.w)),
                    child: CircleAvatar(radius: 40.r, backgroundColor: Colors.white, child: Icon(Icons.person, size: 40.sp, color: primaryGreen)),
                  ),
                  SizedBox(height: 15.h),
                  Text("User Profile", style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                ],
              ),
            ),
            SizedBox(height: 30.h),

            // قائمة الإعدادات مع ربط زر البروفايل بصفحة AccessibilityNeed
            _buildSettingItem(
              icon: Icons.person_outline,
              label: "Profile Information",
              color: primaryGreen,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccessibilityNeed())),
            ),
            _buildSettingItem(icon: Icons.notifications_none, label: "Notifications", color: Colors.orange),
            _buildSettingItem(icon: Icons.security, label: "Security & Privacy", color: Colors.blue),
            _buildSettingItem(icon: Icons.language, label: "Language Settings", color: Colors.teal),

            SizedBox(height: 20.h),

            // زر الخروج المحدث (يحذف التوكن فقط ويحافظ على اختيارات المستخدم)
            GestureDetector(
              onTap: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.remove('token'); // حذف التوكن فقط للحفاظ على الـ user_needs
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Login()), (route) => false);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 18.h),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(15.r)),
                child: Center(child: Text("Logout", style: TextStyle(color: Colors.red, fontSize: 16.sp, fontWeight: FontWeight.bold))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // تصميم الـ Item مع إضافة خاصية onTap
  Widget _buildSettingItem({required IconData icon, required String label, required Color color, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10.r)),
              child: Icon(icon, color: color, size: 22.sp),
            ),
            SizedBox(width: 15.w),
            Text(label, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.black87)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}