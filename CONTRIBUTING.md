# Contributing to Objective-S

Thanks for helping keep Objective-C first-class on Apple platforms.

## Ground rules

1. **Stock Xcode only.** No compiler forks, no private APIs, no runtime hacks.
   Every `OS*` class is `@objc` Swift in the `ObjectiveS` module.
2. **Objective-C first.** Public API must be usable through `@import ObjectiveS;`
   with idiomatic message syntax (`[OSStack vertical:views spacing:12]`).
   Only ObjC-representable types cross the boundary: `NSObject`, `@objc`
   enums with raw values, blocks, `NSError`, Foundation collections, primitives.
   Generics, structs, payload enums, and `some`/`any` stay inside the shim.
3. **`OS` prefix for classes, `OBJS_` for C/macros.** Never `OS_*` — Apple owns
   that macro family in `<os/base.h>`. See `Docs/naming.md`.
4. **`OSResult` or `NSError**` for failure.** No silent failures.
5. **Tests in both languages.** Every public class needs Swift coverage in
   `Tests/ObjectiveSTests` and an ObjC call-site test in
   `Tests/ObjCConsumerTests`. Async bridges need a main-thread assertion.
6. **Document the selector.** Update `Docs/api/ObjectiveS.md` with any new
   public API and its generated Objective-C selector.

## Workflow

```sh
swift build
swift test
swift run ObjCDemo
./scripts/check-naming.sh
```

Before opening a pull request, run the full local gate:

```sh
./scripts/verify.sh
```

CI runs the same commands on macOS, including an iOS build of the package.

## Adding a new SDK bridge

Follow `Docs/bridging-guide.md`. In short: write the Swift shim, expose `@objc`
with explicit selectors where automatic naming is unclear, wrap async work in
`OSTask`, deliver callbacks on the main actor, add Swift + ObjC tests, update
the API doc and CHANGELOG.

## Commit messages

Use conventional commits (`feat(OSUI): …`, `fix(OSStore): …`, `docs: …`).
