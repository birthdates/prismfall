# Prismfall

[![CI](https://github.com/birthdates/prismfall/actions/workflows/ci.yml/badge.svg)](https://github.com/birthdates/prismfall/actions/workflows/ci.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Dart](https://img.shields.io/badge/Dart-3.2%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)

**Prismfall** is an interactive 2D optical ray-tracing puzzle-arcade game built with a deterministic **Dart** engine, a bounded backtracking hint solver, an SVG vector preview renderer, a headless CLI, and a polished dark-mode HTML5 Canvas web client.

Route colored light beams through mirrors, beam splitters, RGB chromatic filters, and paired warp portals to align every target prism under par.

## Previews

| Initial State (`06-twin-portals`) | Solved State (`06-twin-portals`) |
| :---: | :---: |
| ![Twin Portals Start](assets/previews/06-twin-portals-start.svg) | ![Twin Portals Solved](assets/previews/06-twin-portals-solved.svg) |

| Initial State (`08-tri-spectrum`) | Solved State (`08-tri-spectrum`) |
| :---: | :---: |
| ![Tri-Spectrum Start](assets/previews/08-tri-spectrum-start.svg) | ![Tri-Spectrum Solved](assets/previews/08-tri-spectrum-solved.svg) |

## Features

- **Deterministic RGB Ray-Optics Engine (`lib/src/optics_engine.dart`)**: Bitmask additive color mixing (`R + G = Yellow`, `R + B = Magenta`, `G + B = Cyan`, `R + G + B = White`), chromatic filtering, mirror reflections (`/` and `\`), beam splitters, paired portal teleportation, and exact `(position, direction, color)` cycle memoization so mirror loops always terminate cleanly.
- **8 Handcrafted Campaign Levels (`lib/src/levels.dart`)**: Escalating chapters spanning *Refraction*, *Chromatics*, *Warps*, and *Mastery*.
- **Game Session & Replay System (`lib/src/game_session.dart`)**: Full undo/redo command stack, par scoring with 1–3 star ratings, reset, and portable JSON replay export.
- **Bounded Backtracking Solver (`lib/src/solver.dart`)**: Automatically verifies every campaign level and powers instant hints.
- **Crisp Vector SVG Renderer (`lib/src/svg_renderer.dart`)**: Generates glowing dark-mode previews straight from any live `SimulationResult`.
- **Interactive Web Client (`web/`)**: Zero-dependency HTML5 Canvas UI with live ray glow, campaign selector, move counter, undo/redo, reset, and one-click hint solving.

## Quick Start

```bash
make setup   # Install Dart dependencies
make run     # Serve the interactive web game at http://localhost:8080
```

### CLI Commands

```bash
dart run bin/prismfall.dart list     # List all campaign levels
dart run bin/prismfall.dart solve    # Verify solvability of every level
dart run bin/prismfall.dart render   # Re-render SVG previews to assets/previews/
```

### Running Checks & Tests

```bash
make check   # Runs dart analyze, dart test, and CLI solver verification
```

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see the [LICENSE](LICENSE) file for details.
