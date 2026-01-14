# CLAUDE.md (Minimal)

## Build
- `mdk build <target> -p device -c ship`
- Target from path: `foo/bar/` → `foo_bar`

## Platform
- iOS: `MS_TARGET_IOS`, `*_ios.mm`
- Mac: `MS_TARGET_MAC`, `*_mac.mm`

## Git
- Branch: `user/<alias>/<topic>`
- Squash PRs

## Errors
- `IfFailRet()`, `SetHrRet()`
- `ChangeGate` (bugs), `FeatureGate` (features)
