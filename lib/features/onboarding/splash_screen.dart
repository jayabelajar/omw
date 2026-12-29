import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/watch_preview.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted ||
          GoRouterState.of(context).uri.queryParameters.containsKey('menu')) {
        return;
      }
      try {
        final saved = await const MethodChannel('omw/watch')
            .invokeMethod<String>('saved');
        if (saved != null &&
            mounted &&
            ModalRoute.of(context)?.isCurrent == true) {
          context.go(
            '/watch',
            extra: {'id': saved, 'name': 'OLIKE META S1 LITE'},
          );
        }
      } on PlatformException {
        // Discovery remains available from the start screen.
      } on MissingPluginException {
        // Android provides the watch connector.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(watchControllerProvider);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.pillRadius,
                        ),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.lime,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'OMW',
                            style: AppTextStyles.caption(AppColors.textPrimary)
                                .copyWith(letterSpacing: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    WatchPreview(face: watch.activeFace, size: 176),
                    const SizedBox(height: 32),
                    Text(
                      'OhMyWatch',
                      style: AppTextStyles.hero(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Hubungkan META S1 Lite untuk mengatur alarm, mencari jam, dan membaca aktivitas.',
                      style: AppTextStyles.body(AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    PrimaryButton(
                      label: 'Get Started',
                      icon: CupertinoIcons.arrow_right,
                      onPressed: () => context.go('/pairing'),
                    ),
                    CupertinoButton(
                      onPressed: () => context.push('/watch-sync'),
                      child: const Text('Riwayat Health Connect'),
                    ),
                    CupertinoButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('Explore demo'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
