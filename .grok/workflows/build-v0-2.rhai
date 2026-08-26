let meta = #{
    name: "build-v0-2",
    description: "Extend Cerebro v0.1 with stats periods, charts, predictions, notes, and refined night mode",
    when_to_use: "Implement Cerebro v0.2 on top of the working v0.1 Flutter app",
    phases: [
        #{ title: "Contract", detail: "v0.2 contract and l10n keys" },
        #{ title: "Features", detail: "notes, stats math, charts, predictions, night mode in parallel" },
        #{ title: "Verify", detail: "integrate navigation, analyze, test, document how to run" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: login, Firebase, cloud, notifications, Fourier, ML libraries, ";
    t += "hive_generator, build_runner, riverpod_generator, new pubspec dependencies. ";
    t += "Do NOT rebuild v0.1 models, forms, or Home from scratch. Extend cleanly. ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "Comments: short and factual. Prefer clarity over cleverness. ";
    t
}

fn contract() {
    let t = "CEREBRO v0.2 CONTRACT — extend v0.1, do not replace it.\n";
    t += "Package: cerebro. App title: Cerebro. Stack unchanged: Flutter, hive, flutter_riverpod, ";
    t += "go_router, fl_chart, intl, uuid, Material 3. EN + PT l10n (integrator owns arb files if you are a feature agent).\n\n";
    t += "KEEP v0.1 typeIds 0-4 and boxes feedings/sleeps/diapers/weights/waters/settings.\n";
    t += "NEW: Note typeId=5, box notes.\n";
    t += "Note fields: id String, text String, date DateTime (local midnight), at DateTime, ";
    t += "linkedEntryId String?, linkedKind NoteLinkKind none|feeding|sleep.\n";
    t += "Settings keys unchanged: themeMode, nightMode, locale.\n\n";
    t += "KEEP v0.1 routes and screens. ADD: /notes NotesListScreen, /notes/new NoteFormScreen.\n";
    t += "Integrator adds StatefulShellRoute tabs: Home / History / Stats / Notes. Forms stay pushed routes.\n\n";
    t += "KEEP: HiveService.init / initForTest, feedingListProvider and siblings add/update/remove, ";
    t += "dailySummaryProvider, statsProvider (StatsSnapshot), themeSettingsProvider, ";
    t += "StatsCalculator.averageSleepDuration / averageFeedingInterval / babyWeightGainGramsPerDay / lastIntervalGainGramsPerDay, ";
    t += "AppTheme.light/dark, NightTheme.data, LargeActionButton, DailySummaryCard.\n\n";
    t += "NEW APIs (names must match):\n";
    t += "- noteListProvider -> List<Note> with add/update/remove\n";
    t += "- enum StatsPeriod { day, week, month }  // today | last 7 local days | last 30 local days\n";
    t += "- enum WeightTrend { rising, falling, stable, unknown }\n";
    t += "- class DailyMetric { DateTime day, double value }\n";
    t += "- class PeriodStats { period, rangeStart, rangeEnd, feedingCount, sleepTotal, diaperCount, waterMl, ";
    t += "avgSleepDuration, avgFeedingInterval, medianFeedingInterval, babyGainGPerDay, babyGainGPerWeek, ";
    t += "babyTrend, motherDeltaKg, sleepHoursByDay, feedingCountByDay }\n";
    t += "- statsPeriodProvider (Notifier, default week) + periodStatsProvider\n";
    t += "- StatsCalculator.medianFeedingInterval, babyWeightGainGramsPerWeek, babyWeightTrend, ";
    t += "motherWeightDeltaKg, sleepHoursByDay, feedingCountByDay\n";
    t += "- Weight trend: last-interval g/day vs overall; |delta|<5 => stable\n";
    t += "- g/week = g/day * 7\n";
    t += "- class Predictor { static nextFeeding, nextSleep } using median of last 8 intervals, drop >8h feeding gaps\n";
    t += "- NextEventPrediction { estimatedAt, typicalInterval, fromNow, sampleSize, confidence none|low|high }\n";
    t += "- predictionProvider, PredictionCard, EmptyState, chart widgets under lib/widgets/charts/\n";
    t += "Confidence: <3 samples => none; IQR/median > 0.4 => low (roughly); else high (usually).\n";
    t += "Night: keep near-black surfaces, min taps 64, home buttons 88. Add NoSplash, fade transitions, ";
    t += "optional colors on LargeActionButton. Feeding amber, Sleep blue, Diaper teal (applied on Home by integrator).\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Match existing code style (hand-written adapters, Notifier providers, ConsumerWidget). ";
    t += "Write complete compiling Dart, not TODOs. Use search_replace or write. Relative paths only. ";
    t += "Workspace is the cerebro Flutter project at the repo root.\n";
    t
}

fn ownership_warn(owned) {
    let t = "YOU MAY CREATE/EDIT ONLY: ";
    t += owned;
    t += " If a needed type lives in a file you do not own, define a local typedef/parameter or wait — ";
    t += "do not edit foreign files. Do not edit arb files, pubspec.yaml, or README.md.\n";
    t
}

let status_schema = #{
    "type": "object",
    "required": ["ok", "summary"],
    "properties": #{
        "ok": #{ "type": "boolean" },
        "summary": #{ "type": "string" },
    },
};

// ---------- Phase 1: Contract ----------
phase("Contract");
log("Writing v0.2 contract and l10n keys");

let contract_prompt = "You are updating Cerebro from v0.1 to v0.2. Phase 1 — contract + l10n keys only.\n";
contract_prompt += tools_rule();
contract_prompt += contract();
contract_prompt += banned();
contract_prompt += "\nYOUR JOB: FIRST read lib/CONTRACT.md, lib/l10n/app_en.arb, app_pt.arb, app_pt_PT.arb, lib/router/app_router.dart.\n";
contract_prompt += "YOU OWN ONLY:\n";
contract_prompt += "- lib/CONTRACT.md (replace with v0.2 contract; keep every v0.1 API listed as still required)\n";
contract_prompt += "- lib/l10n/app_en.arb, lib/l10n/app_pt.arb, lib/l10n/app_pt_PT.arb (APPEND keys, do not remove existing ones)\n";
contract_prompt += "DO NOT edit Dart code, pubspec, screens, or Hive.\n\n";
contract_prompt += "Append these l10n keys (placeholders as needed) to ALL THREE arb files. English in app_en.arb; ";
contract_prompt += "European Portuguese in app_pt.arb and app_pt_PT.arb (same PT text is fine for both).\n";
contract_prompt += "Keys: tabHome, tabHistory, tabStats, tabNotes, addNote, noNotesToday, noteHint, linkTo, ";
contract_prompt += "lastFeeding, lastSleep, noneLink, saveNote, daily, weekly, monthly, periodTotals, periodAverages, ";
contract_prompt += "medianFeedingInterval, gramsPerWeek, trendLabel, trendRising, trendFalling, trendStable, trendUnknown, ";
contract_prompt += "motherWeight, motherDelta, sleepHoursChart, feedingCountChart, babyWeightChart, motherWeightChart, ";
contract_prompt += "nextFeeding, nextSleep, usuallyIn, roughlyIn, notEnoughData, emptyHistoryHint, emptyStatsHint, ";
contract_prompt += "emptyNotesHint, emptyChartHint, notesTitle, noteDate, overdueNow.\n";
contract_prompt += "usuallyIn / roughlyIn take a {duration} String placeholder: 'Usually in ~{duration}' / 'Roughly in ~{duration}'.\n";
contract_prompt += "gramsPerWeek takes {grams} String like existing gramsPerDay. motherDelta takes {kg} String.\n";
contract_prompt += "tabHome=Home/Início, tabHistory=History/Histórico, tabStats=Stats/Estatísticas, tabNotes=Notes/Notas.\n";
contract_prompt += "noneLink=None/Nenhum. emptyNotesHint=No notes for this day./Sem notas neste dia.\n";
contract_prompt += "emptyHistoryHint=Nothing logged today. Use the Home buttons to add an entry.\n";
contract_prompt += "Keep valid JSON. Do not break existing keys.\n";
contract_prompt += "Return ok=true only after CONTRACT.md is v0.2 and the three arb files contain the new keys.\n";

let contract_agent = agent(contract_prompt, #{
    label: "contract-l10n",
    capability_mode: "all",
    output_schema: status_schema,
});

if contract_agent == () || contract_agent.success != true {
    log("Contract agent failed — continuing anyway; feature agents still have the inline contract");
} else {
    log("Contract phase finished");
}

// ---------- Phase 2: Parallel features ----------
phase("Features");
log("Launching notes, stats-math, charts, predictions, and night-mode agents");

let notes_prompt = "You are implementing Cerebro v0.2 notes (diary) on the existing Flutter app.\n";
notes_prompt += tools_rule();
notes_prompt += contract();
notes_prompt += banned();
notes_prompt += ownership_warn("lib/models/note.dart, lib/providers/note_provider.dart, lib/screens/note_form_screen.dart, lib/screens/notes_list_screen.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
notes_prompt += "\nYOUR JOB. FIRST read lib/models/feeding.dart (adapter style), lib/providers/feeding_provider.dart, ";
notes_prompt += "lib/services/hive_service.dart, hive_boxes.dart, hive_providers.dart, a form screen for UX, ";
notes_prompt += "lib/l10n/app_localizations.dart (use new keys if generated; else English literals).\n";
notes_prompt += "Implement Note + NoteLinkKind + NoteAdapter typeId 5, matching FeedingAdapter style (copyWith, ==, hashCode).\n";
notes_prompt += "HiveService: register adapter 5, add notesBox='notes' to boxNames, openBox<Note>, include in initForTest.\n";
notes_prompt += "HiveBoxes.notes, hive_providers noteBoxProvider. Do not break existing boxes.\n";
notes_prompt += "NoteListNotifier like FeedingListNotifier: watch box, sorted by at descending, add/update/remove, uuid v4.\n";
notes_prompt += "noteListProvider name MUST match.\n";
notes_prompt += "NotesListScreen: ConsumerWidget, AppBar notesTitle, date = today (show date), list notes for that local day, ";
notes_prompt += "empty: short text noNotesToday. FAB or filled button addNote -> context.push('/notes/new'). ";
notes_prompt += "Optional previous/next day chevrons. Large tiles (min 56, 64 if nightMode from themeSettingsProvider).\n";
notes_prompt += "NoteFormScreen: large TextField (min 6 lines), date default today (yesterday chip), ";
notes_prompt += "optional link chips: none / last feeding / last sleep (read feedingListProvider + sleepListProvider; store id+kind). ";
notes_prompt += "Save calls noteListProvider.notifier.add then context.pop(). Validate empty text with SnackBar.\n";
notes_prompt += "Router is NOT yours — screens must still compile; they will be wired later. Use go_router context.push/pop.\n";
notes_prompt += "Do not edit home, history, stats, theme, arb, tests, pubspec.\n";
notes_prompt += "After writing, run a targeted analyze if possible. Return ok=true when Note persists through Hive and both screens are real.\n";

let stats_prompt = "You are implementing Cerebro v0.2 statistics math. No UI.\n";
stats_prompt += tools_rule();
stats_prompt += contract();
stats_prompt += banned();
stats_prompt += ownership_warn("lib/utils/stats_calculator.dart, lib/models/stats_snapshot.dart, lib/models/period_stats.dart, lib/providers/stats_provider.dart, test/stats_calculator_test.dart");
stats_prompt += "\nYOUR JOB. FIRST read those files plus lib/providers/daily_summary_provider.dart, lib/utils/date_utils.dart, ";
stats_prompt += "lib/models/weight_entry.dart, feeding.dart, sleep_session.dart, test/stats_calculator_test.dart.\n";
stats_prompt += "KEEP all existing StatsCalculator methods and statsProvider fields working. Existing tests must still pass.\n";
stats_prompt += "Add DailyMetric, StatsPeriod, WeightTrend, PeriodStats in period_stats.dart (enums can live there).\n";
stats_prompt += "StatsCalculator additions (pure Dart, no Flutter/Hive):\n";
stats_prompt += "- medianFeedingInterval(List<Feeding>): sort by at, intervals, median (even count = average of two middle). <2 feedings => Duration.zero\n";
stats_prompt += "- babyWeightGainGramsPerWeek: babyWeightGainGramsPerDay * 7 or null\n";
stats_prompt += "- babyWeightTrend: overall vs lastInterval; either null => unknown; |last-overall|<5 => stable; last>overall => rising else falling\n";
stats_prompt += "- motherWeightDeltaKg: sort mother weights by date; <2 or same local day => null; else last.kg - first.kg\n";
stats_prompt += "- sleepHoursByDay(sessions, {days: 14, now}): list of DailyMetric for each local day in [today-(days-1), today], ";
stats_prompt += "value = total sleep hours (duration.inSeconds/3600) for sessions starting that day. Include zeros.\n";
stats_prompt += "- feedingCountByDay similarly, value = count as double.\n";
stats_prompt += "Extend StatsSnapshot with optional babyGainGPerWeek and babyTrend if convenient; do not remove fields.\n";
stats_prompt += "statsPeriodProvider: NotifierProvider default StatsPeriod.week, method setPeriod.\n";
stats_prompt += "periodStatsProvider: watch lists + statsPeriodProvider. Day=today; week=last 7 local days inclusive; month=last 30. ";
stats_prompt += "Filter events by local day in range. Totals via summarizeDay summed, or equivalent. ";
stats_prompt += "Averages: completed sleeps in range; feeding intervals in range. ";
stats_prompt += "Baby/mother weight: entries whose date is in range; if <2 baby points in range, use all-time baby methods (still ok). ";
stats_prompt += "sleepHoursByDay/feedingCountByDay always last 14 days for charts.\n";
stats_prompt += "Tests: keep existing cases; add median vs mean (intervals 2h,2h,8h => median 2h mean 4h); ";
stats_prompt += "7-day +0.21kg => 30 g/day and 210 g/week; mother delta; empty sleepHoursByDay length 14 all zeros; trend stable when equal.\n";
stats_prompt += "Run `flutter test test/stats_calculator_test.dart` and fix until passing.\n";
stats_prompt += "Do not edit screens or widgets. Return ok=true only if tests pass.\n";

let charts_prompt = "You are implementing Cerebro v0.2 fl_chart widgets. No screen wiring.\n";
charts_prompt += tools_rule();
charts_prompt += contract();
charts_prompt += banned();
charts_prompt += ownership_warn("lib/widgets/charts/chart_day_value.dart, lib/widgets/charts/baby_weight_chart.dart, lib/widgets/charts/sleep_hours_chart.dart, lib/widgets/charts/feeding_count_chart.dart, lib/widgets/charts/mother_weight_chart.dart");
charts_prompt += "\nYOUR JOB. FIRST read lib/screens/stats_screen.dart (_BabyWeightChart), lib/theme/night_theme.dart, ";
charts_prompt += "lib/models/weight_entry.dart. Extract and generalize. Do NOT edit stats_screen.dart.\n";
charts_prompt += "ChartDayValue { DateTime day, double value } in chart_day_value.dart.\n";
charts_prompt += "BabyWeightChart(entries: List<WeightEntry>) line kg vs date — copy the existing algorithm (origin = first local day, FlSpot x=days, y=kg).\n";
charts_prompt += "MotherWeightChart(entries: List<WeightEntry>) same for mother points (caller filters subject).\n";
charts_prompt += "SleepHoursChart(points: List<ChartDayValue>) BarChart hours (y) per day. FeedingCountChart bar counts.\n";
charts_prompt += "Empty data: Center Text with constructor param emptyLabel (default English). Do not import EmptyState (parallel agent).\n";
charts_prompt += "Dark-mode friendly: Theme.of(context).colorScheme.primary / tertiary; grid color onSurface with opacity 0.2; ";
charts_prompt += "no bright white grid. titles fontSize 10-11, reservedSize so labels are not clipped. Height ~200-220.\n";
charts_prompt += "Do not curve lines. Show dots on line charts. Bar width readable for 7-14 groups.\n";
charts_prompt += "Public widgets, not private. Return ok=true when all four charts exist and analyze cleanly on their own files.\n";

let pred_prompt = "You are implementing Cerebro v0.2 next-feeding / next-sleep predictions. Pure Dart + a card widget.\n";
pred_prompt += tools_rule();
pred_prompt += contract();
pred_prompt += banned();
pred_prompt += ownership_warn("lib/models/next_event_prediction.dart, lib/utils/predictor.dart, lib/providers/prediction_provider.dart, lib/widgets/prediction_card.dart, test/predictor_test.dart");
pred_prompt += "\nYOUR JOB. FIRST read lib/models/feeding.dart, sleep_session.dart, lib/utils/duration_format.dart, lib/utils/date_utils.dart, ";
pred_prompt += "lib/providers/feeding_provider.dart, sleep_provider.dart, widgets/daily_summary_card.dart.\n";
pred_prompt += "Predictor is pure Dart (no Flutter/Hive). Methods take lists + optional now.\n";
pred_prompt += "nextFeeding: sort feedings by at; consecutive intervals; DROP interval > 8 hours; take last 8 remaining; ";
pred_prompt += "typicalInterval = median; estimatedAt = last.at + typicalInterval; fromNow = estimatedAt - now. ";
pred_prompt += "<2 feedings or 0 kept intervals => return prediction with confidence none (sampleSize 0, estimatedAt=now).\n";
pred_prompt += "nextSleep: sort completed sessions (end != null) by start. Gaps = next.start - previous.end. Take last 8 gaps, median. ";
pred_prompt += "Anchor = most recent session end, or start if in-progress. estimatedAt = anchor + medianGap. ";
pred_prompt += "If <3 gaps: fallback median clock-time (minutes from local midnight) of sleep starts in last 7 local days, applied to today; ";
pred_prompt += "if that clock time is < 30min in the past, use tomorrow. If still no data, confidence none.\n";
pred_prompt += "Confidence: sampleSize < 3 => none; else IQR/median > 0.4 => low; else high. Guard median==0.\n";
pred_prompt += "Median of durations: sort micros, even count average of two middle.\n";
pred_prompt += "predictionProvider: Provider that watches feeding+sleep lists and returns {feeding, sleep} predictions.\n";
pred_prompt += "PredictionCard: compact Card for Home. If confidence none: 'Not enough data yet' / l10n.notEnoughData. ";
pred_prompt += "Else 'Usually in ~2h 15m' / 'Roughly in ~2h 15m' using formatHoursMinutes(fromNow.abs()). ";
pred_prompt += "If fromNow is negative: l10n.overdueNow or 'usually about now'. Large body text (18+). No charts. Night-friendly padding.\n";
pred_prompt += "If AppLocalizations getters are missing, use English literals.\n";
pred_prompt += "Tests: empty => none; three 2h intervals => high, next = last+2h; mixed 2h/2h/8h with 8h dropped; IQR high => low.\n";
pred_prompt += "Run `flutter test test/predictor_test.dart`. Do not edit home_screen. Return ok=true if tests pass and PredictionCard exists.\n";

let night_prompt = "You are refining Cerebro v0.2 night mode and adding a shared EmptyState widget.\n";
night_prompt += tools_rule();
night_prompt += contract();
night_prompt += banned();
night_prompt += ownership_warn("lib/theme/night_theme.dart, lib/theme/app_theme.dart, lib/widgets/empty_state.dart, lib/widgets/large_action_button.dart");
night_prompt += "\nYOUR JOB. FIRST read those files and lib/app.dart (do not edit app.dart).\n";
night_prompt += "NightTheme: KEEP background #050505, surface #101010, seed teal, min tap 64, bodyLarge 18, titleLarge 22. ";
night_prompt += "ADD: splashFactory NoSplash.splashFactory; pageTransitionsTheme using FadeUpwardsPageTransitionsBuilder ";
night_prompt += "for android/iOS/windows/linux/macOS; NavigationBarTheme with height 72+ and labelTextStyle 16; ";
night_prompt += "dividerColor low-contrast; card elevation 0. True dark, high contrast, little visual noise.\n";
night_prompt += "AppTheme.light/dark: keep seed; slightly increase light/dark filled button min size to 48 for consistency only. Do not copy night colors into AppTheme.\n";
night_prompt += "LargeActionButton: add optional Color? backgroundColor, Color? foregroundColor; if set, apply via styleFrom. ";
night_prompt += "Keep night height 88 / else 72. Do not change Home (integrator will pass colors).\n";
night_prompt += "EmptyState({icon, message, Widget? action}): centered, short text, icon size 40-48, padding 24. Night-readable.\n";
night_prompt += "Do not edit screens, router, arb. Return ok=true when NightTheme still compiles and EmptyState exists.\n";

let feature_jobs = [];
feature_jobs.push(#{
    prompt: notes_prompt,
    label: "notes",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: stats_prompt,
    label: "stats-math",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: charts_prompt,
    label: "charts",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: pred_prompt,
    label: "predictions",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: night_prompt,
    label: "night-empty",
    capability_mode: "all",
    output_schema: status_schema,
});

let feature_results = parallel(feature_jobs);

let feature_ok = 0;
let feature_fail = 0;
if feature_results != () {
    for r in feature_results {
        if r != () && r.success == true && r.output != () && r.output.ok == true {
            feature_ok += 1;
        } else {
            feature_fail += 1;
        }
    }
}

log("Feature agents finished: ok=" + feature_ok.to_string() + " failed=" + feature_fail.to_string());

// ---------- Phase 3: Integrate + verify ----------
phase("Verify");
log("Integrating screens, navigation, l10n, analyze, and tests");

let verify_prompt = "You are the integration engineer for Cerebro v0.2. Five feature agents just ran. Make the app compile and work.\n";
verify_prompt += tools_rule();
verify_prompt += contract();
verify_prompt += banned();
verify_prompt += "\nFeature results: " + feature_ok.to_string() + " succeeded, " + feature_fail.to_string() + " failed — fill any gaps.\n";
verify_prompt += "Read the whole lib/ tree. You MAY edit any Dart file, arb files, test/, README.md.\n\n";
verify_prompt += "Checklist — do the work:\n";
verify_prompt += "1. If Note/Hive/charts/predictor/EmptyState/PeriodStats are missing, implement them per the contract (do not rebuild v0.1).\n";
verify_prompt += "2. app_router.dart: StatefulShellRoute.indexedStack with four branches Home `/`, History `/history`, Stats `/stats`, Notes `/notes`. ";
verify_prompt += "Create lib/widgets/app_shell.dart with NavigationBar (labels tabHome/History/Stats/Notes). ";
verify_prompt += "Top-level pushed routes: /feeding /sleep /diaper /weight /water /notes/new. ";
verify_prompt += "Home buttons should context.go('/history') and context.go('/stats') so they select tabs, not stack duplicates. ";
verify_prompt += "Notes add uses context.push('/notes/new').\n";
verify_prompt += "3. home_screen.dart: put PredictionCard under DailySummaryCard (next feeding + next sleep). ";
verify_prompt += "Add Notes quick-add (outlined or filled, large at night) -> /notes/new. ";
verify_prompt += "When nightMode, pass high-contrast colors into LargeActionButton: Feeding Color(0xFFFFB74D)/onColor, ";
verify_prompt += "Sleep Color(0xFF64B5F6), Diaper Color(0xFF80CBC4). Keep Feeding label so widget tests pass.\n";
verify_prompt += "4. daily_history_screen.dart: EmptyState when no timeline and no notes; list today's notes; AppBar add note. Use emptyHistoryHint.\n";
verify_prompt += "5. stats_screen.dart: SegmentedButton Daily/Weekly/Monthly bound to statsPeriodProvider; totals+averages+median from periodStatsProvider; ";
verify_prompt += "baby g/day, g/week, trend; mother delta; charts BabyWeightChart, SleepHoursChart, FeedingCountChart, MotherWeightChart; ";
verify_prompt += "map DailyMetric to ChartDayValue if both exist. RefreshIndicator that just awaits a short delay (providers are live). EmptyState when no data.\n";
verify_prompt += "6. app.dart: wrap router with MediaQuery copyWith disableAnimations: nightMode. Do not break locale/theme.\n";
verify_prompt += "7. Ensure l10n keys exist in app_en.arb, app_pt.arb, app_pt_PT.arb. Replace leftover English literals in new UI with AppLocalizations.\n";
verify_prompt += "8. HiveService.initForTest must open notes box or widget tests break.\n";
verify_prompt += "9. flutter pub get; flutter analyze — fix every error; flutter test — all tests pass including stats_calculator, predictor, widget_test.\n";
verify_prompt += "10. grep firebase/Fourier/notification plugins — remove if added.\n";
verify_prompt += "11. README.md: v0.2 features; how to run (`flutter pub get` then `flutter run`); Stats = Stats tab or Home Statistics; ";
verify_prompt += "Notes = Notes tab or Home/History add; predictions = Home card under today's summary. Local Hive only.\n";
verify_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
verify_prompt += "Return ok=true only if flutter analyze has no errors AND flutter test passes.\n";
verify_prompt += "summary must list: new files, screens, analyze result, test result, how to run, where Stats/Notes/predictions live.\n";

let verify = agent(verify_prompt, #{
    label: "integrate-verify",
    capability_mode: "all",
    output_schema: status_schema,
});

let verify_ok = false;
let verify_summary = "Verify agent did not return a usable result.";
if verify != () && verify.success == true && verify.output != () {
    if verify.output.ok == true {
        verify_ok = true;
    }
    if verify.output.summary != () {
        verify_summary = verify.output.summary;
    }
}

let report = "# Cerebro v0.2 workflow result\n\n";
report += "- Features ok: " + feature_ok.to_string() + " / 5\n";
if verify_ok {
    report += "- Verify: ok\n";
} else {
    report += "- Verify: FAILED or incomplete\n";
}
report += "\n## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to run\n\n";
report += "```\nflutter pub get\nflutter run\n```\n";
report += "\n- **Stats:** bottom tab Stats, or Home → Statistics\n";
report += "- **Notes:** bottom tab Notes, or add from Home / History\n";
report += "- **Predictions:** Home card under today's summary\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    feature_ok: feature_ok,
    summary: verify_summary,
    report: report_path,
});
