/// Bounded backtracking hint solver for Prismfall levels.
library;

import 'models.dart';
import 'optics_engine.dart';

/// Solution returned by [LevelSolver.solve].
class SolverSolution {
  const SolverSolution({
    required this.positions,
    required this.rotationsNeeded,
    required this.nodesExplored,
  });

  final List<GridPos> positions;
  final Map<GridPos, int> rotationsNeeded;
  final int nodesExplored;

  int get totalMoves =>
      rotationsNeeded.values.fold(0, (sum, count) => sum + count);
}

class LevelSolver {
  const LevelSolver({
    this.engine = const OpticsEngine(),
    this.maxNodes = 4096,
  });

  final OpticsEngine engine;
  final int maxNodes;

  int _statesForTile(Tile tile) {
    switch (tile.kind) {
      case TileKind.mirrorSlash:
      case TileKind.mirrorBackslash:
        return 2;
      case TileKind.splitter:
      case TileKind.emitter:
        return 4;
      default:
        return 1;
    }
  }

  /// Finds a sequence of rotations that solves [level], or `null` if none is
  /// found within [maxNodes].
  SolverSolution? solve(Level level) {
    final rotPositions = level.rotatablePositions;
    final working = Map<GridPos, Tile>.from(level.tiles);
    final counts = <GridPos, int>{};
    var nodes = 0;

    bool dfs(int idx) {
      nodes++;
      if (nodes > maxNodes) return false;

      final sim = engine.simulate(
        width: level.width,
        height: level.height,
        tiles: working,
      );
      if (sim.isSolved) return true;
      if (idx >= rotPositions.length) return false;

      final pos = rotPositions[idx];
      final original = working[pos]!;
      final states = _statesForTile(original);

      var current = original;
      for (var step = 0; step < states; step++) {
        working[pos] = current;
        if (step > 0) {
          counts[pos] = step;
        } else {
          counts.remove(pos);
        }
        if (dfs(idx + 1)) return true;
        current = current.rotatedClockwise();
      }

      working[pos] = original;
      counts.remove(pos);
      return false;
    }

    if (dfs(0)) {
      return SolverSolution(
        positions: rotPositions,
        rotationsNeeded: Map.unmodifiable(counts),
        nodesExplored: nodes,
      );
    }
    return null;
  }
}
