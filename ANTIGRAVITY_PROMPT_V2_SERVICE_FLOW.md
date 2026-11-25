# DRIFT — Service Request, Garage Quote & Demo Garage Prompt

**Version:** V2 companion prompt  
**Use with:** `ANTIGRAVITY_MASTER_PROMPT.md`  
**Precedence:** Where this file conflicts with the master prompt, **this file wins**.

---

## 0. Purpose of This Prompt Set

This prompt set defines the revised service-availing workflow for DRIFT:

1. **No dummy customer data.**  
   Vehicles, owners, service history, fuel records, documents, bookings, invoices, payments, and notifications must come from real users and sync to Supabase.

2. **The only allowed demo data is the garage directory.**  
   Seed a small set of clearly marked demo garages nearby so garage discovery and service requests can be tested. Do not seed fake customers, vehicles, service records, bookings, invoices, payments, reviews, or UPI details.

3. **A customer logs a service request by choosing what they need.**  
   Show standard service types plus an **Other** option with custom text.

4. **The customer does not enter any cost.**  
   The selected garage receives the request, reviews it, and sets the price by sending a quote.

5. **The garage must be a registered Drift garage.**  
   The customer selects from active registered garages in the app. No free-text garage entry. Only registered Drift garages appear.

6. **The existing Drift UI, colors, animations, cards, and frosted navigation capsule must be preserved.**  
   This is a workflow change, not a redesign.

---

## 1. Data Policy — No Dummy Customer Data

### Remove from production paths

- `MockData.initialVehicle`
- `MockData.initialOwner`
- `MockData.initialServices`
- `MockData.initialFuel`
- Hardcoded insurance/PUC day counts
- Hardcoded service centres, costs, dates, and notes
- Prefilled owner names, phone numbers, addresses, registration numbers, and odometer values

### Required behavior

- A new customer starts with:
  - No vehicles
  - No service history
  - No fuel history
  - No documents
  - No bookings
  - No invoices
  - No payments
  - No notifications
- Show useful empty states with a clear CTA.
- Onboarding must never prefill “Victor Vance,” a BMW, a mock plate, or a mock odometer.
- Every saved record must use the authenticated user’s Supabase ID and database-generated IDs.
- Do not show a success state until the Supabase write succeeds.
- If the write fails, keep the draft and show a retryable error. Do not silently continue.
- Local cache is a read cache, not the source of truth.
- `MockData` may remain only for tests or an explicitly enabled demo mode. It must not be imported by production screens.

### Allowed seed data

Only these may be seeded:

- Demo garages
- Their service catalog
- Their location and contact details

Every demo garage must have:

- `is_demo = true`
- A visible “Demo” label in the UI
- No fake reviews or ratings
- No fake customers, bookings, invoices, or payments
- No invented UPI ID

Demo garages must not be presented as real verified businesses. Run the seed only in development/staging unless the product explicitly wants demo garages in production.

---

## 2. Revised Customer Service Flow

### Entry points

- Home → “Request a Service”
- Maintenance screen → replace the existing “Log” action with “Request Service”
- Garage profile → “Request Service”
- Garage QR → preselect the garage, then continue the same flow

### Step 1 — Select vehicle

- Show the customer’s saved vehicles.
- If none, show “Add your first car” and route to the existing vehicle form.
- Do not prefill a mock vehicle.
- Show registration number, make/model, and odometer for confirmation.

### Step 2 — What do you need?

Show a simple grid/list of service types with icons:

- General Service
- Oil & Filter Change
- Brake Service
- Tyre Service
- Battery Service
- AC Service
- Car Wash & Detailing
- Denting & Painting
- Suspension & Steering
- Clutch & Transmission
- Electrical & Diagnostics
- **Other**

When **Other** is selected:

- Show a text field: “Describe the service you need.”
- Require 3–80 characters.
- Store the custom text on the request.
- Do not force the customer to choose a price or category.

Service types are system configuration, not fake customer data. They may be seeded in `service_catalog`.

### Step 3 — Choose a registered Drift garage

- Show only active registered garages.
- Provide map and list views.
- Show:
  - Garage name
  - Area/address
  - Distance
  - Services offered
  - “Demo” badge when applicable
  - Phone/contact
  - Directions
- Sort by distance when location is available.
- If location is denied, show a list and allow manual area selection.
- Do not show Google Maps business listings that are not registered in Drift.
- Do not allow free-text garage entry.
- If no registered garage is nearby, show an empty state and allow changing the area.

### Step 4 — Describe the problem

Collect:

- Customer complaint/description (required, minimum 10 characters)
- Preferred date
- Preferred time
- Optional photos (maximum 3, compressed, private bucket)
- Optional notes

Do **not** collect:

- Cost
- Estimate
- Price
- Labour charge
- Parts charge

### Step 5 — Review and send

Show a summary:

- Vehicle
- Service type or custom service
- Garage
- Preferred date/time
- Complaint/photos

Primary action: **Send Service Request**

After sending:

> “Request sent to [Garage]. They will review your vehicle and send a quote.”

Status: `requested`

No service record is created yet. No cost is shown yet.

---

## 3. Revised Garage Quote Flow

### Garage notification

When a request is submitted:

- Create a `notifications` record for the garage owner and authorized staff.
- Show an unread badge on the garage dashboard/bookings tab.
- Supabase Realtime updates the list immediately.
- Notification copy example:
  > “New service request from [Customer] for [Vehicle] — [Service Type].”

### Garage review screen

The garage sees:

- Customer name
- Vehicle and registration
- Service type/custom text
- Complaint and photos
- Preferred date/time
- Previous service history for that vehicle, if authorized
- Connection status

### Garage quote editor

The garage sets the price. The customer never does.

Each quote item supports:

- Service or part name
- Description
- Quantity
- Unit price
- Tax rate where applicable
- Line total
- Optional flag

Quote summary:

- Subtotal
- Tax
- Total
- Estimated duration
- Earliest available date/time
- Notes

Actions:

- Save draft
- Send quote
- Revise quote

### Quote notification

When sent:

- Notify the customer.
- Booking status becomes `quoted`.
- Customer sees:
  > “[Garage] sent a quote of ₹[amount] for [Vehicle].”
- Customer can:
  - Approve quote
  - Request changes
  - Reject quote

### Approval rules

- The garage cannot start customer-paid work before approval.
- Additional work found during inspection requires a revised quote and a new customer approval.
- Preserve every quote version. Do not overwrite history.
- Approval records the customer, timestamp, quote version, and total.
- Rejection records the reason.

### After approval

- Booking status becomes `confirmed`.
- Garage can confirm/reschedule the visit.
- At check-in, create the job card.
- Inspection, service progress, invoice, and UPI payment follow the master prompt.

---

## 4. Canonical Service Data Model

Inspect the live schema first. Do not duplicate existing tables.

### `service_catalog`

System configuration:

- `id`
- `name`
- `slug`
- `icon`
- `sort_order`
- `is_active`
- `is_other`

Seed the standard service types listed above. “Other” is a catalog row with `is_other = true`.

### `garage_services`

Optional garage-specific offerings:

- `garage_id`
- `service_catalog_id`
- `custom_name`
- `description`
- `is_active`

Do not require a price. The garage quotes after receiving the request.

### `bookings`

Use the existing `bookings` entity as the service request/booking record. Do not create a duplicate `service_requests` table.

Add:

- `customer_id`
- `vehicle_id`
- `garage_id`
- `service_catalog_id` nullable
- `custom_service_type` nullable
- `customer_complaint`
- `preferred_date`
- `preferred_time`
- `status`
- `quote_status`
- `cancelled_reason`
- `rescheduled_at`
- `checked_in_at`
- `completed_at`

**No cost columns on `bookings`.** All pricing lives in quotes/estimates and invoices.

Canonical booking statuses:

- `requested`
- `quoted`
- `confirmed`
- `rejected`
- `rescheduled`
- `cancelled`
- `checked_in`
- `completed`

Canonical quote statuses:

- `pending`
- `sent`
- `approved`
- `rejected`
- `revised`

### `job_estimates` and `estimate_items`

The garage’s quote uses the existing estimate model:

- `job_estimates.booking_id` nullable before check-in
- `job_estimates.job_card_id` nullable until check-in
- `job_estimates.version`
- `job_estimates.status`
- `job_estimates.subtotal`
- `job_estimates.tax_total`
- `job_estimates.total`
- `job_estimates.sent_at`
- `job_estimates.approved_at`

`estimate_items`:

- `estimate_id`
- `item_type` (`service`, `part`, `labour`, `other`)
- `name`
- `description`
- `quantity`
- `unit_price`
- `tax_rate`
- `line_total`
- `is_optional`
- `customer_decision`

### Completion

When the job is completed:

- Create exactly one `service_record`.
- Link it to `job_card_id`, `garage_id`, and `invoice_id`.
- Do not create a service record when the request is first submitted.
- Do not create duplicate history when the job card is updated.
- Update the Vehicle Passport.

---

## 5. UI Changes While Preserving the Existing Design

### Replace the old customer service dialog

- The existing `QuickModals.showLogServiceDialog` is a customer-side form with a cost field.
- Do not use it for the new customer request flow.
- Replace the Maintenance “Log” action with “Request Service.”
- Keep the same visual language: dark gradient cards, white primary button, rounded fields, bottom sheets.
- Do not add a cost field to the customer request.

### New screens

Use existing Drift styling:

- `RequestServiceScreen` — 4-step flow with progress indicator.
- `ServiceTypeSelector` — grid/list of service types with icons.
- `GaragePickerScreen` — map/list with distance and Demo badges.
- `ServiceRequestReviewScreen` — summary and send.
- `BookingDetailScreen` — status timeline, quote card, approve/reject.
- `QuoteReviewScreen` — itemized quote, total, approve/request changes/reject.
- `GarageRequestDetailScreen` — request review and quote editor.
- `GarageQuoteEditorScreen` — line items, totals, send.

### Visual rules

- Use `AppColors` only.
- Use `AppColors.cardGradient`, `surfaceElevated`, `surfaceCardBorder`.
- Keep 20px horizontal padding.
- Keep 16–22 card radius.
- Keep white primary buttons with dark text.
- Keep the frosted nav capsule and bounce animation.
- Use fade page transitions.
- Use rounded Material icons.
- Show step numbers and plain-language labels.
- Maintain at least 48dp tap targets.
- Support text scaling and responsive widths.
- Show loading, empty, error, success, and permission states.

### Customer-facing language

- “Request a Service”
- “What do you need help with?”
- “Choose a garage”
- “Send request”
- “Waiting for a quote”
- “Quote received”
- “Approve quote”
- “Request changes”
- “Reject quote”
- “No cost is entered by you. The garage will send a quote.”

### Garage-facing language

- “New request”
- “Send quote”
- “Quote sent”
- “Customer approved”
- “Customer requested changes”
- “Check in vehicle”
- “Create job card”

---

## 6. Demo Garage Seed Specification

Seed **6 demo garages** around Mumbai, matching the current app’s Mumbai-based demo context. Mark every one with `is_demo = true`.

| Demo garage | Area | Latitude | Longitude | Example services |
|---|---|---:|---:|---|
| Drift Demo Motors | Bandra West | 19.0596 | 72.8295 | General Service, Oil Change, Brakes |
| Drift Demo Auto Care | Worli | 19.0176 | 72.8170 | AC Service, Battery, Car Wash |
| Drift Demo Service Hub | Andheri West | 19.1364 | 72.8296 | General Service, Tyres, Suspension |
| Drift Demo Garage | Powai | 19.1176 | 72.9060 | Denting, Painting, Electrical |
| Drift Demo Car Care | Lower Parel | 19.0075 | 72.8302 | Car Wash, Detailing, AC Service |
| Drift Demo Auto Works | BKC | 19.0650 | 72.8670 | General Service, Clutch, Brakes |

### Seed rules

- `is_demo = true`
- `status = 'active'`
- `verification_status = 'demo'` or equivalent; do not claim real verification
- No fake ratings or reviews
- No fake UPI IDs
- No fake customers, vehicles, bookings, invoices, or payments
- Addresses and phone numbers may be demo values, clearly labeled
- Use a neutral placeholder or initials if no logo exists
- Put the seed in `supabase/seed/demo_garages.sql`
- Run only in development/staging unless production demo is explicitly requested
- The UI must show a “Demo” badge

### Nearby behavior

- Sort by distance when the customer’s location is available.
- If location is denied, show the list and allow manual area selection.
- If the customer is outside Mumbai, show the nearest demo garages with distance.
- Do not fabricate “nearby” results from Google business listings.

---

## 7. Notification Events for This Workflow

Create notifications for:

**Garage**

- New service request
- Customer approved quote
- Customer requested quote changes
- Customer rejected quote
- Customer cancelled request

**Customer**

- Quote received
- Quote revised
- Booking confirmed
- Booking rescheduled
- Vehicle checked in
- Service completed
- Invoice generated
- Payment confirmed/rejected

Use Supabase notification records and Realtime now. Do not add Firebase.

---

## 8. Permissions and RLS

- Customers can create requests only for their own vehicles.
- Customers can see only their own bookings, quotes, invoices, and payments.
- Garages can see requests only when the customer selected that garage.
- Garage staff see only their garage’s requests, subject to role.
- Demo garages are normal garage rows with `is_demo = true`; they follow the same RLS.
- No public access to customer names, phone numbers, vehicles, complaints, photos, quotes, or invoices.
- Public garage profile fields may be exposed only through an approved view or column set.

---

## 9. Acceptance Criteria

### Customer

1. A fresh account shows no vehicles, services, fuel, documents, bookings, or notifications.
2. Customer adds a real vehicle and it persists after restart.
3. Customer taps “Request Service.”
4. Customer selects a vehicle.
5. Customer selects a standard service type or “Other” with custom text.
6. Customer selects an active registered Drift garage.
7. Customer enters a complaint, preferred date/time, and optional photos.
8. The request form has **no cost field**.
9. Submitting writes the request to Supabase and notifies the garage.
10. Customer sees “Waiting for quote.”
11. Garage sends a quote.
12. Customer sees the itemized quote and total.
13. Customer can approve, request changes, or reject.
14. Approval updates the booking and notifies the garage.
15. No service record appears until the job is completed.

### Garage

1. Garage receives the request notification.
2. Garage sees the request in Bookings/Dashboard.
3. Garage can review the customer, vehicle, service type, complaint, and photos.
4. Garage can create a quote with line items and total.
5. Garage can save a draft or send the quote.
6. Garage sees customer approval/rejection.
7. Garage can confirm/reschedule/check in.
8. Garage cannot mark customer-paid additional work approved without consent.
9. Completion creates one service record and updates the passport.

### Data and UI

1. No mock customer data appears.
2. Only demo garages are seeded.
3. Demo garages are labeled.
4. Existing Drift colors, cards, buttons, typography, animations, and nav capsule remain consistent.
5. All critical records persist in Supabase.
6. RLS prevents cross-customer and cross-garage access.
7. Empty, loading, error, success, and permission states exist.
8. No dead buttons.
9. No free-text garage entry.
10. No cost input on the customer side.

---

## 10. Implementation Order for Antigravity

Do this only after the Phase 2 foundation is stable: auth, profile, stable vehicle IDs, and real Supabase persistence.

1. Remove mock data imports from production screens and add empty states.
2. Add `service_catalog` with the standard service types, including “Other.”
3. Seed the six demo garages and their service catalog.
4. Build the customer request flow: vehicle → service type → garage → complaint → review.
5. Write `bookings` to Supabase with status `requested`; no cost fields.
6. Add garage notifications and request detail.
7. Build the garage quote editor using `job_estimates` and `estimate_items`.
8. Add customer quote review and approval/rejection.
9. Add booking confirmation/reschedule/check-in.
10. Connect the existing job-card, invoice, UPI, and passport phases.
11. Run analysis, tests, RLS checks, and a real end-to-end request/quote workflow.
12. Update `PROJECT_STATUS.md`.

---

## 11. Do Not Do These

- Do not seed fake customers, vehicles, service history, fuel records, documents, bookings, invoices, payments, or notifications.
- Do not prefill the onboarding form with mock data.
- Do not show a cost field to the customer.
- Do not let the customer type a garage name.
- Do not show unregistered Google business listings as Drift garages.
- Do not create a service record when the request is submitted.
- Do not create duplicate service records when a job card is updated.
- Do not let the garage start chargeable work without customer approval.
- Do not auto-mark a quote or payment as approved.
- Do not add Firebase or a payment gateway.
- Do not redesign the UI or replace the nav capsule.
- Do not use `MockData` in production screens.
- Do not claim the flow works without an end-to-end test.

---

## 12. Milestone Report

At the end of this workflow milestone, report:

1. What works end-to-end.
2. What is still mock or incomplete.
3. Files changed.
4. Database migrations/seed applied.
5. Tests run and results.
6. RLS verification.
7. Known issues.
8. What needs approval.
9. Next phase recommendation.
