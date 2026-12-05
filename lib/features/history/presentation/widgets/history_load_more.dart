import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// End of the History list: fetches the next page as soon as it's built
/// (i.e. scrolled into view), with a retry button if that fails.
class HistoryLoadMore extends StatefulWidget {
  final bool loading;
  final bool failed;
  final VoidCallback onLoadMore;

  const HistoryLoadMore({
    super.key,
    required this.loading,
    required this.failed,
    required this.onLoadMore,
  });

  @override
  State<HistoryLoadMore> createState() => _HistoryLoadMoreState();
}

class _HistoryLoadMoreState extends State<HistoryLoadMore> {
  @override
  void initState() {
    super.initState();
    if (!widget.failed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: widget.loading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.textMuted,
                ),
              )
            : TextButton.icon(
                onPressed: widget.onLoadMore,
                icon: Icon(
                  widget.failed
                      ? Icons.refresh_rounded
                      : Icons.expand_more_rounded,
                  size: 18.sp,
                  color: c.textSecondary,
                ),
                label: Text(
                  context.tr(
                    widget.failed
                        ? LocaleKeys.history_loadMore_failed
                        : LocaleKeys.history_loadMore_idle,
                  ),
                  style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
                ),
              ),
      ),
    );
  }
}
