# Changelog

All notable changes to Objective-S are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-16

Initial public release of the Objective-C layer for the post-Swift Apple SDK.
The project name and inception date (2016-09-09) are carried forward from the
original `bleen-dev/Objective-S` repository; this is a clean-room implementation.

### Added

- `OSResult` and `OSOption`: ObjC-friendly result and optional boxes.
- `OSTask` / `OSTaskHandle`: Swift concurrency (`Task`) bridged to ObjC blocks,
  with cancellation and main-actor delivery.
- ObjCUI (`OSView`, `OSText`, `OSStack`, `OSButton`, `OSColor`, `OSHost`):
  declarative SwiftUI trees constructed from Objective-C, hosted on iOS
  (`UIHostingController`) and macOS (`NSHostingController`).
- `OSPublisher`, `OSObservable`, `OSSubscription`: Combine-backed observation.
- `OSStore`: SwiftData in-memory store bridge with identifier-keyed records.
- `OSJSON`: `OSResult`-based JSON encoding and decoding.
- `OSProduct`: StoreKit 2 product wrapper and async fetch bridge.
- `OSChart` / `OSChartDatum`: Swift Charts bar charts built from ObjC data.
- `ObjCDemo`: a runnable Objective-C executable exercising the bridge.
- 38 tests: Swift unit tests plus 10 pure Objective-C consumer tests using
  `@import ObjectiveS;` (macOS test run) and an iOS simulator/device build gate.
