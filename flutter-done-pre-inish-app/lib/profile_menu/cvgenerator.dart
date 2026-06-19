import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

      // طباعة البيانات للتأكد من إرسال "enhanced" أو "normal" للسيرفر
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
            builder: (context) => WebViewScreen(htmlContent: response.body),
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
      appBar: AppBar(
        title: const Text("CV Generator"),
        backgroundColor: const Color(0xFF5E8D5E),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            ..._controllers.entries.map(
              (entry) => Padding(
                padding: EdgeInsets.only(bottom: 15.h),
                child: TextField(
                  controller: entry.value,
                  decoration: InputDecoration(
                    labelText: entry.key.replaceAll('_', ' ').toUpperCase(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ),
            DropdownButtonFormField<String>(
              value: _cvType,
              items: [
                "normal",
                "enhanced",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _cvType = val!),
              decoration: const InputDecoration(labelText: "CV Mode"),
            ),
            SizedBox(height: 30.h),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 55.h,
                    child: ElevatedButton(
                      onPressed: _generateCv,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5E8D5E),
                      ),
                      child: const Text("Generate CV"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  final String htmlContent;
  const WebViewScreen({super.key, required this.htmlContent});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(widget.htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CV Preview")),
      body: WebViewWidget(controller: _controller),
    );
  }
}
