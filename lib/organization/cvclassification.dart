import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:hireup/organization/cvservice.dart';

class CVClassificationScreen extends StatefulWidget {
  const CVClassificationScreen({super.key});

  @override
  State<CVClassificationScreen> createState() => _CVClassificationScreenState();
}

class _CVClassificationScreenState extends State<CVClassificationScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  final Color lightGreen = const Color(0xFF35CA60); // أخضر فسفوري للدارك مود

  bool _isLoading = false;
  String? _resultCategory;
  double? _confidence;

  Future<void> _pickAndUpload() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
    );

    if (result != null) {
      setState(() => _isLoading = true);
      File file = File(result.files.single.path!);

      try {
        final service = CVClassificationService();
        final data = await service.uploadCV(file);

        setState(() {
          _resultCategory = data['category'];
          _confidence = data['confidence'];
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("حصلت مشكلة: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف الألوان بناءً على المود
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : navyColor;
    final Color textSecondary = isDark
        ? Colors.white70
        : navyColor.withOpacity(0.7);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "CV Intelligence",
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 20.sp,
          ),
        ),
        elevation: 0,
        backgroundColor: appBarColor,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textPrimary, size: 18.sp),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              _buildTopIllustration(isDark, textSecondary),
              SizedBox(height: 30.h),
              _buildUploadCard(isDark),
              SizedBox(height: 25.h),
              if (_resultCategory != null)
                _buildResultSection(isDark, cardColor, textPrimary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopIllustration(bool isDark, Color textSecondary) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : navyColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.psychology_outlined,
            color: isDark ? lightGreen : darkGreen,
            size: 40.sp,
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Text(
              "Our AI uses deep learning to match candidates with the right roles.",
              style: TextStyle(
                color: textSecondary,
                fontSize: 13.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard(bool isDark) {
    return GestureDetector(
      onTap: _isLoading ? null : _pickAndUpload,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 40.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    const Color(0xFF003D46),
                    const Color(0xFF0C7779),
                  ] // ألوان أهدى في الدارك
                : [navyColor, darkGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30.r),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : darkGreen).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined, // غيرت الأيقونة لشكل أحدث
                    color: Colors.white,
                    size: 50.sp,
                  ),
                  SizedBox(height: 15.h),
                  Text(
                    "Upload New CV",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Select PDF or Word File",
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildResultSection(bool isDark, Color cardColor, Color textPrimary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Latest Analysis",
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
        SizedBox(height: 15.h),
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(25.r),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.withOpacity(0.1),
            ),
            boxShadow: isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: (isDark ? lightGreen : darkGreen)
                      .withOpacity(0.1),
                  child: Icon(
                    Icons.category,
                    color: isDark ? lightGreen : darkGreen,
                  ),
                ),
                title: Text(
                  "Detected Category",
                  style: TextStyle(
                    color: isDark ? Colors.white38 : Colors.grey,
                    fontSize: 12.sp,
                  ),
                ),
                subtitle: Text(
                  _resultCategory!,
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
              ),
              Divider(
                height: 30.h,
                color: isDark ? Colors.white10 : Colors.grey.shade200,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Matching Accuracy",
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.grey,
                      fontSize: 12.sp,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: lightGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      "${(_confidence! * 100).toStringAsFixed(1)}%",
                      style: TextStyle(
                        color: lightGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: LinearProgressIndicator(
                  value: _confidence,
                  backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
                  color: isDark ? lightGreen : darkGreen,
                  minHeight: 10.h,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
