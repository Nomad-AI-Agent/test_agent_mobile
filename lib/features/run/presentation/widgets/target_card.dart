import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/target_url_input.dart';

/// One role in multi-role mode: "Target N" with URL and role fields.
class TargetCard extends StatelessWidget {
  final int index;
  final TargetRow target;
  final VoidCallback? onRemove;

  const TargetCard({
    super.key,
    required this.index,
    required this.target,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: c.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'TARGET ${index + 1}',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: c.textMuted,
                ),
              ),
              const Spacer(),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Remove target',
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: c.textMuted,
                  ),
                )
              else
                SizedBox(height: 40.h),
            ],
          ),
          TargetUrlInput(controller: target.urlController),
          SizedBox(height: 8.h),
          TextField(
            controller: target.roleController,
            style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
            decoration: runInputDecoration(
              context,
              hint: 'Role, e.g. customer or admin',
              icon: Icons.badge_outlined,
            ),
          ),
        ],
      ),
    );
  }
}
