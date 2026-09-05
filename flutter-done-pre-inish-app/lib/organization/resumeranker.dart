import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

class ResumeRankerPage extends StatefulWidget {
  const ResumeRankerPage({super.key});

  @override
  State<ResumeRankerPage> createState() => _ResumeRankerPageState();
}

class _ResumeRankerPageState extends State<ResumeRankerPage> {
  final TextEditingController _jdController = TextEditingController();
  List<PlatformFile> _selectedFiles = [];
  List<dynamic> _rankings = [];
  bool _isLoading = false;

  final String _baseUrl = "http://10.0.2.2:5000/rank";

  Future<void> _pickResumes() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        setState(() {
          _selectedFiles = result.files;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking files: $e")),
      );
    }
  }

  Future<void> _submitAndRank() async {
    if (_jdController.text.trim().isEmpty || _selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a job description and select resumes")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _rankings = [];
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
      request.fields['jd'] = _jdController.text;

      for (var file in _selectedFiles) {
        if (file.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'resumes',
            file.bytes!,
            filename: file.name,
          ));
        } else if (file.path != null) {
          request.files.add(await http.MultipartFile.fromPath(
            'resumes',
            file.path!,
          ));
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _rankings = data['rankings'] ?? [];
        });
      } else {
        throw Exception("Server failed with code: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Connection error: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // الألوان الجديدة التي تم تحديدها
    const primaryColor = Color(0xFF005461);   // Navy/Teal
    const accentColor = Color(0xFF0C7779);    // Dark Green
    const lightGreenColor = Color(0xFF35CA60); // Light Phosphorescent Green

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "AI Resume Ranker",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _jdController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Job Description",
                border: OutlineInputBorder(),
                hintText: "Paste target skills and requirements here...",
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pickResumes,
                    icon: const Icon(Icons.picture_as_pdf, size: 20),
                    label: Text(
                      _selectedFiles.isEmpty
                          ? "Upload PDFs"
                          : "${_selectedFiles.length} Resumes",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                if (_selectedFiles.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => setState(() => _selectedFiles = []),
                  )
                ]
              ],
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _isLoading ? null : _submitAndRank,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14.0),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text(
                "Analyze & Rank Candidates",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              "Ranked Results:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: _rankings.isEmpty
                  ? const Center(
                child: Text(
                  "No candidates ranked yet",
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: _rankings.length,
                itemBuilder: (context, index) {
                  final candidate = _rankings[index];
                  final scoreValue = (candidate['similarity_score'] * 100);
                  final score = scoreValue.toStringAsFixed(1);

                  // استخدام اللون الأخضر الفسفوري للدرجات المرتفعة
                  Color scoreColor = lightGreenColor;
                  if (scoreValue < 40) {
                    scoreColor = Colors.red;
                  } else if (scoreValue < 70) {
                    scoreColor = Colors.orange;
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: index == 0 ? Colors.amber : Colors.grey[300],
                        foregroundColor: index == 0 ? Colors.black : Colors.black87,
                        child: Text("#${candidate['rank']}"),
                      ),
                      title: Text(
                        candidate['filename'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        "Keywords: ${candidate['matched_keywords_count']} | Skills: ${candidate['resume_skills_count']}",
                      ),
                      trailing: Text(
                        "$score%",
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}