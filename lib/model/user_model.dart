class UserProfileModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? profilePictureUrl;
  final String? bio;
  final List<String> skills;
  final String? jobTitle;
  final String? phoneNumber; // ضيفي السطر ده
  final String? location; // ضيفي السطر ده
  final String? birthday; // ضيفي السطر ده
  final String? gender; // ضيفي السطر ده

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
    return UserProfileModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      profilePictureUrl: json['profilePictureUrl'],
      bio: json['bio'],
      skills: List<String>.from(json['skills'] ?? []),
      jobTitle: json['jobTitle'],
      phoneNumber: json['phoneNumber'], // استقبال التليفون من الباك
      location: json['location'], // استقبال اللوكيشن من الباك
      birthday: json['birthday'],
      gender: json['gender'],
    );
  }
}
