import 'package:flutter/material.dart';

class JobDetailsPage extends StatefulWidget {
  const JobDetailsPage({super.key});

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  // --- متغيرات الحالة (State Variables) لجعل الصفحة ديناميكية ---
  bool isSaved = false; // لمتابعة إذا كانت الوظيفة محفوظة أم لا
  bool isApplied = false; // لمتابعة إذا تم التقديم على الوظيفة
  bool showMore = false; // لمتابعة حالة زر "Show more"
  String selectedTag = 'Remote'; // لمتابعة الـ Tag المختار حالياً

  final Color primaryGreen = const Color(0xFF108A50);
  final Color bgLightGreen = const Color(0xFFF1F8F4);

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
              // أكشن المشاركة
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
                  // قسم شعار الشركة والاسم والراتب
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
                      // زر الحفظ التفاعلي في الأعلى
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
                  // تفاصيل سريعة (العنوان والراتب)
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
                  // تصنيف الوظيفة (Tags) - أصبحت تفاعلية الآن عند الضغط عليها!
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
                  // نبذة عن الوظيفة
                  const Text('About the Job', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  // نص ديناميكي يتمدد وينكمش عند الضغط على "Show more"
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
                  // بيئة العمل الميسرة (Accessibility Information)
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
                  // قائمة ميزات الإتاحة بالصح الأخضر
                  _buildAccessCheckItem('Wheelchair Accessible Entrance'),
                  _buildAccessCheckItem('Elevator Available'),
                  _buildAccessCheckItem('Accessible Restrooms'),
                  _buildAccessCheckItem('Quiet Workspace Available'),
                  _buildAccessCheckItem('Flexible Working Hours'),
                  _buildAccessCheckItem('Remote Work Option'),
                  const SizedBox(height: 25),
                  // المهارات المطلوبة (Skills)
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
          // حزام الأزرار السفلي التفاعلي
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
                        isSaved = !isSaved; // تفعيل وإلغاء حفظ الوظيفة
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
                    onPressed: () {
                      setState(() {
                        isApplied = !isApplied; // محاكاة عملية التقديم
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isApplied ? 'Applied Successfully!' : 'Application Cancelled!'),
                          backgroundColor: primaryGreen,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isApplied ? Colors.grey : primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isApplied ? 'Applied ' : 'Apply Now ',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Icon(isApplied ? Icons.check : Icons.arrow_forward, size: 18),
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

  // ميزّة تفاعلية للـ Quick Tags عند الضغط عليها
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