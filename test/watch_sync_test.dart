import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omw/features/health/watch_sync_screen.dart';

void main() {
  testWidgets('separates missing records and missing permissions on refresh', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    const channel = MethodChannel('omw/health');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var steps = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'read');
      return {
        'granted': ['steps', 'sleep'],
        'steps': steps,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const CupertinoApp(home: WatchSyncScreen()));
    await tester.pumpAndSettle();
    expect(find.text('0 langkah'), findsOneWidget);
    expect(find.text('Belum ada data'), findsOneWidget);
    expect(find.text('Izin belum diberikan'), findsOneWidget);

    steps = 42;
    await tester.tap(find.text('Perbarui ringkasan'));
    await tester.pumpAndSettle();
    expect(find.text('42 langkah'), findsOneWidget);
  });
}
