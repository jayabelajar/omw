import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omw/features/onboarding/pairing_screen.dart';

void main() {
  testWidgets('scans on entry and selects a discovered watch by name', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('omw/watch');
    const id = '02:00:00:00:00:01';
    messenger.setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'saved' => null,
        'bluetoothAccess' => true,
        'scan' => [
          {'id': id, 'name': 'META S1 Lite', 'rssi': -45},
          {'id': id, 'name': 'META S1 Lite', 'rssi': -39},
        ],
        _ => throw UnsupportedError(call.method),
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, state) => const PairingScreen()),
        GoRoute(
          path: '/watch',
          builder: (_, state) {
            expect(state.extra, {'id': id, 'name': 'META S1 Lite'});
            return const Text('Dashboard');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(CupertinoApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text(id), findsNothing);
    expect(find.byType(CupertinoTextField), findsNothing);
    expect(find.text('META S1 Lite'), findsOneWidget);
    await tester.tap(find.text('META S1 Lite'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
