import 'dart:convert';

import 'package:prismfall/prismfall.dart';
import 'package:test/test.dart';

void main() {
  group('BeamColor', () {
    test('additive mixing follows RGB bitmask algebra', () {
      expect(BeamColor.red.mix(BeamColor.green), BeamColor.yellow);
      expect(BeamColor.red.mix(BeamColor.blue), BeamColor.magenta);
      expect(BeamColor.green.mix(BeamColor.blue), BeamColor.cyan);
      expect(
        BeamColor.red.mix(BeamColor.green).mix(BeamColor.blue),
        BeamColor.white,
      );
    });

    test('filters isolate matching RGB channels', () {
      expect(BeamColor.white.filter(BeamColor.cyan), BeamColor.cyan);
      expect(BeamColor.yellow.filter(BeamColor.red), BeamColor.red);
      expect(BeamColor.red.filter(BeamColor.blue), BeamColor.none);
    });
  });

  group('OpticsEngine', () {
    const engine = OpticsEngine();

    test('terminates cleanly on infinite mirror loops', () {
      final result = engine.simulate(
        width: 5,
        height: 5,
        tiles: {
          const GridPos(2, 1): const Tile(
            kind: TileKind.emitter,
            direction: Direction.east,
            color: BeamColor.cyan,
          ),
          const GridPos(3, 1): const Tile(kind: TileKind.mirrorBackslash),
          const GridPos(3, 3): const Tile(kind: TileKind.mirrorSlash),
          const GridPos(1, 3): const Tile(kind: TileKind.mirrorBackslash),
          const GridPos(1, 1): const Tile(kind: TileKind.mirrorSlash),
        },
      );
      expect(result.visitedStates, greaterThan(0));
      expect(result.bounces, greaterThanOrEqualTo(4));
    });

    test('teleports beams through paired portals preserving direction', () {
      final result = engine.simulate(
        width: 6,
        height: 3,
        tiles: {
          const GridPos(0, 0): const Tile(
            kind: TileKind.emitter,
            direction: Direction.east,
            color: BeamColor.magenta,
          ),
          const GridPos(2, 0): const Tile(kind: TileKind.portal, portalId: 'A'),
          const GridPos(2, 2): const Tile(kind: TileKind.portal, portalId: 'A'),
          const GridPos(5, 2): const Tile(
            kind: TileKind.target,
            color: BeamColor.magenta,
          ),
        },
      );
      expect(result.isSolved, isTrue);
    });
  });

  group('GameSession', () {
    test('supports undo, redo, reset, and replay JSON export', () {
      final session = GameSession(level: campaignLevels.first);
      expect(session.isSolved, isFalse);

      final mirrorPos = const GridPos(4, 2);
      expect(session.rotateAt(mirrorPos), isTrue);
      expect(session.isSolved, isTrue);
      expect(session.moves, 1);
      expect(session.stars, 3);

      final json = jsonDecode(session.exportReplayJson()) as Map<String, dynamic>;
      expect(json['solved'], isTrue);
      expect(json['stars'], 3);

      expect(session.undo(), isTrue);
      expect(session.isSolved, isFalse);
      expect(session.canRedo, isTrue);

      expect(session.redo(), isTrue);
      expect(session.isSolved, isTrue);

      session.reset();
      expect(session.moves, 0);
      expect(session.isSolved, isFalse);
    });
  });

  group('Campaign & Solver', () {
    const solver = LevelSolver();

    test('solves every built-in campaign level', () {
      for (final level in campaignLevels) {
        final sol = solver.solve(level);
        expect(sol, isNotNull, reason: 'Expected ${level.id} to be solvable');
        final session = GameSession(level: level);
        sol!.rotationsNeeded.forEach((pos, count) {
          for (var i = 0; i < count; i++) {
            session.rotateAt(pos);
          }
        });
        expect(session.isSolved, isTrue, reason: '${level.id} should verify solved');
      }
    });

    test('SvgRenderer produces valid glowing SVG markup', () {
      final level = campaignLevels.first;
      final session = GameSession(level: level);
      final svg = const SvgRenderer().render(level, session.tiles, session.result);
      expect(svg, startsWith('<svg'));
      expect(svg, contains(level.name));
      expect(svg, endsWith('</svg>\n'));
    });
  });
}
