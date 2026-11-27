# DRIFT Project Status & Audit Report

**Date of Audit:** 25 November 2026  
**Stack:** Flutter (Android-first), Supabase (PostgreSQL 17), Google Maps, UPI Intents  
**Live Supabase Project Ref:** `fnncdxqxspplrcjerocd` (`DRIFT`, Region `ap-northeast-1`)  
**Git Baseline:** `34bf53a` (Branch: `phase-2-foundation`)

---

## 1. Executive Summary

DRIFT is being transitioned from an initial single-customer prototype into a production-grade, two-sided platform connecting **Car Owners** with **Garages & Service Centers**. 

Phase 2 (Foundation & Data Security) has been completed. The backend schema, RLS policies, trigger-based profile provisioning, private storage buckets, and repository architecture are now active and verified against both live Supabase PostgreSQL and the running Android emulator.

---

## 2. Component Status Breakdown

### 2.1 Customer Experience (Car Owner)

| Component | Status | Details |
|---|---|---|
| **Splash Screen** | Completed | Letter-by-letter reveal ("Drift") with progressive blur removal and smooth opacity fade. |
| **Sign-In Flow** | Completed | Google Sign-In with Credential Manager integration, aligned with `com.drift.vehiclecare` OAuth credentials. |
| **Silent Session Restore** | Completed | Restores session on cold start and routes returning users directly to `MainScreen`. |
| **Onboarding (New User)** | Completed | Collects basic details (Owner name, Car name, RC, Odometer, Fuel type) with read-only email. Auto-provisions profile and vehicle in Supabase with RLS. |
| **Multi-Vehicle Support** | Completed | Full multi-vehicle lifecycle: fetch all vehicles, active vehicle persistence in local state and SharedPreferences, vehicle selector bottom sheet in AppBar, and "+ Add Another Vehicle" workflow. Tested with real Supabase persistence. |
| **Vehicle Passport** | In Progress | Data foundation established via `service_records` and `fuel_records`. Shareable tokens and PDF export scheduled for Phase 4. |
| **Document Vault & Expiries** | Completed (Foundation) | Storage buckets `vehicle-documents`, `service-photos`, and `payment-proofs` provisioned with RLS. `DocumentRepository` implemented. |
| **Garage Discovery (Maps)** | Pending | Scheduled for Phase 3. `GarageRepository` abstract interface and stub created. |
| **Bookings & Smart Job Cards** | Pending | Scheduled for Phase 6 & 7. `BookingRepository` abstract interface and stub created. |
| **UPI Direct Payment** | Pending | Scheduled for Phase 8. `payment-proofs` storage bucket ready. |

### 2.2 Garage Experience (Garage Owner / Technician)

| Component | Status | Details |
|---|---|---|
| **User Roles** | Completed | `public.user_roles` table created with RLS (`customer` vs `garage_owner`). Role checks in `AuthRepository`. |
| **Garage Onboarding & Profile** | Pending | Scheduled for Phase 3. |
| **Garage Dashboard** | Pending | Scheduled for Phase 3. |
| **Connection QR & Consent** | Pending | Scheduled for Phase 5. |
| **Job Card Lifecycle** | Pending | Scheduled for Phase 7. |
| **Invoice & UPI Settings** | Pending | Scheduled for Phase 8. |

---

## 3. Live Supabase Database State

Direct inspection of live Supabase project `fnncdxqxspplrcjerocd` via MCP:

### 3.1 Tables & Row Level Security (RLS)
- `public.profiles`: RLS enabled with `SELECT`, `INSERT` (`auth.uid() = id`), `UPDATE`, and `DELETE` policies.
- `public.user_roles`: RLS enabled with `user_id = auth.uid()` policies. Supports `customer` and `garage_owner` roles.
- `public.vehicles`: RLS enabled (`user_id = auth.uid()`). Extended with `vin`, `engine_number`, `variant`, `color`, and `archived_at` columns. Global uniqueness dropped to allow multi-owner lifecycle.
- `public.service_records`: RLS enabled (`ALL` scoped via `vehicle_id` ownership). Tested and verified live with real logged entries.
- `public.fuel_records`: RLS enabled (`ALL` scoped via `vehicle_id` ownership). Primary key `id UUID DEFAULT gen_random_uuid()` added.
- `public.reminders`: RLS enabled (`ALL` scoped via `vehicle_id` ownership).

### 3.2 Authentication & Triggers
- Trigger `on_auth_user_created`: Automatically creates a `public.profiles` row upon Google OAuth user signup with fallback display name.
- Backfilled all 4 registered Google users into `public.profiles`.

### 3.3 Storage Buckets
- `vehicle-documents`: Private bucket with RLS restricting uploads and reads to `auth.uid()::text = (storage.foldername(name))[1]`.
- `service-photos`: Private bucket for job card and service inspection media.
- `payment-proofs`: Private bucket for UPI payment receipts.

---

## 4. Architecture & Repository Layer

1. **Repository Layer (100% Abstract Interface Coverage)**:
   - `AuthRepository` & `SupabaseAuthRepository`: Session management, user profile sync, role provisioning.
   - `VehicleRepository` & `SupabaseVehicleRepository`: Multi-vehicle CRUD, active vehicle selection, soft archiving.
   - `ServiceRepository` & `SupabaseServiceRepository`: Service history CRUD linked to vehicles.
   - `FuelRepository` & `SupabaseFuelRepository`: Fuel fill-up log CRUD linked to vehicles.
   - `ReminderRepository` & `SupabaseReminderRepository`: Vehicle maintenance reminders and toggle state.
   - `DocumentRepository` & `SupabaseDocumentRepository`: Binary upload/download to Supabase Storage.
   - `GarageRepository` & `SupabaseGarageRepository`: Garage discovery interface.
   - `BookingRepository` & `SupabaseBookingRepository`: Service appointments interface.
2. **Quality Verification**:
   - `flutter analyze lib test`: 0 errors, 0 warnings.
   - `flutter test`: 11/11 tests passing (including models, serialization, and repositories).
   - Real Device / Emulator Verification: Tested end-to-end on `emulator-5554` (adding a vehicle and logging a service persisted directly to Supabase).

---

## 5. Phase Progress Checklist

- [x] **Phase 1: Audit and Status** (Completed)
- [x] **Phase 2: Foundation & Data Security** (Completed)
- [x] **Phase 3: Service Requests, Garage Quotes & Demo Directory (V2)** (Superseded / Simplified)
- [x] **Phase 4: Minimalist Refocus — Reminders, Session Costs, Monthly Finance & Manual Renewals** (Completed)
  - Removed extra bloat: odometer tracking, automated insurance/PUC telemetry, fuel logs, bookings marketplace, fancy multi-color icons, and dummy data
  - Customizable upcoming car repair checkup reminders (`public.reminders`) per selected vehicle
  - Checkup completion prompts for repair session cost (`public.service_records`) with standalone extra work expense logging
  - Per-vehicle Monthly Finance Report with month selector, 6-month trend bars, and session breakdown
  - Manual time-left entry for PUC (`vehicles`), Insurance (`vehicles`), and Driving Licence (`profiles.dl_expiry_date`)
  - Multi-vehicle garage switching with strict per-vehicle data isolation
  - Zero dummy data on new accounts; real Supabase sync on login
- [ ] **Phase 5: Garage Connect & QR Consent** (Pending)
- [ ] **Phase 6: Booking Management (Advanced Calendaring)** (Pending)
- [ ] **Phase 7: Smart Job Cards & Inspections** (Pending)
- [ ] **Phase 8: Invoices & UPI Direct Payments** (Pending)
- [ ] **Phase 9: Realtime Notifications & Local Reminders** (Pending)
- [ ] **Phase 10: End-to-End Verification & Hardening** (Pending)
