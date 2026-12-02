import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class IllustrationPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const IllustrationPanel({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: c.outlineVariant, width: 1),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}
