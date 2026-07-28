import 'package:flutter_test/flutter_test.dart';

import 'package:fruitslice/game_logic.dart';
import 'package:fruitslice/main.dart';

void main() {
  test('slicing a fruit whose center lies on the swipe segment removes it and scores', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 100, vx: 0, vy: 0, radius: 20, isBomb: false));
    final scoreBefore = game.score;

    final sliced = game.sliceSegment(50, 100, 150, 100);

    expect(sliced, isTrue);
    expect(game.fruits, isEmpty);
    expect(game.score, equals(scoreBefore + 10));
  });

  test('a swipe that passes too far from a fruit does not slice it', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 100, vx: 0, vy: 0, radius: 20, isBomb: false));

    final sliced = game.sliceSegment(50, 300, 150, 300, threshold: 10);

    expect(sliced, isFalse);
    expect(game.fruits.length, equals(1));
  });

  test('slicing a bomb costs a life instead of scoring', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 100, vx: 0, vy: 0, radius: 20, isBomb: true));
    final livesBefore = game.lives;

    final sliced = game.sliceSegment(50, 100, 150, 100);

    expect(sliced, isTrue);
    expect(game.lives, equals(livesBefore - 1));
    expect(game.score, equals(0));
  });

  test('a fruit falling past the bottom unsliced costs a life', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 650, vx: 0, vy: 0, radius: 20, isBomb: false));
    final livesBefore = game.lives;

    game.update(0.0);

    expect(game.lives, equals(livesBefore - 1));
    expect(game.fruits, isEmpty);
  });

  test('a bomb falling past the bottom does not cost a life', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 650, vx: 0, vy: 0, radius: 20, isBomb: true));
    final livesBefore = game.lives;

    game.update(0.0);

    expect(game.lives, equals(livesBefore));
    expect(game.fruits, isEmpty);
  });

  test('losing all lives ends the game', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.lives = 1;
    game.fruits.add(Fruit(x: 100, y: 650, vx: 0, vy: 0, radius: 20, isBomb: false));

    game.update(0.0);

    expect(game.lives, equals(0));
    expect(game.gameOver, isTrue);
  });

  test('gravity increases downward velocity over time', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 100, y: 100, vx: 0, vy: -300, radius: 20, isBomb: false));

    game.update(0.1);

    expect(game.fruits.first.vy, greaterThan(-300));
  });

  test('slice detection correctly clamps to the segment rather than the infinite line', () {
    final game = FruitSliceGame(width: 400, height: 600);
    game.fruits.add(Fruit(x: 300, y: 0, vx: 0, vy: 0, radius: 20, isBomb: false));

    // The fruit lies exactly on the infinite line through this segment, but
    // well past its (0,0)-(200,0) endpoint -- an unclamped line-distance
    // calculation would wrongly report distance 0 and slice it regardless
    // of threshold.
    final slicedTooFar = game.sliceSegment(0, 0, 200, 0, threshold: 30);
    expect(slicedTooFar, isFalse);
    expect(game.fruits.length, equals(1));

    final slicedWithReach = game.sliceSegment(0, 0, 200, 0, threshold: 90);
    expect(slicedWithReach, isTrue);
  });

  testWidgets('Shows the intro overlay with a start button', (WidgetTester tester) async {
    await tester.pumpWidget(const FruitSliceApp());
    await tester.pump();

    expect(find.text('Fruit Slice'), findsWidgets);
    expect(find.text('Tap to start'), findsOneWidget);
  });
}
