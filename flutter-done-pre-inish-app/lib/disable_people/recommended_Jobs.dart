import 'package:flutter/material.dart';
// تأكدي من استيراد الملفات هنا بشكل صحيح
import 'accessibility_Help.dart';
import 'job_details.dart';

// تم تغيير اسم الكلاس إلى HomeDisable لمنع أي تضارب في الأسماء
class HomeDisable extends StatefulWidget {
  const HomeDisable({super.key});

  @override
  State<HomeDisable> createState() => _HomeDisableState();
}

class _HomeDisableState extends State<HomeDisable> {
  int selectedNavIndex = 0;
  String selectedFilter = 'Remote Jobs';
  final List<String> savedJobs = [];

  final Color primaryGreen = const Color(0xFF108A50);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold ,),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: GestureDetector(
              onTap: () {},
              child: const CircleAvatar(
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.person_outline, color: Color(0xFF108A50)),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search jobs...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(Icons.tune, color: primaryGreen),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: primaryGreen),
                    const SizedBox(width: 5),
                    const Text('Based on your profile', style: TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: Text('Edit Preferences', style: TextStyle(color: primaryGreen, fontSize: 12)),
                  label: Icon(Icons.tune, size: 14, color: primaryGreen),
                )
              ],
            ),
          ),

          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              children: [
                _buildFilterChip('Remote Jobs'),
                _buildFilterChip('Accessible Workplace'),
                _buildFilterChip('Flexible Hours'),
                _buildFilterChip('No Physical Work'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              children: [
                _buildJobCard(
                  id: '1',
                  logo: 'G.',
                  title: 'Remote Content Writer',
                  company: 'GrowTech Solutions',
                  location: 'Remote',
                  salary: 'EGP 12,000 / Month',
                  type: 'Full Time',
                  tags: ['Fully Remote', 'Flexible Hours', 'No Physical Work'],
                ),
                _buildJobCard(
                  id: '2',
                  logo: 'N',
                  logoColor: Colors.blue,
                  title: 'UI/UX Designer',
                  company: 'Nova Systems',
                  location: 'On-site • Cairo',
                  salary: 'EGP 8,500 / Month',
                  type: 'Part Time',
                  tags: ['Accessible Office', 'Quiet Workspace', 'Flexible Hours'],
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedNavIndex,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedNavIndex = index;
          });

          // التعديل هنا: بعد حذف الأيقونة الثانية، أصبح ترتيب Need Help هو الرقم 1 في الـ index
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AccessibilityHelpPage()),
            );
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(selectedNavIndex == 0 ? Icons.home : Icons.home_outlined),
            label: 'Home',
          ),
          // تم إزالة أيقونة Jobs من هنا تماماً وتحديث الـ indexes تبعا لذلك
          const BottomNavigationBarItem(icon: Icon(Icons.message_outlined), label: 'Need Help'),
          const BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Saved'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildJobCard({
    required String id,
    required String logo,
    required String title,
    required String company,
    required String location,
    required String salary,
    required String type,
    required List<String> tags,
    Color logoColor = Colors.black,
  }) {
    bool isSaved = savedJobs.contains(id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const JobDetailsPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: const Color(0xFFF0F0F0), borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text(logo, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: logoColor))),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(company, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (isSaved) {
                        savedJobs.remove(id);
                      } else {
                        savedJobs.add(id);
                      }
                    });
                  },
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? primaryGreen : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _buildDetailItem(Icons.location_on_outlined, location),
                const SizedBox(width: 15),
                _buildDetailItem(Icons.payments_outlined, salary),
                const SizedBox(width: 15),
                _buildDetailItem(Icons.access_time, type),
              ],
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: tags.map((tag) => _buildTagItem(tag)).toList(),
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('View Details', style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
                Icon(Icons.arrow_forward, color: primaryGreen, size: 18),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.green),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: Colors.black87)),
      ],
    );
  }

  Widget _buildTagItem(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFFF1F8F4), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: primaryGreen, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}