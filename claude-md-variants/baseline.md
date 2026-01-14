# CLAUDE.md (Baseline)

Basic guidance for Claude Code.

## Build System

```bash
mdk build <component>           # Build component
mdk build -p ios/mac/device     # Platform-specific
mdk build -c debug/ship         # Configuration
```

## Platform Code

- Use `MS_TARGET_IOS`, `MS_TARGET_MAC`, `MS_TARGET_APPLE` preprocessor macros
- File suffixes: `*_ios.mm`, `*_mac.mm`, `*_apple.mm`

## Git

- User branches: `user/<alias>/<topic>`
- Always squash merge PRs

## Error Handling

```cpp
IfFailRet(SomeFunction());
SetHrRet(E_FAIL);
```
