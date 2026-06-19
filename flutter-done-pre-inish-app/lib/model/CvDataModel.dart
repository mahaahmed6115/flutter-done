class CvDataModel {
  final String name;
  final String jobTitle;
  final String email;
  final String experience;
  // أضيفي هنا أي حقول أخرى ظهرت في الـ Schema الخاصة بالسيرفر

  CvDataModel({
    required this.name,
    required this.jobTitle,
    required this.email,
    required this.experience,
  });

  // هذه الدالة لتحويل بيانات الموديل إلى JSON عند الإرسال للسيرفر
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "job_title": jobTitle,
      "email": email,
      "experience": experience,
    };
  }

  // هذه الدالة في حال احتجتِ لاستقبال بيانات من السيرفر لاحقاً
  factory CvDataModel.fromJson(Map<String, dynamic> json) {
    return CvDataModel(
      name: json['name'],
      jobTitle: json['job_title'],
      email: json['email'],
      experience: json['experience'],
    );
  }
}
