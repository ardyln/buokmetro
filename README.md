# BUOK Metro

Schematics, pictures and scripts from BUOK Metro, the train network on the `enenyenibuok` Minecraft world (Create mod). The trains and stations are here as schematics, with a transit map and the CC:Tweaked script that runs the station screens and platform doors.

![BUOK Metro: transit map, stations, junctions, trains, ferry pier and elevator](renders/hero.png)

## Pages

| Page | What's in it |
|---|---|
| [Transit Map](docs/map.md) | The rail, ferry and road map |
| [Signalling & Junctions](docs/signalling.md) | How the signals work, junction design, sample track pieces |
| [Trains](docs/trains.md) | The 5 trains as schematics, with pictures |
| [Stations & Infrastructure](docs/stations.md) | Metro stations, the ferry pier and the elevator |
| [Placing, Mods & Versions](docs/building.md) | How to place the schematics, which mods they need, 1.21.1 notes |
| [CC:Tweaked Scripts](docs/scripts.md) | Station controller (`startup.lua`), ferry and elevator scripts, a turtle that builds Block Generators, a tracker for building the factory, the factory's control screen |
| [Building a Factory Module](docs/modules.md) | How to add a machine to the factory: the rules for a module, a checklist, and every problem so far with its fix |
| [Factory Ontogenesis & Handover](docs/ontogenesis.md) | Independent installation, slime-chunk selection, Part 2–8 print order, and verification checklist for building the factory from scratch |
| [Wagon curve calculator](https://ardyln.github.io/buokmetro/calculator/) | Interactive: does a train fit a curved tunnel without pushing passengers out? Source: [`calculator/`](calculator) |
| [Metro dependency tree](https://ardyln.github.io/buokmetro/tree/) | Interactive: everything a metro needs, from farms to trains, with recipes. Tick off what's finished, see what to do next, which of the five farm templates to print, and calculate how much you need for a set rate. Source: [`tree/`](tree) |
| [Factory floor plan](https://ardyln.github.io/buokmetro/floors/) | Interactive: a sample layout for the whole factory, 4 floors on 4 × 4 chunks, built from bricks: every machine comes with its own floor, walls, windows and lamps, and clicks onto the one beside it. Zoom in to see every block, level by level, with one or two machines in each plot. Tap a plot to see what it makes, what it needs and where that is. Ticks are shared with the dependency tree. Source: [`floors/`](floors) |

## Downloads

- **Schematics:** [`schematics/1.18.2/`](schematics/1.18.2) (Create 0.5) · [`schematics/1.21.1/`](schematics/1.21.1) (Create 6.0) · [`schematics/1.21.1/factory/`](schematics/1.21.1/factory) (241 factory schematics + `stages.tsv` + `patterns.md`). How to place them: [Placing, Mods & Versions](docs/building.md) · [Factory Ontogenesis](docs/ontogenesis.md).
- **Map:** [PNG](renders/metro_map.png) · [SVG](renders/metro_map.svg)
- **Scripts:** [`startup.lua`](startup.lua) (stations) · [`scripts/`](scripts) (ferry, elevator, Block Generator turtle, factory control)

## License

GNU General Public License v3.0, see [`LICENSE`](LICENSE). The item pictures in [`tree/items.png`](tree/items.png) come from Minecraft and the mods, and belong to Mojang and the mod authors.
