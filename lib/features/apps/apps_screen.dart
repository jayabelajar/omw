import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../data/models.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/indicators.dart';

class AppsScreen extends ConsumerStatefulWidget {
  const AppsScreen({super.key, this.deviceActions});
  final Map<String, VoidCallback>? deviceActions;

  @override
  ConsumerState<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends ConsumerState<AppsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(watchControllerProvider);
    final notifier = ref.read(watchControllerProvider.notifier);

    final installed = watch.installedApps
        .where((a) => a.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final available = watch.availableApps
        .where((a) => a.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Watch Apps'),
            border: null,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              8,
              AppSpacing.screenPadding,
              110,
            ),
            sliver: SliverList.list(
              children: [
                if (widget.deviceActions != null) ...[
                  CupertinoSearchTextField(
                    placeholder: 'Search watch apps',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 16),
                  Text('On Your Watch', style: AppTextStyles.cardTitle()),
                  const SizedBox(height: 8),
                  for (final item in widget.deviceActions!.entries.where(
                    (item) =>
                        item.key.toLowerCase().contains(_query.toLowerCase()),
                  ))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        title: item.key,
                        showArrow: true,
                        onTap: item.value,
                        child: const SizedBox.shrink(),
                      ),
                    ),
                ] else ...[
                  AppCard(
                    icon: CupertinoIcons.square_grid_2x2_fill,
                    title: '${watch.installedApps.length} Apps Installed',
                    subtitle:
                        '${watch.storage.usedGb.toStringAsFixed(1)} of ${watch.storage.totalGb.toStringAsFixed(0)} GB used',
                    child: SegmentedStorageBar(storage: watch.storage),
                  ),
                  const SizedBox(height: 12),
                  CupertinoSearchTextField(
                    placeholder: 'Search watch apps',
                    backgroundColor: AppColors.card,
                    style: AppTextStyles.body(),
                    placeholderStyle: AppTextStyles.body(
                      AppColors.textSecondary,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 16),
                  Text('On Your Watch', style: AppTextStyles.cardTitle()),
                  const SizedBox(height: 8),
                  if (installed.isEmpty)
                    EmptyState(
                      icon: CupertinoIcons.square_stack_3d_up_slash,
                      title: 'No Watch Apps',
                      message: _query.isNotEmpty
                          ? 'No installed apps match "$_query".'
                          : 'Install apps below to customize your Demo Watch.',
                    )
                  else
                    for (final app in installed) ...[
                      _InstalledAppRow(
                        app: app,
                        enabledControls: watch.isConnected,
                        onToggle: (v) {
                          HapticFeedback.lightImpact();
                          notifier.toggleApp(app.id, v);
                        },
                        onUninstall: () async {
                          final ok = await showConfirmSheet(
                            context,
                            title: 'Uninstall ${app.name}?',
                            message:
                                'Removes ${app.name} (${app.sizeMb} MB) from Demo Watch.',
                            confirmLabel: 'Uninstall',
                            isDestructive: true,
                          );
                          if (ok) {
                            await notifier.uninstallApp(app.id);
                            if (context.mounted) {
                              AppToast.show(context, '${app.name} uninstalled');
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  const SizedBox(height: 16),
                  Text(
                    'Available to Install',
                    style: AppTextStyles.cardTitle(),
                  ),
                  const SizedBox(height: 8),
                  if (available.isEmpty)
                    const EmptyState(
                      icon: CupertinoIcons.checkmark_seal_fill,
                      title: 'All Caught Up',
                      message: 'No additional apps match your search.',
                    )
                  else
                    for (final app in available) ...[
                      _AvailableAppRow(
                        app: app,
                        enabledControls: watch.isConnected,
                        onInstall: () => notifier.installApp(app.id),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstalledAppRow extends StatelessWidget {
  const _InstalledAppRow({
    required this.app,
    required this.enabledControls,
    required this.onToggle,
    required this.onUninstall,
  });

  final WatchAppItem app;
  final bool enabledControls;
  final ValueChanged<bool> onToggle;
  final Future<void> Function() onUninstall;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('installed_${app.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onUninstall();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.pink.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(CupertinoIcons.trash_fill, color: AppColors.pink),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.cardTop, AppColors.card],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.bg,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(app.icon, size: 20, color: AppColors.lime),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.name, style: AppTextStyles.body()),
                  Text(
                    '${app.sizeMb} MB • Swipe to uninstall',
                    style: AppTextStyles.caption(),
                  ),
                ],
              ),
            ),
            CupertinoSwitch(
              value: app.enabled,
              activeTrackColor: AppColors.lime,
              onChanged: enabledControls ? onToggle : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailableAppRow extends StatelessWidget {
  const _AvailableAppRow({
    required this.app,
    required this.enabledControls,
    required this.onInstall,
  });

  final WatchAppItem app;
  final bool enabledControls;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final progress = app.installingProgress;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cardTop, AppColors.card],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bg,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(app.icon, size: 20, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.name, style: AppTextStyles.body()),
                Text('${app.sizeMb} MB', style: AppTextStyles.caption()),
              ],
            ),
          ),
          if (progress != null)
            SizedBox(
              width: 84,
              child: MiniStatBar(
                label: '${(progress * 100).round()}%',
                progress: progress,
                color: AppColors.lime,
              ),
            )
          else
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
              minimumSize: const Size(44, 36),
              onPressed: enabledControls
                  ? () {
                      HapticFeedback.lightImpact();
                      onInstall();
                    }
                  : null,
              child: Text(
                'Install',
                style: AppTextStyles.caption(AppColors.bg)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
