import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'accessibility_Profile.dart';

class AccessibilityNeed extends StatefulWidget {
  const AccessibilityNeed({super.key});

  @override
  State<AccessibilityNeed> createState() => _AccessibilityNeedState();
}

class _AccessibilityNeedState extends State<AccessibilityNeed> {
  List<dynamic> _requirements = [];
  bool _isLoading = true;
  final List<int> _selectedRequirementIds = [];

  @override
  void initState() {
    super.initState();
    _fetchRequirements();
    _loadSavedNeeds();
  }

  Future<void> _loadSavedNeeds() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedNeeds = prefs.getStringList('user_needs');
    if (savedNeeds != null) {
      setState(() {
        _selectedRequirementIds.clear();
        _selectedRequirementIds.addAll(savedNeeds.map((e) => int.parse(e)));
      });
    }
  }

  Future<void> _fetchRequirements() async {
    final url = Uri.parse('http://10.0.2.2:8089/api/lookups/accessibility-needs');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _requirements = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // تحديد نمط الألوان بناءً على إعدادات الجهاز
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFE8F5EC);
    final Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF1B4332);
    final Color borderColor = const Color(0xFF40916C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Accessibility Needs',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                itemCount: _requirements.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemBuilder: (context, index) {
                  final item = _requirements[index];
                  final int id = item['id'];
                  bool isSelected = _selectedRequirementIds.contains(id);
                  return GestureDetector(
                    onTap: () => setState(() => isSelected
                        ? _selectedRequirementIds.remove(id)
                        : _selectedRequirementIds.add(id)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? borderColor : cardColor,
                        border: Border.all(color: borderColor, width: 2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          item['name'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected ? Colors.white : textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ElevatedButton(
                onPressed: _selectedRequirementIds.isEmpty
                    ? null
                    : () async {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.setStringList('user_needs',
                      _selectedRequirementIds.map((e) => e.toString()).toList());
                  if (mounted) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AccessibilityProfilePage(
                                selectedDisability: '')));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: borderColor,
                  disabledBackgroundColor: borderColor.withOpacity(0.3),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Continue',
                    style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}