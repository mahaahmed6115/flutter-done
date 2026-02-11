import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/main.dart'; // مهم جداً عشان themeNotifier

class ElevenLabsWebView extends StatefulWidget {
  const ElevenLabsWebView({super.key});

  @override
  State<ElevenLabsWebView> createState() => _ElevenLabsWebViewState();
}

class _ElevenLabsWebViewState extends State<ElevenLabsWebView> {
  WebViewController? _controller;
  bool _isLoading = true;

  final Color primaryGreen = const Color(0xff35CA60);
  final Color darkGreen = const Color(0xFF0B6A4D);

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    var status = await Permission.microphone.request();
    if (status.isDenied) return;

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      );

    if (controller.platform is AndroidWebViewController) {
      final androidController = controller.platform as AndroidWebViewController;
      await androidController.setMediaPlaybackRequiresUserGesture(false);
      await androidController.setOnPlatformPermissionRequest(
        (PlatformWebViewPermissionRequest request) => request.grant(),
      );
    }

    await controller.loadHtmlString('''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <style>
          body, html {
            margin: 0; padding: 0; height: 100%; width: 100%;
            background: transparent;
            overflow: hidden;
          }
          elevenlabs-convai {
            width: 100%;
            height: 100%;
            display: block;
          }
        </style>
      </head>
      <body>
        <elevenlabs-convai agent-id="agent_7001k85skwdre9v91v9sxd50qva9"></elevenlabs-convai>
        <script src="https://elevenlabs.io/convai-widget/index.js" async type="text/javascript"></script>
      </body>
      </html>
    ''', baseUrl: "https://elevenlabs.io");

    if (mounted) setState(() => _controller = controller);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        // ألوان ديناميكية
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final textColor = isDark ? Colors.white70 : Colors.white;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                // التعديل هنا: الجرادينت بيبقى أغمق شوية في الدارك مود عشان يريح العين
                colors: isDark
                    ? [const Color(0xFF063A2B), const Color(0xFF1B6A34)]
                    : [darkGreen, primaryGreen],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  SizedBox(height: 15.h),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25.r),
                        child: Stack(
                          children: [
                            Container(
                              color: cardColor, // خلفية الكارد متغيرة حسب الثيم
                              child: _controller != null
                                  ? WebViewWidget(controller: _controller!)
                                  : const SizedBox.shrink(),
                            ),
                            if (_isLoading)
                              const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.green,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: Text(
                      "AI Interview Assistant is listening...",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13.sp,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 22.sp,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            "HireUP AI",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: const BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }
}
