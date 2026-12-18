/// Prismfall CLI — list levels, solve puzzles, export SVG previews, and verify.
library;

import 'dart:io';

import 'package:prismfall/prismfall.dart';

void main(List<String> args) {
  final command = args.isEmpty ? 'list' : args.first;

  switch (command) {
    case 'list':
      print('Prismfall Campaign Levels (${campaignLevels.length})');
      print('─' * 56);
      for (final level in campaignLevels) {
        print(
          '  ${level.id.padRight(18)} ${level.name.padRight(18)} '
          '${level.width}x${level.height}  par ${level.par}',
        );
      }
    case 'solve':
      final solver = const LevelSolver();
      var solved = 0;
      for (final level in campaignLevels) {
        final sol = solver.solve(level);
        if (sol != null) {
          solved++;
          print(
            '  [OK] ${level.id.padRight(18)} moves=${sol.totalMoves} '
            '(par=${level.par}) nodes=${sol.nodesExplored}',
          );
        } else {
          print('  [FAIL] ${level.id}');
        }
      }
      print('\nSolved $solved/${campaignLevels.length} campaign levels.');
      if (solved != campaignLevels.length) exit(1);
    case 'render':
      final outDir = args.length > 1 ? args[1] : 'assets/previews';
      Directory(outDir).createSync(recursive: true);
      final solver = const LevelSolver();
      final renderer = const SvgRenderer();

      for (final level in campaignLevels) {
        final session = GameSession(level: level);
        final unsolvedSvg = renderer.render(level, session.tiles, session.result);
        File('$outDir/${level.id}-start.svg').writeAsStringSync(unsolvedSvg);

        final sol = solver.solve(level);
        if (sol != null) {
          sol.rotationsNeeded.forEach((pos, count) {
            for (var i = 0; i < count; i++) {
              session.rotateAt(pos);
            }
          });
          final solvedSvg =
              renderer.render(level, session.tiles, session.result);
          File('$outDir/${level.id}-solved.svg').writeAsStringSync(solvedSvg);
        }
      }
      print('Rendered SVG previews to $outDir/');
    default:
      print('Usage: dart run bin/prismfall.dart <list|solve|render [outDir]>');
      exit(64);
  }
}
