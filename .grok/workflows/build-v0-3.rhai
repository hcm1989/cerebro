let meta = #{
    name: "build-v0-3",
    description: "Extend Cerebro with symptoms, medication, reminders, and local notifications",
    when_to_use: "Implement Cerebro v0.3 health tracking and smart helpers on the working v0.2 app",
    phases: [
        #{ title: "Contract", detail: "v0.3 contract, l10n keys, notification packages" },
        #{ title: "Features", detail: "models/CRUD, predictions, reminder engine in parallel" },
        #{ title: "Health UI", detail: "symptom/medication forms, Health list, History timeline" },
        #{ title: "Home", detail: "reminder cards, settings toggles, routes" },
        #{ title: "Integrate", detail: "compile, test, document how to verify" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: login, Firebase, FCM, cloud, family sharing, Fourier, ML libraries, ";
    t += "PDF, milestones, vaccines, hive_generator, build_runner, riverpod_generator. ";
    t += "Do NOT rebuild v0.1/v0.2 models, forms, Home, Stats, Notes, or Hive boxes from scratch. Extend. ";
    t += "KEEP existing Predictor.nextFeeding / nextSleep math unless a test requires a tiny fix. ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "Comments: short and factual. Prefer clarity over cleverness. EN + PT l10n. ";
    t
}

fn contract() {
    let t = "CEREBRO v0.3 CONTRACT — extend v0.2, do not replace it.\n";
    t += "Package: cerebro. App title: Cerebro. Stack: Flutter, hive, flutter_riverpod, go_router, ";
    t += "fl_chart, intl, uuid, Material 3, PLUS flutter_local_notifications + timezone + flutter_timezone.\n";
    t += "Night: min taps 64, home buttons 88, near-black NightTheme. Keep Feeding/Sleep/Diaper Home colors.\n\n";
    t += "KEEP typeIds 0-5 and boxes feedings/sleeps/diapers/weights/waters/notes/settings.\n";
    t += "NEW: Symptom typeId=6 box symptoms; Medication typeId=7 box medications.\n";
    t += "Symptom: id String, kind SymptomKind fever|colic|other, temperatureC double?, notes String, at DateTime.\n";
    t += "Medication: id String, name String, dose double, unit DoseUnit ml|mg|drops, reason String, ";
    t += "at DateTime, nextDoseAt DateTime?, notes String.\n";
    t += "TimelineEntry (not persisted) also wraps Symptom and Medication.\n\n";
    t += "KEEP settings keys themeMode, nightMode, locale. ADD (settings box, string/bool/int/double):\n";
    t += "feedingReminderEnabled (bool, default true for ON-SCREEN only), feedingReminderHours (double, default 3),\n";
    t += "weighReminderEnabled (bool, default true), weighReminderDays (int, default 7),\n";
    t += "notificationsEnabled (bool, default false until user enables), quietHoursStart (int 22), quietHoursEnd (int 7),\n";
    t += "reminderSnoozeUntil (ISO DateTime string, optional).\n\n";
    t += "KEEP all v0.1/v0.2 routes. ADD: /health HealthListScreen, /symptom SymptomFormScreen, ";
    t += "/medication MedicationFormScreen, /settings ReminderSettingsScreen. Optional query id on forms for edit.\n";
    t += "Do NOT add a fifth bottom-nav tab (crowded). Health is a Home button + pushed /health. ";
    t += "History timeline includes symptoms and medications.\n\n";
    t += "KEEP Predictor.nextFeeding / nextSleep / predictionProvider / PredictionCard. ";
    t += "v0.3 only adds a clock-time phrase when confidence != none (Around 14:30) plus existing usually/roughly text.\n";
    t += "NEW: ReminderEngine.evaluate(...) -> List<AppReminder>; reminderListProvider; NotificationService.\n";
    t += "AppReminder { id, kind feedingDue|weighBaby|medicationDue, titleKey or message, at DateTime? }.\n";
    t += "Dismiss/snooze: snooze all on-screen reminders until now+30min via reminderSnoozeUntil. ";
    t += "Dismiss hides until the underlying event changes (store dismissedFeedingId / dismissedWeightId in settings).\n";
    t += "Notifications: feeding interval (if enabled) and medication nextDoseAt. Quiet hours 22:00-07:00 skip feeding/weigh ";
    t += "OS alerts; medication still fires. No FCM.\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Match existing style (hand-written adapters, Notifier providers, ConsumerWidget). ";
    t += "Write complete compiling Dart, not TODOs. Use search_replace or write. Relative paths only. ";
    t += "Workspace is the cerebro Flutter project at the repo root.\n";
    t
}

fn ownership_warn(owned) {
    let t = "YOU MAY CREATE/EDIT ONLY: ";
    t += owned;
    t += " If a needed type lives in a file you do not own, wait — do not edit foreign files. ";
    t += "Do not edit arb files unless you own them. Do not edit README.md unless you own it.\n";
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
log("Writing v0.3 contract, l10n keys, and notification packages");

let contract_prompt = "You are updating Cerebro from v0.2 to v0.3. Phase 1 — contract, l10n, pubspec only.\n";
contract_prompt += tools_rule();
contract_prompt += contract();
contract_prompt += banned();
contract_prompt += "\nYOUR JOB: FIRST read lib/CONTRACT.md, lib/l10n/app_en.arb, app_pt.arb, app_pt_PT.arb, pubspec.yaml.\n";
contract_prompt += "YOU OWN ONLY: lib/CONTRACT.md, lib/l10n/app_en.arb, lib/l10n/app_pt.arb, lib/l10n/app_pt_PT.arb, pubspec.yaml\n";
contract_prompt += "Replace CONTRACT.md with the v0.3 contract (keep every v0.1 and v0.2 API listed as still required, then add v0.3).\n";
contract_prompt += "Do NOT edit Dart screens. Do NOT remove existing arb keys. Keep valid JSON.\n\n";
contract_prompt += "pubspec.yaml: ADD dependencies by editing YAML (do not invent unrelated packages):\n";
contract_prompt += "  flutter_local_notifications: ^19.0.0\n";
contract_prompt += "  timezone: ^0.10.0\n";
contract_prompt += "  flutter_timezone: ^4.1.0\n";
contract_prompt += "If those version constraints fail later, integrator will `flutter pub add`. Keep existing deps.\n";
contract_prompt += "Change the v0.2 line 'Do not add new pubspec dependencies' / 'notifications' out-of-scope so v0.3 allows local notifications only.\n\n";
contract_prompt += "Append these keys to ALL THREE arb files. English in app_en.arb; European Portuguese in app_pt.arb and app_pt_PT.arb.\n";
contract_prompt += "health, symptom, medication, symptoms, medications, fever, colic, otherSymptom, ";
contract_prompt += "temperatureC, dose, unitMl, unitMg, unitDrops, reason, nextDoseOptional, addSymptom, addMedication, ";
contract_prompt += "hoursSinceLastFeeding, timeToWeighBaby, medicationDue, dismiss, snooze, snoozeThirtyMin, ";
contract_prompt += "reminders, reminderSettings, feedingReminder, feedingReminderHours, weighReminder, weighReminderDays, ";
contract_prompt += "enableNotifications, quietHours, aroundTime, emptyHealthHint, delete, confirmDelete, ";
contract_prompt += "errorMedicationName, errorDose, errorTemperature, hoursValue, daysValue.\n";
contract_prompt += "hoursSinceLastFeeding takes {hours} String: EN 'It has been {hours} since the last feeding' / ";
contract_prompt += "PT 'Passaram {hours} desde a última alimentação'.\n";
contract_prompt += "aroundTime takes {time} String: EN 'Around {time}' / PT 'Por volta das {time}'.\n";
contract_prompt += "hoursValue takes {hours} String e.g. '3 h'. daysValue takes {days} String e.g. '7 days' / '7 dias'.\n";
contract_prompt += "timeToWeighBaby: EN 'Time to weigh the baby' / PT 'Hora de pesar o bebé'.\n";
contract_prompt += "emptyHealthHint: EN 'No symptoms or medications this day.' / PT 'Sem sintomas nem medicamentos neste dia.'\n";
contract_prompt += "enableNotifications: EN 'Local notifications' / PT 'Notificações locais'.\n";
contract_prompt += "quietHours: EN 'Quiet hours (22:00–07:00)' / PT 'Horas de silêncio (22:00–07:00)'.\n";
contract_prompt += "otherSymptom: Other / Outro. unitDrops: drops / gotas. confirmDelete: Delete this entry? / Eliminar este registo?\n";
contract_prompt += "feedingReminderHours: Feeding reminder after (hours) / Lembrete de alimentação após (horas).\n";
contract_prompt += "weighReminderDays: Weigh reminder after (days) / Lembrete de peso após (dias).\n";
contract_prompt += "Return ok=true only after CONTRACT.md is v0.3, the three arb files contain the new keys, and pubspec lists the three packages.\n";

let contract_agent = agent(contract_prompt, #{
    label: "contract-l10n",
    capability_mode: "all",
    output_schema: status_schema,
});

if contract_agent == () || contract_agent.success != true {
    log("Contract agent failed — feature agents still have the inline contract");
} else {
    log("Contract phase finished");
}

// ---------- Phase 2: Parallel A, C, D ----------
phase("Features");
log("Launching models/CRUD, prediction UI, and reminder engine in parallel");

let a_prompt = "You are Agent A for Cerebro v0.3: Symptom + Medication Hive models and CRUD. No UI screens.\n";
a_prompt += tools_rule();
a_prompt += contract();
a_prompt += banned();
a_prompt += ownership_warn("lib/models/symptom.dart, lib/models/medication.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart, lib/providers/symptom_provider.dart, lib/providers/medication_provider.dart, test/health_crud_test.dart");
a_prompt += "\nYOUR JOB. FIRST read lib/models/feeding.dart (adapter style), lib/models/note.dart, ";
a_prompt += "lib/providers/feeding_provider.dart, lib/services/hive_service.dart, hive_boxes.dart, hive_providers.dart, test/entry_update_test.dart.\n";
a_prompt += "Implement Symptom + SymptomKind + SymptomAdapter typeId 6; Medication + DoseUnit + MedicationAdapter typeId 7. ";
a_prompt += "Match FeedingAdapter style: const constructor, copyWith, ==, hashCode, read/write in a STABLE field order.\n";
a_prompt += "Symptom fields in write order: id, kind (byte index), temperatureC (write nullable), notes, at.\n";
a_prompt += "Medication write order: id, name, dose, unit (byte), reason, at, nextDoseAt (nullable DateTime), notes.\n";
a_prompt += "HiveService: register 6 and 7, add symptomsBox='symptoms' and medicationsBox='medications' to boxNames, openBox, include in initForTest. Do not break existing boxes.\n";
a_prompt += "HiveBoxes.symptoms / medications. hive_providers symptomBoxProvider / medicationBoxProvider.\n";
a_prompt += "SymptomListNotifier and MedicationListNotifier like FeedingListNotifier: watch box, newest-at first, add/update/remove, uuid v4. ";
a_prompt += "update: empty or unknown id must NOT insert. Names: symptomListProvider, medicationListProvider.\n";
a_prompt += "test/health_crud_test.dart with HiveService.initForTest: add+update same id; unknown id no insert; temperatureC optional; nextDoseAt optional.\n";
a_prompt += "Run `flutter test test/health_crud_test.dart` using D:\\Users\\develop\\flutter\\bin\\flutter.bat if `flutter` is not on PATH.\n";
a_prompt += "Do not edit screens, router, arb, pubspec, predictor. Return ok=true if tests pass.\n";

let c_prompt = "You are Agent C for Cerebro v0.3: next feeding/sleep prediction display. Do NOT invent a new algorithm.\n";
c_prompt += tools_rule();
c_prompt += contract();
c_prompt += banned();
c_prompt += ownership_warn("lib/widgets/prediction_card.dart, lib/models/next_event_prediction.dart");
c_prompt += "\nYOUR JOB. FIRST read lib/widgets/prediction_card.dart, lib/utils/predictor.dart, ";
c_prompt += "lib/models/next_event_prediction.dart, lib/providers/prediction_provider.dart, test/predictor_test.dart, lib/l10n/app_localizations.dart.\n";
c_prompt += "KEEP Predictor.nextFeeding / nextSleep exactly as-is (last-8 median, drop >8h feeding gaps). Do not edit predictor.dart or tests.\n";
c_prompt += "EXTEND PredictionCard copy: when confidence != none, show existing usuallyIn/roughlyIn/overdueNow AND a second line with clock time ";
c_prompt += "using DateFormat.Hm(locale).format(estimatedAt) and l10n.aroundTime(time) if that getter exists, else English 'Around {time}'.\n";
c_prompt += "If confidence is none, keep the friendly notEnoughData empty phrase — no fake clock.\n";
c_prompt += "Night-friendly: keep large body text (18+). Do not edit Home (Agent E wires nothing extra if PredictionCard already sits on Home).\n";
c_prompt += "Do not edit predictor tests. Return ok=true when PredictionCard shows Around HH:mm for real predictions.\n";

let d_prompt = "You are Agent D for Cerebro v0.3: reminder engine + local notifications. No Home UI.\n";
d_prompt += tools_rule();
d_prompt += contract();
d_prompt += banned();
d_prompt += ownership_warn("lib/models/reminder.dart, lib/models/reminder_settings.dart, lib/utils/reminder_engine.dart, lib/services/notification_service.dart, lib/providers/reminder_settings_provider.dart, lib/providers/reminder_provider.dart, lib/services/hive_service.dart, test/reminder_engine_test.dart, android/app/src/main/AndroidManifest.xml, android/app/build.gradle.kts, ios/Runner/Info.plist");
d_prompt += "\nYOUR JOB. FIRST read lib/providers/theme_settings_provider.dart, lib/services/hive_service.dart, ";
d_prompt += "lib/models/feeding.dart, weight_entry.dart, lib/utils/date_utils.dart, android/app/src/main/AndroidManifest.xml, android/app/build.gradle.kts.\n";
d_prompt += "You MAY add HiveService settings key CONSTANTS only (feedingReminderEnabled etc.) — do not change adapters or boxes. ";
d_prompt += "If Agent A already edited hive_service.dart, add keys without reverting typeId 6/7 registration.\n\n";
d_prompt += "ReminderSettings: feedingReminderEnabled default true, feedingReminderHours 3.0, weighReminderEnabled true, ";
d_prompt += "weighReminderDays 7, notificationsEnabled false, quietHoursStart 22, quietHoursEnd 7, plus snoozeUntil DateTime? and ";
d_prompt += "dismissedFeedingAtMillis int?, dismissedWeightDateMillis int?. Persist in settings box.\n";
d_prompt += "reminderSettingsProvider Notifier with setters for each toggle and snoozeThirtyMinutes() / dismissFeeding() / dismissWeigh().\n\n";
d_prompt += "ReminderEngine is PURE DART (no Flutter plugins). AppReminder { id, kind, hoursLabel or relatedId }. Kinds: feedingDue, weighBaby, medicationDue.\n";
d_prompt += "evaluate({feedings, babyWeights, medications, settings, now}):\n";
d_prompt += "- feedingDue if enabled and last feeding age >= feedingReminderHours (use newest Feeding.at). Skip if snoozed or dismissed for that same last.at.\n";
d_prompt += "- weighBaby if enabled and last baby WeightEntry.date older than weighReminderDays local days. Skip if snoozed/dismissed for that date.\n";
d_prompt += "- medicationDue if any Medication.nextDoseAt != null and nextDoseAt <= now (or within 1 min). One reminder per medication id.\n";
d_prompt += "If snoozeUntil is in the future, return empty for feedingDue and weighBaby (medicationDue still returns).\n";
d_prompt += "test/reminder_engine_test.dart: 3h feeding gap fires; 2h does not; snooze suppresses feeding; weigh after 7 days; medication due; quiet hours are NOT engine logic (NotificationService).\n";
d_prompt += "Run those tests with D:\\Users\\develop\\flutter\\bin\\flutter.bat if needed.\n\n";
d_prompt += "NotificationService: wrap flutter_local_notifications. init() is safe to call from tests? NO — never auto-init in provider build. ";
d_prompt += "Expose init(), requestPermission(), scheduleFeedingReminder(DateTime), scheduleMedication(id, title, DateTime), cancelAll/cancel(id). ";
d_prompt += "Use timezone + flutter_timezone for zonedSchedule. Skip feeding/weigh schedules that fall in quiet hours (hour >= 22 || hour < 7); still schedule medication. ";
d_prompt += "Android: POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE; register plugin boot/scheduled receivers per current flutter_local_notifications README. ";
d_prompt += "Enable core library desugaring in android/app/build.gradle.kts if the plugin requires it (isCoreLibraryDesugaringEnabled + desugar_jdk_libs). ";
d_prompt += "iOS Info.plist: UIBackgroundModes not required; add a short usage description only if the plugin docs require it.\n";
d_prompt += "reminderListProvider: Provider that watches feeding/weight/medication lists + reminderSettings and returns ReminderEngine.evaluate.\n";
d_prompt += "A separate reminderSyncProvider or method scheduleFromState that Agent E can call — do not edit Home/main.\n";
d_prompt += "Do not edit arb, Home, forms. Return ok=true if reminder engine tests pass and NotificationService compiles in isolation.\n";

let feature_jobs = [];
feature_jobs.push(#{
    prompt: a_prompt,
    label: "health-models",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: c_prompt,
    label: "prediction-ui",
    capability_mode: "all",
    output_schema: status_schema,
});
feature_jobs.push(#{
    prompt: d_prompt,
    label: "reminders",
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

// ---------- Phase 3: Health UI ----------
phase("Health UI");
log("Building symptom/medication forms, Health list, and History timeline");

let b_prompt = "You are Agent B for Cerebro v0.3: Health UI and History integration.\n";
b_prompt += tools_rule();
b_prompt += contract();
b_prompt += banned();
b_prompt += ownership_warn("lib/screens/symptom_form_screen.dart, lib/screens/medication_form_screen.dart, lib/screens/health_list_screen.dart, lib/models/timeline_entry.dart, lib/screens/daily_history_screen.dart");
b_prompt += "\nYOUR JOB. FIRST read lib/screens/feeding_form_screen.dart (edit via entryId + DateTimePickerField + Save/Cancel), ";
b_prompt += "lib/screens/diaper_form_screen.dart, lib/screens/daily_history_screen.dart, lib/models/timeline_entry.dart, ";
b_prompt += "lib/models/symptom.dart, lib/models/medication.dart, lib/providers/symptom_provider.dart, medication_provider.dart, ";
b_prompt += "lib/screens/notes_list_screen.dart (day chevrons), lib/widgets/empty_state.dart, date_time_picker_field.dart, large_action_button.dart.\n";
b_prompt += "If Symptom/Medication providers are missing, implement minimal local copies ONLY if those model files exist; otherwise create the screens against the contract APIs so the integrator can wire providers.\n\n";
b_prompt += "SymptomFormScreen({entryId}): kind chips fever/colic/other, optional temperature C (decimal), notes, DateTimePickerField, Save/Cancel. ";
b_prompt += "Edit loads by id; update same id; create add. Delete in edit: AppBar IconButton that confirms then notifier.remove and pop.\n";
b_prompt += "MedicationFormScreen({entryId}): name, dose, unit chips ml/mg/drops, optional reason, DateTime at, optional nextDoseAt (DateTimePickerField or a 'set next dose' chip), notes. ";
b_prompt += "Save add/update. Delete in edit with confirm. Validate empty name and dose <= 0.\n";
b_prompt += "Large night taps. Use AppLocalizations; if a getter is missing, English literal is ok.\n\n";
b_prompt += "HealthListScreen: day chevrons like History/Notes (not past today). List today's (selected day's) symptoms and medications. ";
b_prompt += "EmptyState emptyHealthHint. FAB or two large buttons addSymptom / addMedication -> context.push('/symptom') and '/medication'. ";
b_prompt += "Tap row -> '/symptom?id=' or '/medication?id='.\n\n";
b_prompt += "timeline_entry.dart: add SymptomTimelineEntry and MedicationTimelineEntry; timelineForLocalDay optional named symptoms/medications (default empty) so existing callers still compile.\n";
b_prompt += "daily_history_screen.dart: pass those lists; visual icons (thermostat / medication), distinct colors if easy; edit paths /symptom?id= and /medication?id=; support delete is on the form not the tile. Keep day arrows and existing types.\n";
b_prompt += "Router is NOT yours. Do not edit app_router, Home, arb, pubspec. Return ok=true when the three screens exist and History switch is exhaustive.\n";

let ui_agent = agent(b_prompt, #{
    label: "health-ui",
    capability_mode: "all",
    output_schema: status_schema,
});

if ui_agent == () || ui_agent.success != true {
    log("Health UI agent failed — integrator will fill screens");
} else {
    log("Health UI phase finished");
}

// ---------- Phase 4: Home + settings ----------
phase("Home");
log("Wiring Home reminder cards, settings toggles, and routes");

let e_prompt = "You are Agent E for Cerebro v0.3: Home reminder cards, reminder settings, and routes.\n";
e_prompt += tools_rule();
e_prompt += contract();
e_prompt += banned();
e_prompt += ownership_warn("lib/screens/home_screen.dart, lib/widgets/reminder_banner.dart, lib/screens/reminder_settings_screen.dart, lib/router/app_router.dart, lib/main.dart, lib/widgets/app_shell.dart");
e_prompt += "\nYOUR JOB. FIRST read those files plus lib/widgets/prediction_card.dart, lib/widgets/large_action_button.dart, ";
e_prompt += "lib/providers/reminder_provider.dart, reminder_settings_provider.dart, lib/services/notification_service.dart, ";
e_prompt += "lib/screens/health_list_screen.dart, symptom_form_screen.dart, medication_form_screen.dart.\n";
e_prompt += "KEEP Home Feeding button and English 'Feeding' label (widget_test). KEEP PredictionCard under DailySummaryCard.\n\n";
e_prompt += "reminder_banner.dart: for each AppReminder, a Card with 18+ text, Dismiss and Snooze (30 min) actions, min height 64 at night. ";
e_prompt += "Use l10n.hoursSinceLastFeeding / timeToWeighBaby / medicationDue. Call reminderSettingsProvider.notifier dismiss/snooze.\n";
e_prompt += "Home: after PredictionCard, show ReminderBanner list from reminderListProvider (skip if snoozed empty). ";
e_prompt += "Add two secondary buttons (night 64) addSymptom and addMedication -> push routes. Add a Health outlined button -> /health. ";
e_prompt += "AppBar: settings icon -> /settings. Do not remove theme/night/language.\n\n";
e_prompt += "ReminderSettingsScreen: switches for feeding reminder, weigh reminder, local notifications; ";
e_prompt += "numeric fields or steppers for feedingReminderHours (1-12) and weighReminderDays (1-30); quiet hours label (informational 22:00-07:00). ";
e_prompt += "Enabling notifications calls NotificationService.requestPermission + sets notificationsEnabled. Large controls.\n\n";
e_prompt += "app_router.dart: add /health, /symptom (query id), /medication (query id), /settings as root pushed routes like /feeding. ";
e_prompt += "Pass entryId from query. Do not drop existing routes. Do NOT add a fifth tab unless HealthListScreen is clearly unused — prefer pushed /health.\n";
e_prompt += "main.dart: after HiveService.init(), try/catch NotificationService.instance.init() so tests still work if plugins are absent. ";
e_prompt += "Do not break HiveService.initForTest / widget_test.\n";
e_prompt += "When notificationsEnabled and feeding reminder on, schedule next feeding alert at lastFeeding.at + hours (skip quiet hours inside NotificationService). ";
e_prompt += "When a medication with nextDoseAt is saved, Agent B does not schedule — add a small listener Provider in reminder_provider or call from settings/home first frame. ";
e_prompt += "If that is messy, expose NotificationService.sync(reminders, settings) and call it from a ProviderContainer listen in Home build via a one-shot ref.listen.\n";
e_prompt += "Return ok=true when Home shows predictions + reminder cards + health shortcuts and routes compile.\n";

let home_agent = agent(e_prompt, #{
    label: "home-settings",
    capability_mode: "all",
    output_schema: status_schema,
});

if home_agent == () || home_agent.success != true {
    log("Home agent failed — integrator will wire Home and routes");
} else {
    log("Home phase finished");
}

// ---------- Phase 5: Integrate ----------
phase("Integrate");
log("Fixing compile errors, running analyze/tests, summarizing");

let integrate_prompt = "You are the integration engineer for Cerebro v0.3. Earlier agents added health models, UI, reminders, and Home wiring.\n";
integrate_prompt += tools_rule();
integrate_prompt += contract();
integrate_prompt += banned();
integrate_prompt += "\nFeature parallel results: " + feature_ok.to_string() + " succeeded, " + feature_fail.to_string() + " failed — fill any gaps.\n";
integrate_prompt += "You MAY edit any Dart file, arb files, android/ios manifests, pubspec.yaml, test/, README.md, lib/CONTRACT.md.\n\n";
integrate_prompt += "CHECKLIST — grep/read_file then do the work:\n";
integrate_prompt += "1. Symptom typeId 6 + Medication typeId 7 Hive boxes; initForTest opens them or widget tests break.\n";
integrate_prompt += "2. symptomListProvider / medicationListProvider add/update/remove; update by id no duplicates.\n";
integrate_prompt += "3. Forms create/edit/delete; DateTime pickers; History timeline includes both with edit routes.\n";
integrate_prompt += "4. HealthListScreen day filter; Home shortcuts; /health /symptom /medication /settings routes.\n";
integrate_prompt += "5. PredictionCard still uses existing Predictor; shows Around HH:mm when there is data; empty state otherwise. predictor_test still passes.\n";
integrate_prompt += "6. ReminderEngine on-screen feeding/weigh/medication; dismiss + 30min snooze; settings toggles persist in Hive settings box.\n";
integrate_prompt += "7. flutter_local_notifications init in main try/catch; Android permissions + receivers; desugaring if required; no Firebase.\n";
integrate_prompt += "8. Quiet hours skip noisy feeding notifications 22:00-07:00; medication still scheduled.\n";
integrate_prompt += "9. l10n keys in app_en.arb, app_pt.arb, app_pt_PT.arb. Replace leftover English in new UI.\n";
integrate_prompt += "10. Night mode: large targets, no tiny chips. Home still shows Feeding so widget_test passes.\n";
integrate_prompt += "11. `flutter pub get` (SDK at D:\\Users\\develop\\flutter\\bin\\flutter.bat if needed), `flutter analyze` no errors, `flutter test` all pass. ";
integrate_prompt += "Add/fix health_crud_test and reminder_engine_test if missing.\n";
integrate_prompt += "12. grep firebase — remove if added. README.md: v0.3 how-to-test block.\n";
integrate_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
integrate_prompt += "Return ok=true only if analyze has no errors AND flutter test passes.\n";
integrate_prompt += "summary MUST list: new files/screens, analyze result, test result, and how to test: ";
integrate_prompt += "(1) add symptom+medication see History (2) several feedings see next feeding on Home ";
integrate_prompt += "(3) enable reminder get on-screen and/or local notification (4) edit/delete health (5) night mode still usable.\n";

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

let report = "# Cerebro v0.3 workflow result\n\n";
report += "- Features ok: " + feature_ok.to_string() + " / 3\n";
if verify_ok {
    report += "- Integrate: ok\n";
} else {
    report += "- Integrate: FAILED or incomplete\n";
}
report += "\n## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to test\n\n";
report += "1. Add a symptom and a medication; confirm they appear on History and Health.\n";
report += "2. Log several feedings; confirm Home next-feeding estimate (and Around HH:mm).\n";
report += "3. Wait or set last feeding older than 3h; confirm on-screen reminder; enable local notifications in Settings.\n";
report += "4. Edit and delete a health entry (same Hive id, no duplicate).\n";
report += "5. Toggle night mode; targets stay large.\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    feature_ok: feature_ok,
    summary: verify_summary,
    report: report_path,
});
