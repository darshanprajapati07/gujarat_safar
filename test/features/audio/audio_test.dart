import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/media_url.dart';
import 'package:gujarat_safar/features/audio/application/audio_controller.dart';
import 'package:gujarat_safar/features/audio/domain/audio_track.dart';
import 'package:gujarat_safar/features/audio/presentation/audio_tracks.dart';
import 'package:gujarat_safar/features/audio/presentation/listen_widgets.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';

/// Records what it is asked to do; the test sends progress itself.
class _FakeEngine implements AudioEngine {
  bool voice = true;
  final List<String> calls = <String>[];
  AudioTrack? started;
  void Function(AudioEngineEvent)? emit;

  @override
  Future<bool> hasVoice(String languageTag) async => voice;
  @override
  Future<void> start(
    AudioTrack track, {
    required double speed,
    required void Function(AudioEngineEvent) onEvent,
  }) async {
    started = track;
    emit = onEvent;
    calls.add('start ${track.key} $speed');
  }

  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> resume() async => calls.add('resume');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> setSpeed(double speed) async => calls.add('speed $speed');
  @override
  Future<void> seek(Duration to) async => calls.add('seek ${to.inSeconds}');
}

// Test data only.
const AudioTrack _read = AudioTrack.readAloud(
  key: 'culture:a',
  title: 'ટેસ્ટ',
  route: '/culture/a',
  text: 'એક. બે.',
  languageTag: 'gu-IN',
);

void main() {
  test('speech is split at sentence ends, nothing lost', () {
    final String text = List<String>.generate(
      40,
      (int i) => 'વાક્ય $i છે.',
    ).join(' ');
    final List<String> parts = speechChunks(text, max: 100);
    expect(parts.length, greaterThan(1));
    for (final String p in parts) {
      expect(p.length, lessThanOrEqualTo(100));
      expect(p.endsWith('.'), isTrue, reason: p);
    }
    expect(parts.join(' '), text);
  });

  test('audio links: files and Storage only', () {
    expect(MediaUrl.audio('https://example.org/a.mp3'), isNotNull);
    expect(MediaUrl.audio('https://example.org/a.M4A'), isNotNull);
    expect(
      MediaUrl.audio(
        'https://firebasestorage.googleapis.com/v0/b/x/o/a?alt=media',
      ),
      isNotNull,
    );
    expect(MediaUrl.audio('https://example.org/podcast/episode/'), isNull);
    expect(MediaUrl.audio('http://example.org/a.mp3'), isNull);
    expect(MediaUrl.image('https://example.org/a.mp3'), isNull);
  });

  test('mapper keeps a real audio file and drops a web page', () {
    CultureItem? c(String url) => ContentMappers.culture('a', <String, Object?>{
      'title': <String, Object?>{'gu': 'ટ'},
      'audioUrl': url,
      'narrator': <String, Object?>{'gu': 'વાચક'},
    });
    expect(c('https://example.org/a.mp3')!.audioUrl, isNotNull);
    expect(c('https://example.org/a.mp3')!.narrator!.gu, 'વાચક');
    expect(c('https://example.org/page.html')!.audioUrl, isNull);
  });

  group('AudioController', () {
    late _FakeEngine engine;
    late ProviderContainer c;
    setUp(() {
      engine = _FakeEngine();
      c = ProviderContainer(
        overrides: [audioEngineProvider.overrideWithValue(engine)],
      );
    });
    tearDown(() => c.dispose());

    test('plays, pauses, resumes, changes speed, stops', () async {
      final AudioController p = c.read(audioProvider.notifier);
      await p.toggle(_read);
      expect(engine.calls.last, 'start culture:a 1.0');
      engine.emit!(const AudioEngineEvent(playing: true, progress: 0.25));
      expect(c.read(audioProvider).phase, AudioPhase.playing);
      expect(c.read(audioProvider).progress, 0.25);

      await p.toggle(_read);
      expect(c.read(audioProvider).phase, AudioPhase.paused);
      await p.toggle(_read);
      expect(engine.calls.sublist(engine.calls.length - 2), <String>[
        'pause',
        'resume',
      ]);

      await p.nextSpeed();
      expect(c.read(audioProvider).speed, 1.25);
      expect(engine.calls.last, 'speed 1.25');

      await p.close();
      expect(c.read(audioProvider).track, isNull);
      expect(c.read(audioProvider).speed, 1.25); // speed is remembered
    });

    test('no voice for the language: says so, starts nothing', () async {
      engine.voice = false;
      await c.read(audioProvider.notifier).play(_read);
      expect(c.read(audioProvider).phase, AudioPhase.error);
      expect(c.read(audioProvider).problem, AudioProblem.noVoice);
      expect(engine.started, isNull);
    });

    test('events from a replaced track are ignored', () async {
      final AudioController p = c.read(audioProvider.notifier);
      await p.play(_read);
      final void Function(AudioEngineEvent) old = engine.emit!;
      await p.play(
        const AudioTrack.narration(
          key: 'story:b',
          title: 'બી',
          route: '/story/b',
          url: 'https://example.org/b.mp3',
        ),
      );
      old(const AudioEngineEvent(ended: true));
      expect(c.read(audioProvider).phase, AudioPhase.loading);
      expect(c.read(audioProvider).track!.key, 'story:b');
    });
  });

  testWidgets('tracks: narration first, else page text in one language', (
    tester,
  ) async {
    late BuildContext gu;
    late BuildContext en;
    Widget app(Locale l, void Function(BuildContext) grab) => MaterialApp(
      locale: l,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (BuildContext c) {
          grab(c);
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(
      app(const Locale('gu'), (BuildContext c) => gu = c),
    );
    const CultureItem item = CultureItem(
      id: 'a',
      title: LocalizedText(gu: 'શીર્ષક', en: 'Title'),
      about: LocalizedText(gu: 'વિશે લખાણ', en: 'About text'),
    );
    final AudioTrack t = cultureTrack(gu, item)!;
    expect(t.isReadAloud, isTrue);
    expect(t.languageTag, 'gu-IN');
    expect(t.text, contains('શીર્ષક'));
    expect(t.text, contains('વિશે લખાણ'));
    expect(t.text, isNot(contains('About')));

    await tester.pumpWidget(
      app(const Locale('en'), (BuildContext c) => en = c),
    );
    final AudioTrack te = cultureTrack(en, item)!;
    expect(te.languageTag, 'en-IN');
    expect(te.text, contains('About text'));

    const CultureItem recorded = CultureItem(
      id: 'r',
      title: LocalizedText(gu: 'ર'),
      audioUrl: 'https://example.org/r.mp3',
    );
    expect(cultureTrack(en, recorded)!.isReadAloud, isFalse);
    expect(
      cultureTrack(
        en,
        const CultureItem(
          id: 'e',
          title: LocalizedText(gu: 'ખાલી'),
        ),
      ),
      isNull,
    );
  });

  testWidgets('listen card plays; mini player shows and stops it', (
    tester,
  ) async {
    final _FakeEngine engine = _FakeEngine();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [audioEngineProvider.overrideWithValue(engine)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: ListenCard(track: _read),
            bottomNavigationBar: MiniPlayer(),
          ),
        ),
      ),
    );
    expect(find.text('સાંભળો'), findsOneWidget);
    expect(find.text('તમારા ફોનના અવાજમાં વાંચન'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing); // no mini player

    await tester.tap(find.byTooltip('ચલાવો'));
    await tester.pump();
    engine.emit!(const AudioEngineEvent(playing: true, progress: 0.5));
    await tester.pump();
    expect(engine.started!.text, 'એક. બે.');
    expect(find.byTooltip('થોભાવો'), findsNWidgets(2)); // card + mini player
    expect(find.text('ઝડપ 1×'), findsOneWidget);

    await tester.tap(find.byTooltip('સાંભળવાનું બંધ કરો'));
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(engine.calls.last, 'stop');
  });
}
