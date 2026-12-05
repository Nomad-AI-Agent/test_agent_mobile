import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/skeletons.dart';

/// The dashboard while it loads: header, success rate, the three stats and
/// recent runs, in the same places as the real content.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget statTile() => Expanded(
      child: SkeletonCard(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone.line(fontSize: 10.sp, width: 50.w),
            SizedBox(height: 10.h),
            Bone.line(fontSize: 20.sp, width: 40.w),
          ],
        ),
      ),
    );

    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeaderSkeleton(),
            SizedBox(height: 24.h),
            SkeletonCard(
              padding: EdgeInsets.all(18.w),
              radius: 22.r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.line(fontSize: 11.sp, width: 100.w),
                  SizedBox(height: 14.h),
                  Bone.line(fontSize: 36.sp, width: 110.w),
                  SizedBox(height: 14.h),
                  Bone(height: 8.h),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                statTile(),
                SizedBox(width: 10.w),
                statTile(),
                SizedBox(width: 10.w),
                statTile(),
              ],
            ),
            SizedBox(height: 28.h),
            ShimmerArea(
              child: Row(
                children: [
                  Bone.line(fontSize: 14.sp, width: 110.w),
                  const Spacer(),
                  Bone.line(fontSize: 12.sp, width: 50.w),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            for (var i = 0; i < 3; i++) ...[
              const RunCardSkeleton(),
              SizedBox(height: 10.h),
            ],
          ],
        ),
      ),
    );
  }
}
