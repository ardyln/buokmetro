# Factory Ontogenesis & Handover Guide

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**

A complete setup and step-by-step testing guide to build the 64 × 64 self-growing factory independently from scratch (**Parts 2 → 8**) on a fresh world with monster spawning turned on.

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

### In All the Mods 10 – Aeronautics

The runs below were made with only the mods in the table above, in their default settings. The pack (checked with version 0.8.0 and our server's extra mods: CC:Tweaked 1.123.0, Advanced Peripherals 0.8.2a, NeoForge 21.1.265 or newer) differs in three things that matter here:

**1. Some items come from another mod.** Almost Unified replaces the result of many recipes. A press gives *Iron Plate* from AllTheOres, not Create's *Iron Sheet*. The machines take both, but a filter only knows the exact item. So wherever [`settings.md`](../schematics/1.21.1/factory/settings.md) or [`patterns.md`](../schematics/1.21.1/factory/patterns.md) names an item of the left column, use the one on the right:

| In our lists | In the pack |
|---|---|
| Brass ingot (`create:brass_ingot`) | Brass ingot (`alltheores:brass_ingot`) |
| Brass nugget (`create:brass_nugget`) | Brass nugget (`alltheores:brass_nugget`) |
| Brass sheet (`create:brass_sheet`) | Brass plate (`alltheores:brass_plate`) |
| Copper nugget (`create:copper_nugget`) | Copper nugget (`alltheores:copper_nugget`) |
| Copper sheet (`create:copper_sheet`) | Copper plate (`alltheores:copper_plate`) |
| Golden sheet (`create:golden_sheet`) | Gold plate (`alltheores:gold_plate`) |
| Iron sheet (`create:iron_sheet`) | Iron plate (`alltheores:iron_plate`) |
| Powdered obsidian (`create:powdered_obsidian`) | Dust obsidian (`mekanism:dust_obsidian`) |
| Zinc ingot (`create:zinc_ingot`) | Zinc ingot (`alltheores:zinc_ingot`) |
| Zinc nugget (`create:zinc_nugget`) | Zinc nugget (`alltheores:zinc_nugget`) |
| Electrum nugget (`createaddition:electrum_nugget`) | Electrum nugget (`alltheores:electrum_nugget`) |
| Iron rod (`createaddition:iron_rod`) | Iron rod (`alltheores:iron_rod`) |
| Ingot aluminum (`immersiveengineering:ingot_aluminum`) | Aluminum ingot (`alltheores:aluminum_ingot`) |
| Nugget aluminum (`immersiveengineering:nugget_aluminum`) | Aluminum nugget (`alltheores:aluminum_nugget`) |
| Plate aluminum (`immersiveengineering:plate_aluminum`) | Aluminum plate (`alltheores:aluminum_plate`) |
| Storage aluminum (`immersiveengineering:storage_aluminum`) | Aluminum block (`alltheores:aluminum_block`) |
| Silicon (`refinedstorage:silicon`) | Silicon (`ae2:silicon`) |

Crushed raw metals keep their Create names. `factory.lua` and `growth_build.lua` count both columns as one item by themselves (`SAME_ITEM`, in `factory.lua` also under **Settings**).

**2. Harvests give no second seed.** The pack switches spare seeds off, so a field does not fill up from its first plants. Every plant needs its own seed: 4 Prosperity Shards, 4 of the crop's item and 4 essence of its tier at the Infusion Altar. Only Inferium seeds need no shards (8 Inferium Essence and a wheat seed). A high tier is expensive: a Diamond seed takes 1,024 Inferium Essence. So don't fill the fields one after the other, see [Growing the crops in the pack](#growing-the-crops-in-the-pack-inferium-first-then-what-runs-short). The Seed Reprocessor has nothing to do there: leave it out.

**3. An Infusion Crystal lasts 500 uses**, not 1,000.

### Getting the Repository & Schematics

1. Clone this branch locally:
   ```bash
   git clone -b factory https://github.com/ardyln/buokmetro.git
   cd buokmetro
   ```
2. Copy all **241** `.nbt` schematics from [`schematics/1.21.1/factory/`](../schematics/1.21.1/factory) into your Schematicannon schematics folder:
   - **Singleplayer:** `<instance>/schematics/`
   - **Multiplayer server:** `<server>/schematics/uploaded/<your-player-name>/` (or place via a client upload)
3. *(Optional)* View the interactive **Floor Plan** and **Dependency Tree** locally in your browser:
   ```bash
   python3 -m http.server 8000
   ```
   Open `http://localhost:8000/floors/` (tap any plot for blocks, levels, and notes) and `http://localhost:8000/tree/`.

---

## 2. World Rules & Picking a Site

### Difficulty, Daylight & Chunk Loading

Set these before starting Part 5 so that monsters are part of the test:

```mcfunction
/difficulty normal
/gamerule doMobSpawning true
/gamerule doDaylightCycle true
```

- **Keep chunks loaded:** Force-load the entire 4 × 4 chunk footprint of the factory (`OX..OX+63`, `OZ..OZ+63`) so crop growth accelerators and generators keep running:
  ```mcfunction
  /forceload add <OX> <OZ> <OX+63> <OZ+63>
  ```
- **Chunk alignment:** Choose a chunk-aligned origin `(OX, OZ)` where `OX % 16 == 0` and `OZ % 16 == 0`.
- **Surface or underground:** slimes appear in slime chunks only below `Y = 40`, and the slime farm stands on floor 3, 20 blocks above floor 1.
  - **On the surface (the normal case):** you need no slime chunk. The farm would get no slimes, so its place stays an empty slot, and the **Slime crop** of part 5 makes the slime balls: 3 essence make 8. Bring about 10 slime balls for the first seeds.
  - **Underground, or on a flat world at `Y0 = -60`:** with `Y0` below 20 and a slime chunk in the right place, you can print the slime farm as an upgrade. It gives the first slime balls without a trip.

### Slime-Chunk Placement Check (only for the slime farm)

Skip this if you build on the surface. The rest is for a factory that stands deep enough for the farm.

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

The exact brick-by-brick build sequence is recorded in [`schematics/1.21.1/factory/stages.tsv`](../schematics/1.21.1/factory/stages.tsv) (`191` rows: `155` base steps and `36` upgrade prints). For every row:

$$\text{world anchor} = (OX + dx,\; Y_0 + dy,\; OZ + dz),\quad \text{rotation} \in \{\text{none},\, 180\}$$

Always configure the Schematicannon with **Replace Solid with Any** + **Protect Block Entities** so underground power shafts (`l=0`), RS2 cables (`l=-1`), and CC cables (`l=-2`) overwrite ground cleanly while reprinting a brick preserves chest inventories. The only exception are the storage lines of part 6, see there.

**Two versions of the early prints.** Parts 2 to 5 use files that end in `_early.nbt`. They leave out what can't be made yet: storage blocks, the storage room's computer parts, Growth Accelerators, plants, and glass in everything that is printed before the glass plot runs. So **Skip missing blocks stays OFF**, and a cannon can wait for its blocks and go on by itself when they arrive. What is left out comes later with `f1_windows` to `f3_windows`, `f1_storage_parts` to `f4_storage_parts` and the accelerator upgrades. The files without `_early` hold the complete plots, for building one on its own.

### High-level progression

**The factory pays for itself.** The print order in `stages.tsv` was worked out so that each machine is printed as soon as the ones before it can pay for it. Only the start comes from outside, and most of that is work for a turtle.

The amounts below were counted on 27 December 2026 in a build from nothing with the recipes of All the Mods 10 and both turtle programs, up to the storage lines of part 6. The numbers are what was used, rounded up.

**What you bring.** You don't need it on the first day, the last column says when.

| What | How much | For what, and when |
| :--- | :--- | :--- |
| Two turtles | 2 | the [gatherer](scripts.md#growth-gatherer-scriptsgrowth_gatherlua-v058) (Diamond Pickaxe, Crafting Table, 16 coal) first, then the [builder](scripts.md#growth-builder-scriptsgrowth_buildlua-v035) (Crafting Table, Wireless Modem). A [Block Generator Turtle](scripts.md#block-generator-turtle-scriptsblockgen_turtlelua-v020) for cobblestone and andesite in part 2 |
| Nether Quartz, String | 12, 15 | 1 quartz and the string for the gatherer **right at the start**, 7 quartz for the crafting wall |
| Gunpowder | 100 | the cannons, 1 for 400 blocks. About 70 are gone when the factory makes its own |
| Super Glue | a few | for the Schematicannons |
| Water and lava | one source of each, and a bucket | part 2 |
| Oak saplings, grass blocks, mud | 6, 25, 6 | part 2 and the sheep of part 3. Grass needs Silk Touch |
| Red sheep | 3 | part 3 |
| Pointed Dripstone, Obsidian, Netherrack | 60, 1, 4 | parts 3 and 4 |
| Dried Kelp, Polished Rose Quartz | 130, 20 | parts 3 and 4 |
| Kelp, Sugar Cane, Bamboo | 16, 16, 8 | the first plants, their harvest fills the plots |
| Blazes, caught with Empty Blaze Burners | 5, and 18 more | 1 for the brass, 4 for the first boiler. The other 18 only for the big boiler in part 8 |
| Inferium Seeds, wheat seeds | 4, 10 | part 4.2 |
| Slime Balls, Light Blue Dye, Glowstone Dust, Aluminium Ingots | 20, 16, 16, 16 | the first seeds in part 5. Slime balls from a swamp at night, or from dough and lime dye |

**What the gathering turtle gets.** Its lists contain all of this. Without that turtle you mine and craft it yourself.

| What | How much |
| :--- | :--- |
| Blocks of the spine and the yard | 306 stone bricks, 88 wired modems, 36 encased chain drives, 20 chests, 15 furnaces, 4 Schematicannons and small parts |
| Andesite Casings | 420, until the casing machine keeps up |
| Iron: ingots, plates | 80, 180 |
| Glass, Brass Sheets, Brass Casings, Golden Sheets | 100, 50, 8, 4 |
| Redstone, Coal, Oak Logs | 380, 200, 300 |
| Copper, Zinc, Gold Ingots | 80, 40, 20 |
| Dirt | 1,200: every crop field takes 68, and 68 more for its better soil |
| Crimsite, Asurine, Ochrum, Veridium, Diorite | 4 each, the generators copy them. They are not everywhere: when the turtle finds none, it asks you |
| Diamonds, Inferium Essence | 54, 270 |
| Prosperity Shards | 240 until the storage runs, 162 more for the Wood plants before the big boiler. See [Growing the crops in the pack](#growing-the-crops-in-the-pack-inferium-first-then-what-runs-short). With the default settings of the mods [60 are enough to start](#shards-start-with-60-add-the-rest-later) |

If something else is missing, wait for the machine that makes it. It is worth it: an earlier run that did not wait needed 1,200 casings, 4,500 glass and 430 diamonds from outside.

#### Shards: start with 60, add the rest later

Growth Accelerators are the only thing that needs many shards, and every field also grows without them, only about 8 times slower. So the print order has two kinds of steps, in the last column of `stages.tsv`: `base` is needed, `upgrade` can wait. The `_early` files leave the accelerators out. You put the first ones in by hand, and the upgrade prints add the rest.

| When | For | Shards |
| :--- | :--- | ---: |
| Part 2 | 7 accelerators under the saplings (3 cost 4 shards) | 12 |
| Part 4.2 | 12 accelerators under the first Inferium plants. Newer crops borrow them later | 16 |
| Part 4.2 | one Infusion Crystal | 4 |
| Parts 4.2 and 5 | the first seed of the other seven crops, 4 each | 28 |
| | **Start** | **60** |
| **Before the big boiler** (`8 001`) | both layers and the 17 middle plants of **Wood**, 136 accelerators | **184** |
| Upgrade, for each of the other 7 crop fields | first layer, 51 accelerators | 68 |
| Upgrade, for each of the other 7 crop fields | second layer and the 17 plants in the middle, 85 accelerators | 116 |
| Upgrade | Kelp, Sugar Cane, Bamboo | 24, 56, 88 |
| Upgrade | [Seed Reprocessor](modules.md#spare-seeds) for Wood, with 4 Soulium Dust from the Nether | 8 |

Every 3 accelerators also take 1 diamond and 6 Inferium Essence. Good order **with the default settings, where fields fill up from spare seeds** (for the pack see below): **Diamond** first (it pays the diamonds for all others), then **Wood**, then what runs short. Wood is the one upgrade that can't wait for ever: the big boiler burns about 13 charcoal a minute, and trees and a Wood field without accelerators make about 9. Aluminium comes last, its wire piles up anyway. The run of 22 December started with 850 shards. A start with 60 is worked out from the recipes and not played yet: expect parts 4.2 and 5 to take longer.

#### Growing the crops in the pack: Inferium first, then what runs short

> Tested on 27 December 2026 with the pack's recipes and settings, in the fields of a finished factory: 50 diamonds, 4 Inferium Seeds and 256 Inferium Essence at the start, everything else paid from the harvest. After 500 minutes at normal speed there were **57 diamonds** for the storage, which needs 47. Times count only while someone is near the fields.

In All the Mods 10 no field fills up by itself, you pay for every plant. What a seed costs depends on the tier of the crop:

| Crop | Tier | Inferium Essence for one seed | Uses of the Infusion Crystal | Prosperity Shards | Also |
|:---|---:|---:|---:|---:|:---|
| **Inferium** | 1 | 8 | – | **0** | a wheat seed |
| **Wood** | 1 | 4 | – | 4 | 4 logs |
| Light Blue Dye, Slime, Aluminium | 2 | 16 | 4 | 4 | 4 of the item |
| Redstone, Glowstone | 3 | 64 | 20 | 4 | 4 of the item |
| **Diamond** | 5 | **1,024** | 340 | 4 | 4 diamonds |

Put **two accelerators below every plant** (`y` −1 and −2 under the soil). They cost less than a second plant and do much more:

| For each plant | Shards (Inferium) | Harvests a minute |
|:---|---:|---:|
| no accelerator | 4 (0) | about 0.02 |
| 1 accelerator | 5.3 (1.3) | 0.15 |
| 2 accelerators, plants side by side | 6.7 (2.7) | 0.29 |
| **2 accelerators, in single rows** | 6.7 (2.7) | **0.53** |

**Plant in single rows and leave the row beside it empty.** The same crop on both sides makes a plant grow half as fast. That is Minecraft's own rule, and it costs nothing to avoid. A field has 9 rows. Use the 2nd, 4th, 6th and 8th, and begin with the two beside the middle and with the places away from the edge. That gives 32 places (`P` is planted first, `.` stays empty):

```
  .....
 PPPPPPP
.........
PPPPPPPPP
.... ....
PPPPPPPPP
.........
 PPPPPPP
  .....
```

So let the fields grow out of the Inferium field:

1. **Inferium is the stem.** Plant **12** in rows as soon as the field stands: 4 from the seeds you brought, 8 from the first 256 essence. They bring about 20 essence a minute.
2. **Then save the essence** while the cannons print floors 3 and 4. Don't plant more Inferium: more plants take the diamonds for their accelerators, and those are missing later.
3. **Every other crop starts small**, as soon as its field stands: 4 Wood, 2 of each of the others.
4. **Diamond as soon as its field stands: 7 plants** in one row. Each needs 1,024 essence and 4 diamonds for the seed. In the test there was enough for six at once and for the seventh 27 minutes later. Together they give about 25 diamonds an hour.
5. **After that plant what runs short:** is an item of a crop short and can you pay a seed? Two more plants of that crop. **Look one part ahead:** plants grow while the cannons print, so plant now what the next part needs.
6. **Wood up to 28 plants before the big boiler** (`8 001`). It needs about 8 harvests a minute. In rows that was enough: charcoal stayed at its target and Wood Essence piled up.

Leave the rest of the places empty. A field that already gives enough does not need more plants.

| Until | Shards, about | Diamonds from outside |
|:---|---:|---:|
| 12 Inferium, the first plants of the other crops, 7 Diamond plants | 205 | **50** |
| 28 Wood plants, ready for the big boiler | 400 | 0 |

**The clock of the test:** 12 Inferium at the start, the first six Diamond plants after 343 minutes with about 7,000 essence saved, 47 diamonds after about 480 minutes, 57 after 500. If the storage comes earlier for you, it waits for the diamonds and nothing breaks.

**What did not work:** 20 Inferium plants side by side, then Diamond, then more Inferium. After the same 500 minutes the 50 diamonds had become only 6 more.

**28 Diamond plants are not worth it:** the seeds alone would take about 28,700 Inferium Essence and 19 Infusion Crystals. One Diamond plant in a row gives a diamond about every 17 minutes.

**Shards without mining.** The pack has three ways. None of them is tried with this factory yet:

- **Productive Bees:** feed a Block of Prosperity (9 shards) to a Crystalline Bee and it becomes a Prosperity Bee. Its combs give 1 or 2 shards in a centrifuge, but only 3 times out of 10.
- **Occultism:** the Dimensional Mineshaft with an eldritch miner can bring Blocks of Prosperity.
- **Theurgy:** incubation makes a shard from Prosperity Sulfur, a mercury shard and mineral salt.

Prosperity Ore is also in the pack's mining dimension, between y 65 and 250. Crushed or enriched, one ore gives about 3 shards.

#### Keeping track

[`growth.lua`](scripts.md#growth-tracker-scriptsgrowthlua-v011) goes through this list with you, on a turtle from the first print and on the factory monitor from part 6. It shows the next print with its position and rotation, what to bring, what to do by hand and what to set, and which upgrades you can pay. With a Geo Scanner the turtle flies there and looks by itself whether a print is complete.

#### The cannon yard: prints that start by themselves

Nobody can press Play from a computer, but a cannon that is already running waits for its blocks. So you prepare up to four cannons in one visit, and a turtle brings the blocks while you do something else.

1. Print `brick_spine_early.nbt`, then `early_yard.nbt` right behind it. The yard stands north of the factory: chests, 15 furnaces, 4 cannons, and a computer cable into the spine. From there every early print brings its own piece of cable.
2. Put a turtle with a **Crafting Table** and a **Wireless Modem** in the yard and start [`growth_build.lua`](scripts.md#growth-builder-scriptsgrowth_buildlua-v035) on it.
3. For each cannon it tells you the file, position and rotation. Put in gunpowder and the Schematic, leave *Skip missing blocks* OFF, and press Play **twice**: the first time only loads.
4. The turtle empties the machines, feeds them, smelts, crafts and fills the cannons' chests. When a print is finished it ticks it off.

You still load the cannons, pour water and lava, plant, and right-click the modems. The turtle has a page for each of these.

> **How far this is tested:** all 155 base steps, twice from nothing with the recipes and crop rules of All the Mods 10 (27 December 2026). In the second build the blocks came out of the chests of the gathering turtle. A script played the person: it loaded the cannons, did the hand work and brought what is in the first table above. The area was kept loaded with nobody there. **Nobody has played it by hand yet**, and not all of the pack's about 450 mods were installed.

**Without a turtle**, use the same files and carry the goods yourself: empty the output chests (both halves of a double chest) and fill the input chests of what you need next. Feed the machines whose goods are short first. Washing crushed iron is the first source of redstone. In the plots with an arm (trees, wool, kelp, all crops) put a hopper and an andesite funnel where the Importer will come, and take them out again right before you print the storage lines of that floor in part 6.

1. **Part 2 — The Seed (Floor 1):** Print the spine, the yard, `f1_asurine`, `f1_stone`, `brick_stairs_first`, `f1_oak_log`, `f1_water_power` (`24` Large Water Wheels = `12,288 SU`), `f1_crimsite` and `f1_crushed_raw_iron`, all as `_early.nbt`. Cobblestone and andesite come from the [Block Generator Turtle](scripts.md#block-generator-turtle-scriptsblockgen_turtlelua-v020) until those plots stand. 16 coal last it about 40 minutes, later it burns the factory's charcoal.
   - **By hand after print:** pour water and lava in the generators and water wheels. Break the temporary redstone block beside an arm's clutch (`oak_log`, later wool, kelp and the crops) when all its saws, harvesters and glue are placed.
   - **`7` Inferium Growth Accelerators under the saplings** first of all: wood is what the next parts wait for.
2. **Part 3 — Floors 1 to 3, up to the boiler:** follow `stages.tsv` line by line: wool, planks and washed iron first (the washer is the first source of redstone), then andesite, iron sheets, kelp, charcoal, casings, alloy, sand, copper sheets, gravel, glass, stone, copper and brass. The glass of the bricks printed before the glass plot runs comes later with `f1_windows.nbt`, `f2_windows.nbt` and `f3_windows.nbt`.
   - The load before the boiler is about `10,400` of `12,288 SU`. Keep it below that: the boiler room itself draws `1,792 SU` while it starts.
   - `f3_brass_ingot` needs zinc ingots (craft them from nuggets) and charcoal in its burners.
3. **Part 4.1 (steam power) → 4.2 (brass age and the first crops):**
   - **Lighting the boiler (`f2_power_early.nbt`):** have 6 stacks of charcoal ready. If the wheels are overloaded, nothing turns, not even the pumps: stop machines (a redstone block or lever at the clutch of a plot) until less than `10,400 SU` are in use, pour the pools, light the 4 burners, and switch the machines on again when the steam engines turn (`77,824 SU`). Leave a few charcoal in your bag until the storage feeds the deployers.
   - **Inferium first, with a head start:** print `f2_inferium_essence_early.nbt`, plant 4 seeds, print `f2_inferium_essence_max_early.nbt` right after it (Supremium Farmland, `68` dirt), and put 12 Growth Accelerators under the first plants. More seeds: 8 essence and a wheat seed. With 36 accelerators, essence went from under 3 to about 18 a minute.
   - **Then Wood Essence**, the same way.
   - **Fill the fields from the harvest:** start each crop with 4 seeds (Diamond with **one**), and plant every seed that comes back. Harvested on Supremium Farmland with an accelerator below, one Diamond plant became 51 in about 2½ hours.
     **All the Mods 10:** nothing comes back but the plant itself. Buy every seed, in the order of [this list](#growing-the-crops-in-the-pack-inferium-first-then-what-runs-short): 12 Inferium in rows, 4 Wood, then save the essence for Diamond.
   - Dry farmland turns to dirt while the cannon works: pour the water, then print the plot once more.
   - The last rows of 4.2 are the windows, the empty slots and the outer walls. `f1_print_yard` is in the middle.
4. **Part 5 — Floor 4 and all crops:**
   - **`brick_empty_double_slot_row1_last_early.nbt` first.** It closes the gap at the end of row 1 on floor 3 and keeps the place free. The slime balls come from the Slime crop.
   - **Only with a slime chunk below `Y = 40`:** the slime farm, `f3_slime_ball_early.nbt`, goes into that place. Break the 4 lanterns on the floor first. Pour the 3 water sources opposite the Mechanical Drills, and place a **Carved Pumpkin** on the `4` `iron_block` T-body: `f3_slime_ball.nbt` leaves that block empty so that the Iron Golem appears when you place it.
   - **Then the crops**, each with its `_max_early` file right behind it (the soil), in the order Redstone, Glowstone, Diamond, Light Blue Dye, Slime, Aluminium. **Slime Essence** (`f1_slime_essence.nbt`) goes over `brick_empty_double_slot_row3_first.nbt`, not over two single empty slots: the wall between them would stay and block the crop.
   - **Growth Accelerators go to the Diamond plants first.** While you have no diamonds of your own, move some over from the Inferium field, one for every new Diamond plant. Then every field gets them, as an upgrade, but only below places where something grows.
     **All the Mods 10:** 2 plants of each crop are enough to begin with, but plant **Diamond first and up to 7**: it has to pay for the storage of part 6.
   - **The accelerator layers (upgrades):** the `_max` file of a crop holds two accelerators for every plant, also for the 17 tiles under the harvest arm. Print it with *Skip missing blocks*: what you don't have yet stays stone brick. Print the same file again when you have more, the arm can keep turning. After all crops stand, `stages.tsv` lists **Diamond** (it pays its 29 diamonds back in under half an hour), then **Wood**. That order is for the default settings. In All the Mods 10 [plant what runs short](#growing-the-crops-in-the-pack-inferium-first-then-what-runs-short) and put accelerators only below plants that are there. A field goes from about 8 harvests a minute with one layer to about 19 with two.
   - **The 17 bare tiles in the middle of each field** are where the arm stood while the plot was printed. Plant them by hand once it turns (in All the Mods 10 only in the Inferium field, the others stay partly empty).
   - Then silicon, the processors, the other machines of floors 3 and 4, walls and roof. Pour lava in the Dripstone Lava Farm (`22` cauldrons) and the Obsidian pipe inlets, and put a Stick in the upper deployers of `f4_clay`.
5. **Part 6 — Storage, control and `factory.lua` v0.7.1:**
   - **`f3_storage.nbt`** can be printed from the yard like everything before. The turtle makes all its blocks, the 3 Alternators on the crafting wall. It needs 47 Advanced Processors, that is 47 diamonds (9 essence each). Don't make anything else from diamonds meanwhile.
     **All the Mods 10:** the 7 Diamond plants of part 5 grow them in about 2½ hours. If you planted fewer, plant more or mine the rest.
   - **Disks:** craft two `64k_storage_disk` and one `4096b_fluid_storage_disk` (4 diamonds, about 45 redstone and 11 quartz each) and put them into the first two drives. You must hold a disk once, or it stores nothing: Refined Storage `2.0.9` gives it its identity only in a player's inventory. Make four more as soon as the program runs: the first two were full after two hours, and then most machines pause. With a full storage nearly every machine stops.
   - Set the priority of the External Storage on the Item Vault to `-1`, so that the vault fills last.
   - **Overflow valve:** pour the **lava source** under the piston-held cobblestone floor (beneath the Smart Chute pit in `Storage and control`), then move its **lever** on and off once.
   - **Storage lines (`f1..f4_storage_parts.nbt`):** these four files hold the storage and computer blocks that the early files left out. **Turn Protect Block Entities OFF for these four prints**: some of the new blocks go where the turtle's modems and cable stand. `growth_build` makes their blocks too: once every other print up to part 6 **stands**, the storage room included, it collects the material for **all four** in the yard (it shows *Storage lines: … % of the blocks*), and only then lets you load them. When all four stand, stop `growth_build`, its work is done.
     **Never print the lines before the storage room.** They take the place of the turtle's modems: from then on it can't feed the charcoal machine, and no storage is there to do it. In the test of 26 December 2026 the boiler was cold a few minutes later and the whole factory stood still. If that happens: [restart a dead factory](#restart-a-dead-factory). Do not print the old bricks again instead: in the plots with a turning arm the cannon would build a second arm into the first.
   - **One Stack Upgrade is needed right away**, in the Importer of the iron washer (`58, -1, 28` from the corner of the factory). It alone moves about 120 items a minute and the washer makes more, so its chests fill up and iron runs short everywhere.
   - **Set the fuel first, before anything else:** the Importer of Oak Log, the Exporters and Importers of Charcoal, and the four Charcoal Exporters below the boiler. Until they are set, the boiler lives on what lies in its deployers: 64 charcoal in each last about 85 minutes, so fill them up before you print the lines.
   - **Then set every other Exporter, Importer and Detector** ([`settings.md`](../schematics/1.21.1/factory/settings.md)): the cannon places them **empty**, and an empty Importer pours full barrels into the storage.
   - **Leave out the Regulator Upgrades and the other Stack Upgrades until `8 002`.** Each takes `16 FE/t`, together about `1,200`. The three alternators give only `810 FE/t`: with the upgrades in, the storage goes dark, and the program then learns wrong values while you link the slots.
   - **Brass funnels for the fans (by hand, 14 plots):** in every plot with fans (washing and smelting: iron nugget, copper, zinc and gold ingot, silicon, glass, smooth stone, charcoal, gunpowder, dried kelp, the three processors, and terracotta in part 7), break the andesite funnel beside the **input** chest and put a brass one there. An andesite funnel hands over single items, a brass one everything at once, and the fans do up to 16 items as fast as one. Iron nuggets went from about 200 to 560 a minute with the same power. The cannon doesn't do this for you, because it protects the old funnel.
   - **Set the target of the Advanced Processor to 16 at first** (its Detector, normally 64). Each one takes a diamond, and up to 64 it takes every diamond the field grows. Put it back to 64 when the Wood field has the plants it needs for part 8.
   - **All the Mods 10:** use the pack's names in filters and patterns, [the list is above](#in-all-the-mods-10--aeronautics). With them all 162 patterns and 76 machines worked right away in the test.
   - Load all **162** base crafting patterns from [`patterns.md`](../schematics/1.21.1/factory/patterns.md) into the `18` Autocrafters of floor 3 (`l = 1..2`), after linking the slots, and put an `Autocrafting Upgrade` into every Exporter whose ingredient is crafted by the storage.
   - Right-click all **Wired Modems** along the CC network until each turns red, turn on **RS Bridge**, and install [`scripts/factory.lua`](../scripts/factory.lua) as `startup.lua` on the Storage room Advanced Computer facing the `8×6` monitor (`82×40` at `SCALE = 1`):
     ```lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/factory.lua startup.lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth.lua
     wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_data.lua
     reboot
     ```
   - Open `Setup` on the monitor (or run `auto_detect`) so `factory.lua` links every slot, speed/stress monitor, redstone relay, RS Bridge, and Overflow Valve. (Note: `factory.lua` `v0.6.1` refuses to auto-bind an Overflow Valve relay while unrelated module relays are still unlinked — bind the Overflow relay in **Doctor → Overflow** if setting up incrementally.)
   - If a unit is linked wrongly (marked `#`, or it is said to need 32,768 SU), start the linking again from the beginning: stop the program, delete the file `.factory` on the computer, start it, and right-click the modems in order.
   - **Upgrades, whenever you have shards:** print the `_max` file of Wood once more for its **Seed Reprocessor** (not in All the Mods 10, there are no spare seeds for it) and set its two Exporters and its Detector ([`settings.md`](../schematics/1.21.1/factory/settings.md)). Then the accelerators of Redstone, Slime, Inferium, Glowstone, Light Blue Dye and Aluminium (their `_max` files again), of Sugar Cane (`f1_accelerators.nbt`) and of Kelp (`f2_accelerators.nbt`). They can all wait until the 47 processors are made.
6. **Part 7 — Bamboo:** `f1_bamboo.nbt` (16 RPM saw arm). Its 66 accelerators are an upgrade: put later ones in by hand, because this file must not be printed again. If you print it before you have them, turn *Skip missing blocks* ON, or the cannon waits for them. All the other plots of the old part 7 come earlier now.
7. **Part 8 — Max Ontogenesis (`f2_power_max`, `f3_storage_max`, Supremium Farmland, Diamond Block Generators):** `8 001` and `8 002` are base steps, everything after them is an upgrade.
   - **While you collect the material for parts 7 and 8, switch off the machines that eat it:** tap *Copper Wire* and *Precision Mechanism* on the monitor and press **Off**. They took every copper sheet and every plank. Switch them on again afterwards.
   - **The Wood field needs its two accelerator layers before `8 001`.** On 26 December 2026 the big boiler was lit without them: its feeders ran down and would have been empty a few minutes later. With the two layers they were full again within three minutes, and the storage kept its 512 charcoal.
     **All the Mods 10:** 28 Wood plants with two accelerators each instead of the full field, about 160 shards for the 24 new ones. In single rows first. Put the accelerators in by hand below the plants: the print would put them below every place.
   - **First (`8 001`):** **Wrench/dismantle the old `f2_power.nbt` boiler machinery first** (`65` old blocks are omitted in `f2_power_max.nbt`, `42` block entities change, and updating `encased_chain_drive` in place leaves Create's rotation graph disconnected), then print `f2_power_max.nbt` (`18` Steam Engines across two `3×3×4` Level-9 boilers = `294,912 SU`, `307,200 SU` total), pour the 12 new boiler water pools, set all `18` bottom Charcoal Exporters (`minecraft:charcoal`, always-active), put 32 Charcoal into each of the 18 deployers by hand (`576` together, about 40 minutes), pour the pools and light the burners. Both boilers were at full heat (`ActiveHeat: 9`) within a minute. If the capacity stays near `258,000 SU`, one of the six pumps is dry: break it and put it back **facing the same way**, with its arrow towards the boiler.
   - **Second (`8 002`):** Print `f3_storage_max.nbt` in place with **Protect Block Entities ON** (`36` Autocrafters total, `12` Disk Drives total, `7` RS Controllers, `15` Alternators = `5,130 FE/t`, Autocrafter Manager & Monitor — un-browns Floor 4 IE automation immediately), right-click the 19 new wired modems, load the `12` Part 8 overflow patterns (`slots 162..173` in [`patterns.md`](../schematics/1.21.1/factory/patterns.md)), put `4× Speed Upgrade` in all `36` Autocrafters, and hold newly crafted `64k_storage_disk` / `4096b_fluid_storage_disk` items once in player inventory before inserting into Drives 5–12 (or keep empty Drive Exporters off until ready). Keep `4` spare Cobblestone and `1` Sticky Piston in the cannon's chest: the floor of the Overflow Valve can move while it prints, and then the cannon wants its parts again. **Now put in the Regulator Upgrades (`63`) and Stack Upgrades (`14`)** you left out in part 6. The Speed Upgrades (`144`, each about 5 Quartz Enriched Iron) can wait; the run of 22 December did without them.
   - **Second lanes (`8 010..018`):** Print the nine `_max` files for the four ore crushers, quartz, stripped logs, gravel, copper sheets and aluminium plates over the running plots. Saws, presses and mills work item by item, so only a second lane makes them faster. The new Exporters and Detectors are in [`settings.md`](../schematics/1.21.1/factory/settings.md).
   - **Third (`8 200..300`):** The 41 Diamond Block Generators take about 250 diamonds, 6 hours of the Diamond field. They are only faster, nothing waits for them. Break the old `41` generator blocks by hand, each plot when you print it, then print the 11 cobblegen upgrades (`Cobblestone` through `Mud`), and put a `Stack Upgrade` in each of their Importers. **Leave Protect Block Entities ON.** With it off the generators do get replaced, but so do the Wired Modems (they come back switched off, and the program loses the plot) and the network cable under a display. Where the lava is gone afterwards, pour it again.
   - Have plain **Dirt** ready for the farmland (the cannon asks for dirt), and never print `f1_oak_log.nbt`, `f1_bamboo.nbt`, `f2_kelp.nbt` or a base crop file again while its arm turns: the cannon builds a second arm inside the first. The `_max` crop files leave out the arm, its bearing and the redstone block that stops it, so the arm keeps turning while you print.
   - **Fourth, module displays (`8 401..404`):** Print `f1..f4_slot_signs_max.nbt`. Every slot gets a 2 × 1 display at eye height on the left wall, with its modem below. Start `factory`, open **Connect slots**, select the **first** slot, and right-click the display modems in walking order: each one takes the next slot by itself. The free slots get one too. Print the displays last: a plot printed again later can take out the cable under its display, and then that display stays dark and shifts all that follow in the walk.
   - Run **Rescan / Setup** in `factory.lua` so all 74 modules + Overflow Valve + Storage Doctor (`Storage`, `Overflow`, `Patterns`, `Auto-Stock`, `Rules`) are active.
   - Before you leave the factory alone, set **Doctor → Overflow → Auto-dump above** to `75%` and the dump size to `1024`. It burns the largest stock when the storage gets that full. Without it the by-products fill every disk within about a day, and then no wood fits in for the boiler.

### Restart a dead factory

When the boiler has gone out, the water wheels alone (`12,288 SU`) can't turn all the machines, so nothing moves, not even the deployers that feed the burners. Take the load off for a moment:

1. Break these three blocks (counted from the corner of the factory, `y` 0 is the ground floor): the Encased Chain Drives in the shaft at `36, -1, 30` and `36, 9, 30`, and the vertical Shaft at `35, 17, 22`. That cuts off rows 3 and 4 of floors 1 and 2 and everything above. About `10,400 SU` are left.
2. Put charcoal into the four deployers of the boiler, a full stack each if you have it. The burners light within seconds.
3. Wait until the monitor or a Stressometer shows `77,824 SU`, then put the three blocks back the way they were.
4. Find out why the charcoal ran out before you leave: wood, the charcoal machine, or a filter that is not set.

Tested on 26 December 2026 with the small boiler of part 4.1.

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
   - **Left out:** the 144 Speed Upgrades.

11. **Fifth independent run, built by the turtle (26 December 2026, `OX=-64, Y0=-60, OZ=0`, `factory.lua` `v0.7.1`):** Parts 2 → 8, all `155` base steps. Four cannons and `growth_build.lua` printed parts 2 to 6, a script did the hand work and placed what came from outside. The bamboo, the big boiler and the larger storage were paid from the storage. No accelerators until part 8.
   - **At the end:** `78` units linked, `174` patterns, `271,000 / 307,200 SU`, `11` disks, storage energy steady at `1,060 FE/t`.
   - **Found and fixed:** without the Wood accelerators the big boiler ran out of charcoal (they come before `8 001` now); the iron washer needs its Stack Upgrade at once; Copper Wire and Precision Mechanism took the material for parts 7 and 8; one of the six boiler pumps stayed dry until it was taken out and put back.
   - **More than a player would have:** 945 casings from outside, mostly because of mistakes in the script. The disks got their identity from a script and not from a player's hand, and the shards for the Wood accelerators were not mined.
12. **The finished factory of run 5 with the versions and settings of All the Mods 10 – Aeronautics** (NeoForge 21.1.268, CC:Tweaked 1.123.0, Advanced Peripherals 0.8.2a, AllTheOres, Mekanism, Applied Energistics 2, Almost Unified and the pack's configs, but **not** all of its about 450 mods): the factory started by itself with all `78` units. With the old names in the filters the renamed items piled up unused. After changing `22` filters and `30` patterns everything ran again, also after a server restart. `131` of `170` patterns were crafted, the other `39` only lacked raw material. The Geo Scanner turtle scans. The build from nothing and the crops without spare seeds followed in run 13.
13. **Sixth and seventh independent run, from nothing with the versions, recipes and crop rules of the pack (26 and 27 December 2026):** Parts 2 → 8, all `155` base steps, without the slime farm. In the seventh run the four cannons and `growth_build.lua` printed parts 2 to 6 with blocks that `growth_gather.lua` had mined, felled and crafted in normal terrain. Bamboo, the big boiler and the larger storage were paid from the storage.
   - **At the end:** `77` units linked, `264,000 / 307,200 SU`, `9` disks. `151` early prints and the larger storage were compared with their files: no block was missing.
   - **Crops:** 54 diamonds, 4 Inferium Seeds and 270 Inferium Essence were enough for 12 Inferium and 7 Diamond plants, and those grew the diamonds for the storage room. 28 Wood plants in rows feed the big boiler.
   - **Found and fixed:** the boiler went out 80 minutes after the storage lines, because its fuel filters were not set and its deployers not filled first ([Restart a dead factory](#restart-a-dead-factory) got it going again); a cannon hung after a server restart; the turtle waited for lost blocks for ever; the first two disks were full after two hours; the gatherer's list was too short.
   - **More than a player would have:** the gatherer's list lacked 100 casings, 460 dirt, 64 glass, 64 iron plates and 20 brass sheets, which were put in and are on its list now. Water, lava, plants and settings were placed by commands. The 162 shards for the Wood plants were counted and not mined.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md) · **Ontogenesis & Handover**
