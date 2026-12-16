# Naming

## Why `OS`

Foundation's `NS` prefix stands for NextStep. Objective-S uses **`OS`** (the
operating-system layer beside Foundation) so an Objective-C reader can tell at
a glance which side of the bridge a type belongs to:

```objc
NSString *title = @"Hello";          // Foundation (NS)
OSText *text = [OSText text:title];  // Objective-S (OS)
```

## Class prefix: `OS`

Every public Objective-C class in the module uses `@objc(OSName)`:

| Class | Domain |
| --- | --- |
| `OSVersion`, `OSResult`, `OSOption` | Runtime |
| `OSTask`, `OSTaskHandle` | Concurrency |
| `OSView`, `OSText`, `OSStack`, `OSButton`, `OSColor`, `OSHost` | UI (ObjCUI) |
| `OSPublisher`, `OSObservable`, `OSSubscription` | Observe |
| `OSStore`, `OSJSON` | Data |
| `OSProduct`, `OSChart`, `OSChartDatum` | Kit |

Internal Swift-only helpers (such as the SwiftData model `OSRecord`) are not
`@objc` and never appear in headers.

## Reserved C / macro prefix: `OBJS_`

If a future API needs a macro or a C function, use **`OBJS_`** (for example
`OBJS_EXPORT`). Never define `OS_*` symbols: Apple reserves that macro family
in `<os/base.h>` and it is imported transitively by Foundation in many builds.

## Apple collision list

These names are already used by Apple system headers or DriverKit/libkern and
must not be reused for Objective-S classes:

- `OS_*` macro family (`OS_EXPORT`, `OS_ENUM`, `OS_CLOSED_ENUM`,
  `OS_OBJECT_USE_OBJC`, …) — `<os/base.h>`
- `OSStatus` — MacTypes / CoreServices
- `OSLog`, `OSLogType`, `OSLogMessage` — `OSLog` framework
- `OSObject`, `OSDictionary`, `OSArray`, `OSData`, `OSString`, `OSNumber`,
  `OSBoolean`, `OSMetaClass` — DriverKit / libkern object family
- `OSAtomic*`, `OSSpinLock`, `OSSpinLockLock` — deprecated libkern/OSAtomic.h

The CI naming gate (`scripts/check-naming.sh`) fails on these.

## Selector style

- Class factories read as noun phrases: `+[OSText text:]`,
  `+[OSStack vertical:spacing:]`, `+[OSJSON stringWithObject:]`.
- Mutating/derived view operations are verbs or modifiers:
  `-[OSView padding:]`, `-[OSText bold]`, `-[OSView frameWithWidth:height:]`.
- Async always takes a trailing `completion:` block and returns `OSTaskHandle`:
  `+[OSProduct fetch:completion:]`.
- Errors are either `OSResult *` returns (`OSJSON`) or `NSError **` through
  Swift `throws` (`OSStore`).
- Subscription APIs return `OSSubscription` with `-cancel`; task APIs return
  `OSTaskHandle` with `-cancel`.

## Product naming

The public product/module is `ObjectiveS` (no hyphen, required by Swift module
rules) and the GitHub repository is `Objective-S`. The brand is written
**Objective-S**. Do not call it Objective-C or Swift; those are Apple's.
