import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';

/// Tappable chips of recently tested URLs.
class RecentUrls extends StatelessWidget {
  final List<String> urls;
  final ValueChanged<String> onSelected;

  const RecentUrls({super.key, required this.urls, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const SizedBox.shrink();
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.run_scope_recentlyTested),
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
            for (final url in urls)
              ActionChip(
                onPressed: () => onSelected(url),
                avatar: Icon(
                  Icons.history_rounded,
                  size: 14.sp,
                  color: c.textMuted,
                ),
                label: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 200.w),
                  // URLs read left to right, even in RTL layouts.
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      RunFormatters.shortUrl(url),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                labelStyle: TextStyle(fontSize: 12.sp, color: c.textSecondary),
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
