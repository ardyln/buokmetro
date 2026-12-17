# Factory Ontogenesis & Handover Guide

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**

A complete setup and step-by-step testing guide to build the 64 × 64 self-growing factory independently from scratch (**Parts 2 → 8**) on a fresh slime-chunk world with monster spawning turned on.

---

## 1. Repository Install & Modpack Setup

### Versions & Mods

- **Minecraft:** `1.21.1`
- **Modloader:** NeoForge `21.1.250` (tested; `21.1.164+` satisfies all mod requirements)

Install these 9 required mods on **both client and server** (not committed as binaries in this repository — download the matching 1.21.1 NeoForge jars from Modrinth/CurseForge):

| Mod | Tested filename / version | Purpose |
|---|---|---|
| Create | `create-1.21.1-6.0.10.jar` | Schematics, Schematicannon, kinetics, machines, item vaults |
| Create Crafts & Additions | `createaddition-1.7.2.jar` | Rolling Mill, Electrum, Alternators (`FE/t` for RS2) |
| Refined Storage | `refinedstorage-neoforge-2.0.9.jar` | Storage drives, cables, importers, exporters, detectors, autocrafters |
| CC:Tweaked | `cc-tweaked-1.21.1-forge-1.120.2.jar` | Wired modems, cables, redstone relays, 8×6 monitor, `factory.lua` |
| Advanced Peripherals | `AdvancedPeripherals-1.21.1-0.7.62b.jar` | `rs_bridge` for live RS2 stock, Storage Doctor, Overflow Valve, Pattern Verifier |
| Mystical Agriculture | `MysticalAgriculture-1.21.1-8.0.29.jar` | Essence crops, Growth Accelerators, Supremium Farmland |
| Cucumber Library | `Cucumber-1.21.1-8.0.16.jar` | Required dependency for Mystical Agriculture |
| CobbleGen Galore | `cobblegengalore-1.21.1-0.2.9.jar` | Stone / ore / block generators (`Stone` through `Diamond`) |
| Immersive Engineering | `ImmersiveEngineering-1.21.1-12.4.2-194.jar` | Aluminum ingots/plates/wire and station redstone connectors/coils |

Optional client-side QoL mods tested alongside the pack: `jei-1.21.1-neoforge-19.64.0.455.jar`, `Jade-1.21.1-NeoForge-15.10.6.jar`, `sodium-neoforge-0.8.13+mc1.21.1.jar`, `ferritecore-7.0.3-neoforge.jar`.

### Getting the Repository & Schematics

1. Clone this branch locally:
   ```bash
   git clone -b factory https://github.com/ardyln/buokmetro.git
   cd buokmetro
   ```
2. Copy all **119** `.nbt` schematics from [`schematics/1.21.1/factory/`](../schematics/1.21.1/factory) into your Schematicannon schematics folder:
   - **Singleplayer:** `<instance>/schematics/`
   - **Multiplayer server:** `<server>/schematics/uploaded/<your-player-name>/` (or place via a client upload)
3. *(Optional)* View the interactive **Floor Plan** and **Dependency Tree** locally in your browser:
   ```bash
   python3 -m http.server 8000
   ```
   Open `http://localhost:8000/floors/` (tap any plot for blocks, levels, and notes) and `http://localhost:8000/tree/`.

---

## 2. World Rules & Picking a Slime Chunk

### Difficulty, Daylight & Chunk Loading

Set these before starting Part 5 so natural slimes and hostile-mob safety can both be tested honestly:

```mcfunction
/difficulty normal
/gamerule doMobSpawning true
/gamerule doDaylightCycle true
```

- **Keep chunks loaded:** Force-load the entire 4 × 4 chunk footprint of the factory (`OX..OX+63`, `OZ..OZ+63`) so crop growth accelerators and generators keep running:
  ```mcfunction
  /forceload add <OX> <OZ> <OX+63> <OZ+63>
  ```
- **Chunk alignment & elevation:** Choose a chunk-aligned origin `(OX, OZ)` where `OX % 16 == 0` and `OZ % 16 == 0`, and a Floor 1 base elevation `Y0` such that Floor 3 (`Y0 + 20`) sits strictly below `Y = 40` (vanilla slime-chunk height limit; on a default superflat world `Y0 = -60`, so Floor 3 is `Y = -40`).

### Slime-Chunk Placement Check

On Floor 3, `f3_slime_ball.nbt` spans local offsets `dx = 46..62`, `dz = 0..15`, and puts its 109 lit cobblestone spawning pads at `dx = 47..62`, `dz = 2..10`:

- **106 / 109** pads sit in chunk `(OX/16 + 3, OZ/16)`.
- **3 / 109** edge pads sit in chunk `(OX/16 + 2, OZ/16)`.

Run this small Python 3 script with your world seed (zero external dependencies; mirrors Minecraft Java Edition's slime-chunk RNG) to pick a single or double slime-chunk origin `(OX, OZ)`:

```python
import sys

def is_slime(seed, cx, cz):
    i32 = lambda v: (v & 0xffffffff) - (0x100000000 if v & 0x80000000 else 0)
    val = (seed + i32(cx * cx * 0x4c1906) + i32(cx * 0x5ac0db)
           + i32(cz * cz) * 0x4307a7 + i32(cz * 0x5f24f)) ^ 0x3ad8025f
    r = (val ^ 0x5DEECE66D) & ((1 << 48) - 1)
    while True:
        r = (r * 0x5DEECE66D + 0xB) & ((1 << 48) - 1)
        bits = r >> 17
        res = bits % 10
        if bits - res + 9 < (1 << 31):
            return res == 0

seed = int(sys.argv[1])
hits = []
for ox in range(-512, 513, 16):
    for oz in range(-512, 513, 16):
        cx, cz = ox // 16, oz // 16
        if is_slime(seed, cx + 3, cz):
            dbl = is_slime(seed, cx + 2, cz)
            hits.append((0 if dbl else 1, ox * ox + oz * oz, ox, oz, cx + 3, cz, dbl))

for _, _, ox, oz, sx, sz, dbl in sorted(hits)[:10]:
    kind = f"DOUBLE ({sx-1},{sz})+({sx},{sz})" if dbl else f"SINGLE ({sx},{sz})"
    print(f"OX={ox:4d}, OZ={oz:4d}  slime_chunk={kind}")
```

---

## 3. Built-In Mob Safety & Doors

Starting a fresh monster-enabled world was part of preparing this handover, so the layout now includes:

- **Zombie-proof Floor 1 east entrances:** All 4 east doorways at `dx = 62`, `dz = 15, 16, 47, 48` use a recessed **double Iron Door** (`facing=west`) instead of wooden oak doors:
  - **Outside (`dx = 63`, `dy = 2`):** A `stone_button` mounted on the adjacent stone-brick door jamb (zombies cannot break or open iron doors and mobs cannot press buttons).
  - **Inside (`dx = 61`, `dy = 1`):** A `stone_pressure_plate` on the walkway (auto-opens when walking out, auto-closes behind you, ignores dropped items).
- **Lighting (`0` dark tiles):** All 4 floors now have `0` unlit spawnable tiles (including two extra lanterns inside Floor 2 `Steam power`), and the Floor 4 roof uses bottom `stone_brick_slab`s and `glass` so no hostile mobs spawn on top.

---

## 4. Ontogenesis Print Order (Parts 2 → 8)

The exact brick-by-brick build sequence is recorded in [`schematics/1.21.1/factory/stages.tsv`](../schematics/1.21.1/factory/stages.tsv) (`163` steps). For every row:

$$\text{world anchor} = (OX + dx,\; Y_0 + dy,\; OZ + dz),\quad \text{rotation} \in \{\text{none},\, 180\}$$

Always configure the Schematicannon with **Replace Solid with Any** + **Protect Block Entities** so underground power shafts (`l=0`), RS2 cables (`l=-1`), and CC cables (`l=-2`) overwrite ground cleanly while reprinting a brick preserves chest inventories. Use **Skip missing blocks** if you print early bricks before an ingredient exists, then reprint once unlocked.

### High-level progression

1. **Part 2 — The Seed (Floor 1):** Print `brick_spine`, `brick_stairs_first`, starter cobble/stone/ore/clay/wood/wool/kelp/sugar-cane plots, `f1_water_power` (`24` Large Water Wheels = `12,288 SU`), and Floor 1 perimeter walls (`brick_left_wall_*`, `brick_empty_slot_last_rows1and3_first`).
   - **By hand after print:** Pour water and lava in generators and water wheels; fill the Kelp tank (`2` blocks deep); put 3 red sheep in `f1_red_wool`; place sugar cane on sand. Once **Print yard** (`dx=19..35, dz=32..47`) is up, break the temporary redstone blocks beside arm clutches (`oak_log`, `kelp`) after all saws/harvesters/glue are placed.
2. **Part 3 — Floor 2 Foundation & Andesite Age:** Print Floor 2 spine/hall/stairs/walls, Andesite/Iron/Copper/Belt/Shaft/Andesite Casing/Brass/Mixers (`stage` 3).
   - Verify power is still below the `12,288 SU` water-wheel ceiling (`~8,640 SU` after Part 3).
3. **Part 4 → 4.1 (Steam Power) → 4.2 — Brass Age & Level-4 Boiler:**
   - Gold modules bring total load to `11,968 / 12,288 SU` right before `4.1` (`f2_power.nbt`).
   - **Ignition trick (`4.1`):** Before connecting `Steam power` (`dx=19..35, dz=0..15`), place a temporary lever on the two gold-plot clutches so Water Power stays under `12,288 SU` while pouring the boiler's water pools and igniting its 4 Blaze Burners with Charcoal. Remove those levers once the 4 Steam Engines spin (`+65,536 SU` -> `77,824 SU` total), then finish `4.2`.
4. **Part 5 — Storage & Control + Natural Slime Farm (Floor 3):**
   - Print Floor 3 frame + `f3_storage.nbt` (`dx=19, dz=0, rot=180`), `f3_slime_ball.nbt`, and remaining Floor 3 modules.
   - **By hand after print:**
     - **Slime farm:** Pour the 3 water sources opposite the Mechanical Drills, and place a **Carved Pumpkin** on the T-shaped `4` `iron_block` body inside `f3_slime_ball` to summon the Iron Golem lure.
     - **Storage Overflow Valve:** Pour the **lava source** under the piston-held cobblestone floor (`l=0` beneath the Smart Chute pit inside `Storage and control`). Leave the manual **lever unpowered** (`SAFE` pickup mode by default).
     - **Storage Disks & External Storage:** Insert starter `64k_storage_disk`(s) + `4096b_fluid_storage_disk` into Disk Drive 1, set the External Storage priority on the Item Vault to `-1` (so the vault fills last), and seed RS2 filters/detectors/Regulator Upgrades (`floors.py` rules summarized in [`docs/modules.md`](modules.md)).
5. **Part 6 — Autocrafting & `factory.lua` v0.6.0:**
   - Load all **162** base crafting patterns from [`schematics/1.21.1/factory/patterns.md`](../schematics/1.21.1/factory/patterns.md) into the `18` floor-3 Autocrafters (`l = 1..2`), and put an `Autocrafting Upgrade` into every Exporter whose needed ingredient is crafted by RS2.
   - Right-click all **Wired Modems** along the CC network until each turns red, turn on **RS Bridge**, and install [`scripts/factory.lua`](../scripts/factory.lua) as `startup.lua` on the Storage room Advanced Computer facing the `8×6` monitor (`82×40` at `SCALE = 1`):
     ```lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/factory.lua startup.lua
     reboot
     ```
   - Open `Setup` on the monitor (or run `auto_detect`) so `factory.lua` links every slot, speed/stress monitor, redstone relay, RS Bridge, and Overflow Valve.
6. **Part 7 — Floor 4 Roof, Mystical Agriculture Farms & Bamboo:**
   - Print all `66` Part 7 bricks (`stage` 7) + Floor 4 slab/glass roof: `64` crops + growers (`Inferium` through `Diamond`, `Wood`, `Redstone`, `Slime`, `Glowstone`, `Light Blue Dye`, `Aluminium Ingot`), `f1_bamboo.nbt` (16 RPM saw arm), `f4_plate_aluminum.nbt`, `f4_wire_aluminum.nbt`, `Train Track`, `Precision Mechanism`, `Infusion Altar`.
   - **No extra seeds rule:** For `Diamond`, `Glowstone Dust`, `Light Blue Dye`, and `Aluminium Ingot`, plant an initial small batch (`~8` seeds with `Skip missing blocks`), pour water + light, harvest until you have `51` seeds, then reprint the brick to populate the full field. Pour lava in the Dripstone Lava Farm (`22` cauldrons) and Obsidian pipe inlets; put a Stick in `f4_clay`'s upper deployers; set RS2 `Autocrafting Upgrade` on newly added Exporters (notably `f4_plate_aluminum` and `f4_wire_aluminum`) and enable all Floor 4 wired modems.
7. **Part 8 — Max Ontogenesis (`f2_power_max`, `f3_storage_max`, Supremium Farmland, Diamond Block Generators):**
   - **First (`8 001`):** Print `f2_power_max.nbt` in place (`18` Steam Engines across two `3×3×4` Level-9 boilers = `294,912 SU`, `307,200 SU` total), pour the new boiler water pools, and set all `18` bottom Charcoal Exporters (`minecraft:charcoal`, always-active).
   - **Second (`8 002`):** Print `f3_storage_max.nbt` in place (`36` Autocrafters total, `12` Disk Drives total, `8` RS Controllers, `17` Alternators = `5,850 FE/t`, Autocrafter Manager & Monitor), right-click the new wired modems, load the `12` Part 8 overflow patterns (`slots 162..173` in [`patterns.md`](../schematics/1.21.1/factory/patterns.md)), put `4× Speed Upgrade` in all `36` Autocrafters, and set the `8` top Exporters on Drives 5–12 to auto-craft `64k_storage_disk` (Drive 12: `4096b_fluid_storage_disk`).
   - **Third (`8 100..170`):** Craft 1 Master Infusion Crystal and upgrade all 8 Mystical Agriculture plots to `Supremium Farmland` (`f2_inferium_essence_max.nbt` first, then the other 7 including `f4_ingot_aluminum_max.nbt`).
   - **Fourth (`8 200..300`):** Upgrade all 11 cobblegen plots (`Cobblestone` through `Mud`) to `block_gen_diamond` with a `Stack Upgrade` in each Importer.
   - Run **Rescan / Setup** in `factory.lua` so all 74 modules + Overflow Valve + Storage Doctor (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules`) are active.

---

## 5. Status & Verification Checklist for Independent Run

### Already Verified Live on `-180` Test Server
- Parts 2–8 complete growth on `-180` with `factory.lua` v0.6.0 (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules` plain-English UI on both `82×40` and `51×19` monitors, 1 s isolated refresh loop).
- Overflow Valve + failsafe redstone-torch / sticky-piston lava incinerator (UI relay + hardware lever).
- Floor 1 `f1_bamboo.nbt` (16 RPM saw arm) + `minecraft:scaffolding` & `minecraft:bamboo_block` Auto-Stock.
- Live RS2 Pattern Craft Verifier across all `170` pre-IE loaded patterns (`166 PASS, 0 FAIL, 4 SKIP` infusion crystals skipped by default).
- Static validators on the updated Floor 1 safer iron doors & Steam Power lanterns (`78,674` blocks inside `[0..63, 0..63, -2..38]`, `0` overlaps, `0` unjoined lines, `0` dark spawnable tiles across Floors 1–4, `0` spawnable roof blocks) plus live Schematicannon printing of all 4 updated Floor 1 east doorways (`f1_crushed_raw_iron`, `f1_iron_nugget`, `brick_empty_slot_last_rows1and3_first`, `f1_stone_bricks`).

### To Verify Independently in Your Fresh Slime-Chunk World
1. **Crafted 64k Disk Identity (Open Bug Check):** When a Disk Drive Exporter in Part 5 or Part 8 crafts and inserts a fresh `64k_storage_disk`, check whether RS2 immediately gives it storage capacity or whether disks stay empty (`storageReference` unset) until held/inserted by a player. Record the exact behavior!
2. **Natural Slime-Chunk Spawning in Part 5:** Switch to `difficulty normal`, spawn the Iron Golem inside `f3_slime_ball`, stand `24–128` blocks from the slime pad (e.g. Floor 3 street at `(OX + 22, Y0 + 20, OZ + 8)`), and confirm slimes spawn naturally and feed `minecraft:slime_ball` into RS2 before Part 7's Slime Essence crop is built.
3. **Immersive Engineering Full Chain (Parts 7–8):** Verify `f4_ingot_aluminum` (`aluminum_crop` → `aluminum_essence` → RS2 autocraft `ingot_aluminum`) → `f4_plate_aluminum` (Create Press) → `f4_wire_aluminum` (Create Saw) → RS2 autocraft `connector_redstone`, `wirecoil_redstone`, and `connector_bundled`.
4. **Safer Doors & Midnight Mob Safety:** Set `time set midnight` with `difficulty normal`; confirm zombies outside Floor 1 east doorways cannot open or break the recessed `iron_door`, buttons + interior `stone_pressure_plate`s open/close cleanly, and **0** hostile mobs spawn inside Floors 1–4 or on the roof.
5. **174-Pattern Live Verification:** In `factory.lua`, open **Doctor → Patterns → Test all** and confirm `170 PASS, 0 FAIL, 4 SKIP` (including all 4 Immersive Engineering patterns).

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**
