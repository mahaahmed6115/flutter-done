import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/jop_details/success_screen.dart';
import '../service/job_service.dart';

class ApplyJobScreen extends StatefulWidget {
  final int jobId;

  const ApplyJobScreen({super.key, required this.jobId});

  @override
  State<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends State<ApplyJobScreen> {
  late Future<Map<String, dynamic>?> jobFuture;

  bool isProfileSelected = false;
  bool isResumeSelected = false;
  String? _uploadedResumeName;

  TextEditingController coverLetterController = TextEditingController();

  bool get isReadyToApply => isProfileSelected && isResumeSelected;

  @override
  void initState() {
    super.initState();
    jobFuture = JobService.getJobDetails(widget.jobId);
  }

  Future<void> _pickPDF() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _uploadedResumeName = result.files.single.name;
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
        future: jobFuture,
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

          // حماية من الـ Null: تأكدي إن المفاتيح دي مطابقة للي جاي من الـ API
          // لو السيرفر بيبعت "title" استبدلي "role" بـ "title"
          final String roleName = job['title'] ?? job['role'] ?? 'Unknown Role';
          final String companyName = job['companyName'] ?? 'Unknown Company';
          final String salaryInfo =
              job['salaryDisplay'] ?? job['salary'] ?? 'Negotiable';
          final String locationInfo = job['location'] ?? 'Remote';
          final String? logoUrl = job['companyLogoUrl'] ?? job['companyLogo'];

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                                logoUrl.toString().replaceFirst(
                                  'localhost',
                                  '10.0.2.2',
                                ),
                                width: 40,
                                height: 40,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.business, size: 40),
                              )
                            : Icon(
                                Icons.business,
                                size: 40,
                                color: textPrimary,
                              ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              roleName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              companyName,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            salaryInfo,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                              color: primaryGreen,
                            ),
                          ),
                          Text(
                            locationInfo,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 25.h),

                Text(
                  'Select a profile',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                GestureDetector(
                  onTap: () => setState(() => isProfileSelected = true),
                  child: Container(
                    width: 160.w,
                    padding: EdgeInsets.all(15.w),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isProfileSelected ? Colors.blue : borderColor,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 35.r,
                              backgroundImage: const AssetImage(
                                'assets/images/Ellipse.png',
                              ),
                            ),
                            if (isProfileSelected)
                              const Positioned(
                                right: 0,
                                top: 0,
                                child: CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.blue,
                                  child: Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Maha Ahmed',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'CS Student',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 25.h),

                Text(
                  'Select a resume',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                GestureDetector(
                  onTap: _pickPDF,
                  child: Container(
                    padding: EdgeInsets.all(15.w),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: isResumeSelected ? Colors.blue : borderColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isResumeSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: isResumeSelected ? Colors.blue : textSecondary,
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          _uploadedResumeName ?? 'Resume.pdf',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 25.h),

                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      const TextSpan(text: 'Cover Letter '),
                      TextSpan(
                        text: '(Optional)',
                        style: TextStyle(
                          color: textSecondary,
                          fontWeight: FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  height: 110.h,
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
                SizedBox(height: 30.h),

                SizedBox(
                  width: double.infinity,
                  height: 58.h,
                  child: ElevatedButton(
                    onPressed: isReadyToApply
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SuccessScreen(
                                  companyName: companyName,
                                  jobRole: roleName,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReadyToApply
                          ? primaryGreen
                          : (isDark ? Colors.white12 : Colors.grey[300]),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      'Apply Now',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: isReadyToApply ? Colors.white : textSecondary,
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
