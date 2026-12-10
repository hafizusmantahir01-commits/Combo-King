import 'package:combo_king/game/game_state.dart';
import 'package:combo_king/game/seeded_random.dart';
import 'package:combo_king/game/shapes.dart';
import 'package:combo_king/util.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shapes and rotations are built', () {
    expect(shapes.isNotEmpty, true);
    expect(smallShapes.isNotEmpty, true);
    for (final s in shapes) {
      expect(s.w >= 1 && s.w <= 5, true);
      expect(s.h >= 1 && s.h <= 5, true);
    }
  });

  test('scoring table', () {
    expect(basePoints(1), 10);
    expect(basePoints(2), 30);
    expect(basePoints(3), 60);
    expect(basePoints(5), 140);
  });

  test('seeded random repeats exactly', () {
    final a = SeededRandom(42);
    final b = SeededRandom(42);
    final xs = List.generate(50, (_) => a.nextInt(1000));
    final ys = List.generate(50, (_) => b.nextInt(1000));
    expect(xs, ys);
    // Fixed values so the app and the web build can be checked against each other.
    final c = SeededRandom(42);
    expect([c.nextInt(1000000), c.nextInt(1000000), c.nextInt(1000000)], [355432, 18348, 557059]);
  });

  test('number format', () {
    expect(fmt(0), '0');
    expect(fmt(1234), '1,234');
    expect(fmt(1234567), '1,234,567');
  });
}
