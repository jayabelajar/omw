import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../data/models.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/watch_preview.dart';
import 'wallpaper_transfer.dart';

class FacesScreen extends ConsumerStatefulWidget {
  const FacesScreen({
    super.key,
    this.deviceId,
    this.onTransfer,
    this.onInstalled,
    this.initialIndex = 0,
  });
  final String? deviceId;
  final int initialIndex;
  final ValueChanged<Uint8List>? onInstalled;
  final ValueChanged<bool>? onTransfer;

  @override
  ConsumerState<FacesScreen> createState() => _FacesScreenState();
}

class _FacesScreenState extends ConsumerState<FacesScreen> {
  WatchFaceCategory? _selectedCategory;
  String? _previewFaceId;

  late final photos = [
    for (final name in wallpaperAssets)
      WallpaperPhoto(name, asset: 'assets/anime/$name.png'),
  ];
  WallpaperPhoto? galleryPhoto;
  late int selected = widget.initialIndex;
  int group = 0;
  bool sending = false;
  String? transferMessage;
  double aspect = 1;
  WallpaperPhoto get chosen => selected < 0 ? galleryPhoto! : photos[selected];

  Future<void> choosePhoto() async {
    try {
      final photo = await WallpaperPhoto.pick();
      if (photo != null && mounted) {
        setState(() {
          galleryPhoto = photo;
          selected = -1;
          group = 2;
          transferMessage = null;
        });
      }
    } on PlatformException catch (e) {
      if (mounted) setState(() => transferMessage = e.message);
    }
  }

  Future<void> applyWallpaper() async {
    if (sending) return;
    setState(() {
      sending = true;
      transferMessage = 'Membaca slot wallpaper dari jam...';
    });
    widget.onTransfer?.call(true);
    try {
      final options = await WallpaperTransfer.options();
      if (!mounted) return;
      final slots = List<int>.from(options['slots'] as List);
      setState(
        () => aspect = (options['width'] as num) / (options['height'] as num),
      );
      final slot = await showCupertinoModalPopup<int>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          title: const Text('Pasang wallpaper'),
          message: Text(
            '${options['width']} ? ${options['height']} px. Wallpaper di slot yang dipilih akan diganti.',
          ),
          actions: [
            for (final n in slots)
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(ctx, n),
                child: Text('Pasang di slot ${n + 1}'),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
        ),
      );
      if (slot == null) {
        if (mounted) setState(() => transferMessage = null);
        return;
      }
      await WallpaperTransfer.send(chosen, slot, (progress) {
        if (mounted && sending) setState(() => transferMessage = progress);
      });
      if (mounted) {
        widget.onInstalled?.call(await chosen.read());
        if (!mounted) return;
        setState(() => transferMessage = 'Wallpaper berhasil dikirim ke jam.');
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => transferMessage = e is PlatformException
              ? e.message ?? 'Transfer gagal.'
              : 'Transfer gagal: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => sending = false);
        widget.onTransfer?.call(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(watchControllerProvider);
    final notifier = ref.read(watchControllerProvider.notifier);

    final previewFace = watch.faces.firstWhere(
      (f) => f.id == (_previewFaceId ?? watch.activeFaceId),
      orElse: () => watch.activeFace,
    );

    final filteredFaces = _selectedCategory == null
        ? watch.faces
        : watch.faces.where((f) => f.category == _selectedCategory).toList();

    final live = widget.deviceId != null;
    final images = [
      if (group != 2) ...photos,
      if (group != 1 && galleryPhoto != null) galleryPhoto!,
    ];
    return PopScope(
      canPop: !sending,
      child: CupertinoPageScaffold(
        backgroundColor: AppColors.bg,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            const CupertinoSliverNavigationBar(
              largeTitle: Text('Watch Faces'),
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
                  AppCard(
                    child: Column(
                      children: [
                        if (live)
                          chosen.image(156, aspect: aspect)
                        else
                          WatchPreview(face: previewFace, size: 156),
                        const SizedBox(height: 14),
                        Text(
                          live ? chosen.name : previewFace.name,
                          style: AppTextStyles.title(),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          live
                              ? (transferMessage ?? 'Wallpaper')
                              : '${previewFace.category.label} • ${previewFace.dialStyle.label} dial',
                          style: AppTextStyles.caption(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: PrimaryButton(
                                label: live
                                    ? (sending
                                          ? 'Mengirim...'
                                          : 'Set as Watch Face')
                                    : previewFace.id == watch.activeFaceId
                                    ? 'Active Face'
                                    : 'Set as Watch Face',
                                onPressed: live
                                    ? (sending ? null : applyWallpaper)
                                    : !watch.isConnected
                                    ? null
                                    : () async {
                                        await notifier.selectWatchFace(
                                          previewFace.id,
                                        );
                                        if (context.mounted) {
                                          AppToast.show(
                                            context,
                                            '${previewFace.name} set on Demo Watch',
                                          );
                                        }
                                      },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SecondaryButton(
                                label: live ? 'Pilih foto' : 'Customize',
                                icon: CupertinoIcons.slider_horizontal_3,
                                onPressed: live
                                    ? (sending ? null : choosePhoto)
                                    : () => context.push(
                                        '/faces/edit/${previewFace.id}',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  CupertinoSlidingSegmentedControl<int>(
                    groupValue: live
                        ? group
                        : _selectedCategory == null
                        ? 0
                        : _selectedCategory!.index + 1,
                    backgroundColor: AppColors.card,
                    thumbColor: AppColors.lime,
                    children: live
                        ? {
                            for (final e in {
                              0: 'All',
                              1: 'OMW',
                              2: 'My photo',
                            }.entries)
                              e.key: _SegmentLabel(
                                label: e.value,
                                selected: e.key == group,
                              ),
                          }
                        : {
                            0: _SegmentLabel(
                              label: 'All',
                              selected: _selectedCategory == null,
                            ),
                            for (final cat in WatchFaceCategory.values)
                              cat.index + 1: _SegmentLabel(
                                label: cat.label,
                                selected: _selectedCategory == cat,
                              ),
                          },
                    onValueChanged: (idx) {
                      if (sending) return;
                      if (live) {
                        setState(() => group = idx ?? 0);
                        return;
                      }
                      HapticFeedback.lightImpact();
                      setState(() {
                        _selectedCategory = idx == null || idx == 0
                            ? null
                            : WatchFaceCategory.values[idx - 1];
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: live ? images.length : filteredFaces.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.82,
                        ),
                    itemBuilder: (context, index) {
                      final face = live ? previewFace : filteredFaces[index];
                      final isSelected = live
                          ? images[index] == chosen
                          : face.id == previewFace.id;
                      final isActive = !live && face.id == watch.activeFaceId;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          if (sending) return;
                          if (live) {
                            setState(() {
                              selected = photos.indexOf(images[index]);
                              transferMessage = null;
                            });
                            return;
                          }
                          setState(() => _previewFaceId = face.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.lime
                                  : AppColors.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (live)
                                images[index].image(62, aspect: aspect)
                              else
                                WatchPreview(
                                  face: face,
                                  size: 62,
                                  showComplications: false,
                                ),
                              const SizedBox(height: 8),
                              Text(
                                live ? images[index].name : face.name,
                                style: AppTextStyles.caption(
                                  isActive
                                      ? AppColors.lime
                                      : AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        label,
        style: AppTextStyles.caption(
          selected ? AppColors.bg : AppColors.textPrimary,
        ).copyWith(fontWeight: FontWeight.w700),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
