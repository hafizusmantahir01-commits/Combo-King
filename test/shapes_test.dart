import 'package:combo_king/game/game_state.dart';
import 'package:combo_king/game/shapes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shapes aur rotations bante hain', () {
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
}
