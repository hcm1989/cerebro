let meta = #{
    name: "build-v0-5",
    description: "Add Cerebro v0.5 family sharing: Supabase auth, invite codes, Hive-first last-write-wins sync",
    when_to_use: "Implement Cerebro v0.5 family sharing on the working local tracker",
    phases: [
        #{ title: "Contract", detail: "v0.5 contract, l10n, supabase_flutter + connectivity_plus" },
        #{ title: "AuthAndMap", detail: "Agent A auth session + Agent C Hive/remote mappers in parallel" },
        #{ title: "FamilyAndWho", detail: "Agent B family/invite + Agent E createdBy/History in parallel" },
        #{ title: "Sync", detail: "Agent D sync service, offline, Home status chip" },
        #{ title: "Integrate", detail: "Wire routes, Hive, SETUP.md, analyze, test" },
    ],
};

fn banned() {
    let t = "OUT OF SCOPE: multiple babies, Fourier, public profiles, live GPS sharing of walks, ";
    t += "smart home, FCM unless trivial, hive_generator, build_runner, riverpod_generator. ";
    t += "Do NOT rebuild v0.1-v0.4. Extend. Do NOT change Hive typeIds 0-16 or existing TypeAdapter field order. ";
    t += "Do NOT add a fifth bottom-nav tab. Do NOT run flutter build or flutter run. ";
    t += "Hand-written Hive TypeAdapters. Plain flutter_riverpod. EN + PT l10n. Night min taps 64. ";
    t += "Keep Feeding Home label so widget_test passes. One backend only: Supabase. Email/password (not magic link).\n";
    t
}

fn contract() {
    let t = "CEREBRO v0.5 CONTRACT — extend v0.4, do not replace it.\n";
    t += "Package: cerebro. Flutter + hive + flutter_riverpod + go_router + fl_chart + intl + uuid + ";
    t += "flutter_local_notifications + timezone + flutter_timezone + image_picker + path_provider + ";
    t += "geolocator + wakelock_plus + supabase_flutter + connectivity_plus.\n";
    t += "BACKEND: Supabase Auth (email/password) + Postgres + Realtime. No Firebase.\n";
    t += "Offline-first: UI reads/writes Hive only. A SyncService pushes/pulls when signed in and online.\n";
    t += "Unsigned-in: current local-only behaviour. One family / one baby.\n\n";
    t += "KEEP typeIds 0-16 and all existing boxes. Do NOT add updatedAt/createdBy fields to existing adapters ";
    t += "(that corrupts boxes). Sync metadata is a NEW Hive type:\n";
    t += "SyncMeta typeId 17 box record_sync: id (same as record id), collection string, updatedAt DateTime, ";
    t += "createdById String, createdByName String, deleted bool, dirty bool.\n";
    t += "Optional FamilyCache typeId 18 box families: id, name, inviteCode, ownerUserId, babyProfileId.\n\n";
    t += "Remote tables (see SETUP.md): families, family_members, records (family_id, collection, record_id, ";
    t += "updated_at, created_by, payload jsonb, deleted). Last write wins on updated_at. Never duplicate record_id+collection.\n";
    t += "Sync collections: feeding, sleep, diaper, weight, height, water, notes, symptom, medication, ";
    t += "milestone, vaccine, appointment, mother_meal, mother_water, mother_walk, mother_sleep, baby_profile.\n";
    t += "MotherWalk: sync the saved record (totals + sampled points). Do NOT live-stream GPS to other users.\n";
    t += "Skip remote push notifications in v0.5 (local reminders stay). Skip multiple babies.\n\n";
    t += "Routes (pushed, not new tabs): /welcome /sign-in /sign-up /account /family /family-join.\n";
    t += "Home: small sync chip Sincronizado / A sincronizar... / Sem rede (local).\n";
    t += "Config: lib/config/supabase_config.dart from --dart-define=SUPABASE_URL and SUPABASE_ANON_KEY. ";
    t += "Never hardcode keys in widgets.\n";
    t
}

fn tools_rule() {
    let t = "MANDATORY: inspect the repo with list_dir, read_file, and grep BEFORE writing. ";
    t += "Do not answer from memory. Match existing style. Write complete compiling Dart, not TODOs. ";
    t += "Use search_replace or write. Relative paths only. Workspace is the cerebro Flutter project at the repo root. ";
    t += "Flutter SDK may be D:\\Users\\develop\\flutter\\bin\\flutter.bat if flutter is not on PATH. ";
    t += "Comments: short and factual.\n";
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
    t += "lib/services/hive_boxes.dart, lib/providers/hive_providers.dart WITHOUT removing existing lines ";
    t += "and WITHOUT changing existing TypeAdapter field order. If those files already contain other v0.5 typeIds, keep them.\n";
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
log("Writing v0.5 contract, l10n keys, and Supabase packages");

let contract_prompt = "You are updating Cerebro from v0.4 to v0.5. Phase 1 — contract, l10n, pubspec only.\n";
contract_prompt += tools_rule();
contract_prompt += contract();
contract_prompt += banned();
contract_prompt += "YOU OWN ONLY: lib/CONTRACT.md, lib/l10n/app_en.arb, lib/l10n/app_pt.arb, lib/l10n/app_pt_PT.arb, pubspec.yaml\n";
contract_prompt += "FIRST read those files. Keep every v0.1-v0.4 API. Add a v0.5 section: Supabase email/password, one family, ";
contract_prompt += "invite code, Hive-first sync, SyncMeta typeId 17, last-write-wins, no live GPS share, routes, dart-define keys.\n";
contract_prompt += "Do NOT edit Dart screens. Do NOT remove arb keys. Keep valid JSON.\n\n";
contract_prompt += "pubspec.yaml: ADD supabase_flutter and connectivity_plus. Keep existing deps. No Firebase packages.\n\n";
contract_prompt += "Append these keys to ALL THREE arb files. English in app_en.arb; European Portuguese in app_pt.arb and app_pt_PT.arb:\n";
contract_prompt += "signIn, signUp, signOut, welcomeTitle, welcomeSubtitle, continueLocal, email, password, ";
contract_prompt += "createAccount, alreadyHaveAccount, family, createFamily, joinFamily, inviteCode, copyCode, ";
contract_prompt += "members, owner, removeMember, youLabel, syncSynced, syncSyncing, syncOffline, account, ";
contract_prompt += "displayName, errorAuth, errorInvite, familyHint.\n";
contract_prompt += "PT examples: Entrar, Criar conta, Sair, Continuar sem conta, Familia, Codigo de convite, ";
contract_prompt += "Sincronizado, A sincronizar..., Sem rede (local), Tu.\n";
contract_prompt += "Existing arb is UTF-8; use Portuguese diacritics (Família, código, sincronizar).\n";
contract_prompt += "Return ok=true after CONTRACT is v0.5, arbs contain the new keys, pubspec lists supabase_flutter and connectivity_plus.\n";

let contract_agent = agent(contract_prompt, #{
    label: "contract-l10n",
    capability_mode: "all",
    output_schema: status_schema,
});

if contract_agent == () || contract_agent.success != true {
    log("Contract agent failed — later agents still have the inline contract");
} else {
    log("Contract phase finished");
}

// ---------- Phase 2: Auth + mappers ----------
phase("AuthAndMap");
log("Launching Agent A (auth) and Agent C (Hive/remote map)");

let a_prompt = "You are Agent A for Cerebro v0.5: accounts, session, auth screens.\n";
a_prompt += tools_rule();
a_prompt += contract();
a_prompt += banned();
a_prompt += ownership_warn("lib/config/supabase_config.dart, lib/services/auth_service.dart, lib/providers/auth_provider.dart, lib/screens/welcome_screen.dart, lib/screens/sign_in_screen.dart, lib/screens/sign_up_screen.dart, lib/screens/account_screen.dart, test/auth_service_test.dart, lib/main.dart");
a_prompt += "\nYOUR JOB. FIRST read lib/main.dart, lib/app.dart, lib/router/app_router.dart, lib/screens/home_screen.dart, lib/widgets/large_action_button.dart, pubspec.yaml.\n";
a_prompt += "Implement Supabase email/password. supabase_config.dart: url and anonKey from String.fromEnvironment SUPABASE_URL and SUPABASE_ANON_KEY; isConfigured when both non-empty.\n";
a_prompt += "AuthService wraps SupabaseClient: signUp(email, password, displayName), signIn, signOut, currentUser, authStateChanges. ";
a_prompt += "If not configured, methods throw a clear error or no-op so local-only still works.\n";
a_prompt += "auth_provider.dart: authSessionProvider (user or null), authServiceProvider. Do not call Supabase from widgets — only via AuthService.\n";
a_prompt += "Screens: Welcome (title, continue local, Entrar, Criar conta), SignIn, SignUp (email, password, optional display name), Account (email, sign out). Portuguese via l10n if getters exist else PT literals. Night large taps.\n";
a_prompt += "main.dart: after HiveService.init, if SupabaseConfig.isConfigured call Supabase.initialize; catch so tests still start.\n";
a_prompt += "Do NOT edit router (integrator). Still write screens that compile. test/auth_service_test.dart: config empty is not configured; do not hit the network.\n";
a_prompt += "Return ok=true when screens + AuthService exist.\n";

let c_prompt = "You are Agent C for Cerebro v0.5: map Hive models to remote JSON documents, last-write-wins metadata.\n";
c_prompt += tools_rule();
c_prompt += contract();
c_prompt += banned();
c_prompt += hive_append();
c_prompt += ownership_warn("lib/models/sync_meta.dart, lib/providers/sync_meta_provider.dart, lib/services/remote_mappers.dart, test/remote_mappers_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
c_prompt += "\nYOUR JOB. FIRST read lib/models/feeding.dart, sleep_session.dart, diaper.dart, weight_entry.dart, height_entry.dart, ";
c_prompt += "water_entry.dart, note.dart, symptom.dart, medication.dart, milestone.dart, vaccine.dart, appointment.dart, ";
c_prompt += "mother_meal.dart, mother_water.dart, mother_walk.dart, mother_sleep.dart, baby_profile.dart, hive_service.dart.\n";
c_prompt += "Do NOT change those TypeAdapter field orders. Create SyncMeta typeId 17 as specified in the contract.\n";
c_prompt += "SyncMetaList or a notifier keyed by id: put/get/remove. Mark dirty on local write (Agent D/E will call this).\n";
c_prompt += "remote_mappers.dart: collection name constants; toJson/fromJson for every synced model (encode enums as strings, DateTimes as ISO-8601). ";
c_prompt += "MotherWalk includes sampled points list. Payload must round-trip. Remote document map: collection, record_id, updated_at, created_by, created_by_name, deleted, payload.\n";
c_prompt += "Helper applyRemoteIfNewer(localUpdatedAt, remoteUpdatedAt) for last-write-wins.\n";
c_prompt += "test/remote_mappers_test.dart: Feeding and MotherWalk round-trip; newer remote wins; equal id does not duplicate. HiveService.initForTest for SyncMeta CRUD.\n";
c_prompt += "Return ok=true when mappers + SyncMeta compile.\n";

let ac_jobs = [];
ac_jobs.push(#{ prompt: a_prompt, label: "auth-session", capability_mode: "all", output_schema: status_schema });
ac_jobs.push(#{ prompt: c_prompt, label: "hive-remote-map", capability_mode: "all", output_schema: status_schema });
let ac_results = parallel(ac_jobs);

let ac_ok = 0;
let ac_fail = 0;
if ac_results != () {
    for r in ac_results {
        if r != () && r.success == true && r.output != () && r.output.ok == true {
            ac_ok += 1;
        } else {
            ac_fail += 1;
        }
    }
}
log("Auth+map agents finished: ok=" + ac_ok.to_string() + " failed=" + ac_fail.to_string());

// ---------- Phase 3: Family + createdBy ----------
phase("FamilyAndWho");
log("Launching Agent B (family) and Agent E (createdBy / History)");

let b_prompt = "You are Agent B for Cerebro v0.5: one family, invite code, members.\n";
b_prompt += tools_rule();
b_prompt += contract();
b_prompt += banned();
b_prompt += hive_append();
b_prompt += ownership_warn("lib/models/family.dart, lib/providers/family_provider.dart, lib/services/family_service.dart, lib/screens/family_screen.dart, lib/screens/join_family_screen.dart, test/family_service_test.dart, lib/services/hive_service.dart, lib/services/hive_boxes.dart, lib/providers/hive_providers.dart");
b_prompt += "\nYOUR JOB. FIRST read lib/models/baby_profile.dart, lib/providers/baby_profile_provider.dart, lib/providers/auth_provider.dart if present, lib/config/supabase_config.dart if present, a mother/care list screen for UI style.\n";
b_prompt += "Family: id, name, inviteCode (8 uppercase alphanumeric), ownerUserId, babyProfileId. FamilyMember: userId, displayName, role owner|member.\n";
b_prompt += "FamilyService uses Supabase tables families + family_members when configured; also cache in Hive FamilyCache typeId 18 if you add it, or settings box keys familyId/inviteCode. ";
b_prompt += "createFamily(owner, babyProfileId), joinWithCode(code), listMembers, removeMember (owner only). Generate invite code locally then insert.\n";
b_prompt += "FamilyScreen: show code + copy, member list, remove if owner, create if none. JoinFamilyScreen: code field + join. Night large taps. PT labels via l10n or literals.\n";
b_prompt += "Do not build a social feed. Do not edit Home/router. test/family_service_test.dart: code length 6-8; owner cannot be removed by a helper if you have a pure function; no network required.\n";
b_prompt += "Return ok=true when family screens + service exist.\n";

let e_prompt = "You are Agent E for Cerebro v0.5: createdBy on new entries and History labels.\n";
e_prompt += tools_rule();
e_prompt += contract();
e_prompt += banned();
e_prompt += ownership_warn("lib/services/attribution.dart, lib/providers/feeding_provider.dart, lib/providers/sleep_provider.dart, lib/providers/diaper_provider.dart, lib/providers/weight_provider.dart, lib/providers/height_provider.dart, lib/providers/water_provider.dart, lib/providers/note_provider.dart, lib/providers/symptom_provider.dart, lib/providers/medication_provider.dart, lib/providers/milestone_provider.dart, lib/providers/vaccine_provider.dart, lib/providers/appointment_provider.dart, lib/providers/mother_meal_provider.dart, lib/providers/mother_water_provider.dart, lib/providers/mother_walk_provider.dart, lib/providers/mother_sleep_provider.dart, lib/providers/baby_profile_provider.dart, lib/screens/daily_history_screen.dart, test/attribution_test.dart");
e_prompt += "\nYOUR JOB. FIRST read those providers (add/update), daily_history_screen.dart, and lib/models/sync_meta.dart / sync_meta_provider if Agent C already added them. If SyncMeta is missing, create a tiny attribution helper that no-ops until the box exists.\n";
e_prompt += "On add() of each list notifier, after put, record SyncMeta (or call Attribution.touch(id, collection)) with updatedAt=now, createdBy from auth if signed in else empty, dirty=true. ";
e_prompt += "On update(), bump updatedAt and dirty. Do NOT change Hive TypeAdapter field order of the domain models.\n";
e_prompt += "History: if createdByName is set, subtitle or trailing shows that name; if it matches current user, show Tu / You (l10n youLabel if present). If unsigned, no extra label.\n";
e_prompt += "Keep existing CRUD tests passing — unknown id still does not insert. test/attribution_test.dart: touch writes meta; you-label helper.\n";
e_prompt += "Do not edit router. Return ok=true when add() records attribution and History can show a name.\n";

let be_jobs = [];
be_jobs.push(#{ prompt: b_prompt, label: "family-invite", capability_mode: "all", output_schema: status_schema });
be_jobs.push(#{ prompt: e_prompt, label: "created-by-history", capability_mode: "all", output_schema: status_schema });
let be_results = parallel(be_jobs);

let be_ok = 0;
let be_fail = 0;
if be_results != () {
    for r in be_results {
        if r != () && r.success == true && r.output != () && r.output.ok == true {
            be_ok += 1;
        } else {
            be_fail += 1;
        }
    }
}
log("Family+who agents finished: ok=" + be_ok.to_string() + " failed=" + be_fail.to_string());

// ---------- Phase 4: Sync service ----------
phase("Sync");
log("Launching Agent D — sync service and status");

let d_prompt = "You are Agent D for Cerebro v0.5: sync service, online/offline, Home status chip widget.\n";
d_prompt += tools_rule();
d_prompt += contract();
d_prompt += banned();
d_prompt += ownership_warn("lib/services/sync_service.dart, lib/providers/sync_status_provider.dart, lib/widgets/sync_status_chip.dart, test/sync_service_test.dart");
d_prompt += "\nYOUR JOB. FIRST read AuthService, FamilyService, remote_mappers, sync_meta, hive_boxes, home_screen (do not rewrite Home — only provide a chip widget), connectivity usage.\n";
d_prompt += "SyncStatus enum: synced, syncing, offline, signedOut, error.\n";
d_prompt += "SyncService: pull family records since lastPull, apply last-write-wins into the matching Hive boxes using mappers, then push dirty SyncMeta rows. ";
d_prompt += "Subscribe to Supabase realtime on records for the current family_id when signed in. Debounce. Never live-stream GPS; only upsert MotherWalk documents.\n";
d_prompt += "If unsigned or Supabase not configured: status signedOut/offline and no network calls. If connectivity none: Sem rede (local).\n";
d_prompt += "sync_status_provider watches the service. sync_status_chip.dart: small night-friendly chip using l10n syncSynced/syncSyncing/syncOffline if present.\n";
d_prompt += "Do not scatter Supabase in widgets. test/sync_service_test.dart: last-write-wins helper (newer wins; same id not duplicated) without network.\n";
d_prompt += "Return ok=true when SyncService + chip exist.\n";

let d_agent = agent(d_prompt, #{
    label: "sync-service",
    capability_mode: "all",
    output_schema: status_schema,
});

if d_agent == () || d_agent.success != true {
    log("Sync agent failed — integrator will fill gaps");
} else {
    log("Sync phase finished");
}

// ---------- Phase 5: Integrate ----------
phase("Integrate");
log("Wiring routes, Hive, SETUP.md, analyze, tests");

let integrate_prompt = "You are the integration engineer for Cerebro v0.5 family sharing.\n";
integrate_prompt += tools_rule();
integrate_prompt += contract();
integrate_prompt += banned();
integrate_prompt += "Auth+map ok/fail: " + ac_ok.to_string() + "/" + ac_fail.to_string() + ". ";
integrate_prompt += "Family+who ok/fail: " + be_ok.to_string() + "/" + be_fail.to_string() + ".\n";
integrate_prompt += "You MAY edit any Dart file, arb, android/ios, pubspec.yaml, test/, README.md, lib/CONTRACT.md, and you MUST write SETUP.md.\n";
integrate_prompt += "Do NOT flutter build / flutter run.\n\n";
integrate_prompt += "CHECKLIST:\n";
integrate_prompt += "1. HiveService registers SyncMeta 17 and FamilyCache 18 if used; initForTest opens boxes. Existing typeIds 0-16 field order unchanged.\n";
integrate_prompt += "2. supabase_flutter + connectivity_plus in pubspec. Config from dart-define only.\n";
integrate_prompt += "3. Routes /welcome /sign-in /sign-up /account /family /family-join. Four tabs only. Home still shows Feeding.\n";
integrate_prompt += "4. Home has SyncStatusChip. Account/family reachable (settings or Home secondary button).\n";
integrate_prompt += "5. SyncService is the only place that talks to Supabase records table besides FamilyService/AuthService.\n";
integrate_prompt += "6. Unsigned local mode works (widget_test, existing Hive tests).\n";
integrate_prompt += "7. createdBy labels on History when meta exists.\n";
integrate_prompt += "8. GPS walk is a synced record, not a live location stream.\n";
integrate_prompt += "9. l10n in all three arbs; flutter gen-l10n.\n";
integrate_prompt += "10. SETUP.md: create Supabase project, Auth email, SQL for families/family_members/records + RLS (members of family_id only), ";
integrate_prompt += "Realtime on records, dart-define, how to test two users (A creates family, B joins, offline feeding, sleep appears on A).\n";
integrate_prompt += "11. flutter analyze no errors. flutter test all pass. Add/fix auth/family/mapper/sync tests so they do not need network.\n";
integrate_prompt += "If analyze or tests fail, FIX and re-run until they pass.\n";
integrate_prompt += "Return ok=true only if analyze has no errors AND flutter test passes.\n";
integrate_prompt += "summary MUST list changed files, analyze result, test result, and the seven manual tests from the user request.\n";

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

let report = "# Cerebro v0.5 workflow result\n\n";
if verify_ok {
    report += "- Integrate: ok\n";
} else {
    report += "- Integrate: FAILED or incomplete\n";
}
report += "- Auth+map ok/fail: " + ac_ok.to_string() + "/" + ac_fail.to_string() + "\n";
report += "- Family+who ok/fail: " + be_ok.to_string() + "/" + be_fail.to_string() + "\n\n";
report += "## Integrator summary\n\n";
report += verify_summary;
report += "\n";

let report_path = write_scratch_file("v0-5-result.md", report);
complete(#{ path: report_path, ok: verify_ok, summary: verify_summary });
