# Refined Storage 2 Autocrafting Patterns

All crafting patterns loaded into `Storage and control` on Floor 3 (`162` slots in Part 6 + `12` Part 8 overflow slots = `174` total).

- **Part 6 (`162` patterns):** Load into the bottom two rows (`l = 1..2`) of the 9×2 Autocrafter bank (slots `0..161`).
- **Part 8 (`12` patterns):** Load into row `l = 3` (`max` upgrade, slots `162..173`). Install `4× Speed Upgrade` in all 36 Autocrafters.
- **In All the Mods 10** some items have another name: see the [list](../../../docs/ontogenesis.md#in-all-the-mods-10--aeronautics).
- **Exporter Autocrafting Upgrades:** Any machine Exporter requesting a craftable item below needs an `Autocrafting Upgrade`.

## Part 6 — Base Autocrafting Bank (`162` patterns)

| # | Result | Pattern (3×3 row-major) |
|---|---|---|
| 1 | `minecraft:iron_ingot` | [`minecraft:iron_nugget`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] / [`minecraft:iron_nugget`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] / [`minecraft:iron_nugget`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] |
| 2 | `minecraft:shears` | [·, `minecraft:iron_ingot`, ·] / [`minecraft:iron_ingot`, ·, ·] |
| 3 | `minecraft:stick` | [·, `minecraft:oak_planks`, ·] / [·, `minecraft:oak_planks`, ·] |
| 4 | `minecraft:bow` | [·, `minecraft:stick`, `minecraft:string`] / [`minecraft:stick`, ·, `minecraft:string`] / [·, `minecraft:stick`, `minecraft:string`] |
| 5 | `minecraft:iron_block` | [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] |
| 6 | `minecraft:oak_slab` | [·, ·, ·] / [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 7 | `minecraft:dispenser` | [`minecraft:cobblestone`, `minecraft:cobblestone`, `minecraft:cobblestone`] / [`minecraft:cobblestone`, `minecraft:bow`, `minecraft:cobblestone`] / [`minecraft:cobblestone`, `minecraft:redstone`, `minecraft:cobblestone`] |
| 8 | `create:schematic_table` | [`minecraft:oak_slab`, `minecraft:oak_slab`, `minecraft:oak_slab`] / [·, `minecraft:smooth_stone`, ·] / [·, `minecraft:smooth_stone`, ·] |
| 9 | `create:schematicannon` | [·, `minecraft:iron_block`, ·] / [`minecraft:oak_log`, `minecraft:iron_block`, `minecraft:oak_log`] / [`minecraft:smooth_stone`, `minecraft:dispenser`, `minecraft:smooth_stone`] |
| 10 | `create:chute` | [·, `create:iron_sheet`, ·] / [·, `minecraft:iron_ingot`, ·] / [·, `create:iron_sheet`, ·] |
| 11 | `create:propeller` | [·, `create:iron_sheet`, ·] / [`create:iron_sheet`, `create:andesite_alloy`, `create:iron_sheet`] / [·, `create:iron_sheet`, ·] |
| 12 | `create:whisk` | [·, `create:andesite_alloy`, ·] / [`create:iron_sheet`, `create:andesite_alloy`, `create:iron_sheet`] / [`create:iron_sheet`, `create:iron_sheet`, `create:iron_sheet`] |
| 13 | `create:cogwheel` | [`create:shaft`, `minecraft:oak_planks`, ·] |
| 14 | `create:water_wheel` | [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `create:shaft`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 15 | `minecraft:chest` | [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, ·, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 16 | `create:large_cogwheel` | [`create:shaft`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 17 | `create:portable_storage_interface` | [`create:andesite_casing`, `create:chute`, ·] |
| 18 | `create:encased_fan` | [·, `create:shaft`, ·] / [·, `create:andesite_casing`, ·] / [·, `create:propeller`, ·] |
| 19 | `create:mechanical_press` | [·, `create:shaft`, ·] / [·, `create:andesite_casing`, ·] / [·, `minecraft:iron_block`, ·] |
| 20 | `create:mechanical_harvester` | [`create:andesite_alloy`, `create:iron_sheet`, `create:andesite_alloy`] / [`create:andesite_alloy`, `create:iron_sheet`, `create:andesite_alloy`] / [·, `create:andesite_casing`, ·] |
| 21 | `create:mechanical_bearing` | [·, `minecraft:oak_slab`, ·] / [·, `create:andesite_casing`, ·] / [·, `create:shaft`, ·] |
| 22 | `create:mechanical_saw` | [·, `create:iron_sheet`, ·] / [`create:iron_sheet`, `minecraft:iron_ingot`, `create:iron_sheet`] / [·, `create:andesite_casing`, ·] |
| 23 | `create:depot` | [`create:andesite_alloy`, `create:andesite_casing`, ·] |
| 24 | `create:basin` | [`create:andesite_alloy`, ·, `create:andesite_alloy`] / [`create:andesite_alloy`, `create:andesite_alloy`, `create:andesite_alloy`] |
| 25 | `create:mechanical_mixer` | [·, `create:cogwheel`, ·] / [·, `create:andesite_casing`, ·] / [·, `create:whisk`, ·] |
| 26 | `create:gearbox` | [·, `create:cogwheel`, ·] / [`create:cogwheel`, `create:andesite_casing`, `create:cogwheel`] / [·, `create:cogwheel`, ·] |
| 27 | `create:andesite_tunnel` | [`create:andesite_alloy`, `create:andesite_alloy`, ·] / [`minecraft:dried_kelp`, `minecraft:dried_kelp`, ·] |
| 28 | `create:andesite_funnel` | [·, `create:andesite_alloy`, ·] / [·, `minecraft:dried_kelp`, ·] |
| 29 | `minecraft:hopper` | [`minecraft:iron_ingot`, ·, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, `minecraft:chest`, `minecraft:iron_ingot`] / [·, `minecraft:iron_ingot`, ·] |
| 30 | `create:millstone` | [·, `create:cogwheel`, ·] / [·, `create:andesite_casing`, ·] / [·, `minecraft:stone`, ·] |
| 31 | `create:belt_connector` | [`minecraft:dried_kelp`, `minecraft:dried_kelp`, `minecraft:dried_kelp`] / [`minecraft:dried_kelp`, `minecraft:dried_kelp`, `minecraft:dried_kelp`] |
| 32 | `cobblegengalore:block_gen_stone` | [`minecraft:smooth_stone`, `minecraft:smooth_stone`, `minecraft:smooth_stone`] / [`minecraft:glass`, ·, `minecraft:glass`] / [`minecraft:smooth_stone`, `minecraft:smooth_stone`, `minecraft:smooth_stone`] |
| 33 | `minecraft:furnace` | [`minecraft:cobblestone`, `minecraft:cobblestone`, `minecraft:cobblestone`] / [`minecraft:cobblestone`, ·, `minecraft:cobblestone`] / [`minecraft:cobblestone`, `minecraft:cobblestone`, `minecraft:cobblestone`] |
| 34 | `create:large_water_wheel` | [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `create:water_wheel`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 35 | `create:sand_paper` | [`minecraft:paper`, `minecraft:sand`, ·] |
| 36 | `create:rose_quartz` | [`minecraft:quartz`, `minecraft:redstone`, `minecraft:redstone`] / [`minecraft:redstone`, `minecraft:redstone`, `minecraft:redstone`] / [`minecraft:redstone`, `minecraft:redstone`, `minecraft:redstone`] |
| 37 | `create:empty_blaze_burner` | [·, `create:iron_sheet`, ·] / [`create:iron_sheet`, `minecraft:netherrack`, `create:iron_sheet`] / [·, `create:iron_sheet`, ·] |
| 38 | `create:fluid_pipe` | [·, ·, ·] / [`create:copper_sheet`, `minecraft:copper_ingot`, `create:copper_sheet`] |
| 39 | `minecraft:copper_block` | [`minecraft:copper_ingot`, `minecraft:copper_ingot`, `minecraft:copper_ingot`] / [`minecraft:copper_ingot`, `minecraft:copper_ingot`, `minecraft:copper_ingot`] / [`minecraft:copper_ingot`, `minecraft:copper_ingot`, `minecraft:copper_ingot`] |
| 40 | `minecraft:barrel` | [`minecraft:oak_planks`, `minecraft:oak_slab`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, ·, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:oak_slab`, `minecraft:oak_planks`] |
| 41 | `create:brass_hand` | [·, `create:andesite_alloy`, ·] / [`create:brass_sheet`, `create:brass_sheet`, `create:brass_sheet`] / [·, `create:brass_sheet`, ·] |
| 42 | `create:mechanical_pump` | [`create:cogwheel`, `create:fluid_pipe`, ·] |
| 43 | `create:steam_engine` | [·, `create:golden_sheet`, ·] / [·, `create:andesite_alloy`, ·] / [·, `minecraft:copper_block`, ·] |
| 44 | `create:fluid_tank` | [·, `create:copper_sheet`, ·] / [·, `minecraft:barrel`, ·] / [·, `create:copper_sheet`, ·] |
| 45 | `create:electron_tube` | [·, `create:polished_rose_quartz`, ·] / [·, `create:iron_sheet`, ·] |
| 46 | `minecraft:crafting_table` | [`minecraft:oak_planks`, `minecraft:oak_planks`, ·] / [`minecraft:oak_planks`, `minecraft:oak_planks`, ·] |
| 47 | `create:deployer` | [·, `create:electron_tube`, ·] / [·, `create:andesite_casing`, ·] / [·, `create:brass_hand`, ·] |
| 48 | `create:spout` | [·, `create:copper_casing`, ·] / [·, `minecraft:dried_kelp`, ·] |
| 49 | `create:brass_tunnel` | [`create:electron_tube`, ·, ·] / [`create:brass_ingot`, `create:brass_ingot`, ·] / [`minecraft:dried_kelp`, `minecraft:dried_kelp`, ·] |
| 50 | `create:brass_funnel` | [·, `create:electron_tube`, ·] / [·, `create:brass_ingot`, ·] / [·, `minecraft:dried_kelp`, ·] |
| 51 | `create:mechanical_crafter` | [·, `create:electron_tube`, ·] / [·, `create:brass_casing`, ·] / [·, `minecraft:crafting_table`, ·] |
| 52 | `createaddition:spool` | [·, `create:iron_sheet`, ·] / [·, `createaddition:iron_rod`, ·] / [·, `create:iron_sheet`, ·] |
| 53 | `refinedstorage:processor_binding` | [·, ·, ·] / [`minecraft:string`, `minecraft:slime_ball`, `minecraft:string`] |
| 54 | `createaddition:copper_spool` | [·, `createaddition:copper_wire`, ·] / [`createaddition:copper_wire`, `createaddition:spool`, `createaddition:copper_wire`] / [·, `createaddition:copper_wire`, ·] |
| 55 | `refinedstorage:raw_basic_processor` | [`refinedstorage:processor_binding`, `minecraft:iron_ingot`, `refinedstorage:silicon`] / [`minecraft:redstone`, ·, ·] |
| 56 | `refinedstorage:quartz_enriched_iron` | [`minecraft:iron_ingot`, `minecraft:iron_ingot`, ·] / [`minecraft:iron_ingot`, `minecraft:quartz`, ·] |
| 57 | `refinedstorage:raw_improved_processor` | [`refinedstorage:processor_binding`, `minecraft:gold_ingot`, `refinedstorage:silicon`] / [`minecraft:redstone`, ·, ·] |
| 58 | `minecraft:bucket` | [`minecraft:iron_ingot`, ·, `minecraft:iron_ingot`] / [·, `minecraft:iron_ingot`, ·] |
| 59 | `minecraft:redstone_torch` | [·, `minecraft:redstone`, ·] / [·, `minecraft:stick`, ·] |
| 60 | `refinedstorage:quartz_enriched_copper` | [`minecraft:copper_ingot`, `minecraft:copper_ingot`, ·] / [`minecraft:copper_ingot`, `minecraft:quartz`, ·] |
| 61 | `refinedstorage:machine_casing` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `minecraft:stone`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 62 | `refinedstorage:destruction_core` | [`refinedstorage:basic_processor`, `minecraft:quartz`, ·] |
| 63 | `refinedstorage:construction_core` | [`refinedstorage:basic_processor`, `minecraft:glowstone_dust`, ·] |
| 64 | `refinedstorage:raw_advanced_processor` | [`refinedstorage:processor_binding`, `minecraft:diamond`, `refinedstorage:silicon`] / [`minecraft:redstone`, ·, ·] |
| 65 | `minecraft:comparator` | [·, `minecraft:redstone_torch`, ·] / [`minecraft:redstone_torch`, `minecraft:quartz`, `minecraft:redstone_torch`] / [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] |
| 66 | `refinedstorage:64b_fluid_storage_part` | [`refinedstorage:silicon`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:silicon`] / [`minecraft:glass`, `minecraft:bucket`, `minecraft:glass`] / [`refinedstorage:silicon`, `minecraft:glass`, `refinedstorage:silicon`] |
| 67 | `refinedstorage:cable` | [`refinedstorage:quartz_enriched_copper`, `refinedstorage:quartz_enriched_copper`, `refinedstorage:quartz_enriched_copper`] / [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`refinedstorage:quartz_enriched_copper`, `refinedstorage:quartz_enriched_copper`, `refinedstorage:quartz_enriched_copper`] |
| 68 | `refinedstorage:1k_storage_part` | [`refinedstorage:silicon`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:silicon`] / [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`refinedstorage:silicon`, `minecraft:glass`, `refinedstorage:silicon`] |
| 69 | `refinedstorage:grid` | [`refinedstorage:improved_processor`, `refinedstorage:construction_core`, `minecraft:glass`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:machine_casing`, `minecraft:glass`] / [`refinedstorage:improved_processor`, `refinedstorage:destruction_core`, `minecraft:glass`] |
| 70 | `refinedstorage:64b_fluid_storage_disk` | [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`minecraft:redstone`, `refinedstorage:64b_fluid_storage_part`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 71 | `refinedstorage:1k_storage_disk` | [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`minecraft:redstone`, `refinedstorage:1k_storage_part`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 72 | `refinedstorage:configuration_card` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:paper`, `refinedstorage:improved_processor`, `minecraft:paper`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 73 | `refinedstorage:detector` | [`refinedstorage:quartz_enriched_iron`, `minecraft:redstone_torch`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:comparator`, `refinedstorage:machine_casing`, `minecraft:comparator`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:improved_processor`, `refinedstorage:quartz_enriched_iron`] |
| 74 | `refinedstorage:importer` | [`refinedstorage:cable`, `refinedstorage:destruction_core`, `refinedstorage:improved_processor`] |
| 75 | `refinedstorage:controller` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:advanced_processor`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:silicon`, `refinedstorage:machine_casing`, `refinedstorage:silicon`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:silicon`, `refinedstorage:quartz_enriched_iron`] |
| 76 | `refinedstorage:exporter` | [`refinedstorage:cable`, `refinedstorage:construction_core`, `refinedstorage:improved_processor`] |
| 77 | `refinedstorage:crafting_grid` | [`refinedstorage:grid`, `refinedstorage:advanced_processor`, `minecraft:crafting_table`] |
| 78 | `refinedstorage:disk_drive` | [`refinedstorage:quartz_enriched_iron`, `minecraft:chest`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:machine_casing`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:advanced_processor`, `refinedstorage:quartz_enriched_iron`] |
| 79 | `createaddition:rolling_mill` | [`create:iron_sheet`, `create:shaft`, `create:iron_sheet`] / [`create:andesite_alloy`, `create:shaft`, `create:andesite_alloy`] / [`create:andesite_alloy`, `create:andesite_casing`, `create:andesite_alloy`] |
| 80 | `refinedstorage:pattern` | [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`minecraft:redstone`, `minecraft:glass`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 81 | `refinedstorage:autocrafter` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:construction_core`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:advanced_processor`, `refinedstorage:machine_casing`, `refinedstorage:advanced_processor`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:destruction_core`, `refinedstorage:quartz_enriched_iron`] |
| 82 | `refinedstorage:upgrade` | [`refinedstorage:quartz_enriched_iron`, `minecraft:glass`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:improved_processor`, `refinedstorage:quartz_enriched_iron`] / [`refinedstorage:quartz_enriched_iron`, `minecraft:glass`, `refinedstorage:quartz_enriched_iron`] |
| 83 | `refinedstorage:regulator_upgrade` | [`refinedstorage:quartz_enriched_iron`, `minecraft:comparator`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:redstone`, `refinedstorage:upgrade`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 84 | `refinedstorage:pattern_grid` | [`refinedstorage:grid`, `refinedstorage:advanced_processor`, `refinedstorage:pattern`] |
| 85 | `refinedstorage:autocrafting_upgrade` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:construction_core`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:crafting_table`, `refinedstorage:upgrade`, `minecraft:crafting_table`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 86 | `create:super_glue` | [`minecraft:slime_ball`, `create:iron_sheet`, ·] / [`minecraft:iron_nugget`, `minecraft:slime_ball`, ·] |
| 87 | `minecraft:oak_door` | [`minecraft:oak_planks`, `minecraft:oak_planks`, ·] / [`minecraft:oak_planks`, `minecraft:oak_planks`, ·] / [`minecraft:oak_planks`, `minecraft:oak_planks`, ·] |
| 88 | `minecraft:torch` | [·, `minecraft:charcoal`, ·] / [·, `minecraft:stick`, ·] |
| 89 | `minecraft:lightning_rod` | [·, `minecraft:copper_ingot`, ·] / [·, `minecraft:copper_ingot`, ·] / [·, `minecraft:copper_ingot`, ·] |
| 90 | `minecraft:glass_pane` | [`minecraft:glass`, `minecraft:glass`, `minecraft:glass`] / [`minecraft:glass`, `minecraft:glass`, `minecraft:glass`] |
| 91 | `create:rose_quartz_lamp` | [`create:polished_rose_quartz`, `minecraft:redstone`, `create:zinc_ingot`] |
| 92 | `mysticalagriculture:prudentium_essence` | [·, `mysticalagriculture:inferium_essence`, ·] / [`mysticalagriculture:inferium_essence`, `mysticalagriculture:infusion_crystal`, `mysticalagriculture:inferium_essence`] / [·, `mysticalagriculture:inferium_essence`, ·] |
| 93 | `refinedstorage:4k_storage_part` | [`refinedstorage:basic_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:basic_processor`] / [`refinedstorage:1k_storage_part`, `minecraft:redstone`, `refinedstorage:1k_storage_part`] / [`refinedstorage:basic_processor`, `refinedstorage:1k_storage_part`, `refinedstorage:basic_processor`] |
| 94 | `create:clutch` | [`create:andesite_casing`, `create:shaft`, `minecraft:redstone`] |
| 95 | `mysticalagriculture:infusion_pedestal` | [`minecraft:gold_ingot`, `minecraft:red_wool`, `minecraft:gold_ingot`] / [·, `minecraft:stone`, ·] / [·, `minecraft:stone`, ·] |
| 96 | `mysticalagriculture:infusion_altar` | [`minecraft:gold_ingot`, `minecraft:red_wool`, `minecraft:gold_ingot`] / [·, `minecraft:stone`, ·] / [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] |
| 97 | `create:red_seat` | [`minecraft:red_wool`, `minecraft:oak_slab`, ·] |
| 98 | `create:andesite_door` | [`minecraft:oak_door`, `create:andesite_casing`, ·] |
| 99 | `minecraft:lantern` | [`minecraft:iron_nugget`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] / [`minecraft:iron_nugget`, `minecraft:torch`, `minecraft:iron_nugget`] / [`minecraft:iron_nugget`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] |
| 100 | `create:transmitter` | [·, `minecraft:lightning_rod`, ·] / [`create:copper_sheet`, `create:copper_sheet`, `create:copper_sheet`] / [·, `minecraft:redstone`, ·] |
| 101 | `computercraft:computer_advanced` | [`minecraft:gold_ingot`, `minecraft:gold_ingot`, `minecraft:gold_ingot`] / [`minecraft:gold_ingot`, `minecraft:redstone`, `minecraft:gold_ingot`] / [`minecraft:gold_ingot`, `minecraft:glass_pane`, `minecraft:gold_ingot`] |
| 102 | `computercraft:monitor_advanced` | [`minecraft:gold_ingot`, `minecraft:gold_ingot`, `minecraft:gold_ingot`] / [`minecraft:gold_ingot`, `minecraft:glass_pane`, `minecraft:gold_ingot`] / [`minecraft:gold_ingot`, `minecraft:gold_ingot`, `minecraft:gold_ingot`] |
| 103 | `refinedstorage:16k_storage_part` | [`refinedstorage:improved_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:improved_processor`] / [`refinedstorage:4k_storage_part`, `minecraft:redstone`, `refinedstorage:4k_storage_part`] / [`refinedstorage:improved_processor`, `refinedstorage:4k_storage_part`, `refinedstorage:improved_processor`] |
| 104 | `mysticalagriculture:tertium_essence` | [·, `mysticalagriculture:prudentium_essence`, ·] / [`mysticalagriculture:prudentium_essence`, `mysticalagriculture:infusion_crystal`, `mysticalagriculture:prudentium_essence`] / [·, `mysticalagriculture:prudentium_essence`, ·] |
| 105 | `refinedstorage:64k_storage_part` | [`refinedstorage:advanced_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:advanced_processor`] / [`refinedstorage:16k_storage_part`, `minecraft:redstone`, `refinedstorage:16k_storage_part`] / [`refinedstorage:advanced_processor`, `refinedstorage:16k_storage_part`, `refinedstorage:advanced_processor`] |
| 106 | `mysticalagriculture:imperium_essence` | [·, `mysticalagriculture:tertium_essence`, ·] / [`mysticalagriculture:tertium_essence`, `mysticalagriculture:infusion_crystal`, `mysticalagriculture:tertium_essence`] / [·, `mysticalagriculture:tertium_essence`, ·] |
| 107 | `create:empty_schematic` | [`minecraft:paper`, `minecraft:light_blue_dye`, ·] |
| 108 | `minecraft:cauldron` | [`minecraft:iron_ingot`, ·, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, ·, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] |
| 109 | `immersiveengineering:connector_redstone` | [`createaddition:electrum_nugget`, `createaddition:electrum_nugget`, `createaddition:electrum_nugget`] / [`minecraft:terracotta`, `minecraft:redstone`, `minecraft:terracotta`] |
| 110 | `refinedstorage:64k_storage_disk` | [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`minecraft:redstone`, `refinedstorage:64k_storage_part`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 111 | `mysticalagriculture:supremium_essence` | [·, `mysticalagriculture:imperium_essence`, ·] / [`mysticalagriculture:imperium_essence`, `mysticalagriculture:infusion_crystal`, `mysticalagriculture:imperium_essence`] / [·, `mysticalagriculture:imperium_essence`, ·] |
| 112 | `create:schedule` | [`create:sturdy_sheet`, `minecraft:paper`, ·] |
| 113 | `minecraft:lever` | [·, `minecraft:stick`, ·] / [·, `minecraft:cobblestone`, ·] |
| 114 | `minecraft:note_block` | [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:redstone`, `minecraft:oak_planks`] / [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] |
| 115 | `create:display_link` | [·, `create:transmitter`, ·] / [·, `create:brass_casing`, ·] |
| 116 | `create:track_signal` | [`create:railway_casing`, `create:electron_tube`, ·] |
| 117 | `create:controls` | [·, `minecraft:lever`, ·] / [·, `create:railway_casing`, ·] / [·, `create:precision_mechanism`, ·] |
| 118 | `create:display_board` | [·, ·, ·] / [`create:andesite_alloy`, `create:electron_tube`, `create:andesite_alloy`] |
| 119 | `minecraft:compass` | [·, `minecraft:iron_ingot`, ·] / [`minecraft:iron_ingot`, `minecraft:redstone`, `minecraft:iron_ingot`] / [·, `minecraft:iron_ingot`, ·] |
| 120 | `computercraft:wired_modem` | [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] / [`minecraft:stone`, `minecraft:redstone`, `minecraft:stone`] / [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] |
| 121 | `computercraft:cable` | [·, `minecraft:stone`, ·] / [`minecraft:stone`, `minecraft:redstone`, `minecraft:stone`] / [·, `minecraft:stone`, ·] |
| 122 | `computercraft:speaker` | [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] / [`minecraft:stone`, `minecraft:note_block`, `minecraft:stone`] / [`minecraft:stone`, `minecraft:redstone`, `minecraft:stone`] |
| 123 | `immersiveengineering:wirecoil_redstone` | [·, `immersiveengineering:wire_aluminum`, ·] / [`minecraft:redstone`, `minecraft:stick`, `minecraft:redstone`] / [·, `immersiveengineering:wire_aluminum`, ·] |
| 124 | `immersiveengineering:connector_bundled` | [·, `immersiveengineering:wire_aluminum`, ·] / [`immersiveengineering:wire_aluminum`, `immersiveengineering:connector_redstone`, `immersiveengineering:wire_aluminum`] / [·, `immersiveengineering:wire_aluminum`, ·] |
| 125 | `create:track_station` | [`create:railway_casing`, `minecraft:compass`, ·] |
| 126 | `immersiveengineering:ingot_aluminum` | [`mysticalagriculture:aluminum_essence`, `mysticalagriculture:aluminum_essence`, `mysticalagriculture:aluminum_essence`] / [`mysticalagriculture:aluminum_essence`, ·, `mysticalagriculture:aluminum_essence`] / [`mysticalagriculture:aluminum_essence`, `mysticalagriculture:aluminum_essence`, `mysticalagriculture:aluminum_essence`] |
| 127 | `minecraft:diamond` | [`mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`] / [`mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`] / [`mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`, `mysticalagriculture:diamond_essence`] |
| 128 | `minecraft:glowstone_dust` | [`mysticalagriculture:glowstone_essence`, `mysticalagriculture:glowstone_essence`, `mysticalagriculture:glowstone_essence`] / [`mysticalagriculture:glowstone_essence`, ·, `mysticalagriculture:glowstone_essence`] / [`mysticalagriculture:glowstone_essence`, `mysticalagriculture:glowstone_essence`, `mysticalagriculture:glowstone_essence`] |
| 129 | `minecraft:light_blue_dye` | [`mysticalagriculture:dye_essence`, `mysticalagriculture:dye_essence`, ·] / [·, ·, ·] / [·, ·, `mysticalagriculture:dye_essence`] |
| 130 | `minecraft:oak_log` | [`mysticalagriculture:wood_essence`, `mysticalagriculture:wood_essence`, `mysticalagriculture:wood_essence`] |
| 131 | `minecraft:redstone` | [`mysticalagriculture:redstone_essence`, `mysticalagriculture:redstone_essence`, `mysticalagriculture:redstone_essence`] / [`mysticalagriculture:redstone_essence`, ·, `mysticalagriculture:redstone_essence`] / [`mysticalagriculture:redstone_essence`, `mysticalagriculture:redstone_essence`, `mysticalagriculture:redstone_essence`] |
| 132 | `minecraft:slime_ball` | [`mysticalagriculture:slime_essence`, `mysticalagriculture:slime_essence`, `mysticalagriculture:slime_essence`] |
| 133 | `minecraft:clay` | [`minecraft:clay_ball`, `minecraft:clay_ball`, ·] / [`minecraft:clay_ball`, `minecraft:clay_ball`, ·] |
| 134 | `create:zinc_ingot` | [`create:zinc_nugget`, `create:zinc_nugget`, `create:zinc_nugget`] / [`create:zinc_nugget`, `create:zinc_nugget`, `create:zinc_nugget`] / [`create:zinc_nugget`, `create:zinc_nugget`, `create:zinc_nugget`] |
| 135 | `minecraft:copper_ingot` | [`create:copper_nugget`, `create:copper_nugget`, `create:copper_nugget`] / [`create:copper_nugget`, `create:copper_nugget`, `create:copper_nugget`] / [`create:copper_nugget`, `create:copper_nugget`, `create:copper_nugget`] |
| 136 | `minecraft:gold_ingot` | [`minecraft:gold_nugget`, `minecraft:gold_nugget`, `minecraft:gold_nugget`] / [`minecraft:gold_nugget`, `minecraft:gold_nugget`, `minecraft:gold_nugget`] / [`minecraft:gold_nugget`, `minecraft:gold_nugget`, `minecraft:gold_nugget`] |
| 137 | `minecraft:sugar` | `minecraft:sugar_cane` (shapeless / single item) |
| 138 | `refinedstorage:speed_upgrade` | [`refinedstorage:quartz_enriched_iron`, `minecraft:sugar`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:sugar`, `refinedstorage:upgrade`, `minecraft:sugar`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 139 | `refinedstorage:stack_upgrade` | [`minecraft:sugar`, `refinedstorage:speed_upgrade`, `minecraft:sugar`] / [`refinedstorage:speed_upgrade`, `minecraft:sugar`, `refinedstorage:speed_upgrade`] / [`minecraft:sugar`, `refinedstorage:speed_upgrade`, `minecraft:sugar`] |
| 140 | `refinedstorage:external_storage` | [`refinedstorage:construction_core`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:destruction_core`] / [`minecraft:chest`, `refinedstorage:cable`, `minecraft:chest`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:improved_processor`, `refinedstorage:quartz_enriched_iron`] |
| 141 | `refinedstorage:interface` | [`refinedstorage:quartz_enriched_iron`, `refinedstorage:importer`, `refinedstorage:quartz_enriched_iron`] / [`minecraft:redstone`, `refinedstorage:machine_casing`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:exporter`, `refinedstorage:quartz_enriched_iron`] |
| 142 | `minecraft:redstone_block` | [`minecraft:redstone`, `minecraft:redstone`, `minecraft:redstone`] / [`minecraft:redstone`, `minecraft:redstone`, `minecraft:redstone`] / [`minecraft:redstone`, `minecraft:redstone`, `minecraft:redstone`] |
| 143 | `minecraft:iron_bars` | [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] / [`minecraft:iron_ingot`, `minecraft:iron_ingot`, `minecraft:iron_ingot`] |
| 144 | `advancedperipherals:peripheral_casing` | [`minecraft:iron_ingot`, `minecraft:iron_bars`, `minecraft:iron_ingot`] / [`minecraft:iron_bars`, `minecraft:redstone_block`, `minecraft:iron_bars`] / [`minecraft:iron_ingot`, `minecraft:iron_bars`, `minecraft:iron_ingot`] |
| 145 | `advancedperipherals:rs_bridge` | [`refinedstorage:advanced_processor`, `refinedstorage:external_storage`, `refinedstorage:advanced_processor`] / [`refinedstorage:exporter`, `advancedperipherals:peripheral_casing`, `refinedstorage:importer`] / [`refinedstorage:advanced_processor`, `refinedstorage:interface`, `refinedstorage:advanced_processor`] |
| 146 | `cobblegengalore:block_gen_diamond` | [`minecraft:diamond`, `minecraft:diamond`, `minecraft:diamond`] / [`minecraft:glass`, ·, `minecraft:glass`] / [`minecraft:diamond`, `minecraft:diamond`, `minecraft:diamond`] |
| 147 | `computercraft:wired_modem_full` | `computercraft:wired_modem` (shapeless / single item) |
| 148 | `computercraft:redstone_relay` | [`minecraft:stone`, `minecraft:redstone`, `minecraft:stone`] / [`minecraft:redstone`, `computercraft:wired_modem`, `minecraft:redstone`] / [`minecraft:stone`, `minecraft:redstone`, `minecraft:stone`] |
| 149 | `create:encased_chain_drive` | [`create:andesite_casing`, `minecraft:iron_nugget`, `minecraft:iron_nugget`] / [`minecraft:iron_nugget`, ·, ·] |
| 150 | `create:speedometer` | [`minecraft:compass`, ·, ·] / [`create:andesite_casing`, ·, ·] |
| 151 | `create:stressometer` | `create:speedometer` (shapeless / single item) |
| 152 | `create:wrench` | [`create:golden_sheet`, `create:golden_sheet`, ·] / [`create:golden_sheet`, `create:cogwheel`, ·] / [·, `minecraft:stick`, ·] |
| 153 | `create:filter` | [`minecraft:iron_nugget`, `minecraft:red_wool`, `minecraft:iron_nugget`] |
| 154 | `create:redstone_link` | [`create:transmitter`, ·, ·] / [`create:andesite_casing`, ·, ·] |
| 155 | `minecraft:observer` | [`minecraft:cobblestone`, `minecraft:cobblestone`, `minecraft:cobblestone`] / [`minecraft:redstone`, `minecraft:redstone`, `minecraft:quartz`] / [`minecraft:cobblestone`, `minecraft:cobblestone`, `minecraft:cobblestone`] |
| 156 | `create:content_observer` | [`create:electron_tube`, ·, ·] / [`create:brass_casing`, ·, ·] / [`minecraft:observer`, ·, ·] |
| 157 | `create:rotation_speed_controller` | [`create:precision_mechanism`, ·, ·] / [`create:brass_casing`, ·, ·] |
| 158 | `create:smart_chute` | [`create:brass_sheet`, ·, ·] / [`create:chute`, ·, ·] / [`create:electron_tube`, ·, ·] |
| 159 | `minecraft:stone_brick_slab` | [`minecraft:stone_bricks`, `minecraft:stone_bricks`, `minecraft:stone_bricks`] |
| 160 | `minecraft:repeater` | [`minecraft:redstone_torch`, `minecraft:redstone`, `minecraft:redstone_torch`] / [`minecraft:stone`, `minecraft:stone`, `minecraft:stone`] |
| 161 | `minecraft:piston` | [`minecraft:oak_planks`, `minecraft:oak_planks`, `minecraft:oak_planks`] / [`minecraft:cobblestone`, `minecraft:iron_ingot`, `minecraft:cobblestone`] / [`minecraft:cobblestone`, `minecraft:redstone`, `minecraft:cobblestone`] |
| 162 | `minecraft:sticky_piston` | [`minecraft:slime_ball`, ·, ·] / [`minecraft:piston`, ·, ·] |

## Part 8 — Max Storage & Utility Overflow Bank (`12` patterns)

| # | Result | Pattern (3×3 row-major) |
|---|---|---|
| 163 | `refinedstorage:256b_fluid_storage_part` | [`refinedstorage:basic_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:basic_processor`] / [`refinedstorage:64b_fluid_storage_part`, `minecraft:bucket`, `refinedstorage:64b_fluid_storage_part`] / [`refinedstorage:basic_processor`, `refinedstorage:64b_fluid_storage_part`, `refinedstorage:basic_processor`] |
| 164 | `refinedstorage:1024b_fluid_storage_part` | [`refinedstorage:improved_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:improved_processor`] / [`refinedstorage:256b_fluid_storage_part`, `minecraft:bucket`, `refinedstorage:256b_fluid_storage_part`] / [`refinedstorage:improved_processor`, `refinedstorage:256b_fluid_storage_part`, `refinedstorage:improved_processor`] |
| 165 | `refinedstorage:4096b_fluid_storage_part` | [`refinedstorage:advanced_processor`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:advanced_processor`] / [`refinedstorage:1024b_fluid_storage_part`, `minecraft:bucket`, `refinedstorage:1024b_fluid_storage_part`] / [`refinedstorage:advanced_processor`, `refinedstorage:1024b_fluid_storage_part`, `refinedstorage:advanced_processor`] |
| 166 | `refinedstorage:4096b_fluid_storage_disk` | [`minecraft:glass`, `minecraft:redstone`, `minecraft:glass`] / [`minecraft:redstone`, `refinedstorage:4096b_fluid_storage_part`, `minecraft:redstone`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`, `refinedstorage:quartz_enriched_iron`] |
| 167 | `refinedstorage:autocrafter_manager` | [`refinedstorage:advanced_processor`, `refinedstorage:autocrafter`, `minecraft:glass`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:machine_casing`, `minecraft:glass`] / [`refinedstorage:advanced_processor`, `refinedstorage:autocrafter`, `minecraft:glass`] |
| 168 | `refinedstorage:autocrafting_monitor` | [`refinedstorage:improved_processor`, `refinedstorage:pattern`, `minecraft:glass`] / [`refinedstorage:quartz_enriched_iron`, `refinedstorage:machine_casing`, `minecraft:glass`] / [`refinedstorage:improved_processor`, `refinedstorage:pattern`, `minecraft:glass`] |
| 169 | `minecraft:scaffolding` | [`minecraft:bamboo`, `minecraft:string`, `minecraft:bamboo`] / [`minecraft:bamboo`, ·, `minecraft:bamboo`] / [`minecraft:bamboo`, ·, `minecraft:bamboo`] |
| 170 | `minecraft:bamboo_block` | [`minecraft:bamboo`, `minecraft:bamboo`, `minecraft:bamboo`] / [`minecraft:bamboo`, `minecraft:bamboo`, `minecraft:bamboo`] / [`minecraft:bamboo`, `minecraft:bamboo`, `minecraft:bamboo`] |
| 171 | `create:adjustable_chain_gearshift` | [`create:encased_chain_drive`, `create:electron_tube`, ·] |
| 172 | `create:goggles` | [·, `minecraft:string`, ·] / [`minecraft:glass`, `create:golden_sheet`, `minecraft:glass`] |
| 173 | `minecraft:firework_rocket` | [`minecraft:gunpowder`, `minecraft:paper`, ·] |
| 174 | `minecraft:diamond_pickaxe` | [`minecraft:diamond`, `minecraft:diamond`, `minecraft:diamond`] / [·, `minecraft:stick`, ·] / [·, `minecraft:stick`, ·] |
