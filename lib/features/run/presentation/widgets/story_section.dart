import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_field_label.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_step_card.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/story_examples.dart';

/// Step 2: the user story, with a live character count and examples.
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
            builder: (context, value, _) => Text(
              context.plural(
                LocaleKeys.run_story_chars,
                value.text.trim().length,
              ),
              style: TextStyle(fontSize: 11.sp, color: c.textMuted),
            ),
          ),
        ),
        TextField(
          controller: controller,
          minLines: 5,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          style: TextStyle(fontSize: 14.sp, height: 1.5, color: c.textPrimary),
          decoration: runInputDecoration(
            context,
            hint: context.tr(LocaleKeys.run_story_hint),
          ),
        ),
        SizedBox(height: 14.h),
        StoryExamples(
          onSelected: (story) {
            controller.text = story;
            controller.selection = TextSelection.collapsed(
              offset: story.length,
            );
          },
        ),
      ],
    );
  }
}
