let meta = #{
    name: "build-v0-4",
    description: "Extend Cerebro with growth, milestones, vaccines, appointments, and mother nutrition",
    when_to_use: "Implement Cerebro v0.4 on the working app that already has baby profile and age-band predictions",
    phases: [
        #{ title: "Contract", detail: "v0.4 contract, l10n keys, image_picker + path_provider" },
        #{ title: "Features", detail: "profile gaps, milestones, care, growth, mother in parallel" },
        #{ title: "Home", detail: "routes, compact Home cards, secondary nav buttons" },
        #{ title: "Integrate", detail: "Hive boxes, analyze, test, how to verify" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: login, Firebase, FCM, cloud, family sharing, Fourier, ML libraries, PDF, ";
    t += "hive_generator, build_runner, riverpod_generator. Do NOT rebuild v0.1-v0.3. Extend. ";
    t += "Do NOT change Hive typeIds 0-8 or existing TypeAdapter field order (that corrupts boxes). ";
    t += "Do NOT add a fifth bottom-nav tab. Do NOT run flutter build or flutter run. ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod (Notifier / NotifierProvider / Provider). ";
    t += "Comments: short and factual. Prefer clarity over cleverness. EN + PT l10n. ";
    t += "Night: min taps 64, home buttons 88. Keep Feeding Home label so widget_test passes.\n";
    t
}

fn contract() {
    let t = "CEREBRO v0.4 CONTRACT — extend v0.3, do not replace it.\n";
    t += "Package: cerebro. Flutter + hive + flutter_riverpod + go_router + fl_chart + intl + uuid + ";
    t += "flutter_local_notifications + timezone + flutter_timezone + image_picker + path_provider.\n";
    t += "Local only. No Firebase. Photos stay on device.\n\n";
    t += "KEEP typeIds 0-8 and all existing boxes including baby_profiles.\n";
    t += "NEW typeIds (append only): Milestone 9 box milestones; Vaccine 10 vaccines; Appointment 11 appointments; ";
    t += "HeightEntry 12 heights; MotherMeal 13 mother_meals; MotherWater 14 mother_waters.\n";
    t += "Do NOT add a subject flag to WaterEntry (that would change the adapter). Mother water is a new type.\n\n";
    t += "Milestone: id, title, at DateTime, notes, photoPath String?, category MilestoneCategory motor|social|language|other.\n";
    t += "Vaccine: id, name, scheduledDate DateTime (local midnight), givenDate DateTime?, notes, reminderOn bool.\n";
    t += "Appointment: id, title, at DateTime, place, notes, reminderOn bool.\n";
    t += "HeightEntry: id, cm double, date DateTime (local midnight).\n";
    t += "MotherMeal: id, at DateTime, description, kcal int?, mealType MealType breakfast|lunch|dinner|snack.\n";
    t += "MotherWater: id, ml int, at DateTime.\n\n";
    t += "KEEP BabyProfile typeId 8, BabyAge, AgeBands, blended Predictor, overdue copy, /baby, BabyAgeCard.\n";
    t += "KEEP 4 tabs. ADD pushed routes: /growth /milestones /milestone /care /vaccine /appointment ";
    t += "/mother /mother-meal /mother-water /height. Query id on forms for edit.\n";
    t += "Home: age card + at most two compact cards (latest milestone, next care item) + secondary buttons ";
    t += "Perfil, Crescimento, Marcos, Vacinas/Consultas, Mae (like Health).\n";
    t += "Percentiles: small embedded WHO-style table by sex + age months, documented as approximate not medical advice.\n";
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
    t += " Do not edit foreign files. Do not edit pubspec.yaml unless listed. Do not edit arb unless listed.\n";
    t
}

fn hive_append() {
    let t = "HIVE: you may APPEND typeId registration and box open in lib/services/hive_service.dart, ";
    t += "lib/services/hive_boxes.dart, lib/providers/hive_providers.dart WITHOUT removing existing lines. ";
    t += "If those files already contain other v0.4 typeIds, keep them. Integrator will merge leftovers.\n";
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
log("Writing v0.4 contract, l10n keys, and photo packages");

let contract_prompt = "You are updating Cerebro from v0.3 to v0.4. Phase 1 — contract, l10n, pubspec only.\n";
contract_prompt += tools_rule();
contract_prompt += contract();
contract_prompt += banned();
contract_prompt += "YOU OWN ONLY: lib/CONTRACT.md, lib/l10n/app_en.arb, lib/l10n/app_pt.arb, lib/l10n/app_pt_PT.arb, pubspec.yaml\n";
contract_prompt += "FIRST read those files. Keep every v0.1-v0.3 API. Add a v0.4 section describing baby profile (already required), ";
contract_prompt += "milestones, vaccines/appointments, height/percentiles, mother meals/water, routes, typeIds 9-14.\n";
contract_prompt += "Do NOT edit Dart screens. Do NOT remove arb keys. Keep valid JSON.\n\n";
contract_prompt += "pubspec.yaml: ADD image_picker and path_provider by editing YAML. Keep existing deps. No Firebase.\n\n";
contract_prompt += "Append these keys to ALL THREE arb files. English in app_en.arb; European Portuguese in app_pt.arb and app_pt_PT.arb.\n";
contract_prompt += "profile: Profile / Perfil; growth: Growth / Crescimento; milestones: Milestones / Marcos; ";
contract_prompt += "vaccines: Vaccines / Vacinas; appointments: Appointments / Consultas; vaccinesAndAppointments: Vaccines and appointments / Vacinas e consultas; ";
contract_prompt += "mother: Mother / Mae; height: Height / Altura; centimetres: {cm} cm; addMilestone: Add milestone / Adicionar marco; ";
contract_prompt += "addVaccine: Add vaccine / Adicionar vacina; addAppointment: Add appointment / Adicionar consulta; ";
contract_prompt += "markGiven: Mark as given / Marcar como dada; givenOn: Given on {date} / Administrada em {date}; ";
contract_prompt += "scheduled: Scheduled / Agendada; upcoming: Upcoming / Proximas; place: Place / Local; ";
contract_prompt += "reminderOn: Reminder / Lembrete; photo: Photo / Foto; takePhoto: Camera / Camara; pickPhoto: Gallery / Galeria; ";
contract_prompt += "removePhoto: Remove photo / Remover foto; categoryMotor: Motor / Motor; categorySocial: Social / Social; ";
contract_prompt += "categoryLanguage: Language / Linguagem; breakfast: Breakfast / Pequeno-almoco; lunch: Lunch / Almoco; ";
contract_prompt += "dinner: Dinner / Jantar; snack: Snack / Lanche; kcalOptional: kcal (optional) / kcal (opcional); ";
contract_prompt += "dailyKcal: {kcal} kcal today / {kcal} kcal hoje; percentile: Percentile / Percentil; ";
contract_prompt += "defineBirthDate: Set the date of birth / Defina a data de nascimento; ";
contract_prompt += "emptyMilestones: No milestones yet. / Ainda nao ha marcos.; ";
contract_prompt += "emptyCare: No vaccines or appointments. / Sem vacinas nem consultas.; ";
contract_prompt += "emptyGrowth: No growth measurements yet. / Ainda nao ha medidas de crescimento.; ";
contract_prompt += "emptyMother: No meals or water logged today. / Sem refeicoes nem agua hoje.; ";
contract_prompt += "latestMilestone: Latest milestone / Ultimo marco; nextCare: Next appointment / Proxima consulta; ";
contract_prompt += "suggestedMilestoneSmile: First smile / Primeiro sorriso; suggestedMilestoneSit: Sat up / Sentou-se; ";
contract_prompt += "suggestedMilestoneCrawl: Crawled / Gatinhou; suggestedMilestoneWalk: Walked / Andou; ";
contract_prompt += "suggestedMilestoneWord: First word / Primeira palavra; errorHeight: Enter a height greater than 0 / Introduza uma altura superior a 0; ";
contract_prompt += "errorMeal: Enter a description / Introduza uma descricao; notMedicalAdvice already exists — keep it.\n";
contract_prompt += "Use ASCII-safe PT without missing keys. Prefer proper Portuguese diacritics (Mae->Mae with tilde if the file already uses UTF-8; the existing arb uses UTF-8 so write Mae as Mãe, Camara as Câmara, etc.).\n";
contract_prompt += "Return ok=true after CONTRACT is v0.4, arbs contain the new keys, and pubspec lists image_picker and path_provider.\n";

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

// ---------- Phase 2: Parallel A-E ----------
phase("Features");
log("Launching profile-gap, milestone, care, growth, and mother agents");

let a_prompt = "You are Agent A for Cerebro v0.4: BabyProfile + age helpers + prediction. MOST OF THIS ALREADY EXISTS.\n";
a_prompt += tools_rule();
a_prompt += contract();
a_prompt += banned();
a_prompt += ownership_warn("lib/models/baby_profile.dart, lib/utils/baby_age.dart, lib/utils/age_bands.dart, lib/utils/age_format.dart, lib/providers/baby_profile_provider.dart, lib/screens/baby_profile_screen.dart, lib/widgets/baby_age_card.dart, lib/utils/predictor.dart, lib/widgets/prediction_card.dart, test/baby_age_test.dart, test/baby_profile_test.dart, test/predictor_test.dart");
a_prompt += "\nYOUR JOB. FIRST read every file you own plus lib/screens/stats_screen.dart (do not edit Stats unless a one-line warning string is missing — Stats is NOT yours).\n";
a_prompt += "Do NOT rebuild BabyProfile, Predictor blend, or Home age card if they already match the contract.\n";
a_prompt += "Fill gaps only: birthDate required on save; sex optional; dueDate/gestationalWeeks for corrected age; ";
a_prompt += "Home shows age like 2 meses e 4 dias; predictions blend baby median with AgeBands; past estimates overdue not next; ";
a_prompt += "if birthDate missing, onboarding card prompts the user. Percentile warning copy lives on Growth (Agent D) using defineBirthDate if that getter exists else growthNeedsBirthDate.\n";
a_prompt += "Do not edit hive typeId 8 field order. Return ok=true if profile+age+blend already work or after tiny fixes. Run flutter test test/baby_age_test.dart test/predictor_test.dart test/baby_profile_test.dart if you change them.\n";

let b_prompt = "You are Agent B for Cerebro v0.4: development milestones with optional local photo.\n";
b_prompt += tools_rule();
b_prompt += contract();
b_prompt += banned();
b_prompt += hive_append();
b_prompt += ownership_warn("lib/models/milestone.dart, lib/providers/milestone_provider.dart, lib/services/photo_store.dart, lib/screens/milestone_list_screen.dart, lib/screens/milestone_form_screen.dart, test/milestone_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart, android/app/src/main/AndroidManifest.xml, ios/Runner/Info.plist");
b_prompt += "\nYOUR JOB. FIRST read lib/models/note.dart, lib/providers/feeding_provider.dart, lib/screens/symptom_form_screen.dart, ";
b_prompt += "lib/widgets/date_time_picker_field.dart, lib/widgets/empty_state.dart, lib/widgets/large_action_button.dart, pubspec.yaml.\n";
b_prompt += "Implement Milestone + MilestoneCategory + MilestoneAdapter typeId 9. Write order: id, title, at, notes, photoPath (nullable string), category (byte).\n";
b_prompt += "MilestoneListNotifier like FeedingListNotifier: watch box, newest-at first, add/update/remove, uuid v4. Unknown id no insert.\n";
b_prompt += "photo_store.dart: copy a picked file into getApplicationDocumentsDirectory()/milestones/<uuid>.<ext> and return that path. Delete old file when replaced. No cloud.\n";
b_prompt += "MilestoneFormScreen({entryId}): title (required), category chips, DateTimePickerField, notes, photo camera+gallery via image_picker then PhotoStore, Save/Cancel, delete in edit with confirm.\n";
b_prompt += "Suggested title chips using l10n suggestedMilestone* if present else English/PT literals: first smile, sat up, crawled, walked, first word.\n";
b_prompt += "MilestoneListScreen: chronological list, emptyState emptyMilestones, FAB add, tap row -> /milestone?id= (router is Agent F; still push that path). Night min 64.\n";
b_prompt += "Android/iOS: add camera and photo library permissions/usage strings required by image_picker. Do not break notification receivers.\n";
b_prompt += "test/milestone_test.dart with HiveService.initForTest: add+update same id, unknown id no insert, photoPath optional. If initForTest does not open milestones yet, still write the test; integrator will register the box.\n";
b_prompt += "Do not edit Home or router. Return ok=true when list+form+model exist.\n";

let c_prompt = "You are Agent C for Cerebro v0.4: vaccines and appointments with local reminders.\n";
c_prompt += tools_rule();
c_prompt += contract();
c_prompt += banned();
c_prompt += hive_append();
c_prompt += ownership_warn("lib/models/vaccine.dart, lib/models/appointment.dart, lib/providers/vaccine_provider.dart, lib/providers/appointment_provider.dart, lib/screens/care_list_screen.dart, lib/screens/vaccine_form_screen.dart, lib/screens/appointment_form_screen.dart, lib/models/reminder.dart, lib/utils/reminder_engine.dart, lib/services/notification_service.dart, lib/providers/reminder_provider.dart, test/care_crud_test.dart, test/reminder_engine_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
c_prompt += "\nYOUR JOB. FIRST read feeding_provider, reminder.dart, reminder_engine.dart, notification_service.dart, reminder_provider.dart, symptom_form_screen.\n";
c_prompt += "VaccineAdapter typeId 10 write: id, name, scheduledDate, givenDate nullable, notes, reminderOn bool.\n";
c_prompt += "AppointmentAdapter typeId 11 write: id, title, at, place, notes, reminderOn bool.\n";
c_prompt += "List notifiers like Feeding: add/update/remove; update unknown id no-op. Sort upcoming by date.\n";
c_prompt += "VaccineFormScreen({entryId}): name, suggested name chips (hexavalente, meningococo, pneumococo, sarampo, extra), scheduled date, notes, reminder switch, Save. Edit: Mark as given sets givenDate to now. Delete with confirm.\n";
c_prompt += "AppointmentFormScreen({entryId}): title, DateTimePickerField, place, notes, reminder switch, Save/Cancel/Delete.\n";
c_prompt += "CareListScreen: upcoming next 90 days (ungiven vaccines by scheduledDate, appointments with at>=startOfToday), then overdue ungiven vaccines, then recent past. Empty emptyCare. FAB or two buttons add vaccine/appointment. Tap opens edit routes /vaccine?id= /appointment?id=.\n";
c_prompt += "APPEND ReminderKind vaccineDue and appointmentDue. ReminderEngine.evaluate also takes vaccines+appointments: fire if reminderOn and due (scheduledDate or at date <= now+1day) and vaccine not given. Keep existing feeding/weigh/medication tests passing.\n";
c_prompt += "NotificationService: scheduleVaccine(id, title, DateTime), scheduleAppointment(id, title, DateTime), cancel those ids. Skip quiet hours like feeding. reminderSyncProvider should schedule them when notificationsEnabled.\n";
c_prompt += "test/care_crud_test.dart add/update/mark given. Extend reminder_engine_test if you change evaluate signature — keep old named params working with defaults.\n";
c_prompt += "Do not edit Home or router. Return ok=true if CRUD screens exist and engine still compiles.\n";

let d_prompt = "You are Agent D for Cerebro v0.4: height + Growth screen + simple percentiles.\n";
d_prompt += tools_rule();
d_prompt += contract();
d_prompt += banned();
d_prompt += hive_append();
d_prompt += ownership_warn("lib/models/height_entry.dart, lib/providers/height_provider.dart, lib/screens/height_form_screen.dart, lib/screens/growth_screen.dart, lib/utils/percentiles.dart, lib/widgets/charts/baby_height_chart.dart, test/height_test.dart, test/percentiles_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
d_prompt += "\nYOUR JOB. FIRST read lib/models/weight_entry.dart, weight_form_screen, weight_provider, stats_calculator, baby_weight_chart, baby_profile, baby_age, stats_screen.\n";
d_prompt += "Do NOT change WeightEntry adapter. Reuse weightListProvider for baby weights.\n";
d_prompt += "HeightEntry typeId 12: id, cm, date local midnight. HeightListNotifier like WeightListNotifier.\n";
d_prompt += "HeightFormScreen({entryId}): cm field, dateOnly DateTimePickerField, Save/Cancel, delete in edit.\n";
d_prompt += "percentiles.dart: small table 0-24 months, male and female, P3/P50/P97 for weight kg and height cm. Comment: simplified approximation inspired by WHO Child Growth Standards, NOT medical advice, not the official tables.\n";
d_prompt += "API: PercentilePoint lookupWeight(sex, ageMonths, kg) -> nearest label P3/P50/P97 or null. Same for height. If sex unspecified, average male+female P50 or skip.\n";
d_prompt += "GrowthScreen: if no baby profile birthDate, show defineBirthDate / growthNeedsBirthDate warning and a button to /baby. Charts: reuse BabyWeightChart; new BabyHeightChart similar. Show g/day g/week via StatsCalculator on baby weights. Lists of weight and height with edit routes /weight?id= and /height?id=. Night-friendly.\n";
d_prompt += "test/height_test.dart CRUD; test/percentiles_test.dart a 6-month boy at P50-ish is not null. Do not edit Stats tab. Do not edit Home/router. Return ok=true when growth screen exists.\n";

let e_prompt = "You are Agent E for Cerebro v0.4: mother meals and mother water.\n";
e_prompt += tools_rule();
e_prompt += contract();
e_prompt += banned();
e_prompt += hive_append();
e_prompt += ownership_warn("lib/models/mother_meal.dart, lib/models/mother_water.dart, lib/providers/mother_meal_provider.dart, lib/providers/mother_water_provider.dart, lib/screens/mother_screen.dart, lib/screens/mother_meal_form_screen.dart, lib/screens/mother_water_form_screen.dart, test/mother_nutrition_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
e_prompt += "\nYOUR JOB. FIRST read water_entry.dart, water_form_screen, water_provider, daily_summary_provider. Do NOT change WaterEntry (baby water).\n";
e_prompt += "MotherMeal typeId 13 write: id, at, description, kcal nullable int, mealType byte.\n";
e_prompt += "MotherWater typeId 14 write: id, ml, at.\n";
e_prompt += "Notifiers like Feeding. Mother screen: today's kcal sum, today's water ml, lists for today, emptyMother, quick water chips 200/250/500 that save immediately with DateTime.now(), buttons add meal. Tap meal/water to edit routes.\n";
e_prompt += "MotherMealFormScreen: description required, mealType chips, optional kcal, DateTimePickerField, Save/Cancel/Delete.\n";
e_prompt += "MotherWaterFormScreen: ml, DateTimePickerField, Save; or rely on chips + edit.\n";
e_prompt += "test/mother_nutrition_test.dart: two meals today kcal totals; water ml today isolated from baby WaterEntry. HiveService.initForTest.\n";
e_prompt += "Do not edit Home or router. Return ok=true when mother screen + tests exist.\n";

let jobs = [];
jobs.push(#{ prompt: a_prompt, label: "profile-gaps", capability_mode: "all", output_schema: status_schema });
jobs.push(#{ prompt: b_prompt, label: "milestones", capability_mode: "all", output_schema: status_schema });
jobs.push(#{ prompt: c_prompt, label: "care", capability_mode: "all", output_schema: status_schema });
jobs.push(#{ prompt: d_prompt, label: "growth", capability_mode: "all", output_schema: status_schema });
jobs.push(#{ prompt: e_prompt, label: "mother", capability_mode: "all", output_schema: status_schema });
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
log("Feature agents finished: ok=" + feature_ok.to_string() + " failed=" + feature_fail.to_string());

// ---------- Phase 3: Home + routes ----------
phase("Home");
log("Wiring routes and compact Home cards");

let f_prompt = "You are Agent F for Cerebro v0.4: navigation and compact Home cards. Do not add a fifth tab.\n";
f_prompt += tools_rule();
f_prompt += contract();
f_prompt += banned();
f_prompt += ownership_warn("lib/router/app_router.dart, lib/screens/home_screen.dart, lib/widgets/app_shell.dart, lib/widgets/latest_milestone_card.dart, lib/widgets/next_care_card.dart");
f_prompt += "\nYOUR JOB. FIRST read those files plus baby_age_card, health_list_screen, the new screens if they exist (growth, milestone_list, care_list, mother, forms).\n";
f_prompt += "KEEP four shell tabs. KEEP Feeding/Sleep/Diaper Home buttons and English Feeding label.\n";
f_prompt += "app_router.dart: add pushed root routes like /feeding: /growth, /milestones, /milestone (query id), /care, /vaccine (query id), ";
f_prompt += "/appointment (query id), /mother, /mother-meal (query id), /mother-water (query id), /height (query id). Keep /baby /health /settings.\n";
f_prompt += "If a form constructor has no entryId yet, add String? entryId = null with a minimal change so routes compile.\n";
f_prompt += "Home: keep BabyAgeCard, DailySummaryCard, PredictionCard, reminder banners, large action buttons. ";
f_prompt += "ADD at most two compact cards after predictions: LatestMilestoneCard (newest milestone title+date, tap /milestones) and NextCareCard (soonest ungiven vaccine scheduledDate or future appointment, tap /care). Hide a card if empty.\n";
f_prompt += "ADD secondary outlined buttons (night height 64) after Health: profile, growth, milestones, vaccinesAndAppointments, mother — using l10n getters if present else PT/EN literals. Push the new routes. Do not crowd: these are secondary, not LargeActionButton.\n";
f_prompt += "Do not rewrite Stats/History. Return ok=true when routes compile and Home still shows Feeding.\n";

let home_agent = agent(f_prompt, #{
    label: "home-nav",
    capability_mode: "all",
    output_schema: status_schema,
});

if home_agent == () || home_agent.success != true {
    log("Home agent failed — integrator will wire routes");
} else {
    log("Home phase finished");
}

// ---------- Phase 4: Integrate ----------
phase("Integrate");
log("Registering Hive boxes, analyzing, testing");

let integrate_prompt = "You are the integration engineer for Cerebro v0.4. Agents A-F added profile gaps, milestones, care, growth, mother, and Home wiring.\n";
integrate_prompt += tools_rule();
integrate_prompt += contract();
integrate_prompt += banned();
integrate_prompt += "\nParallel feature results: " + feature_ok.to_string() + " succeeded, " + feature_fail.to_string() + " failed — fill any gaps.\n";
integrate_prompt += "You MAY edit any Dart file, arb files, android/ios manifests, pubspec.yaml, test/, README.md, lib/CONTRACT.md.\n";
integrate_prompt += "Do NOT flutter build / flutter run.\n\n";
integrate_prompt += "CHECKLIST:\n";
integrate_prompt += "1. HiveService registers adapters 9-14, boxNames, openBox, initForTest. HiveBoxes + hive_providers for each.\n";
integrate_prompt += "2. BabyProfile still typeId 8; WaterEntry unchanged; WeightEntry unchanged.\n";
integrate_prompt += "3. Screens and routes for growth, milestones, care, mother, height, meals, water. Forms accept entryId.\n";
integrate_prompt += "4. image_picker + path_provider in pubspec; Android/iOS photo permissions; PhotoStore local only.\n";
integrate_prompt += "5. ReminderEngine + NotificationService handle vaccine/appointment without breaking feeding tests.\n";
integrate_prompt += "6. Percentiles documented; Growth warns if no birthDate.\n";
integrate_prompt += "7. Home: age, optional latest milestone + next care cards, secondary nav, Feeding still visible.\n";
integrate_prompt += "8. Four tabs only. Night large taps. No firebase.\n";
integrate_prompt += "9. l10n keys in app_en.arb, app_pt.arb, app_pt_PT.arb. flutter gen-l10n / pub get.\n";
integrate_prompt += "10. flutter analyze no errors. flutter test all pass. Add/fix milestone_test, care_crud_test, height_test, percentiles_test, mother_nutrition_test.\n";
integrate_prompt += "11. README.md v0.4 how-to-test: birth date age; short history uses age band; milestone+photo; vaccine given; growth percentile; mother totals; feeding/history still work; overdue not proxima.\n";
integrate_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
integrate_prompt += "Return ok=true only if analyze has no errors AND flutter test passes.\n";
integrate_prompt += "summary MUST list changed files, analyze result, test result, and the eight manual tests from the user request.\n";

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

let report = "# Cerebro v0.4 workflow result\n\n";
if verify_ok {
    report += "- Integrate: ok\n";
} else {
    report += "- Integrate: FAILED or incomplete\n";
}
report += "- Feature agents ok/fail: " + feature_ok.to_string() + "/" + feature_fail.to_string() + "\n\n";
report += "## Agent summary\n\n";
report += verify_summary;
report += "\n\n## How to test\n\n";
report += "1. Set birth date — Home shows age\n";
report += "2. Predictions use age band when history is short\n";
report += "3. Add milestone + photo\n";
report += "4. Add vaccine/appointment; mark vaccine given\n";
report += "5. Add weight/height — growth chart + percentile if possible\n";
report += "6. Add mother meal + water — daily totals\n";
report += "7. Existing feeding/sleep/history still work\n";
report += "8. Past feeding estimate still says atrasada, not proxima in the past\n";

let report_path = write_scratch_file("report.md", report);

complete(#{
    ok: verify_ok,
    summary: verify_summary,
    report: report_path,
});
