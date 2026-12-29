import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../data/models.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/watch_preview.dart';

class FaceEditorScreen extends ConsumerStatefulWidget {
  const FaceEditorScreen({super.key, required this.faceId});

  final String faceId;

  @override
  ConsumerState<FaceEditorScreen> createState() => _FaceEditorScreenState();
}

class _FaceEditorScreenState extends ConsumerState<FaceEditorScreen> {
  late WatchFaceConfig _original;
  late WatchFaceConfig _draft;
  bool _initialized = false;
  bool _bypassLeaveGuard = false;

  static const _swatches = [
    AppColors.lime,
    AppColors.green,
    AppColors.blue,
    AppColors.coral,
    AppColors.pink,
    AppColors.yellow,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final faces = ref.read(watchControllerProvider).faces;
      _original = faces.firstWhere(
        (f) => f.id == widget.faceId,
        orElse: () => faces.first,
      );
      _draft = _original;
      _initialized = true;
    }
  }

  bool get _hasUnsavedChanges => _draft != _original;

  Future<void> _handleBack() async {
    if (!_hasUnsavedChanges) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final discard = await showConfirmSheet(
      context,
      title: 'Unsaved Changes',
      message: 'You have unsaved watch face edits. Discard them?',
      confirmLabel: 'Discard Changes',
      isDestructive: true,
    );
    if (discard && mounted) {
      setState(() => _bypassLeaveGuard = true);
      Navigator.of(context).pop();
    }
  }

  void _pickComplication(String slotName, WatchComplication current, ValueChanged<WatchComplication> onSelect) {
    HapticFeedback.lightImpact();
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('$slotName Complication'),
        actions: [
          for (final comp in WatchComplication.values)
            CupertinoActionSheetAction(
              onPressed: () {
                onSelect(comp);
                Navigator.of(ctx).pop();
              },
              child: Text(
                comp == current ? '${comp.label} (Selected)' : comp.label,
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _bypassLeaveGuard || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: CupertinoPageScaffold(
        backgroundColor: AppColors.bg,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(
                title: 'Edit ${_draft.name}',
                onBack: _handleBack,
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    4,
                    AppSpacing.screenPadding,
                    32,
                  ),
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: WatchPreview(face: _draft, size: 172),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppCard(
                      title: 'Accent Color',
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                          for (final color in _swatches)
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _draft = _draft.copyWith(
                                    accentColorValue: color.toARGB32(),
                                  );
                                });
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                  border: Border.all(
                                    color: _draft.accentColorValue ==
                                            color.toARGB32()
                                        ? AppColors.textPrimary
                                        : AppColors.border,
                                    width: _draft.accentColorValue ==
                                            color.toARGB32()
                                        ? 3
                                        : 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                    AppCard(
                      title: 'Dial Style',
                      child: SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<WatchDialStyle>(
                          groupValue: _draft.dialStyle,
                          backgroundColor: AppColors.bg,
                          thumbColor: AppColors.lime,
                          children: {
                            for (final style in WatchDialStyle.values)
                              style: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  style.label,
                                  style: AppTextStyles.caption(
                                    _draft.dialStyle == style
                                        ? AppColors.bg
                                        : AppColors.textPrimary,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                          },
                          onValueChanged: (v) {
                            if (v == null) return;
                            HapticFeedback.lightImpact();
                            setState(() => _draft = _draft.copyWith(dialStyle: v));
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                    AppCard(
                      title: 'Complications',
                      child: Column(
                        children: [
                          _ComplicationRow(
                            slot: 'Top Slot',
                            value: _draft.topComplication,
                            onTap: () => _pickComplication(
                              'Top',
                              _draft.topComplication,
                              (c) => setState(
                                () => _draft = _draft.copyWith(topComplication: c),
                              ),
                            ),
                          ),
                          _ComplicationRow(
                            slot: 'Right Slot',
                            value: _draft.rightComplication,
                            onTap: () => _pickComplication(
                              'Right',
                              _draft.rightComplication,
                              (c) => setState(
                                () => _draft = _draft.copyWith(rightComplication: c),
                              ),
                            ),
                          ),
                          _ComplicationRow(
                            slot: 'Bottom Slot',
                            value: _draft.bottomComplication,
                            onTap: () => _pickComplication(
                              'Bottom',
                              _draft.bottomComplication,
                              (c) => setState(
                                () => _draft = _draft.copyWith(bottomComplication: c),
                              ),
                            ),
                          ),
                          _ComplicationRow(
                            slot: 'Left Slot',
                            value: _draft.leftComplication,
                            onTap: () => _pickComplication(
                              'Left',
                              _draft.leftComplication,
                              (c) => setState(
                                () => _draft = _draft.copyWith(leftComplication: c),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            label: 'Reset',
                            onPressed: _hasUnsavedChanges
                                ? () => setState(() => _draft = _original)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Save',
                            onPressed: () async {
                              await ref
                                  .read(watchControllerProvider.notifier)
                                  .saveCustomizedFace(_draft);
                              if (!context.mounted) return;
                              setState(() {
                                _original = _draft;
                                _bypassLeaveGuard = true;
                              });
                              AppToast.show(context, 'Watch face saved');
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComplicationRow extends StatelessWidget {
  const _ComplicationRow({
    required this.slot,
    required this.value,
    required this.onTap,
  });

  final String slot;
  final WatchComplication value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 10),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(value.icon, size: 18, color: AppColors.lime),
          const SizedBox(width: 12),
          Expanded(
            child: Text(slot, style: AppTextStyles.body()),
          ),
          Text(
            value.label,
            style: AppTextStyles.body(AppColors.textSecondary),
          ),
          const SizedBox(width: 6),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
