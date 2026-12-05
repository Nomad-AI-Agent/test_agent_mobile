import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';

/// A run's page while it loads: status banner, the screenshot frame, the
/// story and the first steps.
class RunDetailsSkeleton extends StatelessWidget {
  const RunDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget step() => Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: ShimmerArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone(width: 28.w, height: 28.w, circle: true),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.line(fontSize: 13.sp, width: 180.w),
                  SizedBox(height: 7.h),
                  Bone.line(fontSize: 11.sp),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonCard(
              child: Row(
                children: [
                  Bone(width: 32.w, height: 32.w, circle: true),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.line(fontSize: 14.sp, width: 140.w),
                        SizedBox(height: 7.h),
                        Bone.line(fontSize: 11.sp, width: 200.w),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            SkeletonCard(
              padding: EdgeInsets.zero,
              radius: 20.r,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Bone(height: double.infinity, radius: 20.r),
              ),
            ),
            SizedBox(height: 14.h),
            SkeletonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.line(fontSize: 11.sp, width: 80.w),
                  SizedBox(height: 12.h),
                  Bone.line(fontSize: 13.sp),
                  SizedBox(height: 6.h),
                  Bone.line(fontSize: 13.sp, width: 230.w),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            ShimmerArea(
              child: Bone.line(fontSize: 14.sp, width: 70.w),
            ),
            SizedBox(height: 16.h),
            for (var i = 0; i < 4; i++) step(),
          ],
        ),
      ),
    );
  }
}
