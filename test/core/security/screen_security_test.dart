import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/theme/app_theme.dart';
import 'package:test_agent_mobile/core/security/screen_security.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_input_request_card.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';

import '../../helpers/l10n.dart';

void main() {
  late List<String> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ScreenSecurity.channel, (call) async {
          calls.add(call.method);
          return null;
        });
  });

  Future<void> showCard(WidgetTester tester, String? prompt) =>
      tester.pumpWidget(
        ProviderScope(
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.dark,
              localizationsDelegates: testLocalizationsDelegates,
              home: Scaffold(
                body: prompt == null
                    ? const SizedBox()
                    : RunInputRequestCard(
                        runId: 'r1',
                        request: RunInputRequestModel(prompt: prompt),
                        onSubmit: (_) async {},
                      ),
              ),
            ),
          ),
        ),
      );

  testWidgets('a password question blocks screenshots until it goes', (
    tester,
  ) async {
    await showCard(tester, 'Enter your password');
    expect(calls, ['secure']);

    await showCard(tester, null); // answered: card removed
    expect(calls, ['secure', 'unsecure']);
    expect(ScreenSecurity.holders, 0);
  });

  testWidgets('a password question turning into a normal one unlocks', (
    tester,
  ) async {
    await showCard(tester, 'Enter your password');
    await showCard(tester, 'Search term?');
    expect(calls, ['secure', 'unsecure']);
  });

  testWidgets('other questions never block screenshots', (tester) async {
    await showCard(tester, 'Search term?');
    await showCard(tester, 'Enter the OTP');
    await showCard(tester, null);
    expect(calls, isEmpty);
  });

  test('two holders: unlocked only when both are done', () async {
    await ScreenSecurity.acquire();
    await ScreenSecurity.acquire();
    await ScreenSecurity.release();
    expect(calls, ['secure']);
    await ScreenSecurity.release();
    expect(calls, ['secure', 'unsecure']);
  });
}
