import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CandidatesScreen extends StatefulWidget {
  const CandidatesScreen({super.key});

  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  final Color navyColor = const Color(0xFF005461);
  final Color darkGreen = const Color(0xFF0C7779);
  final Color lightGreen = const Color(0xFF35CA60); // لون أخضر أوضح للدارك مود

  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    // تشخيص المود الحالي
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // تعريف الألوان بناءً على المود
    final Color bgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF005461);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: isDark ? 0 : 0.5,
        title: Text(
          'Applicants',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.search_rounded, color: textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(isDark, cardColor, textPrimary),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              itemCount: 6,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                return _buildCandidateCard(
                  name: index % 2 == 0 ? 'Maha Ahmed' : 'Himo Mohammed',
                  role: 'Flutter Developer',
                  match: index % 2 == 0 ? '98%' : '85%',
                  status: index % 2 == 0 ? 'Shortlisted' : 'New',
                  isDark: isDark,
                  cardColor: cardColor,
                  textPrimary: textPrimary,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(bool isDark, Color cardColor, Color textPrimary) {
    List<String> filters = ['All', 'New', 'Shortlisted', 'Interview'];
    return Container(
      height: 60.h,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedFilter == filters[index];
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filters[index]),
            child: Container(
              margin: EdgeInsets.only(right: 12.w),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              decoration: BoxDecoration(
                color: isSelected ? darkGreen : cardColor,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected
                      ? darkGreen
                      : (isDark ? Colors.white12 : Colors.grey.shade300),
                ),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.grey[600]),
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCandidateCard({
    required String name,
    required String role,
    required String match,
    required String status,
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
  }) {
    bool isShortlisted = status == 'Shortlisted';

    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: isDark
                    ? Colors.white10
                    : navyColor.withOpacity(0.1),
                child: Text(
                  name[0],
                  style: TextStyle(
                    color: isDark ? lightGreen : navyColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: lightGreen,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? cardColor : Colors.white,
                    width: 2,
                  ),
                ),
                child: Text(
                  match,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  role,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: isDark ? Colors.white38 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                isShortlisted
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: isShortlisted ? lightGreen : Colors.orange,
                size: 22.sp,
              ),
              SizedBox(height: 5.h),
              Text(
                'Details',
                style: TextStyle(
                  color: lightGreen,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
