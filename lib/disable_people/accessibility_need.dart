import 'package:flutter/material.dart';
import 'dart:convert'; // مضاف لتحويل الـ JSON
import 'package:http/http.dart' as http; // مضاف لعمل الـ GET Request
import 'accessibility_Profile.dart'; // أو الصفحة التالية في تدفق التطبيق لديكِ

class AccessibilityNeed extends StatefulWidget {
  const AccessibilityNeed({super.key});

  @override
  State<AccessibilityNeed> createState() => _AccessibilityNeedState();
}

class _AccessibilityNeedState extends State<AccessibilityNeed> {
  List<dynamic> _requirements = [];
  bool _isLoading = true;
  bool _hasError = false;

  // قائمة لتخزين الـ IDs التي قام المستخدم بتحديدها (دعم الاختيار المتعدد)
  final List<int> _selectedRequirementIds = [];

  final Color primaryGreen = const Color(0xFF1B4332);
  final Color lightGreen = const Color(0xFFD8F3DC);
  final Color buttonGreen = const Color(0xFF40916C);

  @override
  void initState() {
    super.initState();
    _fetchRequirements(); // جلب المتطلبات فور فتح الشاشة
  }

  // 🌐 دالة جلب متطلبات بيئة العمل من الباك اند
  Future<void> _fetchRequirements() async {
    // تأكدي من تعديل المسار هنا ليتوافق مع الـ API الخاص بـ Workplace Requirements بالباك اند
    final url = Uri.parse('http://10.0.2.2:8089/api/lookups/accessibility-needs');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _requirements = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    } catch (e) {
      debugPrint("Error fetching requirements: $e");
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // دالة مساعدة لتحديد الأيقونة المناسبة بناءً على الـ ID الراجع من السيرفر
  IconData _getIconForRequirement(int id) {
    switch (id) {
      case 1:
        return Icons.screen_search_desktop; // Screen-Reader
      case 2:
        return Icons.hdr_strong;            // High-Contrast UI
      case 3:
        return Icons.chat_bubble_outline;   // Text-First Comm
      case 4:
        return Icons.closed_caption;        // Closed-Captioning
      case 5:
        return Icons.keyboard_alt_outlined; // Keyboard Navigation
      case 6:
        return Icons.chair_alt;             // Physical Workspace
      case 7:
        return Icons.assignment_outlined;   // Written Requirements
      case 8:
        return Icons.more_time;             // Task Breaks
      case 9:
        return Icons.calendar_month;        // Medical Leave
      default:
        return Icons.done_all;              // أي نوع إضافي مستقبلاً
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryGreen),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Your\nAccessibility Need',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1B4332)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Select the accommodations you require in your ideal workplace.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: 0.8, // نسبة التقدم لشاشة المتطلبات
              backgroundColor: lightGreen,
              valueColor: AlwaysStoppedAnimation<Color>(buttonGreen),
            ),
            const SizedBox(height: 30),

            // شاشات الحالة الحية (تحميل - خطأ - عرض)
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF40916C)))
                  : _hasError
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Failed to load requirements", style: TextStyle(color: Colors.red)),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _hasError = false;
                        });
                        _fetchRequirements();
                      },
                      child: const Text("Retry"),
                    )
                  ],
                ),
              )
                  : GridView.builder(
                itemCount: _requirements.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.95, // تم ضبط النسبة قليلاً لتستوعب العناوين الأطول بشكل مريح
                ),
                itemBuilder: (context, index) {
                  final item = _requirements[index];
                  return _buildRequirementCard(
                    id: item['id'],
                    title: item['name'],
                    icon: _getIconForRequirement(item['id']),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _selectedRequirementIds.isEmpty
                      ? null // يظل معطلاً حتى يختار المستخدم متطلباً واحداً على الأقل
                      : () {
                    // الانتقال للشاشة التالية (أو حفظ الداتا ثم الانتقال)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AccessibilityProfilePage(
                          selectedDisability: '', // يمكنكِ تمرير البيانات المطلوبة هنا
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonGreen,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Continue', style: TextStyle(fontSize: 18, color: Colors.white)),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // بناء الكارت بنفس خصائص وأنيميشن الصفحة السابقة ولكن بنظام الاختيار المتعدد
  Widget _buildRequirementCard({required int id, required String title, required IconData icon}) {
    // التحقق إذا كان هذا الـ ID موجوداً في قائمة التحديد
    bool isSelected = _selectedRequirementIds.contains(id);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedRequirementIds.remove(id); // إزالة التحديد إذا ضغط عليه مرة أخرى
          } else {
            _selectedRequirementIds.add(id); // إضافة التحديد
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isSelected ? buttonGreen : Colors.transparent, width: 2),
          boxShadow: [
            BoxShadow(
              color: isSelected ? buttonGreen.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: isSelected ? buttonGreen : lightGreen,
              child: Icon(icon, color: isSelected ? Colors.white : primaryGreen),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3, // للسماح بقراءة العناوين الطويلة دون قص الكلمة
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? buttonGreen : primaryGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}