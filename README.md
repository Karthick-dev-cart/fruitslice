# Fruit Slice

A Fruit Ninja-style slicing game, built with Flutter: fruit launches on a
parabolic arc under gravity, and a drag gesture slices anything it passes
through.

## Gameplay

- Drag across the screen to slice fruit. Avoid the bombs -- slicing one
  costs a life instead of scoring.
- Letting a bomb fall off the bottom is safe; letting real fruit fall costs
  a life. Losing all lives ends the run. Best score is saved locally.
- Spawn rate increases the longer you survive.

## Architecture

- `lib/game_logic.dart` — pure-Dart `FruitSliceGame` engine:
  - Fruit follows real projectile motion (gravity accelerates `vy` every
    tick), unlike a straight vertical rise.
  - A slice is detected via point-to-*segment* distance (clamped
    projection), not a simple point-radius check or an unclamped
    infinite-line distance -- so a fast swipe only slices what its actual
    drag path passed near, not anything collinear with it off in the
    distance.
  - No Flutter imports, fully unit-testable.
- `lib/screens/game_screen.dart` — `Ticker`-driven UI, `CustomPaint`
  renderer with a swipe trail, drag input (each drag segment between
  consecutive touch points is checked for slices, so fast swipes aren't
  missed).
- `lib/services/score_service.dart` — best-score persistence via
  `shared_preferences`.
- `lib/theme/app_theme.dart` — dark Material 3 theme.

## Tests

`test/widget_test.dart` covers the engine in isolation: slicing in range and
scoring, a miss beyond threshold, slicing a bomb costing a life instead of
scoring, a real fruit's fall costing a life while a bomb's doesn't,
game-over on the last life, gravity's effect on velocity, and -- the
trickiest part of the geometry -- that slice detection correctly clamps to
the segment rather than the infinite line through it.

```
flutter test
```

## Run

```
flutter pub get
flutter run -d windows   # or any supported platform
```
