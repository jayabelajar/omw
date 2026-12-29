import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omw/data/mock_watch_service.dart';
import 'package:omw/features/faces/faces_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'original Faces gallery sends the chosen image only after slot selection',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final calls = <String>[];
      const channel = MethodChannel('omw/watch');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'wallpaperOptions') {
          return {
            'width': 240,
            'height': 296,
            'slots': [0],
          };
        }
        if (call.method == 'wallpaperInstall') {
          final args = call.arguments as Map;
          expect(args['slot'], 0);
          expect(args['image'], isA<Uint8List>());
          expect((args['image'] as Uint8List).length, greaterThan(100));
          return true;
        }
        return 'Transfer wallpaper';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const CupertinoApp(home: FacesScreen(deviceId: 'watch')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set as Watch Face'));
      await tester.pumpAndSettle();
      expect(calls, ['wallpaperOptions']);
      await tester.tap(find.text('Pasang di slot 1'));
      await tester.pumpAndSettle();
      expect(calls, contains('wallpaperInstall'));
      expect(find.text('Wallpaper berhasil dikirim ke jam.'), findsOneWidget);
    },
  );
}
