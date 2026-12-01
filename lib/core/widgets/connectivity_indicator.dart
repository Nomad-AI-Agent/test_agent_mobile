import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class ConnectivityIndicator extends StatelessWidget {
  final bool isConnected;

  const ConnectivityIndicator({required this.isConnected, super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isConnected
          ? 'Connected — data is up to date'
          : 'You are offline — showing cached data',
      preferBelow: true,
      triggerMode: TooltipTriggerMode.tap,
      textStyle: TextStyle(color: context.colors.surface, fontSize: 12.sp),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        isConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
        size: 20.sp,
        color: isConnected ? context.colors.pass : context.colors.warn,
      ),
    );
  }
}
