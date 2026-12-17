# Objective-S

[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Swift 6](https://img.shields.io/badge/swift-6.0%2B-orange.svg)](Package.swift)
[![Platforms](https://img.shields.io/badge/platforms-macOS%2010.15%2B%20%7C%20iOS%2015%2B-lightgrey.svg)](#requirements)

**Keep writing Objective-C. Use every new Apple SDK.**

Objective-S (`OS`) is the Objective-C layer for the post-Swift Apple SDK. It wraps
Swift-only frameworks — SwiftUI, SwiftData, Combine, StoreKit 2, Swift Charts,
Swift concurrency — in `OS*` classes built for Objective-C message syntax.
No compiler fork. No new language. Stock Xcode, App Store-safe.

Foundation stays `NS` (NextStep). Objective-S is `OS`.

```objc
@import ObjectiveS;

OSView *ui = [OSStack vertical:@[
    [[OSText text:@"Hello from Objective-C"] fontWithSize:24],
    [OSButton button:@"Tap" action:^{
        NSLog(@"tapped");
    }],
] spacing:12];

OSHost *host = [[OSHost alloc] initWithRootView:ui];
// iOS: [self presentViewController:host animated:YES completion:nil];
// macOS: add `host` as a child NSViewController of your window's content controller.
```

> **Since 2016.** Objective-S started on **2016-09-09**.

---

## Why this exists

Apple keeps adding SDKs that are only surfaced in Swift. Much of UIKit, AppKit,
and Foundation is still Objective-C-callable, but the new frameworks are not:

| Already callable from Objective-C | Swift-only (bridged by Objective-S) |
| --- | --- |
| UIKit / AppKit / Foundation additions | SwiftUI |
| Completion-handler APIs | SwiftData |
| KVO, `NSNotification`, `NSProgress` | Combine / Observation |
| `NSJSONSerialization`, `NSCoding` | StoreKit 2 |
| `NSRegularExpression`, `NSDateFormatter` | Swift Charts, `FormatStyle`, `AttributedString` |
| Most older framework classes | `async`/`await`, actors, typed throws |

Objective-S is a Swift shim library with a disciplined Objective-C surface: every
public type is `@objc` Swift with an `OS` prefix, block-based callbacks, and
`OSResult`/`NSError` error handling. Your app stays Objective-C; the shims call
the modern SDKs underneath.

## Quickstart

Add Objective-S to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/kaindrs/Objective-S.git", from: "0.2.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "ObjectiveS", package: "Objective-S"),
    ]),
]
```

In your Objective-C files:

```objc
@import ObjectiveS;
```

### Declarative UI (ObjCUI → SwiftUI)

```objc
OSStack *root = [OSStack vertical:@[
    [[OSText text:@"Settings"] fontWithSize:28],
    [OSButton button:@"Continue" action:^{
        [self continueTapped];
    }],
    [OSStack horizontal:@[
        [OSText text:@"Status" ].bold(),
        [OSText text:@"Ready"],
    ] spacing:8],
] spacing:16];

OSHost *host = [[OSHost alloc] initWithRootView:root];
// iOS: UIViewController subclass; macOS: NSViewController subclass.
```

Modifiers are chainable and return `OSView *`:

```objc
OSView *card = [[[[OSText text:@"Card"] padding:12]
                    background:[OSColor accent]]
                    foregroundColor:[OSColor label]]
                    frameWithWidth:240 height:80];
```

### Form controls

`OSState` backs editable controls, so values stay in sync between the UI and Objective-C:

```objc
OSState *name = [OSState stateWithValue:@"Objective-S"];
OSState *enabled = [OSState stateWithValue:@YES];
OSState *format = [OSState stateWithValue:@0];

OSTextField *field = [OSTextField textFieldWithLabel:@"Name" state:name placeholder:@"Name"];
OSToggle *toggle = [OSToggle toggleWithLabel:@"Enabled" state:enabled];
OSPicker *picker = [OSPicker pickerWithLabel:@"Format" options:@[@"A", @"B"] selection:format];

OSState *secure = [OSState stateWithValue:@""];
OSTextField *secret = [OSTextField secureTextFieldWithLabel:@"API key" state:secure placeholder:@"Paste key"];

OSView *form = [OSStack vertical:@[field, toggle, picker, secret] spacing:10];

// observe changes from Objective-C
[format onChange:^(id value) {
    NSLog(@"format changed to %@", value);
}];
```

### Swift concurrency → completion blocks

```objc
OSTaskHandle *handle = [OSTask asyncWork:^OSResult *{
    // Runs off the main actor; do synchronous work here.
    return [OSResult resultWithSuccess:@"done"];
} completion:^(OSResult *result) {
    // Always delivered on the main actor.
    if (result.isSuccess) {
        NSLog(@"%@", result.value);
    }
}];

// Optional: [handle cancel];
```

### SwiftData

```objc
NSError *error = nil;
OSStore *store = [OSStore openInMemoryAndReturnError:&error];
if (store) {
    [store saveWithIdentifier:@"greeting"
                      payload:[@"hello" dataUsingEncoding:NSUTF8StringEncoding]
                        error:&error];
    NSData *payload = [store payloadForIdentifier:@"greeting" error:&error];
}
```

### Combine

```objc
OSPublisher *publisher = [OSPublisher new];
OSSubscription *token = [publisher sink:^(id value) {
    NSLog(@"got %@", value);
}];
[publisher send:@"event"];
[token cancel];
```

### StoreKit 2

```objc
[OSProduct fetch:@[@"com.example.pro"] completion:^(NSArray<OSProduct *> *products, NSError *error) {
    for (OSProduct *product in products) {
        NSLog(@"%@ — %@", product.displayName, product.displayPrice);
    }
}];
```

### Swift Charts

```objc
OSChart *chart = [OSChart barChart:@[
    [OSChartDatum datumWithLabel:@"Q1" value:12.0],
    [OSChartDatum datumWithLabel:@"Q2" value:18.5],
]];
```

Multi-series stacked area chart with relative-time X axis and unit-labelled Y axis:

```objc
OSChartSeries *download = [OSChartSeries seriesWithName:@"Download"
                                                 values:downloadSamples
                                                  color:[OSColor blue]];
OSChartSeries *upload = [OSChartSeries seriesWithName:@"Upload"
                                               values:uploadSamples
                                                color:[OSColor colorWithRed:1 green:0.62 blue:0.04 alpha:1]];
OSChart *traffic = [OSChart stackedAreaChart:@[download, upload] valueLabel:@"KB/s"];
```

### JSON

```objc
OSResult *json = [OSJSON stringWithObject:@{@"name": @"Objective-S", @"ok": @YES}];
OSResult *object = [OSJSON objectWithJSONString:@"{\"count\":2}"];
```

## What ships in 0.2.0

| Domain | Objective-C classes | Wraps |
| --- | --- | --- |
| Runtime | `OSVersion`, `OSResult`, `OSOption` | Foundation / Swift `Result` ergonomics |
| Concurrency | `OSTask`, `OSTaskHandle` | Swift `Task`, `Task.sleep`, `MainActor` |
| UI (ObjCUI) | `OSView`, `OSText`, `OSStack`, `OSButton`, `OSColor`, `OSHost`, `OSState`, `OSTextField`, `OSToggle`, `OSPicker` | SwiftUI + `UIHostingController` / `NSHostingController` |
| Observe | `OSPublisher`, `OSObservable`, `OSSubscription` | Combine `PassthroughSubject` / `CurrentValueSubject` |
| Data | `OSStore`, `OSJSON` | SwiftData `ModelContainer` / Foundation JSON |
| Kit | `OSProduct`, `OSChart`, `OSChartDatum`, `OSChartSeries` | StoreKit 2 / Swift Charts (bar + stacked area) |

Full selector reference: [`Docs/api/ObjectiveS.md`](Docs/api/ObjectiveS.md).
Not yet bridged (tracked in the [roadmap](Docs/roadmap.md)): WidgetKit,
App Intents, persistent SwiftData configurations, `@Observable` (Swift
Observation), and additional ObjCUI controls such as lists, navigation, sheets,
and bindings.

## Proving it

Everything in the repo is covered by tests and a runnable Objective-C consumer:

- **39 tests** — 29 Swift tests and **10 pure Objective-C tests** that import the
  module with `@import ObjectiveS;` and call it through normal message sends
  (`Tests/ObjCConsumerTests`).
- **`ObjCDemo`** — a small Objective-C executable (`swift run ObjCDemo`) that
  exercises `OSResult`, `OSOption`, ObjCUI, `OSJSON`, `OSPublisher`, and `OSTask`.
- **iOS build** — `xcodebuild -scheme ObjectiveS -destination
  'generic/platform=iOS'` builds the `UIHostingController` path as well as the
  macOS `NSHostingController` path.
- **Naming check** — `./scripts/check-naming.sh` rejects collisions with Apple's
  `OS*` symbols and the `OS_*` macro family.

Run everything with:

```sh
./scripts/verify.sh
```

## Requirements

- Xcode 16 or newer, Swift 6 toolchain, SwiftPM.
- macOS 10.15+ / iOS 15+ (set in `Package.swift`). Newer SDK bridges are
  `@available`-gated: `OSProduct` needs macOS 12+, `OSChart` needs macOS 13+,
  and `OSStore` (SwiftData) needs macOS 14+ / iOS 17+. Everything else
  (ObjCUI, `OSTask`, Combine, JSON, runtime) works back to the floor.
- Apps linking Objective-S link the Swift runtime, which Xcode embeds
  automatically. There is no compiler fork, no private API, and no runtime
  swizzling.

## Architecture

```
Objective-C app
   │  [OSStack vertical:… spacing:12]   (message sends)
   ▼
OS* façade  ──  @objc Swift classes in module ObjectiveS
   │              generated ObjectiveS-Swift.h consumed via `@import ObjectiveS;`
   ▼
Apple Swift-only SDKs
   SwiftUI · SwiftData · Combine · StoreKit 2 · Swift Charts · Swift concurrency
```

Each `OS*` class holds the Swift-only value (`AnyView` tree, `ModelContainer`,
`AnyPublisher` subject, `Task`, `Product`, `Chart`). Sync APIs return
`OSResult` or take `NSError **`; async APIs use blocks delivered on the main
actor and return an `OSTaskHandle` for cancellation. Read more in
[`Docs/architecture.md`](Docs/architecture.md) and
[`Docs/bridging-guide.md`](Docs/bridging-guide.md).

## Naming

- Classes: **`OS` + domain name** (`OSView`, `OSTask`, `OSStore`).
- Reserved for future C/macro symbols: **`OBJS_`** — never `OS_*`, which Apple
  owns in `<os/base.h>`, and never `OSLog`, `OSStatus`, `OSObject`,
  `OSDictionary`, `OSArray`, `OSData`, `OSString`, or `OSAtomic*`.
- Objective-C selectors are explicit and stable; see the API reference.

Details: [`Docs/naming.md`](Docs/naming.md).

## Documentation

| Document | Contents |
| --- | --- |
| [`Docs/architecture.md`](Docs/architecture.md) | Design, module layout, runtime and error model |
| [`Docs/bridging-guide.md`](Docs/bridging-guide.md) | How to wrap a new Swift-only Apple SDK |
| [`Docs/naming.md`](Docs/naming.md) | Prefixes, selectors, Apple collision list |
| [`Docs/api/ObjectiveS.md`](Docs/api/ObjectiveS.md) | Complete Objective-C selector reference |
| [`Docs/roadmap.md`](Docs/roadmap.md) | What is done and what comes next |
| [`CHANGELOG.md`](CHANGELOG.md) | Release history |

## Contributing

Issues and pull requests are welcome. Start with
[`CONTRIBUTING.md`](CONTRIBUTING.md) and run `./scripts/verify.sh` before
opening a PR.

## License

Apache License 2.0 — see [LICENSE](LICENSE) and [NOTICE](NOTICE).

Objective-S is not affiliated with or endorsed by Apple Inc. Apple, Objective-C,
Swift, SwiftUI, SwiftData, Combine, StoreKit, and Xcode are trademarks of
Apple Inc.
