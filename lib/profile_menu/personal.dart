import 'dart:io'; // لازم نضيف ده عشان نستخدم File
import 'package:flutter/material.dart';
import 'package:hireup/model/user_model.dart';
import 'package:hireup/model/user_service.dart';
import 'package:image_picker/image_picker.dart';

class PersonalInfoScreen extends StatefulWidget {
  final String token; // لازم نبعت التوكن عشان الـ API
  const PersonalInfoScreen({super.key, required this.token});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  UserProfileModel? userProfile; // الموديل اللي ضفتيه
  bool isLoading = true;
  String? _localImagePath; // متغير لحفظ مسار الصورة محلياً عشان تثبت فوراً

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // استخدام كلاس السيرفيس اللي ضفتيه
  Future<void> _loadUserData() async {
    final service = UserService();
    final data = await service.getUserProfile(widget.token);
    if (mounted) {
      setState(() {
        userProfile = data;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // شاشة تحميل لحد ما البيانات تيجي
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xff35CA60)),
        ),
      );
    }

    // لو حصل مشكلة في التحميل أو السيرفر واقع
    if (userProfile == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Failed to load profile. Check connection."),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _loadUserData,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    const Color primaryGreen = Color(0xff35CA60);
    const Color darkGreen = Color(0xFF0B6A4D);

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
            expandedHeight: 220,
            pinned: true,
            elevation: 0,
            stretch: true,
            backgroundColor: darkGreen,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: 20,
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
                    GestureDetector(
                      onTap: () async {
                        final ImagePicker picker = ImagePicker();
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.gallery,
                        );

                        if (image != null) {
                          // تحديث الحالة فوراً لعرض الصورة المختارة محلياً
                          setState(() {
                            _localImagePath = image.path;
                          });

                          final service = UserService();
                          // استخدام اسم الحقل 'Image' كما في السواجر
                          String? newImageUrl = await service
                              .uploadProfilePicture(widget.token, image.path);

                          if (newImageUrl != null) {
                            // تحديث الموديل محلياً لضمان ثبات الصورة
                            setState(() {
                              userProfile = UserProfileModel(
                                id: userProfile!.id,
                                email: userProfile!.email,
                                firstName: userProfile!.firstName,
                                lastName: userProfile!.lastName,
                                skills: userProfile!.skills,
                                profilePictureUrl: newImageUrl,
                                jobTitle: userProfile!.jobTitle,
                                phoneNumber: userProfile!.phoneNumber,
                                location: userProfile!.location,
                                birthday: userProfile!.birthday,
                                gender: userProfile!.gender,
                              );
                              _localImagePath = null;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Profile Picture Updated!"),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Failed to upload image"),
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 45,
                          backgroundColor:
                              Colors.white24, // تجنب اللون البنفسجي
                          backgroundImage: _localImagePath != null
                              ? FileImage(File(_localImagePath!))
                                    as ImageProvider
                              : (userProfile?.profilePictureUrl != null
                                    ? NetworkImage(
                                            userProfile!.profilePictureUrl!
                                                .replaceAll(
                                                  'localhost',
                                                  '10.0.2.2',
                                                ), // حل مشكلة الاتصال
                                          )
                                          as ImageProvider
                                    : const AssetImage(
                                        'assets/images/Ellipse.png',
                                      )),
                          child:
                              (userProfile?.profilePictureUrl == null &&
                                  _localImagePath == null)
                              ? const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 25,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${userProfile!.firstName} ${userProfile!.lastName}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userProfile!.email,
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
                        "${userProfile!.firstName} ${userProfile!.lastName}",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.work_outline,
                        "Job Title",
                        userProfile?.jobTitle ?? "Not Specified",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.cake_outlined,
                        "Birthday",
                        userProfile?.birthday ?? "15 June 1998",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.transgender,
                        "Gender",
                        userProfile?.gender ?? "Female",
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
                        userProfile?.phoneNumber ?? "+20 123 456 7890",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.location_on_outlined,
                        "Location",
                        userProfile?.location ?? "Cairo, Egypt",
                        primaryTextColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () async {
                      // هنا بنعمل Update تجريبي عشان نختم الربط
                      final service = UserService();
                      bool success = await service
                          .updateUserProfile(widget.token, {
                            "firstName": userProfile!.firstName,
                            "lastName": userProfile!.lastName,
                            "location": userProfile?.location ?? "New Cairo",
                            "phoneNumber":
                                userProfile?.phoneNumber ?? "0123456789",
                          });

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Profile Updated!")),
                        );
                        _loadUserData();
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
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
        child: Icon(icon, color: const Color(0xff35CA60), size: 22),
      ),
      title: Text(
        label,
        style: const TextStyle(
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
