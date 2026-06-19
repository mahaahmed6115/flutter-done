import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/jop_details/success_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../service/job_service.dart';

class ApplyJobScreen extends StatefulWidget {
  final int jobId;

  const ApplyJobScreen({super.key, required this.jobId});

  @override
  State<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends State<ApplyJobScreen> {
  late Future<Map<String, dynamic>?> _jobFuture;

  bool isResumeSelected = false;
  String? _uploadedResumeName;
  String? _uploadedResumePath;
  bool _isLoading = false;

  String? _authToken;
  String? _userId;

  final TextEditingController coverLetterController = TextEditingController();

  // 🌟 تم تعديل الشرط ليعتمد فقط على السيرة الذاتية والتحميل
  bool get isReadyToApply => isResumeSelected && !_isLoading;

  @override
  void initState() {
    super.initState();
    _jobFuture = JobService.getJobDetails(widget.jobId);
    _loadUserCredentials();
  }

  Future<void> _loadUserCredentials() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('token');
    _userId = prefs.getString('userId');
    if (mounted) setState(() {});
  }

  Future<void> _pickPDF() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _uploadedResumeName = result.files.single.name;
        _uploadedResumePath = result.files.single.path;
        isResumeSelected = true;
      });

      final bool isDark = Theme.of(context).brightness == Brightness.dark;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selected: $_uploadedResumeName',
            style: TextStyle(color: isDark ? Colors.black : Colors.white),
          ),
          backgroundColor: isDark ? Colors.grey[300] : const Color(0xFF5E8D5E),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submitApplication(String companyName, String roleName) async {
    if (_uploadedResumePath == null) return;

    if (_authToken == null || _authToken!.isEmpty) {
      _showErrorSnackBar("جلسة العمل منتهية، يرجى تسجيل الدخول مجدداً.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      var url = Uri.parse('http://10.0.2.2:8089/api/JobApplications/apply-job');
      var request = http.MultipartRequest('POST', url);

      request.headers['Authorization'] = 'Bearer $_authToken';
      request.headers['Accept'] = 'application/json';

      request.fields['JobListingId'] = widget.jobId.toString();
      request.fields['CoverLetter'] = coverLetterController.text;
      request.fields['userId'] = _userId ?? "1";

      var file = await http.MultipartFile.fromPath(
          'ResumeFile',
          _uploadedResumePath!
      );
      request.files.add(file);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => SuccessScreen(
                companyName: companyName,
                jobRole: roleName,
              ),
            ),
          );
        }
      } else {
        _showErrorSnackBar("فشل التقديم (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      _showErrorSnackBar("حدث خطأ في الاتصال بالخادم: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    const Color primaryGreen = Color(0xFF5E8D5E);
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.grey[50]!;
    final Color borderColor = isDark ? Colors.white12 : Colors.grey.shade300;
    final Color textPrimary = isDark ? Colors.white : Colors.black;
    final Color textSecondary = isDark ? Colors.white70 : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Apply',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _jobFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text(
                'Error loading data',
                style: TextStyle(color: textPrimary),
              ),
            );
          }

          final job = snapshot.data!;
          final String roleName = job['title'] ?? job['role'] ?? 'Unknown Role';
          final String companyName = job['companyName'] ?? 'Unknown Company';
          final String salaryInfo = job['salaryDisplay'] ?? job['salary'] ?? 'Negotiable';
          final String locationInfo = job['location'] ?? 'Remote';
          final String? logoUrl = job['companyLogoUrl'] ?? job['companyLogo'];

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // كارت تفاصيل الوظيفة الأعلى
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: logoUrl != null
                            ? Image.network(
                          logoUrl.toString().replaceFirst('localhost', '10.0.2.2'),
                          width: 40,
                          height: 40,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.business, size: 40),
                        )
                            : Icon(Icons.business, size: 40, color: textPrimary),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              roleName,
                              style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary, fontSize: 16.sp),
                            ),
                            Text(
                              companyName,
                              style: TextStyle(color: textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            salaryInfo,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: primaryGreen),
                          ),
                          Text(
                            locationInfo,
                            style: TextStyle(fontSize: 11.sp, color: textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 25.h),

                // عنوان قسم السيرة الذاتية
                Text(
                  'Upload your resume',
                  style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary, fontSize: 16.sp),
                ),
                SizedBox(height: 12.h),

                // 🌟 كارت السيرة الذاتية المطور والمعدل
                GestureDetector(
                  onTap: _pickPDF,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 15.w),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(
                        color: isResumeSelected ? primaryGreen : borderColor,
                        width: isResumeSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22.r,
                          backgroundColor: isResumeSelected
                              ? primaryGreen.withOpacity(0.1)
                              : (isDark ? Colors.white10 : Colors.grey[200]),
                          child: Icon(
                            isResumeSelected ? Icons.picture_as_pdf : Icons.cloud_upload_outlined,
                            color: isResumeSelected ? primaryGreen : textSecondary,
                          ),
                        ),
                        SizedBox(width: 15.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _uploadedResumeName ?? 'Select CV / Resume',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: textPrimary
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                isResumeSelected ? 'Tap to change file' : 'Supported format: PDF only',
                                style: TextStyle(fontSize: 12.sp, color: textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (isResumeSelected)
                          const Icon(Icons.check_circle, color: primaryGreen),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 25.h),

                // قسم الـ Cover Letter
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: textPrimary, fontSize: 16.sp, fontWeight: FontWeight.bold),
                    children: [
                      const TextSpan(text: 'Cover Letter '),
                      TextSpan(text: '(Optional)', style: TextStyle(color: textSecondary, fontWeight: FontWeight.normal, fontSize: 12.sp)),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  height: 120.h,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: borderColor),
                  ),
                  child: TextField(
                    controller: coverLetterController,
                    maxLines: null,
                    style: TextStyle(color: textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Tell us why you are a good fit...',
                      hintStyle: TextStyle(color: textSecondary),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                SizedBox(height: 35.h),

                // زر التقديم النهائي
                SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    onPressed: isReadyToApply ? () => _submitApplication(companyName, roleName) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReadyToApply ? primaryGreen : (isDark ? Colors.white12 : Colors.grey[300]),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                        : Text(
                      'Apply Now',
                      style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: isReadyToApply ? Colors.white : textSecondary
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }
}