import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/disable_people/register.dart';
import 'package:hireup/organization/registerorganzation.dart';
import 'package:hireup/sign_in_screens/login.dart';
import 'package:hireup/sign_in_screens/registerscreen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  @override
  Widget build(BuildContext context) {
    // 1. تحديد حالة الثيم والألوان الديناميكية
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Color> gradientColors = isDark
        ? [
            const Color(0xFF121212),
            const Color(0xFF1E1E1E),
            const Color(0xFF121212),
          ]
        : [const Color(0xFFE8F5EC), Colors.white, const Color(0xFFDFF1E5)];

    final Color primaryTextColor = isDark
        ? Colors.white
        : const Color(0xFF1A1D3D);
    final Color secondaryTextColor = isDark
        ? Colors.white70
        : Colors.grey.shade600;
    final Color cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),

                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const Login()),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black26
                              : Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: primaryTextColor,
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                Center(
                  child: Image.asset(
                    'assets/images/splash-removebg-preview 1.png',
                    height: 100.h,
                  ),
                ),

                SizedBox(height: 20.h),

                Center(
                  child: Text(
                    'Welcome to HireUP',
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      color: primaryTextColor,
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                Center(
                  child: Text(
                    'How would you like to use the app?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: secondaryTextColor,
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                // الخيار الأول
                _buildRoleCard(
                  role: 'Orgainzation',
                  description: 'Discover jobs and build your career',
                  icon: Icons.person_pin_rounded,
                  cardColor: cardColor,
                  textColor: primaryTextColor,
                  subTextColor: secondaryTextColor,
                ),

                SizedBox(height: 15.h),

                // الخيار الثاني
                _buildRoleCard(
                  role: 'Employer',
                  description: 'Hire top talents for your business',
                  icon: Icons.business_rounded,
                  cardColor: cardColor,
                  textColor: primaryTextColor,
                  subTextColor: secondaryTextColor,
                ),

                SizedBox(height: 15.h),

                // الخيار الثالث المضاف (ذوي الهمم)
                _buildRoleCard(
                  role: 'People of Determination',
                  description: 'Find accessible jobs and supportive tools',
                  icon: Icons.accessible_forward_rounded,
                  cardColor: cardColor,
                  textColor: primaryTextColor,
                  subTextColor: secondaryTextColor,
                ),

                const Spacer(),

                GestureDetector(
                  onTap: _selectedRole != null
                      ? () {
                          if (_selectedRole == 'Orgainzation') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const OrganizationRegistrationScreen(),
                              ),
                            );
                          } else if (_selectedRole == 'Employer') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Registerscreen(),
                              ),
                            );
                          } else {
                            // التوجيه لخانة ذوي الهمم (يمكنك توجيهها لصفحة التسجيل العادية)
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SpecialNeedsRegisterScreen(),
                              ),
                            );
                          }
                        }
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 60.h,
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 20.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18.r),
                      gradient: _selectedRole != null
                          ? const LinearGradient(
                              colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            )
                          : LinearGradient(
                              colors: isDark
                                  ? [Colors.grey.shade800, Colors.grey.shade900]
                                  : [
                                      Colors.grey.shade300,
                                      Colors.grey.shade400,
                                    ],
                            ),
                      boxShadow: _selectedRole != null
                          ? [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        'Continue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String role,
    required String description,
    required IconData icon,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    bool isSelected = _selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1,
        duration: const Duration(milliseconds: 250),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: isSelected ? const Color(0xFF35CA60) : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSelected ? 0.1 : 0.04),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : const Color(0xFF35CA60).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : const Color(0xFF35CA60),
                  size: 28.sp,
                ),
              ),
              SizedBox(width: 18.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12.sp, color: subTextColor),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: isSelected
                    ? const Color(0xFF35CA60)
                    : (Theme.of(context).brightness == Brightness.dark
                          ? Colors.white24
                          : Colors.grey.shade300),
                size: 26.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
