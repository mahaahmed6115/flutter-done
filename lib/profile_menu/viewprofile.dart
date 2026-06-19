import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/constant.dart';
import 'package:hireup/profile_menu/setting.dart';
import 'package:hireup/main.dart';
import 'package:hireup/model/user_model.dart';
import 'package:hireup/model/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class ViewProfile extends StatefulWidget {
  const ViewProfile({super.key});

  @override
  State<ViewProfile> createState() => _ViewProfileState(); // التصحيح هنا
}

class _ViewProfileState extends State<ViewProfile> {
  // الاسم لازم يكون متطابق
  UserProfileModel? userProfile;
  bool isLoading = true;

  // متغيرات عشان نحفظ فيها الاسم من التوكن كبديل لو الـ API مرجعش حاجة
  String tokenFirstName = "Maha";
  String tokenLastName = "Ahmed";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final service = UserService();

    // قراءة التوكن المحفوظ بدلاً من الثوابت
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token') ?? '';

    // قراءة الاسم من التوكن مباشرة
    if (savedToken.isNotEmpty) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(savedToken);
        if (mounted) {
          setState(() {
            tokenFirstName = decodedToken["given_name"] ?? "Maha";
            tokenLastName = decodedToken["family_name"] ?? "Ahmed";
          });
        }
      } catch (e) {
        debugPrint("Error decoding token in ViewProfile: $e");
      }
    }

    try {
      // بنبعت التوكن الديناميكي للـ API
      final data = await service.getUserProfile(savedToken);
      if (mounted) {
        setState(() {
          userProfile = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color themeGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.grey[200];
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final primaryTextColor = isDark
            ? Colors.white
            : const Color(0xFF1A1D3D);
        final secondaryTextColor = isDark ? Colors.white70 : Colors.grey[700];

        if (isLoading) {
          return Scaffold(
            backgroundColor: scaffoldBg,
            body: const Center(
              child: CircularProgressIndicator(color: themeGreen),
            ),
          );
        }

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 200.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [themeGreen, darkGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(40.r),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 40.h,
                      left: 20.w,
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28.sp,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Positioned(
                      top: 40.h,
                      right: 20.w,
                      child: IconButton(
                        icon: Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 28.sp,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: -50.h,
                      left: MediaQuery.of(context).size.width / 2 - 50.w,
                      child: CircleAvatar(
                        radius: 50.r,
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
                        backgroundColor: cardColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 60.h),

                /// التعديل هنا: قراءة الاسم من التوكن لو البروفايل مجاش
                Text(
                  (userProfile != null && userProfile!.firstName.isNotEmpty)
                      ? "${userProfile!.firstName} ${userProfile!.lastName}"
                      : "$tokenFirstName $tokenLastName".trim(),
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                SizedBox(height: 5.h),

                Text(
                  userProfile?.jobTitle ?? 'UX Designer | AI Enthusiast',
                  style: TextStyle(fontSize: 14.sp, color: secondaryTextColor),
                ),
                SizedBox(height: 20.h),

                _buildProfileCard(
                  isDark,
                  cardColor,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Projects', '24', themeGreen, isDark),
                      _buildStatItem('Followers', '1.2k', themeGreen, isDark),
                      _buildStatItem('Rating', '4.8', themeGreen, isDark),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                _buildProfileCard(
                  isDark,
                  cardColor,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About Me',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        userProfile?.bio ??
                            'Passionate UX Designer with experience building scalable and responsive mobile applications.',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                _buildProfileCard(
                  isDark,
                  cardColor,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Skills',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children:
                            (userProfile?.skills != null &&
                                userProfile!.skills.isNotEmpty)
                            ? userProfile!.skills
                                  .map(
                                    (skill) => _buildSkillChip(
                                      skill,
                                      themeGreen,
                                      isDark,
                                    ),
                                  )
                                  .toList()
                            : [
                                _buildSkillChip('Flutter', themeGreen, isDark),
                                _buildSkillChip('Dart', themeGreen, isDark),
                                _buildSkillChip('AI', themeGreen, isDark),
                              ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(bool isDark, Color cardColor, Widget child) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Card(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        elevation: isDark ? 2 : 5,
        child: Padding(padding: EdgeInsets.all(20.w), child: child),
      ),
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    Color themeColor,
    bool isDark,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: themeColor,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          title,
          style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSkillChip(String skill, Color themeColor, bool isDark) {
    return Chip(
      label: Text(skill),
      backgroundColor: themeColor.withOpacity(isDark ? 0.15 : 0.2),
      labelStyle: TextStyle(
        color: themeColor,
        fontWeight: FontWeight.w600,
        fontSize: 12.sp,
      ),
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}
