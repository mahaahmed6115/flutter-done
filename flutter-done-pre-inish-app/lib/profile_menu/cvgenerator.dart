import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/ai/webviewcvgenerator.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

class CvGeneratorScreen extends StatefulWidget {
  const CvGeneratorScreen({super.key});

  @override
  State<CvGeneratorScreen> createState() => _CvGeneratorScreenState();
}

class _CvGeneratorScreenState extends State<CvGeneratorScreen> {
  final Map<String, TextEditingController> _controllers = {
    "name": TextEditingController(),
    "job_title": TextEditingController(),
    "email": TextEditingController(),
    "phone": TextEditingController(),
    "location": TextEditingController(),
    "linkedin": TextEditingController(),
    "github": TextEditingController(),
    "profile": TextEditingController(),
    "experience": TextEditingController(),
    "education": TextEditingController(),
    "projects": TextEditingController(),
    "internships": TextEditingController(),
    "skills": TextEditingController(),
    "languages": TextEditingController(),
  };

  bool _isLoading = false;
  String _cvType = "normal";

  Future<void> _generateCv() async {
    setState(() => _isLoading = true);
    final url = Uri.parse('http://10.0.2.2:8000/generate-cv');

    try {
      Map<String, String> body = {};
      _controllers.forEach((key, controller) {
        body[key] = controller.text;
      });
      body["cv_type"] = _cvType;

      print("بيانات الداتا اللي رايحة للسيرفر: $body");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: body,
      );

      if (response.statusCode == 200) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                Webviewcvgenerator(htmlContent: response.body),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Connection Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "HireUp AI",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: const Color(0xFF1B3B2B),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 20.w),
              decoration: const BoxDecoration(
                color: Color(0xFF1B3B2B),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "Professional CV Builder",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Transform your data into a masterpiece",
                    style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  ..._controllers.entries.map(
                        (entry) => Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: TextField(
                        controller: entry.value,
                        decoration: InputDecoration(
                          labelText: entry.key
                              .replaceAll('_', ' ')
                              .toUpperCase(),
                          labelStyle: const TextStyle(color: Color(0xFF1B3B2B)),
                          filled: true,
                          fillColor: const Color(0xFFF0F2F0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.r),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.r),
                            borderSide: const BorderSide(
                              color: Color(0xFF1B3B2B),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2F0),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<String>(
                        value: _cvType,
                        items: ["normal", "enhanced"]
                            .map(
                              (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.toUpperCase()),
                          ),
                        )
                            .toList(),
                        onChanged: (val) => setState(() => _cvType = val!),
                        decoration: const InputDecoration(
                          labelText: "CV MODE",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                  _isLoading
                      ? const CircularProgressIndicator(
                    color: Color(0xFF1B3B2B),
                  )
                      : SizedBox(
                    width: double.infinity,
                    height: 60.h,
                    child: ElevatedButton(
                      onPressed: _generateCv,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B3B2B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                      ),
                      child: const Text(
                        "GENERATE PREMIUM CV",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}