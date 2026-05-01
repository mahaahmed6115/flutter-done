import 'package:flutter/material.dart';
import 'package:hireup/model/user_model.dart';
import 'package:hireup/model/user_service.dart';
import 'package:hireup/constant.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfileModel user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController country = TextEditingController();
  final TextEditingController birthday = TextEditingController();
  final TextEditingController gender = TextEditingController();
  final TextEditingController bio = TextEditingController();
  final TextEditingController header = TextEditingController();

  static const Color primaryGreen = Color(0xff35CA60);
  static const Color darkGreen = Color(0xFF0B6A4D);

  @override
  void initState() {
    super.initState();
    fullNameController.text = widget.user.fullName;
    phone.text = widget.user.phoneNumber ?? "";
    city.text = widget.user.city ?? "";
    country.text = widget.user.country ?? "";
    birthday.text = widget.user.birthday ?? "1995-01-04";
    gender.text = widget.user.gender ?? "Female";
    bio.text = widget.user.bio ?? "";
    header.text = widget.user.header ?? "";
  }

  Future<void> save() async {
    final service = UserService();

    String fullText = fullNameController.text.trim();
    List<String> nameParts = fullText.split(' ');
    String fName = nameParts.isNotEmpty ? nameParts[0] : "";
    String lName =
    nameParts.length > 1 ? nameParts.sublist(1).join(' ') : " ";

    final Map<String, dynamic> data = {
      "firstName": fName,
      "lastName": lName,
      "birthday": birthday.text,
      "gender": gender.text,
      "phoneNumber": phone.text,
      "country": country.text,
      "city": city.text,
      "header": header.text,
      "bio": bio.text
    };

    final success =
    await service.updateUserProfile(AppConstants.userToken, data);

    if (success && mounted) {
      Navigator.pop(context, true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: darkGreen,
            flexibleSpace: const FlexibleSpaceBar(
              title: Text("Update Profile"),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildField(fullNameController, "Full Name", Icons.person),
                  _buildField(header, "Header", Icons.work),
                  _buildField(bio, "Bio", Icons.info, maxLines: 3),
                  _buildField(phone, "Phone", Icons.phone),
                  _buildField(city, "City", Icons.location_city),
                  _buildField(country, "Country", Icons.flag),

                  // 👇 Birthday Date Picker
                  _buildDateField(),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      "Update Profile",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // ✅ Date Picker Field
  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: birthday,
        readOnly: true,
        decoration: const InputDecoration(
          labelText: "Birthday",
          prefixIcon: Icon(Icons.cake, color: primaryGreen),
          border: OutlineInputBorder(),
        ),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime(2000),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );

          if (pickedDate != null) {
            setState(() {
              birthday.text =
              "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
            });
          }
        },
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label,
      IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: primaryGreen),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}