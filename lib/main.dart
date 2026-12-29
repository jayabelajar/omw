import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/mock_watch_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const OhMyWatchApp(),
    ),
  );
}

class OhMyWatchApp extends StatelessWidget {
  const OhMyWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = buildAppRouter();
    return CupertinoApp.router(
      debugShowCheckedModeBanner: false,
      title: 'OhMyWatch',
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}
