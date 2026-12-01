import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_status_badge.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_card.dart';

class LiveIllustration extends StatelessWidget {
  const LiveIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 280.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RunCard(
              title: 'Checkout flow',
              meta: 'Step 6 of 9 · 0:42',
              status: RunStatus.running,
              progress: 0.66,
            ),
            SizedBox(height: 10.h),
            const RunCard(
              title: 'Login & sign-up',
              meta: '12 steps · 1:08',
              status: RunStatus.pass,
              progress: 1,
            ),
            SizedBox(height: 10.h),
            const RunCard(
              title: 'Search results',
              meta: 'Failed at step 4',
              status: RunStatus.fail,
              progress: 0.45,
            ),
          ],
        ),
      ),
    );
  }
}
