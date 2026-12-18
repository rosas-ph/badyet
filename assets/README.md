# Bádyet Assets

This directory holds bundled brand, typography, iconography, and theme assets.

## Directory Layout

- `assets/branding/` — App logos, wordmarks, and light/dark seals.
- `assets/fonts/` — Bundled font families (`.ttf` / `.otf`, organized by family or weight).
- `assets/icons/` — Custom UI icons and launcher source artwork.
- `assets/themes/` — Optional paper textures and Pen & Paper theme-specific visual assets.

## Naming & Registration Conventions

1. Use lowercase `snake_case` filenames with explicit variants where applicable (e.g., `badyet_wordmark_light.svg`, `badyet_wordmark_dark.svg`, `paper_grain_warm.png`).
2. Keep font files paired with their license files inside `assets/fonts/<family_name>/`.
3. **Register in `pubspec.yaml` only when real files are added**:
   - Add asset paths under `flutter: assets:` (e.g., `- assets/branding/`, `- assets/icons/`, `- assets/themes/`).
   - Add font family declarations under `flutter: fonts:` referencing exact `.ttf`/`.otf` paths.
   - Do not register empty asset directories or non-existent font files in `pubspec.yaml`.
