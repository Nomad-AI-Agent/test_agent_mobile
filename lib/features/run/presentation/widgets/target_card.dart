import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/target_url_input.dart';

/// One role in multi-role mode: "Target N" with URL and role fields.
class TargetCard extends StatefulWidget {
  final int index;
  final TargetRow target;
  final VoidCallback? onRemove;
  final ValueChanged<String> onUrlChanged;
  final ValueChanged<String> onRoleChanged;

  /// What's wrong with this target's URL, as a translation key.
  final String? urlError;

  const TargetCard({
    super.key,
    required this.index,
    required this.target,
    this.onRemove,
    required this.onUrlChanged,
    required this.onRoleChanged,
    this.urlError,
  });

  @override
  State<TargetCard> createState() => _TargetCardState();
}

class _TargetCardState extends State<TargetCard> {
  late final TextEditingController _url = TextEditingController(
    text: widget.target.url,
  );
  late final TextEditingController _role = TextEditingController(
    text: widget.target.role,
  );

  @override
  void dispose() {
    _url.dispose();
    _role.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index;
    final onRemove = widget.onRemove;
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
                context.tr(
                  LocaleKeys.run_target_label,
                  namedArgs: {'number': '${index + 1}'},
                ),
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
                  tooltip: context.tr(LocaleKeys.run_target_remove),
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
          TargetUrlInput(
            controller: _url,
            onChanged: widget.onUrlChanged,
            errorText: widget.urlError == null
                ? null
                : context.tr(widget.urlError!),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _role,
            onChanged: widget.onRoleChanged,
            style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
            decoration: runInputDecoration(
              context,
              hint: context.tr(LocaleKeys.run_target_roleHint),
              icon: Icons.badge_outlined,
            ),
          ),
        ],
      ),
    );
  }
}
