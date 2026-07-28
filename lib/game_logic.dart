import 'dart:math';

class Fruit {
  Fruit({required this.x, required this.y, required this.vx, required this.vy, required this.radius, required this.isBomb});
  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  final bool isBomb;
}

/// A Fruit Ninja-style slicing game: fruit launches on a parabolic arc under
/// gravity; a swipe slices anything whose center comes within reach of the
/// swipe's line *segment* (not the infinite line through it). No Flutter
/// imports -- fully unit-testable.
class FruitSliceGame {
  FruitSliceGame({required this.width, required this.height, Random? random}) : _random = random ?? Random() {
    reset();
  }

  final double width;
  final double height;
  final Random _random;

  static const double gravity = 500;
  static const double bombChance = 0.15;
  static const double fruitRadius = 24;

  late List<Fruit> fruits;
  late int score;
  late int lives;
  late bool gameOver;
  double _spawnTimer = 0;
  double _spawnInterval = 1.0;
  double _elapsed = 0;

  void reset() {
    fruits = [];
    score = 0;
    lives = 3;
    gameOver = false;
    _spawnTimer = 0;
    _spawnInterval = 1.0;
    _elapsed = 0;
  }

  void _spawnFruit() {
    final isBomb = _random.nextDouble() < bombChance;
    final x = width * 0.2 + _random.nextDouble() * width * 0.6;
    final vx = (_random.nextDouble() - 0.5) * 80;
    final vy = -(400 + _random.nextDouble() * 150);
    fruits.add(Fruit(x: x, y: height, vx: vx, vy: vy, radius: fruitRadius, isBomb: isBomb));
  }

  void update(double dt) {
    if (gameOver) return;

    _elapsed += dt;
    _spawnInterval = max(0.5, 1.0 - _elapsed * 0.008);
    _spawnTimer += dt;
    while (_spawnTimer >= _spawnInterval) {
      _spawnTimer -= _spawnInterval;
      _spawnFruit();
    }

    for (final f in fruits) {
      f.vy += gravity * dt;
      f.x += f.vx * dt;
      f.y += f.vy * dt;
    }

    final missed = fruits.where((f) => f.y - f.radius > height).toList();
    for (final f in missed) {
      if (!f.isBomb) lives--;
    }
    fruits.removeWhere((f) => f.y - f.radius > height);

    if (lives <= 0) gameOver = true;
  }

  double _distanceToSegment(double px, double py, double x1, double y1, double x2, double y2) {
    final dx = x2 - x1, dy = y2 - y1;
    final lengthSq = dx * dx + dy * dy;
    if (lengthSq == 0) {
      final ex = px - x1, ey = py - y1;
      return sqrt(ex * ex + ey * ey);
    }
    var t = ((px - x1) * dx + (py - y1) * dy) / lengthSq;
    t = t.clamp(0.0, 1.0);
    final projX = x1 + t * dx, projY = y1 + t * dy;
    final ex = px - projX, ey = py - projY;
    return sqrt(ex * ex + ey * ey);
  }

  /// Slices any unsliced fruit whose center comes within [threshold] of the
  /// segment from (x1,y1) to (x2,y2). Returns true if anything was sliced.
  bool sliceSegment(double x1, double y1, double x2, double y2, {double threshold = 30}) {
    if (gameOver) return false;
    var any = false;
    for (final f in List.of(fruits)) {
      final d = _distanceToSegment(f.x, f.y, x1, y1, x2, y2);
      if (d <= f.radius + threshold) {
        fruits.remove(f);
        if (f.isBomb) {
          lives--;
          if (lives <= 0) gameOver = true;
        } else {
          score += 10;
        }
        any = true;
      }
    }
    return any;
  }
}
