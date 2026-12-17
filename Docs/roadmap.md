# Roadmap

## 0.2.0 - shipped (2026-12-17)

- `OSState`, `OSTextField`, `OSToggle`, `OSPicker`: editable SwiftUI form
  controls backed by Objective-C-visible state.

## 0.1.0 - shipped (2026-12-16)

- Runtime: `OSResult`, `OSOption`, `OSVersion`.
- Concurrency: `OSTask` / `OSTaskHandle` (background work, main actor, sleep,
  cancellation, async -> completion).
- ObjCUI: `OSView`, `OSText`, `OSStack`, `OSButton`, `OSColor`, `OSHost`
  (SwiftUI hosted via `UIHostingController` / `NSHostingController`).
- Observe: `OSPublisher`, `OSObservable`, `OSSubscription` (Combine).
- Data: `OSStore` (in-memory SwiftData), `OSJSON`.
- Kit: `OSProduct` (StoreKit 2), `OSChart`, `OSChartDatum`, `OSChartSeries`
  (bar charts and stacked area charts).
- Platform: macOS 10.15+ / iOS 15+ with availability-gated newer bridges.
- Tests: 39 (29 Swift + 10 pure Objective-C), `ObjCDemo`, iOS build check.

## 0.3.0 - ObjCUI depth

- `OSList`, `OSForEach`, `OSImage`, `OSSpacer`, `OSDivider`, `OSScrollView`.
- `OSNavigationStack`, `OSSheet`, presentation modifiers.
- `OSFont` / `OSFontWeight` / `OSAlignment` value wrappers.
- Expanded iOS example app target proving `UIHostingController` hosting.

## 0.4.0 - Concurrency and observation depth

- `OSAsyncSequence` bridge, task groups, `OSTimer`.
- `OSActor` shim utilities and main-actor helpers.
- `OSObservable` generalization over Swift Observation (`@Observable`) via
  callback bridges.
- Structured cancellation propagation tests.

## 0.5.0 - Data and Kit depth

- Persistent `OSStore` configurations (URL-backed SwiftData container),
  schema/versioning helpers.
- `OSCodable` bridge for Swift `Codable` types exposed to Objective-C.
- StoreKit 2: purchases, transactions, entitlement observation.
- Swift Charts: line/point charts, axes options, series styling.
- App Intents / WidgetKit adapter guide and template extension targets.

## 0.6.0 - Distribution

- Prebuilt `ObjectiveS.xcframework` release artifacts.
- DocC documentation bundle.
- CocoaPods podspec for legacy projects.

## Non-goals

- A new Objective-C compiler or syntax dialect.
- Reimplementing Foundation/UIKit types.
- Private API use, swizzling, or jailbreak-only runtime tricks.
