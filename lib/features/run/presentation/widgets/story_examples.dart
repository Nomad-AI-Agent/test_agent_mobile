import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "Need inspiration?" chips that fill the story with a sample journey.
class StoryExamples extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const StoryExamples({super.key, required this.onSelected});

  static const examples = <(IconData, String, String)>[
    (
      Icons.login_rounded,
      'Login',
      'User logs in with valid credentials, lands on the dashboard and sees '
          'their name in the header. Then logs out and is returned to the '
          'login page.',
    ),
    (
      Icons.person_add_alt_1_outlined,
      'Sign up',
      'New user opens the sign-up page, fills in name, email and password, '
          'submits the form and is taken to a welcome screen. An invalid email '
          'shows a clear error message.',
    ),
    (
      Icons.shopping_cart_outlined,
      'Checkout',
      'Shopper searches for a product, adds it to the cart, opens the cart, '
          'checks that the total is correct and proceeds to checkout.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NEED INSPIRATION?',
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
                onPressed: () => onSelected(story),
                avatar: Icon(icon, size: 14.sp, color: c.textSecondary),
                label: Text(label),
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
