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

## Placement & Assembly

1. Copy the `.nbt` files for your Minecraft version into your instance's `schematics/` folder.
2. Build a straight Create track long enough for the train and place a **Train Station** in Assembly Mode.
3. Align the bottom layer (`Y=0`, the bogey layer) **1 block above the tracks**.
   - In Creative mode, schematic placement places the bogeys directly.
   - If building in Survival with a Schematicannon, place the bogeys manually with Train Casings first since bogey blocks are not standard inventory items.
4. Assemble the train at the Train Station (keep the `[bitmask]` suffix in the train name if using `startup.lua` for platform screen doors).

## Required Mods

Besides **Minecraft** and **Create**, the passenger trains use blocks from:
- **Chipped**
- **Macaw's Roofs** (`AGARAY` only)
- **Macaw's Trapdoors**

(`bakim_araci.nbt` uses only Create blocks.)

### 1.21.1 Conversion Notes
Chipped replaced its numeric 1.18.2 block IDs in 1.21.1, so the files in [`schematics/1.21.1/`](schematics/1.21.1) remap the 5 Chipped blocks (matched by texture) and strip 1.18.2 `ForgeCaps` / legacy `fluid_tank` fields (`LastKnownPos`, empty `TankContent`):
- `chipped:birch_trapdoor_9` → `chipped:solid_birch_trapdoor`
- `chipped:light_gray_carpet_20` → `chipped:woved_light_gray_carpet`
- `chipped:sea_lantern_7` → `chipped:smooth_sea_lantern`
- `chipped:white_carpet_20` → `chipped:woved_white_carpet`
- `chipped:white_wool_20` → `chipped:woved_white_wool`

## Station Script (`startup.lua`)

ComputerCraft / CC:Tweaked script for BUOK Metro stations (`train_station`, `create_target`, and `monitor` peripherals) that mirrors train arrival info across station monitors and opens platform screen doors via bundled redstone using the `[bitmask]` parsed from the docked train's name.

## License

Licensed under the GNU General Public License v3.0 — see [`LICENSE`](LICENSE).
