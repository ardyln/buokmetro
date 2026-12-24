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
2. Copy all **140** `.nbt` schematics from [`schematics/1.21.1/factory/`](../schematics/1.21.1/factory) into your Schematicannon schematics folder:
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

The exact brick-by-brick build sequence is recorded in [`schematics/1.21.1/factory/stages.tsv`](../schematics/1.21.1/factory/stages.tsv) (`179` steps). For every row:

$$\text{world anchor} = (OX + dx,\; Y_0 + dy,\; OZ + dz),\quad \text{rotation} \in \{\text{none},\, 180\}$$

Always configure the Schematicannon with **Replace Solid with Any** + **Protect Block Entities** so underground power shafts (`l=0`), RS2 cables (`l=-1`), and CC cables (`l=-2`) overwrite ground cleanly while reprinting a brick preserves chest inventories. Use **Skip missing blocks** if you print early bricks before an ingredient exists, then reprint once unlocked.

### High-level progression

**The factory pays for itself.** The print order in `stages.tsv` was worked out so that each machine is printed as soon as the ones before it can pay for it. In the run of 22 December 2026 (evening) only this came from outside, for all parts together:

| What to bring | How much | Why |
| :--- | :--- | :--- |
| Prosperity Shards | 850 | mined from ore, nothing in the factory makes them. 3 Growth Accelerators take 4 |
| Oak Logs | 150 | before the tree farm runs |
| Andesite Casing | 120 | the first machines |
| Gunpowder | 90 | the cannons: 1 for 400 blocks |
| Glowstone Dust | 64 | the first Glowstone seeds |
| Redstone, Iron Ingots | 50, 40 | |
| Brass Sheets, Glass, Diamonds | 32, 24, 20 | 12 diamonds are for the accelerators under the Inferium field, the rest for the first Diamond seed |
| Kelp, Sugar Cane, Bamboo | 16, 16, 8 | the first plants, their harvest fills the plots |
| Red Dye, Aluminium Ingots, Zinc Ingots, Inferium Essence, Polished Rose Quartz, Iron Sheets, Dried Kelp | 16 each | |
| Slime Balls | 10 | for the first Slime seeds |
| Charcoal, Golden Sheets, Inferium Seeds, Shears, Obsidian | 5, 4, 4, 6, 1 | |
| Crimsite, Asurine, Ochrum, Veridium, Diorite, Netherrack | 4 each | the generators copy them |
| Found outside | about 1,600 dirt, 200 mud, 60 wheat seeds, 6 saplings, 28 pointed dripstone, 3 red sheep, a carved pumpkin, a water and a lava source, and about 20 blazes to catch with Empty Blaze Burners (1 for the brass, 4 for the first boiler, 14 more for the big one) | |
| To start with | the [Block Generator Turtle](scripts.md#block-generator-turtle-scriptsblockgen_turtlelua-v020), and the Schematicannons with their glue | |

If something else is missing, wait for the machine that makes it. It is worth it: an earlier run that did not wait needed 1,200 casings, 4,500 glass and 430 diamonds from outside.

**How to get by before part 6.** Nothing takes the goods out of the plots until the Importers come, so you carry them: empty the output chests (both halves of a double chest) and fill the input chests of what you need next. Feed the machines whose goods are short first, and also those whose by-product is short: washing crushed iron is the first source of redstone. In the plots with an arm (trees, wool, kelp, all crops) put a hopper and an andesite funnel where the Importer will come, and take them out again right before you print the storage lines of that floor in part 6.

1. **Part 2 — The Seed (Floor 1):** Print `brick_spine`, `brick_stairs_first`, `f1_oak_log`, `f1_water_power` (`24` Large Water Wheels = `12,288 SU`), `f1_crimsite` and `f1_crushed_raw_iron`. Cobblestone and andesite come from the [Block Generator Turtle](scripts.md#block-generator-turtle-scriptsblockgen_turtlelua-v020) until those plots stand. 16 coal last it about 40 minutes, later it burns the factory's charcoal.
   - **By hand after print:** pour water and lava in the generators and water wheels. Break the temporary redstone block beside an arm's clutch (`oak_log`, later wool, kelp and the crops) when all its saws, harvesters and glue are placed.
   - **`7` Inferium Growth Accelerators under the saplings** first of all: wood is what the next parts wait for.
2. **Part 3 — Floors 1 to 3, up to the boiler:** follow `stages.tsv` line by line: andesite, wool, iron sheets, kelp, charcoal, casings, alloy, planks, sand, copper sheets, then washed iron, gravel, glass, stone, copper and brass. Use *Skip missing blocks*. The glass of the bricks printed before the glass plot runs comes later with `f1_windows.nbt`, `f2_windows.nbt` and `f3_windows.nbt`.
   - The load before the boiler is about `10,400` of `12,288 SU`. Keep it below that: the boiler room itself draws `1,792 SU` while it starts.
   - `f3_brass_ingot` needs zinc ingots (craft them from nuggets) and charcoal in its burners.
3. **Part 4.1 (steam power) → 4.2 (brass age and the first crops):**
   - **Lighting the boiler (`f2_power.nbt`):** have 6 stacks of charcoal ready. If the wheels are overloaded, nothing turns, not even the pumps: stop machines (a redstone block or lever at the clutch of a plot) until less than `10,400 SU` are in use, pour the pools, light the 4 burners, and switch the machines on again when the steam engines turn (`77,824 SU`). Leave a few charcoal in your bag until the storage feeds the deployers.
   - **Inferium first, with a head start:** print `f2_inferium_essence.nbt` with 4 seeds, `f2_inferium_essence_max.nbt` right after it (Supremium Farmland, `68` dirt), and put `36` Growth Accelerators under the field, one below each plant. More seeds: 8 essence and a wheat seed. Essence went from under 3 to about 18 a minute.
   - **Then Wood Essence**, the same way.
   - **Fill the fields from the harvest:** start each crop with 4 seeds (Diamond with **one**), and plant every seed that comes back. Harvested on Supremium Farmland with an accelerator below, one Diamond plant became 51 in about 2½ hours.
   - Dry farmland turns to dirt while the cannon works: pour the water, then print the plot once more.
   - The last rows of 4.2 are the windows, the empty slots and the outer walls. `f1_print_yard` is in the middle.
4. **Part 5 — Slime farm, floor 4 and all crops:**
   - **`f3_slime_ball.nbt` first.** Pour the 3 water sources opposite the Mechanical Drills, and place a **Carved Pumpkin** on the `4` `iron_block` T-body: `f3_slime_ball.nbt` leaves that block empty so that the Iron Golem appears when you place it.
   - **Then the crops**, each with its `_max` file right behind it (the soil), in the order Redstone, Glowstone, Diamond, Light Blue Dye, Slime, Aluminium. **Slime Essence** (`f1_slime_essence.nbt`) goes over `brick_empty_double_slot_row3_first.nbt`, not over two single empty slots: the wall between them would stay and block the crop.
   - **Growth Accelerators go to the Diamond plants first.** While you have no diamonds of your own, move some over from the Inferium field, one for every new Diamond plant. Then every field gets them, but only below places where something grows.
   - Then silicon, the processors, the other machines of floors 3 and 4, walls and roof. Pour lava in the Dripstone Lava Farm (`22` cauldrons) and the Obsidian pipe inlets, and put a Stick in the upper deployers of `f4_clay`.
5. **Part 6 — Storage, control and `factory.lua` v0.6.7:**
   - **`f3_storage.nbt`** needs 47 Advanced Processors, that is 47 diamonds (9 essence each). Don't make anything else from diamonds meanwhile.
   - **Disks:** craft two `64k_storage_disk` and one `4096b_fluid_storage_disk` (4 diamonds, about 45 redstone and 11 quartz each) and put them into the first two drives. You must hold a disk once, or it stores nothing: Refined Storage `2.0.9` gives it its identity only in a player's inventory. Make four more as soon as the program runs. With a full storage nearly every machine stops.
   - Set the priority of the External Storage on the Item Vault to `-1`, so that the vault fills last.
   - **Overflow valve:** pour the **lava source** under the piston-held cobblestone floor (beneath the Smart Chute pit in `Storage and control`), then move its **lever** on and off once.
   - **Storage lines (`f1..f4_storage_parts.nbt`):** these four files hold everything that was skipped before: storage blocks, computer blocks and Growth Accelerators. Collect the material for floors 1, 2 and 4 **before you print the first of them**: once an Importer stands, that floor's goods go into the storage and no longer into your hands. The cannon hands back the accelerators you have placed already. Do not print the old bricks again instead: in the plots with a turning arm the cannon would build a second arm into the first.
   - **Set every Exporter, Importer and Detector right after its floor is printed** ([`settings.md`](../schematics/1.21.1/factory/settings.md)): the cannon places them **empty**, and an empty Importer pours full barrels into the storage.
   - **Leave out the Regulator Upgrades and Stack Upgrades until `8 002`.** Each takes `16 FE/t`, together about `1,200`. The three alternators give only `810 FE/t`: with the upgrades in, the storage goes dark, and the program then learns wrong values while you link the slots.
   - **Brass funnels for the fans (by hand, 14 plots):** in every plot with fans (washing and smelting: iron nugget, copper, zinc and gold ingot, silicon, glass, smooth stone, charcoal, gunpowder, dried kelp, the three processors, and terracotta in part 7), break the andesite funnel beside the **input** chest and put a brass one there. An andesite funnel hands over single items, a brass one everything at once, and the fans do up to 16 items as fast as one. Iron nuggets went from about 200 to 560 a minute with the same power. The cannon doesn't do this for you, because it protects the old funnel.
   - Load all **162** base crafting patterns from [`patterns.md`](../schematics/1.21.1/factory/patterns.md) into the `18` Autocrafters of floor 3 (`l = 1..2`), after linking the slots, and put an `Autocrafting Upgrade` into every Exporter whose ingredient is crafted by the storage.
   - Right-click all **Wired Modems** along the CC network until each turns red, turn on **RS Bridge**, and install [`scripts/factory.lua`](../scripts/factory.lua) as `startup.lua` on the Storage room Advanced Computer facing the `8×6` monitor (`82×40` at `SCALE = 1`):
     ```lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/factory.lua startup.lua
     reboot
     ```
   - Open `Setup` on the monitor (or run `auto_detect`) so `factory.lua` links every slot, speed/stress monitor, redstone relay, RS Bridge, and Overflow Valve. (Note: `factory.lua` `v0.6.1` refuses to auto-bind an Overflow Valve relay while unrelated module relays are still unlinked — bind the Overflow relay in **Doctor → Overflow** if setting up incrementally.)
   - If a unit is linked wrongly (marked `#`, or it is said to need 32,768 SU), start the linking again from the beginning: stop the program, delete the file `.factory` on the computer, start it, and right-click the modems in order.
6. **Part 7 — Bamboo:** `f1_bamboo.nbt` (16 RPM saw arm). All the other plots of the old part 7 come earlier now.
7. **Part 8 — Max Ontogenesis (`f2_power_max`, `f3_storage_max`, Supremium Farmland, Diamond Block Generators):**
   - **First (`8 001`):** **Wrench/dismantle the old `f2_power.nbt` boiler machinery first** (`65` old blocks are omitted in `f2_power_max.nbt`, `42` block entities change, and updating `encased_chain_drive` in place leaves Create's rotation graph disconnected), then print `f2_power_max.nbt` (`18` Steam Engines across two `3×3×4` Level-9 boilers = `294,912 SU`, `307,200 SU` total), pour the 12 new boiler water pools, set all `18` bottom Charcoal Exporters (`minecraft:charcoal`, always-active), put 32 Charcoal into each of the 18 deployers by hand (`576` together, about 40 minutes), pour the pools and light the burners. Both boilers were at full heat (`ActiveHeat: 9`) within a minute.
   - **Second (`8 002`):** Print `f3_storage_max.nbt` in place with **Protect Block Entities ON** (`36` Autocrafters total, `12` Disk Drives total, `7` RS Controllers, `15` Alternators = `5,130 FE/t`, Autocrafter Manager & Monitor — un-browns Floor 4 IE automation immediately), right-click the 19 new wired modems, load the `12` Part 8 overflow patterns (`slots 162..173` in [`patterns.md`](../schematics/1.21.1/factory/patterns.md)), put `4× Speed Upgrade` in all `36` Autocrafters, and hold newly crafted `64k_storage_disk` / `4096b_fluid_storage_disk` items once in player inventory before inserting into Drives 5–12 (or keep empty Drive Exporters off until ready). Keep `4` spare Cobblestone and `1` Sticky Piston in the cannon's chest: the floor of the Overflow Valve can move while it prints, and then the cannon wants its parts again. **Now put in the Regulator Upgrades (`63`) and Stack Upgrades (`14`)** you left out in part 6. The Speed Upgrades (`144`, each about 5 Quartz Enriched Iron) can wait; the run of 22 December did without them.
   - **Second lanes (`8 010..018`):** Print the nine `_max` files for the four ore crushers, quartz, stripped logs, gravel, copper sheets and aluminium plates over the running plots. Saws, presses and mills work item by item, so only a second lane makes them faster. The new Exporters and Detectors are in [`settings.md`](../schematics/1.21.1/factory/settings.md).
   - **Third (`8 200..300`):** The 41 Diamond Block Generators take about 250 diamonds, 6 hours of the Diamond field. They are only faster, nothing waits for them. Break the old `41` generator blocks by hand, each plot when you print it, then print the 11 cobblegen upgrades (`Cobblestone` through `Mud`), and put a `Stack Upgrade` in each of their Importers. **Leave Protect Block Entities ON.** With it off the generators do get replaced, but so do the Wired Modems (they come back switched off, and the program loses the plot) and the network cable under a display. Where the lava is gone afterwards, pour it again.
   - Have plain **Dirt** ready for the farmland (the cannon asks for dirt), and never print `f1_oak_log.nbt`, `f1_bamboo.nbt`, `f2_kelp.nbt` or a base crop file again while its arm turns: the cannon builds a second arm inside the first. The `_max` crop files leave out the arm, its bearing and the redstone block that stops it, so the arm keeps turning while you print.
   - **Fourth, module displays (`8 401..404`):** Print `f1..f4_slot_signs_max.nbt`. Every slot gets a 2 × 1 display at eye height on the left wall, with its modem below. Start `factory`, open **Connect slots**, select the **first** slot, and right-click the display modems in walking order: each one takes the next slot by itself. The free slots get one too. Print the displays last: a plot printed again later can take out the cable under its display, and then that display stays dark and shifts all that follow in the walk.
   - Run **Rescan / Setup** in `factory.lua` so all 74 modules + Overflow Valve + Storage Doctor (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules`) are active.
   - Before you leave the factory alone, set **Doctor → Overflow → Auto-dump above** to `75%` and the dump size to `1024`. It burns the largest stock when the storage gets that full. Without it the by-products fill every disk within about a day, and then no wood fits in for the boiler.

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

10. **Fourth independent run, in which the factory paid for everything it can make (22 December 2026, evening, seed `4881`, same site):** Parts 2 → 8 in the print order that `stages.tsv` has now, about 34 hours of game time. From outside came only the list "What to bring" above: 116 casings instead of 1,203 in the run before, 24 glass instead of 4,481, 18 diamonds instead of 430, 14 Inferium Essence instead of 6,524, 44 redstone instead of about 1,600. All disks, crafting patterns and upgrades were paid from the stock as well. A script did the clicks and carried the goods.
   - **At the end:** `78` units and `95` displays linked, all `82` plots turning, `278,000 / 307,200 SU`, `19` disks. Every end product grew during an hour, and the generators' stones fell back towards their limit of 4,096.
   - **Server stop and start with no player online:** everything ran again without a click.
   - **Monsters:** three nights, none came in except slimes. Four spiders and an enderman that had moved in while the walls were still open had to be killed: look through the rooms once when the roof is on.
   - **Not walked in exactly this order:** five plots of part 4.2 (golden sheets, netherrack, gunpowder, shafts, rose quartz) stood before the boiler in this run and overloaded the water wheels. The list has them behind the boiler now. That change is worked out, not played.
   - **Found and fixed:** Regulator and Stack Upgrades switched the storage off before part 8; the Advanced Processors took every diamond (they stop at 64 now); four sugar canes stood without water; the last crop prints of part 8 are gone, because their soil comes right after each crop.
   - **Left out:** the 144 Speed Upgrades. Not tested: the full ATM10 pack on a real server.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**
