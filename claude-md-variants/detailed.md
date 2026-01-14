# CLAUDE.md (Detailed)

Comprehensive guidance for Claude Code in the Microsoft Office monorepo.

---

## CRITICAL RULES

### Git Restrictions
- **NEVER** use `git push --force` or any force push variant
- **DO NOT** push unless user explicitly asks
- **ALWAYS** use native `git` commands for repo operations

### Azure DevOps
- **ALWAYS** use `az` CLI commands
- **ALWAYS** use `huanlu@microsoft.com` for current user

---

## Build System (MDK)

The MDK (Microsoft Development Kit) is the build system for this repository.

### Basic Commands

```bash
mdk build <component>                    # Build component
mdk build -d <component>                 # Build with dependencies
mdk build <component> -p ios/mac/device  # Platform-specific build
mdk build <component> -c debug/ship      # Configuration (debug or ship)
mdk build comp1 comp2 -c ship -p device  # Build multiple components
mbu test <component> debug               # Run tests
```

### Platform Targets

| Platform | Flag |
|----------|------|
| iOS Simulator | `-p ios` |
| iOS Device | `-p device` |
| macOS | `-p mac` |

### Finding Build Targets

1. Check component's CLAUDE.md if it exists
2. Infer from path: `documentmru/localmru/` → `mdk build documentmru_localmru`
3. For mso/: find `LIBLETNAME` in `sources.inc`, use `mdk build mso:<LIBLETNAME>`

### Build Files

**DIRS** - specifies subdirectories to build per platform:
```
DIRS = \
   ios{ios} \
   mac{mac} \
   test{apple} \
```

**sources.inc** - shared build properties:
- `LIBLETNAME` - library name
- `SOURCES_SHARED` - cross-platform sources
- `SOURCES_IOS`, `SOURCES_MAC` - platform-specific

---

## Platform-Specific Code

### Preprocessor Macros

| Macro | Purpose |
|-------|---------|
| `MS_TARGET_IOS` | iOS-specific code |
| `MS_TARGET_MAC` | macOS-specific code |
| `MS_TARGET_APPLE` | Both iOS and macOS |

### File Naming Conventions

- `*_apple.mm` - Shared Apple code (iOS + macOS)
- `*_ios.mm` - iOS only
- `*_mac.mm` - macOS only
- `*_android.cpp` - Android only
- `*_win32.cpp` - Windows only

---

## Git Workflow

### Branch Naming

- **User branches**: `user/<alias>/<topic-name>` (e.g., `user/huanlu/fix-crash`)
- **Team branches**: `official/<team>` or `lkg/<team>/dev`

### PR Guidelines

- Squash commits unless they must stay separate
- Always include work item links

---

## Code Patterns

### Error Handling

```cpp
HRESULT hr = S_OK;
IfFailRet(SomeFunction());  // Return on failure
SetHrRet(E_FAIL);           // Set hr and return
```

### Feature Gates

```cpp
Mso::AB::Optimized::ChangeGate   // For bug fixes
Mso::AB::Optimized::FeatureGate  // For new features
```

### Memory Management

```cpp
UniquePtr<T> ptr;                    // Unique ownership
Mso::TCntPtr<IInterface> spInterface; // Reference counted
```

---

## Key Directories

| Directory | Purpose |
|-----------|---------|
| liblet/ | Cross-platform libraries |
| mbu/projects/ | Apple build plists |
| mso/ | Core shared libraries |
| docsui/ | File browsing/MRU framework |
