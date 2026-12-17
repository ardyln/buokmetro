# Trains

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · **Trains** · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md)

![BUOK Metro trains](../renders/fleet_lineup.png)

Each file is the whole train as one Create `.nbt` schematic, with its Super Glue and block data. There is a copy for Minecraft 1.18.2 (Create 0.5) and one for 1.21.1 (Create 6.0).

The number in brackets in a train's name tells the stations which platform doors to open; see [CC:Tweaked Scripts](scripts.md#door-codes).

To check whether a train fits a curve, try it in the [wagon curve calculator](https://ardyln.github.io/buokmetro/calculator/). The BUOK 2023 trains are built in, from these schematics.

| Train | Cars (front to back) | Bogeys | Width |
|---|---|---|---:|
| M1 | 7 + 8 + 7 blocks | end cars one each, in the middle; middle car two, 3 apart | 5 |
| M2 Spawn – Penbeköy, AGARAY | 6 + 6 blocks, 1 block apart | one per car, towards the gap | 5 |
| M2 Fabrika – Penbeköy | 13 blocks | two, 3 blocks in from each end | 5 |

The width counts the trapdoor panels on the sides. On the junction curves (radius 7.5), M1, M2 and AGARAY keep their passengers safe; the Fabrika train's single long car pushes standing passengers out.

| Train | Size (W×H×L) | Carriages | Blocks | 1.18.2 (Create 0.5) | 1.21.1 (Create 6.0) |
|---|---|---:|---:|---|---|
| `(M1) Spawn – Agaköy [16770]` | `22×5×5` | 3 | 300 | [`m1_spawn_agakoy.nbt`](../schematics/1.18.2/m1_spawn_agakoy.nbt) | [`m1_spawn_agakoy.nbt`](../schematics/1.21.1/m1_spawn_agakoy.nbt) |
| `(M2) Spawn – Penbeköy [65]` | `13×5×5` | 2 | 207 | [`m2_spawn_penbekoy.nbt`](../schematics/1.18.2/m2_spawn_penbekoy.nbt) | [`m2_spawn_penbekoy.nbt`](../schematics/1.21.1/m2_spawn_penbekoy.nbt) |
| `(M2) Fabrika – Penbeköy [73]` | `13×4×5` | 1 | 202 | [`m2_fabrika_penbekoy.nbt`](../schematics/1.18.2/m2_fabrika_penbekoy.nbt) | [`m2_fabrika_penbekoy.nbt`](../schematics/1.21.1/m2_fabrika_penbekoy.nbt) |
| `(AGARAY) Agaköy – Agatepe [65]` | `13×4×5` | 2 | 170 | [`agaray_agakoy_agatepe.nbt`](../schematics/1.18.2/agaray_agakoy_agatepe.nbt) | [`agaray_agakoy_agatepe.nbt`](../schematics/1.21.1/agaray_agakoy_agatepe.nbt) |
| `bakım aracı [1]` | `3×2×3` | 1 | 16 | [`bakim_araci.nbt`](../schematics/1.18.2/bakim_araci.nbt) | [`bakim_araci.nbt`](../schematics/1.21.1/bakim_araci.nbt) |

## `(M1) Spawn – Agaköy [16770]`

5 Super Glue boxes.

![(M1) Spawn – Agaköy](../renders/m1_spawn_agakoy.png)

## `(M2) Spawn – Penbeköy [65]`

2 Super Glue boxes.

![(M2) Spawn – Penbeköy](../renders/m2_spawn_penbekoy.png)

## `(M2) Fabrika – Penbeköy [73]`

1 Super Glue box. It runs on one small and one large bogey.

![(M2) Fabrika – Penbeköy](../renders/m2_fabrika_penbekoy.png)

## `(AGARAY) Agaköy – Agatepe [65]`

2 Super Glue boxes. It has `AGARAY` display boards.

![(AGARAY) Agaköy – Agatepe](../renders/agaray_agakoy_agatepe.png)

## `bakım aracı [1]`

The maintenance cart. 1 Super Glue box, Create blocks only.

![Bakım Aracı](../renders/bakim_araci.png)

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · **Trains** · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md)
