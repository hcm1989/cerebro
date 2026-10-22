import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/formula_stock.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/formula_stock_provider.dart';
import 'package:cerebro/providers/sleep_provider.dart';
import 'package:cerebro/screens/feeding_form_screen.dart';
import 'package:cerebro/screens/sleep_form_screen.dart';
import 'package:cerebro/utils/sleep_overlap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final now = DateTime(2026, 10, 1, 12);
  final eight = DateTime(2026, 10, 1, 8);
  final nine = DateTime(2026, 10, 1, 9);
  final ten = DateTime(2026, 10, 1, 10);
  final eleven = DateTime(2026, 10, 1, 11);

  SleepSession sleep({
    String id = 'nap',
    DateTime? start,
    DateTime? end,
    bool open = false,
    String babyId = 'baby-a',
    int? quality = 3,
    String notes = 'leve',
  }) {
    return SleepSession(
      id: id,
      start: start ?? eight,
      end: open ? null : (end ?? ten),
      quality: quality,
      notes: notes,
      babyId: babyId,
    );
  }

  group('overlap math', () {
    test('half-open interval keeps the start and drops the end', () {
      final nap = sleep();
      expect(timestampInsideSleep(eight, nap, now), isTrue);
      expect(timestampInsideSleep(ten, nap, now), isFalse);
      expect(timestampInsideSleep(nine, nap, now), isTrue);
      expect(
        timestampInsideSleep(ten.subtract(const Duration(minutes: 1)), nap, now),
        isTrue,
      );
      expect(timestampStrictlyInsideSleep(eight, nap, now), isFalse);
      expect(timestampStrictlyInsideSleep(ten, nap, now), isFalse);
      expect(timestampStrictlyInsideSleep(nine, nap, now), isTrue);

      final backwards = sleep(end: eight.subtract(const Duration(hours: 1)));
      expect(timestampInsideSleep(eight, backwards, now), isFalse);
    });

    test('a 10:15 sleep of 1h 05m blocks 10:47 and not 11:20', () {
      final start = DateTime(2026, 10, 6, 10, 15);
      final end = start.add(const Duration(hours: 1, minutes: 5));
      expect(end, DateTime(2026, 10, 6, 11, 20));
      final nap = sleep(start: start, end: end);
      final clock = DateTime(2026, 10, 6, 12);
      expect(
        timestampInsideSleep(DateTime(2026, 10, 6, 10, 47), nap, clock),
        isTrue,
      );
      expect(timestampInsideSleep(start, nap, clock), isTrue);
      expect(timestampInsideSleep(end, nap, clock), isFalse);
      final during = sleep(
        id: 'later',
        start: DateTime(2026, 10, 6, 10, 47),
        end: DateTime(2026, 10, 6, 12),
      );
      expect(
        sleepRangesOverlap(
          start: during.start,
          end: during.end,
          other: nap,
          now: clock,
        ),
        isTrue,
      );
      expect(
        sleepRangesOverlap(
          start: end,
          end: end.add(const Duration(hours: 1)),
          other: nap,
          now: clock,
        ),
        isFalse,
      );
    });

    test('an open sleep ends at the passed now', () {
      final open = sleep(open: true, start: eleven);
      expect(effectiveSleepEnd(open, now), now);
      expect(timestampInsideSleep(now, open, now), isFalse);
      expect(
        timestampInsideSleep(now.subtract(const Duration(minutes: 1)), open, now),
        isTrue,
      );
      expect(
        timestampInsideSleep(now.add(const Duration(minutes: 1)), open, now),
        isFalse,
      );
    });

    test('positive overlap blocks and a shared endpoint does not', () {
      final nap = sleep();
      expect(
        sleepRangesOverlap(start: nine, end: eleven, other: nap, now: now),
        isTrue,
      );
      expect(
        sleepRangesOverlap(start: ten, end: eleven, other: nap, now: now),
        isFalse,
      );
      expect(
        sleepRangesOverlap(
          start: eight.subtract(const Duration(hours: 1)),
          end: nine,
          other: nap,
          now: now,
        ),
        isTrue,
      );
      expect(
        sleepRangesOverlap(start: nine, end: nine, other: nap, now: now),
        isTrue,
      );
      expect(
        sleepRangesOverlap(start: ten, end: ten, other: nap, now: now),
        isFalse,
      );
    });

    test('other babies are ignored and a row is not blocked by itself', () {
      final mine = sleep();
      final twin = sleep(id: 'twin', babyId: 'baby-b');
      expect(sleepsOfBaby([mine, twin], 'baby-a').map((s) => s.id), ['nap']);
      expect(
        sleepIntervalOverlaps(
          start: nine,
          end: nine.add(const Duration(minutes: 30)),
          sleeps: sleepsOfBaby([twin], 'baby-a'),
          now: now,
        ),
        isFalse,
      );
      expect(
        sleepIntervalOverlaps(
          start: nine,
          end: nine.add(const Duration(minutes: 30)),
          sleeps: [mine],
          now: now,
          ignoreId: mine.id,
        ),
        isFalse,
      );
    });

    test('containing sleep prefers a strict hit, then the later start', () {
      final early = sleep(id: 'early');
      final later = sleep(id: 'later', start: nine, end: eleven);
      expect(sleepContaining(nine, [early, later], now)?.id, 'early');
      expect(
        sleepContaining(nine.add(const Duration(minutes: 30)), [early, later], now)
            ?.id,
        'later',
      );
      expect(sleepContaining(ten, [early, later], now)?.id, 'later');
    });

  });

  group('dialogs', () {
    testWidgets('a new sleep inside another sleep is blocked', (tester) async {
      final clock = DateTime.now();
      final harness = _Harness(
        sleeps: [
          SleepSession(
            id: 'cover',
            start: clock.subtract(const Duration(hours: 2)),
            end: clock.add(const Duration(hours: 2)),
            babyId: 'baby-a',
          ),
        ],
      );
      await _pump(tester, harness, const SleepFormScreen());

      await _tapSave(tester);
      expect(find.textContaining('Não é possível'), findsOneWidget);
      expect(find.text('Editar o sono'), findsOneWidget);
      expect(find.text('Gravar na mesma'), findsNothing);
      await tester.tap(_dialogButton('Cancelar'));
      await tester.pumpAndSettle();

      expect(harness.sleeps.adds, 0);
      expect(harness.sleeps.updates, 0);
      expect(find.text('Guardar'), findsOneWidget);

      await _tapSave(tester);
      expect(find.textContaining('Não é possível'), findsOneWidget);
      expect(harness.sleeps.adds, 0);
    });

    testWidgets('dismissing the sleep block does not save', (tester) async {
      final clock = DateTime.now();
      final harness = _Harness(
        sleeps: [
          SleepSession(
            id: 'cover',
            start: clock.subtract(const Duration(hours: 2)),
            end: clock.add(const Duration(hours: 2)),
            babyId: 'baby-a',
          ),
        ],
      );
      await _pump(tester, harness, const SleepFormScreen());
      await _tapSave(tester);
      await _dismissDialog(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.adds, 0);
      expect(harness.sleeps.updates, 0);
      expect(find.text('inicio'), findsNothing);
    });

    testWidgets('editing a sleep does not block against itself', (tester) async {
      final harness = _Harness(sleeps: [sleep()]);
      await _pump(tester, harness, const SleepFormScreen(entryId: 'nap'));
      await _tapSave(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 1);
      expect(harness.sleeps.adds, 0);
      expect(find.text('inicio'), findsOneWidget);
      expect(harness.sleeps.items.single.end, ten);
    });

    testWidgets('a sleep that only starts when another ends is saved', (
      tester,
    ) async {
      final harness = _Harness(
        sleeps: [
          sleep(),
          sleep(id: 'next', start: ten, end: eleven),
        ],
      );
      await _pump(tester, harness, const SleepFormScreen(entryId: 'next'));
      await _tapSave(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 1);
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('editing a sleep onto another sleep is blocked', (tester) async {
      final harness = _Harness(
        sleeps: [
          sleep(),
          sleep(id: 'over', start: nine, end: eleven),
        ],
      );
      await _pump(tester, harness, const SleepFormScreen(entryId: 'over'));
      await _tapSave(tester);

      expect(
        find.text(_blocked('08:00', '10:00')),
        findsOneWidget,
      );
      await tester.tap(_dialogButton('Cancelar'));
      await tester.pumpAndSettle();
      expect(harness.sleeps.updates, 0);
      expect(harness.sleeps.adds, 0);
      expect(find.text('Guardar'), findsOneWidget);
      expect(harness.sleeps.items[1].end, eleven);
    });

    testWidgets('a bottle at 10:47 inside 10:15–11:20 is not saved', (
      tester,
    ) async {
      final start = DateTime(2026, 10, 6, 10, 15);
      final end = start.add(const Duration(hours: 1, minutes: 5));
      final harness = _Harness(
        sleeps: [
          SleepSession(
            id: 'nap',
            start: start,
            end: end,
            babyId: 'baby-a',
          ),
        ],
        feedings: [
          Feeding(
            id: 'feed',
            kind: FeedingKind.bottle,
            side: BreastSide.none,
            durationSeconds: 0,
            quantityMl: 90,
            at: DateTime(2026, 10, 6, 10, 47),
            babyId: 'baby-a',
          ),
        ],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);

      expect(find.text(_blocked('10:15', '11:20')), findsOneWidget);
      expect(find.text('Editar o sono'), findsOneWidget);
      expect(find.text('Gravar na mesma'), findsNothing);
      await tester.tap(_dialogButton('Cancelar'));
      await tester.pumpAndSettle();

      expect(harness.feedings.updates, 0);
      expect(harness.feedings.adds, 0);
      expect(harness.sleeps.updates, 0);
      expect(harness.sleeps.items.single.end, end);
      expect(find.text('Guardar'), findsOneWidget);
    });

    testWidgets('Editar o sono opens that sleep and does not save', (
      tester,
    ) async {
      final harness = _Harness(
        sleeps: [sleep()],
        feedings: [_feed(nine)],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);
      expect(find.text(_blocked('08:00', '10:00')), findsOneWidget);
      await tester.tap(find.text('Editar o sono'));
      await tester.pumpAndSettle();

      expect(find.text('sono nap'), findsOneWidget);
      expect(harness.feedings.updates, 0);
      expect(harness.feedings.adds, 0);
      expect(harness.sleeps.updates, 0);
      expect(harness.sleeps.items.single.end, ten);
    });

    testWidgets('dismissing the event dialog saves nothing', (tester) async {
      final harness = _Harness(
        sleeps: [sleep()],
        feedings: [_feed(nine)],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);
      expect(find.text(_blocked('08:00', '10:00')), findsOneWidget);
      await _dismissDialog(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 0);
      expect(harness.sleeps.adds, 0);
      expect(harness.feedings.updates, 0);
      expect(harness.sleeps.items.single.end, ten);
      expect(find.text('Guardar'), findsOneWidget);
    });

    testWidgets('a feeding at the wake time is saved', (tester) async {
      final harness = _Harness(
        sleeps: [sleep()],
        feedings: [_feed(ten)],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 0);
      expect(harness.feedings.updates, 1);
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('a twin sleep does not block this baby', (tester) async {
      final harness = _Harness(
        sleeps: [sleep(babyId: 'baby-b')],
        feedings: [_feed(nine)],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 0);
      expect(harness.feedings.updates, 1);
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('a feeding outside the sleep is saved directly', (tester) async {
      final harness = _Harness(
        sleeps: [sleep()],
        feedings: [_feed(eleven)],
      );
      await _pump(tester, harness, const FeedingFormScreen(entryId: 'feed'));
      await _tapSave(tester);

      expect(find.textContaining('Não é possível'), findsNothing);
      expect(harness.sleeps.updates, 0);
      expect(harness.feedings.updates, 1);
      expect(find.text('inicio'), findsOneWidget);
    });
  });
}

String _blocked(String start, String end) {
  return 'Não é possível. Já existe um sono das $start às $end.';
}

Finder _dialogButton(String label) {
  return find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text(label),
  );
}

Feeding _feed(DateTime at) {
  return Feeding(
    id: 'feed',
    kind: FeedingKind.breast,
    side: BreastSide.left,
    durationSeconds: 10 * 60,
    at: at,
    babyId: 'baby-a',
  );
}

class _Harness {
  _Harness({List<SleepSession>? sleeps, List<Feeding>? feedings})
    : sleeps = _MemorySleeps(sleeps ?? const []),
      feedings = _MemoryFeedings(feedings ?? const []);

  final _MemorySleeps sleeps;
  final _MemoryFeedings feedings;

  List<Override> get overrides => [
    sleepListProvider.overrideWith(() => sleeps),
    feedingListProvider.overrideWith(() => feedings),
    formulaStockProvider.overrideWith(_NoFormula.new),
  ];
}

Future<void> _pump(WidgetTester tester, _Harness harness, Widget form) async {
  await tester.binding.setSurfaceSize(const Size(900, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);

  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('inicio')),
      ),
      GoRoute(
        path: '/form',
        builder: (context, state) => form,
      ),
      GoRoute(
        path: '/sleep',
        builder: (context, state) =>
            Text('sono ${state.uri.queryParameters['id']}'),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: harness.overrides,
      child: MaterialApp.router(
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
  await tester.pumpAndSettle();
}

Future<void> _dismissDialog(WidgetTester tester) async {
  final barrier = find.byType(ModalBarrier).last;
  await tester.tapAt(tester.getTopLeft(barrier) + const Offset(8, 8));
  await tester.pumpAndSettle();
}

class _MemorySleeps extends SleepListNotifier {
  _MemorySleeps(List<SleepSession> seed) : items = [...seed];

  final List<SleepSession> items;
  int adds = 0;
  int updates = 0;

  @override
  List<SleepSession> build() => [...items];

  @override
  void add(SleepSession session) {
    adds += 1;
    final id = session.id.isEmpty ? 'added-$adds' : session.id;
    items.add(session.copyWith(id: id));
    state = [...items];
  }

  @override
  void update(SleepSession session) {
    updates += 1;
    final index = items.indexWhere((item) => item.id == session.id);
    if (index >= 0) items[index] = session;
    state = [...items];
  }
}

class _MemoryFeedings extends FeedingListNotifier {
  _MemoryFeedings(List<Feeding> seed) : items = [...seed];

  final List<Feeding> items;
  int adds = 0;
  int updates = 0;

  @override
  List<Feeding> build() => [...items];

  @override
  void add(Feeding feeding) {
    adds += 1;
    final id = feeding.id.isEmpty ? 'added-$adds' : feeding.id;
    items.add(feeding.copyWith(id: id));
    state = [...items];
  }

  @override
  void update(Feeding feeding) {
    updates += 1;
    final index = items.indexWhere((item) => item.id == feeding.id);
    if (index >= 0) items[index] = feeding;
    state = [...items];
  }
}

class _NoFormula extends FormulaStockNotifier {
  @override
  FormulaStock? build() => null;
}
