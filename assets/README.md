# Bádyet Assets

This directory holds bundled brand, typography, iconography, and theme assets.

## Directory Layout & Current Assets

- `assets/branding/` *(registered in `pubspec.yaml`)* — App logos, wordmarks, and adaptive splash artwork:
  - `splash_light.png` — Transparent splash artwork rendered on `#FBFBFA` (Illustration White).
  - `splash_dark.png` — Transparent splash artwork rendered on `#161618` (Illustration Dark).
- `assets/icons/` *(registered in `pubspec.yaml`)* — Custom UI icons and launcher source artwork:
  - `badyet_appicon.png` — Source Android & iOS launcher icon.
  - `badyet_nav_logo.svg` — Adaptive `24 × 24 dp` SVG icon for the Home tab in `BadyetBottomNavBar` (tinted dynamically with `tokens.primaryInk` / `tokens.mutedInk`).
- `assets/fonts/` *(placeholder; not yet registered in `pubspec.yaml`)* — Bundled font families (`.ttf` / `.otf`, organized by family or weight).
- `assets/themes/` *(placeholder; not yet registered in `pubspec.yaml`)* — Optional paper textures and Pen & Paper theme-specific visual assets.

## Naming & Registration Conventions

1. Use lowercase `snake_case` filenames with explicit variants where applicable (e.g., `splash_light.png`, `splash_dark.png`, `paper_grain_warm.png`).
2. Keep font files paired with their license files inside `assets/fonts/<family_name>/`.
3. **Register in `pubspec.yaml` only when real files are added**:
   - Currently registered under `flutter: assets:`: `- assets/icons/` and `- assets/branding/`.
   - Add `- assets/themes/` or `flutter: fonts:` entries only once real files exist in those directories.
   - Do not register empty asset directories or non-existent font files in `pubspec.yaml`.

## Regenerating Platform Icons & Splash Screens

Whenever `assets/icons/badyet_appicon.png` or `assets/branding/splash_*.png` is updated, regenerate the native Android/iOS resources:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
