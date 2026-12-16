# Users (doctors) tab

## Purpose
Third bottom-nav tab in the Home shell (home, pharmacy, **users**, rate). It lists every doctor from the API with a search box, and opens a details page with a single **Delete** action, which blocks the doctor.

## API
| Call | Endpoint | Response |
|---|---|---|
| List | `GET Dashboard/Doctors` (`AppEndPoints.doctors`) | `{message, success, data: [ {doctor: {...}, education, workExperience: [], skills: [], certificates} ]}` |
| Delete | `PUT Dashboard/block?doctorId=` (`AppEndPoints.blockDoctor`, query key `ApiParamConstants.doctorId`) | `{message: "Doctor status set to blocked", success: true, data: true}` |

**Block is PUT** (confirmed: 200 OK). It doesn't remove the doctor: it sets `doctor.status` to `"Blocked"`, and `GET Dashboard/Doctors` keeps returning blocked doctors. `DoctorEntity.isBlocked` (case-insensitive `"blocked"`) lets `GetDoctorsUseCase` filter them out, so after Delete pops `true` the refetched list no longer shows that doctor. The "{count} registered" total therefore excludes blocked doctors.

Each list item already contains the full profile, so there is no details call: the details page shows the tapped `DoctorEntity`, passed via the route `extra`.

## Architecture
| Layer | Class |
|---|---|
| Data source | `DoctorRemoteDataSource` / `DoctorRemoteDataSourceImpl` (`data/datasources/doctor_remote_data_source.dart`): `getDoctors` (`callApiList`), `blockDoctor` (`callApiNoData`) |
| Model | `DoctorDataModel` (`data/models/doctor_data_model.dart`): reads personal fields from the nested `doctor` object (`userId` → `id`, `username`, `profilePicture`, `phoneNumber`, `idNumber`, `dateOfBirth`, `gender`, `nationality`, `city`, `preferredWorkArea`, `status`, `languages`) plus the siblings `education`, `workExperience` and `skills` |
| Repository | `DoctorRepository` / `DoctorRepositoryImpl` |
| Use cases | `GetDoctorsUseCase` (**drops blocked doctors**), `BlockDoctorUseCase` |
| Entity | `DoctorEntity` (`domain/entities/doctor_entity.dart`) |

**Unknown shapes.** The sample response only had `null` or `[]` for education, work experience, skills and languages. `DoctorDataModel._displayText` / `_displayList` turn whatever arrives into display strings: a string is used as-is, and an object's non-empty scalar values are joined with " · ". Replace this with real fields once a filled sample is available. Every scalar is read with `?.toString()` so an unexpected number can't crash the list.

## Presentation
- **`doctors/`**
  - `DoctorsCubit` (`@injectable`, provided by the `home` route's `MultiBlocProvider`): `_load()` on create, `search(query)`, and `openDoctorDetails(doctor)`. That last one awaits `pushNamed<bool>` and refetches when details pops `true`.
  - `DoctorsState` (Freezed): `isLoading`, `doctors`, `query`, `error`, with a `visibleDoctors` getter that does a client-side, case-insensitive name filter.
  - `DoctorsScreen`: spinner, then the localized error when the load failed with nothing to show, then `DoctorsListWidget`.
  - `DoctorsListWidget`: "{count} registered" (the total, not the search result), `DoctorsSearchBarWidget`, then cards or the empty state.
  - `DoctorCardWidget`: avatar, name and city; tap opens details.
  - `DoctorAvatarWidget`: picture via `AppCachedImage`, else initials. Shared with the details header.
  - `DoctorsSearchBarWidget`: stateful only so it owns its `TextEditingController`.
- **`doctor_details/`**
  - `DoctorDetailsCubit(@factoryParam DoctorEntity, BlockDoctorUseCase, GoRouter)`: `block()` ignores double taps or a null id, emits `isBlocking` and `error: null`, then either sets `error` or calls `pop(true)`.
  - `DoctorDetailsState`: `doctor`, `isBlocking`, `error`.
  - `DoctorDetailsScreen`: a `BlocListener` shows a SnackBar on error. The body is `DoctorDetailsHeaderWidget` plus `DoctorDetailsAboutWidget` (rows reuse the pharmacy `InformationWidget`; Work/Skills use `DoctorDetailsTextCardWidget`; empty values show "-"). The bottom bar is `DoctorDetailsActionsWidget` (Delete with a loader).

### About / Rating tabs
- **Both tabs come from the same `GET Dashboard/Doctors` item.** The details page makes no fetch of its own, and does not call `Dashboard/reviews`.
- `DoctorDetailsTab { about, rating }` (`core/enums/doctor_details_tab.dart`). The state has `selectedTab` (default `about`), `isBlocking` and `error`. `DoctorDetailsCubit.changeTab(tab)` does nothing if the tab is already selected.
- The ratings are `DoctorEntity.ratings` (`List<RateEntity>`). `DoctorDataModel` reads them from the item's `ratings` list, falling back to `reviews`, and parses each entry with `DataRateModel.fromJson`. **These key names are not confirmed:** the sample item had no ratings field, so the tab shows "No ratings yet". Fix `ApiParamConstants.doctorRatings` once the real key is known.
- `DoctorDetailsTabBarWidget` reuses the pharmacy `InformationTabItemWidget` pills. The screen's `BlocBuilder` (only on `selectedTab`) swaps between `DoctorDetailsAboutWidget(doctor)` and `DoctorDetailsRatingWidget(doctor)`. The Rating widget shows either the empty state or a `Column` of read-only `DoctorRatingItemWidget`s; they can't reuse `RateCardWidget`, because it calls `RateCubit`, which isn't provided here.
- The Delete bar stays visible on both tabs, as in the design.

## Routing
`AppRoutes.doctorDetails` (`/doctor-details`, name `doctorDetails`): `BlocProvider(create: getIt<DoctorDetailsCubit>(param1: state.extra! as DoctorEntity))`.

## Not built (and why)
- **Status badge and filter chips (All / Verified / Pending / Suspended):** the API sends `status: "0"`, and the codes' meaning isn't documented.
- **Years of experience and ★ rating on the card; Email, Joined, ID expiry and documents on details:** not in the API.
- **Verify / Suspend buttons:** only Delete was requested.

## Localization
`doctorsTitle`, `doctorsRegistered` (`{count}`), `doctorsEmptyState`, `doctorDetails*` row labels, `doctorDeleteButton`. The "-" reuses `pharmacyDetailsEmptyValue`.
