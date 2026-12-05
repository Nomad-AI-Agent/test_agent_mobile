import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/add_target_button.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_field_label.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/target_card.dart';

/// List of role targets plus "Add target".
class MultiTargetSection extends StatelessWidget {
  final List<TargetRow> targets;
  final VoidCallback onAddTarget;
  final ValueChanged<String> onRemoveTarget;
  final void Function(String id, {String? url, String? role}) onTargetChanged;

  /// Target id → what's wrong with its URL (translation key).
  final Map<String, String> targetErrors;

  const MultiTargetSection({
    super.key,
    required this.targets,
    required this.onAddTarget,
    required this.onRemoveTarget,
    required this.onTargetChanged,
    this.targetErrors = const {},
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RunFieldLabel(
          context.tr(LocaleKeys.run_scope_targets),
          suffix: context.tr(LocaleKeys.run_scope_targetsHint),
        ),
        for (var i = 0; i < targets.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: TargetCard(
              key: ValueKey(targets[i].id),
              index: i,
              target: targets[i],
              urlError: targetErrors[targets[i].id],
              onUrlChanged: (v) => onTargetChanged(targets[i].id, url: v),
              onRoleChanged: (v) => onTargetChanged(targets[i].id, role: v),
              onRemove: targets.length > 1
                  ? () => onRemoveTarget(targets[i].id)
                  : null,
            ),
          ),
        AddTargetButton(onPressed: onAddTarget),
      ],
    );
  }
}
