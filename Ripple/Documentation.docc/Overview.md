# Overview

Ripple is an iPhone-first SwiftUI app that recommends cleaner times for flexible household tasks using NESO regional carbon-intensity forecasts.

The current build includes:

- a setup screen that validates and saves the user's outward postcode
- a home screen that loads live or cached forecast-backed recommendations
- a task detail screen that explains the best window and two fallbacks
- a task editor for creating or updating saved flexible tasks
- a settings screen for postcode updates, source attribution, privacy notes, and manual refresh

Starter tasks are added once during setup so the first home screen has real content without mock forecasts.

The app uses SwiftUI, Observation, SwiftData, async/await networking, a small domain layer, and a repository layer that exposes cache freshness to the UI. Swift Testing covers the main decoding, repository, recommendation, and editor-validation paths.

Widget and App Intents work are not part of this build.

## API

Ripple uses the official NESO Carbon Intensity regional postcode endpoints.

- The primary forecast source is `/regional/intensity/{from}/fw48h/postcode/{postcode}`.
- A lightweight current-region lookup is also available via `/regional/postcode/{postcode}`.
- The API layer decodes only the fields Ripple needs and maps them into normalized `CarbonForecastSlot` values so the rest of the app does not depend on raw API payloads.
