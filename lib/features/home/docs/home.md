# Home module

## Purpose
Landing experience shown after a successful login. A bottom-navigation shell hosting four tabs: **Home**, **Pharmacy Management**, **Rate**, and **User Management**. Home and Rate have real (if dummy) data wiring; Pharmacy Management and User Management are still placeholder screens — this module establishes the Clean Architecture scaffolding and tab-navigation shell so each tab's real feature can be built out independently.

## Architecture
Module-level `data`/`domain` layers (shared by the module, not per-tab):
- `domain/entities/home_summary_entity.dart` — `HomeSummaryEntity` (pure Dart), currently just a `greeting` string.
- `domain/repositories/home_repository.dart` — `HomeRepository` abstract contract.
- `domain/usecases/get_home_summary_usecase.dart` — `@injectable` `GetHomeSummaryUseCase`, single `call()`.
- `data/models/home_summary_response.dart` — `HomeSummaryResponse` (`fromJson` / `toDomain`).
- `data/datasources/home_remote_data_source.dart` — `HomeRemoteDataSource` (abstract) / `HomeRemoteDataSourceImpl`, annotated `@LazySingleton(as: HomeRemoteDataSource)`. **Dummy for now**: returns a static greeting after a simulated delay instead of calling a real endpoint. Swap the body for a real `callApi(...)` call against `DioClientService` when the backend exists — the `Either<AppError, HomeSummaryResponse>` return shape already matches every other data source in the app.
- `data/repositories/home_repository_impl.dart` — `HomeRepositoryImpl`, annotated `@LazySingleton(as: HomeRepository)`, maps failures to `AppError`.

Rate tab's own `data`/`domain` layers (same shape as Home's, one layer set per tab once a tab needs real state):
- `domain/entities/rate_entity.dart` — `RateEntity` (pure Dart): `id`, `pharmacyName`, `userName`, `dateTime`, `status` (`RateStatus`), `reviewText`, `rate` (`int`).
- `core/enums/rate_status.dart` — `RateStatus` enum (`approve` / `pending` / `reject`), lives in `lib/core/enums/` (the app's shared enum location, not under the feature's `domain/entities/`) with a `RateStatus.fromValue(String?)` parser defaulting to `pending` on an unrecognized value.
- `domain/repositories/rate_repository.dart` — `RateRepository` abstract contract, `getRates()`.
- `domain/usecases/get_rates_usecase.dart` — `@injectable` `GetRatesUseCase`, single `call()`.
- `data/models/rate_response.dart` — `RateResponse` (`fromJson` reading snake_case keys `pharmacy_name`/`user_name`/`datetime`/`status`/`review_text`/`rate` / `toDomain`).
- `data/datasources/rate_remote_data_source.dart` — `RateRemoteDataSource` (abstract) / `RateRemoteDataSourceImpl`, annotated `@LazySingleton(as: RateRemoteDataSource)`. **Dummy for now**: after a simulated `Duration(seconds: 1)` delay, returns 6 hardcoded `RateResponse`s — the original 3 (one per `RateStatus` value) plus 4 more `pending` reviews spanning `rate` 2-4, so every `RateRatingFilter` bucket has at least one entry to exercise the tabs/list against. Swap the body for a real `callApiList(...)` call against `DioClientService` when the backend exists — the `Either<Failure, List<RateResponse>>` return shape already matches every other data source in the app.
- `data/repositories/rate_repository_impl.dart` — `RateRepositoryImpl`, annotated `@LazySingleton(as: RateRepository)`, maps failures to `AppError` and each `RateResponse` to a `RateEntity`.
- `core/enums/rate_rating_filter.dart` — `RateRatingFilter` enum (`all` / `five` / `four` / `three` / `oneOrTwo`), also in `lib/core/enums/` alongside `RateStatus`. `matches(int rate)` tests whether a review's 1-5 `rate` falls in the bucket (`oneOrTwo` covers both 1★ and 2★); `label(String localizedAll)` returns the short display string shown before the count on each tab chip — only `all` is a translatable word (`localizedAll`, passed in as `context.l10n.rateFilterAll` by the caller), the star-count labels (`'5★'`, `'1-2★'`, etc.) are numeric symbols and stay hardcoded. This enum stays Flutter/l10n-agnostic on purpose (`core/enums/` has no Flutter imports) — resolving the actual localized string is the caller's job.

Presentation, one folder per tab:
- `presentation/home_shell/screens/home_shell_screen.dart` — `HomeShellScreen`, a `StatefulWidget` holding the selected tab index and an `IndexedStack` of the four tab widgets (so switching tabs preserves each tab's state). Does **not** provide any Cubit itself — `HomeTabCubit` and `RateCubit` are both provided once, above `HomeShellScreen`, by the `home` `GoRoute`'s `MultiBlocProvider` (see Routing below); `HomeTabScreen`'s and `RateScreen`'s `BlocBuilder`s simply resolve them from that ancestor context.
- `presentation/home_shell/widgets/home_bottom_nav_bar.dart` — `HomeBottomNavBar`, the `BottomNavigationBar` with four items. Labels come from `context.l10n.navHome/navPharmacy/navRate/navUsers` (short, so all four fit on one line at narrow widths); each tab's on-screen title is the longer form (`homeTitle`, `pharmacyManagementTitle`, `rateTitle`, `userManagementTitle`).
- `presentation/home_tab/` — the only tab with real (if dummy) data wiring:
  - `cubit/home_tab_state.dart` — **`@freezed`** state: `isLoading`, `greeting`, and the raw `AppError? error` (not a pre-resolved string — resolving display text is left to the screen via `AppErrorX.resolveMessage(context.l10n)`, keeping the Cubit free of `BuildContext`).
  - `cubit/home_tab_cubit.dart` — `@injectable` `HomeTabCubit`, calls `GetHomeSummaryUseCase` on creation, folds the `Either` result with `.fold()`, guarded by `if (isClosed) return;`.
  - `screens/home_tab_screen.dart` — `HomeTabScreen`, app-bar title is `context.l10n.homeGreeting(AppConstants.homePlaceholderUserName)` (localized template, dummy name placeholder pending real auth — mirrors the login screen's `loginWelcomeTitle`/`loginPlaceholderUserName` pattern). Body renders `state.error?.resolveMessage(context.l10n) ?? context.l10n.comingSoon` via `BlocBuilder`.
  - `widgets/home_dashboard_items_widget.dart` — `HomeDashboardItemsWidget`, 4 stat cards. Only the **subtitles** are localized (`context.l10n.homeDashboardUsersSubtitle/ActiveJobsSubtitle/PharmaciesSubtitle/ApplicationsSubtitle`); the numeric `title` values (`'1,248'`, `'342'`, `'89'`, `'4,102'`) are dummy data, left hardcoded.
  - `widgets/quick_actions_widget.dart` — `QuickActionsWidget`, section title + 3 action pills, **fully localized** (`quickActionsTitle`, `quickActionApproveRating`, `quickActionVerifyUsers`, `quickActionVerifyPharmacies`) — no dummy data in this widget.
  - `widgets/recent_activity_widget.dart` — `RecentActivityWidget`, only the section **title** is localized (`recentActivityTitle`); the two `RecentActivityItemWidget` entries (name, duration, icon) are dummy data, left hardcoded.
- `presentation/rate/cubit/rate_state.dart` — **`@freezed`** state: `isLoading` (default `true`), `rates` (`List<RateEntity>`, default `[]`), `selectedFilter` (`RateRatingFilter`, default `all`), and the raw `AppError? error` (not a pre-resolved string, same pattern as `HomeTabState`). Uses freezed's `const RateState._();` private-constructor pattern to add computed members alongside the generated `factory`:
    - `pendingRates` — `rates` narrowed to `status == RateStatus.pending` (what "reviews waiting for approval" and every tab count are actually counted from — approved/rejected reviews don't appear on this screen).
    - `filteredRates` — `pendingRates` further narrowed by `selectedFilter` (not yet consumed by the screen — no list UI renders the reviews themselves yet, only the summary text + tab row).
    - `countFor(RateRatingFilter filter)` — count of `pendingRates` matching `filter`, used for each tab chip's `(N)` suffix.
  - `presentation/rate/cubit/rate_cubit.dart` — `@injectable` `RateCubit(GetRatesUseCase, GoRouter)`, calls `GetRatesUseCase` on creation (so the tab's dummy list loads — after the data source's simulated 1s delay — as soon as the cubit is built, which happens once when the `home` route is entered), folds the `Either` result with `.fold()`, guarded by `if (isClosed) return;`. `selectFilter(RateRatingFilter)` just updates `selectedFilter` on the already-loaded state — it never refetches. `openRateDetails(RateEntity rate)` navigates to `AppRouteNames.rateDetails` via the injected `GoRouter` (`extra: rate`) — navigation is owned by the Cubit, not the widget, matching `LoginCubit`'s pattern.
  - `screens/rate_screen.dart` — `RateScreen`, `BlocBuilder<RateCubit, RateState>` showing `AppLoadingWidget` while `state.isLoading`, otherwise `RateListWidget(state: state)`. App-bar title is `context.l10n.ratePendingTitle`.
  - `presentation/rate/widgets/rate_list_widget.dart` — `RateListWidget`, owns the whole loaded body: the pending-count summary (`context.l10n.rateReviewsWaitingForApproval(state.pendingRates.length)`, key `TestKeys.numberOfPending`), `RateTabsWidget`, and an `Expanded(ListView.separated(...))` over `state.filteredRates` — or `context.l10n.rateEmptyState` (key `TestKeys.rateEmptyState`) when the current filter matches nothing.
  - `presentation/rate/widgets/rate_tabs_widget.dart` — `RateTabsWidget`, Rate-specific adapter around the shared `AppFilterTabsWidget`: maps every `RateRatingFilter` value into an `AppFilterTab` (localized label + `state.countFor(filter)`, keyed `'${TestKeys.rateFilterTab}_${filter.name}'`), `selectedValue` is `state.selectedFilter`, `onSelected` calls `context.read<RateCubit>().selectFilter`.
  - Shared filter tabs (used by Rate and any other screen that needs a compact chip row):
    - `shared/presentation/widgets/app_filter_tab.dart` — `AppFilterTab<T>`, config only (not a widget): `value`, localized `title`, optional `count`, and `itemKey`. Omit `count` for label-only chips; pass any list length (Rate uses 5, another screen can pass 4).
    - `shared/presentation/widgets/app_filter_tab_chip_widget.dart` — `AppFilterTabChipWidget`, a small tappable filter chip (`GestureDetector` wrapping a `Container`). Deliberately **not** built on the shared `AppButtonWidget` — that widget bakes in a fixed 16sp label and a full-width/default-height layout, neither of which fits this compact 30px-tall, 10sp-text segmented chip. Dimensions live in `AppFilterTabsDimens`.
    - `shared/presentation/widgets/app_filter_tabs_widget.dart` — `AppFilterTabsWidget<T>`, equal-width `Row` of chips with `AppSpace.s8` gaps. Appends `(count)` to the title only when `AppFilterTab.count` is set.
  - `presentation/rate/widgets/rate_card_widget.dart` — `RateCardWidget(rate: RateEntity)`, one review card: `TextAvatarWidget` seeded with `pharmacyName[0].toUpperCase()`, pharmacy name + `context.l10n.rateForUser(userName)`, stars as `List.filled(rate.rate, '★').join(' ')` (count driven by the model, not hardcoded), a relative-time label from a private top-level `_relativeTime(DateTime)` helper (`Xd/Xh/Xm ago` / `'just now'`, computed from `rate.dateTime`), the review text, and an `AppButtonWidget` reading `context.l10n.rateApproveButton` with an **empty `onPressed: () {}`** (approve/reject logic isn't wired yet — intentionally left as a no-op). The whole card is wrapped in a `GestureDetector` that calls `context.read<RateCubit>().openRateDetails(rate)`.
  - `presentation/rate/widgets/text_avatar_widget.dart` — `TextAvatarWidget`, a circular initial-letter avatar (`title` is whatever single-letter string the caller passes in — callers, not this widget, decide it's the first letter of a name).
- `presentation/pharmacy_management/screens/pharmacy_management_screen.dart`, `presentation/user_management/screens/user_management_screen.dart` — pure UI stubs rendering the shared `AppComingSoonView` widget with a tab-specific icon and `context.l10n.<tab>Title` / `context.l10n.comingSoon`. No cubits yet — add one per tab as each becomes real.

## State management
`Cubit` + **Freezed** state throughout (`HomeTabState`, `RateState`, `PharmacyDetailsState`).

Pharmacy details: `presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_states.dart` is a `@freezed` class with `required PharmacyEntity pharmacy` (the tapped pharmacy) and `selectedTab` (`PharmacyDetailsTab`, default `pharmacy`). The generated file must be declared with `part 'pharmacy_details_states.freezed.dart';` or `build_runner` skips it. `PharmacyDetailsCubit(@factoryParam PharmacyEntity pharmacy)` (`@injectable`) seeds `PharmacyDetailsState(pharmacy: pharmacy)`; `changeTab(tab)` returns early if `tab` is already selected (Bloc only de-duplicates equal states after its first emit), otherwise emits `copyWith(selectedTab: tab)`. Tests: `test/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_cubit_test.dart` (fixture: `test/helpers/fixtures/pharmacy_fixtures.dart`).

Navigation to pharmacy details: tapping a `PharmacyCardWidget` calls `PharmacyCubit.openPharmacyDetails(pharmacy)` → `GoRouter.pushNamed(AppRouteNames.pharmacyDetails, extra: pharmacy)`. The top-level `/pharmacy-details` route creates the cubit there — `BlocProvider(create: (_) => getIt.get<PharmacyDetailsCubit>(param1: state.extra! as PharmacyEntity))` around `PharmacyDetailsScreen` — so a fresh cubit exists only while the details page is open and is closed on pop. It is **not** provided by the `home` route.

Pharmacy/Owner tabs: `InformationTabWidget` is a `BlocBuilder` (rebuilds only on `selectedTab` change) rendering two `InformationTabItemWidget` pills (`TestKeys.pharmacyDetailsTab` / `pharmacyDetailsOwnerTab`); each tap calls `changeTab`. The screen body is a `BlocBuilder` that passes `state.pharmacy` to `PharmacyInfoTitle(pharmacy:)` and `PharmacyInformationSectionWidget(pharmacy:)`, or shows `OwnerInformationSectionWidget`.

Pharmacy details data: everything shown is the tapped `PharmacyEntity` from `GET Dashboard/pharmacies` (passed via `extra`, no separate details API). Mapping:
| UI | Source |
|---|---|
| Header avatar | `logo` via `AppCachedImage` (URL or base64), else first letter of `pharmacyName` (`TextAvatarWidget`) |
| Header name / subtitle | `pharmacyName` / `pharmacyAddress` |
| Phone / Website / Industry / Owner name | `pharmacyPhoneNumber` / `website` / `pharmacyIndustry` / `pharmacyOwnerName` |
| License expiry, license no., owner email | not in the API → `l10n.pharmacyDetailsEmptyValue` ("-") |
| Owner tab: name / phone / national ID | `pharmacyOwnerName` / `pharmacyOwnerPhoneNumber` / `ownerNationalId` |
| Tax card document row (both tabs) | shown only when `taxCard` is non-empty; View is still a no-op |

Null and `""` both render as "-". The status key is **`verificationStatus`** (e.g. `"Pending"`), and the model maps it to the entity's `status`. Before this fix the model read `status`, so status was always null and `isVerified` and the filters never matched. `ownerUniversity`, `ownerFaculty`, `ownerSpecification`, `ownerDateOfBirth` and `ownerGender` are parsed into the entity but not shown yet (the design has no rows for them). The model reads every value with `?.toString()` because several are null in the samples and their real types are unknown. JSON keys live in `ApiParamConstants`.

Verify / Reject (pharmacy details): `PharmacyDetailsActionsWidget` (bottom bar) replaced the reused `RateDetailsBottomNavigatorsWidget`, which depends on `RateDetailsCubit`. Verify → `PharmacyDetailsCubit.verify()` → `VerifyPharmacyUseCase` → `PUT Dashboard/verify?pharmacyId=`; Reject → `reject()` → `UnverifyPharmacyUseCase` → `PUT Dashboard/unverify?pharmacyId=`. The state has `isVerifying`, `isRejecting` (`isBusy` getter disables both buttons) and `error`, which `BlocListener` shows in a SnackBar. On success the cubit calls `pop(true)` and `PharmacyCubit.openPharmacyDetails` (awaiting `pushNamed<bool>`) refetches the list. Verify shows a disabled "Verified" label when `PharmacyEntity.isVerified` (`status` lowercased == `PharmacyStatus.verified.name`).

Verify on the card: `PharmacyCardWidget`'s button calls `PharmacyCubit.verifyPharmacy(pharmacy)`. `PharmacyState.verifyingId` puts the loader on that card only (`context.select`); `actionError` (kept separate from the list `error`) is shown in a SnackBar by `PharmacyManagementScreen`'s `BlocConsumer`. Success → silent `_load()` refetch.

Data layer: `PharmasyRemoteDataSource.verifyPharmacy/unverifyPharmacy` use `callApiNoData`. The response `{message, success, data: bool}` only echoes the new flag, so nothing is parsed. The endpoints are `AppEndPoints.verifyPharmacy/unverifyPharmacy`, with the query key `ApiParamConstants.pharmacyId`. **Both are PUT**: POST returns 405.

`PharmacyFilter.matches` now compares against `PharmacyStatus.x.name` (it compared a `String` to the enum value, which was always false).

Pharmacy details "Documents Uploaded" section: each document is a `PharmacyDocumentWidget` (`pharmacy_details/widgets/pharmacy_document_widget.dart`): file icon, `name`, and a fixed-width `AppButtonWidget` "View" (`onViewPressed`). The button gets an explicit width and must not be wrapped in `Expanded`.

## Dependency injection
`HomeRemoteDataSourceImpl`, `HomeRepositoryImpl`, `GetHomeSummaryUseCase`, `HomeTabCubit`, `RateRemoteDataSourceImpl`, `RateRepositoryImpl`, `GetRatesUseCase`, and `RateCubit` are all registered via Injectable annotations (`@LazySingleton(as: Interface)` / `@injectable`) — nothing in this module is manually registered in `core/di/di.dart`. Wiring is generated into `di.config.dart` by `build_runner` (gitignored — regenerate locally with `dart run build_runner build --delete-conflicting-outputs`).

## Routing
Registered at `AppRoutes.home` (`/home`) as `HomeShellScreen`, wrapped in a `MultiBlocProvider` (in `app_router.dart`) that provides both `HomeTabCubit` and `RateCubit` for the whole shell — this is where each tab's Cubit is constructed, not inside `HomeShellScreen` or per-tab. Navigated to by `LoginCubit.submit()` via `GoRouterNavigationX.clearStackAndGo`. Tab switches are in-memory (`setState` on the shell) — not represented in the URL. Upgrade to `StatefulShellRoute.indexedStack` if deep-linking to a specific tab is needed later.

Tapping a `RateCardWidget` leaves this module entirely: `RateCubit.openRateDetails(rate)` calls `GoRouter.pushNamed(AppRouteNames.rateDetails, extra: rate)`, a separate top-level route (`/rate-details`) that renders `RateDetailsScreen` from the standalone `rate_details` feature module — see `lib/features/rate_details/docs/rate_details.md`.

## Localization
All Home strings live in `app_en.arb`/`app_ar.arb`: `homeTitle`, `pharmacyManagementTitle`, `rateTitle`, `userManagementTitle`, `navHome`, `navPharmacy`, `navRate`, `navUsers`, `comingSoon`, `searchHint`, plus the home-tab dashboard keys added for the tab widgets — `homeGreeting` (`{name}` placeholder), `recentActivityTitle`, `quickActionsTitle`, `quickActionApproveRating`, `quickActionVerifyUsers`, `quickActionVerifyPharmacies`, `homeDashboardUsersSubtitle`, `homeDashboardActiveJobsSubtitle`, `homeDashboardPharmaciesSubtitle`, `homeDashboardApplicationsSubtitle`. Per-widget, only some of these are localized today — see the widget notes above for which strings are copy (localized) vs. dummy data (hardcoded, intentionally not translated). `AppConstants.homePlaceholderUserName` (`'Aya'`) is the stand-in signed-in-user name for `homeGreeting`, same pattern as `AppConstants.loginPlaceholderUserName` on the login screen.

Rate tab strings: `ratePendingTitle` (app-bar title — distinct from `rateTitle`, the bottom-nav tab label), `rateReviewsWaitingForApproval` (`{count}` placeholder), `rateForUser` (`{name}` placeholder), `rateApproveButton`, `rateFilterAll` (the only translatable tab label — star-count labels are numeric symbols), `rateEmptyState`. The relative-time label on each card (`_relativeTime()` in `rate_card_widget.dart`) and the star glyphs themselves are **not** localized — they're symbol/number based, not language text.

## To make each tab real
1. **Home**: replace `HomeRemoteDataSourceImpl`'s dummy body with a real API call; extend `HomeSummaryEntity` with the actual dashboard fields.
2. **Rate**: replace `RateRemoteDataSourceImpl`'s dummy body with a real API call; wire `RateCardWidget`'s Approve button (currently `onPressed: () {}`) to a real approve/reject use case.
3. **Pharmacy Management / User Management**: give each its own `data`/`domain` (if needed) and `cubit`/`state` following the same Freezed + Injectable pattern, then swap its screen's `AppComingSoonView` body for the real UI.

## Testing
No automated tests exist for this module's Rate/Home cubits or screens today (removed by explicit request during the Rate tab's build-out). The shared filter-tab row Rate now wraps is covered by `test/shared/presentation/widgets/app_filter_tabs_widget_test.dart` (5 chips with counts, 4 label-only chips, tap callback).

## Home tab: counters and Recent Activity (update)
- **Tab order:** Home, Pharmacy, Rate, **Users** (4th). `HomeShellScreen._tabs` and the `HomeBottomNavBar` items must stay in the same order.
- **Counters** (`HomeDashboardItemsWidget`, two per row): Users, Active Jobs, Pharmacies, Applications, then three new cards that reuse colors 1–3 (primary, item2, item3): **Active Jobs** (`totalActiveJobs` again), **Closed Jobs** (`totalClosedJobs`) and **Approved Applications** (`totalApprovedApplications`).
  - `totalClosedJobs` and `totalApprovedApplications` were not in the `Dashboard/stats` response seen so far, so those key names are assumptions.
  - `DataHomeSummaryModel._count` turns any number into an int, and a missing or non-numeric value into 0. Before this, a missing key threw and failed the whole dashboard. `HomeSummaryEntity` fields now default to 0.
- **Recent Activity:** `GET Dashboard/GetRecent` (`AppEndPoints.recentActivities`) → `HomeRemoteDataSource.getRecentActivities` (`callApiList`) → `HomeRepository` → `GetRecentActivitiesUseCase` → `HomeTabCubit`. The summary and activities requests start together. A failed activities request leaves the section empty and doesn't set the screen error. `{success: true, data: []}` ("No activities found") is a valid empty result, and the widget shows `l10n.recentActivityEmpty`.
  - `RecentActivityModel`: item shape is `{id, userId, userName, activityType, createdDate}`. The entity keeps `userName`, `activityType` (`Registered` / `JobPosted` / `JobClosed`) and `createdDate` (as `createdAt`), and `RecentActivityWidget` builds the localized sentence (`recentActivityRegistered/JobPosted/JobClosed/Generic`, `{name}` placeholder). The time is shown with `timeAgo`, which returns an empty string for a missing or invalid date. Icons: `recent_activity_new_icon.png` when `isRegistration`, else `recent_activity_pharmacy_icon.png` (24.spMin).
- **Quick Actions** section is shown again; the buttons now switch tabs (see "Quick actions navigation" below). The screen body is now a `SingleChildScrollView`.

## Pharmacy details: documents and PDF preview (update)
- **Pharmacy tab documents:** "Tax Card" and "Pharmacy License (PDF)", always listed as in the design.
- **Owner tab rows** now match the design: Owner Name, Phone number, University, Faculty, Specification, Date of birth (formatted when it parses), Gender, then the "Owner National ID (PDF)" document. The owner fields come from `Dashboard/pharmacies`: `pharmacyOwnerName`, `pharmacyOwnerPhoneNumber`, `ownerUniversity`, `ownerFaculty`, `ownerSpecification`, `ownerDateOfBirth`, `ownerGender`. Email and National ID rows were removed from the UI.
- **View buttons** call `PharmacyDetailsCubit.openDocument(title)`, which does `pushNamed(AppRouteNames.documentPreview, extra: DocumentPreviewArgs(title, source))`.
- **No file → disabled button:** each document row is always listed, but its View button is enabled only when the backend sent that file (`onViewPressed: null` otherwise). There is no placeholder PDF.
- **`DocumentPreviewScreen`** (`pharmacy_management_tab/document_preview/`, route `/document-preview`, no cubit): uses the `pdfx` package (`PdfViewPinch`, with vertical pages and pinch-to-zoom). A `data:` PDF is decoded with `PdfDocument.openData`; anything else fails and shows the error message (see `PdfDocumentViewWidget`). It shows a loader while opening and `l10n.documentPreviewError` if the file fails. The widget is stateful only so it owns and disposes the `PdfControllerPinch`.

## Pharmacy list filter (fix)
`PharmacyManagementListWidget` now draws `PharmacyState.filteredPharmacy` (it drew `state.pharmacies`, so the old All / Pending / Suspended chips changed the selection but never the list). An empty result shows `l10n.pharmacyEmptyState`. The "{count} registered" line is the API total (`l10n.pharmaciesRegistered`), no longer the hardcoded "89". `PharmacyFilter.matches` compares the API `verificationStatus` text, case-insensitively, with `PharmacyStatus.pending` / `suspended`. Only "Pending" has been seen from the API; the real word for suspended is unconfirmed.

### Real documents in the preview (update)
- `PharmacyEntity.taxCardDocument` / `nationalIdDocument` return the response's `taxCard` / `ownerNationalId` only when it is a `data:` URI or an http(s) link (`_usableDocument`); plain text (e.g. a 7-character test value, or an ID number) gives `null`. **The response has no pharmacy-license field**, so the license row's View button is always disabled.
- `PharmacyDetailsCubit.openDocument(title, {required source})` opens the preview; it is only called when `source` is non-null.
- The preview screen is now stateless and picks a viewer from `DocumentPreviewArgs.isPdf`: `PdfDocumentViewWidget` for `data:application/pdf` URIs, or `ImageDocumentViewWidget` (`InteractiveViewer` + `AppCachedImage`) for everything else, since the real `taxCard` is a base64 PNG. An http link to a `.pdf` is routed to the PDF viewer, which can't open it yet and shows the error message.

## Pharmacy filters: All / Pending / Approved / Rejected-Blocked

The chips are **All** (default, `l10n.rateFilterAll`), **Pending**, **Approved** and **Rejected** (the chip label is just "Rejected"; it still covers blocked/suspended) (`l10n.pharmacyFilterPending/Approved/Rejected`). All shows every pharmacy, whatever its status. `PharmacyFilter.statuses` groups the API `verificationStatus` words under each chip, compared case-insensitively through `PharmacyStatus.isAnyOf`:

| Chip | API words |
| --- | --- |
| All | any (also null) |
| Pending | `pending` |
| Approved | `verified`, `approved` |
| Rejected | `rejected`, `unverified`, `blocked`, `suspended` |

Only "Pending" has been seen from the server. The other words are guesses, so each chip accepts several of them. A status that matches none of these appears only under All. `PharmacyEntity.isVerified` accepts `verified` or `approved`. Tests: `test/core/enums/pharmacy_filter_test.dart`.

## Card Verify → done mark

After a successful card Verify, `PharmacyCubit.verifyPharmacy` adds the id to `PharmacyState.verifiedIds` and then refetches. `PharmacyState.isDone(pharmacy)` (`isVerified || verifiedIds.contains(id)`) replaces the button with `PharmacyVerifiedMarkWidget`, a green `Icons.check_circle` (`PharmacyCardDimens.doneIconSize`, key `TestKeys.pharmacyVerifiedDoneMark`). The mark shows even if the server's new status uses a word `isVerified` doesn't know. `verifiedIds` lives only for the session.

## Quick actions navigation

`HomeShellTab` (`core/enums/home_shell_tab.dart`) mirrors the shell's tab order. `HomeShellScreen` passes `onOpenTab` → `HomeTabScreen` → `QuickActionsWidget`, which calls it from each `QuickActionsItemWidget` (`GestureDetector`, so its multi-line label keeps the tile look):
- Approve Rating (`TestKeys.approveRating`) → Rate tab.
- Verify Users (`TestKeys.verifyUsers`) → Users (doctors) tab.
- Verify Pharmacies (`TestKeys.verifyPharmacies`) → `PharmacyCubit.selectFilter(PharmacyFilter.pending)`, then the Pharmacy Management tab.

The bottom nav highlights the new tab because it reads the same `_currentIndex`.

## Details screen Verify → done mark

`PharmacyDetailsActionsWidget` shows `PharmacyDetailsVerifiedMarkWidget` (green tile, white `Icons.check_circle`, key `TestKeys.pharmacyDetailsVerifiedDoneMark`) in place of the Verify button when `PharmacyDetailsState.showVerifiedMark` is true, meaning `pharmacy.isVerified || isVerifyDone`. It replaces the old disabled "Verified" text label. When Verify succeeds, `PharmacyDetailsCubit.verify` sets `isVerifyDone`, waits `AppConstants.pharmacyVerifyDoneDelay` (800 ms) so the mark is seen, then pops `true`; it skips the pop if the cubit closed during the wait. `isBusy` includes `isVerifyDone`, and Reject is disabled while the mark shows. The button and mark sizes are in `PharmacyDetailsDimens` (`actionButtonHeight`, `actionButtonRadius`).


**UI notes:** the Pharmacy and Users search fields use a white `fillColor` (Figma), and `HomeBottomNavBar` zeroes label font sizes so the icon-only bar isn't taller than the design.

## Lazy tab loading and skeleton loaders

- **Lazy loading:** `IndexedStack` builds all four tabs at once, so the cubits used to fire their APIs in the constructor right after login. `HomeTabCubit`, `PharmacyCubit`, `RateCubit` and `DoctorsCubit` now expose an idempotent `load()` (guarded by `_started`). `HomeShellScreen._loadTab(index)` calls it for the Home tab in `initState` and for any other tab the first time it is opened (bottom nav or a quick action). Revisiting a tab never refetches.
- **Skeletons:** the `skeletonizer` package, wrapped by `shared/presentation/widgets/app_skeleton.dart` (`AppSkeleton`, colors `AppColors.skeletonBase/skeletonHighlight`). Each tab has a skeleton widget that renders the real list widget with dummy entities, so the placeholder always matches the loaded layout: `HomeTabSkeletonWidget`, `RecentActivitySkeletonWidget`, `PharmacyListSkeletonWidget`, `RateListSkeletonWidget`, `DoctorsListSkeletonWidget`. They replace `AppLoadingWidget` while `state.isLoading` is true.
- **Home Recent Activity:** `HomeTabState.isActivitiesLoading` (default true) keeps a skeleton in that section after the counters arrive, so "No recent activity" no longer flashes. It is cleared on success or failure of `GetRecent`.
- Button spinners (verify, block, delete, login) are unchanged; the detail screens use data passed from the list, so they have no fetch to skeleton.
- **Pull-to-refresh:** every tab body is wrapped in a `RefreshIndicator` that calls the cubit's `refresh()` (`HomeTabCubit`, `PharmacyCubit`, `RateCubit`, `DoctorsCubit`). `refresh()` refetches without touching `isLoading`, so the current content stays visible (no skeleton flash). Lists use `AlwaysScrollableScrollPhysics`, and the empty and Users-error states are scrollable too, so pulling down also retries a failed load. A successful refetch clears the previous `error`.
- **Shimmer on refresh:** each tab state has `isRefreshing` (default false). `refresh()` sets it true, runs the load, then sets it false. The tab content is wrapped in `AppSkeleton(enabled: state.isRefreshing)` *inside* the `RefreshIndicator`, so the real data shimmers while the pull spinner stays visible. Only the scrollable list/body shimmers, not the count/filter/search header.
- **Status matching:** `PharmacyStatus.isAnyOf` normalizes the API `verificationStatus` (lowercase, spaces/`_`/`-` removed) before comparing, so "Not Verified" / "un_verified" match `unverified`. `PharmacyCubit` prints the distinct statuses it receives (`[PharmacyDebug] statuses: ...`, TEMP DEBUG) to confirm which words the API really sends.
- **Verified mark vs. refresh:** `PharmacyState.verifiedIds` only bridges the refetch right after a Verify tap (`_load(keepVerified: true)`). Every other load, including pull-to-refresh, clears it, so a card shows the done mark only when the server's `verificationStatus` says so.
- **Search:** both the Pharmacy and Users search boxes filter the loaded list on every keystroke (the API has no search parameter). `PharmacyState.query` + `PharmacyCubit.search` filter by pharmacy or owner name together with the selected status chip (`filteredPharmacy`); `DoctorsState.query` + `DoctorsCubit.search` filter doctors by name (`visibleDoctors`). Covered by `test/features/home/search_filter_test.dart`.
- **Skeleton placeholder values** (dummy names, ids, counters, item counts, activity types) live in `SkeletonConstants` in `lib/core/constants/app_constants.dart`, not in the skeleton widgets.

## QA fixes (Highest bugs)

- **Pharmacy card:** shows the real `logo` / `displayName` / `address` / owner name (`pharmacyOwnerLabel`); no time label (the API has none). `PharmacyEntity.displayName` falls back to the owner name.
- **Rate details:** the placeholder "previous ratings" line was removed until the API provides that data.
- **`callApiNoData`:** `success:false` and a `data` flag that contradicts `expectedData` (verify → true, unverify → false) are failures with the server message. Bodies without a `success` key still count as success.
- **Load errors:** `AppErrorView` (message + Retry) replaces empty / zero content when the first load fails on Home, Pharmacy, Rate and Users; Retry calls the cubit's `refresh()` and shows the skeleton meanwhile.
- Full audit and remaining bugs: `docs/qa_report.md`.
- **Home counters:** the 5th card is Reviews (`totalReviews`); it used to repeat Active Jobs.

## QA fixes (High bugs)

- **Owner ID document:** read from the API key `ownerIdNumber` (`ApiParamConstants.ownerNationalId`).
- **Rate card:** "for {revieweeName}".
- **Confirmation:** `AppConfirmDialog` is shown before Delete user, Reject Rating and Reject pharmacy; the action runs only when confirmed.
- **Broken images/PDFs:** `AppCachedImage` falls back to the placeholder for an invalid `data:` URI; the PDF viewer shows its error message.


## QA fixes (Medium and Low bugs)

Full list and reasoning: [docs/qa_report.md](../../../../docs/qa_report.md).

- **Refresh and retry:** each tab cubit's `_load()` returns `bool`. `load()` resets `_started` on failure so re-opening the tab retries. `refresh()` keeps old data on failure and emits `refreshError` (`HomeTabState`, `RateState`, `DoctorsState`) or `actionError` (Pharmacy); screens show it through `showAppErrorSnackBar` (`shared/presentation/widgets/app_error_snack_bar.dart`). `openRateDetails` / `openDoctorDetails` / `openPharmacyDetails` ignore a second tap while a details screen is open.
- **Greeting:** `GeneralState.userName` is saved on login (`GeneralCubit.setUserName`, secure storage key `SecureStorageConstant.userName`), restored with the token, and cleared on logout. Home shows `homeGreeting(name)` or `homeGreetingNoName`.
- **Time ago:** `timeAgo(AppLocalizations, String)` in `core/utils/date_converter.dart` returns localized text (`timeAgo*` keys) and "just now" for future dates. Dates are still parsed as local time (UTC question is open with the backend).
- **Stars:** `AppRatingStars` (clamps 0-5) is used by the rate card, rate details and doctor rating item.
- **Names and gender:** `NullableStringX.orUnnamed(context)` and `genderLabel(context)` in `core/extensions/string_x.dart`.
- **Hidden until the API sends them:** license expiry, license number, license document card (pharmacy details) and shift date (rate details).
- **Misc:** filter chip labels scale down (`FittedBox`); bottom-nav items have localized tooltips; unique scaffold test keys per tab (`homeTabScaffold`, `pharmacyManagementScaffold`, `rateScaffold`, `doctorsScaffold`); `DioClientService.cancelAllRequests` renews its `CancelToken`; removed `RateTabItemWidget` and all pharmacy debug logs.
- **Tests:** `test/core/utils/date_converter_test.dart`, `test/core/extensions/string_x_test.dart`, `test/shared/presentation/app_rating_stars_test.dart`, `test/features/home/presentation/rate_cubit_test.dart`.

## Test suite (full app)

`test/` mirrors `lib/`: `core/`, `shared/` (models, network, cubits, every shared widget), `features/auth`, `features/splash`, and `features/home/{data,domain,presentation}` (models, data sources, repositories, entities, use cases, all cubits, all screens and the main widgets). Shared helpers: `test/helpers/test_host.dart`, `mocks/*` (mocktail) and `fixtures/*`. Home presentation tests call `loadTestFonts()` (DM Sans) so layouts match the real font. Run with `.fvm/versions/3.41.6/bin/flutter test`. 102 test files, 849 passing, 2 skipped (known bugs, see below).
