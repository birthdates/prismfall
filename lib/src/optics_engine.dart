/// Deterministic grid ray-optics simulator for Prismfall.
library;

import 'dart:collection';

import 'models.dart';

class _BeamState {
  const _BeamState(this.pos, this.dir, this.color);

  final GridPos pos;
  final Direction dir;
  final BeamColor color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BeamState &&
          other.pos == pos &&
          other.dir == dir &&
          other.color == color;

  @override
  int get hashCode => Object.hash(pos, dir, color);
}

/// Traces all emitted light beams across a [width]x[height] tile grid.
///
/// Guarantees termination even in mirror loops or portal feedback cycles via
/// exact `(position, direction, color)` state memoization.
class OpticsEngine {
  const OpticsEngine({this.maxSteps = 4096});

  final int maxSteps;

  SimulationResult simulate({
    required int width,
    required int height,
    required Map<GridPos, Tile> tiles,
  }) {
    final segments = <RaySegment>[];
    final targetMasks = <GridPos, int>{};
    final portals = <String, List<GridPos>>{};

    final queue = Queue<_BeamState>();
    final seen = <_BeamState>{};

    // Index emitters, targets, and portals in a single pass.
    for (final entry in tiles.entries) {
      final pos = entry.key;
      final tile = entry.value;
      switch (tile.kind) {
        case TileKind.emitter:
          final next = pos.step(tile.direction);
          final state = _BeamState(next, tile.direction, tile.color);
          if (seen.add(state)) {
            queue.add(state);
          }
          segments.add(
            RaySegment(
              from: pos,
              to: next,
              direction: tile.direction,
              color: tile.color,
            ),
          );
        case TileKind.target:
          targetMasks[pos] = 0;
        case TileKind.portal:
          final id = tile.portalId ?? 'A';
          portals.putIfAbsent(id, () => []).add(pos);
        default:
          break;
      }
    }

    var steps = 0;
    var bounces = 0;

    while (queue.isNotEmpty && steps < maxSteps) {
      final current = queue.removeFirst();
      steps++;

      if (current.pos.x < 0 ||
          current.pos.x >= width ||
          current.pos.y < 0 ||
          current.pos.y >= height) {
        continue;
      }

      final tile = tiles[current.pos] ?? const Tile(kind: TileKind.empty);
      void emit(GridPos from, Direction dir, BeamColor color) {
        if (!color.isLit) return;
        final next = from.step(dir);
        final nextState = _BeamState(next, dir, color);
        if (seen.add(nextState)) {
          queue.add(nextState);
          segments.add(
            RaySegment(
              from: from,
              to: next,
              direction: dir,
              color: color,
            ),
          );
        }
      }

      switch (tile.kind) {
        case TileKind.empty:
          emit(current.pos, current.dir, current.color);
        case TileKind.wall:
        case TileKind.emitter:
          // Absorbs incoming beam.
          break;
        case TileKind.target:
          targetMasks[current.pos] =
              (targetMasks[current.pos] ?? 0) | current.color.mask;
          // Targets let light pass straight through so stacked targets work.
          emit(current.pos, current.dir, current.color);
        case TileKind.mirrorSlash:
          bounces++;
          emit(current.pos, current.dir.reflectSlash(), current.color);
        case TileKind.mirrorBackslash:
          bounces++;
          emit(current.pos, current.dir.reflectBackslash(), current.color);
        case TileKind.splitter:
          bounces++;
          // Splits incoming beam forward and sideways along the splitter axis.
          emit(current.pos, current.dir, current.color);
          emit(current.pos, tile.direction, current.color);
        case TileKind.filter:
          final filtered = current.color.filter(tile.color);
          if (filtered.isLit) {
            emit(current.pos, current.dir, filtered);
          }
        case TileKind.portal:
          final id = tile.portalId ?? 'A';
          final pair = portals[id];
          if (pair != null && pair.length >= 2) {
            final exit = pair.firstWhere(
              (p) => p != current.pos,
              orElse: () => current.pos,
            );
            if (exit != current.pos) {
              bounces++;
              emit(exit, current.dir, current.color);
            }
          }
      }
    }

    final statuses = targetMasks.entries
        .map(
          (e) => TargetStatus(
            pos: e.key,
            requiredColor: tiles[e.key]!.color,
            receivedColor: BeamColor.fromMask(e.value),
          ),
        )
        .toList()
      ..sort((a, b) {
        final cy = a.pos.y.compareTo(b.pos.y);
        return cy != 0 ? cy : a.pos.x.compareTo(b.pos.x);
      });

    return SimulationResult(
      segments: segments,
      targetStatuses: statuses,
      visitedStates: seen.length,
      bounces: bounces,
    );
  }
}
