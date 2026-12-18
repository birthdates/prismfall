/// Renders a Prismfall board and ray-trace simulation as crisp glowing SVG.
library;

import 'models.dart';

class SvgRenderer {
  const SvgRenderer({this.cellSize = 72});

  final double cellSize;

  String render(
    Level level,
    Map<GridPos, Tile> tiles,
    SimulationResult sim, {
    bool showTitle = true,
  }) {
    final pad = 28.0;
    final header = showTitle ? 54.0 : 0.0;
    final boardW = level.width * cellSize;
    final boardH = level.height * cellSize;
    final w = boardW + pad * 2;
    final h = boardH + pad * 2 + header;

    double cx(int x) => pad + x * cellSize + cellSize / 2;
    double cy(int y) => pad + header + y * cellSize + cellSize / 2;

    final buf = StringBuffer()
      ..writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $w $h" '
        'width="${w.toInt()}" height="${h.toInt()}">',
      )
      ..writeln('<defs>')
      ..writeln(
        '  <filter id="glow" x="-50%" y="-50%" width="200%" height="200%">'
        '<feGaussianBlur stdDeviation="4.5" result="blur"/>'
        '<feMerge><feMergeNode in="blur"/><feMergeNode in="SourceGraphic"/></feMerge>'
        '</filter>',
      )
      ..writeln(
        '  <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">'
        '<stop offset="0%" stop-color="#0b1021"/>'
        '<stop offset="100%" stop-color="#111936"/>'
        '</linearGradient>',
      )
      ..writeln('</defs>')
      ..writeln('<rect width="$w" height="$h" rx="18" fill="url(#bg)"/>');

    if (showTitle) {
      final status = sim.isSolved ? 'SOLVED' : '${sim.satisfiedCount}/${sim.totalTargets} LIT';
      final statusColor = sim.isSolved ? '#2ee59d' : '#ffd166';
      buf
        ..writeln(
          '<text x="$pad" y="34" fill="#eef2ff" font-family="Inter, system-ui, sans-serif" '
          'font-size="20" font-weight="700">${level.name}</text>',
        )
        ..writeln(
          '<text x="${pad + 0}" y="52" fill="#8ea0c8" font-family="Inter, system-ui, sans-serif" '
          'font-size="12" letter-spacing="1.2">${level.chapter.toUpperCase()} · PAR ${level.par}</text>',
        )
        ..writeln(
          '<rect x="${w - pad - 108}" y="20" width="108" height="28" rx="14" '
          'fill="$statusColor" fill-opacity="0.16" stroke="$statusColor" stroke-width="1.2"/>',
        )
        ..writeln(
          '<text x="${w - pad - 54}" y="38" text-anchor="middle" fill="$statusColor" '
          'font-family="Inter, system-ui, sans-serif" font-size="11" font-weight="700">$status</text>',
        );
    }

    // Board frame & grid.
    buf.writeln(
      '<rect x="$pad" y="${pad + header}" width="$boardW" height="$boardH" '
      'rx="12" fill="#0d1328" stroke="#223057" stroke-width="1.5"/>',
    );
    for (var x = 0; x < level.width; x++) {
      for (var y = 0; y < level.height; y++) {
        final gx = pad + x * cellSize;
        final gy = pad + header + y * cellSize;
        buf.writeln(
          '<rect x="${gx + 2}" y="${gy + 2}" width="${cellSize - 4}" height="${cellSize - 4}" '
          'rx="6" fill="#121a33" fill-opacity="0.65" stroke="#1e2a4a" stroke-width="1"/>',
        );
      }
    }

    // Ray segments with glow.
    buf.writeln('<g filter="url(#glow)" stroke-linecap="round">');
    for (final seg in sim.segments) {
      final x1 = cx(seg.from.x);
      final y1 = cy(seg.from.y);
      final x2 = cx(seg.to.x).clamp(pad, pad + boardW);
      final y2 = cy(seg.to.y).clamp(pad + header, pad + header + boardH);
      buf
        ..writeln(
          '<line x1="$x1" y1="$y1" x2="$x2" y2="$y2" '
          'stroke="${seg.color.hex}" stroke-width="5.5" stroke-opacity="0.72"/>',
        )
        ..writeln(
          '<line x1="$x1" y1="$y1" x2="$x2" y2="$y2" '
          'stroke="#ffffff" stroke-width="1.6" stroke-opacity="0.88"/>',
        );
    }
    buf.writeln('</g>');

    // Tiles.
    final targetByPos = {for (final t in sim.targetStatuses) t.pos: t};
    for (final entry in tiles.entries) {
      final p = entry.key;
      final t = entry.value;
      final x = cx(p.x);
      final y = cy(p.y);

      switch (t.kind) {
        case TileKind.empty:
          break;
        case TileKind.wall:
          buf.writeln(
            '<rect x="${x - 22}" y="${y - 22}" width="44" height="44" rx="8" '
            'fill="#1c2541" stroke="#3a4c7a" stroke-width="2"/>',
          );
        case TileKind.emitter:
          final ex = x + t.direction.dx * 16;
          final ey = y + t.direction.dy * 16;
          buf
            ..writeln(
              '<circle cx="$x" cy="$y" r="18" fill="#18223f" '
              'stroke="${t.color.hex}" stroke-width="3"/>',
            )
            ..writeln(
              '<circle cx="$x" cy="$y" r="8" fill="${t.color.hex}" filter="url(#glow)"/>',
            )
            ..writeln(
              '<line x1="$x" y1="$y" x2="$ex" y2="$ey" '
              'stroke="${t.color.hex}" stroke-width="3.5" stroke-linecap="round"/>',
            );
        case TileKind.target:
          final status = targetByPos[p];
          final lit = status?.satisfied ?? false;
          buf
            ..writeln(
              '<circle cx="$x" cy="$y" r="19" fill="${lit ? t.color.hex : '#111830'}" '
              'fill-opacity="${lit ? '0.28' : '1'}" stroke="${t.color.hex}" '
              'stroke-width="${lit ? '3.5' : '2.2'}" stroke-dasharray="${lit ? '' : '5 4'}"/>',
            )
            ..writeln(
              '<polygon points="$x,${y - 10} ${x + 10},$y $x,${y + 10} ${x - 10},$y" '
              'fill="${lit ? t.color.hex : 'none'}" stroke="${t.color.hex}" stroke-width="2"/>',
            );
        case TileKind.mirrorSlash:
          buf.writeln(
            '<line x1="${x - 19}" y1="${y + 19}" x2="${x + 19}" y2="${y - 19}" '
            'stroke="${t.locked ? '#8ea0c8' : '#e0f2fe'}" stroke-width="5.5" stroke-linecap="round"/>',
          );
        case TileKind.mirrorBackslash:
          buf.writeln(
            '<line x1="${x - 19}" y1="${y - 19}" x2="${x + 19}" y2="${y + 19}" '
            'stroke="${t.locked ? '#8ea0c8' : '#e0f2fe'}" stroke-width="5.5" stroke-linecap="round"/>',
          );
        case TileKind.splitter:
          final sx = x + t.direction.dx * 16;
          final sy = y + t.direction.dy * 16;
          buf
            ..writeln(
              '<polygon points="$x,${y - 18} ${x + 18},$y $x,${y + 18} ${x - 18},$y" '
              'fill="#1c2747" stroke="#a8dadc" stroke-width="2.5"/>',
            )
            ..writeln(
              '<line x1="$x" y1="$y" x2="$sx" y2="$sy" '
              'stroke="#f8f9fa" stroke-width="3" stroke-linecap="round"/>',
            );
        case TileKind.filter:
          buf
            ..writeln(
              '<rect x="${x - 16}" y="${y - 16}" width="32" height="32" rx="6" '
              'fill="${t.color.hex}" fill-opacity="0.22" stroke="${t.color.hex}" stroke-width="2.5"/>',
            )
            ..writeln(
              '<circle cx="$x" cy="$y" r="5" fill="${t.color.hex}"/>',
            );
        case TileKind.portal:
          buf
            ..writeln(
              '<circle cx="$x" cy="$y" r="18" fill="#6b21a8" fill-opacity="0.28" '
              'stroke="#c084fc" stroke-width="3"/>',
            )
            ..writeln(
              '<text x="$x" y="${y + 5}" text-anchor="middle" fill="#f3e8ff" '
              'font-family="Inter, sans-serif" font-size="14" font-weight="700">${t.portalId ?? 'A'}</text>',
            );
      }
    }

    buf.writeln('</svg>');
    return buf.toString();
  }
}
