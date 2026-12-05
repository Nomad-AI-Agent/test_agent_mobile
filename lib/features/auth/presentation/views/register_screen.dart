import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_header.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_scaffold.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/register_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/features/auth/presentation/logic/register_notifier.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController fullNameController;
  late TextEditingController usernameController;
  late GlobalKey<FormState> formKey;

  @override
  void initState() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    fullNameController = TextEditingController();
    usernameController = TextEditingController();
    formKey = GlobalKey<FormState>();
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    usernameController.dispose();
    super.dispose();
  }

  String _mapErrorToMessage(BuildContext context, Object error) {
    // Show the server's reason (e.g. "Email already registered") when we have it.
    if (error is ApiException && error.message.isNotEmpty) return error.message;
    return context.tr(LocaleKeys.auth_register_failed);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(registerNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          context.pop();
        },
        error: (error, stackTrace) {
          AppSnackBar.show(
            _mapErrorToMessage(context, error),
            tone: SnackTone.error,
          );
        },
      );
    });

    return AuthScaffold(
      onBack: () => context.pop(),
      children: [
        SizedBox(height: 16.h),
        AuthHeader(
          eyebrow: context.tr(LocaleKeys.auth_register_eyebrow),
          title: context.tr(LocaleKeys.auth_register_title),
          description: context.tr(LocaleKeys.auth_register_description),
        ),
        SizedBox(height: 28.h),
        RegisterForm(
          fullNameController: fullNameController,
          usernameController: usernameController,
          emailController: emailController,
          passwordController: passwordController,
          formKey: formKey,
        ),
      ],
    );
  }
}
