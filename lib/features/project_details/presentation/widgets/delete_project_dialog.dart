import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Asks before deleting. Resolves to true when the user confirms.
Future<bool> confirmDeleteProject(BuildContext context, String name) async {
  final c = context.colors;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      icon: Icon(Icons.delete_outline_rounded, size: 28.sp, color: c.fail),
      title: Text(
        'Delete "$name"?',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: c.onSurface,
        ),
      ),
      content: Text(
        "This project will be removed. This can't be undone.",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14.sp, height: 1.4, color: c.textSecondary),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          style: OutlinedButton.styleFrom(
            shape: const StadiumBorder(),
            side: BorderSide(color: c.outlineVariant, width: 1.5),
          ),
          child: Text('Cancel', style: TextStyle(color: c.textPrimary)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: c.fail,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
