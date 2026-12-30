# Test Execution Rules (to avoid wasting credits on tests)

- DO NOT automatically run `flutter test` or any test commands after making code modifications, unless required by the user.
- Assume the changes are correct and wait for the user to manually verify or explicitly request running tests.

# Code Style & Comments Rules

- DO NOT add obvious, redundant, or trivial comments/docstrings (e.g. `/// Creates an instance...`, `// Optional metadata`).
- Only write comments when strictly necessary to explain complex, non-obvious business logic, workarounds, or subtle edge cases. Always in english.

# Implementation Plan & Task Rules

- NEVER overwrite an existing Implementation Plan or Task document/artifact. If a new version or plan is needed, simply rename the previous file by adding a version number instead of overwriting it.

# Hot reload & Restart

- DO NOT ask to reload or restart the application, just let me know and I will do it manually.

# Localization (l10n) Rules

- DO NOT manually edit generated localization files (`lib/l10n/app_localizations*.dart`) or run `flutter gen-l10n`.
- Only edit the source `.arb` files (`lib/l10n/app_*.arb`) and notify the user when localizations need to be regenerated.

# UI/UX & Design System Rules

- ALWAYS follow the rules defined in `STYLE_GUIDE.md`.
- STRICTLY DARK MODE: Overmaps is exclusively Dark Mode only. NEVER implement light mode variants or white card/container backgrounds.
- USE DESIGN TOKENS:
  - Spacings: Use `AppSpacing` (`xxs` through `xxxl`), never hardcode raw numbers for padding, margin, or sized boxes.
  - Border Radii: Use `AppRadius` (`card: 0.0`, `xs: 4.0`, `sm: 8.0`, `chip: 12.0`, `dialog: 16.0`, `bottomSheet: 24.0`, `borderFull: 999.0`, etc.).
  - Breakpoints: Use `AppBreakpoints` (`largeScreenMinWidth = 600.0`, `maxContentWidth = 800.0`, `maxGridCrossAxisExtent = 480.0`).
  - Colors: Use `Theme.of(context).colorScheme` and `Theme.of(context).extension<CustomColors>()!`. Never hardcode raw hex colors (`Color(0x...)`) outside theme definitions.
- MAPS & CARTOGRAPHY:
  - ALWAYS use a dark, low-clutter OpenFreeMap vector style (`fiord` / dark palette) so overlaid maps remain legible without noisy POI or transit clutter.
  - Geographic boundary colors MUST come from semantic tokens in `CustomColors` (`mapOneBoundary`, `mapTwoBoundary`), never hardcoded `Colors.red` or `Colors.blue`.
  - Mandatory OpenStreetMap / OpenFreeMap attribution (`© OpenStreetMap · OpenFreeMap`) MUST always remain visible without obstructing controls.
- RESPONSIVE LAYOUTS:
  - Search screens, forms, settings, and desktop floating control panels: Always constrain horizontal expansion with `Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth), child: ...))`.
  - Adapt layouts using `LayoutBuilder` and `AppBreakpoints` (`largeScreenMinWidth = 600.0`), never platform or physical hardware guesses.
  - Lists: Adapt cleanly across mobile, tablet, desktop, and web viewports (using `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent` when wide grid layouts apply).
- EMPTY & ERROR STATES:
  - Use `AppEmptyState` for empty lists and search results instead of bare text.
  - Use `AppErrorView` with retry callback (`onRetry`) instead of infinite loading spinners or blank screens.

# Project Documentation References

- `DEVELOP.md`: Environment setup, multiplatform build tools (Linux, Web, Android, iOS, macOS, Windows), Nominatim/OpenFreeMap/Firebase integrations, and the **Feature-First** architecture overview (`lib/core/` + `lib/features/map_overlay/` + `lib/features/places/`, based on `https://docs.flutter.dev/app-architecture`).
- `STYLE_GUIDE.md`: Design system, strictly dark-mode tokens, semantic boundary colors, responsive breakpoints, spacing, radii, and map overlay UI patterns.
- `.github/workflows/README.md`: CI/CD pipeline (GitHub Actions, Codacy, Codecov, Gitleaks), required GitHub Secrets, automated releases, and Google Play Internal Testing deployment.
