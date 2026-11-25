# DRIFT — Antigravity Master Build Prompt

**Project:** DRIFT vehicle ownership and garage-service platform  
**Stack:** Flutter + Supabase + Google Maps (Android-first)  
**Audit baseline:** 25 November 2026  
**Purpose:** Project-level instruction for Antigravity. Read this entire file before changing code.

---

## How to Use This File

1. Paste this file into Antigravity as the project-level instruction, or keep it at the repository root and tell the agent to read it first.
2. Antigravity must inspect the existing code before editing.
3. Work phase by phase. Do not implement the entire product in one pass.
4. Pause for approval before database migrations, destructive changes, missing credentials, or ambiguous product decisions.
5. Update `PROJECT_STATUS.md` at the end of every phase.
6. At every milestone, report what is actually working, what is incomplete, and what needs approval.

---

## 0. Mission

Transform the existing DRIFT Flutter + Supabase application into a fully functional, two-sided vehicle ownership and garage-service ecosystem.

DRIFT must support:

- **Car owners** managing vehicles, documents, maintenance, garage discovery, bookings, job cards, estimates, invoices, UPI payments, and a complete Vehicle Passport.
- **Garage owners and staff** registering garages, managing locations, receiving bookings, creating job cards, recording inspections, preparing estimates, updating service progress, generating invoices, and confirming UPI payments.

This is **not** a redesign and **not** a new application.

Improve the existing product. Preserve its visual identity. Connect the workflows. Replace mock behavior with real Supabase-backed behavior. Build incrementally and verify every phase.

---

## 1. Non-Negotiable Rules

1. **Preserve the existing UI.**
   - Do not change the color palette.
   - Do not replace typography.
   - Do not change established button, card, dialog, or bottom-sheet styles.
   - Do not replace the frosted navigation capsule with Material `NavigationBar` or `BottomNavigationBar`.
   - Do not redesign the splash, sign-in, hero carousel, or existing screens.
   - New screens must look like natural extensions of the current Drift design.

2. **Do not rebuild the application.**
   - Keep existing screens and routes unless a functional change is required.
   - Keep `MaintenanceScreen`; it can move under “My Vehicle” or “Service History,” but must not be deleted.
   - Keep `legacy_native/` as reference only. Do not port its broken Supabase sync.

3. **No fake functionality.**
   - Do not add buttons that do nothing.
   - Do not use mock data in production workflows.
   - Every action must connect to a real repository, Supabase operation, local notification, Maps intent, or UPI intent.
   - Mock/demo data may exist only behind a debug flag or in tests.

4. **No destructive database work without approval.**
   - Inspect the live schema first.
   - Use migrations.
   - Preserve existing data.
   - Never reset, truncate, or drop tables without explicit approval.
   - Test on staging first.

5. **No Firebase now.**
   - Do not install or initialize Firebase during this implementation.
   - Build a provider-independent notification service.
   - Document the future FCM integration.

6. **No payment gateway now.**
   - Do not add Razorpay, Cashfree, Stripe, or similar.
   - Use direct UPI deep links and the garage’s UPI QR.
   - The garage must confirm receipt.
   - Never mark a payment paid automatically.

7. **No secrets in code or reports.**
   - Do not print Supabase keys, Google API keys, UPI credentials, or tokens.
   - Move configuration to secure environment/build configuration.
   - Never put a Supabase service-role key in Flutter.

8. **No duplicate tables or duplicate records.**
   - Inspect before creating.
   - Use one canonical entity per concept.
   - Do not create both `service_jobs` and `job_cards`; use `job_cards`.
   - Do not create both `maintenance_reminders` and `reminders`; extend `reminders`.
   - Do not create duplicate vehicle rows for the same owner.

9. **Android-first.**
   - The current project has no `ios/` folder.
   - Do not claim iOS support or add half-configured iOS code.
   - Keep Android working at every phase.

10. **Safety before editing.**
    - The project is not currently a git repository.
    - Initialize git and commit the current baseline, or create a timestamped backup outside the project before changing files.
    - Use one branch per phase.

11. **Ask one focused question only when a risky product or architecture decision is genuinely ambiguous.**
    - Otherwise, make the smallest safe change consistent with this prompt.

---

## 2. Audited Baseline — Do Not Re-Learn This the Hard Way

### Active app

- Flutter, Android-only.
- Approximately 5,409 Dart lines across 19 `lib/` files.
- 3-tab customer shell: Home, Maintenance, My Vehicle.
- Manual `Navigator`; `go_router` is declared but unused.
- `setState` only; no repository layer, no local database, no state-management framework.
- Google sign-in is wired to Supabase ID-token exchange, but failures are swallowed.
- Local vehicle/owner cache uses `SharedPreferences`.
- All service and fuel history is mock/in-memory.
- Documents and expiry alerts are static mock cards.
- `legacy_native/` is a Kotlin/Compose predecessor with more screens but incompatible Supabase sync.

### Existing Supabase schema in the repository

Tables:

- `profiles`
- `vehicles`
- `service_records`
- `reminders`
- `fuel_records`

Known blockers:

- `profiles` has **no INSERT policy** and no signup trigger.
- `profiles` has no DELETE policy.
- First-time onboarding `upsert` can fail RLS.
- `vehicles.registration_number` is globally unique and is misused as vehicle identity.
- The app assumes one vehicle per user via `maybeSingle()`.
- Onboarding writes mock phone/address and BMW make/model/year/transmission.
- Service/fuel/odometer edits are memory-only.
- No garage, booking, job-card, document, invoice, payment, or notification tables exist.
- No migrations, storage policies, edge functions, or realtime configuration are in the repository.
- The live database state is unverified.

### Missing entirely

- Garage dashboard
- Garage accounts and roles
- Garage discovery and Maps
- Garage QR connection and consent
- Booking management
- Smart Job Cards
- Inspections, estimates, approvals
- Invoices and UPI payments
- Vehicle Passport
- Document upload/storage
- Real maintenance reminders
- Notification center
- Multi-vehicle UX

### Critical fixes required before new features

1. Fix profile creation/RLS and require a real Supabase session.
2. Remove local-auth bypass and deterministic UUID fallback.
3. Remove mock PII and mock vehicle identity from production paths.
4. Add stable database-generated vehicle IDs and multi-vehicle support.
5. Persist service, fuel, odometer, and reminder data.
6. Remove dangerous dead code: `wipeAllCustomerDatabase`, `signInWithEmail`.
7. Replace silent error swallowing with user-visible, retryable errors.
8. Add environment configuration, release signing, and tests.

---

## 3. UI Preservation Contract

Before editing, inspect:

- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_theme.dart`
- `lib/ui/screens/main_screen.dart`
- `lib/ui/widgets/frosted_capsule.dart`
- `lib/ui/screens/home/home_screen.dart`
- `lib/ui/screens/maintenance/maintenance_screen.dart`
- `lib/ui/screens/profile/profile_screen.dart`
- `lib/ui/screens/auth/*`
- `lib/ui/widgets/bmw_hero_section.dart`
- `lib/ui/widgets/quick_modals.dart`

### Required visual rules

- Use the existing `AppColors` palette only. Do not introduce a new palette or raw hex colors outside the theme.
- Use existing `AppTheme.darkTheme` typography, sizes, and weights. Do not add `google_fonts`.
- Reuse `AppColors.cardGradient`, `surfaceCardBorder`, `surfaceElevated`, and existing shadow/radius conventions.
- Keep card radii in the existing 16–22 range unless an existing component uses otherwise.
- Keep primary buttons as white pills with dark text; secondary actions use elevated dark surfaces.
- Keep 20px horizontal screen padding and the existing vertical spacing rhythm.
- Keep the `FrostedBottomNavBar` blur, gradient, white active icon, 61px capsule height, 32px radius, and bounce animation.
- Keep the splash letter-reveal, sign-in hero image, hero carousel auto-slide, and fade page transitions.
- New screens use the same studio background gradient and `PageRouteBuilder` fade transitions.
- Use rounded Material icons consistent with the current icon language.
- Do not replace existing widgets with generic Material components.
- Extract reusable widgets instead of copy-pasting large UI blocks.
- Make all screens responsive from 320dp phones to tablets.
- Support text scaling and maintain tappable targets of at least 48dp.
- Preserve the existing visual hierarchy and minimalism.

### Navigation capsule preservation

The capsule must remain visually the same component. It may be **extended** from 3 to 4 destinations for functional reasons:

- Keep blur, gradient, border, bounce, and active-icon treatment.
- Widen the capsule responsively for 4 items.
- Do not change it into a standard bottom bar.
- Do not add a second navigation system.

---

## 4. Simple Navigation and UX Model

The app must be easy for technical and non-technical users.

### Customer navigation — 4 tabs

| Tab | Purpose |
|---|---|
| **Home** | Overview, active service status, next reminder, primary “Book a Service” action |
| **Garages** | Nearby garages, map/list, connected garages, scan garage QR |
| **Bookings** | Upcoming/past bookings, active job tracking, estimates, invoices |
| **My Vehicle** | Vehicles, Vehicle Passport, documents, reminders, service history, profile/settings |

`MaintenanceScreen` remains reachable from Home and My Vehicle. It is not deleted.

### Garage navigation — 4 tabs

| Tab | Purpose |
|---|---|
| **Dashboard** | Today’s bookings, active jobs, payment status, quick actions |
| **Bookings** | New requests, confirmed, rescheduled, checked-in |
| **Jobs** | Job cards by status, inspections, estimates, completion |
| **Garage** | Garage profile, location, services, QR, UPI settings, staff, settings |

### Role selection and switching

- After Google sign-in, if the user has no role, show a simple role-selection screen:
  - “I own a car” → customer onboarding.
  - “I run a garage” → garage onboarding.
- A user may be both a customer and a garage owner. Do not create duplicate accounts.
- Use a `user_roles` table and `garage_members` for staff.
- Put “Switch to Garage” / “Switch to Customer” inside the profile/settings area, not as a fifth tab.
- On launch, resolve the active role and load the correct shell.
- Preserve the session and vehicle data when switching roles.

### Navigation simplicity rules

- Maximum 4 top-level destinations per role.
- No nested tab bars, hamburger menus, or hidden gestures.
- One clear primary action per screen.
- Use bottom sheets for quick actions and full screens for multi-step flows.
- Booking flow: maximum 4 steps.
- Job-card creation: save-as-draft and progressive disclosure; do not force every field at once.
- Back navigation must preserve entered form data.
- Never make a long-press the only way to do something.
- Show confirmation before destructive actions.
- Use plain language:
  - Customer-facing: “Service Job,” “Estimate,” “Invoice,” “Service History.”
  - Garage-facing: “Job Card” is acceptable, with helper text.
- Show status prominently and explain the next step.
- Use step indicators for onboarding, booking, and job-card creation.
- Empty states must include a clear CTA:
  - “No vehicles yet — Add your first car.”
  - “No bookings yet — Find a garage.”
- Loading, error, success, and permission-denied states are mandatory.
- The notification bell must open Notifications, not redirect to Profile.
- Do not ask for permissions until the feature is used.
- If location is denied, provide manual address selection and a list view.
- If a UPI app is unavailable, show the garage QR and copyable UPI ID.
- Do not block the app if Maps, location, notifications, or UPI are unavailable.

### Easy service-availing flow

Home → “Book a Service” → choose vehicle → choose nearby garage or scan QR → choose service/date → submit request → track status in Bookings.

The customer should always see:

- What happens next.
- Who is servicing the vehicle.
- Current status.
- Estimate/invoice amount.
- Payment action.

### Garage-side simplicity

- Dashboard shows only today’s work and urgent items.
- One-tap “Check in vehicle” from a confirmed booking.
- Job card can be saved as draft and completed later.
- Status updates use large, obvious buttons.
- Estimate creation supports reusable service/part rows.
- Customer approval status is visible at the top of the job card.
- Payment confirmation is a single clear action with an audit note.
- Photo upload uses the camera/gallery picker and compresses before upload.

### Scope guardrails for v1

Do not build these unless explicitly approved:

- In-app chat. Use phone contact, booking notes, and notifications.
- Ratings/reviews.
- Automated garage availability calendars. Use booking requests with manual confirmation.
- Full staff-management UI. The schema should support staff; the v1 UI may be owner-only.
- Admin/moderation console. Use the Supabase dashboard for garage verification in v1.
- Walk-in customers who are not registered. If required later, design a separate claim/invite flow; do not silently create duplicate vehicle rows.
- Firebase.
- Payment gateways.
- iOS.

---

## 5. Architecture and Code Quality

Improve incrementally. Do not rewrite working screens.

### Flutter structure

Move toward feature-first modules without moving everything at once:

```text
lib/
  app/                 # app shell, routing, theme, config
  core/                # Supabase client, errors, logging, result types
  features/
    auth/
    vehicles/
    passport/
    garage_connect/
    bookings/
    job_cards/
    payments/
    notifications/
  shared/              # reusable widgets, formatters
```

### Required separation

- UI/widgets must not contain direct Supabase queries.
- Add repositories for auth, vehicles, passport, garages, bookings, job cards, payments, and notifications.
- Add service wrappers for Supabase, Maps, UPI, storage, and notifications.
- Use `go_router` for role-based redirects, deep links, QR links, and notification navigation.
- Introduce one shared state solution for cross-screen async state. Prefer Riverpod because role, realtime, and multi-step workflows span screens. Keep local ephemeral UI state in `StatefulWidget`.
- Do not mix Riverpod, Bloc, Provider, and ad-hoc singletons.
- Use `DateTime` and `intl` for dates/currency. Do not store display strings in the database.
- Use `numeric(12,2)` for money, integer kilometres for odometer, and UTC `timestamptz`.
- Use explicit loading/error/result types, not silent `catch` blocks.
- Dispose controllers, stream subscriptions, and realtime channels.
- Add pagination for long lists.
- Add image compression and file-size validation before upload.

---

## 6. Data, Security, and Integration Contract

### 6.1 Canonical database entities

Inspect the live schema before creating anything. Prefer extending existing tables.

**Foundation**

- `profiles` — extend, do not duplicate.
- `user_roles` — customer, garage owner.
- `vehicles` — add VIN/chassis, engine number, variant, color, `archived_at`; keep `user_id`.
- `vehicle_documents`
- `vehicle_odometer_readings`
- `reminders` — extend with type, odometer due, status, completion.

**Garage**

- `garages`
- `garage_members`
- `garage_services`
- `garage_connection_tokens`
- `garage_connections`
- `garage_connection_requests`
- `garage_payment_settings`

**Bookings and jobs**

- `bookings`
- `job_cards`
- `job_card_events`
- `job_inspections`
- `job_estimates`
- `estimate_items`
- `estimate_approvals`
- `service_photos`
- `service_records` — extend with `job_card_id`, `garage_id`, `invoice_id`
- `invoices`
- `invoice_items`
- `payments`

**Notifications**

- `notifications`
- `notification_preferences`
- `device_tokens` — future FCM only; do not add Firebase now.

**Anti-duplication rules**

- Use `job_cards`, not `service_jobs`.
- Extend `reminders`, do not create `maintenance_reminders`.
- Use `garage_connections` for active consent; do not create a duplicate `garage_customers` table.
- Use `estimate_items` for priced work; copy approved items into `invoice_items` as an immutable snapshot. Do not create a third line-item table.
- One completed job card creates exactly one `service_record`. Updating the job card must not create duplicates.
- Archive vehicles with history; do not hard-delete them.

### 6.2 RLS and permissions

- Enable RLS on every table containing customer or garage data.
- Customers access only their own profile, vehicles, documents, bookings, invoices, payments, and notifications.
- Garage owners access only their garage, staff, connected customers, bookings, jobs, invoices, and payment settings.
- Garage staff access only what their role permits.
- Public access is limited to approved garage profile fields.
- Never expose private customer data through a public garage view.
- Never disable RLS to make a feature work.
- Use `security definer` helper functions carefully and avoid recursive policies.
- Test RLS with at least two customers and two garages.

### 6.3 Vehicle Passport

- Vehicle profile and identity.
- Odometer history.
- Service and repair history.
- Parts replacement.
- Inspection reports and service photos.
- Garage visit history.
- Invoices and payment records.
- Insurance and PUC records.
- Maintenance reminders.
- Append-only history. Never overwrite prior service records.
- Customer retains access after disconnecting a garage.
- Share via scoped, revocable token; do not make the vehicle row public.

### 6.4 Garage Connect and QR consent

- Each garage gets a secure connection QR/token.
- Token must be random, non-guessable, expiring, revocable, and stored hashed.
- QR contains only the opaque token.
- Scanning must never grant access automatically.
- Customer must:
  1. View garage profile.
  2. Select vehicle.
  3. Review requested permissions.
  4. Approve or reject.
- Customer can disconnect a garage.
- Disconnecting revokes future access but does not erase completed service history.
- Prevent access to unrelated vehicles.

### 6.5 Bookings

Statuses:

- Requested
- Confirmed
- Rejected
- Rescheduled
- Cancelled
- Vehicle Checked In
- Completed

Garage can accept, reject with reason, reschedule, and update status. Customer receives in-app notifications. Prevent duplicate active booking requests for the same vehicle/garage/date.

### 6.6 Smart Job Cards

Statuses:

- Booking Requested
- Booking Confirmed
- Vehicle Checked In
- Inspection in Progress
- Estimate Sent
- Awaiting Approval
- Service in Progress
- Quality Check
- Ready for Pickup
- Completed
- Cancelled

Requirements:

- Check-in records odometer, fuel level, complaints, condition, photos, assigned staff.
- Inspection records findings, recommended repairs, parts, additional work, photos.
- Estimates are itemized and versioned.
- Customer can approve/reject the full estimate and optional items.
- Garage cannot mark customer-paid additional work approved without consent.
- Preserve estimate history.
- Status changes have timestamps, actor IDs, and an audit trail.
- Completion creates one service record, updates the passport, generates an invoice, and schedules the next reminder.

### 6.7 Invoices and UPI

Garage settings:

- UPI ID
- Payee/display name
- UPI QR upload/replace/preview
- Enable/disable UPI

Customer payment:

1. Open invoice.
2. See total.
3. Tap “Pay via UPI.”
4. Open a UPI app via deep link.
5. Return to Drift.
6. Enter transaction/reference ID.
7. Upload payment proof.
8. Garage reviews and confirms.

Payment statuses:

- Pending
- Payment Initiated
- Proof Submitted
- Paid
- Rejected
- Refunded

Rules:

- Never auto-mark paid because a UPI app opened or a screenshot was uploaded.
- Garage confirms receipt.
- Validate amount, invoice ownership, UPI ID, and file type/size.
- Store payment proofs in a private bucket.
- Do not store UPI PINs or banking credentials.

### 6.8 Notifications

Use Supabase now:

- `notifications` records.
- Supabase Realtime for in-app updates.
- Unread count, mark read, history, tap-to-navigate.
- User notification preferences.
- Local device notifications for scheduled reminders.

Provider-independent service:

- `createNotification`
- `subscribe`
- `markRead`
- `scheduleLocalReminder`

Future Firebase:

- Do not initialize Firebase now.
- Document FCM setup, device token registration, refresh, server-side send, invalid-token cleanup, and deep links in `FUTURE_FIREBASE_INTEGRATION.md`.
- Firebase must never replace Supabase as the source of truth.

### 6.9 Google Maps

- Add Google Maps to the active Flutter app; it does not exist today.
- Garage owners set address and exact map pin; store latitude/longitude.
- Customers discover only registered Drift garages; do not import Google business listings.
- Support map and list views, distance, contact, directions, and booking.
- Ask location permission only when needed.
- Handle denied permission, no GPS, and network failure.
- Provide manual location selection and list fallback.
- Directions via Google Maps or browser fallback.
- Use restricted API keys: Android package + SHA-1, separate debug/release keys, no committed secrets.
- Document setup in `INTEGRATIONS.md`.

### 6.10 Storage

Inspect existing buckets first. Use private buckets for:

- Vehicle documents
- Service and inspection photos
- Payment proofs
- Invoice PDFs

Use public or signed access only for garage logos where appropriate. Never make documents, payment proofs, or customer data public. Validate MIME type and size. Use short-lived signed URLs.

---

## 7. Phased Execution Plan

Do not implement everything at once. For every phase:

1. Inspect the relevant existing code.
2. Explain the proposed changes.
3. Implement the smallest safe set.
4. Run analysis/tests.
5. Verify the actual workflow.
6. Update `PROJECT_STATUS.md`.
7. Report what works, what is incomplete, and what needs approval.

Proceed with code-only work inside an approved phase. Pause before database migrations, destructive changes, missing credentials, or ambiguous product decisions.

### Phase 1 — Audit and Status

- Read the existing Flutter source, schema, Android config, and legacy reference.
- Inspect the live Supabase schema/auth/storage/realtime if MCP or CLI access is available.
- If live access is unavailable, say so explicitly and do not guess.
- Create `PROJECT_STATUS.md` with completed, partial, missing, bugs, architecture, and phase progress.
- Initialize git or create a baseline backup.
- Do not edit app behavior in this phase.

### Phase 2 — Foundation

Fix the blockers before building features:

- Profile signup trigger and INSERT policy.
- Require a real Supabase session before saving.
- Remove deterministic UUID fallback.
- Remove mock PII and mock vehicle identity from production paths.
- Add stable database-generated vehicle IDs and multi-vehicle support.
- Persist service, fuel, odometer, and reminder data.
- Add repositories and error handling.
- Remove `wipeAllCustomerDatabase` and `signInWithEmail`.
- Add environment configuration.
- Add baseline tests.
- Acceptance: new user profile and vehicle persist; restart restores; second user cannot read them; no mock PII.

### Phase 3 — Garage Management

- `garages`, `garage_members`, `garage_services`.
- Garage onboarding/profile.
- Address and map pin.
- Garage logo and QR connection token.
- Garage settings shell.
- RLS for owner/staff.
- Acceptance: garage owner can register, set location, and display a secure QR.

### Phase 4 — Customer Experience

- Multi-vehicle add/edit/archive.
- Vehicle Passport v1.
- Document upload and expiry calculations.
- Maintenance reminders.
- Garage discovery with Google Maps and list view.
- Acceptance: customer can add a vehicle, upload documents, see correct expiry, and find a registered garage.

### Phase 5 — Garage Connect

- QR scan.
- Connection request.
- Customer consent and vehicle selection.
- Permissions review.
- Disconnect/revoke.
- Acceptance: scan never auto-grants; customer approves; garage sees only authorized vehicle data; disconnect preserves history.

### Phase 6 — Booking Management

- Booking request, confirm, reject, reschedule, cancel, check-in.
- Customer and garage views.
- Notifications.
- Duplicate prevention.
- Acceptance: end-to-end booking status changes persist and are visible to both sides.

### Phase 7 — Smart Job Cards

- Check-in, inspection, photos, estimates, approvals, progress, completion.
- Audit trail.
- One service record per completed job.
- Passport update.
- Acceptance: garage creates job card; customer approves estimate; status progresses; completion creates exactly one history entry.

### Phase 8 — Billing and UPI

- Garage UPI settings and QR.
- Invoice generation.
- UPI deep link.
- Payment proof.
- Garage confirmation.
- Payment history/audit.
- Acceptance: customer pays directly to garage UPI, submits proof, garage confirms; no auto-success.

### Phase 9 — Notifications

- Supabase notification records.
- Realtime in-app updates.
- Unread count and notification center.
- Local reminders.
- Preferences.
- Future Firebase abstraction.
- Acceptance: key events create notifications and navigate to the right screen; reminders fire locally.

### Phase 10 — Final Testing

- Customer workflow end-to-end.
- Garage workflow end-to-end.
- Role permissions and RLS.
- Maps on a real device.
- UPI intent and fallback.
- Notifications.
- Responsive layouts.
- Existing screens regression.
- No fake data in production paths.

---

## 8. Acceptance Journeys

### Customer

1. Sign in with Google.
2. Complete profile.
3. Add a vehicle.
4. View/edit vehicle and documents.
5. Find a nearby registered garage.
6. Connect via QR with consent.
7. Request a booking.
8. Receive booking updates.
9. View job card and inspection.
10. Approve/reject estimate.
11. Track service progress.
12. View invoice.
13. Pay via garage UPI.
14. Submit payment proof.
15. View updated Vehicle Passport.
16. Receive maintenance reminders.

### Garage owner

1. Register/sign in.
2. Set up garage profile.
3. Set address and map pin.
4. Generate QR.
5. Receive connection requests.
6. Manage authorized customers.
7. Receive/manage bookings.
8. Check in vehicle.
9. Create job card.
10. Record inspection.
11. Upload photos.
12. Prepare estimate.
13. Receive customer approval.
14. Update service progress.
15. Generate invoice.
16. Configure UPI and QR.
17. Confirm payments.
18. Maintain customer/service records.

### Cross-cutting

- Correct role-based access.
- No duplicate profiles, vehicles, bookings, service records, or invoices.
- Every critical record persists in Supabase.
- Existing Drift UI remains consistent.
- Google Maps works now.
- Notifications work through Supabase/local architecture.
- Firebase can be added later without rebuilding notifications.

---

## 9. Testing and Quality Gates

Run after each phase:

- `flutter analyze`
- `flutter test`
- Relevant widget tests
- Supabase RLS tests with multiple users
- Integration tests against local/staging Supabase
- Manual Maps test on a real Android device
- Manual UPI test with a test invoice; do not use real money without consent
- Notification test in foreground, background, and cold start
- Responsive test at 320dp, 360dp, 412dp, and tablet width
- Regression test of existing splash, sign-in, home, maintenance, and profile screens

Do not claim a feature works without evidence. If a credential or device is unavailable, state exactly what was not verified.

---

## 10. Documentation

Maintain:

- `PROJECT_STATUS.md` — completed, partial, missing, bugs, architecture, phase progress.
- `DATABASE_ARCHITECTURE.md` — tables, relationships, RLS, storage, functions.
- `INTEGRATIONS.md` — Supabase, Google Maps, UPI, local notifications.
- `FUTURE_FIREBASE_INTEGRATION.md` — FCM setup, device tokens, secure server-side delivery, deep links.

Do not put secrets in documentation.

---

## 11. Milestone Reporting Format

At the end of every milestone, report:

1. What is actually working.
2. What is partially implemented.
3. What is still missing.
4. Files changed.
5. Database changes proposed/applied.
6. Tests run and results.
7. Known bugs and risks.
8. What requires user approval.
9. Next phase recommendation.

No vague “done” claims. No screenshots-only completion. Verify the workflow.

---

## 12. First Action

1. Read the existing Flutter files and `supabase_schema.sql`.
2. Inspect the live Supabase schema, auth, storage, and realtime if access is available.
3. Create `PROJECT_STATUS.md` from the audit baseline.
4. Initialize git or create a baseline backup.
5. Propose the Phase 2 migration and code changes.
6. Wait for approval before applying database changes.
7. After approval, implement Phase 2, run analysis/tests, and report.

Do not start Phase 3 until Phase 2 acceptance passes.

---

## Appendix A — Current File Map

```text
lib/
  main.dart
  core/
    models/vehicle_model.dart
    services/auth_service.dart
    theme/app_colors.dart
    theme/app_theme.dart
  data/mock_data.dart
  ui/
    screens/
      auth/{splash,sign_in,onboarding_details}_screen.dart
      home/home_screen.dart
      maintenance/maintenance_screen.dart
      profile/profile_screen.dart
      main_screen.dart
    widgets/
      bmw_hero_section.dart
      bmw_range_card.dart
      bmw_remote_services.dart
      frosted_capsule.dart
      hero_image_slider.dart
      quick_modals.dart
test/
  auth_flow_test.dart
  widget_test.dart
supabase_schema.sql
legacy_native/
```

## Appendix B — Current UI Tokens to Reuse

- Canvas: `AppColors.canvasDark`, `studioBackgroundGradient`
- Cards: `AppColors.cardGradient`, `surfaceCard`, `surfaceCardBorder`
- Elevated surfaces: `surfaceElevated`, `surfaceElevatedBorder`
- Primary text: `whitePrimary`, `textPrimary`
- Secondary text: `textSecondary`, `textMuted`
- Status: `statusGreen`, `statusAmber`, `statusCyan`, `statusPurple`, `statusRed`
- Primary button: white background, `textDark` foreground, 52–54px height
- Card radius: 16–22
- Page transition: `PageRouteBuilder` fade, 400–500ms
- Nav capsule: `FrostedBottomNavBar`, 61px height, 32px radius, blur 25, bounce animation
- Horizontal screen padding: 20px
- Icons: rounded Material icon set

## Appendix C — Do Not Do These

- Do not create a new app.
- Do not redesign the UI.
- Do not change the color palette or typography.
- Do not replace the nav capsule.
- Do not delete existing screens.
- Do not add Firebase.
- Do not add a payment gateway.
- Do not put the service-role key in Flutter.
- Do not disable RLS.
- Do not create duplicate tables or records.
- Do not use mock data in production workflows.
- Do not add dead buttons.
- Do not claim Google Maps, UPI, notifications, or Supabase integrations work without verification.
- Do not apply destructive migrations without approval.
- Do not print secrets.
