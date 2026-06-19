import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/joptype.dart';
import 'package:hireup/main.dart'; // مهم جداً عشان themeNotifier

class FirstJobType extends StatefulWidget {
  const FirstJobType({super.key});

  @override
  State<FirstJobType> createState() => _FirstJobTypeState();
}

class _FirstJobTypeState extends State<FirstJobType> {
  final List<String> _selectedJobs = [];

  final List<Map<String, dynamic>> _jobs = [
    {'name': 'Designer', 'icon': Icons.brush_outlined},
    {'name': 'Developer', 'icon': Icons.code},
    {'name': 'Administrative', 'icon': Icons.settings_outlined},
    {'name': 'Marketing', 'icon': Icons.campaign_outlined},
    {'name': 'Management', 'icon': Icons.business_center_outlined},
    {'name': 'Others', 'icon': Icons.more_horiz},
  ];

  @override
  Widget build(BuildContext context) {
    // مراقبة الثيم من الـ main مباشرة
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        // تحديد حالة الدارك مود
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        // تعريف الألوان بناءً على الحالة
        final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.white;
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final primaryTextColor = isDark
            ? Colors.white
            : const Color(0xFF1A1D3D);
        final borderColor = isDark ? Colors.white12 : Colors.grey.shade100;
        final iconColor = isDark ? Colors.grey[400] : Colors.grey;

        bool isButtonActive = _selectedJobs.isNotEmpty;

        return Scaffold(
          backgroundColor: scaffoldBg,
          appBar: AppBar(
            backgroundColor: scaffoldBg,
            elevation: 0,
            leading: Icon(Icons.close, color: primaryTextColor, size: 20.sp),
            title: Text(
              'HireUp',
              style: TextStyle(
                color: const Color(0xFF5E8D5E),
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 40.h),
                Text(
                  'What type of job you’re\nlooking for?',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                SizedBox(height: 30.h),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: _jobs.length,
                    itemBuilder: (context, index) {
                      String jobName = _jobs[index]['name'];
                      bool isSelected = _selectedJobs.contains(jobName);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedJobs.remove(jobName);
                            } else {
                              _selectedJobs.add(jobName);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(bottom: 15.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 15.h,
                          ),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF5E8D5E)
                                  : borderColor,
                              width: 1.5.w,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  isDark ? 0.2 : 0.03,
                                ),
                                spreadRadius: 1.r,
                                blurRadius: 8.r,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _jobs[index]['icon'],
                                color: isSelected
                                    ? const Color(0xFF5E8D5E)
                                    : iconColor,
                                size: 24.sp,
                              ),
                              SizedBox(width: 15.w),
                              Text(
                                jobName,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: primaryTextColor,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                height: 22.h,
                                width: 22.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? const Color(0xFF5E8D5E)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF5E8D5E)
                                        : (isDark
                                              ? Colors.white24
                                              : Colors.grey.shade300),
                                  ),
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 16.sp,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 30.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55.h,
                    child: ElevatedButton(
                      onPressed: isButtonActive
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Joptype(),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isButtonActive
                            ? const Color(0xFF5E8D5E)
                            : (isDark ? Colors.white10 : Colors.grey.shade400),
                        disabledBackgroundColor: isDark
                            ? Colors.white10
                            : Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Next',
                        style: TextStyle(
                          color: isButtonActive
                              ? Colors.white
                              : (isDark ? Colors.white24 : Colors.grey[600]),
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
        );
      },
    );
  }
}
