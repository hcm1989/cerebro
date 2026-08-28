let meta = #{
    name: "fix-predictions-history",
    description: "Fix next feeding/sleep overdue copy and History day browsing in Cerebro",
    when_to_use: "When Home labels a past estimate as next feeding/sleep, or History only shows today",
    phases: [
        #{ title: "Fix", detail: "prediction copy, History day filter, selected-day summary in parallel" },
        #{ title: "Integrate", detail: "wire screens, l10n, analyze, test, summarize" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: login, Firebase, FCM, cloud, family sharing, Fourier, ML libraries, PDF, ";
    t += "hive_generator, build_runner, riverpod_generator, new pubspec dependencies. ";
    t += "Do NOT rebuild the app. Do NOT run flutter build or flutter run. ";
    t += "Do NOT change Hive typeIds or TypeAdapter field order. ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "Comments: short and factual. Prefer clarity over cleverness. EN + PT l10n. ";
    t += "Night mode: min taps 64, home buttons 88. Keep Feeding Home label so widget_test passes.\n";
    t
}

fn contract() {
    let t = "CEREBRO — baby + mother tracker. Package: cerebro. Flutter + hive + flutter_riverpod + go_router + intl + uuid.\n";
    t += "UI: English and European Portuguese. Material 3. NightTheme. Local-only Hive. No Firebase.\n";
    t += "Hive boxes already exist: feedings, sleeps, diapers, weights, waters, notes, settings, symptoms, medications.\n";
    t += "Providers watch Hive box.watch() so lists refresh after add/update/remove. Home already watches feedingListProvider and sleepListProvider via predictionProvider.\n";
    t += "DateTimes from Hive may be UTC. Always convert with toLocal() before comparing calendar days or formatting HH:mm. ";
    t += "Clock is DateTime.now() in local timezone. Do not mix UTC and local in display or day filters.\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Match existing style. Write complete compiling Dart, not TODOs. ";
    t += "Use search_replace or write. Relative paths only. Workspace is the cerebro Flutter project at the repo root. ";
    t += "Flutter SDK may be D:\\Users\\develop\\flutter\\bin\\flutter.bat if flutter is not on PATH.\n";
    t
}

fn ownership_warn(owned) {
    let t = "YOU MAY CREATE/EDIT ONLY: ";
    t += owned;
    t += " Do not edit foreign files. Do not edit pubspec.yaml. Do not edit arb files unless listed.\n";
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

// ---------- Phase 1: parallel A / B / C ----------
phase("Fix");
log("Launching prediction, History day nav, and selected-day summary agents");

let a_prompt = "You are Agent A for Cerebro: fix next feeding / next sleep prediction logic and Home copy.\n";
a_prompt += tools_rule();
a_prompt += contract();
a_prompt += banned();
a_prompt += ownership_warn("lib/utils/predictor.dart, lib/models/next_event_prediction.dart, lib/providers/prediction_provider.dart, lib/widgets/prediction_card.dart, test/predictor_test.dart");
a_prompt += "\nYOUR JOB. FIRST read every file you own plus lib/screens/home_screen.dart, lib/utils/duration_format.dart, ";
a_prompt += "lib/utils/date_utils.dart, lib/l10n/app_localizations.dart, lib/l10n/app_en.arb, lib/l10n/app_pt.arb.\n";
a_prompt += "Do NOT edit Home, History, arb files, or Hive adapters. Use new l10n getters; if a getter is missing, call the intended name (integrator adds arb).\n\n";
a_prompt += "BUG: Home can show now=23:17 and title Próxima alimentação with Em atraso agora / Por volta das 22:46. ";
a_prompt += "A past timestamp must never be labeled as next.\n\n";
a_prompt += "PREDICTOR RULES (feeding AND sleep):\n";
a_prompt += "1. Convert timestamps with toLocal() before arithmetic that is shown as clock time. now = (now ?? DateTime.now()).toLocal().\n";
a_prompt += "2. lastEvent = most recent feeding.at (feeding) or most recent sleep end ?? start (sleep).\n";
a_prompt += "3. interval = median of recent positive intervals (last up to 8). Feeding: drop gaps that are negative or > 8 hours. ";
a_prompt += "If no intervals remain after outlier filter, fallback to the average of remaining positive gaps (including long ones if that is all you have). ";
a_prompt += "If still none, confidence none.\n";
a_prompt += "4. estimated = lastEvent + interval.\n";
a_prompt += "5. fromNow = estimated.difference(clock). Negative means overdue.\n";
a_prompt += "6. If estimated is in the past AND interval > 0, also compute nextCycleAt by repeatedly adding interval until the time is after clock (cap ~48 loops). ";
a_prompt += "Do NOT treat nextCycleAt as estimatedAt — estimatedAt stays the original (possibly past) estimate.\n";
a_prompt += "7. Keep existing confidence (sample size / IQR) so current predictor_test cases still pass: empty none; three 2h gaps high; drop >8h feeding gaps; high IQR low confidence; sleep three equal wake gaps; sleep clock fallback still rolls past typical start to tomorrow ONLY in the clock-fallback path when interval data is insufficient.\n";
a_prompt += "8. Interval-based estimates must NOT be silently rolled forward and labeled next. Past estimatedAt stays past.\n";
a_prompt += "9. Optionally add nextCycleAt DateTime? on NextEventPrediction. Keep equality/hashCode in sync. Do not break existing constructor callers.\n\n";
a_prompt += "predictionProvider MUST watch feedingListProvider and sleepListProvider so create/edit/delete of feeding or sleep rebuilds Home immediately. ";
a_prompt += "Pass DateTime.now() explicitly. Optional: a 30s Timer in a small Notifier/Provider that predictionProvider watches so overdue copy updates while Home stays mounted (IndexedStack). Do not use Flutter plugins.\n\n";
a_prompt += "PREDICTION CARD copy (PT intended; use l10n):\n";
a_prompt += "If confidence none: keep notEnoughData, no clock line.\n";
a_prompt += "If estimated is in the future (fromNow not negative):\n";
a_prompt += "  title nextFeeding / nextSleep\n";
a_prompt += "  phrase inAbout(duration) if getter exists else Daqui a {formatHoursMinutes} / In {duration}\n";
a_prompt += "  second line aroundTime(HH:mm of estimatedAt.toLocal())\n";
a_prompt += "If estimated is in the past:\n";
a_prompt += "  title overdueFeeding / overdueSleep (NEVER nextFeeding/nextSleep)\n";
a_prompt += "  phrase overdueAbout(formatHoursMinutes(now-estimated))\n";
a_prompt += "  second line expectedAtTime(HH:mm of the PAST estimated)\n";
a_prompt += "  optional third line nextCycleAround(HH:mm of nextCycleAt) when nextCycleAt is in the future\n";
a_prompt += "Never show aroundTime for a past clock. Night: keep 18+ body text.\n\n";
a_prompt += "TESTS in test/predictor_test.dart: keep existing cases. ADD:\n";
a_prompt += "- feeding last+2h estimated in the past: estimatedAt is that past time, fromNow negative, nextCycleAt is the first future last+n*interval\n";
a_prompt += "- feeding estimated in the future: fromNow positive, estimatedAt = last+interval\n";
a_prompt += "- toLocal: if last feeding is UTC equivalent of a local time, estimated clock in local matches last local + interval\n";
a_prompt += "Run flutter test test/predictor_test.dart and fix until it passes. Return ok=true only if those tests pass.\n";

let b_prompt = "You are Agent B for Cerebro: History day navigation and date-range query. History must show ANY selected day, not only today.\n";
b_prompt += tools_rule();
b_prompt += contract();
b_prompt += banned();
b_prompt += ownership_warn("lib/screens/daily_history_screen.dart, lib/models/timeline_entry.dart, lib/utils/date_utils.dart");
b_prompt += "\nYOUR JOB. FIRST read every file you own plus lib/screens/notes_list_screen.dart, lib/widgets/date_time_picker_field.dart, ";
b_prompt += "lib/widgets/empty_state.dart, lib/widgets/daily_summary_card.dart, lib/providers/daily_summary_provider.dart, ";
b_prompt += "lib/providers/theme_settings_provider.dart, lib/l10n/app_localizations.dart.\n";
b_prompt += "Do NOT edit prediction files, arb, pubspec, or DailySummaryCard (Agent C owns summary UI).\n\n";
b_prompt += "DATE HELPERS in date_utils.dart (keep existing names working):\n";
b_prompt += "- startOfLocalDay: use date.toLocal() then DateTime(y,m,d)\n";
b_prompt += "- isSameLocalDay: compare toLocal() year/month/day\n";
b_prompt += "- add endOfLocalDayExclusive(day) = startOfLocalDay(day).add(Duration(days: 1))\n";
b_prompt += "- add isInLocalDayRange(timestamp, day): localTs = timestamp.toLocal(); start = startOfLocalDay(day); end = endOfLocalDayExclusive(day); return !localTs.isBefore(start) && localTs.isBefore(end)\n";
b_prompt += "Do not break combineLocalDateAndTime / isWithinLastNLocalDays / lastNDays. They should also use toLocal() so Stats still match local calendar days.\n\n";
b_prompt += "timelineForLocalDay: filter EVERY type (Feeding, Sleep by start, Diaper, Weight, Water, Symptom, Medication) with isInLocalDayRange, NOT a hardcoded DateTime.now(). ";
b_prompt += "Do not load only today. Lists already come from Hive via providers; filter the selected day's half-open range [startOfDay, endOfDay). ";
b_prompt += "Keep reverse-chronological (newest first) unless the file already sorts otherwise. Include health items if lists are passed.\n\n";
b_prompt += "HISTORY SCREEN:\n";
b_prompt += "1. Selected-day Notifier defaults to startOfLocalDay(DateTime.now()). previous() goes back one local day with no lower bound except year 2020. ";
b_prompt += "next() goes forward one day but do not go past today (no future logging). Add select(DateTime day) that clamps to [2020-01-01, today].\n";
b_prompt += "2. Day selector row: chevron left / tappable date / chevron right. Night min tap 64. Tap the date (InkWell or TextButton) opens showDatePicker ";
b_prompt += "(firstDate 2020-01-01, lastDate today, initialDate selected). On pick, select(startOfLocalDay(picked)).\n";
b_prompt += "3. Header text: if selected day is today, show l10n.today only (Hoje). Else DateFormat.yMMMd(locale).format(day) e.g. 26 ago 2026. Centered, font 18 w600.\n";
b_prompt += "4. Build the timeline from timelineForLocalDay(selectedDay, all provider lists including symptoms and medications). Notes for that local day stay below.\n";
b_prompt += "5. Empty state when that day has no timeline entries AND no notes: EmptyState message l10n.emptyRecordsThisDay if that getter exists, else Sem registos neste dia. ";
b_prompt += "Do not use emptyHistoryHint (that says today only).\n";
b_prompt += "6. Edit still works: keep tile onTap and edit IconButton pushing /feeding?id= etc. including /symptom?id= and /medication?id=.\n";
b_prompt += "7. Do NOT add the totals card — Agent C / integrator will insert DailySummaryCard. Leave the Column as selector + Expanded list so a card can be inserted above the list later.\n";
b_prompt += "Return ok=true when yesterday and a picked past date can show that day's entries via range filter.\n";

let c_prompt = "You are Agent C for Cerebro: selected-day History summary and empty-state copy. Do not change prediction math.\n";
c_prompt += tools_rule();
c_prompt += contract();
c_prompt += banned();
c_prompt += ownership_warn("lib/providers/daily_summary_provider.dart, lib/widgets/daily_summary_card.dart, lib/models/daily_summary.dart, test/daily_summary_test.dart");
c_prompt += "\nYOUR JOB. FIRST read every file you own plus lib/screens/daily_history_screen.dart, lib/screens/home_screen.dart, ";
c_prompt += "lib/utils/date_utils.dart, lib/widgets/empty_state.dart, lib/l10n/app_localizations.dart, test/widget_test.dart.\n";
c_prompt += "Do NOT edit daily_history_screen.dart (Agent B owns it), predictor files, or arb files.\n\n";
c_prompt += "1. Keep summarizeDay(...) and dailySummaryProvider for HOME (today). Home card title stays l10n.today. ";
c_prompt += "Home may keep latestBabyKgAny for the baby weight line; do not break widget_test Portuguese nothingLoggedYet.\n";
c_prompt += "2. Add dailySummaryForDayProvider as Provider.family<DailySummary, DateTime> that watches the same list providers and calls summarizeDay for startOfLocalDay(day). ";
c_prompt += "Counts MUST be that day only: feedings that day, sleep hours starting that day, diapers that day, water that day. ";
c_prompt += "Use isSameLocalDay or isInLocalDayRange if Agent B added it; otherwise isSameLocalDay. Weight line: latestBabyKgOnDay for THAT day only (null if none that day).\n";
c_prompt += "3. DailySummaryCard: add optional String? title (default null). If title != null, use it instead of l10n.today. ";
c_prompt += "Keep existing Home usage DailySummaryCard(summary: summary) compiling. Empty hint: if title is null or equals today, keep nothingLoggedYet; ";
c_prompt += "if a custom title is passed, hide nothingLoggedYet or show a shorter empty (History will have its own EmptyState below).\n";
c_prompt += "4. Night-friendly spacing already in the card; do not shrink text.\n";
c_prompt += "5. test/daily_summary_test.dart: two feedings on day A and one on day B; summarizeDay(day A).feedingCount == 2 and day B == 1; ";
c_prompt += "sleep/diaper/water isolated per day. Use plain Dart (no Hive required) with in-memory lists. Run flutter test test/daily_summary_test.dart.\n";
c_prompt += "Return ok=true if tests pass and Home DailySummaryCard still defaults to Today.\n";

let jobs = [];
jobs.push(#{
    prompt: a_prompt,
    label: "prediction",
    capability_mode: "all",
    output_schema: status_schema,
});
jobs.push(#{
    prompt: b_prompt,
    label: "history-nav",
    capability_mode: "all",
    output_schema: status_schema,
});
jobs.push(#{
    prompt: c_prompt,
    label: "day-summary",
    capability_mode: "all",
    output_schema: status_schema,
});

let results = parallel(jobs);

let feature_ok = 0;
let feature_fail = 0;
if results != () {
    for r in results {
        if r != () && r.success == true && r.output != () && r.output.ok == true {
            feature_ok += 1;
        } else {
            feature_fail += 1;
        }
    }
}
log("Fix agents finished: ok=" + feature_ok.to_string() + " failed=" + feature_fail.to_string());

// ---------- Phase 2: Integrate ----------
phase("Integrate");
log("Wiring l10n and History summary, then analyze and test");

let integrate_prompt = "You are the integration engineer for Cerebro prediction + History-day fixes. Agents A/B/C already edited predictor, History nav, and summary.\n";
integrate_prompt += tools_rule();
integrate_prompt += contract();
integrate_prompt += banned();
integrate_prompt += "\nParallel results: " + feature_ok.to_string() + " succeeded, " + feature_fail.to_string() + " failed — fill any gaps.\n";
integrate_prompt += "You MAY edit any Dart file, arb files, tests, README.md, and lib/CONTRACT.md. Do NOT flutter build / flutter run.\n\n";
integrate_prompt += "CHECKLIST — inspect with grep/read_file then do the work:\n";
integrate_prompt += "1. Predictor: last + median interval (avg fallback); feeding drop >8h; estimated = last+interval; fromNow vs local DateTime.now(); past estimates stay past.\n";
integrate_prompt += "2. PredictionCard: future title next + Daqui a Xh Ym + Por volta das HH:mm; past title atrasada + Atrasada cerca de Xm + Prevista para as HH:mm; optional Seguinte ciclo. Never aroundTime on a past clock.\n";
integrate_prompt += "3. predictionProvider watches feeding and sleep lists so Home refreshes after create/edit/delete.\n";
integrate_prompt += "4. History: previous/next + tap date picker; default today; filter startOfLocalDay to endOfDay exclusive using toLocal(); all entry types including symptoms/medication; edit routes still work.\n";
integrate_prompt += "5. Insert DailySummaryCard into DailyHistoryScreen ABOVE the list, using dailySummaryForDayProvider(selectedDay) and title Hoje or the formatted date. Totals are that day only.\n";
integrate_prompt += "6. Empty state for a day with no records: Sem registos neste dia (emptyRecordsThisDay). Keep the summary card with zeros.\n";
integrate_prompt += "7. l10n: append to app_en.arb, app_pt.arb, AND app_pt_PT.arb. Do not remove keys. Valid JSON.\n";
integrate_prompt += "Keys and copy:\n";
integrate_prompt += "overdueFeeding: Feeding overdue / Alimentação atrasada\n";
integrate_prompt += "overdueSleep: Sleep overdue / Sono atrasado\n";
integrate_prompt += "inAbout({duration}): In {duration} / Daqui a {duration}\n";
integrate_prompt += "overdueAbout({duration}): Overdue by about {duration} / Atrasada cerca de {duration}\n";
integrate_prompt += "expectedAtTime({time}): Expected at {time} / Prevista para as {time}\n";
integrate_prompt += "nextCycleAround({time}): Next cycle around {time} / Seguinte ciclo por volta das {time}\n";
integrate_prompt += "emptyRecordsThisDay: No records on this day / Sem registos neste dia\n";
integrate_prompt += "selectDay: Select day / Escolher dia (tooltip for date tap)\n";
integrate_prompt += "Then flutter gen-l10n or flutter pub get so AppLocalizations getters exist. Replace leftover English literals in new UI.\n";
integrate_prompt += "8. date_utils toLocal() must not break stats lastNDays. startOfLocalDay(DateTime.now()) still today.\n";
integrate_prompt += "9. Night mode usable on History chevrons and date tap (min 64).\n";
integrate_prompt += "10. `flutter pub get` then `flutter analyze` — fix every error. Then `flutter test` — all tests pass. ";
integrate_prompt += "Keep widget_test Feeding / Alimentação / Ainda não há registos hoje. Extend predictor_test and daily_summary_test if missing cases.\n";
integrate_prompt += "11. grep firebase / hive_generator — remove if added. CONTRACT.md: short note that next feeding/sleep past estimates are overdue not next, and History is any selected local day.\n";
integrate_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
integrate_prompt += "Return ok=true only if flutter analyze has no errors AND flutter test passes.\n";
integrate_prompt += "summary MUST include: (a) list of changed files, (b) analyze result, (c) test result, ";
integrate_prompt += "(d) how to test manually the five cases: overdue feeding, future feeding, History yesterday, date picker, today default.\n";

let verify = agent(integrate_prompt, #{
    label: "integrate",
    capability_mode: "all",
    output_schema: status_schema,
});

let verify_ok = false;
let verify_summary = "Integrate agent did not return a usable result.";
if verify != () && verify.success == true && verify.output != () {
    if verify.output.ok == true {
        verify_ok = true;
    }
    if verify.output.summary != () {
        verify_summary = verify.output.summary;
    }
}

let report = "# Cerebro prediction + History day workflow result\n\n";
if verify_ok {
    report += "- Integrate: ok\n";
} else {
    report += "- Integrate: FAILED or incomplete\n";
}
report += "- Feature agents ok/fail: " + feature_ok.to_string() + "/" + feature_fail.to_string() + "\n\n";
report += "## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to test\n\n";
report += "1. Create feedings so estimated time is in the past — Home says atrasada, not próxima às HH:mm in the past\n";
report += "2. Create feedings so estimated time is in the future — Daqui a Xh · por volta das HH:mm\n";
report += "3. History: go to yesterday and a past date — see those days entries\n";
report += "4. Date picker jumps to a specific day\n";
report += "5. Today still works as default\n";
report += "Do not rebuild the APK; hot restart / flutter test is enough.\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    summary: verify_summary,
    report: report_path,
});
