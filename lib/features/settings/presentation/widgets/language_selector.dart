import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/app/app_locales.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "English | العربية" segmented switch for the app language. Each name is
/// written in its own language so it can be found whatever is active.
/// easy_localization remembers the choice.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  /// Each language's name in that language, by language code.
  static const _names = {'en': 'English', 'ar': 'العربية'};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final current = context.locale;

    Widget segment(Locale locale) {
      final active = current.languageCode == locale.languageCode;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          child: GestureDetector(
            onTap: () {
              if (active) return;
              HapticFeedback.selectionClick();
              context.setLocale(locale);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(vertical: 10.h),
              decoration: BoxDecoration(
                color: active ? c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(99.r),
              ),
              child: Text(
                _names[locale.languageCode]!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: active ? c.surface : c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(color: c.outlineVariant, width: 1.5),
      ),
      child: Row(children: AppLocales.supported.map(segment).toList()),
    );
  }
}
