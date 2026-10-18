# Whole-Application Development Methodology — Defense Notes

Companion of the single main flowchart
[`flowcharts/whole-application-development-methodology.mmd`](flowcharts/whole-application-development-methodology.mmd)
("STAGE A → F", numbered steps 1–21). Everything is grounded in repository
artifacts (commit `47458c3`): the Git history itself, the dated Supabase
migration files, the GitHub workflow, test sources and configuration —
evidence anchor per claim in
[`whole-application-development-traceability.md`](whole-application-development-traceability.md).

## A. Where to Start

The verified starting point of the development process is the **research
brief**: PASAKAY exists to digitize the paper driver roster of SSLTODA
(Special Local Tricycle Operators and Drivers' Association, Barangay San
Luis, Antipolo City) for a Grade 12 STEM research project. From that brief
follow three fixed requirements: one application per role (commuter, driver,
research admin) against **one shared backend**, and permanent scope
exclusions — no GPS tracking, no payments, no ride dispatching. Those
boundaries were never changed during the project and are stated in the
in-app Terms, which the code honors (no location dependency anywhere).

Practical prerequisites before step 1 of the diagram can begin:

| Prerequisite | Why |
|---|---|
| Flutter SDK + Android toolchain | both mobile apps and the admin web build are Flutter (`pubspec.yaml`, SDK ^3.13.2) |
| A Supabase project | data, authentication, realtime, scheduled jobs and push-dispatch hooks all live there |
| GitHub account + repository | the team's entire process (branches, pull requests, CI) lives on GitHub; history starts 2026-09-15 |
| Firebase projects (only for the push stage) | Cloud Messaging is required for device pushes, one project per app |
| `.env` configuration discipline | every app reads its Supabase URL/anon key from an environment file at boot |

Nothing above assumes a planning document exists — **no requirements
documents, sprint boards or planning records are committed**. The oldest
dated artifacts are the migration files themselves (`20250906000000_init…`
through `20261017000000…`), which serve as the design record.

## B. Applications and Tools Used

Only tools with repository or session evidence are "Verified" or
"Inferred". Tools that could have been used but leave no evidence (Android
Studio, VS Code, Cursor) are **not claimed**; see §F.

| Application or tool | Purpose | Development stage | Evidence |
|---|---|---|---|
| Flutter / Dart | the framework and language for all three applications | C (and every later stage's rebuilds) | `apps/*/pubspec.yaml`, 19040-line initial commit, session builds | 
| Git + GitHub | version control, branches, pull requests, releases | all stages (A→F) | 24 commits, 4 merged PRs (`#1 Fixes`, `#2 toda-plate-…`, `#3 admin-activity-sweep`, `#4 audit-logs-…`) |
| Supabase PostgreSQL + migrations | data design, business rules, scheduled jobs | B, C, D (verification) | 36 dated migration files (`20260906…`→`20261017…`), 2 pg_cron jobs |
| Supabase Auth, Realtime, Edge Functions, pg_net | identity, live updates, push hooks | stage C steps 8–10 | auth services, realtime subscriptions, `functions/send-*-push` |
| Firebase Console + Cloud Messaging | device push delivery (two separate projects) | C step 10 | `google-services.json` per app, both configs committed |
| Flutter CLI (`flutter analyze`, `test`, `build apk`) | static analysis, unit tests, Android builds | D, E | test sources per app; executed 10-17 with all-pass results; debug APK outputs |
| GitHub Actions | CI/CD: builds the admin web on every `apps/admin/**` push, publishes to GitHub Pages | B (setup), E (deploy) | `.github/workflows/deploy-admin.yml`; public Pages site |
| Android device / emulator | manual smoke checks, token and banner verification | D, F | documented procedure in `apps/driver/README.md` (real device with Google Play); outcomes not recorded in repo |
| Mermaid Live Editor + mermaid-cli | rendering/validating documentation diagrams | F (documentation stage) | validated `.mmd` sources in `docs/` |
| Terminal (`curl`, read-only SQL checks) | smoke tests against the live stack | D, F | README test-send procedures; HTTP-401 probes of the Edge Function URLs |
| Supabase CLI | Edge Function deployment | C/D | **Unverified** — no CLI config or scripts exist; deployment happened outside the repo record |
| Android Studio / VS Code / Cursor | editing code | — | **Unverifyable** — no workspace metadata committed; no editor is claimed |

## C. Development Methodology (stage by stage)

Numbers match the flowchart nodes.

**Stage A — Planning and analysis (steps 1–2).** The problem and scope were
fixed first (roles, single backend, permanent exclusions), then the system
shape: three Flutter applications — driver (Android), customer (Android),
system-admin console (web) — sharing one Supabase backend. *Why:* decide the
platform contract before any code. *Evidence:* the three app folders exist
from the initial commit; exclusions are written into the in-app Terms.

**Stage B — Design, database and environment (steps 3–6).** The environment
(Flutter toolchain, Git, `.env` convention) came together with a
**data-model-first design**: terminals, shifts, drivers, commuters, the ride
chain, reviews and notifications were modeled as PostgreSQL before features
were wired to them, and the business rules were deliberately placed inside
the database — row-level security, SECURITY DEFINER workflow functions and
two minute-level pg_cron jobs — under the principle "the server refuses what
clients must not do". A working CI pipeline (admin → GitHub Pages) was set
up early, so every later change to `apps/admin/**` was automatically
deployable. *Evidence:* 36 dated migration files; `deploy-admin.yml` exists
since the 09-16 commit.

**Stage C — Application development; iterative cycles (steps 7–11).** The
three role apps were built feature by feature, each cycle pushing deeper
into the stack: (7) the Flutter UIs per role; (8) registration and login
with the mobile-number-to-Supabase-Auth mapping and the pending→approval
gate; (9) the ride lifecycle written as database functions (request →
accept/reject → booking → complete/flag) with rating-maintaining triggers;
(10) external service integration — Firebase Cloud Messaging through
Supabase Edge Functions for pushes, the device dialer/SMS as the human
contact channel; (11) research instrumentation: foreground sessions,
heartbeats and the action audit log surfaced in the admin dashboard.
*Evidence:* artifacts of each cycle in code and migrations (09-06 driver
prototype schema with its contract-ERD migration → 09-11 admin system →
09-15/16 monorepo consolidation and the booking/push commit → October
instrumentation).

**Stage D — Testing and defect correction; the loop (steps 12–14).** Every
feature cycle was gated by `flutter analyze` and unit tests (27 today,
per-app totals 10/9/8, all passing in the recorded 10-17 run); failures sent
the developer back into the branch — the repository records a real example
of this loop where one Postgres function needed **three successive fixes**
(`42P13 parameter rule`) on 10-15 before it merged. Device-level smoke
checks supplemented the automation, with configuration fixes looped back in.
*Why the loop exists:* the database holds the business rules, so an error
there must be caught before merge, not after release.

**Stage E — Integration, build, deployment (steps 15–19).** A finished
cycle was integrated through **pull requests**: four merged PRs record that
gate (Sep 22 "Adjustments", Oct 16 activity-sweep sweep, Oct 16/17 plate and
audit feature batches). After merge, artifacts were built and deployed:
debug APKs for device distribution and the admin web publication through
GitHub Actions. Build/config failures looped back to the rebuild (the
workflow fails loudly on missing secrets). *Evidence:* merge commits, build
outputs, the live Pages site and the Edge Function URLs answering 401.

**Stage F — Final verification and documentation (steps 20–21).** The
running system was checked against requirements with live-database reads and
real-device use; one **late requirement change** was processed in exactly
this manner — the association's feedback replaced the driver's license field
with a TODA plate (10-15 commit), which also produced the three-fix loop
above. Known gaps were left open and named (device-level push delivery;
manual DB re-check after the team rotated the database password). Finally
the scope froze and the documentation set was produced and validated
(system-analysis docs, then the defense suite, 10-17). Output: a committed,
verified system — GitHub `main`, the deployed admin console and device APKs.

## D. Why This Methodology Fits the Evidence

What the record genuinely supports: an **iterative, incremental delivery
process with an up-front data design** — database-led design first,
then feature cycles that each ended at tests, a pull-request merge and a
build. It is *not* claimed to be "Agile" in any ceremonial sense: no sprint
history, backlog, stand-ups or velocity are recorded anywhere, and the
earliest work predates the Git history. It is likewise not Waterfall: the
TODA-plate requirement change arrived in October and was absorbed without a
re-plan artifact — classic incremental adjustment. The most precise,
defensible sentence is: *"The evidence shows a database-first, iterative
incremental process on GitHub with pull-request integrations and automated
admin deployment; the exact original order before 2026-09-15 is inferred
from the dated migration files and cannot be verified further."* That
limitation is stated in the traceability table rather than papered over.

## E. Testing and Completion Criteria

Completion was treated as getting through five gates, in order:

1. **Code-level gate (executed):** `flutter analyze` clean in all apps;
   27 unit tests in 6 files all passing (driver 10/10, customer 9/9,
   admin 8/8, run 2026-10-17). These cover the fragile pure logic: mobile/TODA
   validation, dial/SMS URI building, notification routing and dedupe keys,
   driver-form rules, history-screen behaviors, audit-row parsing.
2. **Schema-level gate (continuous):** the database itself rejects invalid
   states — unique partial indexes (one pending request per pair, one review
   per booking), CHECK constraints on every status, RLS on user tables.
   These are constraints, not tests, and are presented as such.
3. **Integration gate (executed):** pull requests merged only after the
   loops above; realtime subscriptions, token RPCs and Edge Functions
   exist and respond (401 without auth proves deployment + auth branch).
4. **Build/deploy gate (executed):** debug APKs build from a clean tree;
   the GitHub Action publishes the admin web; the public Pages site loads.
5. **Field gate (partially open):** real-device behavior — including push
   banners landing on phones — is the documented manual procedure
   (`notify_driver` smoke send / curl), whose final results live with the
   team, not in the repository.

The distinction is kept everywhere: *code exists* → *tests exist* → *tests
were executed with recorded results* → *operation was observed on the live
stack*. Only the last, thinnest layer (field behavior) is unverified from
the repository.

## F. Limitations and Unverified Activities

- **Pre-history is invisible.** Work before the 2026-09-15 initial commit
  (including September 6 driver-prototype design) is inferred solely from
  migration filenames and their embedded dates.
- **No planning artifacts.** Requirements, boards, meeting notes, research
  instrument drafts: none committed. The scope statements survive only as
  in-app text and code.
- **Editor/IDE and machine details are unknowable** from the repo; they are
  deliberately absent from the diagram.
- **Supabase Edge Function deployment method** (CLI vs Dashboard import) is
  not recorded; only the deployed result is proven.
- **CI runs tests nowhere.** The only workflow builds and deploys the admin
  web; test execution is manual — which is also why the 10-17 execution
  evidence lives in the development transcript, not in an artifact.
- **Field outcomes unverified:** device push delivery, offline UX, multi-user
  soak — procedures exist, results unrecorded.
- **Live re-verification currently blocked** because the database password
  was rotated on 10-17 (the advised security step); claims resting on live
  introspection cite the earlier verified snapshot.

No application source, migration, or workflow file was modified for this
documentation task.
