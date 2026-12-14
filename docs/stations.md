# Stations & Infrastructure

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · **Stations & Infrastructure** · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md)

| Structure | Size (W×H×L) | Blocks | 1.18.2 | 1.21.1 |
|---|---|---:|---|---|
| West-facing metro station | `25×8×9` | 679 | [`west_facing_station.nbt`](../schematics/1.18.2/west_facing_station.nbt) | [`west_facing_station.nbt`](../schematics/1.21.1/west_facing_station.nbt) |
| North–south station, Demiryolu Fabrikası | `21×9×26` | 2,804 | [`northsouth.nbt`](../schematics/1.18.2/northsouth.nbt) | [`northsouth.nbt`](../schematics/1.21.1/northsouth.nbt) |
| Sanayi Mahallesi station | `51×18×30` | 2,488 | [`sanayi.nbt`](../schematics/1.18.2/sanayi.nbt) | [`sanayi.nbt`](../schematics/1.21.1/sanayi.nbt) |
| Sanayi ferry pier | `8×8×16` | 413 | [`vapur.nbt`](../schematics/1.18.2/vapur.nbt) | [`vapur.nbt`](../schematics/1.21.1/vapur.nbt) |
| Spawn – Belediye elevator | `7×20×6` | 377 | [`asansor.nbt`](../schematics/1.18.2/asansor.nbt) | [`asansor.nbt`](../schematics/1.21.1/asansor.nbt) |

## West-facing metro station (`west_facing_station`)

One platform. It has:

- a Create track, a Train Station and Display Links;
- platform doors: Create sliding glass doors (`create:framed_glass_door`) and Macaw's hinged glass doors (`mcwdoors:warped_stem_glass_door`);
- CC:Tweaked monitors, a computer and a speaker, and a CCCBridge target;
- Immersive Engineering bundled and redstone connectors that wire the doors to the computer.

![West-facing metro station](../renders/west_facing_station.png)

## North–south station, Demiryolu Fabrikası (`northsouth`)

Two platforms on parallel tracks, each set up like the west-facing station: 2 Train Stations, Display Links, `"Demiryolu Fabrikası"` display boards, platform doors, CC:Tweaked monitors, computers, speakers and cables, CCCBridge targets and Immersive Engineering connectors. The 2,804 blocks include the rock around the station.

![North–south station](../renders/northsouth.png)

## Sanayi Mahallesi station (`sanayi`)

An island platform between two tracks: `Sanayi Mahallesi [B]` on one side and `Sanayi Mahallesi [D]` on the other. The tracks split around the platform and join again at both ends, with signals at both ends. Each side is set up like the west-facing station: a Train Station, Display Links, platform doors, CC:Tweaked monitors, a computer and a speaker, a CCCBridge target and Immersive Engineering connectors. Stairs lead from the platform to an upper hall, and from there up to the exit.

Door wiring: on each side, 16 Immersive Engineering redstone connectors (channels `0–15`, output) are wired to the bundled connector under that side's computer, which `startup.lua` drives through `bottom`. Channel `0` is at the west end on the `[B]` side and at the east end on the `[D]` side. The wires are not in the file, so string them again after placing (see [Placing a Schematic](building.md#placing-a-schematic)).

The file holds only the station's own blocks. The rock around it, the farm above it and leftover sponges are left out, and so are the track pieces that lead away to the rest of the line: two curves at the east end and a straight rail with its signal at the west end. At both ends only the track, the signals and the floor are kept, without the tunnel walls and ceiling. The curves were laid on rock, so a deepslate brick bed has been added under them. The air inside the station is saved, so placing it clears the hall.

![Sanayi Mahallesi station](../renders/sanayi.png)

## Sanayi ferry pier (`vapur`)

A wooden pier with the sign `SANAYİ MAH. İSKELESİ`, a water basin, Little Logistics tug and barge docks with guide rails, a CC:Tweaked computer, furniture and signs.

![Sanayi ferry pier](../renders/vapur.png)

## Spawn – Belediye elevator (`asansor`)

343 blocks of shaft and a 34-block cabin (377 in all). A Create rope pulley lifts the cabin, driven by a creative motor through a sequenced gearshift and cogwheels. It also has framed glass doors, a diamond leaded glass shaft, a yellow glass cabin, a `(M1) SPAWN - BELEDİYE Giriş [1]` sign post and a CC:Tweaked computer.

![Spawn – Belediye elevator](../renders/asansor.png)

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · **Stations & Infrastructure** · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md)
