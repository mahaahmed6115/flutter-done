import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/forget_password_screens/Forgetpass.dart';
import 'package:hireup/firstjoptype.dart';
import 'package:hireup/service/AuthServiceLogin.dart';
import 'package:hireup/sign_in_screens/selectionrole.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../disable_people/recommended_Jobs.dart';
import '../organization/home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool _isObscure = true;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fieldBgColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final Color primaryTextColor = isDark
        ? Colors.white
        : const Color(0xFF1A1D3D);

    return Scaffold(
      // التعديل هنا: جعل الخلفية تمتد خلف الـ AppBar والـ Keyboard
      extendBodyBehindAppBar: true,
      body: Container(
        // استخدام MediaQuery للتأكد من أن الارتفاع هو كامل الشاشة
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF121212),
                    const Color(0xFF1E1E1E),
                    const Color(0xFF121212),
                  ]
                : [
                    const Color(0xFFE8F5EC),
                    Colors.white,
                    const Color(0xFFDFF1E5),
                  ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            // لضمان وجود مساحة كافية للتمرير
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 30.h),
                    child: Image.asset(
                      "assets/images/Login-bro.png",
                      height: 0.30.sh,
                    ),
                  ),
                  Text(
                    "Welcome Back!",
                    style: TextStyle(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: _emailController,
                          hint: "Email Address",
                          icon: Icons.email_outlined,
                          bgColor: fieldBgColor,
                          textColor: primaryTextColor,
                          isDark: isDark,
                          validator: (v) => (v == null || v.isEmpty)
                              ? "Email is required"
                              : null,
                        ),
                        SizedBox(height: 20.h),
                        _buildTextField(
                          controller: _passwordController,
                          hint: "Password",
                          icon: Icons.lock_outline,
                          bgColor: fieldBgColor,
                          textColor: primaryTextColor,
                          isPassword: true,
                          isDark: isDark,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _isObscure = !_isObscure),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? "Password is required"
                              : null,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const Forgetpass(),
                              ),
                            ),
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: Color(0xFF35CA60),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 30.h),
                        GestureDetector(
                          onTap: _handleLogin,
                          child: _buildLoginButton(),
                        ),
                        SizedBox(height: 35.h),
                        _buildRegisterRedirect(isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF35CA60)),
        ),
      );

      try {
        final result = await AuthServiceLogin.login(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (!mounted) return;
        Navigator.pop(context); // إغلاق الـ Loading Dialog

        // ابحثي عن الجزء الخاص بحفظ البيانات وتوجيه المستخدم واستبدليه بهذا الجزء:
        if (result["success"] == true) {
          final String token = result["token"];

          // 1. فك تشفير التوكن أولاً لاستخراج البيانات
          Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

          // استخراج الـ userId الحقيقي من داخل الـ Claim 'sub'
          String userId = decodedToken["sub"] ?? "";


          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
          await prefs.setString('userId', userId);


          var roles = decodedToken["roles"];
          List<String> formattedRoles = [];

          if (roles is List) {
            formattedRoles = roles.map((e) => e.toString().toLowerCase()).toList();
          } else if (roles is String) {
            formattedRoles = [roles.toLowerCase()];
          }


          // 3. التوجيه الصحيح
          if (formattedRoles.contains("company")) {
            debugPrint("Redirecting to Organization Home...");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const Home()),
              (route) => false,
            );
          } else if (formattedRoles.contains("freelancer")) {
            debugPrint("Redirecting to Freelancer Flow...");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const FirstJobType()),
              (route) => false,
            );
          } else if (formattedRoles.contains("disabledfreelancer")) {
            debugPrint("Redirecting to DisabledFreelancer Flow...");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeDisable()),
              (route) => false,
            );
          } else {
            _showSnackBar("نوع الحساب غير معروف");
          }
        } else {
          _showSnackBar(result["message"] ?? "بيانات الدخول غير صحيحة");
        }
      } catch (e) {
        if (mounted) {
          if (Navigator.canPop(context)) Navigator.pop(context);
          _showSnackBar("حدث خطأ أثناء محاولة الدخول");
        }
        debugPrint("Login Error: $e");
      }
    }
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 55.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.35),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          "Login",
          style: TextStyle(
            fontSize: 18.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required bool isDark,
    bool isPassword = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? _isObscure : false,
        validator: validator,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
          prefixIcon: Icon(icon, color: const Color(0xFF35CA60)),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: 18.h,
            horizontal: 15.w,
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterRedirect(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
        ),
        GestureDetector(
          onTap: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
          ),
          child: const Text(
            "Register Now",
            style: TextStyle(
              color: Color(0xFF35CA60),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
