import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/search/app_search_field.dart';

/// Slides an [AppSearchField] open/closed under a screen header.
class CollapsibleSearch extends StatelessWidget {
  final bool isOpen;
  final String hint;
  final ValueChanged<String> onChanged;

  const CollapsibleSearch({
    super.key,
    required this.isOpen,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: isOpen
          ? Padding(
              padding: EdgeInsets.only(top: 14.h),
              child: AppSearchField(
                hint: hint,
                onChanged: onChanged,
                autofocus: true,
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
