import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/skeletons.dart';

/// A project's page while it loads: name and description, the health
/// card, the "New run" button and its runs.
class ProjectDetailsSkeleton extends StatelessWidget {
  const ProjectDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.line(fontSize: 11.sp, width: 120.w),
                  SizedBox(height: 12.h),
                  Bone.line(fontSize: 28.sp, width: 200.w),
                  SizedBox(height: 12.h),
                  Bone.line(fontSize: 13.sp),
                  SizedBox(height: 6.h),
                  Bone.line(fontSize: 13.sp, width: 220.w),
                ],
              ),
            ),
            SizedBox(height: 22.h),
            SkeletonCard(
              padding: EdgeInsets.all(18.w),
              radius: 22.r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.line(fontSize: 11.sp, width: 90.w),
                  SizedBox(height: 14.h),
                  Bone.line(fontSize: 30.sp, width: 90.w),
                  SizedBox(height: 14.h),
                  Bone(height: 8.h),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            ShimmerArea(child: Bone(height: 50.h, radius: 99)),
            SizedBox(height: 28.h),
            const ProjectRunsSkeleton(),
          ],
        ),
      ),
    );
  }
}

/// The project's runs while they load (also used on its own, when only the
/// runs are still coming).
class ProjectRunsSkeleton extends StatelessWidget {
  const ProjectRunsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          const RunCardSkeleton(),
          SizedBox(height: 10.h),
        ],
      ],
    );
  }
}
