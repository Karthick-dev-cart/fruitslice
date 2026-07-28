import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../game_logic.dart';
import '../services/score_service.dart';

const _fruitColors = [
  Colors.redAccent,
  Colors.orangeAccent,
  Colors.yellowAccent,
  Colors.purpleAccent,
];

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  FruitSliceGame? _game;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  bool _started = false;
  int? _best;
  Offset? _lastDragPoint;
  final List<Offset> _trail = [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    ScoreService.instance.getBest().then((value) {
      if (mounted) setState(() => _best = value);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _ensureGame(double width, double height) {
    if (_game != null || width <= 0 || height <= 0) return;
    _game = FruitSliceGame(width: width, height: height);
  }

  void _startGame() {
    _game?.reset();
    _lastElapsed = null;
    setState(() => _started = true);
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = ((elapsed - _lastElapsed!).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastElapsed = elapsed;

    _game!.update(dt);
    if (_game!.gameOver) {
      _ticker.stop();
      _onGameOver();
    }
    if (mounted) setState(() {});
  }

  Future<void> _onGameOver() async {
    final isBest = await ScoreService.instance.saveIfHigher(_game!.score);
    if (!mounted || !isBest) return;
    setState(() => _best = _game!.score);
  }

  void _onPanStart(DragStartDetails details) {
    _lastDragPoint = details.localPosition;
    _trail
      ..clear()
      ..add(details.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final game = _game;
    final last = _lastDragPoint;
    if (game == null || last == null) return;
    game.sliceSegment(last.dx, last.dy, details.localPosition.dx, details.localPosition.dy);
    _lastDragPoint = details.localPosition;
    setState(() {
      _trail.add(details.localPosition);
      if (_trail.length > 12) _trail.removeAt(0);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _lastDragPoint = null;
    setState(() => _trail.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fruit Slice'),
        actions: [
          if (_started) IconButton(icon: const Icon(Icons.refresh), onPressed: _startGame),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _ensureGame(constraints.maxWidth, constraints.maxHeight);
            final game = _game;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              onTapDown: (_) {
                if (!_started || (game?.gameOver ?? false)) _startGame();
              },
              child: Stack(
                children: [
                  if (game != null)
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _GamePainter(game: game, trail: _trail),
                    ),
                  if (_started && game != null)
                    Positioned(
                      top: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          'Score: ${game.score}   Lives: ${game.lives}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (!_started) _buildIntroOverlay(),
                  if (_started && (game?.gameOver ?? false)) _buildGameOverOverlay(game!),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIntroOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.4),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Fruit Slice', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            const Text('Drag across fruit to slice it. Avoid the bombs.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
            const SizedBox(height: 12),
            if (_best != null) Text('Best: $_best', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _startGame, child: const Text('Tap to start')),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(FruitSliceGame game) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Game over', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text('Score: ${game.score}', style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _startGame, child: const Text('Play again')),
          ],
        ),
      ),
    );
  }
}

class _GamePainter extends CustomPainter {
  _GamePainter({required this.game, required this.trail});
  final FruitSliceGame game;
  final List<Offset> trail;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF10131A));

    for (var i = 0; i < game.fruits.length; i++) {
      final f = game.fruits[i];
      final color = f.isBomb ? Colors.black87 : _fruitColors[i % _fruitColors.length];
      canvas.drawCircle(Offset(f.x, f.y), f.radius, Paint()..color = color);
    }

    if (trail.length > 1) {
      final path = Path()..moveTo(trail.first.dx, trail.first.dy);
      for (final p in trail.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}
