# Testing Strategy

Ripple uses Swift Testing for focused unit coverage.

## What Is Covered

- outward postcode normalization
- NESO response decoding with realistic fixtures
- DTO-to-domain mapping
- repository cache reuse, remote refresh, and stale fallback behavior
- recommendation ranking and edge cases
- task-editor validation and favorite-task persistence

## What Is Deliberately Avoided

- large end-to-end integration tests
- snapshot tests
- heavy UI automation
- generic infrastructure test frameworks
