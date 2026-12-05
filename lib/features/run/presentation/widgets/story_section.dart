import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run/data/models/run_form_state.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_field_label.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_step_card.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/story_examples.dart';

/// Step 2: the user story, with a live "count / max" and examples. The
/// field stops at [RunFormState.maxStoryLength] (a long paste is cut there).
class StorySection extends StatelessWidget {
  final TextEditingController controller;

  const StorySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return RunStepCard(
      step: 2,
      title: context.tr(LocaleKeys.run_story_title),
      subtitle: context.tr(LocaleKeys.run_story_subtitle),
      children: [
        RunFieldLabel(
          context.tr(LocaleKeys.run_story_label),
          trailing: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              const max = RunFormState.maxStoryLength;
              final count = value.text.characters.length;
              return Text(
                context.tr(
                  LocaleKeys.run_story_charsOfMax,
                  namedArgs: {'count': '$count', 'max': '$max'},
                ),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: count >= max * 0.9 ? FontWeight.w600 : null,
                  // Amber when close, red at the limit.
                  color: count >= max
                      ? c.fail
                      : count >= max * 0.9
                      ? c.warn
                      : c.textMuted,
                ),
              );
            },
          ),
        ),
        TextField(
          controller: controller,
          minLines: 5,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(RunFormState.maxStoryLength),
          ],
          style: TextStyle(fontSize: 14.sp, height: 1.5, color: c.textPrimary),
          decoration: runInputDecoration(
            context,
            hint: context.tr(LocaleKeys.run_story_hint),
          ),
        ),
        SizedBox(height: 14.h),
        StoryExamples(
          onSelected: (story) {
            final previous = controller.value;
            controller.value = TextEditingValue(
              text: story,
              selection: TextSelection.collapsed(offset: story.length),
            );
            // Replacing something the user wrote: let them get it back.
            if (previous.text.trim().isNotEmpty && previous.text != story) {
              AppSnackBar.show(
                context.tr(LocaleKeys.run_story_replaced),
                actionLabel: context.tr(LocaleKeys.common_undo),
                onAction: () => controller.value = previous,
              );
            }
          },
        ),
      ],
    );
  }
}
