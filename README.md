# Imposter Party

A local pass-and-play social deduction party game built with Flutter. Gather 3 to 12 players around a single device, pass it around for secret role & word briefings, drop subtle clues, debate who is bluffing, and vote out the imposter—before they steal the win with a final guess.

---

## How to Play

1. **Configure the Match:** Choose 3–12 players, 1–3 imposters, clue rounds (1–3), word category, difficulty, and turn/discussion timers.
2. **Pass & Reveal:** Pass the device around privately. Each player holds to flip their secret card—**Crewmates** see the secret word, while **Imposters** only learn they are the imposter.
3. **Clue Rounds:** Players take turns giving brief verbal clues about the word without giving it away. Imposters listen and bluff to blend in.
4. **Discuss & Vote:** Debate openly, then cast private elimination votes on the device. Ties trigger a tie-breaker revote.
5. **Final Guess Twist:** If the imposter is caught, they get one last shot to guess the secret word. Guess correctly and the imposter steals the victory!

---

## Features

- **Flexible Party Setup:** Supports 3–12 players, 1–3 imposters, customizable player names, and 1–3 clue rounds.
- **Word Packs & Difficulty:** 6 built-in categories (**Movies**, **Animals**, **Food**, **Countries**, **Technology**, **Sports**), **Random** mix, plus **Custom Word Packs** across **Easy**, **Medium**, and **Hard** difficulties.
- **Immersive Audio & Visuals:** Sound effects & ambient loop (`audioplayers`), haptic feedback, configurable animation intensity (`Low`, `Medium`, `High`), and 3 dark accent themes (`Neon Cyber`, `Midnight Violet`, `Crimson Noir`).
- **Local Arena Stats:** Tracks total games played, Imposter vs. Crew win rates, and top MVP players using `shared_preferences`.
- **Safe Pass-and-Play Flow:** Hold-to-reveal cards, private voting handoffs, and safe navigation across every phase.

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.10.0`)
- **State Management:** `flutter_riverpod`
- **Routing:** `go_router`
- **Local Persistence:** `shared_preferences`
- **Audio & Feedback:** `audioplayers`, Flutter `HapticFeedback`
- **UI & Typography:** `material_ui`, `google_fonts` (Orbitron, Space Grotesk, Plus Jakarta Sans), `lucide_icons_flutter`

---

## Project Structure

```text
lib/
├── main.dart                  # App entry point & orientation setup
├── app.dart                   # Root MaterialApp.router + theme binding
├── core/                      # Constants, word bank, theme, router, audio/haptics, validators
├── domain/                    # Entities, repository interfaces, and game use cases
├── data/                      # Local storage & word pack datasources + repository impls
├── features/                  # Feature modules (MVVM: models, viewmodels, views, widgets)
│   ├── splash/                # Animated splash screen
│   ├── home/                  # Landing screen, orbiting emblem, How to Play, arena stats
│   ├── setup/                 # Squad, imposter count, category, difficulty, custom packs
│   ├── reveal/                # Hold-to-reveal secret briefing flow
│   ├── gameplay/              # Clue turn carousel & discussion timer
│   ├── voting/                # Private ballot casting & vote tally overlay
│   ├── results/               # Imposter final guess challenge & match summary
│   └── settings/              # Sound, haptics, animation intensity, theme, stats reset
└── shared/                    # Reusable glass cards, gradient buttons, particle & glow effects
assets/
└── sounds/                    # WAV sound effects & ambient audio loop
```

---

## Getting Started

### Prerequisites
- Flutter SDK (with Dart `^3.10.0`)
- Xcode (for iOS / macOS builds) or Chrome (for Web)

### Run Locally

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Launch on a connected device or simulator
flutter run
```

To target a specific platform or device:

```bash
flutter devices
flutter run -d <device_id>
```
