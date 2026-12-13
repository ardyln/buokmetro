# Placing, Mods & Versions

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · **Placing, Mods & Versions** · [CC:Tweaked Scripts](scripts.md)

## Placing a Schematic

1. Copy the `.nbt` files for your Minecraft version into your instance's `schematics/` folder.
2. Build a straight Create track long enough for the train and place a **Train Station** in Assembly Mode.
3. Align the bottom layer (`Y=0`, the bogey layer) **1 block above the tracks**.
   - In Creative mode, schematic placement places the bogeys directly.
   - If building in Survival with a Schematicannon, place the bogeys manually with Train Casings first since bogey blocks are not standard inventory items.
4. Assemble the train at the Train Station (keep the `[bitmask]` suffix in the train name if using `startup.lua` for platform screen doors).
5. **Stations & infrastructure:** CC:Tweaked computer blocks only preserve `ComputerId` (copy the corresponding Lua script onto each computer as `startup.lua`), and Immersive Engineering redstone connectors preserve their `redstoneChannel` (`0–15`) and `ioMode` (`2` = output) but require re-stringing the Redstone Wire Coils between connectors.

## Required Mods

Besides **Minecraft** and **Create**, the schematics use blocks from:
- **Sample Track Sections (`track_straight`, `track_crossover`, `track_wye`, `track_4way`, `track_slope`):** **Minecraft + Create only** (no extra mods required)
- **Trains:** **Chipped**, **Macaw's Roofs** (`AGARAY` only), **Macaw's Trapdoors** (`bakim_araci.nbt` uses Create only)
- **West-Facing Station (`west_facing_station`):** **Chipped**, **CC:Tweaked**, **CCCBridge**, **Immersive Engineering**, **Macaw's Doors**, **Macaw's Trapdoors**
- **North–South Station (`northsouth`):** **Chipped**, **CC:Tweaked**, **CCCBridge**, **Immersive Engineering**, **Macaw's Doors**, **Macaw's Trapdoors** (plus **AllTheOres**, **Mekanism**, **Mystical Agriculture**, and remapped filler ores in the surrounding rock)
- **Sanayi Ferry Pier (`vapur`):** **Biomes O' Plenty** (remapped to vanilla cherry signs in 1.21.1), **CC:Tweaked**, **Little Logistics**, **Macaw's Furniture**, **Quark** (remapped to vanilla oak chest in 1.21.1)
- **Spawn – Belediye Elevator (`asansor`):** **Chipped**, **CC:Tweaked**, **Biomes O' Plenty** (remapped to vanilla cherry signs / stripped mangrove wood in 1.21.1), **Forbidden & Arcanus** (remapped to vanilla cherry fence in 1.21.1)

## 1.21.1 Conversion Notes
The files in [`schematics/1.21.1/`](../schematics/1.21.1) strip 1.18.2 `ForgeCaps` / legacy `fluid_tank` fields (`LastKnownPos`, empty `TankContent`), drop the 4 stray entities in `vapur.nbt`, bake the 34-block pulley cabin in `asansor.nbt` directly into `blocks` with a pre-glued `create:super_glue` box (Create 6 compatibility), and remap 1.18.2 block IDs (Chipped IDs pixel-matched against jar textures):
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
- `thermal:nickel_ore` → `alltheores:nickel_ore` (`northsouth.nbt` underground filler)
- `elementalcraft:inert_crystal_ore` → `minecraft:stone` (`northsouth.nbt` underground filler)

`computercraft:*`, `cccbridge:target_block`, and `littlelogistics:*` block IDs are preserved in the 1.21.1 schematics for packs that include them (packs without those mods, such as `ATM10AERO`, will skip those blocks on placement).

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · **Placing, Mods & Versions** · [CC:Tweaked Scripts](scripts.md)
