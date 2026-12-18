/// Handcrafted Prismfall campaign levels with escalating optical mechanics.
library;

import 'models.dart';

Tile _emitter(Direction dir, [BeamColor color = BeamColor.white]) =>
    Tile(kind: TileKind.emitter, direction: dir, color: color, locked: true);

Tile _target(BeamColor color) =>
    Tile(kind: TileKind.target, color: color, locked: true);

Tile _wall() => const Tile(kind: TileKind.wall, locked: true);

Tile _mirror(bool slash, {bool locked = false}) => Tile(
      kind: slash ? TileKind.mirrorSlash : TileKind.mirrorBackslash,
      locked: locked,
    );

Tile _splitter(Direction dir, {bool locked = false}) => Tile(
      kind: TileKind.splitter,
      direction: dir,
      locked: locked,
    );

Tile _filter(BeamColor color) =>
    Tile(kind: TileKind.filter, color: color, locked: true);

Tile _portal(String id) =>
    Tile(kind: TileKind.portal, portalId: id, locked: true);

/// Returns all built-in campaign levels in progression order.
final List<Level> campaignLevels = [
  Level(
    id: '01-first-bounce',
    name: 'First Bounce',
    chapter: 'I · Refraction',
    width: 7,
    height: 5,
    par: 1,
    hint: 'Click the mirror to toggle it between / and \\.',
    tiles: {
      const GridPos(0, 2): _emitter(Direction.east, BeamColor.cyan),
      const GridPos(4, 2): _mirror(true), // rotate once to `\` -> south
      const GridPos(4, 4): _target(BeamColor.cyan),
    },
  ),
  Level(
    id: '02-corner-shot',
    name: 'Corner Shot',
    chapter: 'I · Refraction',
    width: 8,
    height: 6,
    par: 2,
    hint: 'Route the beam around the obsidian pillar using both mirrors.',
    tiles: {
      const GridPos(0, 1): _emitter(Direction.east, BeamColor.red),
      const GridPos(3, 1): _mirror(true), // needs `\` -> south
      const GridPos(4, 1): _wall(),
      const GridPos(4, 2): _wall(),
      const GridPos(3, 4): _mirror(false), // needs `\` -> east
      const GridPos(7, 4): _target(BeamColor.red),
    },
  ),
  Level(
    id: '03-additive-dawn',
    name: 'Additive Dawn',
    chapter: 'II · Chromatics',
    width: 8,
    height: 6,
    par: 2,
    hint: 'Red + Green light merges into Yellow on the target prism.',
    tiles: {
      const GridPos(0, 2): _emitter(Direction.east, BeamColor.red),
      const GridPos(4, 1): _emitter(Direction.south, BeamColor.green),
      const GridPos(2, 2): _mirror(true, locked: true), // `/` -> north
      const GridPos(2, 0): _mirror(false), // rotate to `/` -> east
      const GridPos(6, 2): _mirror(true), // optional decoy
      const GridPos(6, 0): _target(BeamColor.red),
      const GridPos(4, 4): _target(BeamColor.yellow),
      const GridPos(0, 4): _emitter(Direction.east, BeamColor.red),
    },
  ),
  Level(
    id: '04-prism-fork',
    name: 'Prism Fork',
    chapter: 'II · Chromatics',
    width: 9,
    height: 6,
    par: 2,
    hint: 'Rotate the beam splitter so it feeds both the top and right targets.',
    tiles: {
      const GridPos(0, 3): _emitter(Direction.east, BeamColor.blue),
      const GridPos(4, 3): _splitter(Direction.south), // rotate 2x -> north
      const GridPos(4, 0): _target(BeamColor.blue),
      const GridPos(8, 3): _target(BeamColor.blue),
      const GridPos(6, 1): _wall(),
      const GridPos(6, 2): _wall(),
    },
  ),
  Level(
    id: '05-color-gate',
    name: 'Color Gate',
    chapter: 'II · Chromatics',
    width: 9,
    height: 6,
    par: 2,
    hint: 'White light carries Red, Green, and Blue. Use the filter to isolate Cyan.',
    tiles: {
      const GridPos(0, 2): _emitter(Direction.east, BeamColor.white),
      const GridPos(3, 2): _splitter(Direction.east), // rotate 1x -> south
      const GridPos(5, 2): _filter(BeamColor.cyan),
      const GridPos(8, 2): _target(BeamColor.cyan),
      const GridPos(3, 4): _filter(BeamColor.red),
      const GridPos(3, 5): _target(BeamColor.red),
    },
  ),
  Level(
    id: '06-twin-portals',
    name: 'Twin Portals',
    chapter: 'III · Warps',
    width: 9,
    height: 6,
    par: 2,
    hint: 'Portals preserve beam direction. Aim into portal A to strike the far chamber.',
    tiles: {
      const GridPos(0, 1): _emitter(Direction.east, BeamColor.magenta),
      const GridPos(2, 1): _mirror(true), // `\` -> south
      const GridPos(2, 4): _portal('A'),
      const GridPos(5, 0): _wall(),
      const GridPos(5, 1): _wall(),
      const GridPos(5, 2): _wall(),
      const GridPos(5, 3): _wall(),
      const GridPos(5, 4): _wall(),
      const GridPos(5, 5): _wall(),
      const GridPos(7, 1): _portal('A'),
      const GridPos(7, 4): _mirror(true), // `\` -> east
      const GridPos(8, 4): _target(BeamColor.magenta),
    },
  ),
  Level(
    id: '07-magenta-vault',
    name: 'Magenta Vault',
    chapter: 'III · Warps',
    width: 9,
    height: 7,
    par: 3,
    hint: 'Combine Red and Blue rays inside the locked vault using the splitter and mirrors.',
    tiles: {
      const GridPos(0, 3): _emitter(Direction.east, BeamColor.red),
      const GridPos(8, 3): _emitter(Direction.west, BeamColor.blue),
      const GridPos(4, 1): _target(BeamColor.magenta),
      const GridPos(2, 3): _mirror(false), // `/` -> north
      const GridPos(2, 1): _mirror(false), // `/` -> east
      const GridPos(6, 3): _mirror(true), // `\` -> north
      const GridPos(6, 1): _mirror(false, locked: true), // `\` -> west
    },
  ),
  Level(
    id: '08-tri-spectrum',
    name: 'Tri-Spectrum',
    chapter: 'IV · Mastery',
    width: 10,
    height: 7,
    par: 3,
    hint: 'Split a single white beam through three chromatic filters to light all targets.',
    tiles: {
      const GridPos(0, 3): _emitter(Direction.east, BeamColor.white),
      const GridPos(3, 3): _splitter(Direction.east), // rotate -> north
      const GridPos(3, 1): _filter(BeamColor.red),
      const GridPos(3, 0): _target(BeamColor.red),
      const GridPos(6, 3): _splitter(Direction.west), // rotate -> south
      const GridPos(6, 5): _filter(BeamColor.green),
      const GridPos(6, 6): _target(BeamColor.green),
      const GridPos(8, 3): _filter(BeamColor.blue),
      const GridPos(9, 3): _target(BeamColor.blue),
    },
  ),
];
