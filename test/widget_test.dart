import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omw/data/mock_watch_service.dart';
import 'package:omw/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('OhMyWatch renders Home on 360x640 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'orbit_paired': true,
      'orbit_perms': true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const OhMyWatchApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore demo'));
    await tester.pumpAndSettle();
    expect(find.text('Demo Watch'), findsOneWidget);
    expect(find.text('Connected • 78%'), findsOneWidget);
    expect(find.text('Device Status'), findsOneWidget);

  });

  testWidgets('Splash navigates to Pairing when not paired', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const OhMyWatchApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Pair Your Watch'), findsOneWidget);
    expect(find.text('Scan for watches'), findsOneWidget);
  });
}

