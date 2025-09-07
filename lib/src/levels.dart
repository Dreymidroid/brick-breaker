import 'dart:math';

import 'package:brick_breaker/components/brick.dart';
import 'package:brick_breaker/src/config.dart';
import 'package:brick_breaker/utils/enum.dart';
import 'package:flame/game.dart';

List<Brick> generateStructuredLevel(int level,
    {int rows = 8, int columns = 6}) {
  // Use level number to determine pattern (you can customize this mapping)
  BrickPattern pattern;
  switch (level) {
    case 5:
      // Error
      pattern = BrickPattern.pyramid;
      break;
    case 1:
      pattern = BrickPattern.hollowSquare;
      break;
    case 2:
      // Error
      pattern = BrickPattern.decagon;
      break;
    case 3:
      pattern = BrickPattern.checkerboard;
      break;
    case 4:
      // Error
      pattern = BrickPattern.diamond;
      break;
    default:
      pattern = BrickPattern.randomGrid;
  }

  // Add some randomness to the pattern selection occasionally
  final random = Random(level);
  if (random.nextDouble() < 0.2) {
    // 20% chance to override with random pattern
    pattern = BrickPattern.values[random.nextInt(BrickPattern.values.length)];
  }

  // Generate the selected pattern
  switch (pattern) {
    case BrickPattern.pyramid:
      return _generatePyramid(level, rows: rows, columns: columns);
    case BrickPattern.hollowSquare:
      return _generateHollowSquare(level, rows: rows, columns: columns);
    case BrickPattern.decagon:
      return _generateDecagon(level, rows: rows, columns: columns);
    case BrickPattern.checkerboard:
      return _generateCheckerboard(level, rows: rows, columns: columns);
    case BrickPattern.diamond:
    // return _generateDiamond(level, rows: rows, columns: columns);
    case BrickPattern.randomGrid:
      return _generateRandomizedLevel(level, rows: rows, columns: columns);
  }
}

List<Brick> _generateRandomizedLevel(int level,
    {int rows = 8, int columns = 6}) {
  final random =
      Random(level); // Seed with level for consistent randomness per level
  List<Brick> bricks = [];

  for (var i = 0; i < columns; i++) {
    for (var j = 1; j <= rows; j++) {
      // Add some randomness to the position
      double xOffset =
          (random.nextDouble() - 0.5) * brickWidth * 0.3; // ±30% of brick width
      double yOffset = (random.nextDouble() - 0.5) *
          brickHeight *
          0.3; // ±30% of brick height

      // Ensure bricks stay within reasonable bounds
      double xPosition =
          (i + 0.5) * brickWidth + (i + 1) * brickGutter + xOffset;
      double yPosition = (j + 2.0) * brickHeight + j * brickGutter + yOffset;

      // Randomly skip some bricks (adjust probability as needed)
      if (random.nextDouble() > 0.2) {
        // 80% chance to place a brick
        bricks.add(Brick(
          position: Vector2(xPosition, yPosition),
          color: brickColors[
              i % brickColors.length], // Ensure color stays in bounds
        ));
      }
    }
  }

  return bricks;
}

List<Brick> _generatePyramid(int level, {int rows = 8, int columns = 6}) {
  final random = Random(level);
  List<Brick> bricks = [];
  // final center = columns / 2;

  for (int row = 0; row < rows; row++) {
    final rowWidth = (row < rows / 2) ? row + 1 : rows - row;
    final startCol = (columns - rowWidth) ~/ 2;

    for (int col = startCol; col < startCol + rowWidth; col++) {
      // Add slight random offset
      final xOffset = (random.nextDouble() - 0.5) * brickWidth * 0.2;
      final yOffset = (random.nextDouble() - 0.5) * brickHeight * 0.2;

      bricks.add(Brick(
        position: Vector2(
          (col + 0.5) * brickWidth + (col + 1) * brickGutter + xOffset,
          (row + 2.5) * brickHeight + row * brickGutter + yOffset,
        ),
        color: brickColors[row % brickColors.length],
      ));
    }
  }

  return bricks;
}

List<Brick> _generateHollowSquare(int level, {int rows = 8, int columns = 6}) {
  final random = Random(level);
  List<Brick> bricks = [];
  const thickness = 2;

  for (int row = 0; row < rows; row++) {
    for (int col = 0; col < columns; col++) {
      // Check if brick is on the border
      bool isBorder = row < thickness ||
          row >= rows - thickness ||
          col < thickness ||
          col >= columns - thickness;

      if (isBorder) {
        final xOffset = (random.nextDouble() - 0.5) * brickWidth * 0.1;
        final yOffset = (random.nextDouble() - 0.5) * brickHeight * 0.1;

        bricks.add(Brick(
          position: Vector2(
            (col + 0.5) * brickWidth + (col + 1) * brickGutter + xOffset,
            (row + 2.5) * brickHeight + row * brickGutter + yOffset,
          ),
          color: brickColors[(col + row) % brickColors.length],
        ));
      }
    }
  }

  return bricks;
}

List<Brick> _generateCheckerboard(int level, {int rows = 8, int columns = 6}) {
  // final random = Random(level);
  List<Brick> bricks = [];

  for (int row = 0; row < rows; row++) {
    for (int col = 0; col < columns; col++) {
      if ((row + col) % 2 == 0) {
        bricks.add(Brick(
          position: Vector2(
            (col + 0.5) * brickWidth + (col + 1) * brickGutter,
            (row + 2.5) * brickHeight + row * brickGutter,
          ),
          color: brickColors[col % brickColors.length],
        ));
      }
    }
  }

  return bricks;
}

List<Brick> _generateDecagon(int level, {int rows = 8, int columns = 6}) {
  final random = Random(level);
  List<Brick> bricks = [];
  final centerX = columns / 2;
  final centerY = rows / 2;
  final radius = min(columns, rows) / 2;

  for (int row = 0; row < rows; row++) {
    for (int col = 0; col < columns; col++) {
      // Convert to polar coordinates
      final dx = col - centerX;
      final dy = row - centerY;
      final distance = sqrt(dx * dx + dy * dy);
      final angle = atan2(dy, dx);

      // Check if point is inside a decagon (10-sided polygon)
      final sectorAngle = 2 * pi / 10;
      final sector = (angle / sectorAngle).floor();
      final angle1 = sector * sectorAngle;
      final angle2 = (sector + 1) * sectorAngle;

      // Calculate the maximum radius at these angles
      final maxRadius = 1 /
          max(cos(angle1 - sectorAngle / 2).abs(),
              cos(angle2 - sectorAngle / 2).abs());

      if (distance <= radius * maxRadius * 0.9) {
        // 0.9 makes it slightly smaller
        final xOffset = (random.nextDouble() - 0.5) * brickWidth * 0.1;
        final yOffset = (random.nextDouble() - 0.5) * brickHeight * 0.1;

        bricks.add(Brick(
          position: Vector2(
            (col + 0.5) * brickWidth + (col + 1) * brickGutter + xOffset,
            (row + 2.5) * brickHeight + row * brickGutter + yOffset,
          ),
          color: brickColors[sector % brickColors.length],
        ));
      }
    }
  }

  return bricks;
}
