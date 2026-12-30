# Overmaps

[![Codacy Badge](https://app.codacy.com/project/badge/Grade/bebc173017684c0db197fa10ab538c39)](https://app.codacy.com/gh/xcarol/overmaps/dashboard?utm_source=gh&utm_medium=referral&utm_content=&utm_campaign=Badge_grade)
[![Codecov](https://codecov.io/gh/xcarol/overmaps/graph/badge.svg)](https://codecov.io/gh/xcarol/overmaps)

**Explore two locations concurrently with transparent map overlays.**

Overmaps is an open-source Flutter application for comparing and analyzing two geographic locations side by side using translucent 2D vector map overlays and crisp geographic boundaries—powered entirely by open cartographic data.

## Key Features

- **Global Location Search**: Search cities, regions, and countries via **Nominatim (OpenStreetMap)** with debounced queries, in-memory boundary caching, and full GeoJSON `Polygon` / `MultiPolygon` rendering (including interior holes and enclaves).
- **Translucent Map Overlay**: Layer two locations seamlessly with a smooth opacity slider, automatic active-map switching at 50%, and a one-tap swap button.
- **Dual Rotation Model**: Rotate the active map individually (two-finger twist, `Ctrl + drag`, or uncoupled slider) to align two geographies, then rotate both maps together with the coupled slider while preserving their relative angle (`Δθ`), plus a one-tap reset to north.
- **Synchronized Zoom**: Zoom in or out on one map and keep the overlaid map at the exact same scale for accurate size comparisons.
- **Strictly Dark Mode & Accessible**: Designed exclusively in dark mode (`#1E1E1E` / `#121212` / `#10B981`) with high-contrast semantic boundary colors (`#2DD4BF` and `#E5BA73`), keyboard navigation, screen-reader semantics, and 200% text scaling support.
- **Multiplatform**: Built on pure Flutter canvas rendering (`flutter_map` + `flutter_map_vector_tiles`), supporting Android, Web, Linux, Windows, macOS, and iOS.

## Data Privacy

Overmaps stores your map state and preferences (selected locations, zoom, bearings, opacity, and UI options) strictly on your device using `SharedPreferences`. There are no user accounts, no cloud databases, and no advertising trackers. Map tile requests and geocoding queries go directly to OpenFreeMap and Nominatim. Firebase Crashlytics is enabled only on release mobile builds (Android/iOS) to diagnose unexpected crashes.

## Open Data Attribution

- Map data: **© [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors** (ODbL)
- Vector tiles & `fiord` dark style: **[OpenFreeMap](https://openfreemap.org/)**
- Geocoding & geographic boundaries: **[Nominatim](https://nominatim.openstreetmap.org/)**

## Documentation

- [DEVELOP.md](DEVELOP.md) — Architecture, multiplatform setup, CLI tools, Firebase, release signing, and troubleshooting.
- [STYLE_GUIDE.md](STYLE_GUIDE.md) — Design system, strictly dark-mode tokens, semantic boundary colors, accessibility, and responsive layout patterns.
- [.github/workflows/README.md](.github/workflows/README.md) — CI/CD workflows, GitHub Actions secrets, quality/security gates, and automated Google Play publishing.
