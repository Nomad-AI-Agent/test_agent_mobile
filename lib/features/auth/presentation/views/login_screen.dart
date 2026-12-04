import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_header.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_scaffold.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/login/login_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_response_model.dart';
import 'package:test_agent_mobile/features/auth/presentation/logic/login_notifier.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late GlobalKey<FormState> formKey;

  @override
  void initState() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    formKey = GlobalKey<FormState>();
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String _mapErrorToMessage(Object error) {
    // Show the server's reason (e.g. "Email already registered") when we have it.
    if (error is ApiException && error.message.isNotEmpty) return error.message;
    return 'Login failed. Please check your credentials and try again.';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<LoginResponseModel?>>(loginNotifierProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        data: (data) {
          if (data != null) {
            context.go(Routes.navigationScreen);
          }
        },
        error: (error, stackTrace) {
          AppSnackBar.show(_mapErrorToMessage(error), tone: SnackTone.error);
        },
      );
    });

    return AuthScaffold(
      children: [
        SizedBox(height: 24.h),
        const AuthHeader(
          eyebrow: 'WELCOME BACK',
          title: 'Sign in to\nNomad',
          description: 'Pick up where you left off and keep your runs going.',
        ),
        SizedBox(height: 32.h),
        LoginForm(
          emailController: emailController,
          passwordController: passwordController,
          formKey: formKey,
        ),
      ],
    );
  }
}
