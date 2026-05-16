# FitMind — AI Wardrobe Assistant

A Flutter MVP that helps you decide what to wear each day. FitMind analyzes clothing photos on-device, builds a local wardrobe, and suggests outfit combinations using color harmony, style consistency, and weather-aware filtering.

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x (Material 3) |
| State management | Riverpod 2.x |
| Navigation | GoRouter |
| Local storage | SQLite (`sqflite`) + `shared_preferences` |
| Images | On-device files (`path_provider`) |
| Image processing | `image`, `flutter_image_compress`, `palette_generator` |
| Camera | `camera`, `image_picker` |
| Fonts | Google Fonts (Inter) |
| Weather (optional) | OpenWeather REST API |

**Note:** This app runs fully offline for core features. No Firebase or cloud backend is required.

---

## Features

- **Splash & onboarding** — brand intro and feature walkthrough
- **Profile setup** — name, gender, style preference, climate region, optional avatar (stored locally)
- **Today** — daily outfit picks with match score, reasons, weather context, and alternatives
- **Wardrobe** — searchable grid with category filters
- **Add clothing** — guided camera (category silhouette overlay) or gallery picker; on-device color/style extraction
- **Clothing detail** — edit primary/secondary colors, favorite, remove from wardrobe
- **Saved** — favorited outfits and clothing
- **History** — outfits logged as worn, grouped by date
- **Profile** — edit settings, dark mode, weather region
- **Dark mode** — persistent light/dark theme

---

## Project Structure

```
lib/
  core/                 # Constants, errors, utils, extensions
  features/
    onboarding/         # Splash, onboarding, profile setup
    outfit/             # Today recommendations, favorites
    wardrobe/           # Gallery, upload, camera, detail
    history/
    profile/
  models/               # Shared data models
  repositories/         # Local repository implementations
  providers/            # Riverpod providers
  routes/               # GoRouter config & route names
  services/             # Storage, image processing, outfit engine, weather
  shared/widgets/       # Reusable UI components
  theme/                # AppTheme, colors, typography
```

---

## Getting Started

### Prerequisites

- Flutter SDK 3.x (Dart ^3.11)
- Xcode (iOS) and/or Android Studio (Android)
- For camera on a physical device: camera permissions enabled in platform config

### Run the app

```bash
flutter pub get
flutter run
```

### App launcher icons

```bash
dart run flutter_launcher_icons
```

---

## Navigation

| Route | Screen |
|-------|--------|
| `/` | Splash |
| `/onboarding` | Onboarding |
| `/profile-setup` | Profile setup |
| `/home` | Today (outfit recommendations) |
| `/wardrobe` | Wardrobe gallery |
| `/wardrobe/upload` | Add clothing |
| `/wardrobe/detail/:id` | Clothing detail |
| `/favorites` | Saved outfits & items |
| `/history` | Wear history |
| `/profile` | Profile & settings |

---

## Local Data

All data is stored on the device.

### SQLite (`fitmind.db`)

| Table | Purpose |
|-------|---------|
| `users` | User profile JSON |
| `clothing` | Wardrobe items |
| `outfits` | Saved / favorited outfits |
| `history` | Wear history entries |

### Files

- Clothing photos: app documents directory (`clothing/<userId>/`)
- Avatars: local file paths on the user profile
- Preferences: theme, onboarding completion, device user ID (`shared_preferences`)

A stable **device user ID** (UUID) is generated on first launch so wardrobe data stays scoped to the install.

---

## Weather API (Optional)

1. Get a free API key from [openweathermap.org](https://openweathermap.org/api)
2. Set it in `lib/core/constants/api_constants.dart`:

```dart
static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
```

Without a valid key, the app falls back to mock weather data. Weather is used to filter wardrobe items by season (Hot / Warm / Cool / Cold) when generating outfits.

---

## Outfit Engine

`OutfitEngineService` generates suggestions from your wardrobe:

1. **Filter** items by weather season and occasion (default: Casual)
2. **Require** at least one top and one bottom
3. **Build** random combinations (top + bottom + optional outer, shoes, accessory)
4. **Score** each outfit (0.0–1.0) and keep those above the minimum threshold (0.4)
5. **Return** the top 5 by score

### Scoring weights

| Factor | Weight / effect |
|--------|-----------------|
| Top/bottom color harmony (HSL: analogous, complementary, triadic) | ~45% |
| Neutral tones bonus | +10–15% |
| Style consistency across pieces | +10–20% |
| Avoid recently worn items (7-day window) | penalty / +10% if fresh |
| Outer layer present | +5% |
| Shoes present (complete outfit) | +10% |

The engine is rule-based and designed to be replaceable with an ML model later.

---

## Image Processing

When you add clothing, `ImageProcessingService` runs **on-device** before saving:

- Dominant colors via pixel quantization (`ColorUtils.extractDominantColors`)
- Primary and secondary hex colors
- Estimated style (e.g. Minimalist, Casual, Smart Casual)
- Season suitability from hue analysis
- Formality and tags
- Auto-generated name (e.g. `Navy T-Shirts`)

You can override colors manually on the detail screen.

---

## Wardrobe Tips for Outfits

The Today tab needs **at least one top and one bottom** in your wardrobe to generate suggestions. Use **Add Clothes** on the empty Today state or the **+** button in Wardrobe to upload items.

---

## License

Private project — not published to pub.dev (`publish_to: 'none'`).
