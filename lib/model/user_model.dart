class UserProfileModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? profilePictureUrl;
  final String? bio;
  final List<String> skills;
  final String? jobTitle;
  final String? phoneNumber;
  final String? location;
  final String? birthday;
  final String? gender;

  UserProfileModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.profilePictureUrl,
    this.bio,
    required this.skills,
    this.jobTitle,
    this.phoneNumber,
    this.location,
    this.birthday,
    this.gender,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    // السيرفر باعت fullName بدل firstName و lastName في بعض الـ Endpoints
    // وباعت userId بدل id في التوكن الجديد
    String full = json['fullName'] ?? '';

    return UserProfileModel(
      id: json['userId'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      firstName:
          json['firstName'] ?? (full.isNotEmpty ? full.split(' ').first : ''),
      lastName:
          json['lastName'] ??
          (full.isNotEmpty && full.contains(' ') ? full.split(' ').last : ''),
      profilePictureUrl: json['profilePictureUrl'] ?? json['profilePicture'],
      bio: json['bio'],
      skills: List<String>.from(json['skills'] ?? []),
      jobTitle: json['jobTitle'],
      phoneNumber: json['phoneNumber'],
      location: json['location'] is Map
          ? "${json['location']['city']}, ${json['location']['country']}"
          : json['location'],
      birthday: json['birthday'],
      gender: json['gender'],
    );
  }
}
