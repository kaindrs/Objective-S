# Bridging guide: wrapping a Swift-only Apple SDK

Use this checklist whenever you add a new `OS*` bridge.

## 1. Decide the Objective-C shape first

Write the call site you want in Objective-C before writing Swift:

```objc
[OSProduct fetch:@[@"com.example.pro"] completion:^(NSArray<OSProduct *> *products, NSError *error) {
    // ...
}];
```

Keep the public surface to ObjC-native types:

| Swift-only | Objective-C-safe replacement |
| --- | --- |
| struct / value type | `NSObject` wrapper class (`OSChartDatum`) |
| generic `Result<T, E>` | `OSResult` (`value` + `error`) |
| optional generic | `OSOption` or nullable object |
| enum with payload | wrapper class or raw-value `@objc enum` |
| `async` function | completion block + returned `OSTaskHandle` |
| protocol with associated type | concrete `OS*` class |
| `@Observable` / Combine `Publisher` | `OSPublisher` / `OSObservable` + `OSSubscription` |
| `throws` | `OSResult` or Swift `throws` mapped to `NSError **` |

## 2. Write the `@objc` Swift class

```swift
import Foundation
import SomeSwiftOnlySDK

@objc(OSWidgetThing)
public final class OSWidgetThing: NSObject {
    private let underlying: SomeSwiftOnlyType

    @objc public let title: String

    @objc public init(title: String) {
        self.title = title
        self.underlying = SomeSwiftOnlyType(title: title)
        super.init()
    }

    @objc public static func fetch(_ identifier: String,
                                   completion: @escaping @Sendable (OSResult) -> Void) -> OSTaskHandle {
        let task = Task {
            do {
                let value = try await SomeSwiftOnlyType.load(identifier)
                await MainActor.run { completion(.success(value)) }
            } catch {
                await MainActor.run { completion(OSResult.failure(error as NSError)) }
            }
        }
        return OSTaskHandle(task: task)
    }
}
```

Rules:

- Use `@objc(OSName)` so the Objective-C name never depends on module naming.
- Annotate selectors explicitly when Swift's automatic translation could drift:
  `@objc(vertical:spacing:)`.
- Mark closures `@Sendable` when they cross into a `Task`; mark wrapper classes
  `@unchecked Sendable` only when all stored state is immutable or locked.
- UI/hosting work belongs on the main actor (`@MainActor` on `OSHost`).
- Keep Swift generics and value types private.

## 3. Gatekeeper checks

- [ ] Swift test in `Tests/ObjectiveSTests` covering success, failure, and
      cancellation (for async APIs).
- [ ] Objective-C call-site test in `Tests/ObjCConsumerTests` invoking every new
      selector from `.m` via `@import ObjectiveS;`.
- [ ] Completion delivered on the main thread asserted in at least one test.
- [ ] Selector documented in `Docs/api/ObjectiveS.md`.
- [ ] `./scripts/check-naming.sh` passes (no `OS_*`, no Apple `OS*` collisions).
- [ ] `CHANGELOG.md` updated.

## 4. What cannot be bridged this way

- **App extension entry points** — WidgetKit (`Widget`), App Intents
  (`AppIntent`), and Live Activities require Swift types at the extension
  boundary. Ship a tiny Swift extension target that conforms to the SDK
  protocol and calls into shared Objective-C or Objective-S code.
- **Swift macros and result builders** — compile-time Swift syntax cannot be
  expressed in Objective-C. `OSView` models a builder output as explicit tree
  objects instead.
- **Arbitrary generic constraints** — expose concrete, type-erased classes. If
  callers need type safety, add typed convenience subclasses or validation at
  construction time.
