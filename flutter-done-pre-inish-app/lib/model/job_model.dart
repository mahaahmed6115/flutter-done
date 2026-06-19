class Job {
  final int id;
  final String title;
  final String companyName;
  final String? companyLogoUrl; // تم تحويله لـ Nullable
  final String salaryDisplay;
  final String? location;       // تم تحويله لـ Nullable
  final List<String> tags;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    this.companyLogoUrl,
    required this.salaryDisplay,
    this.location,
    required this.tags,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      companyName: json['companyName'] ?? '',
      companyLogoUrl: json['companyLogoUrl'],
      salaryDisplay: json['salaryDisplay'] ?? '',
      location: json['location'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}