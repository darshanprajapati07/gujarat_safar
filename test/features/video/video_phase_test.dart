import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/widgets/video/gs_video_section.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/core/utils/video_source.dart';
import 'package:gujarat_safar/dev/test_culture_item.dart';
import 'package:gujarat_safar/dev/test_story_item.dart';
import 'package:gujarat_safar/dev/test_video_item.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/stories/application/story_providers.dart';
import 'package:gujarat_safar/features/stories/domain/story_repository.dart';
import 'package:gujarat_safar/features/stories/presentation/story_detail_screen.dart';
import 'package:gujarat_safar/features/videos/presentation/video_detail_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/story_item.dart';
import 'package:gujarat_safar/models/video_item.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real content.
class _FakeStories implements StoryRepository {
  const _FakeStories(this.item);

  final StoryItem? item;

  @override
  Future<StoryItem?> load(String id) async => item;
}

Future<SharedPreferences> _pump(
  WidgetTester tester,
  Widget home, {
  StoryItem? story,
  bool showDrafts = false,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(showDrafts),
        storyRepositoryProvider.overrideWithValue(_FakeStories(story)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  group('VideoSource', () {
    test('accepts only https links with a host', () {
      expect(VideoSource.parse('https://example.invalid/a.mp4'), isNotNull);
      expect(VideoSource.parse('http://example.invalid/a.mp4'), isNull);
      expect(VideoSource.parse('file:///a.mp4'), isNull);
      expect(VideoSource.parse('javascript:alert(1)'), isNull);
      expect(VideoSource.parse('example.invalid/a.mp4'), isNull);
      expect(VideoSource.parse('   '), isNull);
      expect(VideoSource.parse(null), isNull);
    });

    test('formatDuration', () {
      expect(formatDuration(const Duration(seconds: 7)), '0:07');
      expect(formatDuration(const Duration(seconds: 187)), '3:07');
    });
  });

  testWidgets('video page: poster state, no playback until tapped', (
    tester,
  ) async {
    await _pump(tester, const VideoDetailView(item: testVideoItem));

    expect(find.textContaining('TEST VIDEO'), findsWidgets);
    expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('0:30'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('video page: missing source shows an honest message', (
    tester,
  ) async {
    await _pump(
      tester,
      const VideoDetailView(
        item: VideoItem(
          id: 'x',
          title: LocalizedText(gu: 'TEST ONLY'),
        ),
      ),
    );

    expect(find.text('આ વિડિઓ હજી ઉપલબ્ધ નથી'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
  });

  testWidgets('video save toggles and is remembered', (tester) async {
    final SharedPreferences prefs = await _pump(
      tester,
      const VideoDetailView(item: testVideoItem),
    );

    await tester.tap(find.byTooltip('સાચવો'));
    await tester.pumpAndSettle();

    expect(prefs.getStringList('saved_video_ids'), <String>['test-video']);
  });

  testWidgets('culture page now shows "Watch the process"', (tester) async {
    await _pump(tester, const CultureDetailView(item: testCultureItem));

    expect(find.text('પ્રક્રિયા જુઓ'), findsOneWidget);
    // The video's own play button (the Listen card has another).
    expect(
      find.descendant(
        of: find.byType(GSVideoSection),
        matching: find.byIcon(Icons.play_arrow_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('story: unverified is hidden when drafts are off', (
    tester,
  ) async {
    await _pump(
      tester,
      const StoryDetailScreen(id: 'services-story'),
      story: testStoryItem,
    );

    expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
    expect(find.textContaining('TEST STORY'), findsNothing);
  });

  testWidgets('story: previewed with a draft badge when drafts are on', (
    tester,
  ) async {
    await _pump(
      tester,
      const StoryDetailScreen(id: 'services-story'),
      story: testStoryItem,
      showDrafts: true,
    );

    expect(find.textContaining('TEST STORY'), findsWidgets);
    expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
    expect(testStoryItem.status, VerificationStatus.unverified);
  });
}
