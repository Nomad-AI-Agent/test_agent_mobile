import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_request_model.dart';
import 'package:test_agent_mobile/features/auth/presentation/logic/login_notifier.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_email_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_footer_prompt.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_primary_button.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/login/login_password_field.dart';

class LoginForm extends ConsumerWidget {
  const LoginForm({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.formKey,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final GlobalKey<FormState> formKey;

  Future<void> _onLoginPressed(BuildContext context, WidgetRef ref) async {
    FocusScope.of(context).unfocus();
    if (formKey.currentState?.validate() ?? false) {
      final body = LoginRequestModel(
        login: emailController.text.trim(),
        password: passwordController.text,
      );
      await ref.read(loginNotifierProvider.notifier).login(body);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginState = ref.watch(loginNotifierProvider);

    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthEmailField(controller: emailController),
            SizedBox(height: 18.h),
            LoginPasswordField(
              controller: passwordController,
              onForgotPasswordTap: () {},
            ),
            SizedBox(height: 32.h),
            AuthPrimaryButton(
              label: context.tr(LocaleKeys.auth_login_submit),
              isLoading: loginState.isLoading,
              onPressed: () => _onLoginPressed(context, ref),
            ),
            SizedBox(height: 20.h),
            AuthFooterPrompt(
              text: context.tr(LocaleKeys.auth_login_noAccount),
              actionLabel: context.tr(LocaleKeys.auth_login_signUp),
              onAction: () => context.push(Routes.registerScreen),
            ),
          ],
        ),
      ),
    );
  }
}
