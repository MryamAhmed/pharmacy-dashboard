# QA Audit — Home module (all tabs and related screens)

**Date:** 2026-12-17 · **Branch:** `development_branch` @ `70b5a26` · **Auditor:** Claude (static code audit)

> **Status (2026-12-17):** 9 of 34 findings fixed — all 4 **Highest** (QA-01 … QA-04) and all 5 **High** (QA-05 … QA-09). 25 remain open (13 Medium, 12 Low). Fixed items are marked ✅ below and described in the *Fix log* at the end. One new low-priority observation (QA-34) was added.

## Scope

Everything reachable from the bottom navigation after login:

| Area | Screens |
|---|---|
| Home tab | counters, quick actions, recent activity |
| Pharmacy Management tab | list, filters, search, card Verify → Pharmacy details (Pharmacy / Owner tabs, Verify / Reject) → Document preview (image / PDF) |
| Rate tab | list, star filters → Rate details (Reject = delete review) |
| Users tab | list, search → Doctor details (About / Rating tabs, Delete = block) |
| Shared pieces used by these screens | `call_api.dart`, `dio_client_service.dart`, `AppCachedImage`, `AppFilterTabsWidget`, `timeAgo` |

Out of scope: auth / login / splash.

## Method

1. Read every Dart file in `lib/features/home` (≈5,900 lines, 120 files) plus the shared code above, layer by layer: data sources → models → repositories → use cases → cubits / states → screens / widgets.
2. Compared the models against the real API payloads captured in the app logs (`Dashboard/pharmacies`, `Dashboard/GetRecent`) and the in-app screenshots.
3. Derived test scenarios per screen (null / empty fields, API failure, `success:false`, malformed data, long text, Arabic / RTL, double taps, refresh during load) and traced each through the code.
4. Ran `flutter analyze` (no issues) and `flutter test` (11 / 11 pass — but only 3 test files exist, see QA-22).

No app code was changed. Items that depend on server behaviour I could not observe are listed under **Needs live check** at the end.

## Summary

| Priority | Count | Meaning |
|---|---|---|
| **Highest** | 4 (✅ all fixed) | Shows false data to the admin, or hides real failures. Fix before any release. |
| **High** | 5 (✅ all fixed) | Wrong data, irreversible actions without safeguard, or crash paths. |
| **Medium** | 13 (✅ 11 fixed / closed, 2 waiting for a backend answer) | Incorrect / confusing behaviour with a workaround, quality and security hygiene. |
| **Low** | 12 (✅ all fixed / closed) | Polish, accessibility, maintainability. |

---

## Highest

### QA-01 ✅ FIXED — Pharmacy cards show hardcoded avatar, location, owner and time
- **Where:** [pharmacy_card_widget.dart:53](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L53), [:97](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L97), [:108](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L108), [:117](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L117)
- **What the admin sees:** every card shows avatar `b`, location `Rod El Farag`, `Owner: Hassan Mahmoud` and `2h ago`, whatever the pharmacy (visible in the screenshots — all 7 cards identical except the name).
- **Cause:** literal strings left from the design mock-up.
- **Fix:** use `pharmacy.pharmacyName.initials` (or `AppCachedImage` with `pharmacy.logo`), `pharmacy.address`, `l10n` "Owner: {name}" with `pharmacy.ownerName`; remove the time (the API sends no created date) or ask the backend for one.

### QA-02 ✅ FIXED — Rate details shows a fake "previous ratings" line
- **Where:** [rate_details_previous_rate_widget.dart:16](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_previous_rate_widget.dart#L16)
- **What the admin sees:** `Ahmed's previous ratings: 4.8, 4.7, 5.0, 4.9` on **every** review.
- **Cause:** hardcoded placeholder.
- **Fix:** hide the widget until the API provides the reviewee's previous ratings, or build it from real data.

### QA-03 ✅ FIXED — Verify / Reject / Delete / Block report success even when the server refuses
- **Where:** [call_api.dart:8-17](../lib/shared/data/network/call_api.dart#L8-L17) and [:94-108](../lib/shared/data/network/call_api.dart#L94-L108) (`callApiNoData`), used by `verifyPharmacy`, `unverifyPharmacy`, `blockDoctor`, `deleteRate`.
- **Scenario:** server answers `200 { "success": false, "message": "..." }`, or `200 { "success": true, "data": false }` for verify → app shows the done mark / closes the screen as if it worked. This matches the reported case: *Verify tapped, check mark shown, but the pharmacy is still `Pending` after reload.*
- **Cause:** the `body['success'] == true` check is commented out, so any 2xx counts as success; the `data` boolean the endpoints return is never read.
- **Fix:** in `callApiNoData` require `body is Map && body['success'] == true`; for verify/unverify also require `body['data'] == true / false` (or return the bool and check it in the repository). On mismatch return a `Failure` with the server `message` so the SnackBar shows it.

### QA-04 ✅ FIXED — A failed first load looks like real "zero / empty" data on Home, Pharmacy and Rate
- **Where:** [home_tab_screen.dart:52](../lib/features/home/presentation/home_tab/screens/home_tab_screen.dart#L52), [pharmacy_management_screen.dart:51](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/screens/pharmacy_management_screen.dart#L51), [rate_screen.dart:32](../lib/features/home/presentation/rate_modules_tab/rate/screens/rate_screen.dart#L32)
- **Scenario:** no internet / 500 / timeout on first open → Home shows all counters as `0`, Pharmacy shows `0 registered` + "no pharmacies", Rate shows `0 reviews waiting` + empty. The admin cannot tell "nothing to do" from "request failed".
- **Cause:** the cubits store `state.error`, but these three screens never read it (only the Users tab does).
- **Fix:** mirror `DoctorsScreen`: when `state.error != null` and there is no data, show the localized error with a retry (pull-to-refresh already works on an empty `ListView`).

---

## High

### QA-05 ✅ FIXED — Owner national-ID document can never be opened (wrong JSON key)
- **Where:** [api_param_constatnts.dart:84](../lib/core/constants/api_param_constatnts.dart#L84) → `PharmasyDataModel.fromJson`
- **Evidence:** the real payload key is `ownerIdNumber` (see the `[PharmacyDebug] item:` log); the model reads `ownerNationalId`, which never exists → always `null` → the Owner tab's "National ID" **View** button is always disabled.
- **Fix:** read `ownerIdNumber` (keep `ownerNationalId` as fallback if unsure). Confirm with backend whether it is a document (data URI) or a plain number — if a number, show it as a text row instead of a document.

### QA-06 ✅ FIXED — Rate card says "for {reviewer}" instead of "for {reviewee}"
- **Where:** [rate_card_widget.dart:77-79](../lib/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart#L77-L79)
- **What the admin sees:** `test teSt  for test teSt` — the reviewer's name twice (screenshot of the Rate tab).
- **Fix:** `context.l10n.rateForUser(rate.revieweeName ?? '')`.

### QA-07 ✅ FIXED — Irreversible actions run on one tap with no confirmation
- **Where:** Delete user → [doctor_details_actions_widget.dart:41](../lib/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_actions_widget.dart#L41) (blocks the doctor); Reject Rating → [rate_details_bottom_navigators_widget.dart:48](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_bottom_navigators_widget.dart#L48) (**deletes** the review); Reject pharmacy → [pharmacy_details_actions_widget.dart:74](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_details_actions_widget.dart#L74); Verify from list card → [pharmacy_card_widget.dart:87](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L87).
- **Scenario:** an accidental tap (e.g. while scrolling the list) verifies a pharmacy or permanently deletes a review; there is no undo.
- **Fix:** a shared confirmation dialog (`AppConfirmDialog`) before block / delete / reject; optionally for the list Verify button too. Also consider renaming "Delete" to "Block" since that is what the API does.

### QA-08 ✅ FIXED — Home shows "Active Jobs" twice and never shows total reviews
- **Where:** [home_dashboard_items_widget.dart:40](../lib/features/home/presentation/home_tab/widgets/home_dashboard_items_widget.dart#L40) and [:79](../lib/features/home/presentation/home_tab/widgets/home_dashboard_items_widget.dart#L79)
- **What the admin sees:** two "Active Jobs = 11" cards (screenshot). `totalReviews` from `Dashboard/stats` is parsed but never displayed.
- **Fix:** confirm the 7 intended cards with design; most likely card 2 (or 5) should be "Reviews" → `totalReviews`.

### QA-09 ✅ FIXED — Malformed image / PDF data crashes the screen (red error screen)
- **Where:** [app_cached_image.dart:57](../lib/shared/presentation/widgets/app_cached_image.dart#L57) (`UriData.parse` inside `build`), [pdf_document_view_widget.dart:35](../lib/features/home/presentation/pharmacy_management_tab/document_preview/widgets/pdf_document_view_widget.dart#L35)
- **Scenario:** a `logo`, `profilePicture` or `taxCard` that starts with `data:` but is truncated / not valid base64 → `FormatException` thrown during build → Pharmacy details, Rate card/details or Document preview turns into an error screen. The `errorBuilder` only catches image-decode errors, not the parse.
- **Fix:** wrap the parse in `try/catch` and fall back to `AppImagePlaceholder`; in the PDF widget return `Future.error` from the catch so the existing `errorBuilder` shows the message.

---

## Medium

### QA-10 ✅ FIXED (a, c) · (b) needs backend — `timeAgo` is wrong for future / UTC timestamps and is English-only
- **Where:** [date_converter.dart:5-34](../lib/core/utils/date_converter.dart#L5-L34)
- **Problems:** (a) a timestamp slightly in the future (server clock ahead) prints `-37 sec ago`; (b) API dates have no `Z` (e.g. `2026-12-15T15:39:33.9047701`), so they are parsed as **local** time — if the server stores UTC, every "x h ago" is off by the UTC offset (2 h in Egypt) — *needs live check*; (c) "sec / min / h / d ago" are hardcoded English, so Arabic shows English.
- **Fix:** clamp negative durations to "just now"; parse as UTC when the server confirms UTC (`DateTime.parse('${s}Z')` or `.toLocal()`); move the labels to `l10n` with plural forms.

### QA-11 ✅ FIXED — Rate details shows the raw ISO timestamp
- **Where:** [rate_details_pending_widget.dart:30](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_pending_widget.dart#L30)
- **What the admin sees:** `Pending approval — submitted 2025-09-14T12:31:01.912…`.
- **Fix:** pass `timeAgo(...)` or a `DateFormat.yMMMd(locale)` result.

### QA-12 ✅ FIXED — Home greeting is always "Hello Aya"
- **Where:** [home_tab_screen.dart:46](../lib/features/home/presentation/home_tab/screens/home_tab_screen.dart#L46) → `AppConstants.homePlaceholderUserName`
- **Fix:** read the signed-in user's name from the login response / `GeneralCubit`.

### QA-13 ✅ FIXED — Missing names render as blank titles
- **Where:** pharmacy card name [pharmacy_card_widget.dart:65](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart#L65), pharmacy details header, recent-activity sentence, rate / doctor names.
- **Evidence:** one real pharmacy has `pharmacyName: null` (owner "Aya") → its card has no title (4th card in the screenshot); the details header shows an empty avatar and title.
- **Fix:** fall back to the owner name, then to an `l10n` "Unnamed pharmacy"; same pattern for other names.

### QA-14 ✅ FIXED — Long reviewer names overflow the Rate card
- **Where:** [rate_card_widget.dart:48-61](../lib/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart#L48-L61)
- **Scenario:** reviewer + "for {name}" longer than the card → yellow/black overflow stripe; the time is pushed off.
- **Cause:** nested `Row`s with no `Expanded` / `Flexible` around the name column.
- **Fix:** wrap the inner column in `Expanded` and give the names `maxLines: 1, overflow: ellipsis`.

### QA-15 ✅ FIXED — Pull-to-refresh failures are silent
- **Where:** all four cubits' `refresh()`.
- **Scenario:** pull to refresh with no internet → shimmer, then the old data comes back with no message; the admin believes the list is current.
- **Fix:** on a refresh error with data already shown, emit a one-off `actionError` and show a SnackBar (Pharmacy already has this pattern).

### QA-16 ✅ FIXED — Debug logs print personal data in every build
- **Where:** [pharmasy_remote_data_source.dart:45](../lib/features/home/data/datasources/pharmasy_remote_data_source.dart#L45), [pharmacy_cubit.dart:67, 104, 118](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart#L67), [pharmacy_datails_cubit.dart:63, 90, 111](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_datails_cubit.dart#L63)
- **Risk:** `debugPrint` also runs in release builds; the item log dumps owner names, phone numbers and birth dates to device logs. All are marked `TEMP DEBUG`.
- **Fix:** remove them, or guard with `if (Flavor.enableNetworkLogger)` / `kDebugMode`.

### QA-17 ✅ CLOSED (by design — product owner) — Quick actions and the Rate tab promise actions that do not exist
- **Where:** [quick_actions_widget.dart:46, 55](../lib/features/home/presentation/home_tab/widgets/quick_actions_widget.dart#L46), [rate_state.dart:33](../lib/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart#L33)
- **Problems:** "Approve Rating" opens a tab with no approve button (only "Reject Rating" = delete); "Verify Users" opens the Users tab where the only action is Delete/Block; the Rate tab says "Pending Ratings / N reviews waiting for approval" but lists **all** reviews (`pendingRates => rates`, no status filter).
- **Fix:** product decision — either add approve / verify endpoints, or rename the labels to what the screens do ("Review ratings", "Manage users", "{n} reviews").

### QA-18 ⏸ OPEN (needs backend answer) — "Users" counter and Users tab count disagree
- **Evidence:** Home shows `Users 6`; Users tab shows `2 registered` (screenshots).
- **Cause:** the tab hides blocked doctors ([get_doctors_usecase.dart:22](../lib/features/home/domain/usecases/get_doctors_usecase.dart#L22)) and lists doctors only, while `totalDoctors` comes from the server — *needs live check* of what `totalDoctors` counts.
- **Fix:** align definitions with backend, or label them differently ("Users" vs "Active doctors").

### QA-19 ✅ FIXED (hidden) — Fields that are always "—" or always disabled
- **Where:** license expiry / license number [pharmacy_information_section_widget.dart:46-52](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_information_section_widget.dart#L46-L52), pharmacy-license **View** (always disabled), shift date [rate_details_context_card_widget.dart:56](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_context_card_widget.dart#L56).
- **Risk:** looks broken to the admin.
- **Fix:** hide rows the API cannot fill until it can, or request the fields from backend.

### QA-20 ✅ FIXED — Negative or out-of-range `rate` crashes star rendering
- **Where:** [rate_card_widget.dart:89](../lib/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart#L89), [rate_given_widget.dart:29](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_given_widget.dart#L29), [doctor_rating_item_widget.dart:55](../lib/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_rating_item_widget.dart#L55)
- **Scenario:** `rate: -1` → `List.filled` throws `RangeError` during build; `rate: 12` draws 12 stars.
- **Fix:** `rate.clamp(0, 5)` in the model or a shared `StarsWidget`.

### QA-21 ✅ FIXED — Filter chips are squeezed into equal widths
- **Where:** [app_filter_tabs_widget.dart:39](../lib/shared/presentation/widgets/app_filter_tabs_widget.dart#L39)
- **Scenario:** 5 Rate chips with counts (`1-2★ (0)`) at 10 sp on a small phone, and longer Arabic labels, get truncated (the earlier `Rejected/` cut-off came from this).
- **Fix:** horizontally scrollable row with intrinsic chip widths, or `FittedBox` per label.

### QA-22 ✅ FIXED (core coverage; screens / data sources still untested) — No automated tests for the home module
- **Evidence:** only `pharmacy_filter_test.dart`, `search_filter_test.dart`, `widget_smoke_test.dart`. No tests for any home data source, model, repository, use case, cubit or screen — CLAUDE.md requires all of these.
- **Fix (in priority order):** model `fromJson` tests from the real payloads (would have caught QA-05), `callApiNoData` success/failure tests (QA-03), cubit `blocTest`s for load / refresh / error (QA-04, QA-15), widget tests for the cards (QA-01, QA-06).

---

## Low

| ID | Issue | Where | Fix |
|---|---|---|---|
| QA-23 ✅ | Double-tapping a card pushes the details screen twice | `openRateDetails` [rate_cubit.dart:61](../lib/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart#L61), same in Pharmacy / Doctors cubits | ignore taps while a details route is open (bool guard) |
| QA-24 ✅ | If the first load fails, re-opening the tab never retries (only pull-to-refresh does) | `_started` guard, e.g. [home_tab_cubit.dart:27](../lib/features/home/presentation/home_tab/cubit/home_tab_cubit.dart#L27) | reset `_started` on failure |
| QA-25 ✅ | "1 reviews waiting for approval" — no plural form | [app_en.arb:79](../lib/l10n/app_en.arb#L79) | ICU plural `{count, plural, =1{1 review} other{{count} reviews}}` |
| QA-26 ✅ | Gender shown raw and inconsistent (`female`, `Male`) | [owner_information_section_widget.dart:74](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/owner_information_section_widget.dart#L74), doctor About | map to localized Male / Female |
| QA-27 ✅ | Review comment uses `TextAlign.left` — wrong side in Arabic | [rate_card_widget.dart:113](../lib/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart#L113) | `TextAlign.start` |
| QA-28 ✅ | Bottom-nav items have empty labels → screen readers announce nothing | [home_bottom_nav_bar.dart:66](../lib/features/home/presentation/home_shell/widgets/home_bottom_nav_bar.dart#L66) | add `tooltip` / semantic labels from `l10n` (labels can stay hidden) |
| QA-29 ✅ | Test keys reused for different things (`homeTabPage` on 4 scaffolds; `pharmacyDetailsPhoneNumberValue` on the "Documents uploaded" heading) | home / pharmacy / rate screens, [owner_information_section_widget.dart:77](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/owner_information_section_widget.dart#L77) | one unique key per screen / element |
| QA-30 ✅ | Dead widget `RateTabItemWidget` (replaced by `AppFilterTabsWidget`) | `rate/widgets/rate_tab_item_widget.dart` | delete |
| QA-31 ✅ | One shared `CancelToken` is never renewed — after a future `cancelAllRequests()` every request fails | [dio_client_service.dart:93](../lib/shared/data/network/dio_client_service.dart#L93) | create a new token after cancelling (not called today — latent) |
| QA-32 ✅ | Stars show only filled ★ (4 → "★ ★ ★ ★", no empty stars); `rate: 0/null` matches no chip except All | rate card / details / doctor rating | shared `StarsWidget` with filled + empty stars |
| QA-33 ✅ | Raw literals against project conventions (`radius: 10`, `height: 30`) | [pharmacy_document_widget.dart:67](../lib/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_document_widget.dart#L67), `rate_tab_item_widget.dart` | move to `app_values.dart` dimens |
| QA-34 ✅ CLOSED (by design) | Recent Activity rows can look identical: the API sends only `userName`, `activityType` and time, so three jobs posted by the same manager read "manger mmm posted a job · 1 d ago" three times (they are 3 real events with different ids/times — not duplicates in the data) | [recent_activity_widget.dart](../lib/features/home/presentation/home_tab/widgets/recent_activity_widget.dart) | ask backend to add the job / pharmacy name to `GetRecent`, or group repeats ("posted 3 jobs") — design decision |

---

## Needs live check (server behaviour I could not observe)

| # | Question | Why it matters |
|---|---|---|
| L-1 | What does `PUT Dashboard/verify` return, and does `verificationStatus` change afterwards? The log showed `Pending` after a verify. | Root cause of QA-03's reported symptom: app bug vs backend not persisting. |
| L-2 | Is `Dashboard/block` really `PUT`? The code says the method was **assumed** ([doctor_remote_data_source.dart:39](../lib/features/home/data/datasources/doctor_remote_data_source.dart#L39)). | If wrong, Delete user always fails with 405. |
| L-3 | Are API timestamps UTC? | QA-10 (b): every relative time could be off by 2 h. |
| L-4 | What `verificationStatus` does `Dashboard/unverify` set? | The Rejected chip only matches `rejected / unverified / blocked / suspended`. |
| L-5 | Are `logo` / `taxCard` sent as `data:` URIs or raw base64? | `_usableDocument` ([pharmacy_entity.dart:71](../lib/features/home/domain/entities/pharmacy_entity.dart#L71)) and `AppCachedImage` only accept `data:` / `http` — raw base64 would show nothing and disable View. |
| L-6 | Do reviews have a status / approve endpoint? What does `totalDoctors` count? | QA-17, QA-18. |

## Suggested fix order

1. ~~QA-03, QA-04~~ — done.
2. ~~QA-01, QA-02, QA-05, QA-06, QA-08~~ — done.
3. ~~QA-07, QA-09~~ — done.
4. **QA-22** — keep adding tests (cubits and screens still have none).
5. **Next:** the Medium list, starting with QA-10 / QA-11 (dates), QA-15 (silent refresh failures), QA-16 (debug logs) and QA-17 / QA-18 (product decisions).

---

## Fix log (2026-12-17)

Verified with `flutter analyze lib test` (clean) and `flutter test` (26 / 26 pass; 15 new tests in total). Not yet run on a device / emulator, and nothing is committed yet.

### QA-01 — real data on the pharmacy card
- [pharmacy_card_widget.dart](../lib/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart): avatar is the pharmacy `logo` (`AppCachedImage`) or the first letter of the name; location line is `pharmacy.address`; owner line is `l10n.pharmacyOwnerLabel(ownerName)` (EN + AR); the fake "2h ago" is **removed** because `Dashboard/pharmacies` sends no created date.
- [pharmacy_entity.dart](../lib/features/home/domain/entities/pharmacy_entity.dart): new `displayName` (pharmacy name → owner name → empty) so the pharmacy with `pharmacyName: null` no longer has a blank title (this also resolves the card part of QA-13).
- Based on the real response you supplied (keys `pharmacyName`, `pharmacyAddress`, `pharmacyOwnerName`, `logo`).
- Tests: `test/features/home/data/pharmacy_model_test.dart`.

### QA-02 — fake "previous ratings" hidden
- Removed `RateDetailsPreviousRateWidget` from [rate_details_screen.dart](../lib/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/screens/rate_details_screen.dart) and deleted the widget file. The now-unused l10n key `rateDetailsPreviousRatingsLabel` and test key can be removed later.

### QA-03 — no more false success
- [call_api.dart](../lib/shared/data/network/call_api.dart) `callApiNoData`: a 2xx body with `"success": false` is now a **failure** carrying the server's `message`; new `expectedData` parameter — verify passes `true`, unverify `false`; if the body's `data` is a bool that differs, it is a failure (the server did not apply the change). Bodies with no `success` key (empty / 204 / unknown shapes, e.g. delete review, block) are still accepted, because their real reply format is not known.
- Wired in [pharmasy_remote_data_source.dart](../lib/features/home/data/datasources/pharmasy_remote_data_source.dart).
- Tests: `test/shared/data/network/call_api_test.dart` (7 cases).
- **Still open (backend):** if the server replies `200 {success:true, data:true}` but leaves the status `Pending`, the app cannot detect it — that is L-1 below and must be checked on the server.

### QA-04 — failures are now visible, with Retry
- New shared [app_error_view.dart](../lib/shared/presentation/widgets/app_error_view.dart): localized error message + **Retry** button (EN + AR `errorRetryButton`), also pull-to-refresh friendly.
- Home, Pharmacy, Rate and Users screens show it when the first load fails and there is no data (Home: summary failed and none loaded). While retrying they show the skeleton again. The Users tab's old inline error text was replaced by the same view.
- Tests: `test/shared/presentation/app_error_view_test.dart`.

### QA-08 (High) — Home showed "Active Jobs" twice
- [home_dashboard_items_widget.dart](../lib/features/home/presentation/home_tab/widgets/home_dashboard_items_widget.dart): the 5th card (duplicate "Active Jobs") now shows **Reviews** from `totalReviews` (`homeDashboardReviewsSubtitle`, EN + AR). The skeleton uses the same widget, so it matches.

### Not changed (decisions for you)
- All Medium and Low items are untouched; suggested order is in the section above.
- QA-07: the list-card **Verify** button still verifies on one tap (no dialog) — it is the everyday action and can be undone with Reject; say so if you want it confirmed too.
- Still to verify on the server: L-1 … L-6.

### QA-05 (High) — owner ID document
- [api_param_constatnts.dart](../lib/core/constants/api_param_constatnts.dart): `ownerNationalId` now reads the real key `ownerIdNumber`. Still `null` in the current data, so View stays disabled until the backend sends a `data:` / http document there (the label says PDF; if it is really a number, show it as text — ask backend).
- Test: `pharmacy_model_test.dart`.

### QA-06 (High) — "for {reviewee}"
- [rate_card_widget.dart](../lib/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart): the card now shows `for {revieweeName}`.

### QA-07 (High) — confirmation before irreversible actions
- New shared [app_confirm_dialog.dart](../lib/shared/presentation/widgets/app_confirm_dialog.dart) (`AppConfirmDialog.show` → true only on confirm; EN + AR texts).
- Used before **Delete user** (block), **Reject Rating** (delete review) and **Reject pharmacy** (unverify). Cancel, tapping outside and Back all do nothing.
- Tests: `test/shared/presentation/app_confirm_dialog_test.dart`.

### QA-09 (High) — malformed image / PDF no longer crashes
- [app_cached_image.dart](../lib/shared/presentation/widgets/app_cached_image.dart): an invalid `data:` URI shows the placeholder instead of throwing during build.
- [pdf_document_view_widget.dart](../lib/features/home/presentation/pharmacy_management_tab/document_preview/widgets/pdf_document_view_widget.dart): decoding errors become a failed future, so the viewer's error message is shown.
- Tests: `test/shared/presentation/app_cached_image_test.dart`.


---

## Fix log — Medium and Low batch (2026-12-17)

Verified with `flutter analyze lib test` (clean) and `flutter test` (**40 / 40 pass**; 14 new tests in this batch). Not yet run on a device / emulator, and nothing since commit `70b5a26` is committed.

### Fixed
- **QA-10 (a, c)** — [date_converter.dart](../lib/core/utils/date_converter.dart): `timeAgo(l10n, value)` is localized (EN + AR, ICU plurals), and a future timestamp reads "just now". All 3 callers pass `context.l10n`. **(b) UTC is unchanged**: it needs a backend answer (L-3) — if the server stores UTC, append `Z` when parsing.
- **QA-11** — rate details "pending approval" now shows `timeAgo(...)` instead of the raw ISO string.
- **QA-12** — greeting uses the signed-in user's name: `GeneralState.userName`, saved on login (`LoginCubit.submit`), restored with the token, cleared on logout; falls back to "Hello" with no name. *(This touches the auth login cubit, outside the home-only audit scope.)*
- **QA-13** — `NullableStringX.orUnnamed(context)` ("Unnamed" / "بدون اسم") on pharmacy, doctor, rate and activity names; the pharmacy-details header uses `displayName`.
- **QA-14 / QA-27** — rate card: `Expanded` / `Flexible` + ellipsis on the names, `TextAlign.start` on the comment.
- **QA-15** — a failed pull-to-refresh with data on screen keeps the data and emits `refreshError` (Pharmacy: `actionError`); Home / Rate / Users screens show a SnackBar via the new `showAppErrorSnackBar`.
- **QA-16** — all `[PharmacyDebug]` / `debugPrint` logs removed (data source, pharmacy cubit, pharmacy details cubit). Only the Dio logger's pharmacies print remains.
- **QA-19** — hidden until the API sends them: license expiry, license number, pharmacy-license document card, rate-details shift date.
- **QA-20 / QA-32** — new shared `AppRatingStars` (clamps 0–5) used by the rate card, rate details and doctor ratings. Empty stars were **not** added, to keep the current design.
- **QA-21** — filter chip labels use `FittedBox(scaleDown)` so long labels shrink instead of being cut.
- **QA-23** — `_isOpeningDetails` guard in the Rate, Users and Pharmacy cubits.
- **QA-24** — `load()` resets `_started` when the first load fails, so re-opening the tab retries.
- **QA-25** — `rateReviewsWaitingForApproval` is an ICU plural in English.
- **QA-26** — `genderLabel(context)` maps male / female to localized text (owner section, doctor About).
- **QA-28** — bottom-nav items have `tooltip` from `navHome` / `navPharmacy` / `navRate` / `navUsers`.
- **QA-29** — new unique keys `homeTabScaffold`, `pharmacyManagementScaffold`, `rateScaffold`, `doctorsScaffold`, `pharmacyDetailsDocumentsTitle`.
- **QA-30** — dead `rate_tab_item_widget.dart` deleted.
- **QA-31** — `DioClientService` creates a fresh `CancelToken` after `cancelAllRequests`.
- **QA-33** — `PharmacyDetailsDimens.documentViewButtonRadius` replaces the raw `radius: 10`.
- **QA-22 (tests added)** — `date_converter_test`, `app_rating_stars_test`, `string_x_test`, `rate_cubit_test` (load / idempotent / retry after failure / refresh failure keeps data), plus `test/helpers/mocks/mock_use_cases.dart`. Still untested: the Home / Users / Pharmacy cubits, repositories, use cases and screens.

### Closed by product decision (no code change)
- **QA-17** — the product owner wants the "Approve Rating" / "Verify Users" quick actions and the Rate tab wording as they are.
- **QA-34** — the product owner accepts Recent Activity rows that read the same (the API sends no job / pharmacy name).

### Still open (waiting for a backend answer)
- **QA-10 (b)** UTC timestamps — ask backend whether dates are UTC (L-3).
- **QA-18** Home "Users" count vs Users tab count — needs to know what `totalDoctors` counts.

### Not done from CLAUDE.md
The `.wolf` logs and the `/flutter-pr-review` pass were skipped for this batch.
