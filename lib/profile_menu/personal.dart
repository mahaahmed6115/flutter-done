import 'package:flutter/material.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. تحديد حالة الثيم والألوان المتغيرة
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const Color primaryGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

    // الألوان الديناميكية
    final Color scaffoldBg = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF8FAFC);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color primaryTextColor = isDark
        ? Colors.white
        : const Color(0xFF1A1D3D);
    final Color dividerColor = isDark ? Colors.white10 : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220, // رقم ثابت بدل .h
            pinned: true,
            elevation: 0,
            stretch: true,
            backgroundColor: darkGreen,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: 20, // رقم ثابت بدل .sp
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [darkGreen, primaryGreen],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 45, // رقم ثابت بدل .r
                        backgroundImage: AssetImage(
                          'assets/images/Ellipse.png',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Haley Jessica",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22, // رقم ثابت بدل .sp
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "haley.jessica@example.com",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle("General Information", primaryTextColor),
                  const SizedBox(height: 12),

                  _buildInfoCard(
                    cardColor: cardColor,
                    isDark: isDark,
                    children: [
                      _buildInfoTile(
                        Icons.person_outline,
                        "Full Name",
                        "Haley Jessica",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.work_outline,
                        "Job Title",
                        "UX Designer",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.cake_outlined,
                        "Birthday",
                        "15 June 1998",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.transgender,
                        "Gender",
                        "Female",
                        primaryTextColor,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                  _buildSectionTitle("Contact Details", primaryTextColor),
                  const SizedBox(height: 12),

                  _buildInfoCard(
                    cardColor: cardColor,
                    isDark: isDark,
                    children: [
                      _buildInfoTile(
                        Icons.phone_android,
                        "Phone",
                        "+20 123 456 7890",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.location_on_outlined,
                        "Location",
                        "Cairo, Egypt",
                        primaryTextColor,
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  GestureDetector(
                    onTap: () {
                      // تعديل البيانات
                    },
                    child: Container(
                      width: double.infinity,
                      height: 55, // رقم ثابت
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [darkGreen, primaryGreen],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primaryGreen.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "Edit Personal Info",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard({
    required Color cardColor,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoTile(
    IconData icon,
    String label,
    String value,
    Color textColor,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xff35CA60).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Color(0xff35CA60), size: 22),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 12,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildDivider(Color color) {
    return Divider(
      height: 1,
      thickness: 1,
      color: color,
      indent: 65,
      endIndent: 16,
    );
  }
}
