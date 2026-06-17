import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hireup/constant.dart';
import 'package:hireup/model/user_model.dart';
import 'package:hireup/model/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'editPersonalINfo.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  UserProfileModel? user;
  bool loading = true;
  String? localImage;

  String tokenFullName = "User Name";
  String tokenEmail = "user@example.com";

  static const Color primaryGreen = Color(0xff35CA60);
  static const Color darkGreen = Color(0xFF0B6A4D);

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token') ?? '';

    if (savedToken.isNotEmpty) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(savedToken);
        if (mounted) {
          setState(() {
            final firstName = decodedToken["given_name"] ?? "";
            final lastName = decodedToken["family_name"] ?? "";
            tokenFullName = "$firstName $lastName".trim();
            if (tokenFullName.isEmpty) tokenFullName = "User Name";
            tokenEmail = decodedToken["email"] ?? "user@example.com";
          });
        }
      } catch (e) {
        debugPrint("Error decoding token in PersonalInfo: $e");
      }
    }

    try {
      final service = UserService();
      final fetchedUser = await service.getUserProfile(savedToken);
      if (mounted) {
        setState(() {
          user = fetchedUser;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
      }
      debugPrint("Error loading profile: $e");
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() => localImage = file.path);
    final service = UserService();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token') ?? '';

    final url = await service.uploadProfilePicture(savedToken, file.path);

    if (url != null) {
      await load();
      setState(() {
        localImage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryGreen)),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            expandedHeight: 240,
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
                      onTap: pickImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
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
                              backgroundColor: Colors.white24,
                              backgroundImage: localImage != null
                                  ? FileImage(File(localImage!))
                                  : (user?.profilePictureUrl != null &&
                                            user!.profilePictureUrl!.isNotEmpty
                                        ? NetworkImage(user!.profilePictureUrl!)
                                        : const AssetImage(
                                                'assets/images/Ellipse.png',
                                              )
                                              as ImageProvider),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.fullName ?? tokenFullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? tokenEmail,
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
                        Icons.person_rounded,
                        "Full Name",
                        user?.fullName ?? tokenFullName,
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.cake_rounded,
                        "Birthday",
                        user?.birthday ?? "Not Set",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        user?.gender?.toLowerCase() == "female"
                            ? Icons.female_rounded
                            : Icons.male_rounded,
                        "Gender",
                        user?.gender ?? "Not Set",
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
                        Icons.phone_iphone_rounded,
                        "Phone",
                        user?.phoneNumber ?? "Not Set",
                        primaryTextColor,
                      ),
                      _buildDivider(dividerColor),
                      _buildInfoTile(
                        Icons.fmd_good_rounded,
                        "Location",
                        "${user?.city ?? "City"}, ${user?.country ?? "Country"}",
                        primaryTextColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  GestureDetector(
                    onTap: () async {
                      if (user != null) {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(user: user!),
                          ),
                        );
                        if (result == true) load();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cannot edit profile at the moment. Please try again later.',
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 55,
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
          color: primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: primaryGreen, size: 22),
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
