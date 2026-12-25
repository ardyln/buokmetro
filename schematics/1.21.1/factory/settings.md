# What to set in the storage blocks

The Schematicannon places Refined Storage blocks empty. This is what each Exporter, Importer and Detector needs, in printing order. Without it a module stands still.

- **Position** is counted from the corner of the factory: `dx` and `dz` as in `stages.tsv`, `y` up from the ground floor (`Y0`).
- **Exporter:** put the item in the first filter slot. *Redstone mode High* only where it says so: that one stands beside the Detector.
- **Detector:** the item, then the mode and the number.
- **Autocrafting Upgrade** only does something once its pattern is in an Autocrafter ([patterns.md](patterns.md)).
- The Regulator Upgrade is told its item and its number by right-clicking with it in the hand.

74 blocks in all.

## Part 6

**Wood Essence** · `f2_wood_essence_max.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Exporter | 1, +11, 44 | **wood seeds** · redstone mode High |
| Detector | 2, +11, 44 | **wood seeds** · Above 64 |
| Exporter | 1, +10, 43 | **charcoal** |

## Part 7

**Bamboo** · `f1_bamboo.nbt`

| Block | dx, y, dz | Set |
|---|---|---|
| Importer | 3, +1, 39 | redstone mode High |
| Detector | 3, +1, 40 | **bamboo** · Under 1,000,000,000 (always on) |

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
