import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;
import 'homepage.dart';

class PromoCard extends StatelessWidget {
  final PromoData item;
  final VoidCallback? onTap;

  const PromoCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        layoutBuilder: (currentChild, previousChildren) {
          // ده بيضمن إن الكروت بتفضل فوق بعضها صح أثناء اللف
          return Stack(
            children: [
              if (previousChildren.isNotEmpty) previousChildren.first,
              if (currentChild != null) currentChild,
            ],
          );
        },
        transitionBuilder: (Widget child, Animation<double> animation) {
          final rotate = Tween(begin: math.pi, end: 0.0).animate(animation);

          return AnimatedBuilder(
            animation: rotate,
            child: child,
            builder: (context, child) {
              final isBack = child!.key == const ValueKey(true);

              var tilt = rotate.value;
              if (isBack) {
                tilt += math.pi;
              }

              // إضافة منظور (Perspective) عشان اللفة تبان 3D أكتر
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // ده بيعمل عمق للـ animation
                  ..rotateY(tilt),
                alignment: Alignment.center,
                child: child,
              );
            },
          );
        },
        child: item.isFlipped ? _buildBackCard(item) : _buildFrontCard(item),
      ),
    );
  }

  Widget _buildFrontCard(PromoData item) {
    return Container(
      key: const ValueKey(false),
      width: 270.w,
      margin: EdgeInsets.only(right: 15.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        gradient: LinearGradient(
          colors: [item.color.withOpacity(0.9), item.color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(22.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, color: Colors.white, size: 24.sp),
            const Spacer(),
            Text(
              item.title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              item.desc,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackCard(PromoData item) {
    return Transform(
      // التعديل السحري هنا: بنلف الـ Widget نفسه 180 درجة
      // عشان لما الأنميشن يلفه يظهر معدول للمستخدم
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(math.pi),
      child: Container(
        key: const ValueKey(true),
        width: 270.w,
        margin: EdgeInsets.only(right: 15.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          color: const Color(0xFF1A1D3D),
          border: Border.all(color: item.color.withOpacity(0.5), width: 2),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline_rounded, color: item.color, size: 20.sp),
              SizedBox(height: 10.h),
              Text(
                item.backDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
