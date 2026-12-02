import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/app/app.dart';
import 'package:test_agent_mobile/app/app_overrides.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: appOverrides(sharedPreferences: sharedPreferences),
      child: const NomadApp(),
    ),
  );
}
