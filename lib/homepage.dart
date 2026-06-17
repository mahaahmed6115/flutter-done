import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hireup/jop_details/jopdetails.dart';
import 'package:hireup/message_screens/messagescreen.dart';
import 'package:hireup/profile_menu/ProfileMenu.dart';
import 'package:hireup/saved.dart';
import 'package:hireup/service/job_service.dart';
import 'package:hireup/constant.dart'; // استدعاء التوكن المركزي
import 'package:hireup/model/user_model.dart';
import 'package:hireup/model/user_service.dart';
import 'Notifcations.dart';
import 'ai/ElevenLabsWebView.dart';
import 'model/job_model.dart';
import 'dart:math' as math;

List<Job> savedJobs = [];

class PromoData {
  final String title;
  final String desc;
  final String backDesc;
  final IconData icon;
  final Color color;
  bool isFlipped;

  PromoData({
    required this.title,
    required this.desc,
    required this.backDesc,
    required this.icon,
    required this.color,
    this.isFlipped = false,
  });
}

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _currentIndex = 0;
  UserProfileModel? userProfile; // بيانات صاحب التوكن
  bool isLoadingData = true;

  final List<PromoData> _promoItems = [
    PromoData(
      title: "AI Talent Match",
      desc: "98% Match with your skills",
      backDesc:
          "Our AI analyzes 50+ data points from your CV to match you with high-paying roles.",
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFF6C896C),
    ),
    PromoData(
      title: "CV Classification",
      desc: "Smart sorting for your resume",
      backDesc:
          "Our engine ranks your experience against global industry standards automatically.",
      icon: Icons.psychology_rounded,
      color: const Color(0xFF346234),
    ),
    PromoData(
      title: "HireUP Premium",
      desc: "Unlock all pro features",
      backDesc:
          "Get priority applications and direct chat with top recruiters in the tech industry.",
      icon: Icons.verified_user_rounded,
      color: const Color(0xFF5A7863),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final service = UserService();
    // استخدام التوكن المركزي من constant.dart
    final data = await service.getUserProfile(AppConstants.userToken);
    if (mounted) {
      setState(() {
        userProfile = data;
        isLoadingData = false;
      });
    }
  }

  void _toggleSaveJob(Job job) {
    setState(() {
      final index = savedJobs.indexWhere((j) => j.id == job.id);
      if (index != -1) {
        savedJobs.removeAt(index);
        _showStatusMessage('Removed from Saved');
      } else {
        savedJobs.add(job);
        _showStatusMessage('Added to Saved');
      }
    });
  }

  void _showStatusMessage(String message) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? Colors.grey[300] : const Color(0xFF1A1D3D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF9F9F9);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A1D3D);

    final screens = [
      _buildHomeScreenContent(backgroundColor, cardColor, primaryTextColor),
      const MessagesScreen(),
      const SavedJobsScreen(),
      const NotificationsScreen(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: screens[_currentIndex],
      floatingActionButton: Container(
        width: 62.w,
        height: 62.w,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFF6E906E), Color(0xFF346234)],
          ),
        ),
        child: IconButton(
          icon: const Icon(Icons.smart_toy_rounded, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ElevenLabsWebView()),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF5E8D5E),
        unselectedItemColor: Colors.grey,
        backgroundColor: cardColor,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.mail_outline), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: ''),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_outlined),
            label: '',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeScreenContent(Color bg, Color card, Color text) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),
            _buildHeader(text),
            SizedBox(height: 25.h),
            _buildSearchRow(card),
            SizedBox(height: 30.h),
            _buildFlippingGlassSection(),
            SizedBox(height: 30.h),
            _buildSectionHeader('Featured Jobs', text),
            SizedBox(height: 15.h),
            _buildFeaturedList(),
            SizedBox(height: 30.h),
            _buildSectionHeader('Popular Jobs', text),
            SizedBox(height: 15.h),
            _buildPopularJobs(card, text),
          ],
        ),
      ),
    );
  }

  Widget _buildFlippingGlassSection() {
    return SizedBox(
      height: 150.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _promoItems.length,
        itemBuilder: (context, index) {
          final item = _promoItems[index];
          return GestureDetector(
            onTap: () => setState(() => item.isFlipped = !item.isFlipped),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut.flipped,
              transitionBuilder: (child, animation) {
                final rotate = Tween(
                  begin: math.pi,
                  end: 0.0,
                ).animate(animation);

                return AnimatedBuilder(
                  animation: rotate,
                  child: child,
                  builder: (_, child) {
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(rotate.value),
                      child: child,
                    );
                  },
                );
              },
              child: item.isFlipped
                  ? _buildBackCard(item, index)
                  : _buildFrontCard(item, index),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFrontCard(PromoData item, int index) {
    return Container(
      key: const ValueKey(false),
      width: 270.w,
      margin: EdgeInsets.only(right: 15.w),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [item.color, item.color.withBlue(100).withOpacity(0.8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: item.color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
          ),
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.star,
              color: Colors.white.withOpacity(0.1),
              size: 100,
            ),
          ),
          Positioned(
            left: 40,
            bottom: 20,
            child: CircleAvatar(
              radius: 4,
              backgroundColor: Colors.white.withOpacity(0.3),
            ),
          ),
          Positioned(
            right: 80,
            top: 40,
            child: CircleAvatar(
              radius: 3,
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(22.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, color: Colors.white, size: 24.sp),
                ),
                const Spacer(),
                Text(
                  item.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Text(
                      item.desc,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13.sp,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.auto_awesome,
                      color: Colors.yellow,
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard(PromoData item, int index) {
    return Container(
      key: const ValueKey(true),
      width: 270.w,
      height: 150.h,
      margin: EdgeInsets.only(right: 15.w),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              image: const DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover,
              ),
              border: Border.all(
                color: item.color.withOpacity(0.3),
                width: 1.5,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.2),
                  Colors.black.withOpacity(0.5),
                ],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Flexible(
                    child: Text(
                      item.backDesc,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        height: 1.4,
                        fontWeight: FontWeight.bold,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    width: 35.w,
                    height: 3.h,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: item.color.withOpacity(0.5),
                          blurRadius: 5,
                        ),
                      ],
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

  Widget _buildHeader(Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              // عرض اسم صاحب التوكن Zaza الحقيقي
              userProfile != null
                  ? 'Welcome, ${userProfile!.firstName}!'
                  : 'Welcome to HireUP!',
              style: TextStyle(color: Colors.grey, fontSize: 14.sp),
            ),
            Text(
              'Discover Jobs',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () =>
              showDialog(context: context, builder: (_) => const Profilemenu()),
          child: CircleAvatar(
            radius: 25.r,
            // عرض صورة صاحب التوكن الحقيقية
            backgroundImage:
                (userProfile?.profilePictureUrl != null &&
                    userProfile!.profilePictureUrl!.isNotEmpty)
                ? NetworkImage(
                        userProfile!.profilePictureUrl!.replaceAll(
                          'localhost',
                          '10.0.2.2',
                        ),
                      )
                      as ImageProvider
                : const AssetImage('assets/images/Ellipse.png'),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchRow(Color cardColor) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: const TextField(
              decoration: InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey),
                hintText: 'Search a job or position',
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 15.w),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: const Icon(Icons.tune, color: Color(0xFF5E8D5E)),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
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
          style: TextStyle(color: Colors.grey, fontSize: 14.sp),
        ),
      ],
    );
  }

  Widget _buildFeaturedList() {
    return SizedBox(
      height: 200.h,
      child: FutureBuilder<List<Job>>(
        future: JobService.getFeaturedJobs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            ); // ده هيظهرلك السبب لو فيه مشكلة في الـ API
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No jobs found"));
          }

          final jobs = snapshot.data!;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              final isSaved = savedJobs.any((saved) => saved.id == job.id);
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JobDetailsScreen(jobId: job.id),
                  ),
                ),
                child: Container(
                  width: 280.w,
                  margin: EdgeInsets.only(right: 15.w),
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C896C),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Image.network(
                            job.companyLogoUrl.replaceFirst(
                              'localhost',
                              '10.0.2.2',
                            ),
                            width: 40.w,
                            height: 40.h,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.title,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  job.companyName,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _toggleSaveJob(job),
                            child: Icon(
                              isSaved
                                  ? Icons.bookmark
                                  : Icons.bookmark_add_outlined,
                              color: isSaved ? Colors.yellow : Colors.white,
                              size: 26.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(children: job.tags.map((t) => _buildTag(t)).toList()),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            job.salaryDisplay,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                          Text(
                            job.location,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      margin: EdgeInsets.only(right: 8.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(color: Colors.white, fontSize: 10.sp),
      ),
    );
  }

  Widget _buildPopularJobs(Color cardColor, Color textColor) {
    return FutureBuilder<List<Job>>(
      future: JobService.getPopularJobs(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Text("Error: ${snapshot.error}"),
          ); // ده هيظهرلك السبب لو فيه مشكلة في الـ API
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No jobs found"));
        }
        final jobs = snapshot.data!;
        return Column(
          children: jobs.map((job) {
            final isSaved = savedJobs.any((saved) => saved.id == job.id);
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => JobDetailsScreen(jobId: job.id),
                ),
              ),
              child: Container(
                margin: EdgeInsets.only(bottom: 15.h),
                padding: EdgeInsets.all(15.w),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Image.network(
                      job.companyLogoUrl.replaceFirst('localhost', '10.0.2.2'),
                      width: 40.w,
                      height: 40.h,
                    ),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          Text(
                            job.companyName,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          job.salaryDisplay,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        Text(
                          job.location,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    SizedBox(width: 10.w),
                    GestureDetector(
                      onTap: () => _toggleSaveJob(job),
                      child: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
                        color: isSaved ? Colors.yellow : Colors.grey,
                        size: 26.sp,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
