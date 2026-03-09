import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hireup/disable_people/createdaccount.dart';
import 'package:hireup/disable_people/verfications.dart';

class SpecialNeedsRegisterScreen extends StatefulWidget {
  const SpecialNeedsRegisterScreen({super.key});

  @override
  State<SpecialNeedsRegisterScreen> createState() =>
      _SpecialNeedsRegisterScreenState();
}

class _SpecialNeedsRegisterScreenState
    extends State<SpecialNeedsRegisterScreen> {
  bool isArabic = true;
  int currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _addressController = TextEditingController();

  String? _selectedFileName;
  int? _selectedDisabilityIndex;
  int? _selectedGenderIndex;
  DateTime? _selectedDate;

  Map<String, String> get texts => isArabic
      ? {
          'title': 'إكمال الملف الشخصي',
          'step1': 'البيانات الشخصية',
          'step2': 'بيانات الإعاقة',
          'name': 'الاسم الكامل',
          'email': 'البريد الإلكتروني',
          'gender': 'النوع',
          'dob': 'تاريخ الميلاد',
          'phone': 'رقم الهاتف',
          'address': 'العنوان بالتفصيل',
          'disability': 'نوع الإعاقة',
          'needs': 'الاحتياجات الخاصة',
          'uploadTitle': 'شهادة إثبات الإعاقة',
          'uploadHint': 'يرجى رفع ملف PDF أو صورة واضحة',
          'btnNext': 'استمرار',
          'btnBack': 'رجوع',
          'btnSubmit': 'إنشاء الحساب',
          'success': 'تم اختيار الملف بنجاح',
        }
      : {
          'title': 'Complete Profile',
          'step1': 'Personal Info',
          'step2': 'Disability Details',
          'name': 'Full Name',
          'email': 'Email Address',
          'gender': 'Gender',
          'dob': 'Date of Birth',
          'phone': 'Phone Number',
          'address': 'Detailed Address',
          'disability': 'Disability Type',
          'needs': 'Specific Needs',
          'uploadTitle': 'Disability Certificate',
          'uploadHint': 'Please upload PDF or Image',
          'btnNext': 'Continue',
          'btnBack': 'Back',
          'btnSubmit': 'Create Account',
          'success': 'File selected successfully',
        };

  List<String> get disabilityList => isArabic
      ? ['بصرية', 'سمعية', 'حركية', 'ذهنية', 'أخرى']
      : ['Visual', 'Hearing', 'Physical', 'Intellectual', 'Other'];

  List<String> get genderList =>
      isArabic ? ['ذكر', 'أنثى'] : ['Male', 'Female'];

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

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
    );
    if (result != null)
      setState(() => _selectedFileName = result.files.single.name);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF35CA60);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF121212)
            : const Color(0xFFF8FAF9),
        appBar: _buildAppBar(isDark),
        body: SafeArea(
          child: Column(
            children: [
              _buildStepIndicator(primaryColor, isDark),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Form(
                    key: _formKey,
                    child: currentStep == 0
                        ? _buildStep1(isDark)
                        : _buildStep2(isDark, primaryColor),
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

  // --- التعديل هنا في دالة الزراير ---
  Widget _buildBottomButtons(Color primary) {
    return Container(
      padding: EdgeInsets.all(24.r),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: TextButton(
                onPressed: () => setState(() => currentStep = 0),
                child: Text(
                  texts['btnBack']!,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (currentStep > 0) SizedBox(width: 15.w),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {
                if (currentStep == 0) {
                  setState(() => currentStep = 1);
                } else {
                  // الانتقال لصفحة الانتظار عند الضغط على "إنشاء الحساب"
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AccountCreatedScreen(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: Size(double.infinity, 55.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
              child: Text(
                currentStep == 0 ? texts['btnNext']! : texts['btnSubmit']!,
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

  // ... (بقية الـ Widgets اللي إنتي عاملاها زي ما هي) ...
  // وضعت لكِ الـ Widgets مختصرة هنا لتقليل حجم الكود، لكنها هي نفس التي في ملفك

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
            _selectedDisabilityIndex = null;
            _selectedGenderIndex = null;
          }),
          icon: const Icon(Icons.language, color: Color(0xFF35CA60)),
        ),
      ],
    );
  }

  Widget _buildStepIndicator(Color primary, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 15.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _stepItem(texts['step1']!, 0, primary),
          Container(
            width: 50.w,
            height: 2.h,
            color: currentStep >= 1 ? primary : Colors.grey.withOpacity(0.3),
          ),
          _stepItem(texts['step2']!, 1, primary),
        ],
      ),
    );
  }

  Widget _stepItem(String label, int step, Color primary) {
    bool active = currentStep >= step;
    return Column(
      children: [
        CircleAvatar(
          radius: 15.r,
          backgroundColor: active ? primary : Colors.grey.withOpacity(0.3),
          child: Text(
            "${step + 1}",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: active ? primary : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(texts['name']!, isDark),
        _buildTextField(Icons.person_outline, isDark),
        SizedBox(height: 15.h),
        _buildInputLabel(texts['email']!, isDark),
        _buildTextField(
          Icons.email_outlined,
          isDark,
          keyboardType: TextInputType.emailAddress,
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
          keyboardType: TextInputType.phone,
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

  Widget _buildStep2(bool isDark, Color primary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(texts['disability']!, isDark),
        _buildDropdown(isDark),
        SizedBox(height: 20.h),
        _buildInputLabel(texts['needs']!, isDark),
        _buildTextField(Icons.description_outlined, isDark, maxLines: 3),
        SizedBox(height: 25.h),
        _buildInputLabel(texts['uploadTitle']!, isDark),
        _buildUploadCardCentered(isDark, primary),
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
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: TextFormField(
        maxLines: maxLines,
        keyboardType: keyboardType,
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

  Widget _buildDropdown(bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: DropdownButtonFormField<int>(
        isExpanded: true,
        dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        decoration: const InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(Icons.accessibility, color: Color(0xFF35CA60)),
        ),
        value: _selectedDisabilityIndex,
        hint: Text(
          texts['disability']!,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
        ),
        items: List.generate(
          disabilityList.length,
          (index) => DropdownMenuItem<int>(
            value: index,
            child: Text(
              disabilityList[index],
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
          ),
        ),
        onChanged: (v) => setState(() => _selectedDisabilityIndex = v),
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

  Widget _buildUploadCardCentered(bool isDark, Color primary) {
    bool hasFile = _selectedFileName != null;
    return GestureDetector(
      onTap: _pickFile,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: hasFile
              ? primary.withOpacity(0.05)
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: hasFile ? primary : const Color(0xFF35CA60).withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFile
                  ? Icons.check_circle_rounded
                  : Icons.cloud_upload_outlined,
              size: 40.sp,
              color: const Color(0xFF35CA60),
            ),
            SizedBox(height: 10.h),
            Text(
              hasFile ? texts['success']! : texts['uploadTitle']!,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              hasFile ? _selectedFileName! : texts['uploadHint']!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: hasFile ? const Color(0xFF35CA60) : Colors.grey,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
