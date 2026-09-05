import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hireup/disable_people/saveScreen.dart';
import 'accessibility_Help.dart';
import 'accessibilitymenu.dart';
import 'job_details.dart';

class HomeDisable extends StatefulWidget {
  const HomeDisable({super.key});

  @override
  State<HomeDisable> createState() => _HomeDisableState();
}

class _HomeDisableState extends State<HomeDisable> {
  int selectedNavIndex = 0;
  final List<String> savedJobs = [];
  List<dynamic> jobsList = [];
  final Color primaryGreen = const Color(0xFF108A50);

  @override
  void initState() {
    super.initState();
    fetchJobs();
  }

  Future<void> fetchJobs() async {
    // جلب الاختيارات المخزنة من شاشة AccessibilityNeed
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedNeeds = prefs.getStringList('user_needs');

    try {
      // إرسال الطلب ديناميكياً بناءً على الاحتياجات المختارة
      final url = Uri.http('10.0.2.2:8089', '/api/joblistings/search', {
        'accessibilityNeedIds': savedNeeds ?? [],
      });

      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          jobsList = json.decode(response.body);
        });
      } else {
        debugPrint("Failed to load jobs: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching jobs: $e");
    }
  }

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
        title: const Text('Home', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AccessibleCompanyMenu())),
              child: const CircleAvatar(backgroundColor: Color(0xFFE8F5E9), child: Icon(Icons.person_outline, color: Color(0xFF108A50))),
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
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Icon(Icons.tune, color: primaryGreen)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: jobsList.length,
              itemBuilder: (context, index) {
                final job = jobsList[index];
                return _buildJobCard(
                  id: job['id'].toString(),
                  logo: job['companyName']?.isNotEmpty == true ? job['companyName'][0] : 'N',
                  title: job['title'] ?? 'No Title',
                  company: job['companyName'] ?? 'No Company',
                  location: job['location'] ?? 'N/A',
                  salary: job['salaryDisplay'] ?? 'Negotiable',
                  type: 'Full Time',
                  tags: List<String>.from(job['tags'] ?? []),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedNavIndex,
        selectedItemColor: primaryGreen,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) Navigator.push(context, MaterialPageRoute(builder: (context) => const AccessibilityHelpPage()));
          else if (index == 2) Navigator.push(context, MaterialPageRoute(builder: (context) => const AccessibleSavedJobsScreen()));
          else if (index == 3) Navigator.push(context, MaterialPageRoute(builder: (context) => const AccessibleCompanyMenu()));
          else setState(() => selectedNavIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.message_outlined), label: 'Need Help'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildJobCard({required String id, required String logo, required String title, required String company, required String location, required String salary, required String type, required List<String> tags}) {
    bool isSaved = savedJobs.contains(id);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const JobDetailsPage())),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 50, height: 50, decoration: BoxDecoration(color: const Color(0xFFF0F0F0), borderRadius: BorderRadius.circular(10)), child: Center(child: Text(logo, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)))),
                const SizedBox(width: 15),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text(company, style: const TextStyle(color: Colors.grey))])),
                IconButton(onPressed: () => setState(() => isSaved ? savedJobs.remove(id) : savedJobs.add(id)), icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: isSaved ? primaryGreen : Colors.black)),
              ],
            ),
            const SizedBox(height: 15),
            Row(children: [_buildDetailItem(Icons.location_on_outlined, location), const SizedBox(width: 10), _buildDetailItem(Icons.payments_outlined, salary)]),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(children: [Icon(icon, size: 16, color: primaryGreen), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 12))]);
  }
}