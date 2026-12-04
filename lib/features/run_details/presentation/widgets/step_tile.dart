import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_step_model.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/screenshot_image.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/step_status_icon.dart';

/// One step on the timeline. Tap to expand error / target / value /
/// screenshot; tap the screenshot to open it full screen.
class StepTile extends StatefulWidget {
  final int number;
  final RunStepModel step;
  final String? role;
  final String? screenshotUrl;
  final bool isLive;
  final bool isLast;
  final VoidCallback? onOpenScreenshot;

  const StepTile({
    super.key,
    required this.number,
    required this.step,
    required this.isLive,
    required this.isLast,
    this.role,
    this.screenshotUrl,
    this.onOpenScreenshot,
  });

  @override
  State<StepTile> createState() => _StepTileState();
}

class _StepTileState extends State<StepTile> {
  bool _expanded = false;

  bool get _hasDetails =>
      (widget.step.error?.isNotEmpty ?? false) ||
      (widget.step.target?.isNotEmpty ?? false) ||
      (widget.step.value?.isNotEmpty ?? false) ||
      widget.screenshotUrl != null;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final step = widget.step;
    final failed = RunStatus.parse(step.status) == RunStatus.fail;

    Widget detail(String label, String value) => Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label  ',
              style: TextStyle(fontWeight: FontWeight.w600, color: c.textMuted),
            ),
            TextSpan(text: value),
          ],
        ),
        style: TextStyle(
          fontSize: 12.sp,
          fontFamily: 'monospace',
          color: c.textSecondary,
        ),
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline rail
          Column(
            children: [
              StepStatusIcon(status: step.status, isLive: widget.isLive),
              if (!widget.isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: EdgeInsets.symmetric(vertical: 3.h),
                    color: c.outlineVariant,
                  ),
                ),
            ],
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _hasDetails
                  ? () => setState(() => _expanded = !_expanded)
                  : null,
              child: Padding(
                padding: EdgeInsets.only(bottom: widget.isLast ? 0 : 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.number.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                        if (step.action?.isNotEmpty ?? false) ...[
                          SizedBox(width: 8.w),
                          _Badge(text: step.action!.toUpperCase()),
                        ],
                        if (widget.role?.isNotEmpty ?? false) ...[
                          SizedBox(width: 6.w),
                          _Badge(text: widget.role!, outlined: true),
                        ],
                        const Spacer(),
                        if (step.durationMs != null)
                          Text(
                            RunFormatters.duration(step.durationMs! / 1000),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: c.textMuted,
                            ),
                          ),
                        if (_hasDetails)
                          Icon(
                            _expanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 18.sp,
                            color: c.textMuted,
                          ),
                      ],
                    ),
                    if (step.description?.isNotEmpty ?? false) ...[
                      SizedBox(height: 4.h),
                      Text(
                        step.description!,
                        style: TextStyle(
                          fontSize: 13.sp,
                          height: 1.4,
                          color: failed ? c.fail : c.textPrimary,
                        ),
                      ),
                    ],
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.topCenter,
                      child: !_expanded
                          ? const SizedBox(width: double.infinity)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (step.error?.isNotEmpty ?? false)
                                  Container(
                                    width: double.infinity,
                                    margin: EdgeInsets.only(top: 8.h),
                                    padding: EdgeInsets.all(10.w),
                                    decoration: BoxDecoration(
                                      color: c.failDim,
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Text(
                                      step.error!,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        height: 1.4,
                                        color: c.fail,
                                      ),
                                    ),
                                  ),
                                if (step.target?.isNotEmpty ?? false)
                                  detail(
                                    context.tr(
                                      LocaleKeys.runDetails_steps_target,
                                    ),
                                    step.target!,
                                  ),
                                if (step.value?.isNotEmpty ?? false)
                                  detail(
                                    context.tr(
                                      LocaleKeys.runDetails_steps_value,
                                    ),
                                    step.value!,
                                  ),
                                if (widget.screenshotUrl != null)
                                  GestureDetector(
                                    onTap: widget.onOpenScreenshot,
                                    child: Container(
                                      margin: EdgeInsets.only(top: 10.h),
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        border: Border.all(
                                          color: c.outlineVariant,
                                        ),
                                      ),
                                      child: AspectRatio(
                                        aspectRatio: 16 / 10,
                                        child: ScreenshotImage(
                                          url: widget.screenshotUrl!,
                                          fit: BoxFit.cover,
                                          decodeWidth: 300,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final bool outlined;

  const _Badge({required this.text, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6.r),
        border: outlined ? Border.all(color: c.outlineVariant) : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: c.textSecondary,
        ),
      ),
    );
  }
}
