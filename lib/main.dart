import 'package:flutter/material.dart';

import 'screens/game_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FruitSliceApp());
}

class FruitSliceApp extends StatelessWidget {
  const FruitSliceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fruit Slice',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const GameScreen(),
    );
  }
}
