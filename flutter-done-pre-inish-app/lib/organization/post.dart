import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/service/ApiConstants.dart';

class post extends StatefulWidget {
  const post({super.key});

  @override
  State<post> createState() => _postState();
}

class _postState extends State<post> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _requirementsController = TextEditingController();

  String _selectedJobType = 'Full-Time';
  String _selectedExperience = 'Junior';

  // المتغيرات الجديدة لدعم ذوي الهمم
  List<int> _selectedAccessibilityNeeds = [];
  bool _isInclusiveHiring = false;

  @override
  void dispose() {
    _titleController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _submitJob() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    try {
      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/api/joblistings"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "title": _titleController.text,
          "description": _descriptionController.text,
          "requirements": _requirementsController.text,
          "salary": int.tryParse(_salaryController.text) ?? 0,
          "endDate": "2026-06-30",
          "jobTypeId": 1,
          "experienceLevelId": 1,
          "locationId": 1,
          // إرسال مصفوفة فارغة إذا كانت وظيفة عامة، أو قائمة الاحتياجات إذا كانت inclusive
          "accessibilityNeedIds": _isInclusiveHiring ? _selectedAccessibilityNeeds : [],
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job Posted Successfully! 🚀')),
          );
        }
      } else {
        print("Server Error: ${response.statusCode} - ${response.body}");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Connection Error: $e')));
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
        leading: IconButton(icon: Icon(Icons.close, color: textPrimary), onPressed: () => Navigator.pop(context)),
        title: Text('Post a Vacancy', style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 20.sp)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Job Details', textPrimary),
              SizedBox(height: 15.h),
              _buildInputField(label: 'Job Title', hint: 'e.g. Senior Flutter Developer', icon: Icons.work_outline_rounded, controller: _titleController, isDark: isDark, fieldFillColor: fieldFillColor, borderColor: borderColor, textPrimary: textPrimary),

              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(child: _buildDropdownField(label: 'Job Type', value: _selectedJobType, items: ['Full-Time', 'Part-Time', 'Remote', 'Contract'], onChanged: (v) => setState(() => _selectedJobType = v!), isDark: isDark, fieldFillColor: fieldFillColor, borderColor: borderColor, textPrimary: textPrimary)),
                  SizedBox(width: 15.w),
                  Expanded(child: _buildDropdownField(label: 'Experience', value: _selectedExperience, items: ['Intern', 'Junior', 'Mid-Level', 'Senior'], onChanged: (v) => setState(() => _selectedExperience = v!), isDark: isDark, fieldFillColor: fieldFillColor, borderColor: borderColor, textPrimary: textPrimary)),
                ],
              ),

              SizedBox(height: 20.h),
              _buildInputField(label: 'Salary Range', hint: 'e.g. 5000', icon: Icons.monetization_on_outlined, controller: _salaryController, isDark: isDark, fieldFillColor: fieldFillColor, borderColor: borderColor, textPrimary: textPrimary),

              SizedBox(height: 30.h),
              _buildSectionTitle('Requirements & Accessibility', textPrimary),
              SizedBox(height: 15.h),
              _buildInputField(label: 'Job Description', hint: 'Describe the responsibilities...', icon: Icons.description_outlined, controller: _descriptionController, maxLines: 5, isDark: isDark, fieldFillColor: fieldFillColor, borderColor: borderColor, textPrimary: textPrimary),

              // قسم دعم ذوي الهمم المضاف
              SizedBox(height: 20.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text("Inclusive Hiring (Supports Disabilities)", style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold)),
                value: _isInclusiveHiring,
                activeColor: const Color(0xFF35CA60),
                onChanged: (val) => setState(() => _isInclusiveHiring = val),
              ),
              if (_isInclusiveHiring) ...[
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(9, (index) {
                    int id = index + 1;
                    return FilterChip(
                      label: Text('Need $id'),
                      selected: _selectedAccessibilityNeeds.contains(id),
                      selectedColor: const Color(0xFF35CA60),
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) _selectedAccessibilityNeeds.add(id);
                          else _selectedAccessibilityNeeds.remove(id);
                        });
                      },
                    );
                  }),
                ),
              ],

              SizedBox(height: 30.h),
              _buildSubmitButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets (المحافظة على تصميمك الأصلي) ---

  Widget _buildSectionTitle(String title, Color textPrimary) => Text(title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: textPrimary));

  Widget _buildInputField({required String label, required String hint, required IconData icon, required TextEditingController controller, required bool isDark, required Color fieldFillColor, required Color borderColor, required Color textPrimary, int maxLines = 1}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[700])),
      SizedBox(height: 8.h),
      TextFormField(controller: controller, maxLines: maxLines, style: TextStyle(color: textPrimary), decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFF35CA60)), hintText: hint, filled: true, fillColor: fieldFillColor, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide(color: borderColor)))),
    ]);
  }

  Widget _buildDropdownField({required String label, required String value, required List<String> items, required ValueChanged<String?> onChanged, required bool isDark, required Color fieldFillColor, required Color borderColor, required Color textPrimary}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[700])),
      SizedBox(height: 8.h),
      Container(padding: EdgeInsets.symmetric(horizontal: 12.w), decoration: BoxDecoration(color: fieldFillColor, borderRadius: BorderRadius.circular(15.r), border: Border.all(color: borderColor)), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: value, isExpanded: true, dropdownColor: fieldFillColor, style: TextStyle(color: textPrimary), items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged))),
    ]);
  }

  Widget _buildSubmitButton(bool isDark) {
    return SizedBox(width: double.infinity, height: 60.h, child: ElevatedButton(onPressed: _submitJob, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005461), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r))), child: Text('Post Vacancy Now', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white))));
  }
}