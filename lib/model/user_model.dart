class UserProfileModel {
  String fullName;
  String email;
  String? phoneNumber;
  String? birthday;
  String? gender;
  String? city;
  String? country;
  String? bio;
  String? header;
  String? jobRoleName;
  int? jobRoleId;
  String? profilePictureUrl;

  // 🟢 ضفنا الحقول دي عشان تحل المشاكل اللي ظهرت في الـ Logs
  String firstName;
  String lastName;
  String? jobTitle;
  List<String> skills;

  UserProfileModel({
    required this.fullName,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.birthday,
    this.gender,
    this.city,
    this.country,
    this.bio,
    this.header,
    this.jobRoleName,
    this.jobRoleId,
    this.profilePictureUrl,
    this.jobTitle,
    this.skills = const [], // قيمة افتراضية لستة فاضية
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    // تقسيم الاسم الكامل لاسم أول وأخير عشان الـ Homepage متضربش
    String full = json['fullName'] ?? "";
    List<String> parts = full.split(' ');
    String fName = parts.isNotEmpty ? parts[0] : "";
    String lName = parts.length > 1 ? parts.sublist(1).join(' ') : "";

    return UserProfileModel(
      fullName: full,
      email: json['email'] ?? "",
      firstName: fName, // 🟢 تم الحل
      lastName: lName, // 🟢 تم الحل
      phoneNumber: json['phoneNumber'],
      birthday: json['birthday'],
      gender: json['gender'],
      bio: json['bio'],

      // التعديل هنا: خلينا الموديل يقرأ jobTitle صراحةً من الرد بتاع الـ API
      header: json['jobTitle'] ?? json['header'],
      jobTitle: json['jobTitle'] ?? json['header'] ?? json['jobRoleName'],

      jobRoleName: json['jobRoleName'],
      jobRoleId: json['jobRoleId'],
      profilePictureUrl: json['profilePictureUrl'],
      //معالجة skills لو جاية من السيرفر كلستة
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      city: json['location'] != null ? json['location']['city'] : json['city'],
      country: json['location'] != null
          ? json['location']['country']
          : json['country'],
    );
  }
}
