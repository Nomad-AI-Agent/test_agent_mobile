import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "Need inspiration?" chips that fill the story with a sample journey.
class StoryExamples extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const StoryExamples({super.key, required this.onSelected});

  /// (icon, label key, story key) for each sample journey.
  static final examples = <(IconData, String, String)>[
    (
      Icons.login_rounded,
      LocaleKeys.run_story_examples_login_label,
      LocaleKeys.run_story_examples_login_story,
    ),
    (
      Icons.person_add_alt_1_outlined,
      LocaleKeys.run_story_examples_signUp_label,
      LocaleKeys.run_story_examples_signUp_story,
    ),
    (
      Icons.shopping_cart_outlined,
      LocaleKeys.run_story_examples_checkout_label,
      LocaleKeys.run_story_examples_checkout_story,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.run_story_inspiration),
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: c.textMuted,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (icon, label, story) in examples)
              ActionChip(
                onPressed: () => onSelected(context.tr(story)),
                avatar: Icon(icon, size: 14.sp, color: c.textSecondary),
                label: Text(context.tr(label)),
                labelStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
                backgroundColor: c.surface,
                side: BorderSide(color: c.outlineVariant),
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ],
    );
  }
}
