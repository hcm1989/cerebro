let meta = #{
    name: "build-v0-1",
    description: "Build Cerebro v0.1 Flutter baby and mother tracker with Hive, Riverpod, go_router, and Material 3",
    when_to_use: "Scaffold and implement Cerebro v0.1 (models, Hive, home, forms, history, stats, theme)",
    phases: [
        #{ title: "Scaffold", detail: "folders, pubspec, compiling stubs, router" },
        #{ title: "Models", detail: "Hive models, adapters, providers, stats math" },
        #{ title: "UI", detail: "theme+home, forms, history+stats in parallel" },
        #{ title: "Verify", detail: "analyze, test, fix, document how to run" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE (do not implement): login, Firebase, cloud sync, user sharing, ";
    t += "notifications, Fourier analysis, advanced predictions, hive_generator, ";
    t += "build_runner, riverpod_generator. Use hand-written Hive TypeAdapters and ";
    t += "plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "UI language: English. Comments: short and factual, not narration. ";
    t
}

fn contract() {
    let t = "CEREBRO v0.1 CONTRACT — follow exactly.\n";
    t += "Package name: cerebro. App title: Cerebro.\n";
    t += "Stack: Flutter, hive + hive_flutter, flutter_riverpod, go_router, fl_chart, intl, uuid, Material 3.\n";
    t += "If hive/hive_flutter fail to resolve on SDK 3.13, switch to hive_ce + hive_ce_flutter (same TypeAdapter API).\n\n";
    t += "Hive typeIds: Feeding=0, SleepSession=1, Diaper=2, WeightEntry=3, WaterEntry=4.\n";
    t += "Boxes: feedings, sleeps, diapers, weights, waters, settings.\n";
    t += "Settings box keys: themeMode (string: system|light|dark), nightMode (bool).\n\n";
    t += "Feeding fields: id String, kind FeedingKind breast|bottle, side BreastSide left|right|both|none, ";
    t += "durationSeconds int, quantityMl int?, at DateTime, notes String.\n";
    t += "SleepSession: id, start DateTime, end DateTime? (null = in progress), quality int? 1-5, notes String.\n";
    t += "Diaper: id, kind DiaperKind wet|dirty|both, at DateTime.\n";
    t += "WeightEntry: id, kg double, subject WeightSubject baby|mother, date DateTime (date-only local midnight).\n";
    t += "WaterEntry: id, ml int, at DateTime.\n";
    t += "TimelineEntry is a sealed Dart type (NOT persisted) wrapping one of the five with DateTime at.\n\n";
    t += "Routes: / HomeScreen, /feeding FeedingFormScreen, /sleep SleepFormScreen, ";
    t += "/diaper DiaperFormScreen, /weight WeightFormScreen, /water WaterFormScreen, ";
    t += "/history DailyHistoryScreen, /stats StatsScreen.\n\n";
    t += "Required public APIs (names must match):\n";
    t += "- class HiveService { static Future<void> init(); static Future<void> initForTest(String path); }\n";
    t += "- feedingListProvider -> List<Feeding> with notifier methods add/update/remove\n";
    t += "- sleepListProvider, diaperListProvider, weightListProvider, waterListProvider similarly\n";
    t += "- dailySummaryProvider -> DailySummary { feedingCount, sleep Duration, diaperCount, waterMl, latestBabyKg double? }\n";
    t += "- statsProvider -> StatsSnapshot (daily totals, avgSleep, avgFeedingInterval, babyGainGPerDay, lastIntervalGainGPerDay)\n";
    t += "- themeSettingsProvider -> ThemeSettings { ThemeMode mode, bool nightMode } with setMode, setNightMode\n";
    t += "- class StatsCalculator with static averageSleepDuration, averageFeedingInterval, babyWeightGainGramsPerDay, lastIntervalGainGramsPerDay\n";
    t += "- AppTheme.light, AppTheme.dark, NightTheme.data (all ThemeData)\n";
    t += "- class LargeActionButton, class DailySummaryCard\n";
    t += "Weight gain: sort baby weights by date; if >=2 and days>0: (last.kg-first.kg)*1000/days. Same-day span => null.\n";
    t += "Sleep duration: if end==null use DateTime.now()-start. Only one in-progress sleep at a time.\n";
    t += "Night mode overrides light/dark with NightTheme.data and large tap targets (min 64, home buttons 88).\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Write complete compiling Dart, not TODOs. ";
    t += "Use search_replace or write tools. After edits, run flutter commands as specified. ";
    t += "Workspace is the cerebro Flutter project. Relative paths only.\n";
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

// ---------- Phase 1: Scaffold ----------
phase("Scaffold");
log("Creating folder structure, pubspec.yaml, and compiling stubs");

let scaffold_prompt = "You are implementing Cerebro v0.1 scaffold in this Flutter repo.\n";
scaffold_prompt += tools_rule();
scaffold_prompt += contract();
scaffold_prompt += banned();
scaffold_prompt += "\nYOUR JOB (Phase 1 — Scaffold). You OWN these files and may create the folder tree:\n";
scaffold_prompt += "- pubspec.yaml (add hive, hive_flutter, flutter_riverpod, go_router, fl_chart, intl, uuid; keep flutter_lints)\n";
scaffold_prompt += "- lib/CONTRACT.md (paste the contract, human-readable)\n";
scaffold_prompt += "- lib/main.dart — WidgetsFlutterBinding, await HiveService.init(), runApp(ProviderScope(child: CerebroApp()))\n";
scaffold_prompt += "- lib/app.dart — ConsumerWidget CerebroApp: MaterialApp.router, useMaterial3, ";
scaffold_prompt += "theme/darkTheme from AppTheme, if nightMode use NightTheme.data for both, themeMode from themeSettingsProvider, routerConfig from appRouterProvider or a top-level GoRouter\n";
scaffold_prompt += "- lib/router/app_router.dart — all 8 routes wired to the screen widgets\n";
scaffold_prompt += "- STUBS that compile for EVERY path listed in the contract: models, services, providers, theme, widgets, screens, utils\n";
scaffold_prompt += "- test/widget_test.dart — a test that pumps ProviderScope + CerebroApp (may skip Hive by calling a test init or overriding). Must compile.\n";
scaffold_prompt += "\nStub screens: ConsumerWidget scaffolds with a Center Text of the screen name. UI agents will replace them.\n";
scaffold_prompt += "Stub HiveService.init(): Hive.initFlutter() only. Models agent will register adapters.\n";
scaffold_prompt += "Stub providers must exist with the exact names in the contract so app.dart compiles.\n";
scaffold_prompt += "Do NOT implement full form logic, stats math, or real Hive adapters — stubs only, but they MUST analyze clean.\n";
scaffold_prompt += "After writing: run `flutter pub get`. If hive fails, switch to hive_ce + hive_ce_flutter and pub get again.\n";
scaffold_prompt += "Do not change android/ios/windows native projects except if pub get requires it.\n";
scaffold_prompt += "Return ok=true only after pub get succeeds and the stub files exist.\n";

let scaffold = agent(scaffold_prompt, #{
    label: "scaffold",
    capability_mode: "all",
    output_schema: status_schema,
});

if scaffold == () || scaffold.success != true {
    log("Scaffold failed — stopping before models");
    complete(#{
        ok: false,
        phase: "Scaffold",
        summary: "Scaffold agent failed. Re-run build-v0-1 after inspecting the agent log.",
    });
}

log("Scaffold complete");

// ---------- Phase 2: Models + Hive ----------
phase("Models");
log("Implementing Hive models, adapters, providers, and stats calculator");

let models_prompt = "You are implementing Cerebro v0.1 models, Hive, providers, and stats math.\n";
models_prompt += tools_rule();
models_prompt += contract();
models_prompt += banned();
models_prompt += "\nYOUR JOB (Phase 2 — Models). FIRST read lib/CONTRACT.md, lib/main.dart, lib/app.dart, existing stubs.\n";
models_prompt += "YOU OWN (replace stubs with full implementations):\n";
models_prompt += "- lib/models/feeding.dart, sleep_session.dart, diaper.dart, weight_entry.dart, water_entry.dart, timeline_entry.dart\n";
models_prompt += "- lib/services/hive_service.dart, hive_boxes.dart\n";
models_prompt += "- lib/providers/*.dart (hive_providers, feeding, sleep, diaper, weight, water, summary, stats, theme)\n";
models_prompt += "- lib/utils/date_utils.dart, duration_format.dart, stats_calculator.dart\n";
models_prompt += "- test/stats_calculator_test.dart\n";
models_prompt += "\nDO NOT edit screens, theme widgets, router, pubspec, or form/history UI.\n";
models_prompt += "You MAY slightly adjust main.dart ONLY if HiveService.init signature must change; keep the same call shape.\n\n";
models_prompt += "Implement hand-written TypeAdapter for each model. Register in HiveService.init() AFTER Hive.initFlutter().\n";
models_prompt += "HiveService.initForTest(path) should Hive.init(path), register adapters, delete/open boxes — used by tests.\n";
models_prompt += "Open typed boxes Box<Feeding> etc. Use uuid v4 for new ids. put(id, value).\n";
models_prompt += "Notifiers: watch box.listenable() or box.watch and expose List. Methods add/update/remove persist to Hive.\n";
models_prompt += "Sleep: add() of an in-progress session must end any existing in-progress session first (set end=now).\n";
models_prompt += "ThemeSettingsNotifier persists to settings box.\n";
models_prompt += "dailySummaryProvider: filter each list to local calendar today; sum sleep including in-progress; latest baby weight any date.\n";
models_prompt += "statsProvider: daily totals for today; last-7-days average sleep duration (completed only); ";
models_prompt += "last-7-days average interval between consecutive feedings; baby gain g/day via StatsCalculator.\n";
models_prompt += "StatsCalculator is pure Dart, no Flutter/Hive imports. Covered by unit tests including empty lists, ";
models_prompt += "single point, same-day weights (null), and a known 7-day +0.21kg => 30 g/day example.\n";
models_prompt += "timeline helper: merge all five types for a given local day, sort newest first.\n";
models_prompt += "date_utils: isSameLocalDay, startOfLocalDay, lastNDays filter.\n";
models_prompt += "duration_format: formatHoursMinutes(Duration).\n";
models_prompt += "Keep enums in the model files. Store enums as byte in adapters.\n";
models_prompt += "After writing, run `flutter analyze lib/models lib/services lib/providers lib/utils test/stats_calculator_test.dart` ";
models_prompt += "if analyze of the whole app fails because screens are still stubs, that is OK — fix YOUR files.\n";
models_prompt += "Run `flutter test test/stats_calculator_test.dart` and fix until passing.\n";
models_prompt += "Return ok=true only if adapters, providers, and stats tests are in place.\n";

let models = agent(models_prompt, #{
    label: "models-hive",
    capability_mode: "all",
    output_schema: status_schema,
});

if models == () || models.success != true {
    log("Models agent failed — stopping before UI");
    complete(#{
        ok: false,
        phase: "Models",
        summary: "Models/Hive agent failed. Re-run build-v0-1 after inspecting the agent log.",
    });
}

log("Models complete");

// ---------- Phase 3: UI in parallel ----------
phase("UI");
log("Building theme+home, forms, and history+stats in parallel");

let theme_prompt = "You are implementing Cerebro v0.1 theme, Home screen, and shared large widgets.\n";
theme_prompt += tools_rule();
theme_prompt += contract();
theme_prompt += banned();
theme_prompt += "\nYOUR JOB (Phase 3a — Theme + Home). FIRST read lib/CONTRACT.md, lib/app.dart, lib/router, lib/providers, lib/theme stubs, lib/screens/home.\n";
theme_prompt += "YOU OWN ONLY:\n";
theme_prompt += "- lib/theme/app_theme.dart\n";
theme_prompt += "- lib/theme/night_theme.dart\n";
theme_prompt += "- lib/screens/home/home_screen.dart\n";
theme_prompt += "- lib/widgets/large_action_button.dart\n";
theme_prompt += "- lib/widgets/daily_summary_card.dart\n";
theme_prompt += "DO NOT edit forms, history, stats, models, services, pubspec, router, or app.dart unless a missing export breaks Home — prefer not to.\n";
theme_prompt += "If app.dart already wires AppTheme / NightTheme / themeSettingsProvider, leave it. Implement those ThemeData objects fully.\n\n";
theme_prompt += "AppTheme.light/dark: Material 3, ColorScheme.fromSeed with a soft teal seed (not deepPurple). Readable contrast.\n";
theme_prompt += "NightTheme.data: near-black surfaces, high-contrast on-colors, larger textTheme (bodyLarge ~18, titleLarge ~22), ";
theme_prompt += "filledButtonTheme min size 64x64, visualDensity comfortable. This is for 3am use.\n";
theme_prompt += "HomeScreen: AppBar title Cerebro; icon button cycles ThemeMode system->light->dark; night-mode toggle (Icons.dark_mode / nightlight).\n";
theme_prompt += "Body: DailySummaryCard from dailySummaryProvider, then five LargeActionButton: Feeding, Sleep, Diaper, Weight, Water.\n";
theme_prompt += "Buttons navigate with context.go to /feeding /sleep /diaper /weight /water.\n";
theme_prompt += "LargeActionButton: full width, min height 72, or 88 if ThemeSettings.nightMode; big icon + label.\n";
theme_prompt += "Below: two buttons — Today's history -> /history, Statistics -> /stats.\n";
theme_prompt += "DailySummaryCard: feeding count, sleep via duration_format, diaper count, water ml, latest baby kg if present. Empty-friendly.\n";
theme_prompt += "Use flutter_riverpod ConsumerWidget / Consumer. Import go_router.\n";
theme_prompt += "Return ok=true when Home is a real screen (not a stub Text).\n";

let forms_prompt = "You are implementing Cerebro v0.1 registration forms.\n";
forms_prompt += tools_rule();
forms_prompt += contract();
forms_prompt += banned();
forms_prompt += "\nYOUR JOB (Phase 3b — Forms). FIRST read lib/CONTRACT.md, lib/models, lib/providers, existing lib/screens/forms stubs.\n";
forms_prompt += "YOU OWN ONLY the five files:\n";
forms_prompt += "- lib/screens/forms/feeding_form_screen.dart\n";
forms_prompt += "- lib/screens/forms/sleep_form_screen.dart\n";
forms_prompt += "- lib/screens/forms/diaper_form_screen.dart\n";
forms_prompt += "- lib/screens/forms/weight_form_screen.dart\n";
forms_prompt += "- lib/screens/forms/water_form_screen.dart\n";
forms_prompt += "DO NOT edit home, theme, history, stats, models, router, pubspec.\n\n";
forms_prompt += "All forms: ConsumerStatefulWidget or ConsumerWidget, large controls (min height 56, 18sp labels), ";
forms_prompt += "Save is an obvious filled button, default timestamps = now, pop or context.go('/') after successful save.\n";
forms_prompt += "Night-friendly: big chips, no tiny pickers as the only path.\n\n";
forms_prompt += "Feeding: kind chips breast/bottle; side chips only when breast (left/right/both); duration minutes stepper; ";
forms_prompt += "optional ml (show for bottle, optional for breast); notes field. Save calls feedingListProvider.notifier.add.\n";
forms_prompt += "Sleep: if an in-progress session exists, show End now (sets end=now). Else Start now (end=null). ";
forms_prompt += "Also allow logging a completed session with start/end DateTime and optional quality 1-5.\n";
forms_prompt += "Diaper: three huge buttons Wet / Dirty / Both that save immediately with at=now.\n";
forms_prompt += "Weight: baby/mother chips, kg decimal field, date (default today). Save weightListProvider.notifier.add.\n";
forms_prompt += "Water: quick chips 50/100/150/200 ml (save immediately) plus custom ml field + Save.\n";
forms_prompt += "Validate obvious errors (empty kg, ml<=0) with SnackBar. Do not crash.\n";
forms_prompt += "Return ok=true when all five screens are real forms, not stubs.\n";

let history_prompt = "You are implementing Cerebro v0.1 daily history and basic statistics screens.\n";
history_prompt += tools_rule();
history_prompt += contract();
history_prompt += banned();
history_prompt += "\nYOUR JOB (Phase 3c — History + Stats). FIRST read lib/CONTRACT.md, models, providers, utils/stats_calculator.dart, screen stubs.\n";
history_prompt += "YOU OWN ONLY:\n";
history_prompt += "- lib/screens/history/daily_history_screen.dart\n";
history_prompt += "- lib/screens/stats/stats_screen.dart\n";
history_prompt += "DO NOT edit home, forms, theme, models, pubspec, router.\n\n";
history_prompt += "DailyHistoryScreen: list today's TimelineEntry items newest first. Each tile: icon, type label, primary value, time (HH:mm).\n";
history_prompt += "Empty state: No entries yet today. Pull from the list providers and a merge helper if models exposed one; otherwise merge in the widget.\n";
history_prompt += "Do not add swipe-delete unless trivial via existing notifier.remove; optional, not required.\n\n";
history_prompt += "StatsScreen: section Daily totals (feedings, sleep, diapers, water) from statsProvider or dailySummaryProvider.\n";
history_prompt += "Section Averages (7 days): average sleep duration, average interval between feedings — formatted with duration_format.\n";
history_prompt += "Section Weight: baby g/day overall (first-to-last) and last-interval g/day; message when <2 baby weights.\n";
history_prompt += "ONE fl_chart LineChart of baby kg vs date. No other charts. No forecasts. No Fourier.\n";
history_prompt += "Handle empty data without crashing (placeholder text instead of chart).\n";
history_prompt += "Return ok=true when both screens are real implementations, not stubs.\n";

let ui_jobs = [];
ui_jobs.push(#{
    prompt: theme_prompt,
    label: "theme-home",
    capability_mode: "all",
    output_schema: status_schema,
});
ui_jobs.push(#{
    prompt: forms_prompt,
    label: "forms",
    capability_mode: "all",
    output_schema: status_schema,
});
ui_jobs.push(#{
    prompt: history_prompt,
    label: "history-stats",
    capability_mode: "all",
    output_schema: status_schema,
});

let ui_results = parallel(ui_jobs);

let ui_ok_count = 0;
let ui_fail = 0;
if ui_results != () {
    for r in ui_results {
        if r != () && r.success == true && r.output != () && r.output.ok == true {
            ui_ok_count += 1;
        } else {
            ui_fail += 1;
        }
    }
}

log("UI agents finished: ok=" + ui_ok_count.to_string() + " failed=" + ui_fail.to_string());

// ---------- Phase 4: Verify ----------
phase("Verify");
log("Reviewing, analyzing, testing, and fixing until the app compiles");

let verify_prompt = "You are the verification engineer for Cerebro v0.1. Other agents just wrote the app. You must make it compile and work.\n";
verify_prompt += tools_rule();
verify_prompt += contract();
verify_prompt += banned();
verify_prompt += "\nYOUR JOB (Phase 4 — Verify). Read the whole lib/ tree. Find stubs, broken imports, API mismatches, leftover counter demo.\n";
verify_prompt += "UI parallel results: " + ui_ok_count.to_string() + " succeeded, " + ui_fail.to_string() + " failed — fill any gaps those agents left.\n";
verify_prompt += "You MAY edit any project Dart file, pubspec.yaml, test/, and README.md to fix integration.\n\n";
verify_prompt += "Checklist (do the work, do not just claim it):\n";
verify_prompt += "1. flutter pub get\n";
verify_prompt += "2. Replace any remaining stub screens with minimal working implementations that match the contract.\n";
verify_prompt += "3. Ensure main.dart inits Hive then ProviderScope; app.dart themes + GoRouter; night mode actually switches ThemeData.\n";
verify_prompt += "4. flutter analyze — fix every error. Fix warnings you introduced if easy.\n";
verify_prompt += "5. flutter test — stats_calculator_test must pass. Replace the default counter widget_test with a smoke test: ";
verify_prompt += "init Hive in a temp directory via HiveService.initForTest, pump ProviderScope+CerebroApp, expect find.text('Cerebro') or Feeding button.\n";
verify_prompt += "6. grep for firebase, Fourier, notification plugins — remove if anyone added them.\n";
verify_prompt += "7. Update README.md: what v0.1 is, features, how to run (`flutter pub get` then `flutter run`), no login required, local Hive only.\n";
verify_prompt += "8. Confirm Home has five large buttons, forms save to Hive providers, history lists today, stats show g/day and one line chart.\n";
verify_prompt += "If analyze or tests fail, FIX and re-run until they pass. Do not stop with a known compile error.\n";
verify_prompt += "Return ok=true only if flutter analyze reports no errors AND flutter test passes.\n";
verify_prompt += "summary must list: files created, analyze result, test result, how to run the app.\n";

let verify = agent(verify_prompt, #{
    label: "verify",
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

let report = "# Cerebro v0.1 workflow result\n\n";
report += "- Scaffold: ok\n";
report += "- Models: ok\n";
report += "- UI agents ok: " + ui_ok_count.to_string() + " / 3\n";
if verify_ok {
    report += "- Verify: ok\n";
} else {
    report += "- Verify: FAILED or incomplete\n";
}
report += "\n## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to run\n\n";
report += "```\ncd cerebro\nflutter pub get\nflutter run\n```\n";
report += "\nWindows desktop is already configured. Use a device/emulator or `-d windows`.\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    ui_ok: ui_ok_count,
    summary: verify_summary,
    report: report_path,
});
