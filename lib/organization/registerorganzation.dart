import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/organization/home.dart';

class OrganizationRegistrationScreen extends StatefulWidget {
  const OrganizationRegistrationScreen({super.key});

  @override
  State<OrganizationRegistrationScreen> createState() =>
      _OrganizationRegistrationScreenState();
}

class _OrganizationRegistrationScreenState
    extends State<OrganizationRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // تحديد المود الحالي
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // تعريف لوحة الألوان للدارك مود
    final Color backgroundColor = isDarkMode
        ? const Color(0xFF121212)
        : const Color(0xFFF4F7F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final Color inputFillColor = isDarkMode
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFF9FBF9);
    final Color textPrimaryColor = isDarkMode
        ? Colors.white
        : const Color(0xFF0B6A4D);
    final Color labelColor = isDarkMode ? Colors.white70 : Colors.grey.shade500;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // 1. الجزء العلوي الملون (Header Background)
          Container(
            height: 220.h,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 2. AppBar
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  automaticallyImplyLeading:
                      false, // شيلنا السهم التلقائي عشان نستخدم الكاستم
                  leading: IconButton(
                    icon: Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
                    'Company Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.sp,
                    ),
                  ),
                  centerTitle: true,
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      children: [
                        SizedBox(height: 20.h),

                        // 3. كارت المعلومات الأساسية
                        Container(
                          padding: EdgeInsets.all(24.r),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(25.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  isDarkMode ? 0.3 : 0.05,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle(
                                  'General Information',
                                  isDarkMode,
                                ),
                                SizedBox(height: 15.h),
                                _buildModernField(
                                  label: 'Company Name',
                                  controller: _nameController,
                                  icon: Icons.business_rounded,
                                  isDarkMode: isDarkMode,
                                  inputFillColor: inputFillColor,
                                  labelColor: labelColor,
                                ),
                                SizedBox(height: 20.h),
                                _buildModernField(
                                  label: 'Industry',
                                  controller: _industryController,
                                  icon: Icons.category_rounded,
                                  isDarkMode: isDarkMode,
                                  inputFillColor: inputFillColor,
                                  labelColor: labelColor,
                                ),

                                SizedBox(height: 30.h),
                                _buildSectionTitle(
                                  'Reach & Location',
                                  isDarkMode,
                                ),
                                SizedBox(height: 15.h),
                                _buildModernField(
                                  label: 'Headquarters',
                                  controller: _locationController,
                                  icon: Icons.location_on_rounded,
                                  isDarkMode: isDarkMode,
                                  inputFillColor: inputFillColor,
                                  labelColor: labelColor,
                                ),
                                SizedBox(height: 20.h),
                                _buildModernField(
                                  label: 'Website',
                                  controller: _websiteController,
                                  icon: Icons.language_rounded,
                                  isOptional: true,
                                  isDarkMode: isDarkMode,
                                  inputFillColor: inputFillColor,
                                  labelColor: labelColor,
                                ),

                                SizedBox(height: 30.h),
                                _buildSectionTitle('About Us', isDarkMode),
                                SizedBox(height: 15.h),
                                _buildModernField(
                                  label: 'Brief Description',
                                  controller: _descriptionController,
                                  icon: Icons.info_outline_rounded,
                                  maxLines: 4,
                                  isDarkMode: isDarkMode,
                                  inputFillColor: inputFillColor,
                                  labelColor: labelColor,
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 35.h),

                        // 4. زر الإنهاء
                        _buildAnimatedButton(),
                        SizedBox(height: 40.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDarkMode) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w800,
        color: isDarkMode ? const Color(0xFF35CA60) : const Color(0xFF0B6A4D),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildModernField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDarkMode,
    required Color inputFillColor,
    required Color labelColor,
    bool isOptional = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
        color: isDarkMode ? Colors.white : Colors.black,
      ),
      validator: (value) {
        if (!isOptional && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: isOptional ? '$label (Optional)' : label,
        labelStyle: TextStyle(color: labelColor, fontSize: 14.sp),
        prefixIcon: Icon(icon, color: const Color(0xFF35CA60), size: 22.sp),
        filled: true,
        fillColor: inputFillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: BorderSide(
            color: isDarkMode ? Colors.white12 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Color(0xFF35CA60), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        contentPadding: EdgeInsets.all(18.r),
      ),
    );
  }

  Widget _buildAnimatedButton() {
    return GestureDetector(
      onTap: () {
        if (_formKey.currentState!.validate()) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const Home()),
            (route) => false,
          );
        }
      },
      child: Container(
        height: 60.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          gradient: const LinearGradient(
            colors: [Color(0xFF0B6A4D), Color(0xFF35CA60)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF35CA60).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Launch Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 10.w),
              const Icon(Icons.rocket_launch_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
