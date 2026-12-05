import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';

/// Placeholder for a run card ([SequenceCard]): status icon, title, URL,
/// and the steps bar with its meta row.
class RunCardSkeleton extends StatelessWidget {
  const RunCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: 36.w, height: 36.w, circle: true),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Bone.line(fontSize: 14.sp)),
                    SizedBox(width: 24.w),
                    Bone(width: 44.w, height: 18.h, radius: 99),
                  ],
                ),
                SizedBox(height: 8.h),
                Bone.line(fontSize: 11.sp, width: 160.w),
                SizedBox(height: 12.h),
                Bone(height: 6.h),
                SizedBox(height: 10.h),
                Bone.line(fontSize: 10.sp, width: 120.w),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder for a project card: icon, name, two lines of description,
/// and the runs chip.
class ProjectCardSkeleton extends StatelessWidget {
  const ProjectCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: 40.w, height: 40.w, radius: 12.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.line(fontSize: 15.sp, width: 150.w),
                SizedBox(height: 8.h),
                Bone.line(fontSize: 12.sp),
                SizedBox(height: 6.h),
                Bone.line(fontSize: 12.sp, width: 180.w),
                SizedBox(height: 12.h),
                Bone(width: 70.w, height: 20.h, radius: 99),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder for a notification row: type icon, title, body, time.
class NotificationSkeleton extends StatelessWidget {
  const NotificationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: 36.w, height: 36.w, circle: true),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.line(fontSize: 14.sp, width: 170.w),
                SizedBox(height: 8.h),
                Bone.line(fontSize: 12.sp),
                SizedBox(height: 6.h),
                Bone.line(fontSize: 10.sp, width: 60.w),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A screen title block: small eyebrow line over a two-line serif title.
class HeaderSkeleton extends StatelessWidget {
  const HeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone.line(fontSize: 11.sp, width: 90.w),
          SizedBox(height: 12.h),
          Bone.line(fontSize: 26.sp, width: 210.w),
          SizedBox(height: 8.h),
          Bone.line(fontSize: 26.sp, width: 150.w),
        ],
      ),
    );
  }
}

/// [count] copies of [item], spaced like the app's lists, not scrollable
/// (a skeleton fills the screen once).
class SkeletonList extends StatelessWidget {
  final Widget item;
  final int count;
  final EdgeInsetsGeometry? padding;

  const SkeletonList({
    super.key,
    required this.item,
    this.count = 5,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: item,
            ),
        ],
      ),
    );
  }
}
