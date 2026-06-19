import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

class Webviewcvgenerator extends StatefulWidget {
  final String htmlContent;
  const Webviewcvgenerator({super.key, required this.htmlContent});

  @override
  State<Webviewcvgenerator> createState() => _WebviewcvgeneratorState();
}

class _WebviewcvgeneratorState extends State<Webviewcvgenerator> {
  late WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            debugPrint("تم الضغط على رابط: ${request.url}");
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString(widget.htmlContent);
  }

  // دالة اختيارية لمحاولة تحميل الملف مباشرة إذا كان الرابط معروفاً
  Future<void> _downloadCv() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "جاري محاولة التحميل... تأكدي من حل خطأ السيرفر 500 أولاً",
        ),
      ),
    );
    // يمكنك إضافة منطق التحميل هنا بمجرد أن يقوم الفريق بإصلاح الـ Backend
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CV Preview"),
        backgroundColor: const Color(0xFF5E8D5E),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _downloadCv, // زر تحميل إضافي كحل بديل
          ),
        ],
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
