# Offline and Cache Behavior

Ripple uses a cache-first strategy for forecast data:

1. Normalize the user's postcode to an outward postcode and look for a matching cached forecast.
2. Reuse cached data immediately when it is still fresh.
3. Fetch a remote forecast when the cache is missing or stale.
4. Save successful remote results back into SwiftData.
5. If the network request fails but stale cached data still exists, surface the stale data with an explicit stale state.
6. If neither remote nor cached data is usable, return a failure state.

The rules stay intentionally simple:

- Cache entries are treated as fresh for 30 minutes.
- Only slots that still extend beyond the requested start time are considered usable.
- The UI can distinguish fresh data, valid cached data, stale fallback data, and complete failure.
