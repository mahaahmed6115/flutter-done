import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// استيراد الموديل وصفحة التفاصيل الخاصة بمشروعك
import '../model/job_model.dart';
import '../jop_details/jopdetails.dart';

class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key});

  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Job> _searchResults = [];
  bool _isLoading = false;

  // 🌟 دالة البحث المباشرة داخل الكلاس لتتصل بالسيرفر فوراً
  Future<void> _fetchSearchResults(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // الرابط المتوافق مع الـ Swagger الخاص بك
    final url = Uri.parse('http://10.0.2.2:8089/api/joblistings/search?SearchTerm=$query');

    try {
      final response = await http.get(url, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          // تحويل الـ JSON القادم من السيرفر مباشرة إلى قائمة من كائنات Job
          _searchResults = data.map((jsonItem) => Job.fromJson(jsonItem)).toList();
          _isLoading = false;
        });
      } else {
        debugPrint("Search Server Error: ${response.statusCode}");
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Search Exception: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F9);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Search Jobs',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            // حقل البحث الذكي الذي يستدعي الدالة المحلية عند أي تغيير في النص
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true, // يفتح الكيبورد تلقائياً لسرعة الاستخدام
                onChanged: _fetchSearchResults, // استدعاء الدالة مباشرة هنا
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: Color(0xFF5E8D5E)),
                  hintText: 'Type job title, company...',
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // التحكم بما يتم عرضه في الشاشة بناءً على حالة الـ State المحلي
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF5E8D5E)))
                  : _searchController.text.isEmpty
                  ? _buildEmptyState('Type something to explore opportunities')
                  : _searchResults.isEmpty
                  ? _buildEmptyState('No jobs found for "${_searchController.text}"')
                  : ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final job = _searchResults[index];
                  return _buildJobSearchCard(job, cardColor, textColor);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.grey),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildJobSearchCard(Job job, Color cardColor, Color textColor) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => JobDetailsScreen(jobId: job.id)),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.all(15.w),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            job.companyLogoUrl != null
                ? Image.network(
              job.companyLogoUrl!.replaceFirst('localhost', '10.0.2.2'),
              width: 40.w,
              height: 40.h,
              errorBuilder: (_, __, ___) => const Icon(Icons.business, color: Colors.grey),
            )
                : const Icon(Icons.business, color: Colors.grey),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                  Text(job.companyName, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(job.salaryDisplay, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                Text(job.location ?? "Remote", style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}