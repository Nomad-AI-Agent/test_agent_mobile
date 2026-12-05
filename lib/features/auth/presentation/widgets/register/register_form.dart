import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/data/models/register/register_request_model.dart';
import 'package:test_agent_mobile/features/auth/presentation/logic/register_notifier.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_email_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_footer_prompt.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_primary_button.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/register_full_name_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/register_password_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/register_terms_text.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/register_username_field.dart';

class RegisterForm extends ConsumerWidget {
  const RegisterForm({
    super.key,
    required this.fullNameController,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.formKey,
  });

  final TextEditingController fullNameController;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final GlobalKey<FormState> formKey;

  Future<void> _onRegisterPressed(BuildContext context, WidgetRef ref) async {
    FocusScope.of(context).unfocus();
    if (formKey.currentState?.validate() ?? false) {
      final body = RegisterRequestModel(
        fullname: fullNameController.text.trim(),
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      await ref.read(registerNotifierProvider.notifier).register(body);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registerState = ref.watch(registerNotifierProvider);

    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RegisterFullNameField(controller: fullNameController),
            SizedBox(height: 16.h),
            RegisterUsernameField(controller: usernameController),
            SizedBox(height: 16.h),
            AuthEmailField(controller: emailController),
            SizedBox(height: 16.h),
            RegisterPasswordField(controller: passwordController),
            SizedBox(height: 28.h),
            AuthPrimaryButton(
              label: context.tr(LocaleKeys.auth_register_submit),
              isLoading: registerState.isLoading,
              onPressed: () => _onRegisterPressed(context, ref),
            ),
            SizedBox(height: 14.h),
            const Center(child: RegisterTermsText()),
            SizedBox(height: 12.h),
            AuthFooterPrompt(
              text: context.tr(LocaleKeys.auth_register_haveAccount),
              actionLabel: context.tr(LocaleKeys.auth_register_signIn),
              onAction: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
