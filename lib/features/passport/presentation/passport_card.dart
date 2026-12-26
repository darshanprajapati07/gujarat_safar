import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/passport_provider.dart';
import '../domain/passport.dart';
import 'passport_holder.dart';

/// A collection's name in the app language.
String collectionName(
  AppLocalizations l10n,
  PassportCollection c,
  Locale locale,
) => switch (c.kind) {
  CollectionKind.unesco => l10n.colUnesco,
  CollectionKind.stepwells => l10n.colStepwells,
  CollectionKind.forts => l10n.colForts,
  CollectionKind.temples => l10n.colTemples,
  CollectionKind.wildlife => l10n.colWildlife,
  CollectionKind.beaches => l10n.colBeaches,
  CollectionKind.route => c.title?.resolve(locale) ?? l10n.colRoute,
};

IconData collectionIcon(CollectionKind k) => switch (k) {
  CollectionKind.unesco => Icons.account_balance_rounded,
  CollectionKind.stepwells => Icons.stairs_rounded,
  CollectionKind.forts => Icons.fort_rounded,
  CollectionKind.temples => Icons.temple_hindu_rounded,
  CollectionKind.wildlife => Icons.pets_rounded,
  CollectionKind.beaches => Icons.beach_access_rounded,
  CollectionKind.route => Icons.route_rounded,
};

/// Shows the passport card (or, with [achievement], a certificate for a
/// completed collection or region) with a button to share it as a picture.
Future<void> showPassportCard(BuildContext context, {String? achievement}) =>
    showDialog<void>(
      context: context,
      builder: (BuildContext _) => _CardDialog(achievement: achievement),
    );

class _CardDialog extends ConsumerStatefulWidget {
  const _CardDialog({this.achievement});

  final String? achievement;

  @override
  ConsumerState<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends ConsumerState<_CardDialog> {
  final GlobalKey _card = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final RenderRepaintBoundary? box =
          _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (box == null) return;
      final ui.Image image = await box.toImage(pixelRatio: 3);
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (png == null) return;
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/gujarat-passport.png');
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
      final Passport p = ref.read(passportProvider);
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path, mimeType: 'image/png')],
          text: widget.achievement == null
              ? l10n.passportShareCard(p.stampCount, p.regions.length)
              : l10n.passportShareDone(widget.achievement!),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      backgroundColor: AppColors.warmWhite,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            RepaintBoundary(
              key: _card,
              child: PassportShareCard(achievement: widget.achievement),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.stampOk),
                  ),
                ),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _sharing ? null : _share,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                    ),
                    icon: const Icon(Icons.share_outlined),
                    label: Text(l10n.share),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The picture that gets shared: the holder, stamps, regions and finished
/// collections, on maroon cloth with a gold border.
class PassportShareCard extends ConsumerWidget {
  const PassportShareCard({super.key, this.achievement});

  final String? achievement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Passport p = ref.watch(passportProvider);
    final String name = passportHolderName(context, ref);
    final List<CollectionProgress> done = p.completed;
    TextStyle light(double size, {FontWeight? w}) => AppTextStyles.body
        .copyWith(color: AppColors.cream, fontSize: size, fontWeight: w);
    return Container(
      width: 320,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold, width: 1.4),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: <Widget>[
            Text(
              l10n.passportBrand,
              textAlign: TextAlign.center,
              style: AppTextStyles.overline.copyWith(
                color: AppColors.gold,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (achievement != null) ...<Widget>[
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.gold,
                size: 56,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.passportCompleted,
                style: AppTextStyles.overline.copyWith(color: AppColors.gold),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                achievement!,
                textAlign: TextAlign.center,
                style: AppTextStyles.heritageH2.copyWith(
                  color: AppColors.cream,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ] else
              const Icon(Icons.auto_awesome, color: AppColors.gold, size: 36),
            Text(
              name,
              textAlign: TextAlign.center,
              style: achievement == null
                  ? AppTextStyles.heritageH2.copyWith(color: AppColors.cream)
                  : light(16, w: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                _Figure('${p.stampCount}', l10n.passportFigStamps),
                _Figure('${p.checkedInCount}', l10n.passportFigGold),
                _Figure(
                  '${p.regions.length}/${Region.values.length}',
                  l10n.passportFigRegions,
                ),
                _Figure('${done.length}', l10n.passportFigSets),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final Region r in Region.values)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: p.regions.containsKey(r)
                          ? AppColors.gold
                          : Colors.transparent,
                      border: Border.all(color: AppColors.gold),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      r.label(l10n),
                      style: AppTextStyles.caption.copyWith(
                        color: p.regions.containsKey(r)
                            ? AppColors.deepBrown
                            : AppColors.lightGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (achievement == null && done.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              for (final CollectionProgress c in done.take(4))
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          collectionName(l10n, c.collection, locale),
                          style: light(13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: <Widget>[
        Text(
          value,
          style: AppTextStyles.heritageH3.copyWith(color: AppColors.gold),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(color: AppColors.lightGold),
        ),
      ],
    ),
  );
}
