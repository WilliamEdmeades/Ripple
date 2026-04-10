# Data Flow

## Setup

1. The setup screen captures an outward postcode.
2. `SetupViewModel` normalizes it and asks the NESO current regional postcode endpoint for the matching region.
3. `UserSettings` stores the outward postcode and region name in SwiftData.
4. A few starter tasks are added once so the home screen has real content right away.

## Forecast Loading

1. Home, task detail, and settings ask `ForecastRepository` for forecast data.
2. The repository normalizes the postcode, checks `ForecastCache`, and decides whether the saved data is still fresh enough to reuse.
3. If the cache is missing or stale, the repository calls the live NESO API client.
4. The API layer decodes only the fields Ripple needs and maps them into `CarbonForecastSlot` values.
5. Fresh remote results are written back into `ForecastCache`.

## Recommendation Flow

1. View models pass `CarbonForecastSlot` values and a small `FlexibleTask` value into `RecommendationEngine`.
2. The engine filters out past or disallowed slots.
3. It builds candidate windows that fit the task duration.
4. It ranks them by average forecast intensity.
5. It returns a `RecommendationSummary` with one best window, two fallbacks, and plain-English explanation text.

## UI Rendering

- Views stay passive and render view-model state.
- Home shows the favorite task first, then the rest of the saved tasks.
- Task detail shows the best window, fallback windows, explanation, and region context.
- Settings handles postcode updates, source attribution, privacy copy, and manual refresh.
