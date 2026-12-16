## What changed

<!-- One paragraph. Link the issue if there is one. -->

## Checklist

- [ ] `swift test` passes (Swift + Objective-C consumer tests)
- [ ] `swift run ObjCDemo` passes
- [ ] `./scripts/check-naming.sh` passes
- [ ] New public API has a Swift test **and** an Objective-C call-site test
- [ ] Public selectors are documented in `Docs/api/ObjectiveS.md`
- [ ] `CHANGELOG.md` updated under `[Unreleased]`
- [ ] Naming rules respected (`OS` class prefix, no `OS_*` macros)
