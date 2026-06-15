import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:convert'; // مضاف لتحويل الداتا إلى JSON
import 'package:http/http.dart' as http; // مضاف لعمل الـ POST Request
import 'package:shared_preferences/shared_preferences.dart'; // مضاف لحفظ التوكن

import 'disabilityTypePage.dart';

class SpecialNeedsRegisterScreen extends StatefulWidget {
  const SpecialNeedsRegisterScreen({super.key});

  @override
  State<SpecialNeedsRegisterScreen> createState() =>
      _SpecialNeedsRegisterScreenState();
}

class _SpecialNeedsRegisterScreenState
    extends State<SpecialNeedsRegisterScreen> {
  bool isArabic = false;
  bool _isLoading = false; // لمؤشر التحميل أثناء الـ Request
  final _formKey = GlobalKey<FormState>();

  // الـ Controllers لجمع البيانات من الحقول
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController(); // تأكدي من وجود حقل للباسورد لو مطلوب بالصفحة السابقة أو أضيفيه
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  int? _selectedGenderIndex;
  DateTime? _selectedDate;

  Map<String, String> get texts => isArabic
      ? {
    'title': 'إكمال الملف الشخصي',
    'firstName': 'الاسم الأول',
    'lastName': 'الاسم الأخير',
    'email': 'البريد الإلكتروني',
    'password': 'كلمة المرور',
    'gender': 'النوع',
    'dob': 'تاريخ الميلاد',
    'phone': 'رقم الهاتف',
    'address': 'العنوان بالتفصيل',
    'btnSubmit': 'إنشاء الحساب',
  }
      : {
    'title': 'Register',
    'firstName': 'First Name',
    'lastName': 'Last Name',
    'email': 'Email Address',
    'password': 'Password',
    'gender': 'Gender',
    'dob': 'Date of Birth',
    'phone': 'Phone Number',
    'address': 'Detailed Address',
    'btnSubmit': 'Continue',
  };

  List<String> get genderList =>
      isArabic ? ['ذكر', 'أنثى'] : ['Male', 'Female'];

  // دالة إظهار الرسائل السريعة
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // دالة جلب الموقع الحالي
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition();
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    Placemark place = placemarks[0];

    setState(() {
      _addressController.text =
      "${place.street}, ${place.locality}, ${place.country}";
    });
  }

  // 🌐 دالة ربط الـ API وإرسال البيانات وحفظ التوكن
  Future<void> _registerDisabledUser() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGenderIndex == null) {
      _showSnackBar(isArabic ? "الرجاء اختيار الجنس" : "Please select gender");
      return;
    }
    if (_selectedDate == null) {
      _showSnackBar(isArabic ? "الرجاء اختيار تاريخ الميلاد" : "Please select Date of Birth");
      return;
    }

    setState(() => _isLoading = true);

    // تجهيز رابط السيرفر
    final url = Uri.parse('http://10.0.2.2:8089/Auth/register/disabled');

    // تنسيق تاريخ الميلاد ليكون YYYY-MM-DD
    String formattedBirthDay = "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

    // تجهيز الـ Body بناءً على طلب الـ API والشكل المطلوب
    final Map<String, dynamic> requestData = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "email": _emailController.text.trim(),
      "password": _passwordController.text.isNotEmpty ? _passwordController.text : "SecurePassword123!", // يفضل عمل حقل للباسورد في التصميم
      "gender": _selectedGenderIndex == 0 ? "male" : "female",
      "birthday": formattedBirthDay,
      "phoneNumber": _phoneController.text.trim(),
      "locationId": 1 // قيمة افتراضية أو يمكنك تعديلها ديناميكياً
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);

        // استخراج التوكن وحفظه في الـ SharedPreferences فوراً
        String token = responseData['token'];
        String email = responseData['email'];

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('email', email);

        _showSnackBar(isArabic ? "تم التسجيل بنجاح" : "Registered successfully!", isError: false);

        if (!mounted) return;
        // الانتقال للشاشة التالية بعد النجاح
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DisabilityTypePage()),
        );
      } else {
        // التعامل مع أخطاء السيرفر (مثل إيميل مكرر)
        final errorData = jsonDecode(response.body);
        _showSnackBar(errorData['message'] ?? (isArabic ? "فشل التسجيل، تأكد من البيانات" : "Registration failed"));
      }
    } catch (e) {
      _showSnackBar(isArabic ? "حدث خطأ في الاتصال بالسيرفر" : "Connection error to server");
      debugPrint("Register Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF35CA60);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8FAF9),
        appBar: _buildAppBar(isDark),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Form(
                    key: _formKey,
                    child: _buildStep1(isDark),
                  ),
                ),
              ),
              _buildBottomButtons(primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(Color primary) {
    return Container(
      padding: EdgeInsets.all(24.r),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : _registerDisabledUser, // تعطيل الزر أثناء التحميل
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: Size(double.infinity, 55.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                texts['btnSubmit']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(
          isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
          size: 20.sp,
          color: isDark ? Colors.white : Colors.black,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        texts['title']!,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: () => setState(() {
            isArabic = !isArabic;
            _selectedGenderIndex = null;
          }),
          icon: const Icon(Icons.language, color: Color(0xFF35CA60)),
        ),
      ],
    );
  }

  Widget _buildStep1(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20.h),
        // فصلنا حقل الاسم إلى الاسم الأول والاسم الأخير ليتطابق مع الـ API
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(texts['firstName']!, isDark),
                  _buildTextField(Icons.person_outline, isDark, controller: _firstNameController, validator: (v) => v!.isEmpty ? "Required" : null),
                ],
              ),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(texts['lastName']!, isDark),
                  _buildTextField(Icons.person_outline, isDark, controller: _lastNameController, validator: (v) => v!.isEmpty ? "Required" : null),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 15.h),
        _buildInputLabel(texts['email']!, isDark),
        _buildTextField(
          Icons.email_outlined,
          isDark,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: (v) => (v == null || !v.contains('@')) ? "Invalid email" : null,
        ),
        SizedBox(height: 15.h),
        _buildInputLabel(texts['password']!, isDark),
        _buildTextField(
          Icons.lock_outline,
          isDark,
          controller: _passwordController,
          isObscure: true,
          validator: (v) => (v == null || v.length < 6) ? "Short password" : null,
        ),
        SizedBox(height: 15.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(texts['gender']!, isDark),
                  _buildDropdownManual(
                    genderList,
                    _selectedGenderIndex,
                        (v) => setState(() => _selectedGenderIndex = v),
                    isDark,
                  ),
                ],
              ),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(texts['dob']!, isDark),
                  _buildDatePicker(isDark),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 15.h),
        _buildInputLabel(texts['phone']!, isDark),
        _buildTextField(
          Icons.phone_android_outlined,
          isDark,
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          validator: (v) => v!.isEmpty ? "Required" : null,
        ),
        SizedBox(height: 15.h),
        _buildInputLabel(texts['address']!, isDark),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: TextFormField(
            controller: _addressController,
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
            validator: (v) => v!.isEmpty ? "Required" : null,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.map_outlined,
                color: Color(0xFF35CA60),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.my_location, color: Color(0xFF35CA60)),
                onPressed: _getCurrentLocation,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.all(18.r),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputLabel(String label, bool isDark) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.grey : Colors.black87,
      ),
    ),
  );

  Widget _buildTextField(
      IconData icon,
      bool isDark, {
        required TextEditingController controller,
        int maxLines = 1,
        TextInputType keyboardType = TextInputType.text,
        bool isObscure = false,
        String? Function(String?)? validator,
      }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        obscureText: isObscure,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF35CA60)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.r),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.all(18.r),
        ),
      ),
    );
  }

  Widget _buildDropdownManual(
      List<String> list,
      int? value,
      Function(int?) onChanged,
      bool isDark,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: DropdownButtonFormField<int>(
        isExpanded: true,
        dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        decoration: const InputDecoration(border: InputBorder.none),
        value: value,
        items: List.generate(
          list.length,
              (i) => DropdownMenuItem(
            value: i,
            child: Text(
              list[i],
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 14.sp,
              ),
            ),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDatePicker(bool isDark) {
    return GestureDetector(
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime(2000),
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
        );
        if (picked != null) setState(() => _selectedDate = picked);
      },
      child: Container(
        height: 55.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              color: Color(0xFF35CA60),
              size: 18,
            ),
            SizedBox(width: 8.w),
            Text(
              _selectedDate == null
                  ? "DD/MM/YYYY"
                  : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
              style: TextStyle(
                color: _selectedDate == null
                    ? Colors.grey
                    : (isDark ? Colors.white : Colors.black),
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}