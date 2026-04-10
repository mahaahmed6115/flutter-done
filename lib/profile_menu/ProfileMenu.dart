import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/main.dart'; // مهم جداً عشان themeNotifier
import 'package:hireup/model/user_model.dart'; // استيراد الموديل
import 'package:hireup/model/user_service.dart'; // استيراد السيرفيس
import 'package:hireup/profile_menu/applications.dart';
import 'package:hireup/profile_menu/firstaiscreen.dart';
import 'package:hireup/profile_menu/personal.dart' show PersonalInfoScreen;
import 'package:hireup/profile_menu/premium.dart';
import 'package:hireup/profile_menu/proposl.dart' show ProposalsScreen;
import 'package:hireup/profile_menu/resume.dart';
import 'package:hireup/profile_menu/setting.dart';
import 'package:hireup/profile_menu/viewprofile.dart' show ViewProfile;
import 'package:hireup/sign_in_screens/login.dart';

class Profilemenu extends StatefulWidget {
  const Profilemenu({super.key});

  @override
  State<Profilemenu> createState() => _ProfilemenuState();
}

class _ProfilemenuState extends State<Profilemenu> {
  UserProfileModel? userProfile;
  bool isLoading = true;

  // التوكن الجديد اللي بعتيه
  final String token =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIzY2I5Zjg2My0zZjU4LTRiNmMtOTBiZi00N2RlNTk0ZGQzZWQiLCJlbWFpbCI6Im1haGExMjNAZ21haWwuY29tIiwiZ2l2ZW5fbmFtZSI6Ik1haGEiLCJmYW1pbHlfbmFtZSI6IkFobWVkIiwianRpIjoiZDg4NWIyMzYtOWZmZC00NjE2LTg1MDgtYzM2Zjc5MGE1MmI3IiwiZXhwIjoxNzc1ODM0ODY3LCJpc3MiOiJIaXJlVXAiLCJhdWQiOiJIaXJlVXAgVXNlcnMifQ.mrYbY4BkdPvmk6lBOZ7rKH59tR8L3X_e_H47izbQm_g";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // تحميل البيانات الحقيقية للمنيو
  Future<void> _loadUserData() async {
    final service = UserService();
    final data = await service.getUserProfile(token);
    if (mounted) {
      setState(() {
        userProfile = data;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // تحديد حالة الثيم والألوان الديناميكية
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A1D3D);

    const Color themeGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dialogBgColor,
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 70.h, 20.w, 20.h),
              child: isLoading
                  ? const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(color: themeGreen),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // الاسم الحقيقي من الـ API
                          Text(
                            userProfile != null
                                ? "${userProfile!.firstName} ${userProfile!.lastName}"
                                : 'User Name',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: primaryTextColor,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // الوظيفة الحقيقية
                              Text(
                                userProfile?.jobTitle ?? 'UX Designer',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14.sp,
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Icon(
                                Icons.verified,
                                color: themeGreen,
                                size: 16.sp,
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ViewProfile(),
                                ),
                              );
                            },
                            child: Text(
                              'View Profile',
                              style: TextStyle(
                                color: isDark ? themeGreen : darkGreen,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                          SizedBox(height: 30.h),

                          _buildMenuItem(
                            context,
                            Icons.person_outline,
                            'Personal Info',
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PersonalInfoScreen(token: token),
                                ),
                              );
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.psychology_outlined,
                            'AI Interview Trainer',
                            isAI: true,
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SplashScreen(),
                                ),
                              );
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.assignment_outlined,
                            'Applications',
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ApplicationsScreen(),
                                ),
                              );
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.description_outlined,
                            'Proposals',
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ProposalsScreen(),
                                ),
                              );
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.contact_page_outlined,
                            'Resumes',
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ResumeUploadScreen(),
                                ),
                              );
                            },
                          ),

                          _buildMenuItem(
                            context,
                            themeNotifier.value == ThemeMode.light
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode,
                            'Dark Mode',
                            textColor: primaryTextColor,
                            onTap: () {
                              themeNotifier.value =
                                  themeNotifier.value == ThemeMode.light
                                  ? ThemeMode.dark
                                  : ThemeMode.light;
                              Navigator.pop(context);
                            },
                          ),

                          _buildMenuItem(
                            context,
                            Icons.settings_outlined,
                            'Settings',
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.logout,
                            'Logout',
                            isLogout: true,
                            textColor: primaryTextColor,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Login(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 30.h),
                          Container(
                            width: double.infinity,
                            height: 55.h,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [themeGreen, darkGreen],
                              ),
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const PremiumScreen(),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.stars,
                                color: Colors.white,
                                size: 20.sp,
                              ),
                              label: Text(
                                'Go Premium',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            // الصورة الشخصية الحقيقية
            Positioned(
              top: -50.h,
              child: Container(
                width: 100.w,
                height: 100.h,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF333333)
                      : Colors.grey.shade200,
                  shape: BoxShape.circle,
                  border: Border.all(color: dialogBgColor, width: 4.w),
                  image: DecorationImage(
                    image:
                        (userProfile?.profilePictureUrl != null &&
                            userProfile!.profilePictureUrl!.isNotEmpty)
                        ? NetworkImage(
                                // بنبدل localhost بـ 10.0.2.2 عشان الموبايل يوصل للسيرفر صح
                                userProfile!.profilePictureUrl!.replaceAll(
                                  'localhost',
                                  '10.0.2.2',
                                ),
                              )
                              as ImageProvider
                        : const AssetImage('assets/images/Ellipse.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 15.h,
              right: 15.w,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.grey, size: 20.sp),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title, {
    bool isLogout = false,
    bool isAI = false,
    required Color textColor,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: isLogout
              ? Colors.red.withOpacity(0.1)
              : (isAI
                    ? const Color(0xff35CA60).withOpacity(0.1)
                    : (isDark ? Colors.white10 : Colors.grey.shade100)),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(
          icon,
          size: 20.sp,
          color: isLogout
              ? Colors.red
              : (isAI
                    ? const Color(0xff35CA60)
                    : (isDark ? Colors.white70 : Colors.grey.shade700)),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: isAI ? FontWeight.bold : FontWeight.w500,
          color: isLogout ? Colors.red : textColor,
        ),
      ),
      trailing: isLogout
          ? null
          : Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey),
      onTap: onTap,
    );
  }
}
