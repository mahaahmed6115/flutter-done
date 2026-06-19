import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/service/ApiConstants.dart';

class EditJobScreen extends StatefulWidget {
  final Map<String, dynamic> jobData; // استقبال بيانات الوظيفة الحالية من الشاشة السابقة

  const EditJobScreen({super.key, required this.jobData});

  @override
  State<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _salaryController;
  late TextEditingController _descriptionController;
  late TextEditingController _requirementsController;
  late TextEditingController _disabilitySupportController;

  String _selectedExperience = 'Junior';
  bool _isActive = true;
  bool _isInclusiveHiring = true;

  // حقول ثابتة أو مبدئية بناءً على الـ API Doc الخاص بكِ
  final int _fixedJobRoleId = 4;
  final int _fixedLocationId = 1;
  final String _expiryDate = "2026-12-31";

  @override
  void initState() {
    super.initState();
    // 📝 ملء الحقول تلقائياً بالبيانات الحالية للوظيفة
    _titleController = TextEditingController(text: widget.jobData['title'] ?? '');
    _salaryController = TextEditingController(text: widget.jobData['salary']?.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.jobData['description'] ?? '');
    _requirementsController = TextEditingController(text: widget.jobData['requirements'] ?? '');
    _disabilitySupportController = TextEditingController(text: widget.jobData['disabilitySupport'] ?? 'Flexible work hours');

    _isActive = widget.jobData['isActive'] ?? true;
    _isInclusiveHiring = widget.jobData['isInclusiveHiring'] ?? true;

    // خريطة عكسية لمعرفة مستوى الخبرة بناءً على الـ ID القادم من السيرفر لمنع الـ Crash
    _setExperienceLevelFromId(widget.jobData['experienceLevelId'] ?? 2);
  }

  void _setExperienceLevelFromId(int id) {
    switch (id) {
      case 1: _selectedExperience = 'Intern'; break;
      case 2: _selectedExperience = 'Junior'; break;
      case 3: _selectedExperience = 'Mid-Level'; break;
      case 4: _selectedExperience = 'Senior'; break;
      default: _selectedExperience = 'Junior';
    }
  }

  int _getExperienceLevelId(String level) {
    switch (level) {
      case 'Intern': return 1;
      case 'Junior': return 2;
      case 'Mid-Level': return 3;
      case 'Senior': return 4;
      default: return 2;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _disabilitySupportController.dispose();
    super.dispose();
  }

  Future<void> _updateJob() async {
    if (!_formKey.currentState!.validate()) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token')?.trim();

    if (token == null || token.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Token not found. Please login again.')),
        );
      }
      return;
    }

    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';
    final int jobId = widget.jobData['id'];

    // 🟩 تجهيز الـ Body مطابق للـ Swagger Schema والـ DataType بالملي
    final Map<String, dynamic> updateBody = {
      "title": _titleController.text.trim(),
      "description": _descriptionController.text.trim(),
      "requirements": _requirementsController.text.trim(),
      "salary": int.tryParse(_salaryController.text.trim()) ?? 0,
      "isInclusiveHiring": _isInclusiveHiring,
      "disabilitySupport": _disabilitySupportController.text.trim(),
      "expiryDate": _expiryDate,
      "isActive": _isActive,
      "experienceLevelId": _getExperienceLevelId(_selectedExperience),
      "jobRoleId": _fixedJobRoleId,
      "locationId": _fixedLocationId
    };

    try {
      final response = await http.put(
        Uri.parse("${ApiConstants.baseUrl}/api/joblistings/$jobId"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': authHeader,
        },
        body: jsonEncode(updateBody),
      );

      print("PUT Response Status: ${response.statusCode}");

      // الـ API بيرجع 204 No Content عند النجاح التام
      if (response.statusCode == 204 || response.statusCode == 200) {
        if (mounted) {
          // نرجع للشاشة السابقة ونبعت true عشان تعمل Refresh فوراً
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job Updated Successfully! 🔄'), backgroundColor: Colors.green),
          );
        }
      } else {
        print("PUT Response Error Body: ${response.body}");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update. Status: ${response.statusCode}'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAF8);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);
    final Color fieldFillColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Text('Edit Job Listing', style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 20.sp)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputField(
                label: 'Job Title',
                hint: 'e.g. Senior Full Stack Developer',
                icon: Icons.work_outline_rounded,
                controller: _titleController,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                validator: (value) => value == null || value.isEmpty ? 'Please enter job title' : null,
              ),
              SizedBox(height: 20.h),

              _buildDropdownField(
                label: 'Experience Level',
                value: _selectedExperience,
                items: ['Intern', 'Junior', 'Mid-Level', 'Senior'],
                onChanged: (v) => setState(() => _selectedExperience = v!),
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
              ),
              SizedBox(height: 20.h),

              _buildInputField(
                label: 'Salary',
                hint: 'e.g. 180000',
                icon: Icons.monetization_on_outlined,
                controller: _salaryController,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? 'Please enter salary' : null,
              ),
              SizedBox(height: 20.h),

              // 🔘 خيار تحديث حالة الوظيفة (نشطة أم لا)
              SwitchListTile(
                title: Text('Is Job Active?', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 14.sp)),
                value: _isActive,
                activeColor: const Color(0xFF35CA60),
                onChanged: (value) => setState(() => _isActive = value),
              ),

              // 🔘 خيار التوظيف الشامل (Inclusive Hiring)
              SwitchListTile(
                title: Text('Is Inclusive Hiring?', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 14.sp)),
                value: _isInclusiveHiring,
                activeColor: const Color(0xFF35CA60),
                onChanged: (value) => setState(() => _isInclusiveHiring = value),
              ),
              SizedBox(height: 10.h),

              _buildInputField(
                label: 'Disability Support Description',
                hint: 'e.g. Flexible work hours and remote-first...',
                icon: Icons.accessibility_new_rounded,
                controller: _disabilitySupportController,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                validator: (value) => value == null || value.isEmpty ? 'Please fill this field' : null,
              ),
              SizedBox(height: 20.h),

              _buildInputField(
                label: 'Job Description',
                hint: 'Describe the responsibilities...',
                icon: Icons.description_outlined,
                controller: _descriptionController,
                maxLines: 4,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                validator: (value) => value == null || value.isEmpty ? 'Please enter description' : null,
              ),
              SizedBox(height: 20.h),

              _buildInputField(
                label: 'Requirements',
                hint: 'Requirements...',
                icon: Icons.list_alt,
                controller: _requirementsController,
                maxLines: 3,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                validator: (value) => value == null || value.isEmpty ? 'Please enter requirements' : null,
              ),
              SizedBox(height: 40.h),

              _buildSubmitButton(isDark),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({required String label, required String hint, required IconData icon, required TextEditingController controller, required bool isDark, required Color fieldFillColor, required Color borderColor, required Color textPrimary, int maxLines = 1, TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[700])),
      SizedBox(height: 8.h),
      TextFormField(
        controller: controller, maxLines: maxLines, keyboardType: keyboardType, validator: validator, style: TextStyle(color: textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF35CA60), size: 20.sp), hintText: hint, hintStyle: TextStyle(fontSize: 13.sp, color: isDark ? Colors.white24 : Colors.grey[400]),
          filled: true, fillColor: fieldFillColor,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide(color: borderColor)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: const BorderSide(color: Color(0xFF35CA60), width: 1.5)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: const BorderSide(color: Colors.red)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        ),
      ),
    ]);
  }

  Widget _buildDropdownField({required String label, required String value, required List<String> items, required ValueChanged<String?> onChanged, required bool isDark, required Color fieldFillColor, required Color borderColor, required Color textPrimary}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[700])),
      SizedBox(height: 8.h),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w), decoration: BoxDecoration(color: fieldFillColor, borderRadius: BorderRadius.circular(15.r), border: Border.all(color: borderColor)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value, isExpanded: true, dropdownColor: fieldFillColor, style: TextStyle(color: textPrimary, fontSize: 14.sp),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: textPrimary)))).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ]);
  }

  Widget _buildSubmitButton(bool isDark) {
    return Container(
      width: double.infinity, height: 60.h,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.r), gradient: const LinearGradient(colors: [Color(0xFF005461), Color(0xFF0C7779)])),
      child: ElevatedButton(
        onPressed: _updateJob,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r))),
        child: Text('Save Changes 🔄', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}