import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreenn extends StatefulWidget {
  const HomeScreenn({super.key});

  @override
  State<HomeScreenn> createState() => _HomeScreennState();
}

class _HomeScreennState extends State<HomeScreenn> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF35CA60);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAF9),
      bottomNavigationBar: _buildBottomNav(primaryColor, isDark),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              _buildHeader(isDark),
              SizedBox(height: 25.h),

              // سيمانتك لابيل عشان المكفوفين يعرفوا إن ده مكان البحث
              Semantics(
                label: "حقل البحث عن وظائف، اضغط مرتين للكتابة",
                child: _buildSearchBar(isDark),
              ),

              SizedBox(height: 25.h),
              _buildSectionTitle("التصنيفات المجهزة", isDark),
              SizedBox(height: 12.h),
              _buildAccessibilityFilters(primaryColor, isDark),

              SizedBox(height: 25.h),
              _buildAICard(primaryColor),

              SizedBox(height: 30.h),
              _buildSectionTitle("أحدث الوظائف المتاحة", isDark),
              SizedBox(height: 15.h),

              // إضافة قائمة وظائف أكثر لتجربة "شغالة" فعلياً
              _buildJobCard(
                "أخصائي إدخال بيانات",
                "شركة إكسيد - القاهرة",
                "دوام كامل",
                "مجهز للمكفوفين",
                primaryColor,
                isDark,
                Icons.visibility_off,
              ),
              _buildJobCard(
                "مترجم لغة إشارة",
                "منظمة اليونسكو",
                "عن بُعد",
                "دعم سمعي كامل",
                primaryColor,
                isDark,
                Icons.hearing,
              ),
              _buildJobCard(
                "محاسب مالي",
                "بنك الراجحي - الرياض",
                "دوام حضوري",
                "مجهز حركياً",
                primaryColor,
                isDark,
                Icons.accessible_forward,
              ),
              _buildJobCard(
                "مطور تطبيقات Flutter",
                "شركة نون - دبي",
                "هجين (Hybrid)",
                "مجهز للمكفوفين",
                primaryColor,
                isDark,
                Icons.visibility_off,
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets البناء مع إضافات الـ UX للمكفوفين ---

  Widget _buildJobCard(
    String title,
    String company,
    String type,
    String feature,
    Color primary,
    bool isDark,
    IconData featureIcon,
  ) {
    return Semantics(
      // هنا الـ Screen Reader هيقرأ تفاصيل الوظيفة كلها مرة واحدة بوضوح
      label: "وظيفة $title في $company، المميزات: $feature",
      child: Container(
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.all(20.r), // مساحة أكبر للضغط
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Icon(featureIcon, color: primary, size: 28.sp),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        company,
                        style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 15.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTag(Icons.work_outline, type, Colors.grey),
                _buildTag(featureIcon, feature, primary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ... (بقية الـ Widgets Header و SearchBar و AICard زي ما عملناها) ...
  // مع التأكد من إضافة Semantics label لكل زرار

  Widget _buildBottomNav(Color primary, bool isDark) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: primary,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_filled),
          label: "الرئيسية",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: "المحفوظات"),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble),
          label: "الرسائل",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
      ],
    );
  }

  // دالة الـ Header والـ SearchBar والـ AICard والـ SectionTitle والـ Filters تظل كما هي مع تحسين المسافات
  Widget _buildHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "أهلاً بك، ميهو 👋",
              style: TextStyle(fontSize: 14.sp, color: Colors.grey),
            ),
            Text(
              "استكشف وظيفتك القادمة",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 25.r,
          backgroundImage: const AssetImage('assets/images/user.png'),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: "ابحث عن وظيفة، شركة...",
          prefixIcon: const Icon(Icons.search, color: Color(0xFF35CA60)),
          suffixIcon: const Icon(Icons.mic_rounded, color: Color(0xFF35CA60)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15.h),
        ),
      ),
    );
  }

  Widget _buildAccessibilityFilters(Color primary, bool isDark) {
    List<String> filters = [
      "عمل عن بُعد",
      "مجهز حركياً",
      "ساعات مرنة",
      "دعم لغة إشارة",
    ];
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) => Container(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          decoration: BoxDecoration(
            color: index == 0
                ? primary
                : (isDark ? const Color(0xFF2C2C2C) : Colors.white),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: primary.withOpacity(0.3)),
          ),
          child: Center(
            child: Text(
              filters[index],
              style: TextStyle(
                color: index == 0
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAICard(Color primary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF35CA60), Color(0xFF0B6A4D)],
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "مدربك الذكي (AI)",
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5.h),
                const Text(
                  "تدرب على مقابلات العمل الآن بصوتك واحصل على تقييم!",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 15.h),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: const Text("ابدأ الآن"),
                ),
              ],
            ),
          ),
          Icon(
            Icons.auto_awesome,
            size: 60.r,
            color: Colors.white.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        Text(
          "عرض الكل",
          style: TextStyle(fontSize: 12.sp, color: const Color(0xFF35CA60)),
        ),
      ],
    );
  }
}
