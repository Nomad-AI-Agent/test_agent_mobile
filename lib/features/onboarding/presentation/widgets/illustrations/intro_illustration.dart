import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/capability_chip.dart';

class IntroIllustration extends StatelessWidget {
  const IntroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        // Soft concentric rings
        for (final size in [250.0, 190.0])
          Container(
            width: size.w,
            height: size.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: c.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
        Container(
          width: 104.w,
          height: 104.w,
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(color: c.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.10),
                blurRadius: 40,
                spreadRadius: 4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Image.asset(context.logoAsset, width: 58.w, height: 58.w),
        ),
        Positioned(
          top: 18.h,
          left: 6.w,
          child: const CapabilityChip(
            icon: Icons.explore_outlined,
            label: 'Explore',
          ),
        ),
        Positioned(
          top: 50.h,
          right: 0,
          child: const CapabilityChip(
            icon: Icons.task_alt_rounded,
            label: 'Validate',
          ),
        ),
        Positioned(
          bottom: 22.h,
          left: 30.w,
          child: const CapabilityChip(
            icon: Icons.insights_rounded,
            label: 'Report',
          ),
        ),
      ],
    );
  }
}
