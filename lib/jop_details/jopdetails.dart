import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../service/job_service.dart';
import 'apply_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final int jobId;

  const JobDetailsScreen({super.key, required this.jobId});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  late Future<Map<String, dynamic>?> jobFuture;
  bool isSaved = false;

  @override
  void initState() {
    super.initState();
    jobFuture = JobService.getJobDetails(widget.jobId);
  }

  void _handleSave() {
    // تحديد المود الحالي عشان نغير لون الرسالة
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    setState(() {
      isSaved = !isSaved;
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved ? 'Added to Saved' : 'Removed from Saved',
          style: TextStyle(
            // لو دارك مود نخلي الكتابة سودة عشان تباين الخلفية الفاتحة
            color: isDarkMode ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        // في الدارك مود بنستخدم لون فاتح (رمادي) وفي اللايت بنرجع للكحلي
        backgroundColor: isDarkMode
            ? Colors.grey[300]
            : const Color(0xFF1A1D3D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // تشخيص إذا كان الموبايل شغال دارك مود ولا لأ
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // تعريف الألوان بناءً على المود
    const Color primaryGreen = Color(0xFF5E8D5E);
    final Color backgroundColor = isDarkMode
        ? const Color(0xFF121212)
        : Colors.white;
    final Color textPrimaryColor = isDarkMode
        ? Colors.white
        : const Color(0xFF1A1D3D);
    final Color textSecondaryColor = isDarkMode
        ? Colors.white70
        : const Color(0xFF4A4A4A);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: FutureBuilder<Map<String, dynamic>?>(
        future: jobFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }
          if (!snapshot.hasData) {
            return Center(
              child: Text('No Data', style: TextStyle(color: textPrimaryColor)),
            );
          }

          final job = snapshot.data!;
          final logo = job['companyLogoUrl'] ?? '';
          final role = job['title'] ?? '';
          final company = job['companyName'] ?? '';
          final salary = job['salaryDisplay'] ?? '';
          final location = job['location'] ?? '';
          final description = job['description'] ?? '';
          final requirements = job['requirements'] ?? '';
          final about = job['aboutCompany'] ?? '';
          final tags = List<String>.from(job['tags'] ?? []);

          return Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: screenHeight * 0.45,
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/background.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.03,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.arrow_back_ios_new,
                                  color: Colors.white,
                                  size: screenWidth * 0.06,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              IconButton(
                                icon: Icon(
                                  isSaved
                                      ? Icons.bookmark
                                      : Icons.bookmark_add_outlined,
                                  color: isSaved ? Colors.yellow : Colors.white,
                                  size: screenWidth * 0.07,
                                ),
                                onPressed: _handleSave,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Container(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: isDarkMode
                                ? [
                                    const BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                          child: logo.isNotEmpty
                              ? Image.network(
                                  logo.replaceFirst('localhost', '10.0.2.2'),
                                  width: screenWidth * 0.12,
                                  height: screenWidth * 0.12,
                                )
                              : Icon(
                                  Icons.business,
                                  size: screenWidth * 0.12,
                                  color: Colors.blue,
                                ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          role,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.065,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          company,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: screenWidth * 0.045,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.03),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          children: tags
                              .map((tag) => _buildTopTag(tag, screenWidth))
                              .toList(),
                        ),
                        SizedBox(height: screenHeight * 0.035),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildHeaderInfo(salary, 'Salary', screenWidth),
                            _buildHeaderInfo(location, 'Location', screenWidth),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.01),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      TabBar(
                        labelColor: primaryGreen,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: primaryGreen,
                        indicatorWeight: 4,
                        dividerColor: Colors.transparent,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                        tabs: const [
                          Tab(text: 'Description'),
                          Tab(text: 'Requirement'),
                          Tab(text: 'About'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildTabContent(
                              description,
                              screenWidth,
                              textSecondaryColor,
                            ),
                            _buildTabContent(
                              requirements,
                              screenWidth,
                              textSecondaryColor,
                            ),
                            _buildTabContent(
                              about,
                              screenWidth,
                              textSecondaryColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  screenWidth * 0.06,
                  screenHeight * 0.01,
                  screenWidth * 0.06,
                  screenHeight * 0.03,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.065,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ApplyJobScreen(jobId: widget.jobId),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Apply Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabContent(String text, double screenWidth, Color textColor) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: screenWidth * 0.038,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildTopTag(String label, double screenWidth) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.015,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.032,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(String value, String label, double screenWidth) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.042,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: screenWidth * 0.032,
          ),
        ),
      ],
    );
  }
}
