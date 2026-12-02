import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/auth/sign_out.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Round "sign out" button (matches the theme toggle). Asks first.
class SignOutButton extends ConsumerStatefulWidget {
  const SignOutButton({super.key});

  @override
  ConsumerState<SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends ConsumerState<SignOutButton> {
  bool _busy = false;

  Future<void> _confirmAndSignOut() async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          'Sign out?',
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: c.onSurface,
          ),
        ),
        content: Text(
          'Your cached runs and projects will be removed from this device.',
          style: TextStyle(
            fontSize: 14.sp,
            height: 1.4,
            color: c.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: c.textPrimary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Sign out', style: TextStyle(color: c.fail)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    await ref.read(signOutProvider).call();
    // The app root navigates to login once the session has ended.
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: 'Sign out',
      child: InkWell(
        borderRadius: BorderRadius.circular(6.r),
        onTap: _busy ? null : _confirmAndSignOut,
        child: Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: c.outlineVariant, width: 1.5),
          ),
          child: _busy
              ? SizedBox(
                  width: 18.sp,
                  height: 18.sp,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.textSecondary,
                  ),
                )
              : Icon(Icons.logout_rounded, size: 18.sp, color: c.textSecondary),
        ),
      ),
    );
  }
}
