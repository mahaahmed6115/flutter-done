import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/Homepage.dart';

class JobPreferences extends StatefulWidget {
  const JobPreferences({super.key});

  @override
  State<JobPreferences> createState() => _JobPreferencesState();
}

class _JobPreferencesState extends State<JobPreferences> {
  final List<String> _selectedRoles = [];
  String? _selectedLocation;
  String? _selectedJobType;
  String? _selectedOffice;

  bool _canSave() {
    return _selectedRoles.isNotEmpty &&
        _selectedLocation != null &&
        _selectedJobType != null &&
        _selectedOffice != null;
  }

  @override
  Widget build(BuildContext context) {
    bool isReady = _canSave();
    // تحديد حالة الثيم
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.white;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryTextColor, size: 20.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Job Preferences',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader('Select Job Roles', primaryTextColor),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                _buildMultiChip('Product Designer', isDark),
                _buildMultiChip('Motion Designer', isDark),
                _buildMultiChip('UX Designer', isDark),
                _buildMultiChip('Graphics Designer', isDark),
                _buildMultiChip('Full-Stack Developer', isDark),
                _buildMultiChip('Developer', isDark),
              ],
            ),
            SizedBox(height: 30.h),

            _buildHeader('Select Location', primaryTextColor),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                _buildSingleChip(
                  'Worldwide',
                  _selectedLocation,
                  (v) => setState(() => _selectedLocation = v),
                  isDark,
                ),
                _buildSingleChip(
                  'USA',
                  _selectedLocation,
                  (v) => setState(() => _selectedLocation = v),
                  isDark,
                ),
                _buildSingleChip(
                  'California',
                  _selectedLocation,
                  (v) => setState(() => _selectedLocation = v),
                  isDark,
                ),
              ],
            ),
            SizedBox(height: 30.h),

            _buildHeader('Job Type', primaryTextColor),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                _buildSingleChip(
                  'Full-Time',
                  _selectedJobType,
                  (v) => setState(() => _selectedJobType = v),
                  isDark,
                ),
                _buildSingleChip(
                  'Part-Time',
                  _selectedJobType,
                  (v) => setState(() => _selectedJobType = v),
                  isDark,
                ),
                _buildSingleChip(
                  'Contract',
                  _selectedJobType,
                  (v) => setState(() => _selectedJobType = v),
                  isDark,
                ),
              ],
            ),
            SizedBox(height: 30.h),

            _buildHeader('Office', primaryTextColor),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                _buildSingleChip(
                  'On-Site',
                  _selectedOffice,
                  (v) => setState(() => _selectedOffice = v),
                  isDark,
                ),
                _buildSingleChip(
                  'Remote',
                  _selectedOffice,
                  (v) => setState(() => _selectedOffice = v),
                  isDark,
                ),
                _buildSingleChip(
                  'Hybrid',
                  _selectedOffice,
                  (v) => setState(() => _selectedOffice = v),
                  isDark,
                ),
              ],
            ),
            SizedBox(height: 40.h),

            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: ElevatedButton(
                onPressed: isReady
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Homepage(),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isReady
                      ? const Color(0xFF5E8D5E)
                      : (isDark ? Colors.grey[800] : Colors.grey[300]),
                  disabledBackgroundColor: isDark
                      ? Colors.grey[900]
                      : Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Save',
                  style: TextStyle(
                    color: isReady ? Colors.white : Colors.grey[600],
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildMultiChip(String label, bool isDark) {
    bool isSelected = _selectedRoles.contains(label);
    return ChoiceChip(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selected ? _selectedRoles.add(label) : _selectedRoles.remove(label);
        });
      },
      selectedColor: const Color(0xFF5E8D5E),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : (isDark ? Colors.white70 : Colors.grey[600]),
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected
              ? const Color(0xFF5E8D5E)
              : (isDark ? Colors.white12 : Colors.grey.shade300),
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildSingleChip(
    String label,
    String? currentVal,
    Function(String) onSelected,
    bool isDark,
  ) {
    bool isSelected = currentVal == label;
    return ChoiceChip(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) onSelected(label);
      },
      selectedColor: const Color(0xFF5E8D5E),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : (isDark ? Colors.white70 : Colors.grey[600]),
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected
              ? const Color(0xFF5E8D5E)
              : (isDark ? Colors.white12 : Colors.grey.shade300),
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildHeader(String title, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          'See all',
          style: TextStyle(color: Colors.grey, fontSize: 13.sp),
        ),
      ],
    );
  }
}
