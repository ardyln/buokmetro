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
2. Copy all **136** `.nbt` schematics from [`schematics/1.21.1/factory/`](../schematics/1.21.1/factory) into your Schematicannon schematics folder:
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

Run this small Python 3 script with your world seed (zero external dependencies; mirrors Minecraft Java Edition's slime-chunk RNG) to pick an origin `(OX, OZ)`. It puts sites first where the slime farm stands on a slime chunk and **no other chunk of the factory is one**: a second slime chunk under the building means slimes between the machines, and light does not stop them.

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
            others = sum(is_slime(seed, cx + a, cz + b) for a in range(4) for b in range(4)) - 1
            hits.append((others, ox * ox + oz * oz, ox, oz, cx + 3, cz))

for others, _, ox, oz, sx, sz in sorted(hits)[:10]:
    print(f"OX={ox:4d}, OZ={oz:4d}  farm on slime chunk ({sx},{sz}), {others} other slime chunks under the factory")
```

---

## 3. Built-In Mob Safety & Doors

Starting a fresh monster-enabled world was part of preparing this handover, so the layout now includes:

- **Zombie-proof Floor 1 east entrances:** All 4 east doorways at `dx = 62`, `dz = 15, 16, 47, 48` use a recessed **double Iron Door** (`facing=west`) instead of wooden oak doors:
  - **Outside (`dx = 63`, `dy = 1` above `Y0`, i.e. layer `l = 2`):** A `stone_button` mounted on the adjacent stone-brick door jamb (zombies cannot break or open iron doors and mobs cannot press buttons).
  - **Inside (`dx = 61`, `dy = 0` = `Y0 - 1`, walkway layer `l = 1`):** A `stone_pressure_plate` on the walkway (auto-opens when walking out, auto-closes behind you, ignores dropped items).
- **Lighting (`0` dark tiles):** All 4 floors now have `0` unlit spawnable tiles (including two extra lanterns inside Floor 2 `Steam power`), and the Floor 4 roof uses bottom `stone_brick_slab`s and `glass` so no hostile mobs spawn on top. *(Note: in Minecraft Java, natural slimes below `Y = 40` ignore block light on full blocks, so any additional slime chunks in your random seed that intersect the 64 × 64 footprint can also spawn slimes inside lower floors even with `0` dark tiles. In the chunk of the slime farm the floors are glass where that is possible, because nothing spawns on glass. For the rest, pick a site without a second slime chunk, see above.)*

---

## 4. Ontogenesis Print Order (Parts 2 → 8)

The exact brick-by-brick build sequence is recorded in [`schematics/1.21.1/factory/stages.tsv`](../schematics/1.21.1/factory/stages.tsv) (`175` steps). For every row:

$$\text{world anchor} = (OX + dx,\; Y_0 + dy,\; OZ + dz),\quad \text{rotation} \in \{\text{none},\, 180\}$$

Always configure the Schematicannon with **Replace Solid with Any** + **Protect Block Entities** so underground power shafts (`l=0`), RS2 cables (`l=-1`), and CC cables (`l=-2`) overwrite ground cleanly while reprinting a brick preserves chest inventories. Use **Skip missing blocks** if you print early bricks before an ingredient exists, then reprint once unlocked.

### High-level progression

**What to bring.** The factory pays for most of itself, but not for all. In the run of 22 December 2026 (every print paid from what the factory had made) this had to come from outside, rounded up. Bring it, or wait much longer:

| What | How much | Why |
| :--- | :--- | :--- |
| Andesite Casing | 1,200 | the frames of parts 2 and 3, before the casing plot runs |
| Glass | 4,500 | walls and floors, before the glass plot runs |
| Iron Sheets, Dried Kelp, String | 420, 160, 130 | belts and the first machines |
| Oak Logs | 700 | wood is what parts 2 to 4 wait for. `7` Inferium Growth Accelerators under the saplings help a lot |
| Charcoal | 12 stacks | the boilers, until the storage feeds them (parts 4 to 6, and once more at `8 001`) |
| Redstone | 1,600 | by-product of washing iron until the Redstone crop of part 7 |
| Diamonds | 430 | disks, the crops of part 7, and about 100 for the Diamond Block Generators of part 8 |
| Inferium Essence | 6,500 | seeds and accelerators of part 7. The first field gives only 5 to 7 a minute |
| Prosperity Shards | 1,050 | the same |
| Glowstone Dust | 290 | |
| Water and lava buckets | 2 and a lava source | 220 and 160 pours over all parts |
| Dirt, sand, sugar cane, kelp, dripstone, mud, wheat seeds, a few of every colored stone | see the cannon's list | things you find outside |

**Before part 6** nothing takes the goods out of the plots, because the Importers come only then. Put an andesite funnel with a filter and a hopper at the output chests you need, or empty them by hand.

1. **Part 2 — The Seed (Floor 1):** Print `brick_spine`, `brick_stairs_first`, starter cobble/stone/ore/clay/wood/wool/kelp/sugar-cane plots, `f1_water_power` (`24` Large Water Wheels = `12,288 SU`), and Floor 1 perimeter walls (`brick_left_wall_*`, `brick_empty_slot_last_rows1and3_first`).
   - **By hand after print:** Pour water and lava in generators and water wheels; fill the Kelp tank (`2` blocks deep); put 3 red sheep in `f1_red_wool`; place sugar cane on sand. Once **Print yard** (`dx=19..35, dz=32..47`) is up, break the temporary redstone blocks beside arm clutches (`oak_log`, `kelp`) after all saws/harvesters/glue are placed.
2. **Part 3 — Floor 2 Foundation & Andesite Age:** Print Floor 2 spine/hall/stairs/walls, Andesite/Iron/Copper/Belt/Shaft/Andesite Casing/Brass/Mixers (`stage` 3).
   - Verify power is still below the `12,288 SU` water-wheel ceiling (`~8,640 SU` after Part 3).
3. **Part 4 → 4.1 (Steam Power) → 4.2 — Brass Age & Level-4 Boiler:**
   - Gold modules bring total load to `11,968 / 12,288 SU` right before `4.1` (`f2_power.nbt`).
   - **Ignition trick (`4.1`):** Before connecting `Steam power` (`dx=19..35, dz=0..15`), place a temporary lever/redstone block on the two gold-plot clutches so Water Power stays under `12,288 SU` while pouring the boiler's water pools and igniting its 4 Blaze Burners with Charcoal. Remove those levers once the 4 Steam Engines spin (`+65,536 SU` -> `77,824 SU` total), then finish `4.2`. *(If Charcoal burns out during `4.2` before Part 5's RS2 Charcoal Exporters are online, clutch down branch machines below `12,288 SU` so Water Power restarts the boiler's water pumps and deployers.)*
   - **Charcoal by hand:** keep a stack or two of Charcoal with you until part 5. When the burners go out before the storage delivers, everything stops. Put Charcoal into the deployers by hand and it starts again.
4. **Part 5 — Storage & Control + Natural Slime Farm (Floor 3):**
   - Print Floor 3 frame + `f3_storage.nbt` (`dx=19, dz=0, rot=180`), `f3_slime_ball.nbt`, and remaining Floor 3 modules.
   - **By hand after print:**
     - **Slime farm:** Pour the 3 water sources opposite the Mechanical Drills, and place a **Carved Pumpkin** atop the `4` `iron_block` T-body inside `f3_slime_ball` (`f3_slime_ball.nbt` leaves that top block air so the Iron Golem spawns immediately when you place the pumpkin).
     - **Storage Overflow Valve:** Pour the **lava source** under the piston-held cobblestone floor (`l=0` beneath the Smart Chute pit inside `Storage and control`). Cycle the manual **lever** ON then OFF once after pouring lava (or let `factory.lua` `v0.6.1+` auto-prime the relay once bound) so the sticky piston extends the cobblestone floor into `SAFE` pickup mode with the lever unpowered.
     - **Storage Disks & External Storage:** Keep a player-touched starter `64k_storage_disk` + `4096b_fluid_storage_disk` in Disk Drive 1 (hold crafted disks in a player inventory once so RS2 `2.0.9` assigns `refinedstorage:storage_reference`; Exporter-crafted disks left untouched add `0` capacity, and leaving empty Drive Exporters active with `Autocrafting Upgrade` will continuously burn iron/quartz-enriched iron). Set External Storage priority on the Item Vault to `-1` (so the vault fills last), and set every Exporter, Importer and Detector: the cannon places them **empty**. The full list, plot by plot in printing order, is in [`settings.md`](../schematics/1.21.1/factory/settings.md) (267 blocks over all parts; do each plot right after you print it, keeping `>= 16` reserve on shared `red_wool` / `sand` / `sugar_cane` if running on-demand crafting tests).
5. **Part 6 — Autocrafting & `factory.lua` v0.6.6:**
   - **Storage off first:** take the cable beside the Controller out before you print the storage parts, and put it back when every Exporter, Importer and Detector of [`settings.md`](../schematics/1.21.1/factory/settings.md) is set. The generators' barrels are full by now, and new Importers pour all of it into the storage before their Detectors know a limit: about 45,000 blocks, a third of the first two disks.
   - **Storage parts (`6 1..3`):** print `f1_storage_parts.nbt`, `f2_storage_parts.nbt` and `f3_storage_parts.nbt`. In parts 2 to 4 nobody can make an Exporter yet, so those bricks went up with *Skip missing blocks*. These three files hold everything that was skipped: the storage and computer blocks and the growth accelerators. Do not print the old bricks again instead: more than 60 prints, and in the plots with a turning arm the cannon would build a second arm into the first.
   - **Disks, before anything else:** order 64k disks as soon as there are processors. One takes 4 diamonds, about 45 redstone, 11 quartz and 300 iron nuggets. Bring the diamonds, and a stack or two of redstone, because until the Redstone crop of part 7 it is only a by-product of washing iron. Two disks are full after an hour, and with a full storage nearly every machine stops.
   - **Brass funnels for the fans (by hand, 14 plots):** in every plot with fans (washing and smelting: iron nugget, copper, zinc and gold ingot, silicon, glass, smooth stone, charcoal, gunpowder, dried kelp, the three processors, and terracotta in part 7), break the andesite funnel beside the **input** chest and put a brass one there. An andesite funnel hands over single items, a brass one everything at once, and the fans do up to 16 items as fast as one. Iron nuggets went from about 200 to 560 a minute with the same power. The cannon doesn't do this for you, because it protects the old funnel.
   - Load all **162** base crafting patterns from [`schematics/1.21.1/factory/patterns.md`](../schematics/1.21.1/factory/patterns.md) into the `18` floor-3 Autocrafters (`l = 1..2`), and put an `Autocrafting Upgrade` into every Exporter whose needed ingredient is crafted by RS2.
   - Right-click all **Wired Modems** along the CC network until each turns red, turn on **RS Bridge**, and install [`scripts/factory.lua`](../scripts/factory.lua) as `startup.lua` on the Storage room Advanced Computer facing the `8×6` monitor (`82×40` at `SCALE = 1`):
     ```lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/factory.lua startup.lua
     reboot
     ```
   - Open `Setup` on the monitor (or run `auto_detect`) so `factory.lua` links every slot, speed/stress monitor, redstone relay, RS Bridge, and Overflow Valve. (Note: `factory.lua` `v0.6.1` refuses to auto-bind an Overflow Valve relay while unrelated module relays are still unlinked — bind the Overflow relay in **Doctor → Overflow** if setting up incrementally.)
6. **Part 7 — Floor 4 Roof, Mystical Agriculture Farms & Bamboo:**
   - **Slime Essence** (`f1_slime_essence.nbt`) goes over `brick_empty_double_slot_row3_first.nbt` from part 2. Don't use two single empty slots there: the wall between them stays and blocks the crop.
   - **Wood Essence and Redstone Essence come first** (`7 5001..5003`, with the lava farm between them, because it carries the power on to the Redstone plot). Wood and redstone are what everything waited for.
   - Print all `63` Part 7 bricks (`stage` 7) + Floor 4 slab/glass roof: `64` crops + growers (`Inferium` through `Diamond`, `Wood`, `Redstone`, `Slime`, `Glowstone`, `Light Blue Dye`, `Aluminium Ingot`), `f1_bamboo.nbt` (16 RPM saw arm), `f4_plate_aluminum.nbt`, `f4_wire_aluminum.nbt`, `Train Track`, `Precision Mechanism`, `Infusion Altar`.
   - **No extra seeds & water-before-reprint rule:** For `Diamond`, `Glowstone Dust`, `Light Blue Dye`, and `Aluminium Ingot`, plant an initial small batch (`~8` seeds with `Skip missing blocks`; the harvests bring the rest, plant it by hand), **pour the central water block and light** before reprinting the full 51-seed plot (otherwise dry farmland reverts to dirt mid-print). Pour lava in the Dripstone Lava Farm (`22` cauldrons) and Obsidian pipe inlets; put a Stick in `f4_clay`'s upper deployers; set RS2 `Autocrafting Upgrade` on newly added Exporters (notably `f4_plate_aluminum` and `f4_wire_aluminum`) and enable all Floor 4 wired modems. *(Power note: connecting all Floor 4 RS2 nodes raises network draw to **`~1,936 FE/t`**, exceeding Part 5's `810 FE/t` 3-Alternator supply and `1,000 FE` single-Controller buffer until `8 001` + `8 002` bring online 15 Alternators (`5,130 FE/t`) and 7 Controllers.)*
7. **Part 8 — Max Ontogenesis (`f2_power_max`, `f3_storage_max`, Supremium Farmland, Diamond Block Generators):**
   - **First (`8 001`):** **Wrench/dismantle the old `f2_power.nbt` boiler machinery first** (`65` old blocks are omitted in `f2_power_max.nbt`, `42` block entities change, and updating `encased_chain_drive` in place leaves Create's rotation graph disconnected), then print `f2_power_max.nbt` (`18` Steam Engines across two `3×3×4` Level-9 boilers = `294,912 SU`, `307,200 SU` total), pour the 12 new boiler water pools, set all `18` bottom Charcoal Exporters (`minecraft:charcoal`, always-active), clutch down non-boiler loads `< 12,288 SU` to feed initial Charcoal, and un-clutch once both boilers reach `ActiveHeat: 9`.
   - **Second (`8 002`):** Print `f3_storage_max.nbt` in place with **Protect Block Entities ON** (`36` Autocrafters total, `12` Disk Drives total, `7` RS Controllers, `15` Alternators = `5,130 FE/t`, Autocrafter Manager & Monitor — un-browns Floor 4 IE automation immediately), right-click the 19 new wired modems, load the `12` Part 8 overflow patterns (`slots 162..173` in [`patterns.md`](../schematics/1.21.1/factory/patterns.md)), put `4× Speed Upgrade` in all `36` Autocrafters, and hold newly crafted `64k_storage_disk` / `4096b_fluid_storage_disk` items once in player inventory before inserting into Drives 5–12 (or keep empty Drive Exporters off until ready). Keep `4` spare Cobblestone and `1` Sticky Piston in the cannon's chest: the floor of the Overflow Valve can move while it prints, and then the cannon wants its parts again. The Speed Upgrades (`144`, each about 5 Quartz Enriched Iron) can wait; the run of 22 December did without them.
   - **Second lanes (`8 010..018`):** Print the nine `_max` files for the four ore crushers, quartz, stripped logs, gravel, copper sheets and aluminium plates over the running plots. Saws, presses and mills work item by item, so only a second lane makes them faster. The new Exporters and Detectors are in [`settings.md`](../schematics/1.21.1/factory/settings.md).
   - **Third (`8 100..170`):** upgrade all 8 Mystical Agriculture plots to `Supremium Farmland` (`f2_inferium_essence_max.nbt` first, then the other 7 including `f4_ingot_aluminum_max.nbt`). The cannon takes `68` plain Dirt per plot for it, so you need no Infusion Crystal. The crops stay where they are: the `_max` files leave them out, or the cannon would ask for every seed a second time.
   - **Fourth (`8 200..300`):** Break the old `41` generator blocks by hand, then print the 11 cobblegen upgrades (`Cobblestone` through `Mud`), and put a `Stack Upgrade` in each of their Importers. **Leave Protect Block Entities ON.** With it off the generators do get replaced, but so do the Wired Modems (they come back switched off, and the program loses the plot) and the network cable under a display. Where the lava is gone afterwards, pour it again.
   - Have plain **Dirt** ready for the farmland (the cannon asks for dirt), and never print `f1_oak_log.nbt`, `f1_bamboo.nbt`, `f2_kelp.nbt` or a base crop file again while its arm turns: the cannon builds a second arm inside the first. The `_max` crop files leave out the arm, its bearing and the redstone block that stops it, so the arm keeps turning while you print.
   - **Fifth, module displays (`8 401..404`):** Print `f1..f4_slot_signs_max.nbt`. Every slot gets a 2 × 1 display at eye height on the left wall, with its modem below. Start `factory`, open **Connect slots** and right-click the display modems in walking order: each one takes the next slot by itself. The free slots get one too. Print the displays last: a plot printed again later can take out the cable under its display, and then that display stays dark and shifts all that follow in the walk.
   - Run **Rescan / Setup** in `factory.lua` so all 74 modules + Overflow Valve + Storage Doctor (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules`) are active.

### If you print a module into a free slot

The empty-slot floor carries the power line past the slot with encased shafts. The cannon protects them, so the new module stands there without power. Break the encased shaft in the floor at the module's front corner, where its chain drive belongs, and print the module once more.

---

## 5. Status & Verification Checklist for Independent Run

### Already Verified Live on `-180` Test Server
- Parts 2–8 complete growth on `-180` with `factory.lua` v0.6.0 (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules` plain-English UI on both `82×40` and `51×19` monitors, 1 s isolated refresh loop).
- Overflow Valve + failsafe redstone-torch / sticky-piston lava incinerator (UI relay + hardware lever).
- Floor 1 `f1_bamboo.nbt` (16 RPM saw arm) + `minecraft:scaffolding` & `minecraft:bamboo_block` Auto-Stock.
- Live RS2 Pattern Craft Verifier across all `170` pre-IE loaded patterns (`166 PASS, 0 FAIL, 4 SKIP` infusion crystals skipped by default).
- Static validators on the updated Floor 1 safer iron doors & Steam Power lanterns (`78,674` blocks inside `[0..63, 0..63, -2..38]`, `0` overlaps, `0` unjoined lines, `0` dark spawnable tiles across Floors 1–4, `0` spawnable roof blocks) plus live Schematicannon printing of all 4 updated Floor 1 east doorways (`f1_crushed_raw_iron`, `f1_iron_nugget`, `brick_empty_slot_last_rows1and3_first`, `f1_stone_bricks`).

### Verified Live on Fresh Double Slime-Chunk Server (`OX=-48, Y0=-60, OZ=-64`, seed `3994988954179511762`)
1. **Crafted 64k Disk Identity (Confirmed & Guarded in `factory.lua` v0.6.1):** Confirmed in both Part 6 (`64k_storage_disk`) and Part 8 Drive 12 (`4096b_fluid_storage_disk`) that RS2 `2.0.9` leaves `refinedstorage:storage_reference` unset (`0` capacity) until a player holds the disk in inventory (`inventoryTick()`). `factory.lua` `v0.6.1` now flags uninitialized disks (`UNINIT:n`), prevents empty zero-capacity disks from disarming the storage guard, and recommends holding newly crafted disks once before insertion.
2. **Natural Slime-Chunk Spawning in Part 5:** Verified before Part 7 at `difficulty normal`, `doMobSpawning true`, Carpet watcher at `(-26, -40, -56)` (`OX+22, Y0+20, OZ+8`): natural slimes spawned, lured by the Iron Golem into drills, and fed `minecraft:slime_ball` (`count=3` -> `91`) into RS2 before Part 7's Slime crop.
3. **Immersive Engineering Full Chain (Parts 7–8):** Verified live after `8 001` + `8 002` un-browned Floor 4 RS2 power: `aluminum_essence` -> `ingot_aluminum` -> `plate_aluminum` (Press) -> `wire_aluminum` (`46..58`, Saw) -> live autocrafting of `connector_redstone`, `wirecoil_redstone`, and `connector_bundled`, plus `bamboo` -> `scaffolding` & `bamboo_block`.
4. **Safer Doors & Midnight Mob Safety:** Verified over a 16s midnight zombie siege that all 4 Floor 1 east `iron_door`s resist zombies (`0` breaches), exterior `stone_button` + interior `stone_pressure_plate` operate cleanly, and **`0` non-slime hostile mobs** spawned across Floors 1–4 or on the roof in a 60s midnight scan (`0` mobs of any kind on the roof).
5. **174-Pattern Live Verification (`factory.lua` v0.6.1):** Verified all **`170 / 170`** non-skipped patterns live (`4` infusion-crystal essence tiers skipped; `168/170` in `82.0s` + full `170/170` union with `>= 16` buffer on `red_wool` / `sand` / `sugar_cane` and Disk Drive Exporters paused during verification).
6. **Overflow Valve + Full Server Restart:** Verified SAFE pickup, CC relay incinerator toggle (`factory.lua` v0.6.1 auto-primes piston on first bind), hardware lever override, and unattended server restart (`factory.lua` v0.6.1 auto-boot, `.factory` reload, `307,200 SU` boilers, `8` Controllers at that time, `3.8ms` avg MSPT, `0` errors).
7. **Clean-Slate Bootstrap Re-Verification (Fresh Seed `-5787724107136608727`, `DOUBLE (2,-6)+(3,-6)` at `OX=0, Y0=-60, OZ=-96`):** Verified end-to-end Parts 2 → 8 from scratch with the updated schematics and `factory.lua` `v0.6.1`: all `160` build steps, patched `f3_slime_ball.nbt` (`4/4 iron_block` + `air` until pumpkin placed, natural slime spawns inside `f3_slime_ball`), `ambiguousR` safe relay binding, `valveSync()` SAFE auto-prime, `uninitDisks` guard (`0 -> 1 -> 0`), `factory_cmd.txt` command dispatch, `8 001` dismantle → `307,200 SU` (`ActiveHeat: 9`), `8 200..300` (`41/41 block_gen_diamond`), `170/170` live patterns (`4` infusion crystals skipped), and clean server restart with `0` CC/RS2/Create runtime errors.
8. **Second independent run (seed `1221`, `OX=-64, Y0=-60, OZ=0`, `factory.lua` `v0.6.4`):** Parts 2 → 8 printed and running. Found and fixed: the kelp arm took a block of the tank rim with it; the eight new Disk Drives had no cable at the end of their row and stayed off; one dark strip in the storage room; three times more alternators than needed held all the power; Detectors kept 256 silicon, sand and wool "for the disks" from the very modules that make the disk parts (processors 8 → 138 in 3½ minutes after the fix); wood, redstone and ingots waited as essence and nuggets because nobody ordered them (now Auto-Stock); fans were fed single items. With `v0.6.5`: the `_max` crop files stopped all eight crop arms (fixed), the program lost every unit after a server start (fixed), a computer restart with an open craft crashed the server (safe restart, Auto-Stock off), and new Detector rules for wood, quartz, iron nuggets and string (casings 1.5 → 12, Precision Mechanisms 1 → 7 a minute). No monster but slimes got in during ten minutes of midnight. Patterns: none broken; the test orders everything at once, so some only ran out of material. **Not tested in that run:** the changed print order in `f2_power.nbt`, the double empty slot under the slime crop, and a paid build in survival.
9. **Third independent run, paid like in survival (22 December 2026, seed `4881`, `OX=-64, Y0=-60, OZ=0`, only one slime chunk under the site, `factory.lua` `v0.6.6`):** Parts 2 → 8, every print paid from the factory's own output or from the list "What to bring" above, about 22 hours of game time. A script did the clicks of the player (cannons, settings, modems, pouring), with a test player standing in the factory. The start was the [Block Generator Turtle](scripts.md#block-generator-turtle-scriptsblockgen_turtlelua-v020) with four generators (cobblestone and andesite). Left out: the Speed Upgrades in the Autocrafters.
   - **At the end:** `78` units linked and labelled, `95` displays, all `82` plots turning, `278,000 / 307,200 SU`, `18` disks. Every end product grew during 20 minutes; raw ingots, logs and essences stand near 0 because the machines take them as fast as they come.
   - **Server stop and start** with the finished factory: everything ran again without a click, twice (after part 6 and after part 8).
   - **Monsters:** three nights with monsters outside, none came in except the slimes of the farm. `0` dark places.
   - **Found and fixed:** the storage guard switched off Charcoal and Oak Log when the storage was 92% full, so the boilers went out and everything stood still (fuel, power and the disks' ingredients are never paused now); Stack Upgrades made new generators overshoot their limit by thousands, so they come only in part 8; the processors took all the redstone (they stop at 256 now); a unit that was linked while the storage room's modems came up could learn 32,768 SU and block the rest (such values are refused); the `_max` crop files asked for all seeds again.
   - **Slimes on a flat world:** monsters that stand frozen at the edge of the loaded area count against the monster limit. With 85 of them there no slime came at all.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**
