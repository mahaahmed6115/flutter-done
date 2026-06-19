import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/message_screens/messagescreen.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  @override
  Widget build(BuildContext context) {
    // تعريف متغيرات الألوان للدارك مود
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFB);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D3D);
    final subTextColor = isDark ? Colors.white70 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0.5,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Archive',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
      ),
      body: archiveList.isEmpty
          ? _buildEnhancedEmptyState(textColor)
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: archiveList.length,
              itemBuilder: (context, index) {
                final msg = archiveList[index];
                return _buildDismissibleArchiveTile(
                  msg,
                  index,
                  cardColor,
                  textColor,
                  subTextColor,
                  isDark,
                );
              },
            ),
    );
  }

  Widget _buildDismissibleArchiveTile(
    Map<String, dynamic> msg,
    int index,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    bool isDark,
  ) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction) {
        setState(() {
          if (msg['isCompany'] == true) {
            companyMessages.add(msg);
          } else {
            individualMessages.add(msg);
          }
          archiveList.removeAt(index);
        });

        // تعديل الـ SnackBar هنا عشان يظهر في الدارك مود
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${msg['name']} restored to ${msg['isCompany'] ? 'Companies' : 'Individuals'}",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            // لو دارك مود نخليه رمادي غامق، لو لايت مود نخليه كحلي
            backgroundColor: isDark
                ? const Color(0xFF333333)
                : const Color(0xFF1A1D3D),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      background: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF5E8D5E),
          borderRadius: BorderRadius.circular(16.r),
        ),
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 25.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.unarchive_outlined, color: Colors.white, size: 28.sp),
            SizedBox(height: 4.h),
            Text(
              "Restore",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: _buildArchiveTileLayout(msg, cardColor, textColor, subTextColor),
    );
  }

  Widget _buildArchiveTileLayout(
    Map<String, dynamic> msg,
    Color cardColor,
    Color textColor,
    Color subTextColor,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              image: DecorationImage(
                image: AssetImage(msg['img']),
                fit: BoxFit.cover,
              ),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  msg['name'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  msg['sub'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: subTextColor, fontSize: 13.sp),
                ),
              ],
            ),
          ),
          Icon(
            Icons.inventory_2_outlined,
            color: Colors.grey.shade400,
            size: 22.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedEmptyState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(30.w),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.archive_outlined,
              size: 80.sp,
              color: Colors.grey.shade300,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'Your archive is empty',
            style: TextStyle(
              color: textColor,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Messages you archive will appear here.',
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}
