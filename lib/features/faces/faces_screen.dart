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

class FacesScreen extends ConsumerStatefulWidget {
  const FacesScreen({super.key});

  @override
  ConsumerState<FacesScreen> createState() => _FacesScreenState();
}

class _FacesScreenState extends ConsumerState<FacesScreen> {
  WatchFaceCategory? _selectedCategory;
  String? _previewFaceId;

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

    return CupertinoPageScaffold(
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
                      WatchPreview(face: previewFace, size: 156),
                      const SizedBox(height: 14),
                      Text(previewFace.name, style: AppTextStyles.title()),
                      const SizedBox(height: 4),
                      Text(
                        '${previewFace.category.label} • ${previewFace.dialStyle.label} dial',
                        style: AppTextStyles.caption(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: previewFace.id == watch.activeFaceId
                                  ? 'Active Face'
                                  : 'Set as Watch Face',
                              onPressed: !watch.isConnected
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
                              label: 'Customize',
                              icon: CupertinoIcons.slider_horizontal_3,
                              onPressed: () =>
                                  context.push('/faces/edit/${previewFace.id}'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                CupertinoSlidingSegmentedControl<int>(
                  groupValue: _selectedCategory == null
                      ? 0
                      : _selectedCategory!.index + 1,
                  backgroundColor: AppColors.card,
                  thumbColor: AppColors.lime,
                  children: {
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
                  itemCount: filteredFaces.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.82,
                  ),
                  itemBuilder: (context, index) {
                    final face = filteredFaces[index];
                    final isSelected = face.id == previewFace.id;
                    final isActive = face.id == watch.activeFaceId;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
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
                            WatchPreview(
                              face: face,
                              size: 62,
                              showComplications: false,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              face.name,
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
