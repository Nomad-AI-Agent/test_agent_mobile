import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Back button + "Live run" / "Run report" title and short run id.
class RunDetailsTopBar extends StatelessWidget {
  final String title;
  final String runId;
  final VoidCallback onBack;

  const RunDetailsTopBar({
    super.key,
    required this.title,
    required this.runId,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shortId = runId.length > 8 ? runId.substring(0, 8) : runId;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 20.w, 4.h),
      child: Row(
        children: [
          SizedBox(
            width: 40.w,
            height: 40.w,
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                side: BorderSide(color: c.outlineVariant, width: 1.5),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                semanticLabel: context.tr(LocaleKeys.common_back),
                size: 18.sp,
                color: c.textPrimary,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: c.onSurface,
                  ),
                ),
                Text(
                  context.tr(
                    LocaleKeys.runDetails_runNumber,
                    namedArgs: {'id': shortId},
                  ),
                  style: TextStyle(
                    fontSize: 11.sp,
                    letterSpacing: 0.4,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
