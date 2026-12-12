# BUOK Metro

Create mod train fleet schematics (with 3D previews) and the CC:Tweaked station controller script (`startup.lua`) for BUOK Metro (`enenyenibuok`).

![BUOK Metro Create Train Fleet](renders/fleet_lineup.png)

## Train Schematics

All 5 trains are exported as whole-train Create `.nbt` schematics (including Super Glue boxes and block-entity data) for both **Minecraft 1.18.2 (Create 0.5.0)** and **Minecraft 1.21.1 (Create 6.0)**.

| Train | Size (W×H×L) | Carriages | Blocks | 1.18.2 (Create 0.5) | 1.21.1 (Create 6.0) |
|---|---|---:|---:|---|---|
| `(M1) Spawn – Agaköy [16770]` | `22×5×5` | 3 | 300 | [`m1_spawn_agakoy.nbt`](schematics/1.18.2/m1_spawn_agakoy.nbt) | [`m1_spawn_agakoy.nbt`](schematics/1.21.1/m1_spawn_agakoy.nbt) |
| `(M2) Spawn – Penbeköy [65]` | `13×5×5` | 2 | 207 | [`m2_spawn_penbekoy.nbt`](schematics/1.18.2/m2_spawn_penbekoy.nbt) | [`m2_spawn_penbekoy.nbt`](schematics/1.21.1/m2_spawn_penbekoy.nbt) |
| `(M2) Fabrika – Penbeköy [73]` | `13×4×5` | 1 | 202 | [`m2_fabrika_penbekoy.nbt`](schematics/1.18.2/m2_fabrika_penbekoy.nbt) | [`m2_fabrika_penbekoy.nbt`](schematics/1.21.1/m2_fabrika_penbekoy.nbt) |
| `(AGARAY) Agaköy – Agatepe [65]` | `13×4×5` | 2 | 170 | [`agaray_agakoy_agatepe.nbt`](schematics/1.18.2/agaray_agakoy_agatepe.nbt) | [`agaray_agakoy_agatepe.nbt`](schematics/1.21.1/agaray_agakoy_agatepe.nbt) |
| `bakım aracı [1]` | `3×2×3` | 1 | 16 | [`bakim_araci.nbt`](schematics/1.18.2/bakim_araci.nbt) | [`bakim_araci.nbt`](schematics/1.21.1/bakim_araci.nbt) |

### `(M1) Spawn – Agaköy [16770]`
- **Dimensions:** `22×5×5` • 3 carriages • 300 blocks • 5 Super Glue boxes
- **Downloads:** [1.18.2](schematics/1.18.2/m1_spawn_agakoy.nbt) · [1.21.1](schematics/1.21.1/m1_spawn_agakoy.nbt)

![(M1) Spawn – Agaköy](renders/m1_spawn_agakoy.png)

### `(M2) Spawn – Penbeköy [65]`
- **Dimensions:** `13×5×5` • 2 carriages • 207 blocks • 2 Super Glue boxes
- **Downloads:** [1.18.2](schematics/1.18.2/m2_spawn_penbekoy.nbt) · [1.21.1](schematics/1.21.1/m2_spawn_penbekoy.nbt)

![(M2) Spawn – Penbeköy](renders/m2_spawn_penbekoy.png)

### `(M2) Fabrika – Penbeköy [73]`
- **Dimensions:** `13×4×5` • 1 carriage • 202 blocks • 1 Super Glue box (small + large bogey)
- **Downloads:** [1.18.2](schematics/1.18.2/m2_fabrika_penbekoy.nbt) · [1.21.1](schematics/1.21.1/m2_fabrika_penbekoy.nbt)

![(M2) Fabrika – Penbeköy](renders/m2_fabrika_penbekoy.png)

### `(AGARAY) Agaköy – Agatepe [65]`
- **Dimensions:** `13×4×5` • 2 carriages • 170 blocks • 2 Super Glue boxes (includes `"AGARAY"` display boards)
- **Downloads:** [1.18.2](schematics/1.18.2/agaray_agakoy_agatepe.nbt) · [1.21.1](schematics/1.21.1/agaray_agakoy_agatepe.nbt)

![(AGARAY) Agaköy – Agatepe](renders/agaray_agakoy_agatepe.png)

### `bakım aracı [1]`
- **Dimensions:** `3×2×3` • 1 carriage • 16 blocks • 1 Super Glue box (Create blocks only)
- **Downloads:** [1.18.2](schematics/1.18.2/bakim_araci.nbt) · [1.21.1](schematics/1.21.1/bakim_araci.nbt)

![Bakım Aracı](renders/bakim_araci.png)

## Stations & Infrastructure

| Structure | Size (W×H×L) | Blocks | 1.18.2 | 1.21.1 |
|---|---|---:|---|---|
| West-Facing Metro Station | `25×8×9` | 679 | [`west_facing_station.nbt`](schematics/1.18.2/west_facing_station.nbt) | [`west_facing_station.nbt`](schematics/1.21.1/west_facing_station.nbt) |
| North–South Twin-Platform Station — Demiryolu Fabrikası (`northsouth`) | `21×9×26` | 2,804 | [`northsouth.nbt`](schematics/1.18.2/northsouth.nbt) | [`northsouth.nbt`](schematics/1.21.1/northsouth.nbt) |
| Sanayi Ferry Pier (`vapur`) | `8×8×16` | 413 | [`vapur.nbt`](schematics/1.18.2/vapur.nbt) | [`vapur.nbt`](schematics/1.21.1/vapur.nbt) |
| Spawn – Belediye Elevator (`asansor`) | `7×20×6` | 377 | [`asansor.nbt`](schematics/1.18.2/asansor.nbt) | [`asansor.nbt`](schematics/1.21.1/asansor.nbt) |

### West-Facing Metro Station (`west_facing_station`)
- **Dimensions:** `25×8×9` • 679 blocks • Create tracks, Train Station, Display Links, platform screen doors (`create:framed_glass_door` + `mcwdoors:warped_stem_glass_door`), CC:Tweaked monitors/computer/speaker, CCCBridge target, and Immersive Engineering bundled/redstone connectors
- **Downloads:** [1.18.2](schematics/1.18.2/west_facing_station.nbt) · [1.21.1](schematics/1.21.1/west_facing_station.nbt)

![West-Facing Metro Station](renders/west_facing_station.png)

### North–South Twin-Platform Station — Demiryolu Fabrikası (`northsouth`)
- **Dimensions:** `21×9×26` • 2,804 blocks (incl. surrounding underground rock) • Twin parallel Create tracks, 2 Train Stations, Display Links & `"Demiryolu Fabrikası"` display boards, platform screen doors (`create:framed_glass_door` + `mcwdoors:warped_stem_glass_door`), CC:Tweaked monitors/computers/speakers/cables, CCCBridge targets, and Immersive Engineering bundled/redstone connectors
- **Downloads:** [1.18.2](schematics/1.18.2/northsouth.nbt) · [1.21.1](schematics/1.21.1/northsouth.nbt)

![North–South Twin-Platform Station](renders/northsouth.png)

### Sanayi Ferry Pier (`vapur`)
- **Dimensions:** `8×8×16` • 413 blocks • Wooden ferry pier (`SANAYİ MAH. İSKELESİ`), water basin, Little Logistics tug/barge docks & guide rails, CC:Tweaked computer, and furniture/signage
- **Downloads:** [1.18.2](schematics/1.18.2/vapur.nbt) · [1.21.1](schematics/1.21.1/vapur.nbt)

![Sanayi Ferry Pier](renders/vapur.png)

### Spawn – Belediye Elevator (`asansor`)
- **Dimensions:** `7×20×6` • 343 shaft blocks + 34 cabin blocks (`377` total) • Create rope pulley, sequenced gearshift, creative motor, cogwheels, framed glass doors, diamond leaded glass shaft, yellow-glass elevator cabin, `(M1) SPAWN - BELEDİYE Giriş [1]` sign totem, and CC:Tweaked computer
- **Downloads:** [1.18.2](schematics/1.18.2/asansor.nbt) · [1.21.1](schematics/1.21.1/asansor.nbt)

![Spawn – Belediye Elevator](renders/asansor.png)

## Placement & Assembly

1. Copy the `.nbt` files for your Minecraft version into your instance's `schematics/` folder.
2. Build a straight Create track long enough for the train and place a **Train Station** in Assembly Mode.
3. Align the bottom layer (`Y=0`, the bogey layer) **1 block above the tracks**.
   - In Creative mode, schematic placement places the bogeys directly.
   - If building in Survival with a Schematicannon, place the bogeys manually with Train Casings first since bogey blocks are not standard inventory items.
4. Assemble the train at the Train Station (keep the `[bitmask]` suffix in the train name if using `startup.lua` for platform screen doors).
5. **Stations & infrastructure:** CC:Tweaked computer blocks only preserve `ComputerId` (copy the corresponding Lua script onto each computer as `startup.lua`), and Immersive Engineering redstone connectors preserve their `redstoneChannel` (`0–15`) and `ioMode` (`2` = output) but require re-stringing the Redstone Wire Coils between connectors.

## Required Mods

Besides **Minecraft** and **Create**, the schematics use blocks from:
- **Trains:** **Chipped**, **Macaw's Roofs** (`AGARAY` only), **Macaw's Trapdoors** (`bakim_araci.nbt` uses Create only)
- **West-Facing Station (`west_facing_station`):** **Chipped**, **CC:Tweaked**, **CCCBridge**, **Immersive Engineering**, **Macaw's Doors**, **Macaw's Trapdoors**
- **North–South Station (`northsouth`):** **Chipped**, **CC:Tweaked**, **CCCBridge**, **Immersive Engineering**, **Macaw's Doors**, **Macaw's Trapdoors** (plus **AllTheOres**, **Mekanism**, **Mystical Agriculture**, and remapped filler ores in the surrounding rock)
- **Sanayi Ferry Pier (`vapur`):** **Biomes O' Plenty** (remapped to vanilla cherry signs in 1.21.1), **CC:Tweaked**, **Little Logistics**, **Macaw's Furniture**, **Quark** (remapped to vanilla oak chest in 1.21.1)
- **Spawn – Belediye Elevator (`asansor`):** **Chipped**, **CC:Tweaked**, **Biomes O' Plenty** (remapped to vanilla cherry signs / stripped mangrove wood in 1.21.1), **Forbidden & Arcanus** (remapped to vanilla cherry fence in 1.21.1)

### 1.21.1 Conversion Notes
The files in [`schematics/1.21.1/`](schematics/1.21.1) strip 1.18.2 `ForgeCaps` / legacy `fluid_tank` fields (`LastKnownPos`, empty `TankContent`), drop the 4 stray entities in `vapur.nbt`, bake the 34-block pulley cabin in `asansor.nbt` directly into `blocks` with a pre-glued `create:super_glue` box (Create 6 compatibility), and remap 1.18.2 block IDs (Chipped IDs pixel-matched against jar textures):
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

## CC:Tweaked Scripts

- [`startup.lua`](startup.lua) — Metro stations (`west_facing_station` & `northsouth`, Computer `#45`): mirrors train arrival info from `train_station` / `create_target` across `monitor` peripherals and opens platform screen doors via bundled redstone using the `[bitmask]` parsed from the docked train's name.
- [`scripts/vapur_startup.lua`](scripts/vapur_startup.lua) — Sanayi Ferry Pier (`vapur`, Computer `#11`): 30s stop / 5s start loop on `top` for the tug dock.
- [`scripts/asansor_startup.lua`](scripts/asansor_startup.lua) — Spawn – Belediye Elevator (`asansor`, Computer `#49`): 1s pulse / 10s wait loop on `left` triggering the sequenced gearshift.

## License

Licensed under the GNU General Public License v3.0 — see [`LICENSE`](LICENSE).
