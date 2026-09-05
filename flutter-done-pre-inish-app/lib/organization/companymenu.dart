import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/organization/cvclassification.dart' show CVClassificationScreen;
import 'package:hireup/sign_in_screens/login.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 🌟 تم إضافة الحزمة
import 'package:jwt_decoder/jwt_decoder.dart'; // 🌟 تم إضافة الحزمة
import 'resumeranker.dart';

class CompanyMenu extends StatefulWidget {
  const CompanyMenu({super.key});

  // دالة الاستدعاء الثابتة لعرض الـ Dialog ستبقى كما هي لتجنب كسر الكود في الـ Home
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => const CompanyMenu(),
    );
  }

  @override
  State<CompanyMenu> createState() => _CompanyMenuState();
}

class _CompanyMenuState extends State<CompanyMenu> {
  String companyName = "Recruitment Team"; // الاسم الافتراضي في حال عدم وجود توكن

  @override
  void initState() {
    super.initState();
    _loadCompanyData();
  }

  Future<void> _loadCompanyData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token') ?? '';

    if (savedToken.isNotEmpty) {
      try {
        // فك تشفير التوكن لقراءة البيانات
        Map<String, dynamic> decodedToken = JwtDecoder.decode(savedToken);
        if (mounted) {
          setState(() {
            // جلب اسم الشركة (غالباً يكون مخزناً في 'given_name' أو اسم مخصص للشركة حسب الـ API الخاص بكِ)
            companyName = decodedToken["given_name"] ?? "Recruitment Team";
          });
        }
      } catch (e) {
        debugPrint("Error decoding company token: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    const Color themeGreen = Color(0xff35CA60);
    final Color dialogBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final Color itemBg = isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100;
    final Color iconColor = isDark ? Colors.white70 : Colors.grey.shade700;
    final Color dividerColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dialogBg,
          borderRadius: BorderRadius.circular(35.r),
          border: isDark ? Border.all(color: Colors.white10) : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(15.w, 75.h, 15.w, 20.h),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      companyName, // 🌟 هنا يتم عرض اسم الشركة ديناميكياً من التوكن
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'HireUP Premium Business',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13.sp,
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
                    SizedBox(height: 25.h),

                    // --- القسم الأول: الإدارة الذكية ---
                    _buildSectionHeader('SMART RECRUITING', isDark),
                    _buildItem(
                      icon: Icons.auto_awesome_outlined,
                      title: 'CV Intelligence (AI)',
                      isAI: true,
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () {
                        Navigator.pop(context); // إغلاق المنيو
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CVClassificationScreen(),
                          ),
                        );
                      },
                    ),
                    _buildItem(
                      icon: Icons.analytics_outlined,
                      title: 'Resume Ranker',
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ResumeRankerPage(),
                          ),
                        );
                      },
                    ),

                    Divider(color: dividerColor, height: 30.h, indent: 20, endIndent: 20),

                    // --- القسم الثاني: إدارة الوظائف ---
                    _buildSectionHeader('WORKFORCE', isDark),
                    _buildItem(
                      icon: Icons.add_business_outlined,
                      title: 'Post New Vacancy',
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () => Navigator.pop(context),
                    ),
                    _buildItem(
                      icon: Icons.bar_chart_rounded,
                      title: 'Job Statistics',
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () => Navigator.pop(context),
                    ),

                    Divider(color: dividerColor, height: 30.h, indent: 20, endIndent: 20),

                    // --- القسم الثالث: الحساب والدعم ---
                    _buildSectionHeader('ACCOUNT', isDark),
                    _buildItem(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Billing & Plans',
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () => Navigator.pop(context),
                    ),
                    _buildItem(
                      icon: Icons.settings_suggest_outlined,
                      title: 'Company Settings',
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () => Navigator.pop(context),
                    ),

                    SizedBox(height: 10.h),
                    _buildItem(
                      icon: Icons.logout_rounded,
                      title: 'Logout System',
                      isLogout: true,
                      isDark: isDark,
                      itemBg: itemBg,
                      iconColor: iconColor,
                      textPrimary: textPrimary,
                      onTap: () async {
                        // تنظيف التوكن والـ userId عند تسجيل الخروج
                        SharedPreferences prefs = await SharedPreferences.getInstance();
                        await prefs.clear();

                        if (!mounted) return;
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Login(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
            // بروفايل الشركة الفخم
            Positioned(
              top: -55.h,
              child: Container(
                width: 110.w,
                height: 110.h,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: dialogBg, width: 6.w),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
                      blurRadius: 15.r,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  image: const DecorationImage(
                    image: AssetImage('assets/images/Ellipse.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 15.h,
              right: 15.w,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: CircleAvatar(
                  radius: 15.r,
                  backgroundColor: isDark ? Colors.white10 : Colors.grey.shade100,
                  child: Icon(
                    Icons.close,
                    color: isDark ? Colors.white38 : Colors.grey,
                    size: 16.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(left: 15.w, bottom: 10.h, top: 5.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white24 : Colors.grey.shade400,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required bool isDark,
    required Color itemBg,
    required Color iconColor,
    required Color textPrimary,
    bool isLogout = false,
    bool isAI = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 0),
      visualDensity: VisualDensity.compact,
      leading: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: isLogout
              ? Colors.red.withOpacity(0.1)
              : (isAI ? const Color(0xff35CA60).withOpacity(0.1) : itemBg),
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Icon(
          icon,
          size: 20.sp,
          color: isLogout ? Colors.red : (isAI ? const Color(0xff35CA60) : iconColor),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: isAI || isLogout ? FontWeight.bold : FontWeight.w600,
          color: isLogout ? Colors.red : textPrimary,
        ),
      ),
      trailing: isLogout
          ? null
          : Icon(
        Icons.arrow_forward_ios_rounded,
        size: 12.sp,
        color: isDark ? Colors.white12 : Colors.grey.shade300,
      ),
      onTap: onTap,
    );
  }
}