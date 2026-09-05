import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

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
          onNavigationRequest: (NavigationRequest request) async {
            String url = request.url;

            // طباعة الرابط في الـ Debug Console لمتابعة المسار المستدعى بدقة
            debugPrint("🔗 WebView Triggered URL: $url");

            // فحص شامل: هل الرابط يحتوي على كلمة download أو ينتهي بـ .pdf؟
            if (url.contains('/download') || url.toLowerCase().contains('.pdf')) {

              // حل مشكلة الروابط النسبية لو السيرفر أرجعها بدون الـ IP
              if (url.startsWith('/')) {
                url = 'http://10.0.2.2:8000$url';
              } else if (!url.startsWith('http')) {
                // لو الرابط جاء مثلاً كـ "download/filename.pdf"
                url = 'http://10.0.2.2:8000/$url';
              }

              debugPrint("🚀 Launching External Download URL: $url");

              try {
                final Uri downloadUri = Uri.parse(url);
                // استخدام mode الخارجي لإجبار النظام على فتح أداة أو متصفح التحميل الخارجي
                await launchUrl(
                  downloadUri,
                  mode: LaunchMode.externalApplication,
                );
              } catch (e) {
                debugPrint("❌ Failed to launch download URL: $e");
              }

              // منع الـ WebView تماماً من تحميل الرابط داخلياً (يمنع الشاشة البيضاء)
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
    // تمرير الـ Base URL للسيرفر لكي يفهم الـ WebView أي روابط نسبية داخل الـ HTML
      ..loadHtmlString(widget.htmlContent, baseUrl: 'http://10.0.2.2:8000');
  }

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF005461); // التزام بالهوية اللونية الجديدة

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "CV Preview",
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
        backgroundColor: navyColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}