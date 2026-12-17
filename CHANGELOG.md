# Changelog

## [0.2.0] - 2026-12-17

### Added

- `OSState`: observable value backing editable controls, with string/bool/int
  accessors and an `onChange:` subscription.
- `OSTextField`: text and secure fields (with optional labels) backed by
  `OSState`.
- `OSToggle`: labelled toggle backed by `OSState`.
- `OSPicker`: labelled index-based picker backed by `OSState`.
- Swift and Objective-C tests for the new form controls.

## [0.1.0] - 2026-12-16

Initial release.

### Runtime

- `OSVersion`, `OSResult`, `OSOption`.

### Concurrency

- `OSTask`, `OSTaskHandle`: background work, main actor, sleep, cancellation,
  async work bridged to completion blocks.

### UI (ObjCUI)

- `OSView`, `OSText`, `OSStack`, `OSButton`, `OSColor`, `OSHost`.
- Hosts SwiftUI trees with `UIHostingController` on iOS and
  `NSHostingController` on macOS.

### Observe

- `OSPublisher`, `OSObservable`, `OSSubscription` backed by Combine.

### Data

- `OSStore`: in-memory SwiftData store with identifier-keyed records.
- `OSJSON`: `OSResult`-based JSON encoding and decoding.

### Kit

- `OSProduct`: StoreKit 2 product wrapper and async fetch.
- `OSChart`, `OSChartDatum`, `OSChartSeries`: Swift Charts bar charts and
  stacked area charts with relative-time X axis and labelled Y axis.

### Platform

- Supports macOS 10.15+ and iOS 15+. Newer bridges are availability-gated:
  `OSProduct` (macOS 12+), `OSChart` (macOS 13+ / iOS 16+), `OSStore`
  (macOS 14+ / iOS 17+).
- 39 tests: 29 Swift tests and 10 pure Objective-C consumer tests.
- `ObjCDemo` executable, iOS build check, and naming check.
