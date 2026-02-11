import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class post extends StatefulWidget {
  const post({super.key});

  @override
  State<post> createState() => _postState();
}

class _postState extends State<post> {
  final _formKey = GlobalKey<FormState>();

  // المتغيرات الخاصة بالوظيفة
  String _selectedJobType = 'Full-Time';
  String _selectedExperience = 'Junior';

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف لوحة الألوان
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF8FAF8);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final Color fieldFillColor = isDark
        ? const Color(0xFF1E1E1E)
        : Colors.white;
    final Color borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: isDark ? 0 : 0.5,
        leading: IconButton(
          icon: Icon(Icons.close, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Post a Vacancy',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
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
              _buildInputField(
                label: 'Job Title',
                hint: 'e.g. Senior Flutter Developer',
                icon: Icons.work_outline_rounded,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
              ),
              SizedBox(height: 20.h),

              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      label: 'Job Type',
                      value: _selectedJobType,
                      items: ['Full-Time', 'Part-Time', 'Remote', 'Contract'],
                      onChanged: (v) => setState(() => _selectedJobType = v!),
                      isDark: isDark,
                      fieldFillColor: fieldFillColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                    ),
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: _buildDropdownField(
                      label: 'Experience',
                      value: _selectedExperience,
                      items: ['Intern', 'Junior', 'Mid-Level', 'Senior'],
                      onChanged: (v) =>
                          setState(() => _selectedExperience = v!),
                      isDark: isDark,
                      fieldFillColor: fieldFillColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              _buildInputField(
                label: 'Salary Range',
                hint: 'e.g. \$5000 - \$8000 / month',
                icon: Icons.monetization_on_outlined,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
              ),
              SizedBox(height: 30.h),

              _buildSectionTitle('Requirements', textPrimary),
              SizedBox(height: 15.h),
              _buildInputField(
                label: 'Job Description',
                hint: 'Describe the responsibilities and daily tasks...',
                icon: Icons.description_outlined,
                maxLines: 5,
                isDark: isDark,
                fieldFillColor: fieldFillColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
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

  Widget _buildSectionTitle(String title, Color textPrimary) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    required Color fieldFillColor,
    required Color borderColor,
    required Color textPrimary,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          maxLines: maxLines,
          style: TextStyle(color: textPrimary, fontSize: 15.sp),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF35CA60), size: 20.sp),
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 13.sp,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
            filled: true,
            fillColor: fieldFillColor,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15.r),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15.r),
              borderSide: const BorderSide(
                color: Color(0xFF35CA60),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required bool isDark,
    required Color fieldFillColor,
    required Color borderColor,
    required Color textPrimary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: fieldFillColor,
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor:
                  fieldFillColor, // لون القائمة المنسدلة في الدارك مود
              style: TextStyle(color: textPrimary, fontSize: 14.sp),
              items: items
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e, style: TextStyle(color: textPrimary)),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isDark) {
    return Container(
      width: double.infinity,
      height: 60.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF005461), Color(0xFF0C7779)],
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: const Color(0xFF0C7779).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job Posted Successfully! 🚀')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
        ),
        child: Text(
          'Post Vacancy Now',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
