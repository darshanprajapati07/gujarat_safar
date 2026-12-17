import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../culture/application/culture_providers.dart';
import '../../dance/presentation/dance_art.dart' show paintFlame;
import '../application/food_diary.dart';
import 'food_art.dart';
import 'food_detail_sections.dart';

/// Cook along: gather everything, then one large step at a time, with a
/// timer that keeps running from step to step.
class CookScreen extends ConsumerStatefulWidget {
  const CookScreen({super.key, required this.foodId});

  final String foodId;

  @override
  ConsumerState<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends ConsumerState<CookScreen> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    final Duration time = AppMotion.resolve(context, AppMotion.page);
    if (time == Duration.zero) {
      _pages.jumpToPage(page);
    } else {
      unawaited(
        _pages.animateToPage(page, duration: time, curve: AppMotion.curveInOut),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<CultureItem?> async = ref.watch(
      cultureItemProvider(widget.foodId),
    );
    final CultureItem? item = async.value;
    final List<LocalizedText> steps =
        item?.food?.cookSteps ?? const <LocalizedText>[];

    Widget body;
    if (item == null && async.isLoading) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else if (item == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(cultureItemProvider(widget.foodId)),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (item == null || steps.isEmpty) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.soup_kitchen_outlined,
          title: l10n.foodCookNone,
        ),
      );
    } else {
      body = _cook(item, steps);
    }
    return GSTextileBackground(
      showPattern: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            item?.title.resolve(Localizations.localeOf(context)) ??
                l10n.foodCookAlong,
          ),
        ),
        body: body,
      ),
    );
  }

  Widget _cook(CultureItem item, List<LocalizedText> steps) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int last = steps.length + 1;
    final bool done = _page == last;
    return SafeArea(
      top: false,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: _Flames(steps: steps.length, page: _page),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (int p) {
                unawaited(HapticFeedback.selectionClick());
                setState(() => _page = p);
              },
              children: <Widget>[
                _Sheet(
                  title: l10n.foodCookGather,
                  child: IngredientList(item: item, title: false),
                ),
                for (int i = 0; i < steps.length; i++)
                  _Sheet(
                    title: l10n.foodCookStep(steps.length, i + 1),
                    child: Text(
                      steps[i].resolve(locale),
                      // Read from across the kitchen.
                      style: AppTextStyles.heritageH2.copyWith(height: 1.6),
                    ),
                  ),
                _Done(item: item),
              ],
            ),
          ),
          if (!done) const _Timer(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Row(
              children: <Widget>[
                if (_page > 0) ...<Widget>[
                  OutlinedButton.icon(
                    onPressed: () => _go(_page - 1),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(l10n.foodCookBack),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                if (!done)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _go(_page + 1),
                      icon: Icon(
                        _page == steps.length
                            ? Icons.room_service_outlined
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _page == 0
                            ? l10n.foodCookStart
                            : _page == steps.length
                            ? l10n.foodCookDone
                            : l10n.foodCookNext,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One flame for every step, lit as the cook goes on.
class _Flames extends StatelessWidget {
  const _Flames({required this.steps, required this.page});

  final int steps;
  final int page;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 40,
      width: double.infinity,
      child: CustomPaint(painter: _FlamesPainter(steps, page)),
    ),
  );
}

class _FlamesPainter extends CustomPainter {
  const _FlamesPainter(this.steps, this.page);

  final int steps;
  final int page;

  @override
  void paint(Canvas canvas, Size size) {
    final double gap = math.min(46, size.width / steps);
    final double left = (size.width - gap * (steps - 1)) / 2;
    final double y = size.height - 8;
    canvas.drawLine(
      Offset(left, y + 3),
      Offset(left + gap * (steps - 1), y + 3),
      Paint()
        ..color = AppColors.border
        ..strokeWidth = 2,
    );
    for (int i = 0; i < steps; i++) {
      final Offset at = Offset(left + gap * i, y);
      canvas.drawCircle(
        at + const Offset(0, 3),
        5,
        Paint()..color = i < page ? MotifColors.mud : AppColors.border,
      );
      if (i < page) paintFlame(canvas, at, i == page - 1 ? 28 : 19);
    }
  }

  @override
  bool shouldRepaint(_FlamesPainter old) =>
      old.page != page || old.steps != steps;
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                title,
                style: AppTextStyles.title.copyWith(color: AppColors.maroon),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    ],
  );
}

class _Done extends ConsumerWidget {
  const _Done({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool cooked = ref.watch(
      foodDiaryProvider.select(
        (FoodDiary d) => d.has(FoodMark.cooked, item.id),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        ClipRRect(
          borderRadius: AppRadius.cardBorder,
          child: SizedBox(
            height: 260,
            child: GSDishScene(info: item.food!, animate: true),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            l10n.foodCookDoneTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH1,
          ),
        ),
        Text(
          l10n.foodCookDoneBody,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: FilledButton.icon(
            style: cooked
                ? FilledButton.styleFrom(
                    disabledBackgroundColor: AppColors.green,
                    disabledForegroundColor: AppColors.warmWhite,
                  )
                : null,
            onPressed: cooked
                ? null
                : () async {
                    unawaited(HapticFeedback.mediumImpact());
                    final FoodDiaryController diary = ref.read(
                      foodDiaryProvider.notifier,
                    );
                    // Whoever cooks it tastes it.
                    await diary.set(FoodMark.cooked, item.id, on: true);
                    await diary.set(FoodMark.tasted, item.id, on: true);
                  },
            icon: Icon(
              cooked ? Icons.check_rounded : Icons.soup_kitchen_outlined,
            ),
            label: Text(cooked ? l10n.foodCookMarked : l10n.foodCookMark),
          ),
        ),
      ],
    );
  }
}

/// A kitchen timer the cook sets: no recipe here states minutes that would
/// hold on every stove.
class _Timer extends StatefulWidget {
  const _Timer();

  @override
  State<_Timer> createState() => _TimerState();
}

class _TimerState extends State<_Timer> {
  int _minutes = 5;

  /// When it rings. Kept as a time, so it stays right if the phone sleeps.
  DateTime? _end;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    _end = DateTime.now().add(Duration(minutes: _minutes));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    setState(() {});
  }

  void _stop() {
    _ticker?.cancel();
    setState(() => _end = null);
  }

  void _tick() {
    if (_end!.isAfter(DateTime.now())) {
      setState(() {});
      return;
    }
    _stop();
    unawaited(HapticFeedback.vibrate());
    unawaited(SystemSound.play(SystemSoundType.alert));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          content: Text(AppLocalizations.of(context).foodTimerUp),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? end = _end;
    final Duration left = end == null
        ? Duration.zero
        : end.difference(DateTime.now());
    final int seconds = math.max(0, (left.inMilliseconds / 1000).ceil());
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: end == null ? AppColors.lightGold : const Color(0xFFFBE0C4),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.timer_outlined, color: AppColors.maroon),
          const SizedBox(width: AppSpacing.xs),
          if (end == null) ...<Widget>[
            IconButton(
              tooltip: l10n.foodTimerLess,
              onPressed: _minutes > 1 ? () => setState(() => _minutes--) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Text(
                l10n.foodTimerMinutes(_minutes),
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
            ),
            IconButton(
              tooltip: l10n.foodTimerMore,
              onPressed: _minutes < 180
                  ? () => setState(() => _minutes++)
                  : null,
              icon: const Icon(Icons.add_rounded),
            ),
            IconButton.filled(
              color: AppColors.warmWhite,
              tooltip: l10n.foodTimerStart,
              onPressed: _start,
              icon: const Icon(Icons.play_arrow_rounded),
            ),
          ] else ...<Widget>[
            Expanded(
              child: Text(
                '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                textAlign: TextAlign.center,
                style: AppTextStyles.heritageH2,
              ),
            ),
            IconButton.filled(
              color: AppColors.warmWhite,
              tooltip: l10n.foodTimerStop,
              onPressed: _stop,
              icon: const Icon(Icons.stop_rounded),
            ),
          ],
        ],
      ),
    );
  }
}
