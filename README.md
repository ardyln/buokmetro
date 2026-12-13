# BUOK Metro

Create mod train & station schematics (with 3D previews), schematic transit map, and CC:Tweaked station controller script (`startup.lua`) for BUOK Metro (`enenyenibuok`).

![BUOK Metro Create Train Fleet](renders/fleet_lineup.png)

## Contents

- [Transit Map](#transit-map)
- [Train Schematics](#train-schematics)
  - [`(M1) Spawn – Agaköy [16770]`](#m1-spawn--agaköy-16770)
  - [`(M2) Spawn – Penbeköy [65]`](#m2-spawn--penbeköy-65)
  - [`(M2) Fabrika – Penbeköy [73]`](#m2-fabrika--penbeköy-73)
  - [`(AGARAY) Agaköy – Agatepe [65]`](#agaray-agaköy--agatepe-65)
  - [`bakım aracı [1]`](#bakım-aracı-1)
- [Stations & Infrastructure](#stations--infrastructure)
  - [West-Facing Metro Station (`west_facing_station`)](#west-facing-metro-station-west_facing_station)
  - [North–South Twin-Platform Station — Demiryolu Fabrikası (`northsouth`)](#northsouth-twin-platform-station--demiryolu-fabrikası-northsouth)
  - [Sanayi Ferry Pier (`vapur`)](#sanayi-ferry-pier-vapur)
  - [Spawn – Belediye Elevator (`asansor`)](#spawn--belediye-elevator-asansor)
- [Placement & Assembly](#placement--assembly)
- [Required Mods](#required-mods)
  - [1.21.1 Conversion Notes](#1211-conversion-notes)
- [CC:Tweaked Scripts](#cctweaked-scripts)
  - [Station Controller (`startup.lua`, `v0.0.8`)](#station-controller-startuplua-v008)
    - [Hardware & Peripherals (`wrap()`, `terminal()`)](#hardware--peripherals-wrap-terminal)
    - [Platform Screen Door `[bitmask]` Protocol (`door()`)](#platform-screen-door-bitmask-protocol-door)
    - [Main Loop & Monitor Display (`loop()`)](#main-loop--monitor-display-loop)
    - [Hourly Auto-Updater (`updater()`)](#hourly-auto-updater-updater)
    - [Notes](#notes)
  - [Ferry & Elevator Scripts](#ferry--elevator-scripts)
- [License](#license)

## Transit Map

Octilinear transit map of the BUOK Metro rail lines (`M1`, `M2`, `EXP`, `AGARAY`, `BAKIM`), Spawn Hatları ferries (`V1`–`V3` and the 200m canal tunnel), unserved tracks / Depo yard, and surface road network.

- **Formats:** [High-res PNG](renders/metro_map.png) · [Vector SVG](renders/metro_map.svg)

![BUOK Metro & Spawn Hatları Transit Map](renders/metro_map.png)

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

### Station Controller ([`startup.lua`](startup.lua), `v0.0.8`)

Runs on Computer `#45` in both [`west_facing_station.nbt`](schematics/1.18.2/west_facing_station.nbt) (1 platform) and [`northsouth.nbt`](schematics/1.18.2/northsouth.nbt) (2 platforms, each with its own Computer `#45`). It mirrors Create train schedule/status information to overhead platform monitors and controls 16 platform screen doors and indicator lamps over Immersive Engineering bundled redstone.

#### Hardware & Peripherals (`wrap()`, `terminal()`)

- **`train_station`** — `create:track_station` peripheral (via CCCBridge); supplies `getPresentTrain()`, `getTrainName()`, and `getStationName()`.
- **`create_target`** — `cccbridge:target_block` fed by two Create `display_link`s mounted on the Train Station:
  - Line 1 (`TargetLine: 0`, `target.getLine(1)`): `create:track_station_source_station_summary` (upcoming train arrival summary).
  - Line 2 (`TargetLine: 1`, `target.getLine(2)`): `create:track_station_source_train_status` (docked train status).
  - `target.setWidth(144)` is called each tick so long schedule rows are not truncated.
- **`monitor` (`multiTerm` proxy)** — discovers all wired `monitor` peripherals on the overhead CC:Tweaked cable bus. Each platform beam places five `2×1` `computercraft:monitor_advanced` screens (wired via `modem=down_off_peripheral`) separated by six single-block `computercraft:monitor_normal` spacer blocks so CC:Tweaked keeps them as 5 distinct color displays instead of merging them into one wide strip. `terminal()` builds a dynamic proxy table (`multiTerm`) that forwards every `term` method call to all attached monitors simultaneously at `textScale = 0.5`.
- **`bottom` bundled redstone** — outputs directly into an `immersiveengineering:connector_bundled` beneath the computer, wired via Redstone Wire Coils to 16 `immersiveengineering:connector_redstone` outputs (`ioMode = 2`, channels `0–15`) under the platform screen door wall.
- *(Both station schematics also wire a `computercraft:speaker` onto the cable bus, unused in `v0.0.8`.)*

#### Platform Screen Door `[bitmask]` Protocol (`door()`)

Instead of keeping per-station lookup tables, every train carries its own door alignment as a decimal `[bitmask]` suffix in its Create train name. When a train arrives, `door()` parses it with:

```lua
tonumber(string.match(station.getTrainName(), "%[(%d+)%]"))
```

and passes the result directly to `rs.setBundledOutput("bottom", mask)`.

Each bit `2^ch` (`ch = 0..15`, CC bundled colors `white` = `1` through `black` = `32768`) maps 1:1 to Immersive Engineering redstone channel `ch`, powering the Chipped indicator lamp (`y = 3`) and platform screen door (`y = 4..5`) above that connector. Across channels `0–15`, the 16-block platform wall follows a repeating `W, S, S` rhythm:

- **Channels `0, 3, 6, 9, 12, 15`** (`1, 8, 64, 512, 4096, 32768`): single hinged `mcwdoors:warped_stem_glass_door` + `chipped:redstone_lamp_15` (`chipped:reinforced_redstone_lamp` in 1.21.1).
- **Channels `1–2, 4–5, 7–8, 10–11, 13–14`** (`2/4, 16/32, 128/256, 1024/2048, 8192/16384`): five `right`/`left` pairs of sliding `create:framed_glass_door`s + `chipped:redstone_lamp_6` (`chipped:reinforced_white_redstone_lamp` in 1.21.1).

| Train / Mode | Bitmask | Binary (`ch 15 → 0`) | Active Channels | Doors Opened |
|---|---:|---|---|---|
| `(M1) Spawn – Agaköy [16770]` | `16770` | `0100 0001 1000 0010` | `1, 7, 8, 14` | 4 sliding door leaves across bays 1, 3, and 5 (3-carriage M1) |
| `(M2) Spawn – Penbeköy [65]` / `(AGARAY) Agaköy – Agatepe [65]` | `65` | `0000 0000 0100 0001` | `0, 6` | 2 hinged warped doors (2-carriage M2 / AGARAY) |
| `(M2) Fabrika – Penbeköy [73]` | `73` | `0000 0000 0100 1001` | `0, 3, 6` | 3 hinged warped doors (1-carriage M2 Fabrika) |
| `bakım aracı [1]` | `1` | `0000 0000 0000 0001` | `0` | 1 hinged warped door (maintenance cart) |
| **Failsafe fallback** (no valid `[bitmask]`) | `28086` | `0110 1101 1011 0110` | `1, 2, 4, 5, 7, 8, 10, 11, 13, 14` | All 10 sliding door leaves |

To configure a new train, sum `2^ch` for every channel `ch` (`0–15`) you want opened at stations and include `[<sum>]` in the train's name.

#### Main Loop & Monitor Display (`loop()`)

Runs on a 1-second tick (`os.sleep(1)`), redirecting output to `multiTerm` and redrawing:
- **Row 1:** `<stationName> - <os.time()>`
- **Row 3:** `target.getLine(1)` (train arrival summary)
- **Row 8:** `target.getLine(2)` (docked train status)

Door output and monitor background color reflect the docking state:
- **Idle (`getPresentTrain() == false`):** `rs.setBundledOutput("bottom", 0)` closes all doors and turns off indicator lamps; monitor background is **black**.
- **Docked with valid `[bitmask]` (`pcall(door)` succeeds):** outputs the parsed bitmask and sets the monitor background to **green**.
- **Docked without a valid `[bitmask]` (`pcall(door)` errors):** sets the monitor background to **red**, prints `"HATA: Kapi pozisyonu tespit edilemiyor. Tüm sürgülü kapilar açlacak"` on row 7, and outputs the failsafe bitmask `28086`.

#### Hourly Auto-Updater (`updater()`)

Called at the end of every loop iteration; when `os.clock() > 3600` (1 hour uptime), it prints `"Metro Yazilimi Guncelleniyor"`, removes `startup`, downloads the latest script with `wget` from the GitHub Gist (`.../raw/startup?<os.clock()>=<os.time()>` to bust caches), waits 10 seconds, and calls `os.reboot()`.

#### Notes

- `updater()` writes to `startup` (without `.lua`), while this repo stores the file as [`startup.lua`](startup.lua). Keep the filename consistent on the in-game computer (or comment out `updater()` if running offline/self-hosted).
- `if pcall(door) then door() ...` calls `door()` once inside `pcall` and once immediately after on success (harmless because `rs.setBundledOutput` is idempotent).

### Ferry & Elevator Scripts

- [`scripts/vapur_startup.lua`](scripts/vapur_startup.lua) — Sanayi Ferry Pier (`vapur`, Computer `#11`): 30s stop / 5s start loop on `top` for the tug dock.
- [`scripts/asansor_startup.lua`](scripts/asansor_startup.lua) — Spawn – Belediye Elevator (`asansor`, Computer `#49`): 1s pulse / 10s wait loop on `left` triggering the sequenced gearshift.

## License

Licensed under the GNU General Public License v3.0 — see [`LICENSE`](LICENSE).
