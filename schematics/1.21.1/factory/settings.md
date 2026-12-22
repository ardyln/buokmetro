# What to set in the storage blocks

The Schematicannon places Refined Storage blocks empty. This is what each Exporter, Importer and Detector needs, in printing order. Without it a module stands still.

- **Position** is counted from the corner of the factory: `dx` and `dz` as in `stages.tsv`, `y` up from the ground floor (`Y0`).
- **Exporter:** put the item in the first filter slot. *Redstone mode High* only where it says so: that one stands beside the Detector.
- **Detector:** the item, then the mode and the number.
- **Autocrafting Upgrade** only does something once its pattern is in an Autocrafter ([patterns.md](patterns.md)).
- The Regulator Upgrade is told its item and its number by right-clicking with it in the hand.

267 blocks in all.

## Part 2

**Asurine** · `f1_asurine.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 32, +2, 55 | **asurine** · Under 4,096 |
| Importer | 31, +2, 55 | redstone mode High |
| Detector | 32, +2, 56 | **asurine** · Under 4,096 |
| Importer | 31, +2, 56 | redstone mode High |
| Detector | 32, +2, 57 | **asurine** · Under 4,096 |
| Importer | 31, +2, 57 | redstone mode High |
| Detector | 32, +2, 58 | **asurine** · Under 4,096 |
| Importer | 31, +2, 58 | redstone mode High |

**Oak Log** · `f1_oak_log.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 39, +0, 7 | redstone mode High |
| Detector | 39, +0, 8 | **oak log** · Under 1,000,000,000 (always on) |

**Red Wool** · `f1_red_wool.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 37, +0, 20 | **red wool** · Above 1,000,000,000 (never on) |
| Exporter | 40, +2, 24 | **shears** |
| Exporter | 40, +2, 26 | **shears** |
| Exporter | 40, +2, 28 | **shears** |

**Smooth Stone** · `f1_smooth_stone.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +0, 52 | **stone** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 41, +0, 52 | **stone** · Above 64 |
| Importer | 40, -1, 60 | Stack Upgrade |

**Crimsite** · `f1_crimsite.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 23, +2, 23 | **crimsite** · Under 4,096 |
| Importer | 22, +2, 23 | redstone mode High |
| Detector | 23, +2, 24 | **crimsite** · Under 4,096 |
| Importer | 22, +2, 24 | redstone mode High |
| Detector | 23, +2, 25 | **crimsite** · Under 4,096 |
| Importer | 22, +2, 25 | redstone mode High |
| Detector | 23, +2, 26 | **crimsite** · Under 4,096 |
| Importer | 22, +2, 26 | redstone mode High |

**Stone** · `f1_stone.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 20, +2, 55 | **stone** · Under 4,096 |
| Importer | 21, +2, 55 | redstone mode High |
| Detector | 20, +2, 56 | **stone** · Under 4,096 |
| Importer | 21, +2, 56 | redstone mode High |
| Detector | 20, +2, 57 | **stone** · Under 4,096 |
| Importer | 21, +2, 57 | redstone mode High |
| Detector | 20, +2, 58 | **stone** · Under 4,096 |
| Importer | 21, +2, 58 | redstone mode High |

**Gunpowder** · `f1_gunpowder.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 49, +0, 52 | **crushed raw zinc** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 50, +0, 52 | **crushed raw zinc** · Above 16 |
| Importer | 49, -1, 60 | Stack Upgrade |

**Oak Planks** · `f1_oak_planks.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 49, +0, 20 | **stripped oak log** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 50, +0, 20 | **oak planks** · Under 256 |

**Cobblestone** · `f1_cobblestone.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 14, +2, 55 | **cobblestone** · Under 4,096 |
| Importer | 13, +2, 55 | redstone mode High |
| Detector | 14, +2, 56 | **cobblestone** · Under 4,096 |
| Importer | 13, +2, 56 | redstone mode High |
| Detector | 14, +2, 57 | **cobblestone** · Under 4,096 |
| Importer | 13, +2, 57 | redstone mode High |
| Detector | 14, +2, 58 | **cobblestone** · Under 4,096 |
| Importer | 13, +2, 58 | redstone mode High |

**Stripped Oak Log** · `f1_stripped_oak_log.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 13, +0, 20 | **oak log** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 14, +0, 20 | **oak log** · Under 1,000,000,000 (always on) |

**Crushed Raw Iron** · `f1_crushed_raw_iron.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 59, +3, 8 | **crimsite** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 58, +3, 8 | **crimsite** · Above 0 |

**Iron Nugget, Redstone** · `f1_iron_nugget.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 58, +0, 20 | **crushed raw iron** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 59, +0, 20 | **crushed raw iron** · Above 0 |
| Importer | 58, -1, 28 | Stack Upgrade |

**Stone Bricks** · `f1_stone_bricks.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 58, +0, 52 | **stone** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 59, +0, 52 | **stone** · Above 64 |

**Crushed Raw Zinc** · `f1_crushed_raw_zinc.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 4, +3, 23 | **asurine** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 5, +3, 23 | **asurine** · Above 16 |

**String** · `f1_string.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 4, +0, 52 | **red wool** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 5, +0, 52 | **red wool** · Above 16 |

## Part 3

**Andesite Alloy** · `f2_andesite_alloy.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 13, +10, 20 | **andesite** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 14, +10, 20 | **andesite** · Above 0 |
| Exporter | 14, +10, 24 | **iron nugget** · Regulator Upgrade set to 8 |

**Iron Sheet** · `f2_iron_sheet.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +10, 20 | **iron ingot** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 41, +10, 20 | **iron nugget** · Above 1,024 |

**Andesite** · `f2_andesite.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 23, +12, 23 | **andesite** · Under 4,096 |
| Importer | 22, +12, 23 | redstone mode High |
| Detector | 23, +12, 24 | **andesite** · Under 4,096 |
| Importer | 22, +12, 24 | redstone mode High |
| Detector | 23, +12, 25 | **andesite** · Under 4,096 |
| Importer | 22, +12, 25 | redstone mode High |
| Detector | 23, +12, 26 | **andesite** · Under 4,096 |
| Importer | 22, +12, 26 | redstone mode High |

**Kelp** · `f2_kelp.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 51, +12, 30 | redstone mode High |
| Detector | 51, +12, 29 | **kelp** · Under 1,000,000,000 (always on) |

**Andesite Casing** · `f2_andesite_casing.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 31, +10, 52 | **stripped oak log** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 32, +10, 52 | **stripped oak log** · Above 16 |
| Exporter | 31, +12, 56 | **andesite alloy** · Regulator Upgrade set to 8 |

**Sand** · `f2_sand.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 41, +13, 8 | **gravel** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 40, +13, 8 | **gravel** · Above 0 |

**Dried Kelp** · `f2_dried_kelp.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 22, +10, 52 | **kelp** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 23, +10, 52 | **kelp** · Above 0 |
| Importer | 22, +9, 60 | Stack Upgrade |

**Glass** · `f2_glass.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 13, +10, 52 | **sand** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 14, +10, 52 | **sand** · Above 16 |
| Importer | 13, +9, 60 | Stack Upgrade |

**Shaft** · `f2_shaft.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 58, +10, 20 | **andesite alloy** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 59, +10, 20 | **andesite alloy** · Above 16 |

**Gravel** · `f2_gravel.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 4, +10, 20 | **cobblestone** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 5, +10, 20 | **cobblestone** · Above 0 |

## Part 4

**Crushed Raw Copper** · `f2_crushed_raw_copper.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 50, +13, 8 | **veridium** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 49, +13, 8 | **veridium** · Above 0 |

**Copper Ingot** · `f2_copper_ingot.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +10, 52 | **crushed raw copper** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 41, +10, 52 | **crushed raw copper** · Above 0 |
| Importer | 40, +9, 60 | Stack Upgrade |

**Copper Sheet** · `f3_copper_sheet.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +20, 20 | **copper ingot** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 41, +20, 20 | **copper ingot** · Above 16 |

**Veridium** · `f2_veridium.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 5, +12, 55 | **veridium** · Under 4,096 |
| Importer | 4, +12, 55 | redstone mode High |
| Detector | 5, +12, 56 | **veridium** · Under 4,096 |
| Importer | 4, +12, 56 | redstone mode High |
| Detector | 5, +12, 57 | **veridium** · Under 4,096 |
| Importer | 4, +12, 57 | redstone mode High |
| Detector | 5, +12, 58 | **veridium** · Under 4,096 |
| Importer | 4, +12, 58 | redstone mode High |

**Ochrum** · `f3_ochrum.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 32, +22, 55 | **ochrum** · Under 4,096 |
| Importer | 31, +22, 55 | redstone mode High |
| Detector | 32, +22, 56 | **ochrum** · Under 4,096 |
| Importer | 31, +22, 56 | redstone mode High |
| Detector | 32, +22, 57 | **ochrum** · Under 4,096 |
| Importer | 31, +22, 57 | redstone mode High |
| Detector | 32, +22, 58 | **ochrum** · Under 4,096 |
| Importer | 31, +22, 58 | redstone mode High |

**Crushed Raw Gold, Electrum Nugget** · `f3_crushed_raw_gold.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 41, +23, 8 | **ochrum** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 40, +23, 8 | **ochrum** · Above 0 |

**Gold Ingot** · `f3_gold_ingot.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +20, 52 | **crushed raw gold** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 41, +20, 52 | **crushed raw gold** · Above 0 |
| Importer | 40, +19, 60 | Stack Upgrade |

## Part 5

**Improved Processor** · `f3_improved_processor.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 41, +20, 43 | **raw improved processor** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 40, +20, 43 | **improved processor** · Under 256 |
| Importer | 41, +19, 35 | Stack Upgrade |

**Advanced Processor** · `f3_advanced_processor.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 50, +20, 43 | **raw advanced processor** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 49, +20, 43 | **advanced processor** · Under 256 |
| Importer | 50, +19, 35 | Stack Upgrade |

**Silicon** · `f3_silicon.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 49, +20, 52 | **quartz** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 50, +20, 52 | **quartz** · Above 64 |
| Importer | 49, +19, 60 | Stack Upgrade |

**Slimeball** · `f3_slime_ball.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 62, +20, 11 | **slime ball** · Above 1,000,000,000 (never on) |

**Basic Processor** · `f3_basic_processor.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 58, +20, 52 | **raw basic processor** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 59, +20, 52 | **basic processor** · Under 256 |
| Importer | 58, +19, 60 | Stack Upgrade |

**Copper Wire** · `f3_copper_wire.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 59, +20, 43 | **copper sheet** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 58, +20, 43 | **copper sheet** · Above 0 |

**Iron Rod** · `f3_iron_rod.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 4, +20, 52 | **iron ingot** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 5, +20, 52 | **iron nugget** · Above 1,024 |

## Part 7

**Wood Essence** · `f2_wood_essence.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 3, +10, 39 | redstone mode High |
| Detector | 3, +10, 40 | **wood essence** · Under 1,000,000,000 (always on) |

**Lava** · `f4_lava_bucket.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 35, +30, 11 | **lava** · Above 1,000,000,000 (never on) |

**Redstone Essence** · `f4_redstone_essence.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 3, +30, 7 | redstone mode High |
| Detector | 3, +30, 8 | **redstone essence** · Under 1,000,000,000 (always on) |

**Glowstone Dust** · `f4_glowstone_dust.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 51, +30, 24 | redstone mode High |
| Detector | 51, +30, 23 | **glowstone essence** · Under 1,000,000,000 (always on) |

**Light Blue Dye** · `f4_light_blue_dye.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 39, +30, 7 | redstone mode High |
| Detector | 39, +30, 8 | **dye essence** · Under 1,000,000,000 (always on) |

**Stone Slab** · `f4_stone_slab.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 40, +30, 52 | **stone** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 41, +30, 52 | **stone** · Above 64 |

**Terracotta** · `f4_terracotta.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 41, +30, 43 | **clay** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 40, +30, 43 | **clay ball** · Above 0 |
| Importer | 41, +29, 35 | Stack Upgrade |

**Train Casing** · `f3_railway_casing.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 23, +20, 43 | **brass casing** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 22, +20, 43 | **brass casing** · Above 16 |
| Exporter | 23, +22, 39 | **sturdy sheet** · Regulator Upgrade set to 8 |

**Clay** · `f4_clay.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 26, +30, 43 | **clay** · Above 1,000,000,000 (never on) |
| Exporter | 25, +32, 40 | **mud** |
| Exporter | 25, +32, 39 | **mud** |
| Exporter | 25, +32, 38 | **mud** |
| Exporter | 25, +32, 37 | **mud** |
| Exporter | 25, +32, 36 | **mud** |
| Exporter | 25, +32, 35 | **mud** |

**Diamond** · `f4_diamond.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 33, +30, 56 | redstone mode High |
| Detector | 33, +30, 55 | **diamond essence** · Under 1,000,000,000 (always on) |

**Aluminium Plate** · `f4_plate_aluminum.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 50, +30, 43 | **ingot aluminum** · redstone mode High · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Detector | 49, +30, 43 | **aluminum essence** · Above 0 |

**Stone Brick Stairs** · `f4_stone_brick_stairs.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 49, +30, 52 | **stone bricks** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 50, +30, 52 | **stone bricks** · Above 0 |

**Powdered Obsidian** · `f3_powdered_obsidian.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 14, +23, 40 | **obsidian** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 13, +23, 40 | **obsidian** · Above 0 |

**Sturdy Sheet** · `f4_sturdy_sheet.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 14, +30, 43 | **powdered obsidian** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 13, +30, 43 | **powdered obsidian** · Above 0 |
| Exporter | 14, +32, 40 | **lava** · Regulator Upgrade set to 8 |

**Cut Asurine** · `f4_cut_asurine.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 58, +30, 52 | **asurine** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 59, +30, 52 | **asurine** · Above 16 |

**Precision Mechanism** · `f4_precision_mechanism.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 55, +30, 7 | **golden sheet** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 55, +30, 8 | **oak planks** · Above 64 |
| Exporter | 59, +32, 8 | **cogwheel** · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Exporter | 59, +32, 7 | **large cogwheel** · Regulator Upgrade set to 8, Autocrafting Upgrade |
| Exporter | 59, +32, 6 | **iron nugget** · Regulator Upgrade set to 8 |

**Aluminium Wire** · `f4_wire_aluminum.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 59, +30, 43 | **plate aluminum** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 58, +30, 43 | **plate aluminum** · Above 0 |

**Mud** · `f4_mud.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 59, +32, 23 | **mud** · Under 4,096 |
| Importer | 58, +32, 23 | redstone mode High |
| Detector | 59, +32, 24 | **mud** · Under 4,096 |
| Importer | 58, +32, 24 | redstone mode High |
| Detector | 59, +32, 25 | **mud** · Under 4,096 |
| Importer | 58, +32, 25 | redstone mode High |
| Detector | 59, +32, 26 | **mud** · Under 4,096 |
| Importer | 58, +32, 26 | redstone mode High |

**Slime Essence** · `f1_slime_essence.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 39, +0, 39 | redstone mode High |
| Detector | 39, +0, 40 | **slime essence** · Under 1,000,000,000 (always on) |

**Bamboo** · `f1_bamboo.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 3, +1, 39 | redstone mode High |
| Detector | 3, +1, 40 | **bamboo** · Under 1,000,000,000 (always on) |

**Obsidian** · `f3_obsidian.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Detector | 5, +22, 40 | **obsidian** · Under 4,096 |
| Importer | 6, +22, 40 | redstone mode High |

**Aluminium Ingot** · `f4_ingot_aluminum.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 15, +30, 24 | redstone mode High |
| Detector | 15, +30, 23 | **aluminum essence** · Under 1,000,000,000 (always on) |

**Train Track** · `f4_track.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 5, +30, 43 | **stone slab** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 4, +30, 43 | **sturdy sheet** · Above 16 |
| Exporter | 5, +32, 40 | **iron nugget** · Regulator Upgrade set to 8 |
| Exporter | 5, +32, 39 | **iron nugget** · Regulator Upgrade set to 8 |

## Part 8

**Steam power** · `f2_power_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 34, +10, 9 | **charcoal** |
| Exporter | 34, +10, 8 | **charcoal** |
| Exporter | 34, +10, 7 | **charcoal** |
| Exporter | 28, +10, 9 | **charcoal** |
| Exporter | 28, +10, 8 | **charcoal** |
| Exporter | 28, +10, 7 | **charcoal** |
| Exporter | 26, +10, 9 | **charcoal** |
| Exporter | 26, +10, 8 | **charcoal** |
| Exporter | 26, +10, 7 | **charcoal** |
| Exporter | 20, +10, 9 | **charcoal** |
| Exporter | 20, +10, 8 | **charcoal** |
| Exporter | 20, +10, 7 | **charcoal** |
| Exporter | 32, +9, 9 | **charcoal** |
| Exporter | 32, +9, 8 | **charcoal** |
| Exporter | 32, +9, 7 | **charcoal** |
| Exporter | 24, +9, 9 | **charcoal** |
| Exporter | 24, +9, 8 | **charcoal** |
| Exporter | 24, +9, 7 | **charcoal** |

**Crushed Raw Iron** · `f1_crushed_raw_iron_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 59, +3, 5 | **crimsite** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 58, +3, 5 | **crimsite** · Above 0 |

**Crushed Raw Copper** · `f2_crushed_raw_copper_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 50, +13, 5 | **veridium** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 49, +13, 5 | **veridium** · Above 0 |

**Crushed Raw Zinc** · `f1_crushed_raw_zinc_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 4, +3, 26 | **asurine** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 5, +3, 26 | **asurine** · Above 16 |

**Crushed Raw Gold, Electrum Nugget** · `f3_crushed_raw_gold_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 41, +23, 5 | **ochrum** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 40, +23, 5 | **ochrum** · Above 0 |

**Nether Quartz** · `f2_quartz_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 59, +13, 5 | **diorite** · redstone mode High · Regulator Upgrade set to 8 |
| Detector | 58, +13, 5 | **diorite** · Above 0 |

**Cobblestone** · `f1_cobblestone_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 13, +2, 55 | redstone mode High · Stack Upgrade |
| Importer | 13, +2, 56 | redstone mode High · Stack Upgrade |
| Importer | 13, +2, 57 | redstone mode High · Stack Upgrade |
| Importer | 13, +2, 58 | redstone mode High · Stack Upgrade |

**Stone** · `f1_stone_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 21, +2, 55 | redstone mode High · Stack Upgrade |
| Importer | 21, +2, 56 | redstone mode High · Stack Upgrade |
| Importer | 21, +2, 57 | redstone mode High · Stack Upgrade |
| Importer | 21, +2, 58 | redstone mode High · Stack Upgrade |

**Crimsite** · `f1_crimsite_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 22, +2, 23 | redstone mode High · Stack Upgrade |
| Importer | 22, +2, 24 | redstone mode High · Stack Upgrade |
| Importer | 22, +2, 25 | redstone mode High · Stack Upgrade |
| Importer | 22, +2, 26 | redstone mode High · Stack Upgrade |

**Asurine** · `f1_asurine_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 31, +2, 55 | redstone mode High · Stack Upgrade |
| Importer | 31, +2, 56 | redstone mode High · Stack Upgrade |
| Importer | 31, +2, 57 | redstone mode High · Stack Upgrade |
| Importer | 31, +2, 58 | redstone mode High · Stack Upgrade |

**Andesite** · `f2_andesite_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 22, +12, 23 | redstone mode High · Stack Upgrade |
| Importer | 22, +12, 24 | redstone mode High · Stack Upgrade |
| Importer | 22, +12, 25 | redstone mode High · Stack Upgrade |
| Importer | 22, +12, 26 | redstone mode High · Stack Upgrade |

**Veridium** · `f2_veridium_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 4, +12, 55 | redstone mode High · Stack Upgrade |
| Importer | 4, +12, 56 | redstone mode High · Stack Upgrade |
| Importer | 4, +12, 57 | redstone mode High · Stack Upgrade |
| Importer | 4, +12, 58 | redstone mode High · Stack Upgrade |

**Diorite** · `f2_diorite_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 58, +12, 55 | redstone mode High · Stack Upgrade |
| Importer | 58, +12, 56 | redstone mode High · Stack Upgrade |
| Importer | 58, +12, 57 | redstone mode High · Stack Upgrade |
| Importer | 58, +12, 58 | redstone mode High · Stack Upgrade |

**Netherrack** · `f2_netherrack_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 59, +12, 40 | redstone mode High · Stack Upgrade |
| Importer | 59, +12, 39 | redstone mode High · Stack Upgrade |
| Importer | 59, +12, 38 | redstone mode High · Stack Upgrade |
| Importer | 59, +12, 37 | redstone mode High · Stack Upgrade |

**Ochrum** · `f3_ochrum_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 31, +22, 55 | redstone mode High · Stack Upgrade |
| Importer | 31, +22, 56 | redstone mode High · Stack Upgrade |
| Importer | 31, +22, 57 | redstone mode High · Stack Upgrade |
| Importer | 31, +22, 58 | redstone mode High · Stack Upgrade |

**Obsidian** · `f3_obsidian_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 6, +22, 40 | redstone mode High · Stack Upgrade |

**Mud** · `f4_mud_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 58, +32, 23 | redstone mode High · Stack Upgrade |
| Importer | 58, +32, 24 | redstone mode High · Stack Upgrade |
| Importer | 58, +32, 25 | redstone mode High · Stack Upgrade |
| Importer | 58, +32, 26 | redstone mode High · Stack Upgrade |
