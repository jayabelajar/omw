import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omw/features/device/direct_watch_screen.dart';

void main() {
  testWidgets(
    'saved watch reads battery and daily totals on the device channel',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      const address = '02:00:00:00:00:01';
      const channel = MethodChannel('omw/watch');
      final calls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'saved' => address,
          'state' => 'DISCONNECTED',
          'connect' => true,
          'battery' => 51,
          'activity' => {'steps': 320, 'meters': 150, 'kcal': 7.5},
          _ => throw UnsupportedError(call.method),
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        const CupertinoApp(home: DirectWatchScreen(address: address)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sambungkan kembali'));
      await tester.pumpAndSettle();
      expect(find.text('51%'), findsOneWidget);
      await tester.tap(find.text('Sinkronkan aktivitas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('320 langkah'), findsOneWidget);
      expect(calls, containsAllInOrder(['connect', 'battery', 'activity']));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
