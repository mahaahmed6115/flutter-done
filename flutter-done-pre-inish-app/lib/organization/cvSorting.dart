import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class AnalyzeCvPage extends StatefulWidget {
  const AnalyzeCvPage({super.key});

  @override
  State<AnalyzeCvPage> createState() => _AnalyzeCvPageState();
}

class _AnalyzeCvPageState extends State<AnalyzeCvPage> {
  // 1. تعريف المتغيرات اللي كانت مسببة الإيرور
  bool _isLoading = false;
  String? _analysisResult;
  String? _selectedFileName;
  File? _cvFile;

  // 2. دالة اختيار ملف الـ CV من الموبايل
  Future<void> _pickCV() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _cvFile = File(result.files.single.path!);
        _selectedFileName = result.files.single.name;
        _analysisResult = null;
      });
    }
  }

  // 3. دالة إرسال الملف للـ API (باستخدام http)
  Future<void> _uploadAndAnalyzeCv() async {
    if (_cvFile == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // ملحوظة: لو شغال emulator أندرويد غيري localhost لـ 10.0.2.2
      var url = Uri.parse('http://10.0.2.2:8000/analyze-cv');
      var request = http.MultipartRequest('POST', url);

      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        _cvFile!.path,
        filename: _cvFile!.path.split('/').last,
      );
      request.files.add(multipartFile);

      request.headers.addAll({
        'accept': 'application/json',
      });

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data['success'] == true) {
          setState(() {
            _analysisResult = data['analysis'];
          });
        } else {
          _showErrorSnackBar("حدث خطأ في التحليل من جهة السيرفر.");
        }
      } else {
        _showErrorSnackBar("فشل الطلب بكود: ${response.statusCode}");
      }
    } catch (e) {
      _showErrorSnackBar("فشل الاتصال بالسيرفر: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // دالة عرض رسائل الخطأ
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CareerBot - CV Analysis'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // زرار اختيار ملف الـ PDF
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickCV,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('اختر ملف الـ CV (PDF)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 10),

            // عرض اسم الملف المختار
            if (_selectedFileName != null)
              Text(
                "الملف المختار: $_selectedFileName",
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            const SizedBox(height: 20),

            // زرار التحليل
            ElevatedButton(
              onPressed: (_cvFile == null || _isLoading) ? null : _uploadAndAnalyzeCv,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ابدأ التحليل الآن', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),
            const Divider(thickness: 2),
            const SizedBox(height: 10),

            // مكان عرض النتيجة
            Expanded(
              child: _analysisResult != null
                  ? Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _analysisResult!,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                    textDirection: TextDirection.rtl, // لضبط اتجاه النص العربي
                  ),
                ),
              )
                  : const Center(
                child: Text(
                  'قم برفع الـ CV الخاص بك لعرض التحليل هنا.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}