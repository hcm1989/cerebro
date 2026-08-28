let meta = #{
    name: "edit-entry-datetime",
    description: "Add edit date/time for existing Feeding, Sleep, Diaper, Weight, and Water entries in Cerebro",
    when_to_use: "When users cannot change the date or time of existing Hive tracker entries",
    phases: [
        #{ title: "Models", detail: "Ensure date/time fields stay mutable and persisted" },
        #{ title: "Save logic", detail: "Update-by-id in Riverpod notifiers, no duplicates" },
        #{ title: "Edit UI", detail: "Shared pickers and edit mode on each form" },
        #{ title: "History", detail: "Open Edit from History and refresh after save" },
        #{ title: "Integrate", detail: "Compile, test, and document how to verify" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: login, Firebase, cloud, notifications, Fourier, ML libraries, ";
    t += "hive_generator, build_runner, riverpod_generator, new pubspec dependencies. ";
    t += "Do NOT rebuild the app. Do NOT remove create flows. Do NOT break statistics. ";
    t += "Do NOT change Hive typeIds or TypeAdapter field order (that corrupts existing boxes). ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "Comments: short and factual. Prefer clarity over cleverness. ";
    t
}

fn contract() {
    let t = "CEREBRO — baby + mother tracker. Package: cerebro. Flutter + hive + flutter_riverpod + go_router + intl + uuid.\n";
    t += "UI language: English and European Portuguese. Keep Material 3. Night mode uses NightTheme; min taps 64 at night, home buttons 88.\n\n";
    t += "Hive typeIds: Feeding 0, SleepSession 1, Diaper 2, WeightEntry 3, WaterEntry 4, Note 5.\n";
    t += "Boxes: feedings, sleeps, diapers, weights, waters, notes, settings.\n\n";
    t += "Models (already exist; DateTime fields must remain editable via copyWith and persisted by adapters):\n";
    t += "- Feeding: id, kind breast|bottle, side left|right|both|none, durationSeconds, quantityMl?, at DateTime, notes\n";
    t += "- SleepSession: id, start DateTime, end DateTime? (null = in progress), quality 1-5?, notes. Duration is a getter: (end ?? now) - start.\n";
    t += "- Diaper: id, kind wet|dirty|both, at DateTime\n";
    t += "- WeightEntry: id, kg, subject baby|mother, date DateTime (store local midnight; time optional)\n";
    t += "- WaterEntry: id, ml, at DateTime\n\n";
    t += "Providers already have add/update/remove. update MUST put the same Hive key (entry.id) and must not mint a new id.\n";
    t += "Lists are sorted newest-first and watch the Hive box, so Home / History / Stats refresh after put.\n";
    t += "Create routes today: /feeding /sleep /diaper /weight /water (no id). History is /history and currently lists TODAY only.\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Match existing code style. Write complete compiling Dart, not TODOs. ";
    t += "Use search_replace or write. Relative paths only. Workspace is the cerebro Flutter project at the repo root.\n";
    t
}

fn ownership_warn(owned) {
    let t = "YOU MAY CREATE/EDIT ONLY: ";
    t += owned;
    t += " Do not edit foreign files. Do not edit pubspec.yaml.\n";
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

// ---------- Phase 1: Models ----------
phase("Models");
log("Checking models and date helpers for editable persisted date/time");

let models_prompt = "You are extending Cerebro models so existing entries can have their date/time edited.\n";
models_prompt += tools_rule();
models_prompt += contract();
models_prompt += banned();
models_prompt += ownership_warn("lib/models/feeding.dart, lib/models/sleep_session.dart, lib/models/diaper.dart, lib/models/weight_entry.dart, lib/models/water_entry.dart, lib/utils/date_utils.dart, lib/CONTRACT.md");
models_prompt += "\nYOUR JOB. FIRST read every file you own plus lib/services/hive_service.dart (do not edit HiveService).\n";
models_prompt += "Goal: date/time fields stay mutable via copyWith and persist through existing TypeAdapters. Same id after edit.\n";
models_prompt += "Rules:\n";
models_prompt += "1. Do NOT change typeIds or adapter read/write field order. Existing user data must keep loading.\n";
models_prompt += "2. Keep copyWith on every model. Feeding.at, Diaper.at, WaterEntry.at, WeightEntry.date, SleepSession.start/end must be overridable.\n";
models_prompt += "3. SleepSession.copyWith currently uses `end: end ?? this.end`, so you cannot set end back to null. ";
models_prompt += "Fix with an Object? sentinel (e.g. const _unset = Object(); end = _unset; identical(end, _unset) ? this.end : end as DateTime?). ";
models_prompt += "Do not break callers that pass end: someDateTime.\n";
models_prompt += "4. Add a pure-Dart helper in date_utils.dart: ";
models_prompt += "`DateTime combineLocalDateAndTime(DateTime date, int hour, int minute)` returning DateTime(year,month,day,hour,minute). ";
models_prompt += "Keep existing isSameLocalDay / startOfLocalDay / lastNDays.\n";
models_prompt += "5. Weight date remains date-only local midnight conceptually; do not add a new persisted time field.\n";
models_prompt += "6. CONTRACT.md: add a short 'Edit existing entries' section: forms accept optional query id; save calls notifier.update with the same id; ";
models_prompt += "Sleep duration is derived; Weight date is local midnight. Do not delete v0.1/v0.2 APIs.\n";
models_prompt += "If models already persist DateTime correctly, leave adapters untouched. Do not invent new Hive fields.\n";
models_prompt += "Return ok=true when copyWith can change date/time, Sleep end can be cleared, and combineLocalDateAndTime exists.\n";

let models_agent = agent(models_prompt, #{
    label: "models",
    capability_mode: "all",
    output_schema: status_schema,
});

if models_agent == () || models_agent.success != true {
    log("Models agent failed — later agents must still inspect models and fill gaps");
} else {
    log("Models phase finished");
}

// ---------- Phase 2: Save logic ----------
phase("Save logic");
log("Hardening update-by-id on list notifiers");

let save_prompt = "You are implementing Cerebro save/update logic so editing an entry updates the existing Hive record.\n";
save_prompt += tools_rule();
save_prompt += contract();
save_prompt += banned();
save_prompt += ownership_warn("lib/providers/feeding_provider.dart, lib/providers/sleep_provider.dart, lib/providers/diaper_provider.dart, lib/providers/weight_provider.dart, lib/providers/water_provider.dart, test/entry_update_test.dart");
save_prompt += "\nYOUR JOB. FIRST read every file you own, lib/models/*.dart, lib/providers/hive_providers.dart, lib/utils/date_utils.dart, test/widget_test.dart.\n";
save_prompt += "Keep add() and remove() working. Focus on update():\n";
save_prompt += "1. update(entry) must `_box.put(entry.id, entry)` using the existing id. Never call uuid. Never put a new key.\n";
save_prompt += "2. If entry.id is empty OR the box does not contain that key, do not insert a duplicate. No-op (or return) instead of put.\n";
save_prompt += "3. WeightListNotifier.update must keep `date: startOfLocalDay(entry.date)` like add() already does.\n";
save_prompt += "4. SleepListNotifier.update: persist start and end as given. Duration is a model getter — do not store duration. ";
save_prompt += "Do not auto-close other in-progress sleeps unless the updated session itself has end == null (only one in-progress allowed). ";
save_prompt += "If update makes this session in-progress, close other in-progress sessions by setting their end to DateTime.now(), same as add().\n";
save_prompt += "5. Hive box.watch() already refreshes notifier state; do not add new providers. Home/History/Stats already watch these lists.\n";
save_prompt += "6. Write test/entry_update_test.dart using HiveService.initForTest like widget_test.dart. Cover:\n";
save_prompt += "   - Feeding: add, then update.at to another DateTime, same id, box.length == 1, value.at equals new time.\n";
save_prompt += "   - Sleep: add completed session, update start and end, duration matches end-start, still one record.\n";
save_prompt += "   - Diaper, Water: update.at keeps id.\n";
save_prompt += "   - Weight: update.date is stored as local midnight; same id.\n";
save_prompt += "   - update with unknown id does not create a row.\n";
save_prompt += "Use ProviderContainer with the real notifiers. Close Hive in tearDown. Run `flutter test test/entry_update_test.dart` and fix until it passes.\n";
save_prompt += "Do not edit screens, router, or arb files. Return ok=true only if tests pass.\n";

let save_agent = agent(save_prompt, #{
    label: "save-logic",
    capability_mode: "all",
    output_schema: status_schema,
});

if save_agent == () || save_agent.success != true {
    log("Save-logic agent failed — integrator will need to fill provider update gaps");
} else {
    log("Save-logic phase finished");
}

// ---------- Phase 3: Edit UI ----------
phase("Edit UI");
log("Adding shared date/time pickers and edit mode on each form");

let ui_prompt = "You are implementing Cerebro edit UI so each entry type can change date and/or time.\n";
ui_prompt += tools_rule();
ui_prompt += contract();
ui_prompt += banned();
ui_prompt += ownership_warn("lib/widgets/date_time_picker_field.dart, lib/screens/feeding_form_screen.dart, lib/screens/sleep_form_screen.dart, lib/screens/diaper_form_screen.dart, lib/screens/weight_form_screen.dart, lib/screens/water_form_screen.dart, lib/l10n/app_en.arb, lib/l10n/app_pt.arb, lib/l10n/app_pt_PT.arb");
ui_prompt += "\nYOUR JOB. FIRST read every form screen, lib/widgets/large_action_button.dart, lib/utils/date_utils.dart, ";
ui_prompt += "lib/providers/theme_settings_provider.dart, the three arb files, and lib/l10n/app_localizations.dart.\n";
ui_prompt += "Router is NOT yours — forms will be opened with query `?id=<uuid>` later. Accept `String? entryId` on each form constructor (default null).\n\n";
ui_prompt += "SHARED WIDGET lib/widgets/date_time_picker_field.dart:\n";
ui_prompt += "Public DateTimePickerField({required label, required DateTime value, required ValueChanged<DateTime> onChanged, bool dateOnly = false}).\n";
ui_prompt += "Large outlined button (minHeight 56, 64 if themeSettingsProvider.nightMode). Font size 18. ";
ui_prompt += "On press: showDatePicker (firstDate 2020, lastDate now+1 day). If !dateOnly, then showTimePicker. ";
ui_prompt += "Combine with combineLocalDateAndTime if it exists, else DateTime(y,m,d,h,min). dateOnly keeps startOfLocalDay. ";
ui_prompt += "Display with intl DateFormat.yMMMd(locale) or yMMMd.add_jm(). Works in light, dark, and night theme.\n\n";
ui_prompt += "ALL FIVE FORMS:\n";
ui_prompt += "- Constructor: `const XxxFormScreen({super.key, this.entryId}); final String? entryId;`\n";
ui_prompt += "- If entryId != null, look up the record from the matching list provider (watch or read). If missing, pop or show a short error and leave.\n";
ui_prompt += "- Prefill every field from the existing record, including date/time.\n";
ui_prompt += "- AppBar title: existing l10n type name when creating; use new l10n.editEntry (or edit) when editing.\n";
ui_prompt += "- AppBar: include a Cancel TextButton (l10n.cancel) that pops without saving. Back also discards (do not autosave).\n";
ui_prompt += "- Save: if editing, notifier.update(...) with the SAME id; if creating, keep existing add(...) flow. Then pop (or go('/')).\n";
ui_prompt += "- Clear Save / Cancel. LargeActionButton for Save. Do not create a duplicate record.\n\n";
ui_prompt += "PER TYPE:\n";
ui_prompt += "Feeding: editable date+time via DateTimePickerField (create currently uses DateTime.now() at save — when creating, default _at to now but show the picker so it is editable). Keep kind, side, duration, quantity, notes. Save uses _at.\n";
ui_prompt += "Sleep: start AND end date/time pickers. On create, keep Start now / End now / log completed. On edit, HIDE those quick-log actions; show start picker; ";
ui_prompt += "if session is in progress, allow leaving end null OR setting an end (completes it); if completed, both start and end required. ";
ui_prompt += "Validate end.isAfter(start) when end != null. Duration is the model getter — do not store it. Keep quality and notes.\n";
ui_prompt += "Diaper: CREATE stays one-tap save-now chips. EDIT shows kind chips (preselected) + DateTimePickerField + Save/Cancel. Do not one-tap-save in edit mode.\n";
ui_prompt += "Weight: already has a date picker. In edit, prefill kg/subject/date. Date only (dateOnly: true). Time optional — do not add a persisted time.\n";
ui_prompt += "Water: CREATE keeps quick-add chips that save immediately with DateTime.now(). EDIT hides instant quick-add; prefill ml + DateTimePickerField + Save/Cancel.\n\n";
ui_prompt += "L10N: append to ALL THREE arb files (en, pt, pt_PT). Do not remove existing keys. Valid JSON.\n";
ui_prompt += "Keys: edit = Edit / Editar; cancel = Cancel / Cancelar; time = Time / Hora; ";
ui_prompt += "editEntry = Edit entry / Editar registo; dateAndTime = Date and time / Data e hora.\n";
ui_prompt += "If generated AppLocalizations getters are missing until flutter gen-l10n, still call the intended getters; integrator will regenerate.\n";
ui_prompt += "Do not edit router, history, providers, tests, pubspec. Return ok=true when all five forms can edit date/time and save via update.\n";

let ui_agent = agent(ui_prompt, #{
    label: "edit-ui",
    capability_mode: "all",
    output_schema: status_schema,
});

if ui_agent == () || ui_agent.success != true {
    log("Edit-UI agent failed — integrator will need to add form edit mode");
} else {
    log("Edit-UI phase finished");
}

// ---------- Phase 4: History wiring ----------
phase("History");
log("Wiring History (and routes) to open Edit and show updated data");

let history_prompt = "You are wiring Cerebro History so the user can edit an existing entry, including its date/time.\n";
history_prompt += tools_rule();
history_prompt += contract();
history_prompt += banned();
history_prompt += ownership_warn("lib/screens/daily_history_screen.dart, lib/router/app_router.dart, lib/screens/home_screen.dart");
history_prompt += "\nYOUR JOB. FIRST read those files, lib/models/timeline_entry.dart, every form screen constructor, ";
history_prompt += "lib/screens/notes_list_screen.dart (day chevrons pattern), lib/l10n/app_localizations.dart.\n";
history_prompt += "Forms should already take optional `String? entryId`. If a form still has no entryId, add that constructor param in the form file ";
history_prompt += "(minimal change) so routes compile — prefer not rewriting whole forms.\n\n";
history_prompt += "ROUTES (app_router.dart): keep create paths `/feeding` `/sleep` `/diaper` `/weight` `/water`. ";
history_prompt += "Pass `entryId: state.uri.queryParameters['id']` into each form (null when absent). ";
history_prompt += "Home create buttons stay `context.push('/feeding')` etc. Do not break shell tabs.\n\n";
history_prompt += "HISTORY:\n";
history_prompt += "1. Day navigation like NotesListScreen: previous/next local day (do not go past today). Filter timeline + notes by that day. ";
history_prompt += "This is required so an entry whose date was moved off today remains findable.\n";
history_prompt += "2. Each timeline tile is tappable (and show a clear edit IconButton tooltip l10n.edit if that getter exists, else Icons.edit). ";
history_prompt += "Night: minTileHeight 64. Open:\n";
history_prompt += "   Feeding -> context.push('/feeding?id=' + feeding.id)\n";
history_prompt += "   Sleep -> /sleep?id=\n";
history_prompt += "   Diaper -> /diaper?id=\n";
history_prompt += "   Weight -> /weight?id=\n";
history_prompt += "   Water -> /water?id=\n";
history_prompt += "3. After save the form pops; providers watch Hive so the list refreshes. Do not add a new provider.\n";
history_prompt += "4. Keep EmptyState when that day has no entries. Keep add-note action.\n";
history_prompt += "5. Do not require a separate detail screen — Edit is the form in edit mode.\n";
history_prompt += "Do not change stats math. Return ok=true when tapping a history row opens the matching form with that id.\n";

let history_agent = agent(history_prompt, #{
    label: "history-wire",
    capability_mode: "all",
    output_schema: status_schema,
});

if history_agent == () || history_agent.success != true {
    log("History agent failed — integrator will wire routes and taps");
} else {
    log("History phase finished");
}

// ---------- Phase 5: Integrate ----------
phase("Integrate");
log("Fixing compile errors, running analyze/tests, summarizing");

let integrate_prompt = "You are the integration engineer for Cerebro edit-date/time. Four agents already changed models, providers, forms, and History.\n";
integrate_prompt += tools_rule();
integrate_prompt += contract();
integrate_prompt += banned();
integrate_prompt += "\nYou MAY edit any Dart file, arb files, tests, README.md, and lib/CONTRACT.md. Fill gaps the earlier agents left.\n\n";
integrate_prompt += "CHECKLIST — inspect with grep/read_file then do the work:\n";
integrate_prompt += "1. Models: Feeding.at, Sleep start/end, Diaper.at, Weight.date, Water.at editable via copyWith; adapters field order unchanged.\n";
integrate_prompt += "2. Providers: update(id) overwrites Hive key; empty/unknown id does not insert; Weight date midnight; lists still watched.\n";
integrate_prompt += "3. DateTimePickerField exists; night-friendly sizes; date+time or dateOnly.\n";
integrate_prompt += "4. Each form accepts entryId; edit prefill; Save calls update; Cancel/back discards; create flows still work.\n";
integrate_prompt += "   Feeding: date+time. Sleep: start and end. Diaper edit: date+time. Weight: date. Water edit: date+time.\n";
integrate_prompt += "5. Router passes query id. History tiles open Edit. History can change day so moved entries remain visible.\n";
integrate_prompt += "6. l10n keys edit, cancel, time, editEntry, dateAndTime in app_en.arb, app_pt.arb, app_pt_PT.arb. Run flutter gen-l10n if needed (flutter pub get).\n";
integrate_prompt += "7. dailySummaryProvider / statsProvider / periodStatsProvider still watch the list providers — confirm no broken imports.\n";
integrate_prompt += "8. `flutter pub get` then `flutter analyze` — fix every error. Then `flutter test` — all tests pass. Add or fix test/entry_update_test.dart if missing.\n";
integrate_prompt += "9. grep firebase / hive_generator — remove if added. Do not bump pubspec deps.\n";
integrate_prompt += "10. README.md: short 'Edit an entry' how-to: create -> History -> tap entry -> change date/time -> Save -> confirm list and Home/Stats.\n";
integrate_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
integrate_prompt += "Return ok=true only if flutter analyze has no errors AND flutter test passes.\n";
integrate_prompt += "summary MUST include: (a) list of changed files, (b) analyze result, (c) test result, ";
integrate_prompt += "(d) how to test manually: create entry, open History, edit date/time, save, confirm UI and Hive updated.\n";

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

let report = "# Cerebro edit date/time workflow result\n\n";
if verify_ok {
    report += "- Integrate: ok\n";
} else {
    report += "- Integrate: FAILED or incomplete\n";
}
report += "\n## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to test\n\n";
report += "1. `flutter pub get` then `flutter run`\n";
report += "2. Home: create a Feeding, Sleep (completed), Diaper, Weight, and Water entry\n";
report += "3. Open History, tap an entry (Edit)\n";
report += "4. Change date and/or time, tap Save (Cancel must discard)\n";
report += "5. Confirm History shows the new time (switch day if you changed the date)\n";
report += "6. Confirm Home summary and Stats still match; no duplicate rows\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    summary: verify_summary,
    report: report_path,
});
