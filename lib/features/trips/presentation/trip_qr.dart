import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../application/trips_controller.dart';
import '../domain/trip_code.dart';

/// Shows [trip] as a QR code that another phone with the app can scan.
Future<void> showTripQr(BuildContext context, Trip trip) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String? code = TripCode.encode(trip);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.qrShowTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (code == null)
              Text(l10n.qrTooBig, textAlign: TextAlign.center)
            else ...<Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.cardBorder,
                  border: Border.all(color: AppColors.gold, width: 3),
                ),
                child: Semantics(
                  label: l10n.qrShowTitle,
                  image: true,
                  child: QrImageView(
                    data: code,
                    size: 260,
                    errorCorrectionLevel: QrErrorCorrectLevel.L,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.darkMaroon,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.darkMaroon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                trip.title,
                style: AppTextStyles.title.copyWith(color: AppColors.deepBrown),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.qrShowHelp,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The camera, waiting for a Gujarat Safar trip code. A code found is
/// shown first and saved as a new trip only when the user says so.
class TripScanScreen extends ConsumerStatefulWidget {
  const TripScanScreen({super.key});

  @override
  ConsumerState<TripScanScreen> createState() => _TripScanScreenState();
}

class _TripScanScreenState extends ConsumerState<TripScanScreen> {
  final MobileScannerController _camera = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );
  bool _busy = false;
  String? _lastBad;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  Future<void> _found(BarcodeCapture capture) async {
    if (_busy) return;
    for (final Barcode b in capture.barcodes) {
      final String? raw = b.rawValue;
      if (raw == null) continue;
      final plan = TripCode.decode(raw);
      if (plan == null) {
        if (_lastBad != raw && mounted) {
          _lastBad = raw;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context).qrNotATrip)),
            );
        }
        continue;
      }
      _busy = true;
      await _camera.stop();
      if (!mounted) return;
      await _confirm(plan);
      return;
    }
  }

  Future<void> _confirm(
    ({String title, DateTime? start, List<List<TripStop>> days}) plan,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int stops = plan.days.fold<int>(
      0,
      (int n, List<TripStop> d) => n + d.length,
    );
    final String title = plan.title.isEmpty ? l10n.tripDefaultName : plan.title;
    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.qrFoundSummary(plan.days.length, stops)),
              const SizedBox(height: AppSpacing.xs),
              for (int d = 0; d < plan.days.length && d < 6; d++)
                Text(
                  '${l10n.tripDay(d + 1)}: ${plan.days[d].map((TripStop s) => s.title.resolve(locale)).join(', ')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.qrSave),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (save != true) {
      _busy = false;
      await _camera.start();
      return;
    }
    final String? id = await ref
        .read(tripsProvider.notifier)
        .createWithDays(title, plan.days, startDate: plan.start);
    if (!mounted) return;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      context.pop();
      return;
    }
    context.pushReplacement(AppRoutes.tripItem(id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l10n.qrScanTitle),
        backgroundColor: AppColors.darkMaroon,
        foregroundColor: AppColors.cream,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          MobileScanner(
            controller: _camera,
            onDetect: _found,
            errorBuilder: (BuildContext context, MobileScannerException e) =>
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      l10n.qrCameraFailed,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                  ),
                ),
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: AppRadius.cardBorder,
                border: Border.all(color: AppColors.gold, width: 3),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.x4l,
            child: Text(
              l10n.qrScanHelp,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.cream,
                shadows: const <Shadow>[Shadow(blurRadius: 6)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
