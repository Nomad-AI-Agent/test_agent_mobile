import 'package:flutter_riverpod/flutter_riverpod.dart';

final recentUrlsProvider = Provider<List<String>>((ref) {
  return const [
    "https://chatgpt.com/",
    "https://attendo-front-production.up.railway.app/",
  ];
});
