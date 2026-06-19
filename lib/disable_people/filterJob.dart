import 'package:flutter/material.dart';



class FilterJobsPage extends StatefulWidget {
  const FilterJobsPage({super.key});

  @override
  State<FilterJobsPage> createState() => _FilterJobsPageState();
}

class _FilterJobsPageState extends State<FilterJobsPage> {
  // المتغيرات لحفظ حالة الاختيارات
  String workArrangement = 'Remote';

  final Color primaryGreen = const Color(0xFF108A50);
  final Color lightGreen = const Color(0xFFD8F3DC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Filter Jobs', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {},
            child: Row(children: [Text('Reset ', style: TextStyle(color: primaryGreen)), Icon(Icons.refresh, size: 16, color: primaryGreen)]),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // --- Header مع الصورة الجديدة ---
                  _buildHeader(),
                  const SizedBox(height: 20),

                  // 1. Work Arrangement Section
                  _buildSectionTitle('Work Arrangement', 'Choose your preferred work type', Icons.filter_list),
                  _buildWorkArrangementOptions(),
                  const SizedBox(height: 20),

                  // 2. Accessibility Features
                  _buildSectionTitle('Accessibility Features', 'Select the features you need', Icons.accessible),
                  _buildCheckboxGrid(['Wheelchair Accessible', 'Elevator Available', 'Accessible Restrooms', 'Quiet Workspace', 'Assistive Tech', 'Service Animal']),

                  // 3. Work Preferences
                  const SizedBox(height: 20),
                  _buildSectionTitle('Work Preferences', 'Choose what works best for you', Icons.access_time),
                  _buildCheckboxGrid(['Flexible Hours', 'Part-time', 'Full-time', 'Internship']),

                  // 4. Job Requirements
                  const SizedBox(height: 20),
                  _buildSectionTitle('Job Requirements', 'Filter jobs based on requirements', Icons.work_outline),
                  _buildCheckboxGrid(['No Heavy Physical Work', 'Simple / Repetitive Tasks']),

                  // 5. Location
                  const SizedBox(height: 20),
                  _buildSectionTitle('Location', 'Where do you want to work?', Icons.location_on_outlined),
                  _buildLocationBox(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Apply Button
          _buildApplyButton(),
        ],
      ),
    );
  }

  // --- Widgets Helpers ---

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Jobs', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryGreen)),
              const Text('Find jobs that match your needs', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        Image.asset(
          'assets/images/filter.png',
          width: 100,
          height: 100,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String sub, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(backgroundColor: lightGreen, child: Icon(icon, color: primaryGreen)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.keyboard_arrow_up),
    );
  }

  Widget _buildWorkArrangementOptions() {
    return Row(
      children: ['Remote', 'On-site', 'Hybrid'].map((option) {
        bool isSelected = workArrangement == option;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => workArrangement = option),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: isSelected ? lightGreen.withOpacity(0.3) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? primaryGreen : Colors.grey.shade200),
              ),
              child: Column(children: [
                Icon(Icons.home, color: isSelected ? primaryGreen : Colors.grey),
                const SizedBox(height: 5),
                Text(option, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? primaryGreen : Colors.black)),
              ]),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCheckboxGrid(List<String> items) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((item) => Container(
        width: MediaQuery.of(context).size.width / 2.3,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [
          const Icon(Icons.check_box, size: 20, color: Colors.green),
          const SizedBox(width: 5),
          Expanded(child: Text(item, style: const TextStyle(fontSize: 12))),
        ]),
      )).toList(),
    );
  }

  Widget _buildLocationBox() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [Icon(Icons.location_on, color: Colors.green), Text(' All Locations')]),
        Icon(Icons.keyboard_arrow_down),
      ]),
    );
  }

  Widget _buildApplyButton() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: primaryGreen,foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.filter_list), Text(' Apply Filters')]),
        ),
      ),
    );
  }
}