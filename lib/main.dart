import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/onbording_screens/splashscreen.dart';

// main.dart

// 1. التعديل هنا: جعل الحالة الافتراضية هي system ليتبع إعدادات الموبايل
ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. الـ Builder سيقوم بتحديث التطبيق فوراً عند تغيير قيمة themeNotifier
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return ScreenUtilInit(
          // الحفاظ على الأبعاد التي حددتها (440x956)
          designSize: const Size(440, 956),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'HireUp',

              // ------------------- الثيم الفاتح -------------------
              theme: ThemeData(
                brightness: Brightness.light,
                primaryColor: const Color(0xFF5E8D5E),
                scaffoldBackgroundColor: const Color(0xFFF9F9F9),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.white,
                  iconTheme: IconThemeData(color: Colors.black),
                ),
              ),

              // ------------------- الثيم الغامق -------------------
              darkTheme: ThemeData(
                brightness: Brightness.dark,
                primaryColor: const Color(0xFF5E8D5E),
                // اللون الذي اخترناه سابقاً في شاشاتك
                scaffoldBackgroundColor: const Color(0xFF121212),
                appBarTheme: const AppBarTheme(
                  // لون الـ AppBar في الدارك مود
                  backgroundColor: Color(0xFF121212),
                  elevation: 0,
                  iconTheme: IconThemeData(color: Colors.white),
                ),
              ),

              // 3. ربط الحالة الحالية بالماتيريال أب (يقرأ من ValueNotifier)
              themeMode: currentMode,

              home: const Splashscreen(),
            );
          },
        );
      },
    );
  }
}
