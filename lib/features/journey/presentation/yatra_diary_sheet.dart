import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/visited_place.dart';
import '../application/visited_places_controller.dart';
import '../application/yatra_diary_controller.dart';
import 'visited_button.dart';

/// The user's own photo from the diary, or an icon when the file is gone
/// (for example after a backup was restored on another phone).
class DiaryPhoto extends StatelessWidget {
  const DiaryPhoto({
    super.key,
    required this.path,
    required this.size,
    this.fallbackIcon = Icons.photo_outlined,
    this.height,
  });

  final String path;
  final double size;
  final double? height;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final File f = File(path);
    final double h = height ?? size;
    final Widget missing = Container(
      width: size,
      height: h,
      color: AppColors.lightGold,
      child: Icon(fallbackIcon, color: AppColors.mutedBrown),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: f.existsSync()
          ? Image.file(
              f,
              width: size,
              height: h,
              fit: BoxFit.cover,
              cacheWidth: (size * 2.5).round(),
              errorBuilder: (_, _, _) => missing,
            )
          : missing,
    );
  }
}

/// Opens the diary page of a visited place: the user's photo and note,
/// with links to the place and to take the visit off.
Future<void> showDiarySheet(BuildContext context, VisitedPlace place) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (BuildContext context) => _DiarySheet(place: place),
    );

class _DiarySheet extends ConsumerStatefulWidget {
  const _DiarySheet({required this.place});

  final VisitedPlace place;

  @override
  ConsumerState<_DiarySheet> createState() => _DiarySheetState();
}

class _DiarySheetState extends ConsumerState<_DiarySheet> {
  late final TextEditingController _note = TextEditingController(
    text: ref.read(yatraDiaryProvider).noteOf(widget.place.id) ?? '',
  );
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool camera}) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final bool ok = await ref
        .read(yatraDiaryProvider.notifier)
        .pickPhoto(widget.place.id, camera: camera);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.yatraDiaryNoPhoto)));
    }
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await ref
        .read(yatraDiaryProvider.notifier)
        .setNote(widget.place.id, _note.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.yatraDiarySaved)));
  }

  Future<void> _removeVisit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (BuildContext d) => AlertDialog(
        title: Text(l10n.yatraRemoveVisitTitle),
        content: Text(l10n.yatraRemoveVisitBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(MaterialLocalizations.of(d).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l10n.yatraRemoveVisit),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final VisitedPlace p = widget.place;
    await ref.read(yatraDiaryProvider.notifier).forget(p.id);
    await ref
        .read(visitedPlacesProvider.notifier)
        .toggle(p.id, title: p.title, location: p.location, region: p.region);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final VisitedPlace p = widget.place;
    final String? photo = ref.watch(yatraDiaryProvider).photoOf(p.id);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.yatraDiaryTitle,
              style: AppTextStyles.overline.copyWith(color: AppColors.maroon),
            ),
            Text(p.title.resolve(locale), style: AppTextStyles.heritageH2),
            Text(
              <String>[
                l10n.visitedOn(formatVisitDate(context, p.visitedOn)),
                ?p.location?.resolve(locale),
              ].join(' · '),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (photo != null)
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) =>
                    DiaryPhoto(path: photo, size: c.maxWidth, height: 200),
              )
            else
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: AppRadius.cardBorder,
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Text(
                    l10n.yatraDiaryPhotoHint,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                TextButton.icon(
                  onPressed: _busy ? null : () => _pick(camera: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.yatraDiaryGallery),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : () => _pick(camera: true),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.yatraDiaryCamera),
                ),
                if (photo != null)
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => ref
                              .read(yatraDiaryProvider.notifier)
                              .removePhoto(p.id),
                    icon: const Icon(Icons.hide_image_outlined),
                    label: Text(l10n.yatraDiaryRemovePhoto),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _note,
              maxLines: 5,
              minLines: 3,
              maxLength: DiaryNote.maxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.yatraDiaryNote,
                hintText: l10n.yatraDiaryNoteHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(onPressed: _save, child: Text(l10n.yatraDiarySave)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                TextButton.icon(
                  onPressed: () {
                    final GoRouter router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    router.push(AppRoutes.cultureItem(p.id));
                  },
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(l10n.yatraDiaryOpenPlace),
                ),
                TextButton(
                  onPressed: _removeVisit,
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: Text(l10n.yatraRemoveVisit),
                ),
              ],
            ),
            Text(
              l10n.yatraDiaryPrivacy,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
