class Job {
  final int id;
  final String title;
  final String companyName;
  final String companyLogoUrl;
  final String salaryDisplay;
  final String location;
  final List<String> tags;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    required this.companyLogoUrl,
    required this.salaryDisplay,
    required this.location,
    required this.tags,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      title: json['title'],
      companyName: json['companyName'],
      companyLogoUrl: json['companyLogoUrl'],
      salaryDisplay: json['salaryDisplay'],
      location: json['location'],
      tags: List<String>.from(json['tags']),
    );
  }
}
