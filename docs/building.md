# Placing, Mods & Versions

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · **Placing, Mods & Versions** · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · [Ontogenesis & Handover](ontogenesis.md)

## Placing a Schematic

1. Copy the `.nbt` files for your Minecraft version into your instance's `schematics/` folder.
2. Build a straight Create track, long enough for the train, and put a **Train Station** on it in Assembly Mode.
3. Place the schematic with its bottom layer (`Y=0`, the bogeys) **1 block above the track**.
   - In Creative, the bogeys are placed with the rest.
   - In Survival with a Schematicannon, place the bogeys yourself first with Train Casings: bogeys aren't items the cannon can use.
4. Assemble the train at the Train Station. If your stations run `startup.lua`, keep the number in brackets at the end of the train's name: it tells the station which doors to open.
5. **Stations and other buildings:** CC:Tweaked computers keep only their `ComputerId`, so copy the right Lua script onto each one as `startup.lua`. Immersive Engineering redstone connectors keep their channel (`redstoneChannel`, `0–15`) and mode (`ioMode`, `2` = output), but you have to string the Redstone Wire Coils between them again. Train Stations come back named `Track Station`, because Create keeps station names in the world, not in the block: give them their names again (for example `Sanayi Mahallesi [B]`), so the train schedules and the station screens find them.

## Required Mods

Everything needs Minecraft and Create. Some schematics use blocks from other mods too:

| Schematic | Other mods |
|---|---|
| Sample track pieces (`track_straight`, `track_crossover`, `track_wye`, `track_4way`, `track_slope`) | none |
| Trains | Chipped, Macaw's Trapdoors, Macaw's Roofs (`AGARAY` only). `bakim_araci.nbt` needs none. |
| West-facing station (`west_facing_station`) | Chipped, CC:Tweaked, CCCBridge, Immersive Engineering, Macaw's Doors, Macaw's Trapdoors |
| North–south station (`northsouth`) | The same as the west-facing station. |
| Sanayi Mahallesi station (`sanayi`) | The same as the west-facing station. |
| Sanayi ferry pier (`vapur`) | Biomes O' Plenty\*, CC:Tweaked, Little Logistics, Macaw's Furniture, Quark\* |
| Spawn – Belediye elevator (`asansor`) | Chipped, CC:Tweaked, Biomes O' Plenty\*, Forbidden & Arcanus\* |
| Factory (Parts 2–8, [`schematics/1.21.1/factory/`](../schematics/1.21.1/factory)) | Create Crafts & Additions, Refined Storage 2, CC:Tweaked, Advanced Peripherals, Mystical Agriculture (+ Cucumber), CobbleGen Galore, Immersive Engineering ([full setup guide](ontogenesis.md)) |

\* Only in 1.18.2. The 1.21.1 files use vanilla blocks instead (cherry signs, stripped mangrove wood, cherry fence, plain chest).

## 1.21.1 Conversion Notes

The files in [`schematics/1.21.1/`](../schematics/1.21.1) differ from the 1.18.2 ones in these ways:

- Old 1.18.2 data is removed: `ForgeCaps`, and the `fluid_tank` fields `LastKnownPos` and empty `TankContent`.
- `vapur.nbt` loses 4 stray entities.
- In `asansor.nbt` the 34-block pulley cabin is saved as normal blocks inside a Super Glue box, so Create 6 can place it.
- Block IDs that changed are renamed. The new Chipped names were found by comparing the textures in the mod jars.

- `chipped:birch_trapdoor_9` → `chipped:solid_birch_trapdoor`
- `chipped:light_gray_carpet_20` → `chipped:woved_light_gray_carpet`
- `chipped:sea_lantern_7` → `chipped:smooth_sea_lantern`
- `chipped:white_carpet_20` → `chipped:woved_white_carpet`
- `chipped:white_wool_20` → `chipped:woved_white_wool`
- `chipped:redstone_lamp_6` → `chipped:reinforced_white_redstone_lamp`
- `chipped:redstone_lamp_15` → `chipped:reinforced_redstone_lamp`
- `chipped:glass_7` → `chipped:small_diamond_leaded_glass`
- `chipped:glass_pane_7` → `chipped:small_diamond_leaded_glass_pane`
- `chipped:sea_lantern_5` → `chipped:ornate_sea_lantern`
- `chipped:yellow_stained_glass_7` → `chipped:square_yellow_stained_glass`
- `chipped:yellow_stained_glass_pane_7` → `chipped:square_yellow_stained_glass_pane`
- `biomesoplenty:cherry_wall_sign` → `minecraft:cherry_wall_sign` (`biomesoplenty:sign` → `minecraft:sign`)
- `biomesoplenty:stripped_redwood_wood` → `minecraft:stripped_mangrove_wood`
- `forbidden_arcanus:cherrywood_fence` → `minecraft:cherry_fence`
- `quark:oak_chest` → `minecraft:chest` (`quark:variant_chest` → `minecraft:chest`)

`computercraft:*`, `cccbridge:target_block` and `littlelogistics:*` blocks are kept as they are, for packs that have those mods. Packs without them, such as `ATM10AERO`, skip those blocks when placing.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · **Placing, Mods & Versions** · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · [Ontogenesis & Handover](ontogenesis.md)
