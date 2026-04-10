# Architecture

Ripple uses a small MVVM structure:

- Views stay passive and render state.
- View models own screen state and user actions.
- Domain types express tasks, forecast windows, and recommendation rules.
- Repository types coordinate the NESO API and local persistence.
- SwiftData stores only the app's small on-device models.
- The forecast repository exposes fresh, cached, and stale fallback states instead of hiding cache behavior from the UI.

The current app shell is:

- `RippleApp` owns the app entry point.
- `RootAppView` decides between setup and home from persisted `UserSettings`.
- `SetupViewModel`, `HomeViewModel`, `TaskDetailViewModel`, `TaskEditorViewModel`, and `SettingsViewModel` load and prepare screen state.
- `HomeView`, `TaskDetailView`, `TaskEditorView`, and `SettingsView` render passive UI from view-model output.
- Shared design tokens keep spacing, corners, and semantics consistent.
- Starter tasks are inserted once during setup so the first launch has usable content.

## Task Model Notes

`SavedTask` stores:

- a human-readable name
- an SF Symbol icon name
- a duration in minutes
- earliest and latest allowed hours
- a favorite flag

## Model Overview

The model layer is split into domain and persistence types:

- Domain value types such as `CarbonForecastSlot`, `RecommendationWindow`, and `RecommendationSummary` are small `Codable` structs used by repositories, recommendation logic, view models, and future system integrations.
- `FlexibleTask` gives the recommendation engine a small domain input that stays separate from `SavedTask`.
- `TaskKind` is a tiny preset enum used to seed common task defaults without hard-coding UI strings in multiple places.
- SwiftData models such as `SavedTask`, `UserSettings`, and `ForecastCache` are persistence details, not UI contracts.
- `ForecastCache` stores a JSON-encoded normalized slot payload so cached data can be reused without views or widgets depending on raw NESO responses.

## Recommendation Overview

- It filters out past slots and slots outside the task's allowed hours.
- It builds contiguous windows that are long enough for the task duration.
- It scores each candidate by average forecast intensity.
- It returns the best candidate plus two fallbacks and plain-English explanation text.

## Motion Notes

Ripple Sweep is implemented as a small reusable view modifier.

- It is only applied to the winning recommendation card.
- It plays once when a best window first appears or when the underlying forecast refreshes.
- It turns off entirely under Reduce Motion.

## Testing Notes

- postcode normalization is tested with valid outward codes, full postcodes, and invalid input
- the NESO forecast fixture is decoded and mapped into `CarbonForecastSlot` values
- repository tests cover fresh cache reuse, remote refresh with cache save, and stale fallback after remote failure
- recommendation tests cover best-window ranking, tied candidates, no valid windows, and cross-midnight eligibility
- task-editor tests cover basic validation and favorite-task persistence behavior
