/// Stateful interactive game session with undo/redo, scoring, and replays.
library;

import 'dart:convert';

import 'models.dart';
import 'optics_engine.dart';

class GameSession {
  GameSession({
    required this.level,
    OpticsEngine? engine,
  })  : _engine = engine ?? const OpticsEngine(),
        _tiles = Map<GridPos, Tile>.from(level.tiles) {
    _recompute();
  }

  final Level level;
  final OpticsEngine _engine;
  Map<GridPos, Tile> _tiles;

  final List<MoveRecord> _undoStack = [];
  final List<MoveRecord> _redoStack = [];
  late SimulationResult _result;

  Map<GridPos, Tile> get tiles => Map.unmodifiable(_tiles);

  SimulationResult get result => _result;

  int get moves => _undoStack.length;

  bool get canUndo => _undoStack.isNotEmpty;

  bool get canRedo => _redoStack.isNotEmpty;

  bool get isSolved => _result.isSolved;

  /// Star rating from 0 (unsolved) to 3 (at or below par).
  int get stars {
    if (!isSolved) return 0;
    if (moves <= level.par) return 3;
    if (moves <= level.par + 2) return 2;
    return 1;
  }

  void _recompute() {
    _result = _engine.simulate(
      width: level.width,
      height: level.height,
      tiles: _tiles,
    );
  }

  /// Rotates the rotatable tile at [pos] clockwise by 1 step.
  /// Returns `true` if the move was valid and applied.
  bool rotateAt(GridPos pos, {bool recordHistory = true}) {
    final current = _tiles[pos];
    if (current == null || !current.isRotatable) return false;
    _tiles[pos] = current.rotatedClockwise();
    if (recordHistory) {
      _undoStack.add(MoveRecord(pos: pos, step: _undoStack.length + 1));
      _redoStack.clear();
    }
    _recompute();
    return true;
  }

  /// Undoes the last rotation move.
  bool undo() {
    if (_undoStack.isEmpty) return false;
    final last = _undoStack.removeLast();
    _redoStack.add(last);
    final tile = _tiles[last.pos];
    if (tile != null) {
      // Rotate 3 times clockwise for 4-state tiles, or 1 time for 2-state mirrors.
      final turns =
          (tile.kind == TileKind.mirrorSlash || tile.kind == TileKind.mirrorBackslash)
              ? 1
              : 3;
      var updated = tile;
      for (var i = 0; i < turns; i++) {
        updated = updated.rotatedClockwise();
      }
      _tiles[last.pos] = updated;
    }
    _recompute();
    return true;
  }

  /// Redoes a previously undone rotation move.
  bool redo() {
    if (_redoStack.isEmpty) return false;
    final next = _redoStack.removeLast();
    _undoStack.add(next);
    final tile = _tiles[next.pos];
    if (tile != null) {
      _tiles[next.pos] = tile.rotatedClockwise();
    }
    _recompute();
    return true;
  }

  /// Resets the board back to the level's initial state.
  void reset() {
    _tiles = Map<GridPos, Tile>.from(level.tiles);
    _undoStack.clear();
    _redoStack.clear();
    _recompute();
  }

  /// Exports the current move history as a portable JSON replay string.
  String exportReplayJson() => jsonEncode({
        'levelId': level.id,
        'moves': _undoStack.map((m) => m.toJson()).toList(),
        'solved': isSolved,
        'stars': stars,
      });

  /// Replays a list of [MoveRecord] actions from a fresh level reset.
  void applyReplay(List<MoveRecord> records) {
    reset();
    for (final rec in records) {
      rotateAt(rec.pos);
    }
  }
}
