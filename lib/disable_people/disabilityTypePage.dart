import 'package:flutter/material.dart';
import 'dart:convert'; // مضاف لتحويل الـ JSON
import 'package:http/http.dart' as http; // مضاف لعمل الـ GET Request

// 👈 قمنا بتغيير الـ import ليتوجه إلى شاشة المتطلبات الجديدة والتسهيلات
import 'accessibility_need.dart';


class DisabilityTypePage extends StatefulWidget {
  const DisabilityTypePage({super.key});

  @override
  State<DisabilityTypePage> createState() => _DisabilityTypePageState();
}

class _DisabilityTypePageState extends State<DisabilityTypePage> {
  // لتخزين القائمة القادمة من الباك اند ديناميكياً
  List<dynamic> _disabilityTypes = [];
  bool _isLoading = true;
  bool _hasError = false;

  // حفظ الـ id الخاص بالنوع المحدد بدلاً من الـ String فقط
  int? _selectedDisabilityId;
  String _selectedDisabilityName = "";

  final Color primaryGreen = const Color(0xFF1B4332);
  final Color lightGreen = const Color(0xFFD8F3DC);
  final Color buttonGreen = const Color(0xFF40916C);

  @override
  void initState() {
    super.initState();
    _fetchDisabilityTypes(); // جلب البيانات فور فتح الشاشة
  }

  // 🌐 دالة جلب أنواع الإعاقات من الباك اند
  Future<void> _fetchDisabilityTypes() async {
    final url = Uri.parse('http://10.0.2.2:8089/api/lookups/disability-types');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _disabilityTypes = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    } catch (e) {
      debugPrint("Error fetching lookups: $e");
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // دالة مساعدة لتحديد الأيقونة المناسبة بناءً على الـ ID الراجع من السيرفر
  IconData _getIconForDisability(int id) {
    switch (id) {
      case 1:
        return Icons.visibility; // Visual Disability
      case 2:
        return Icons.hearing;    // Hearing Disability
      case 3:
        return Icons.accessible; // Physical/Mobility
      case 4:
        return Icons.psychology; // Neurodivergence / Cognitive
      case 5:
        return Icons.medical_services_outlined; // Chronic Illness
      default:
        return Icons.add;        // أي نوع إضافي مستقبلاً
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
              'Select Your\nDisability Type',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1B4332)),
            ),
            const SizedBox(height: 10),
            const Text(
              'We\'ll help you find the most suitable jobs based on your needs.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: 0.6,
              backgroundColor: lightGreen,
              valueColor: AlwaysStoppedAnimation<Color>(buttonGreen),
            ),
            const SizedBox(height: 30),

            // شاشات الحالة: تحميل، خطأ، أو عرض البيانات
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF40916C)))
                  : _hasError
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Failed to load categories", style: TextStyle(color: Colors.red)),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _hasError = false;
                        });
                        _fetchDisabilityTypes();
                      },
                      child: const Text("Retry"),
                    )
                  ],
                ),
              )
                  : GridView.builder(
                itemCount: _disabilityTypes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final item = _disabilityTypes[index];
                  return _buildCategoryCard(
                    id: item['id'],
                    title: item['name'],
                    icon: _getIconForDisability(item['id']),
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
                  onPressed: _selectedDisabilityId == null
                      ? null
                      : () {
                    // 👈 التعديل الرئيسي هنا: الانتقال إلى صفحة التسهيلات والمتطلبات وتمرير البيانات المحددة
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const  AccessibilityNeed (),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonGreen,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Row(
                    mainAxisAlignment:MainAxisAlignment.center,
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

  Widget _buildCategoryCard({required int id, required String title, required IconData icon}) {
    bool isSelected = _selectedDisabilityId == id;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedDisabilityId = id;
        _selectedDisabilityName = title;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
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