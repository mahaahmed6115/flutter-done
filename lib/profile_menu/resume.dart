import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum UploadStatus { initial, uploading, uploaded }

class AppColors {
  static const Color primaryGreen = Color(0xff35CA60);
  static const Color darkGreen = Color(0xFF0B6A4D);
  static const Color textDark = Color(0xFF1A1D3D);
}

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  UploadStatus cvStatus = UploadStatus.initial;
  double progress = 0;
  Timer? timer;

  String? cvName;
  String? cvSize;

  bool slidesUploaded = false;
  bool imagesUploaded = false;

  final portfolioController = TextEditingController();
  final caseStudyController = TextEditingController();

  // ================= Pickers =================

  Future<void> pickCV() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      final file = result.files.first;

      setState(() {
        cvName = file.name;
        cvSize = "${(file.size / 1024).toStringAsFixed(1)} KB";
        cvStatus = UploadStatus.uploading;
        progress = 0;
      });

      timer = Timer.periodic(const Duration(milliseconds: 40), (t) {
        setState(() {
          if (progress < 1) {
            progress += 0.04;
          } else {
            t.cancel();
            cvStatus = UploadStatus.uploaded;
          }
        });
      });
    }
  }

  Future<void> pickSlides() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'ppt', 'pptx'],
    );
    if (result != null) {
      setState(() => slidesUploaded = true);
    }
  }

  Future<void> pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() => imagesUploaded = true);
    }
  }

  @override
  void dispose() {
    portfolioController.dispose();
    caseStudyController.dispose();
    timer?.cancel();
    super.dispose();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    // 1. تحديد حالة الثيم والألوان الديناميكية
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF8FAF9);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : AppColors.textDark;
    final appBarBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: primaryTextColor,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Resume & Portfolio',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Resume / CV', primaryTextColor),
            SizedBox(height: 14.h),

            _cvCard(cardColor, primaryTextColor),

            SizedBox(height: 30.h),
            _sectionTitle('Portfolio', primaryTextColor),
            SizedBox(height: 14.h),

            _textCard(
              title: 'Portfolio Link',
              hint: 'https://your-portfolio.com',
              controller: portfolioController,
              cardColor: cardColor,
              textColor: primaryTextColor,
              isDark: isDark,
            ),

            _uploadRow(
              title: 'Upload Slides (PDF)',
              uploaded: slidesUploaded,
              onTap: pickSlides,
              cardColor: cardColor,
              textColor: primaryTextColor,
            ),

            _textCard(
              title: 'Case Studies',
              hint: 'Short description or link',
              controller: caseStudyController,
              maxLines: 2,
              cardColor: cardColor,
              textColor: primaryTextColor,
              isDark: isDark,
            ),

            _uploadRow(
              title: 'Upload Images',
              uploaded: imagesUploaded,
              onTap: pickImages,
              cardColor: cardColor,
              textColor: primaryTextColor,
            ),

            SizedBox(height: 90.h),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _saveButton(),
    );
  }

  // ================= CV Card =================

  Widget _cvCard(Color cardColor, Color textColor) {
    return DottedBorder(
      color: AppColors.primaryGreen.withOpacity(.6),
      dashPattern: const [6, 4],
      borderType: BorderType.RRect,
      radius: const Radius.circular(18),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: cvStatus == UploadStatus.initial
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.upload_file,
                    size: 46.sp,
                    color: AppColors.darkGreen,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Upload Resume (PDF, DOC)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _smallButton('Upload CV', pickCV),
                ],
              )
            : cvStatus == UploadStatus.uploading
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Uploading...",
                    style: TextStyle(fontSize: 14.sp, color: textColor),
                  ),
                  SizedBox(height: 15.h),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade100.withOpacity(0.1),
                    color: AppColors.primaryGreen,
                    minHeight: 6,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: TextStyle(fontSize: 12.sp, color: textColor),
                  ),
                ],
              )
            : Row(
                children: [
                  Icon(Icons.picture_as_pdf, color: Colors.red, size: 36.sp),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cvName ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                            color: textColor,
                          ),
                        ),
                        Text(
                          cvSize ?? '',
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: AppColors.primaryGreen),
                ],
              ),
      ),
    );
  }

  // ================= Reusable Widgets =================

  Widget _uploadRow({
    required String title,
    required bool uploaded,
    required VoidCallback onTap,
    required Color cardColor,
    required Color textColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              uploaded ? Icons.check_circle : Icons.upload_file,
              color: uploaded ? AppColors.primaryGreen : AppColors.darkGreen,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _textCard({
    required String title,
    required String hint,
    required TextEditingController controller,
    required Color cardColor,
    required Color textColor,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveButton() {
    return Container(
      width: 0.9.sw,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primaryGreen, AppColors.darkGreen],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          'Save',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _smallButton(String text, VoidCallback onTap) {
    return SizedBox(
      width: 130.w,
      height: 38.h,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, Color textColor) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 17.sp,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }
}
