/// Core immutable data models for the Prismfall optical puzzle engine.
library;

/// RGB additive color bitmask (3 bits: R=1, G=2, B=4).
///
/// Colors combine cleanly with bitwise OR (`|`) and pass through filters
/// with bitwise AND (`&`).
enum BeamColor {
  none(0, 'None', '#000000'),
  red(1, 'Red', '#ff4d6d'),
  green(2, 'Green', '#2ee59d'),
  yellow(3, 'Yellow', '#ffd166'),
  blue(4, 'Blue', '#4cc9f0'),
  magenta(5, 'Magenta', '#f72585'),
  cyan(6, 'Cyan', '#00f5d4'),
  white(7, 'White', '#f8f9fa');

  const BeamColor(this.mask, this.label, this.hex);

  final int mask;
  final String label;
  final String hex;

  static BeamColor fromMask(int mask) {
    final normalized = mask & 0x7;
    return BeamColor.values.firstWhere(
      (c) => c.mask == normalized,
      orElse: () => BeamColor.none,
    );
  }

  BeamColor mix(BeamColor other) => fromMask(mask | other.mask);

  BeamColor filter(BeamColor filterColor) => fromMask(mask & filterColor.mask);

  bool matches(BeamColor required) => mask == required.mask;

  bool get isLit => mask != 0;
}

/// Cardinal movement direction on the board grid.
enum Direction {
  north(0, -1, 'N'),
  east(1, 0, 'E'),
  south(0, 1, 'S'),
  west(-1, 0, 'W');

  const Direction(this.dx, this.dy, this.code);

  final int dx;
  final int dy;
  final String code;

  Direction get opposite => Direction.values[(index + 2) % 4];

  Direction get clockwise => Direction.values[(index + 1) % 4];

  Direction get counterClockwise => Direction.values[(index + 3) % 4];

  /// Reflects an incoming beam heading [this] direction off a `/` mirror.
  Direction reflectSlash() {
    switch (this) {
      case Direction.north:
        return Direction.east;
      case Direction.east:
        return Direction.north;
      case Direction.south:
        return Direction.west;
      case Direction.west:
        return Direction.south;
    }
  }

  /// Reflects an incoming beam heading [this] direction off a `\` mirror.
  Direction reflectBackslash() {
    switch (this) {
      case Direction.north:
        return Direction.west;
      case Direction.west:
        return Direction.north;
      case Direction.south:
        return Direction.east;
      case Direction.east:
        return Direction.south;
    }
  }
}

/// Immutable integer grid coordinate.
class GridPos {
  const GridPos(this.x, this.y);

  final int x;
  final int y;

  GridPos step(Direction dir) => GridPos(x + dir.dx, y + dir.dy);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x,$y)';
}

/// Supported optical and structural tile types.
enum TileKind {
  empty,
  wall,
  emitter,
  target,
  mirrorSlash, // `/`
  mirrorBackslash, // `\`
  splitter, // passes forward AND splits perpendicular
  filter, // passes only matching RGB channels
  portal, // teleports beam to matching portalId
}

/// A single cell in a Prismfall puzzle board.
class Tile {
  const Tile({
    required this.kind,
    this.color = BeamColor.white,
    this.direction = Direction.east,
    this.locked = true,
    this.portalId,
    this.rotationSteps = 0,
  });

  final TileKind kind;
  final BeamColor color;
  final Direction direction;
  final bool locked;
  final String? portalId;
  final int rotationSteps;

  bool get isRotatable =>
      !locked &&
      (kind == TileKind.mirrorSlash ||
          kind == TileKind.mirrorBackslash ||
          kind == TileKind.splitter ||
          kind == TileKind.emitter);

  Tile copyWith({
    TileKind? kind,
    BeamColor? color,
    Direction? direction,
    bool? locked,
    String? portalId,
    int? rotationSteps,
  }) {
    return Tile(
      kind: kind ?? this.kind,
      color: color ?? this.color,
      direction: direction ?? this.direction,
      locked: locked ?? this.locked,
      portalId: portalId ?? this.portalId,
      rotationSteps: rotationSteps ?? this.rotationSteps,
    );
  }

  /// Rotates the tile 90° clockwise (or toggles `/` <-> `\` for mirrors).
  Tile rotatedClockwise() {
    if (!isRotatable) return this;
    switch (kind) {
      case TileKind.mirrorSlash:
        return copyWith(
          kind: TileKind.mirrorBackslash,
          rotationSteps: rotationSteps + 1,
        );
      case TileKind.mirrorBackslash:
        return copyWith(
          kind: TileKind.mirrorSlash,
          rotationSteps: rotationSteps + 1,
        );
      case TileKind.splitter:
      case TileKind.emitter:
        return copyWith(
          direction: direction.clockwise,
          rotationSteps: rotationSteps + 1,
        );
      default:
        return this;
    }
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        if (color != BeamColor.white) 'color': color.name,
        if (direction != Direction.east) 'direction': direction.code,
        if (!locked) 'locked': false,
        if (portalId != null) 'portalId': portalId,
      };
}

/// A single lit ray segment traversing from [from] to [to].
class RaySegment {
  const RaySegment({
    required this.from,
    required this.to,
    required this.direction,
    required this.color,
  });

  final GridPos from;
  final GridPos to;
  final Direction direction;
  final BeamColor color;
}

/// Status of a single target tile after ray-tracing.
class TargetStatus {
  const TargetStatus({
    required this.pos,
    required this.requiredColor,
    required this.receivedColor,
  });

  final GridPos pos;
  final BeamColor requiredColor;
  final BeamColor receivedColor;

  bool get satisfied => receivedColor.matches(requiredColor);
}

/// Complete immutable output of running the optics ray-tracer on a board.
class SimulationResult {
  const SimulationResult({
    required this.segments,
    required this.targetStatuses,
    required this.visitedStates,
    required this.bounces,
  });

  final List<RaySegment> segments;
  final List<TargetStatus> targetStatuses;
  final int visitedStates;
  final int bounces;

  int get satisfiedCount => targetStatuses.where((t) => t.satisfied).length;

  int get totalTargets => targetStatuses.length;

  bool get isSolved =>
      targetStatuses.isNotEmpty && targetStatuses.every((t) => t.satisfied);
}

/// Immutable definition of a Prismfall level.
class Level {
  const Level({
    required this.id,
    required this.name,
    required this.chapter,
    required this.width,
    required this.height,
    required this.par,
    required this.hint,
    required this.tiles,
  });

  final String id;
  final String name;
  final String chapter;
  final int width;
  final int height;
  final int par;
  final String hint;
  final Map<GridPos, Tile> tiles;

  Tile tileAt(GridPos pos) =>
      tiles[pos] ?? const Tile(kind: TileKind.empty, locked: true);

  bool inBounds(GridPos pos) =>
      pos.x >= 0 && pos.x < width && pos.y >= 0 && pos.y < height;

  List<GridPos> get rotatablePositions => tiles.entries
      .where((e) => e.value.isRotatable)
      .map((e) => e.key)
      .toList(growable: false);
}

/// Records a player move for undo/redo and replay serialization.
class MoveRecord {
  const MoveRecord({required this.pos, required this.step});

  final GridPos pos;
  final int step;

  Map<String, dynamic> toJson() => {'x': pos.x, 'y': pos.y, 'step': step};

  factory MoveRecord.fromJson(Map<String, dynamic> json) => MoveRecord(
        pos: GridPos(json['x'] as int, json['y'] as int),
        step: json['step'] as int,
      );
}
