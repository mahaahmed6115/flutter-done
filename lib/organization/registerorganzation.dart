import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import '../service/ApiConstants.dart';
import 'home.dart' hide ApiConstants;

class OrganizationRegistrationScreen extends StatefulWidget {
  const OrganizationRegistrationScreen({super.key});

  @override
  State<OrganizationRegistrationScreen> createState() =>
      _OrganizationRegistrationScreenState();
}

class _OrganizationRegistrationScreenState
    extends State<OrganizationRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // --- Controllers ---
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _foundedYearController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _linkedInController = TextEditingController();

  // --- API Data ---
  List<dynamic> _industries = [];
  List<dynamic> _locations = [];
  int? _selectedIndustryId;
  int? _selectedLocationId;
  bool _isLoadingData = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchLookups();
  }

  // --- جلب البيانات مع الخطة البديلة (Fallback) ---
  Future<void> _fetchLookups() async {
    try {
      final responses = await Future.wait([
        http.get(Uri.parse("${ApiConstants.baseUrl}/api/lookups/industries")),
        http.get(Uri.parse("${ApiConstants.baseUrl}/api/lookups/locations")),
      ]).timeout(const Duration(seconds: 10));

      setState(() {
        // Industries
         if (responses[0].statusCode == 200) {
           _industries = json.decode(responses[0].body);
         } else {
           // بيانات تجريبية لو السيرفر بايز (خطأ 500)
           _industries = [
            {"id": 1, "name": "Technology"},
             {"id": 2, "name": "Finance"},
            {"id": 3, "name": "Healthcare"}
           ];
         }

        // Locations
        if (responses[1].statusCode == 200) {
          _locations = json.decode(responses[1].body);
        } else {
          _locations = [
            {"id": 1, "city": "San Francisco", "country": "United States"},
            {"id": 2, "city": "London", "country": "United Kingdom"}
          ];
        }
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingData = false;
        // بيانات طوارئ لو مفيش نت أصلاً
        _industries = [{"id": 1, "name": "Technology"}];
        _locations = [{"id": 1, "city": "Default", "country": "Default"}];
      });
    }
  }

  // --- دالة التسجيل (مع إظهار سبب الخطأ على الشاشة) ---
  Future<void> _handleRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIndustryId == null || _selectedLocationId == null) {
      _showSnackBar("Please select industry and location");
      return;
    }

    setState(() => _isSubmitting = true);

    final Map<String, dynamic> requestBody = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "email": _emailController.text.trim(),
      "password": _passwordController.text,
      "name": _companyNameController.text.trim(),
      "description": _descriptionController.text.trim(),
      "industryId": _selectedIndustryId,
      "locationId": _selectedLocationId,
      "website": _websiteController.text.trim(),
      "linkedIn": _linkedInController.text.trim(),
      "foundedYear": int.tryParse(_foundedYearController.text) ?? 0,
    };

    try {
      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/Auth/register/company"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      setState(() => _isSubmitting = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackBar("Registration Successful!", isError: false);
      } else {
        // إظهار سبب الفشل في الـ SnackBar
        String errorDetail = response.body;
        if (errorDetail.contains("DuplicateEmail")) errorDetail = "Email already exists!";
        if (errorDetail.contains("Password")) errorDetail = "Password is too weak!";

        _showSnackBar("Failed: $errorDetail");
        print("Detailed Error: ${response.body}"); // لسه بنطبع في الـ Run برضه للاحتياط
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showSnackBar("Connection error. Is the server running?");
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 4), // وقت أطول للقراءة
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color inputFill = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF9FBF9);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF4F7F5),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF35CA60)))
          : Stack(
        children: [
          _buildHeader(),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          SizedBox(height: 20.h),
                          _buildFormBody(isDark, cardColor, inputFill),
                          SizedBox(height: 30.h),
                          _buildSubmitButton(),
                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- مكونات واجهة المستخدم ---
  Widget _buildFormBody(bool isDark, Color cardColor, Color inputFill) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(25.r),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle("Personal Info", isDark),
          _buildField("First Name", _firstNameController, Icons.person_outline, isDark, inputFill),
          _buildField("Last Name", _lastNameController, Icons.person_outline, isDark, inputFill),
          _buildField("Email", _emailController, Icons.email_outlined, isDark, inputFill),
          _buildField("Password", _passwordController, Icons.lock_outline, isDark, inputFill, isPassword: true),

          SizedBox(height: 20.h),
          _buildTitle("Company Details", isDark),
          _buildField("Company Name", _companyNameController, Icons.business, isDark, inputFill),

          _buildDropdown("Industry", Icons.category, _industries, _selectedIndustryId,
                  (val) => setState(() => _selectedIndustryId = val), isDark, inputFill),

          _buildDropdown("Location", Icons.location_on, _locations, _selectedLocationId,
                  (val) => setState(() => _selectedLocationId = val), isDark, inputFill, isLocation: true),

          _buildField("Description", _descriptionController, Icons.info_outline, isDark, inputFill, maxLines: 3),

          SizedBox(height: 20.h),
          _buildTitle("Links (Optional)", isDark),
          _buildField("Founded Year", _foundedYearController, Icons.calendar_today, isDark, inputFill, isOptional: true),
          _buildField("Website", _websiteController, Icons.language, isDark, inputFill, isOptional: true),
          _buildField("LinkedIn", _linkedInController, Icons.link, isDark, inputFill, isOptional: true),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, bool isDark, Color fill, {bool isPassword = false, bool isOptional = false, int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        maxLines: maxLines,
        validator: (val) => !isOptional && (val == null || val.isEmpty) ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF35CA60), size: 20.sp),
          filled: true,
          fillColor: fill,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, IconData icon, List<dynamic> items, int? value, Function(int?) onChanged, bool isDark, Color fill, {bool isLocation = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: DropdownButtonFormField<int>(
        value: value,
        isExpanded: true,
        items: items.map((item) {
          String text = isLocation ? "${item['city']}, ${item['country']}" : "${item['name']}";
          return DropdownMenuItem<int>(value: item['id'], child: Text(text, style: TextStyle(fontSize: 13.sp)));
        }).toList(),
        onChanged: onChanged,
        validator: (val) => val == null ? "Required" : null,
        dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF35CA60), size: 20.sp),
          filled: true,
          fillColor: fill,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _handleRegistration,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0B6A4D),
        minimumSize: Size(double.infinity, 60.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      ),
      child: _isSubmitting
          ? const CircularProgressIndicator(color: Colors.white)
          : Text("Create Account", style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildHeader() => Container(height: 220.h, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)]), borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))));
  Widget _buildAppBar() => SliverAppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text("Register Company", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true);
  Widget _buildTitle(String text, bool isDark) => Padding(padding: EdgeInsets.only(bottom: 10.h), child: Text(text, style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF0B6A4D), fontWeight: FontWeight.bold)));
}