import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../application/onboarding_controller.dart';
import '../onboarding_constants.dart';
import 'onboarding_indicator.dart';
import 'onboarding_page.dart';
import 'onboarding_page_data.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == OnboardingConstants.pageCount - 1;

  Future<void> _next() => _controller.nextPage(
    duration: AppMotion.resolve(context, AppMotion.page),
    curve: AppMotion.curve,
  );

  Future<void> _previous() => _controller.previousPage(
    duration: AppMotion.resolve(context, AppMotion.page),
    curve: AppMotion.curve,
  );

  Future<void> _finish() async {
    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (!mounted) return;
    // TEMPORARY destination: becomes Home in Phase 4.
    context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<OnboardingPageData> pages = <OnboardingPageData>[
      OnboardingPageData(
        icon: Icons.explore_outlined,
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        icon: Icons.people_outline_rounded,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        icon: Icons.route_outlined,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];

    return PopScope(
      // Back steps to the previous page; on the first page it exits the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _previous();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: GSTextileBackground(
          showPattern: true,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xs,
                        right: AppSpacing.xs,
                        left: AppSpacing.xs,
                      ),
                      // Hidden on the last page, but keeps its space so the
                      // layout doesn't jump.
                      child: Visibility(
                        visible: !_isLast,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: TextButton(
                          onPressed: _finish,
                          child: Text(l10n.onboardingSkip),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (int i) => setState(() => _index = i),
                      children: <Widget>[
                        for (final OnboardingPageData page in pages)
                          OnboardingPage(data: page),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                      AppSpacing.screenHorizontal,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      children: <Widget>[
                        OnboardingIndicator(
                          count: OnboardingConstants.pageCount,
                          current: _index,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _isLast ? _finish : _next,
                            child: Text(
                              _isLast
                                  ? l10n.onboardingStart
                                  : l10n.onboardingNext,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
