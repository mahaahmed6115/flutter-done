import 'package:flutter/material.dart';
import 'package:hireup/disable_people/recommended_Jobs.dart';
// قم بتغيير هذا المسار واسم الملف حسب مكان صفحة الـ Login عندك في المشروع

import '../sign_in_screens/login.dart';

class AccessibilityProfilePage extends StatefulWidget {
  final String selectedDisability;

  const AccessibilityProfilePage({super.key, required this.selectedDisability});

  @override
  State<AccessibilityProfilePage> createState() => _AccessibilityProfilePageState();
}

class _AccessibilityProfilePageState extends State<AccessibilityProfilePage> {
  String selectedWorkPreference = 'Remote';
  bool isAccessibleNeeded = true;
  String selectedEducation = "Bachelor's Degree";
  String selectedExperience = "3-5 Years";

  final Color primaryGreen = const Color(0xFF108A50);
  final Color headerGreen = const Color(0xFF12935A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: headerGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Accessibility Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Work Preference',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      buildWorkOption('Remote'),
                      const SizedBox(width: 10),
                      buildWorkOption('On-site'),
                      const SizedBox(width: 10),
                      buildWorkOption('Hybrid'),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text('Skills',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Enter your skills',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Add', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text('Education',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  buildDropdownField(selectedEducation, (String? newValue) {
                    setState(() { selectedEducation = newValue!; });
                  }, ["Bachelor's Degree", "Master's Degree", "PhD", "High School"]),

                  const SizedBox(height: 25),

                  const Text('Experience',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  buildDropdownField(selectedExperience, (String? newValue) {
                    setState(() { selectedExperience = newValue!; });
                  }, ["1-2 Years", "3-5 Years", "5-10 Years", "10+ Years"]),

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () => setState(() => isAccessibleNeeded = !isAccessibleNeeded),
                    child: Row(
                      children: [
                        Checkbox(
                          value: isAccessibleNeeded,
                          activeColor: primaryGreen,
                          onChanged: (val) => setState(() => isAccessibleNeeded = val!),
                        ),
                        const Text('Accessible Workplace Needed',
                            style: TextStyle(fontSize: 14, color: Colors.black87)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        // تم تعديل الانتقال هنا ليفتح صفحة الـ Login
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Login(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 2,
                      ),
                      child: const Text('Continue',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWorkOption(String label) {
    bool isSelected = selectedWorkPreference == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedWorkPreference = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? primaryGreen : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) const Icon(Icons.check, color: Colors.white, size: 16),
                if (isSelected) const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black54,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDropdownField(String currentValue, ValueChanged<String?> onChanged, List<String> items) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blueGrey),
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}