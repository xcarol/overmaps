# Overmaps — Design System & Style Guide

This document is the **Single Source of Truth** for User Interface (UI), User Experience (UX), and component architecture in Overmaps.
**All contributors and agents must follow these guidelines strictly to ensure visual and functional consistency across the entire application.**

---

## 1. Core Principles

1. **Strictly Dark Mode Only (Cartographic Focus):**
   - Overmaps is exclusively a **Dark Mode Only** application.
   - Stacked translucent maps and geographic boundary overlays require high visual contrast. Dark neutral surfaces reduce glare, minimize eye strain, and make overlaid outlines stand out clearly.
   - All screens, floating panels, dialogs, and components must be styled using semantic tokens (`Theme.of(context).colorScheme` and `Theme.of(context).extension<CustomColors>()!`) over dark surfaces (`#1E1E1E` surface, `#121212` app bar background, `#2B2B2B` elevated containers).
   - Never implement light mode variants or hardcode bright white backgrounds for cards, lists, or containers.
   - Never hardcode raw hex colors (`Color(0x...)`, `Colors.black`, `Colors.white`) outside theme definitions under `lib/core/theme/`.

2. **Cartography, Boundary Contrast & Attribution:**
   - Always render base maps with a dark, low-clutter OpenFreeMap vector style (`fiord` / dark palette) so overlapping cities and regions remain readable without noisy POI or transit clutter.
   - Geographic boundary outlines and location markers must always use semantic tokens from `CustomColors` (`mapOneBoundary`, `mapTwoBoundary`), never hardcoded `Colors.red` or `Colors.blue`.
   - Mandatory attribution (`© OpenStreetMap · OpenFreeMap`) must always remain visible in an unobtrusive corner badge that does not obstruct interactive controls.

3. **Adaptive & Responsive Layouts (Multiplatform):**
   - Overmaps runs on Android, iOS, Web, Linux, Windows, and macOS, across viewports from `360px` phones to `1920px+` resizable desktop windows.
   - Base all adaptive layout decisions on available screen space (`LayoutBuilder` and `BoxConstraints`), never on platform checks or physical device hardware dimensions.

---

## 2. Design Tokens

All visual constants are centralized under `lib/core/theme/`:

### 2.1 Colors (`ColorScheme` & `CustomColors`)

Location: [`lib/core/theme/custom_colors.dart`](lib/core/theme/custom_colors.dart) and [`lib/core/theme/theme_service.dart`](lib/core/theme/theme_service.dart).

- **Material Color Scheme (`Theme.of(context).colorScheme`):**
  - `primary`: Accent emerald (`#10B981`) for primary actions, active toggles, sliders, and focus indicators.
  - `surface`: Background color for screens, scaffolds, and map loading canvas (`#1E1E1E`).
  - `surfaceContainerHighest`: Elevated containers, dialogs, bottom sheets, input backgrounds, and chips (`#2B2B2B`).
  - `onSurface`: Primary text and icons on dark surfaces (`#F5F5F5`).
  - `onSurfaceVariant`: Secondary text, subtitles, attribution text, and helper labels (`#9E9E9E`).
  - `error` / `onError`: Destructive actions, warnings, and error messages (`#F87171` / `#121212`).
- **Semantic Extensions (`Theme.of(context).extension<CustomColors>()!`):**
  - `appBarBackground` / `appBarText`: Main app bar background (`#121212`) and title/icon color (`#F5F5F5`).
  - `chipCardBackground`: Background for compact elevated surfaces and chips (`#2B2B2B`).
  - `dividerColor`: Subtle borders and dividers (`#333333`).
  - `destructiveAction`: Destructive or reset error emphasis (`#F87171`).
  - `mapOneBoundary`: High-contrast cyan-teal (`#2DD4BF`) for the first location's outline, marker, and search indicator.
  - `mapTwoBoundary`: High-contrast warm amber (`#E5BA73`) for the second location's outline, marker, and search indicator.
  - `floatingPanelBackground`: Translucent dark surface (`#E61E1E1E`) for floating control panels rendered directly above the stacked maps.

### 2.2 Spacing (`AppSpacing`)

Location: [`lib/core/theme/app_spacing.dart`](lib/core/theme/app_spacing.dart).
Mathematical 4dp / 8dp scale. **Never hardcode arbitrary raw padding or margin values.**

| Token | Value | Typical Usage |
| :--- | :--- | :--- |
| `AppSpacing.xxs` | `2.0` | Minimal internal spacing (attribution pill micro-padding, badges) |
| `AppSpacing.xs` | `4.0` | Gap between icon and label, compact slider row margins |
| `AppSpacing.sm` | `8.0` | Standard internal spacing, chip gaps, floating control spacing |
| `AppSpacing.md` | `12.0` | Gap between form fields, search list item padding |
| `AppSpacing.lg` | `16.0` | Standard screen margin on mobile, floating panel padding |
| `AppSpacing.xl` | `24.0` | Wide margins, empty/error state spacing |
| `AppSpacing.xxl` | `32.0` | Empty states and error view outer padding |
| `AppSpacing.xxxl` | `48.0` | Maximum block separation and minimum comfortable hit area |

### 2.3 Border Radii (`AppRadius`)

Location: [`lib/core/theme/app_radius.dart`](lib/core/theme/app_radius.dart).

| Token | Value | Target Components |
| :--- | :--- | :--- |
| `AppRadius.card` (`0.0`) | `BorderRadius.zero` | Full-bleed map canvas and edge-to-edge list rows |
| `AppRadius.xs` (`4.0`) | `Radius.circular(4.0)` | Compact badges and micro indicators |
| `AppRadius.sm` (`8.0`) | `AppRadius.borderSm` | Search input fields, standard buttons, selection tiles |
| `AppRadius.chip` (`12.0`) | `AppRadius.chip` | Place indicator chips and floating control clusters |
| `AppRadius.lg` (`16.0`) | `AppRadius.dialog` | Dialogs, alerts, and desktop floating overlay panels |
| `AppRadius.xl` (`24.0`) | `AppRadius.bottomSheet` | Bottom modal sheets (top corners) |
| `AppRadius.full` (`999.0`) | `AppRadius.borderFull` | Pills, color-dot indicators, and `OsmAttributionBadge` |

### 2.4 Typography & Text Scaling

Location: [`lib/core/theme/app_typography.dart`](lib/core/theme/app_typography.dart) and [`lib/core/utils/ui_utils.dart`](lib/core/utils/ui_utils.dart).

- Always use styles from `Theme.of(context).textTheme`:
  - `titleLarge` (20sp bold): Screen titles and major headers.
  - `titleMedium` (16sp bold/w600): Prominent place names and section headers.
  - `titleSmall` (14sp bold/w600): Compact panel headers and button titles.
  - `bodyLarge` / `bodyMedium` (16sp / 14sp): Search results, descriptions, and empty/error messages.
  - `bodySmall` (12sp): Secondary coordinates, helper text, and attribution.
  - `labelMedium` (12sp bold/medium): Slider readouts, badges, and compact action labels.
- **Accessibility Bounds:** When rendering text in layout-critical or fixed-size containers (such as floating map overlays or attribution pills), wrap with [`UiUtils.clampedTextScaler(context)`](lib/core/utils/ui_utils.dart) to clamp text scaling between `1.0` and `2.0`.

### 2.5 Responsive Breakpoints (`AppBreakpoints`)

Location: [`lib/core/theme/app_breakpoints.dart`](lib/core/theme/app_breakpoints.dart).

- `AppBreakpoints.largeScreenMinWidth` (`600.0`): Breakpoint between compact mobile and wide viewports (tablet/desktop/web).
- `AppBreakpoints.maxContentWidth` (`800.0`): Maximum content width for search screens, forms, settings, and centered desktop floating map controls.
- `AppBreakpoints.maxGridCrossAxisExtent` (`480.0`): Maximum item width when adapting lists to grids on wide screens.

---

## 3. Mandatory Reusable Components

### 3.1 Empty States: [`AppEmptyState`](lib/core/widgets/app_empty_state.dart)

Never display bare, unstyled `Text` widgets when a search query is too short or returns no results. Always use `AppEmptyState`:

```dart
AppEmptyState(
  icon: Icons.search_off,
  title: loc.emptySearchTitle,
  message: loc.emptySearchMessage,
)
```

### 3.2 Error Views with Retry: [`AppErrorView`](lib/core/widgets/app_error_view.dart)

When an asynchronous request fails (network timeout, offline, Nominatim error), replace infinite loading spinners or blank screens with `AppErrorView` and an explicit retry action:

```dart
AppErrorView(
  icon: Icons.wifi_off,
  title: loc.errorMessageGeneric,
  message: loc.networkErrorMessage,
  retryLabel: loc.retry,
  onRetry: () => _retrySearch(),
)
```

### 3.3 Floating Feedback: [`SnackMessage`](lib/core/utils/snack_bar.dart)

- Use `SnackMessage` backed by a centralized `scaffoldMessengerKey` inside `lib/core/utils/snack_bar.dart`.
- Automatically clears previous queued snackbars and enforces standard durations (4s standard, 8s for interactive action snacks).

### 3.4 Map Overlay Controls & Attribution

- **Floating control panels:** Render over `floatingPanelBackground` with a subtle `1.0` border in `dividerColor` and `AppRadius.dialog` (`16.0`) on wide screens or anchored bottom padding on compact screens.
- **Sliders (`OpacitySlider`, `BearingSlider`, `ZoomSlider`):** Style tracks, active segments, and thumbs exclusively through `Theme.of(context).colorScheme` and `CustomColors`.
- **Dual-rotation controls:** Provide clear icon buttons with `tooltip` and `Semantics` labels for toggling coupled vs. individual rotation (`🔗` / `🔓`) and resetting bearings to north (`0°`), ensuring minimum `48x48` interactive hit targets.
- **Place search buttons:** Clearly pair each location name/button with its boundary color indicator (`mapOneBoundary` or `mapTwoBoundary`).
- **Attribution (`OsmAttributionBadge`):** Always display `© OpenStreetMap · OpenFreeMap` inside a compact, semi-transparent pill (`AppRadius.borderFull`, `bodySmall`) placed where it does not collide with sliders or action buttons.

---

## 4. Layout Patterns & Responsive Architecture

### 4.1 Map Overlay Viewport & Floating Panels

- Keep the stacked dual `FlutterMap` canvas full-bleed across the entire viewport body.
- On compact screens (`<= 600px`): anchor the floating control panel full-width along the bottom with `AppSpacing.sm` / `AppSpacing.lg` padding respecting safe areas.
- On wide screens (`> 600px`): center the floating control panel horizontally and constrain its width with `AppBreakpoints.maxContentWidth` (`800.0`) so sliders remain comfortable and ergonomic on desktop monitors.

### 4.2 Search, Forms & Settings

Every non-map screen (such as place search) must constrain its body horizontally so content does not stretch across wide desktop windows:

```dart
body: Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: AppBreakpoints.maxContentWidth, // 800.0
    ),
    child: _searchBody(...),
  ),
)
```

When a wide layout benefits from multi-column presentation, adapt lists to `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: AppBreakpoints.maxGridCrossAxisExtent)`.
