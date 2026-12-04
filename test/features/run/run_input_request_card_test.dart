import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/design/theme/app_theme.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_input_request_card.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';

import '../../helpers/l10n.dart';

Future<List<String>> pumpCard(
  WidgetTester tester,
  RunInputRequestModel request,
) async {
  final sent = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: testLocalizationsDelegates,
          home: Scaffold(
            body: RunInputRequestCard(
              runId: 'r1',
              request: request,
              onSubmit: (v) async => sent.add(v),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return sent;
}

void main() {
  testWidgets('type an answer and send it', (tester) async {
    final sent = await pumpCard(
      tester,
      const RunInputRequestModel(prompt: 'Search term?'),
    );
    expect(find.text('Search term?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  shoes ');
    await tester.pump();
    await tester.tap(find.text('Send'));
    expect(sent, ['shoes']);

    await tester.tap(find.text('Skip'));
    expect(sent, ['shoes', '']);
  });

  testWidgets('a password is hidden', (tester) async {
    await pumpCard(tester, const RunInputRequestModel(prompt: 'Password?'));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);
  });
}
