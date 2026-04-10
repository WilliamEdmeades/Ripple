# Recommendation Algorithm

Ripple keeps the recommendation logic simple and explainable.

## How It Works

1. Start with normalized half-hour forecast slots for the user's region.
2. Drop any slots that are already in the past.
3. Drop any slots that fall outside the task's allowed hours.
4. Build contiguous candidate windows that are long enough to cover the task duration.
5. Score each candidate by its average forecast carbon intensity.
6. Pick the lowest average as the best window.
7. Keep the next two distinct windows as fallbacks.

## Important Details

- The score is only the average forecast intensity across the window.
- There is no hidden eco score or weighting system.
- If two candidates are effectively tied, Ripple prefers the earlier one.
- Gaps in forecast data break contiguity, so sparse data naturally reduces the number of valid candidates.
- Windows can cross midnight when the task's allowed hours also cross midnight.

## When No Window Fits

If no future forecast window matches the task duration and allowed hours, Ripple returns a summary with no best window and a plain-English explanation instead of inventing a result.
