# Whole-Application Development Methodology — Traceability

Maps every stage and claim of
[`flowcharts/whole-application-development-methodology.mmd`](flowcharts/whole-application-development-methodology.mmd)
and its notes ([`whole-application-development-methodology.md`](whole-application-development-methodology.md))
to repository evidence at commit `47458c3`.

Statuses: **Verified** — direct artifact inspection or a session-recorded
execution; **Inferred** — reasonable interpretation of artifacts (flagged
how); **Unverified** — the repository cannot establish it. No credentials,
tokens or secret values appear here.

| Node | Step / claim | Evidence | Anchor | Status |
|---|---|---|---|---|
| A1 | Problem/scope: digital SSLTODA directory for Barangay San Luis research | project statements in the in-app Terms & Privacy texts and app READMEs | `apps/{driver,customer}/lib/core/utils/legal_content.dart` ("Official Terms and Privacy Policy text (Sept 2026)" commit `36aaf17`); `apps/driver/README.md` intro | Verified (text) / Inferred (original authorship) |
| A1 | Fixed exclusions: no GPS / payment / dispatch | Terms bullets + absence of location/payment code | Terms section "does not provide"; no location dependency in any pubspec; no payment code | Verified |
| A2 | Roles: commuter, driver, system admin | three app folders + role checks | `apps/{driver,customer,admin}/`, `admins`/`drivers`/`commuters` tables | Verified |
| A3 | Three apps, one Supabase backend | all three `supabase_config.dart` and pubspecs target the same project (`musogdwaxdyiatmnitkg`) | `.env.example` files, config fetch maps same URL | Verified |
| B1 | Environment: Flutter/Dart SDK, Git, `.env` convention | `environment.sdk ^3.13.2`; `.env.example` in every app; `.gitignore` | initial commit `a60f3a5` (2026-09-15, 232 files) | Verified |
| B2 | Data model first, migrations as design record | 36 migration files with embedded dates | earliest: `20250906000000_init_driver_schema.sql`, `20250906010000_pasakay_contract_erd_schema.sql`; latest `20261017000000_user_audit_and_commuter_activity.sql` | Verified (files) / Inferred (design-day order inside initial commit) |
| B3 | Rules inside the database | RLS + SECURITY DEFINER + cron counts | 43 RLS policies, 94 functions, 9 public triggers + 1 auth trigger, 2 pg_cron jobs (`process-schedule-notifications`, `reconcile-ride-workflow`) | Verified (live catalog, earlier session) |
| B4 | CI set up early (admin → GitHub Pages) | workflow targets `apps/admin/**` since `6b12d1e` | `.github/workflows/deploy-admin.yml`; GitHub Pages live (`marksangil.github.io/Pasakay/`) | Verified |
| C1 | Role apps built in Flutter | app code + UI screens | `apps/*/lib/features/**` (bookings, terminals, admin screens) | Verified |
| C2 | Registration + login + approval gate | auth services with pre-login status gate | `_assertLoginAllowed` (driver auth_service.dart L42-60; customer L46-67); `register_driver/commuter` migrations `20260915160000…`/`20260919…` | Verified |
| C3 | Ride lifecycle in DB functions + rating triggers | migration + client RPC references | `20260915130000_ride_request_booking_flow.sql` (L240/L341/L445); `refresh_driver_rating` trigger | Verified |
| C4 | Push via Edge Functions + FCM; dialer/SMS passthrough | functions, token tables, client service | `apps/admin/supabase/functions/send-{driver,passenger}-push/index.ts`; `push_notification_service.dart`; `contact_launcher.dart` | Verified |
| C5 | Research instrumentation | trackers + audit trail + admin viewers | `apps/{driver,customer}/lib/services/*_activity_tracker.dart`, `user_audit_trail.dart`, `20261017000000…` migration, admin sweep commit `ceb2a48` | Verified |
| D1 | Analyzer + unit-test gate, all passing | 6 test files; session-run results 10-17 | driver 10/10, customer 9/9, admin 8/8 (executed; no artifact committed) | Verified (execution) |
| D2 | Defect-fix loop is real | three successive RPC fixes on 10-15 | commits `49315f0`, `05cc2fc`, `e0eb7eb` ("Fix 42P13…", "default null on p_license…", "defaults on all params…") | Verified |
| D3/D4 | Device + database smoke level | procedures + known outcomes | `apps/driver/README.md` push § (real device required); manual checks recorded in sessions | Inferred (practice) / Unverified (outcomes) |
| E1 | Pull-request integration gate | 4 merged PRs | `44a1666` (PR #2), `4374220` (PR #3), `f29e829` (PR #4), `556e519` (PR #1, 09-22 "Adjustments") | Verified |
| E2 | Monorepo trunk shape | repo layout | `apps/{driver,customer,admin}` + `apps/admin/supabase/migrations` + docs | Verified |
| E3/E4 | Build & deploy gate; failures loop back | workflow fail-fast on missing secrets; APK builds | `deploy-admin.yml` L27-37 (`exit 1` if secrets missing); clean-tree debug APK builds Oct 17 | Verified |
| E5 | Artifacts deployed | live Pages site; Edge Function URLs | HTTP 401 probes 2026-10-17 (both functions); APKs installed user-side | Verified (Pages/functions) / Unverified (APK distribution reach) |
| F1 | Final verification + late requirement change | TODA plate replaced license; crash hardening | commit `3889340` (2026-10-15 "TODA plate replaces license, driver usage monitoring, history crash hardening"); migration `20261015000000…` | Verified |
| F2 | Honest open gaps named | device-lead verification + password rotation | push delivery unverified (see FCM traceability row 44); DB password rotated → live re-check blocked 10-17 | Verified (as limitation) |
| F3 | Scope freeze + defense documentation | docs commits | `6188ff0` legal edits; `02d3544`, `0df2a87` system-analysis; `30d550a`, `2dd47b5` defense suite; `47458c3` FCM chapter | Verified |
| F4 | Complete state | GitHub `main` at `47458c3`; Pages deployed; APKs built | `git ls-remote` shows `main == origin/main` | Verified |
| (process) | Iterative-incremental methodology (not Agile/Waterfall labels) | branch→PR→merge pattern, repeated fix loops, late requirement absorption | 24 commits `a60f3a5`→`47458c3`; 4 PRs; `3889340` + follow-up fixes | Verified (pattern) |
| (process) | No ceremonies/sprint records | absence of planning docs, boards, meeting minutes | repo inspection (`docs/` contains only analysis/defense docs) | Verified (absence) |
| (process) | Work before 2026-09-15 existed | migration dates precede first commit; initial commit itself includes that history | `20250906000000…` files inside a60f3a5 | Inferred |
| (process) | IDE/editor used | — | no workspace metadata committed | Unverified |
| (process) | Supabase CLI / deployment method for functions | — | no `config.toml`, no deploy scripts | Unverified |
| (process) | CI executes tests | workflow list has exactly one deployment workflow | `.github/workflows/deploy-admin.yml` only | Verified (no test CI = gap) |

## Companion evidence

- `docs/defense/SOURCE-TRACEABILITY.md` — the feature-level evidence base
  (45 rows) several rows above reference.
- `docs/defense/flowcharts/TRACEABILITY.md` — FCM-specific traceability
  (49 rows) for diagram stage C step 10 / D / E claims.
- Validation of this task's diagram: rendered headlessly with mermaid-cli,
  0 errors (out/whole-methodology.svg, 2026-10-17/18 sessions).
