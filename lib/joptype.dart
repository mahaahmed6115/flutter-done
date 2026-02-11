import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/jop_preference.dart';
import 'package:hireup/main.dart'; // عشان الـ themeNotifier

class Joptype extends StatefulWidget {
  const Joptype({super.key});

  @override
  State<Joptype> createState() => _JoptypeState();
}

class _JoptypeState extends State<Joptype> {
  final List<String> _selectedTypes = [];

  final List<Map<String, dynamic>> _jobTypes = [
    {'name': 'Full-Time', 'icon': Icons.access_time},
    {'name': 'Part-Time', 'icon': Icons.more_time},
    {'name': 'Contract', 'icon': Icons.description_outlined},
    {'name': 'Internship', 'icon': Icons.card_membership_outlined},
    {'name': 'Freelance', 'icon': Icons.person_search_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    bool isButtonActive = _selectedTypes.isNotEmpty;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.white;
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final primaryTextColor = isDark
            ? Colors.white
            : const Color(0xFF1A1D3D);
        final borderColor = isDark ? Colors.white10 : Colors.grey.shade100;
        final iconColor = isDark ? Colors.grey[400] : Colors.grey[600];

        return Scaffold(
          backgroundColor: scaffoldBg,
          appBar: AppBar(
            backgroundColor: scaffoldBg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.close, color: primaryTextColor, size: 22.w),
              onPressed: () => Navigator.pop(context),
            ),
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
                  'Select your preferred\nemployment type',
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
                    itemCount: _jobTypes.length,
                    itemBuilder: (context, index) {
                      String typeName = _jobTypes[index]['name'];
                      bool isSelected = _selectedTypes.contains(typeName);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedTypes.remove(typeName);
                            } else {
                              _selectedTypes.add(typeName);
                            }
                          });
                        },
                        child: Container(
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
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _jobTypes[index]['icon'],
                                color: isSelected
                                    ? const Color(0xFF5E8D5E)
                                    : iconColor,
                                size: 22.w,
                              ),
                              SizedBox(width: 15.w),
                              Text(
                                typeName,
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
                                  builder: (context) => const JobPreferences(),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isButtonActive
                            ? const Color(0xFF5E8D5E)
                            : (isDark ? Colors.white10 : Colors.grey[300]),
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
