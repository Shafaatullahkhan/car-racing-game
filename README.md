# 🏎️ Turbo Rush — Flutter Car Racing Game

A fully offline, side-scrolling endless highway car racing game built with Flutter + Flame Engine. Features day/night cycles, turbo boosts, coin collection, 6 unlockable car skins, crash animations, and a local leaderboard.

---

## 📁 Project Structure

```
car_racing/
├── lib/
│   ├── main.dart                             # App entry point
│   ├── game/
│   │   ├── car_racing_game.dart              # 🔥 Core Flame game — game loop, collisions, spawning
│   │   └── components/
│   │       ├── player_car.dart               # Player car — Canvas drawn, skins, turbo flame, shield
│   │       ├── obstacle_car.dart             # Enemy cars — random colors, scrolling
│   │       ├── collectibles.dart             # Coins (spinning anim) + Power-up hexagons
│   │       └── road_background.dart          # Road, sky, trees, buildings, day/night cycle
│   ├── screens/
│   │   ├── home_screen.dart                  # Home with animated title, car preview, buttons
│   │   ├── game_screen.dart                  # In-game HUD, lane buttons, swipe, power-up bars
│   │   ├── garage_screen.dart                # Car skin shop — unlock with coins
│   │   └── leaderboard_screen.dart           # Top 10 scores + stats summary
│   ├── widgets/
│   │   └── game_over_overlay.dart            # CRASHED! screen with score breakdown
│   └── utils/
│       ├── game_config.dart                  # Constants, car skin definitions, enums
│       ├── game_data_manager.dart            # SharedPreferences — scores, coins, skins
│       └── sound_manager.dart                # AudioPlayers — SFX + engine sound
├── assets/
│   ├── audio/                                # Sound files (add your own .mp3s)
│   └── images/                               # Optional sprite images
└── pubspec.yaml
```

---

## 🚀 Setup & Run

```bash
# 1. Create a new Flutter project
flutter create car_racing
cd car_racing

# 2. Replace all lib/ files + pubspec.yaml with the provided source

# 3. Install dependencies
flutter pub get

# 4. (Optional) Add audio assets to assets/audio/
# Game runs silently without them — no crashes

# 5. Run
flutter run
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flame` | ^1.17.0 | 2D game engine — loop, Canvas rendering, events |
| `shared_preferences` | ^2.2.3 | Offline coin/score/skin persistence |
| `audioplayers` | ^6.0.0 | Sound effects + engine loop |
| `flutter_animate` | ^4.5.0 | UI animations (fade, scale, shimmer, slide) |
| `google_fonts` | ^6.2.1 | Bangers + Orbitron for racing game style |

---

## 🎮 Gameplay

### How to Play
- **Tap UP / DOWN buttons** or **swipe up/down** to switch lanes
- **Avoid** oncoming traffic cars
- **Collect** 🪙 coins for currency and score
- **Grab** power-ups for advantages
- Speed increases over time — how far can you go?

### Lanes
3 scrolling lanes on a highway. Player starts in the middle.

### Scoring
- +1 per meter traveled
- +5 per coin collected
- Speed multiplies score rate over time

---

## ⚡ Power-Ups

| Power-Up | Effect | Duration |
|---|---|---|
| ⚡ Turbo | 2× speed + flame trail + headlight glow | 3 seconds |
| 🛡 Shield | Absorbs 1 crash | Until hit |
| 🧲 Magnet | Pulls nearby coins toward player | 6 seconds |

---

## 🌅 Day / Night Cycle

The sky transitions every **60 seconds** through 4 phases:
- 🌅 **Dawn** — navy sky with orange horizon + stars fading
- ☀️ **Day** — bright blue sky, sun visible, full greenery
- 🌆 **Dusk** — purple sky with orange glow
- 🌙 **Night** — deep black sky, stars, moon, dark trees

Buildings light their windows at night.

---

## 🚗 Car Skins (6 total)

| Skin | Cost | Color |
|---|---|---|
| 🔴 Classic Red | Free | Red |
| 🔵 Ocean Blue | 100 coins | Blue |
| 🟢 Toxic Green | 200 coins | Green |
| 🟡 Solar Yellow | 350 coins | Yellow |
| ⚫ Phantom Black | 500 coins | Black + Cyan neon |
| 🏆 Gold Rush | 1000 coins | Gold |

Unlock via the **Garage** screen using coins earned in-game.

---

## 💥 Crash Animations

- **Screen shake** on collision
- **Red flash** overlay
- Player car **wobbles** on impact
- Shield absorbs impact (cyan glow effect)
- 600ms delay before game over screen

---

## 🏆 Leaderboard

- Stores top 10 scores locally via SharedPreferences
- Displays medals 🥇🥈🥉 for top 3
- Summary stats: best score, total games, best distance, total coins
- Reset button with confirmation dialog

---

## 🎵 Audio Files Needed

Place these `.mp3` files in `assets/audio/`:

| File | Trigger |
|---|---|
| `engine.mp3` | Looping engine ambient (while racing) |
| `coin.mp3` | Coin collected |
| `turbo.mp3` | Turbo activated |
| `crash.mp3` | Collision |
| `shield.mp3` | Shield pickup |
| `click.mp3` | UI button tap |
| `new_record.mp3` | New high score |
| `countdown.mp3` | Game start countdown |

Free sounds: [freesound.org](https://freesound.org) | [mixkit.co](https://mixkit.co/free-sound-effects/)

> The game **runs without audio** — all sound calls fail silently if files are missing.

---

## 🎨 Design Theme

**Retro-Futuristic Racing** — burnt orange + gold on deep navy dark mode.
- Fonts: **Bangers** (display titles) + **Orbitron** (HUD/UI)
- All cars drawn with **Flutter Canvas API** — no sprite sheets needed
- Exhaust particles, turbo flames, shield bubbles all rendered in-canvas
- Parallax scrolling: buildings (0.4×), trees (0.6×), clouds (0.25×) vs road (1×)

---

## 📱 Platform Support

| Platform | Status |
|---|---|
| Android | ✅ Full support |
| iOS | ✅ Full support |
| Web | ✅ (keyboard ↑↓ arrows + swipe) |
| Desktop | ✅ (keyboard ↑↓ arrows) |

---

*Fully offline • No internet required • Built with Flutter 3.x + Flame 1.17*
