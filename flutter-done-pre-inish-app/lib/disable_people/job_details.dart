import 'dart:io';
import 'dart:convert'; // لتحويل النصوص واستقبال الـ JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // استيراد حزمة http
import 'package:file_picker/file_picker.dart'; // استيراد مستكشف الملفات

class JobDetailsPage extends StatefulWidget {
  const JobDetailsPage({super.key});

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  // --- متغيرات الحالة (State Variables) ---
  bool isSaved = false;
  bool isApplied = false;
  bool showMore = false;
  String selectedTag = 'Remote';

  // --- متغيرات الـ API والملفات ---
  bool isLoading = false;
  File? selectedResume;
  final TextEditingController _coverLetterController = TextEditingController();

  // بيانات افتراضية لمحاكاة البيانات المطلوبة من الـ Backend
  final int jobListingId = 42;
  final String currentUserId = "user-123abc";

  // الألوان المستخدمة في التصميم
  final Color primaryGreen = const Color(0xFF108A50);
  final Color bgLightGreen = const Color(0xFFF1F8F4);

  // دالة اختيار ملف السيرة الذاتية من جهاز المستخدم
  Future<void> _pickResume() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'doc', 'txt'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedResume = File(result.files.single.path!);
      });
      print("📁 [FilePicker] تم اختيار الملف بنجاح: ${selectedResume!.path}");
    } else {
      print("⚠️ [FilePicker] تم إلغاء اختيار الملف من قبل المستخدم.");
    }
  }

  // الدالة الأساسية لربط الـ API وإرسال البيانات عن طريق http
  Future<void> _applyForJob() async {
    // 1. التأكد من اختيار الملف أولاً
    if (selectedResume == null) {
      print("❌ [ApplyJob] التقديم فشل: لم يتم اختيار ملف سيرة ذاتية بعد.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رجاءً اختر ملف السيرة الذاتية أولاً (Resume File Required)')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // ملحوظة: إذا كنت تستخدم محاكي الأندرويد (Emulator)، نستخدم 10.0.2.2 بدلاً من localhost
    const String apiUrl = "http://10.0.2.2:8089/api/JobApplications/apply-job";

    print("🚀 [ApplyJob] بدء عملية التقديم...");
    print("🔗 [ApplyJob] الرابط المستخدم: $apiUrl");

    try {
      // 2. إنشاء طلب MultipartRequest وتحديد نوعه POST
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      // إضافة الحقول النصية (Form Fields) وتحويل الأرقام لنصوص
      request.fields['JobListingId'] = jobListingId.toString();
      request.fields['CoverLetter'] = _coverLetterController.text.isNotEmpty
          ? _coverLetterController.text
          : "I am interested in this position.";
      request.fields['userId'] = currentUserId;

      print("📝 [ApplyJob] الحقول النصية الجاهزة للإرسال: ${request.fields}");

      // 3. تجهيز الملف المرفق وتنظيف اسمه من المسافات لضمان قبول السيرفر له
      String rawFileName = selectedResume!.path.split('/').last;
      String sanitizedFileName = Uri.encodeComponent(rawFileName);

      var stream = http.ByteStream(selectedResume!.openRead());
      var length = await selectedResume!.length();

      var multipartFile = http.MultipartFile(
        'ResumeFile', // يجب أن يطابق اسم الحقل المتوقع في الـ Backend تماماً
        stream,
        length,
        filename: sanitizedFileName,
      );

      request.files.add(multipartFile);
      print("📁 [ApplyJob] الملف المرفق جاهز: $rawFileName (الحجم: $length بايت)");

      // (اختياري) إذا كان الـ API يتطلب Token فك التشفير هنا:
      // request.headers['Authorization'] = 'Bearer YOUR_JWT_TOKEN';

      // 4. إرسال الطلب الفعلي للسيرفر
      print("⏳ [ApplyJob] جاري إرسال الطلب إلى السيرفر الآن...");
      var streamedResponse = await request.send();

      // 5. تحويل الرد المبدئي إلى رد نصي عادي لقراءة محتوى الـ JSON
      var response = await http.Response.fromStream(streamedResponse);
      print("📥 [ApplyJob] استجابة السيرفر وصلت بكود: ${response.statusCode}");
      print("💬 [ApplyJob] محتوى رد السيرفر الأصلي: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);

        setState(() {
          isApplied = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(responseData['message'] ?? 'تم التقديم وحفظ الملف بنجاح!'),
            backgroundColor: primaryGreen,
          ),
        );
      } else {
        // التعامل مع أخطاء الـ Validation أو أخطاء السيرفر (400, 401, 500)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ من السيرفر (${response.statusCode}): ${response.body}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e, stacktrace) {
      // طباعة تفصيلية في الـ Console إذا حدثت مشكلة في الشبكة
      print("💥 [ApplyJob] حدث خطأ كلي أثناء الإرسال:");
      print("Error: $e");
      print("Stacktrace: $stacktrace");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل الاتصال بالسيرفر: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
      print("🏁 [ApplyJob] انتهت محاولة الاتصال.");
    }
  }

  // نافذة منبثقة (Dialog) يدخل فيها المستخدم الـ Cover Letter ويختار الملف
  void _showApplyDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Apply for this Job'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _coverLetterController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Cover Letter',
                      border: OutlineInputBorder(),
                      hintText: 'Write why you are a good fit...',
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await _pickResume();
                      setDialogState(() {}); // لتحديث اسم الملف المختار فوراً داخل الـ Dialog
                    },
                    icon: const Icon(Icons.upload_file),
                    label: Text(selectedResume == null
                        ? 'Upload Resume (PDF, DOCX)'
                        : 'Selected: ${selectedResume!.path.split('/').last}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bgLightGreen,
                      foregroundColor: primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // إغلاق الـ Dialog
                  _applyForJob(); // استدعاء دالة الإرسال للـ API
                },
                style: ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                child: const Text('Submit Application'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sharing this job...')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // قسم شعار الشركة والاسم والراتب وزر الإعجاب
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: bgLightGreen,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(Icons.palette_outlined, color: primaryGreen, size: 30),
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UI/UX Designer',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              Text('CreativeTech Solutions', style: TextStyle(color: Colors.grey.shade600)),
                              const SizedBox(width: 5),
                              Icon(Icons.verified, color: primaryGreen, size: 16),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          color: isSaved ? Colors.red : Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            isSaved = !isSaved;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  // تفاصيل الموقع ونوع العمل
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 18, color: primaryGreen),
                      const SizedBox(width: 5),
                      const Text('Cairo, Egypt • ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      Icon(Icons.home_work_outlined, size: 18, color: primaryGreen),
                      const SizedBox(width: 5),
                      const Text('Remote', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'EGP 18,000 - 25,000 / month',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryGreen),
                  ),
                  const SizedBox(height: 20),
                  // Tags التفاعلية
                  Row(
                    children: [
                      _buildQuickTag(Icons.home_work_outlined, 'Remote'),
                      const SizedBox(width: 10),
                      _buildQuickTag(Icons.work_outline, 'Full-time'),
                      const SizedBox(width: 10),
                      _buildQuickTag(Icons.trending_up, 'Mid Level'),
                    ],
                  ),
                  const SizedBox(height: 25),
                  // نبذة عن الوظيفة النص المتمدد
                  const Text('About the Job', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      'We are looking for a creative and detail-oriented UI/UX Designer to join our team and help us build amazing digital experiences.'
                          '${showMore ? ' You will be responsible for gathering user requirements, designing graphic elements, and building navigation components. Having experience with Figma and responsive design is highly preferred.' : ''}',
                      style: TextStyle(color: Colors.grey.shade600, height: 1.5),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        showMore = !showMore;
                      });
                    },
                    child: Text(
                      showMore ? 'Show less ∧' : 'Show more ∨',
                      style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // قسم الإتاحة والتسهيلات
                  const Text('Accessibility Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: bgLightGreen,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.accessible, color: primaryGreen, size: 30),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'This company is committed to providing an inclusive and accessible work environment.',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildAccessCheckItem('Wheelchair Accessible Entrance'),
                  _buildAccessCheckItem('Elevator Available'),
                  _buildAccessCheckItem('Accessible Restrooms'),
                  _buildAccessCheckItem('Quiet Workspace Available'),
                  _buildAccessCheckItem('Flexible Working Hours'),
                  _buildAccessCheckItem('Remote Work Option'),
                  const SizedBox(height: 25),
                  // قسم المهارات
                  const Text('Skills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildSkillChip('Figma'),
                      _buildSkillChip('UI Design'),
                      _buildSkillChip('Wireframing'),
                      _buildSkillChip('Prototyping'),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          // شريط الحفظ والتقديم السفلي تفاعلي بالكامل مع حالة الـ Loading
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        isSaved = !isSaved;
                      });
                    },
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: primaryGreen,
                    ),
                    label: Text(
                      isSaved ? 'Saved' : 'Save Job',
                      style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: BorderSide(color: primaryGreen, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    // يتم تعطيل الزر إذا كان التطبيق يقوم بالرفع أو تم التقديم بالفعل
                    onPressed: (isLoading || isApplied) ? null : _showApplyDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isApplied ? Colors.grey : primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        else ...[
                          Text(
                            isApplied ? 'Applied ' : 'Apply Now ',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Icon(isApplied ? Icons.check : Icons.arrow_forward, size: 18),
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTag(IconData icon, String label) {
    bool isSelected = selectedTag == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTag = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen : bgLightGreen,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : primaryGreen),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : primaryGreen,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessCheckItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: primaryGreen, size: 20),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}