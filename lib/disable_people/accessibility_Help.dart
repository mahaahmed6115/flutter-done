import 'package:flutter/material.dart';


class AccessibilityHelpPage extends StatefulWidget {
  const AccessibilityHelpPage({super.key});

  @override
  State<AccessibilityHelpPage> createState() => _AccessibilityHelpPageState();
}

class _AccessibilityHelpPageState extends State<AccessibilityHelpPage> {
  final Color primaryGreen = const Color(0xFF108A50);
  final Color bgLightGreen = const Color(0xFFF1F8F4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.maybePop(context);
          },
        ),
        title: const Text('Accessibility Help', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined, color: Colors.black),
            onPressed: () => _showSnackBar('Opening Support Hotline...'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we\nassist you today?',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]),
                      ),
                      const SizedBox(height: 8),
                      Text('We are here to support you.', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                    ],
                  ),
                ),
                // تم تعديل هذا الجزء لعرض صورتك الجديدة كاملة ومحددة الأبعاد
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: bgLightGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/help2.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.support_agent, size: 50, color: primaryGreen),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView(
                children: [
                  _buildHelpCard(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Chat with Support',
                    sub: 'Talk to our support team',
                    onTap: () => _showSnackBar('Opening Chat Support...'),
                  ),
                  _buildHelpCard(
                    icon: Icons.mic_none_rounded,
                    title: 'Voice Assistance',
                    sub: 'Get help using voice guidance',
                    onTap: () => _showSnackBar('Activating Voice Assistance...'),
                  ),
                  _buildHelpCard(
                    icon: Icons.article_outlined,
                    title: 'Help Center',
                    sub: 'Browse articles and guides',
                    onTap: () => _showSnackBar('Opening Help Center...'),
                  ),
                  _buildHelpCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Report an Issue',
                    sub: 'Let us know if you face any problems',
                    onTap: () => _showSnackBar('Redirecting to Report Page...'),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _showSnackBar('Calling support line: 0100 123 4567'),
              child: Container(
                margin: const EdgeInsets.only(bottom: 25),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: primaryGreen, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      radius: 25,
                      child: Icon(Icons.phone_in_talk, color: Colors.white),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Need Immediate Help?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 4),
                          Text('Call our support line', style: TextStyle(color: Colors.white, fontSize: 12)),
                          SizedBox(height: 4),
                          Text('0100 123 4567', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.8), size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- الدالة الأولى: لإظهار التنبيهات بالأسفل بشكل تفاعلي ---
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars(); // لمسح التنبيهات السابقة أولاً لتظهر فوراً
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- الدالة الثانية: لبناء كروت المساعدة المكررة بشكل منظم وتفاعلي ---
  Widget _buildHelpCard({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: bgLightGreen,
          radius: 25,
          child: Icon(icon, color: primaryGreen),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(sub, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}