# Building a Factory Module

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · **Building a Factory Module** · [Ontogenesis & Handover](ontogenesis.md)

How to add a machine to the [factory floor plan](https://ardyln.github.io/buokmetro/floors/), and every problem that came up while the factory was cut into modules, with its cause and the fix. All of it was found by printing the modules with a real Schematicannon on a test server (Create 6.0.10, Refined Storage 2.0.9, CC:Tweaked 1.120.2, CobbleGen Galore).

1. [What a module is](#1-what-a-module-is)
2. [A new module, step by step](#2-a-new-module-step-by-step)
3. [Problems and fixes](#3-problems-and-fixes): [bricks and lines](#bricks-and-lines) · [power](#power) · [belts and machines](#belts-and-machines) · [printing](#printing) · [storage](#storage) · [autocrafting](#autocrafting) · [farms](#farms) · [the computer](#the-computer) · [supply](#supply) · [growth order](#growth-order)
4. [Still open](#4-still-open)

## 1. What a module is

One machine with everything around it, saved as one schematic and printed as one brick. It clicks onto the brick beside it, and it can be printed again later to add what was missing.

| | |
|---|---|
| **Size** | 8 blocks wide and 14 deep inside, or 17 wide for farms and rooms. With its right wall, back wall and piece of the street the brick is 9 (or 18) × 16, and 10 high. Every plot is a generic slot: any 1-slot module fits any single slot, and 2-slot (`17`-wide) modules take any adjacent pair on the same side of the spine (never crossing the spine) |
| **Level 0** | The floor. The **power shaft** lies in it, in the second row from the street, as an Andesite Encased Shaft |
| **Level −1** | The **storage cable**, in the fourth row |
| **Level −2** | The **computer cable**, in the third row |
| **Levels 1 to 7** | The machine. Level 7 is the highest you may use: the floor of the brick above is the ceiling |
| **Every brick has** | Its own floor, walls, windows and lamps, and all three lines from its left edge to its right edge |
| **Most modules have** | Input chest, machine, output chest, an Exporter that brings the ingredients, an Importer that takes the result, a Detector that keeps some of the ingredient for the other modules, and a Clutch with a Redstone Relay and a Speedometer for the computer |

The spine in the middle of each floor is a brick too. It takes the three lines to all four rows. Rows 1 and 3 have their street on the other side, so their bricks are turned by 180°.

Only the machine in the middle should be new. 70 of the 78 machines are one of five templates with another machine or another filter: **A** one in, one out · **B** block generator · **C** assembly belt · **D** crop plot · **E** mixer. Try those first.

## 2. A new module, step by step

**Design**

- [ ] Start from the closest template and change only the machine and the filters.
- [ ] Keep the three lines where they are, from edge to edge, below the floor. Nothing may stick out of the brick.
- [ ] Stay at level 7 or below.
- [ ] Take the power from the line with a chain drive or cogwheels, never with a gearbox *in* the line.
- [ ] Give the machine a clutch, so the computer can switch it off.
- [ ] Put a light in every room, and a light of 9 or more over anything that grows.

**Save it**

- [ ] Save it complete, with the storage and computer parts.
- [ ] Put the block under every torch, lantern and plant into the blueprint too.
- [ ] Save a second file for the turned rows, and check its Refined Storage parts one by one.

**Test it alone**, with its own storage and real water wheels, not attached to a factory that already runs

- [ ] Print it with the cannon. Does every block appear, and only those?
- [ ] Does the line go on at 64 rpm, in the same direction, on the far side of the brick?
- [ ] Does the module beside it still run?
- [ ] Put in a lot of ingredients at once, at least 64. A module that works with 16 can still jam.
- [ ] Count what goes in and what comes out.
- [ ] Does it pause while its ingredient is low, and start again when there is more? Nothing should stop because there is a lot of its product: the storage grows instead
- [ ] Cut the power and switch it on again. Does it pick up where it was?
- [ ] Switch it off and on from the computer.
- [ ] Print it again over the running machine. Nothing may be lost.
- [ ] Do the same with the turned file.

**Put it into the plan**

- [ ] Which part of the growth order is it? Everything in its recipe, its blocks and its power has to exist by then.
- [ ] Is every brick between it and the spine from the same part or an earlier one?
- [ ] Who supplies it, and is that enough? What else uses the same ingredient?
- [ ] Regenerate the module list and slot catalog with `setup/machines.py`, then connect or let `scripts/factory.lua` auto-detect the slot on the computer.

## 3. Problems and fixes

### Bricks and lines

| What went wrong | Why | Do this |
|---|---|---|
| The building was one big shell, printed at once | Walls and floor were drawn per floor and not per machine | Every module brings its own floor, right wall, back wall and piece of the street. Empty slots get a brick as well |
| Shafts and cables hung out of the walls and lay on the floor | The lines ran at level 1 | Lines lie at levels 0, −1 and −2, under the floor and under the walls. Use an encased shaft: it is a full block, so you can walk on it |
| The spine stood outside the 64 × 64 blocks | It was added at the end, beside the rows | Draw the spine first, inside the plot. Everything else goes around it |
| Chain drives on both sides of a border didn't join | Chain drives only connect when they are placed as one piece | A row of chain drives has to be inside one brick. Cross a border with shafts only |
| The power stopped at a brick | A brick in the same row was missing | Print a row outwards from the spine. A slot without a machine gets the empty brick, which has the lines |
| Three rows fit on a floor, four were wanted | Streets on both sides of every row | Two rows share one street, and the rows across the street are turned by 180° |

### Power

| What went wrong | Why | Do this |
|---|---|---|
| Belts ran backwards in half of the rows | A gearbox in the line turns the direction around | All lines turn the same way. The rows across the street take their power through two encased cogwheels, which turn it back |
| Shafts broke when a motor was turned around | The line was still moving | Take the line apart first, then rebuild it |
| Fans did almost nothing | The belt was too fast for the wind | Fan at 32 rpm, belt at 16 rpm. An item has to be in the wind for about 7.5 seconds |
| Mixer stood still | A mixer needs 30 rpm, a water wheel gives 8 | Gear the line up to 64 rpm once, at the wheels |
| Steam engines gave a quarter of their power | One pump is not enough for 4 engines, or there was no charcoal | Two pumps at 64 rpm, and about 3 charcoal a minute |
| Steam could not start again after a blackout | The pumps need power themselves, and the line was overloaded | Every big load needs a clutch. The two fast alternators alone take 32,768 SU |
| The power use never went down | A Detector stops the ingredients, not the machine | The computer switches off machines that have nothing to do |
| Test looked fine, the real line did not carry it | A creative motor was in the line | Test with water wheels: 512 SU each, 24 in the room |

### Belts and machines

| What went wrong | Why | Do this |
|---|---|---|
| A mixer stopped with a full basin | The belt filled it with the first ingredient | Bring the second ingredient with its own Exporter, straight into the basin |
| The precision mechanism loop jammed | New sheets came in while the loop was full | Unfinished pieces go back through a return chest. While that chest holds anything, a comparator with a repeater stops the funnel for new ones |
| Half-finished mechanisms ended up in the storage | The funnel at the exit let everything out | Brass funnel with a filter set to *deny* the half-finished item |
| A saw made a mix of things | One ingredient has several saw recipes | Put a filter in the saw |
| The second crusher got nothing | A chute remembers one half of a double chest | Two single chests that face different ways |
| Deployers did nothing after the print | They were saved in the wrong mode | Save them set to *Use* |
| A deployer didn't dig clay | With an empty hand it never breaks blocks | Give it a stick, and filter the stick so nothing takes it away |
| Crafter waited forever | Empty slots | Crafter Slot Covers, or a redstone pulse. The infusion altar also starts with a pulse |
| Open pipes closed themselves | Pipes beside each other always join | Glass pipes, or one block between them |
| Doubled stone generators ran dry | Two rows drank from the same pool | One long row instead of two short ones |

### Printing

| What went wrong | Why | Do this |
|---|---|---|
| Cables and shafts in the floor were missing | "Don't Replace Solid" skips them, because there is ground | "Replace Solid with Any" together with "Protect Block Entities". The second one keeps full chests alive when you print again |
| The cannon stood still on an early print | A part of the blueprint can't be made yet | "Skip missing blocks", and print the same brick again later |
| No water and no lava, and no warning | The cannon can't place liquids | Pour by hand. Lids over the liquid come in the second print |
| Plants were missing | A seed goes in only where there is light and water | Print, pour, print again |
| Torches were missing | The block under them wasn't in the blueprint | Save the block with it |
| An arm lost its saws or harvesters | It started to turn while the cannon was still printing | The blueprint has a block of redstone beside the clutch. Break it when everything stands |
| An arm fell apart after a power cut | The bearing put it down | Set the bearing to "Only Place when Anchor Destroyed" |
| Refined Storage parts looked the wrong way | The cannon turns them by one step, and doesn't turn them with the blueprint | Save them one step back, and make an extra file for turned rows. Only use 0° and 180° |
| The computer cable was refused | The cannon asks for a Wired Modem for every cable block | Have enough modems in the chest |
| Building started inside a village | The ground wasn't checked | Look at the ground first. The brick starts 2 blocks below the surface |

### Storage

| What went wrong | Why | Do this |
|---|---|---|
| Everything worked, until the old factory was cut off | The new modules had been living on the old storage | Test from an empty storage |
| A chest swallowed hundreds of items before the Detector said stop | The Exporter is fast, the machine is slow | Regulator Upgrade in the Exporter, set to 8 |
| Some modules got nothing | One module took all of an ingredient, for example the wood | Every Detector watches the ingredient its module takes and keeps `16` of it for the others (and `256` of what the `64k` disks need, see [Autocrafting](#autocrafting)). Some items need more, because one order takes a lot at once: `1024` iron nuggets, `64` quartz and stone, `32` sugar cane |
| Casings, planks and processors stood still, and there were thousands of charcoal in the storage | The kiln never stopped and burned up to 52 logs a minute. The boiler needs 3, the big one 13 | Charcoal and planks are supplies, not products. Their Detectors watch what they **make** and run them below `512` charcoal and `256` planks. All other wood goes to the casings: 1.5 → 12 a minute of each kind |
| No redstone for anything, and hundreds of processors in the storage | In parts 6 and 7 redstone is only a by-product of washing iron, and every processor takes one. Without a limit they used up more than 1,000 redstone | The three processors are supplies too: their Detectors run the basic and improved ones below `256`, and the advanced ones below `64`, because each of those takes a diamond. That is enough for seven 64k disks |
| The storage went dark when all its lines were connected | 63 Regulator Upgrades and 14 Stack Upgrades take 16 FE/t each, together 1,232, and the first three alternators give 810 | Put these upgrades in only after `f3_storage_max` brought the other 12 alternators |
| The paid growth took casings, glass and diamonds by the thousand from outside | The machines that make them came late, and nobody waited for them | Print each machine as soon as the ones before it can pay for it, and wait for its goods. In that order the outside gave 116 casings, 24 glass and 18 diamonds |
| Four of the 44 sugar canes kept breaking off | Their sand had no water beside it | 40 canes, all next to water |
| Wood essence piled up beside a saw without logs | The Detector waited for logs, and switched off the very Exporter that orders logs from essence | The saw's Detector is set to *Under* 1,000,000,000, so it is always on, and its Exporter has an Autocrafting Upgrade |
| No planks for a chest, no string for a bow | A Precision Mechanism takes about 15 planks for its cogwheels, and a processor takes string for its binding. The storage orders these parts by itself, so no Detector saw it | These modules watch what they use up *indirectly*: Precision Mechanism waits below `64` planks, Train Track below `16` sturdy sheets |
| Kelp, cane, trees, crops and wool stopped for the night | Nobody was online. Plants and grass grow only within 128 blocks of a player, even in loaded chunks | Nothing to fix. Measure with somebody there |
| Generators delivered up to 11,000 blocks although their Detectors say 4,096, and the first disks were full after an hour | A Stack Upgrade in the Importers empties four full barrels before a Detector looks again, above all while the storage is short of power | Stack Upgrades only in part 8, with the diamond generators. Without them the generators stop within 10 blocks of 4,096, and the storage needs 576 FE/t less |
| Most machines sat idle at 256 | The Detectors watched the product and stopped at 256 | No product target: the module goes on as long as its ingredient lasts. Exporters on the Disk Drives keep ordering 64k disks, so the storage grows. Only the generators stop, at 4096 of their block: each makes about 450 a minute, far more than the rest can use |
| Exporters stopped for no reason | They were all set to redstone mode *High* | Only the one beside the Detector gets *High* |
| A farm switched itself off | Its Detector sits on the clutch, where the signal means the opposite | There the Detector is set to *above*, and the Importer to *High* |
| Gunpowder never came out | Washing makes many by-products and the Importer was too slow | Stack Upgrade in the Importer of washing plots and of the planks |
| The vault took nothing and the storage ran full | A computer cable added by hand lay on the storage cable under the External Storage: the lines in the floor sit lower than you think | Add blocks to a printed brick by printing the brick again, or check it against its file |
| The disk drive wasn't connected | It doesn't connect through its front | Cable on another side. Check it in the turned file as well |
| The storage was dark after the print | The slow alternator alone is too weak | All three alternators: 90 FE at 64 rpm, 360 FE each at 256 rpm |

### Autocrafting

| What went wrong | Why | Do this |
|---|---|---|
| A machine waited for something only the storage can craft | Its Exporter didn't order it | Autocrafting Upgrade in the Exporter |
| Brass had no zinc | Gunpowder takes the crushed zinc and returns nuggets, 9 from each | Pattern for 9 nuggets → 1 ingot. The same for copper and gold |
| Andesite Alloy had no iron nuggets | Iron rods and sheets had turned them all into ingots | The Detector keeps 16 of the ingredient, so no module empties it |
| No clay, no terracotta | Nothing made mud, and terracotta wants the clay block while the Clay plot gives balls | A Mud generator (water and dirt, nothing used up) and a pattern for the clay block |
| The sheep weren't sheared | Nothing crafted Shears | Shears are in the tree now, so the storage crafts them |
| The exporters on the Disk Drives never ordered a disk | They touched only the drive (with their front), the alternator and each other: they were not on the network | A storage cable along their tops, joined down beside the last drive |
| The disk order stalled with everything there | The storage was 100% full: crafting needs room for the parts in between | At 95% the computer stops every machine but the power until the new disk is in |
| Wood, redstone and copper ran out beside full chests of essence and nuggets | The storage can turn them into the real thing, but nobody ordered it, and the modules only look at the finished item | An **Autocrafting Upgrade** in the Exporter that takes the item. **Auto-Stock** in `factory.lua` can do it too, but it is off by default, because it can crash the server (see [scripts](scripts.md)) |
| The disk orders never started | Other modules took the iron and redstone first: rose quartz alone eats 8 redstone at a time | For what the 64k disks need, the Detectors keep 256 instead of 16, except in the modules that make a disk part themselves (string, glass, silicon, processors): there it stays 16, or they wait for ever. That much stays for the disk orders |
| The storage filled up before the first 64k disk, and then nothing could move | The generators and the by-products (zinc nuggets, slabs) fill it faster than disks come | The vault gets priority −1, so it fills last. When it is half full, the computer runs only the machines the disks need, until a new disk is in a drive |
| Too little redstone for processors and disks | Washing crushed iron was the only source | A Redstone crop in part 5: 8 essence make 12 redstone |
| After a day alone, all 18 disks were full, the boilers went out and the storage was dark | By-products (222,000 zinc nuggets) filled every disk. The guard then paused Wood Essence, and the trees alone can't feed the big boiler | Wood Essence is never paused while fuel is low, and the Overflow Valve burns the largest stock above 75% (switch **Auto-dump** on in **Doctor → Overflow**) |
| No slime balls, so no processors and no disks | The site is not a slime chunk, so no slimes appear | A Slime crop in part 5: 3 essence make 8 slime balls. The slime farm is only an upgrade now, for sites with a slime chunk below y 40 |
| Jobs hung and never finished | Patterns were replaced while jobs were running | Wait until the list is empty, then change patterns |

### Farms

| What went wrong | Why | Do this |
|---|---|---|
| Some trees were never cut | At 64 rpm the arm jumps past them | 16 rpm for the tree arm |
| Crops popped off once the next floor was built | The ceiling took the light | Torches or lanterns in the field, with light 9 or more everywhere |
| Farms gave almost nothing | Plants are slow | A growth accelerator under every plant, about 8 times as fast. The trees first. Two under each plant are faster still, see [below](#growth-accelerators-add-up) |
| Wood was short everywhere | Trees give 9 logs a minute, even with accelerators | Wood Essence: 3 make 16 logs, about 5 times the trees |
| No slimes came | They only appear in a slime chunk, and only below y 40 | Look for one first, or use the Slime crop. Only the smallest slimes drop slime balls |
| The slime farm stopped although nothing had changed | Somebody stood in the same place for hours. Monsters that walk to the edge of the loaded area freeze there, never disappear, and count towards the limit of 70. With 85 of them nothing new appeared anywhere | Walk away and come back, or log in again. A lit area around the factory helps |
| Slimes got stuck on the crushing wheels | They are wider than the gap | A water ditch and drills |
| Nothing grew while nobody was there | The chunks have to be kept loaded | Force-load the 4 × 4 chunks |
| Aluminum, glowstone, dye or diamond needed the plant to pay for its own seeds | There are no extra seeds in this pack. A full field takes 51 | Plant about 8 with "Skip missing blocks", then print again |

### The computer

| What went wrong | Why | Do this |
|---|---|---|
| The computer saw nothing | Wired modems are off after a print | Right-click each one until it is red |
| Cables in one line didn't join | They were placed all at once by command | Let the cannon print them, or place them one after another |
| A relay switched off the wrong side | It faces the clutch on the left, and on the right in fan plots | The side is in the machine list |
| Machines were connected one place off | A farm's interface logs out and in when its arm comes by | The program waits for the arm and ignores interfaces that come back |
| Harvests were counted twice | The arm still held the rest when it came back | The program counts only what is new |
| "Chest full" on farms that were fine | Interfaces aren't chests | They are left out of that check |
| A machine was "not found" after a reprint | A new block gets a new name | Connect it again |
| A relay forgot that it was on | It was reloaded with its chunk | The program sends the signal again |

### Supply

What one module makes in a minute, and what usually runs out first:

| | |
|---|---|
| **Plenty** | Cobblestone and the ores 450 · Stone 210 · Oak Planks 280 · Iron Nugget 160 to 210 · Shaft 87 |
| **Enough** | Stone Bricks 43 · Zinc and Copper Ingot 34 · Brass Sheet 30 · Andesite Alloy 23 · Glass and Copper Sheet 20 |
| **Short** | Oak Log 9 · Gunpowder 8 · Processors 4 · Lava about 0.6 buckets, shared by obsidian and sturdy sheets · Red Wool 1 to 2, and with it String |

- Look at what *else* uses the ingredient. Oak logs go into charcoal, planks, casings and the brass burner at the same time.
- The building itself is the largest customer: about 53,000 stone bricks. The module makes 43 a minute, but the Stone plot makes 210, so craft the rest from stone.
- If a module is too slow, look at how it works first:

| Machine | What limits it | What helps |
|---|---|---|
| Fans (washing, smelting) | The andesite funnel at the input chest hands over one item at a time. The fans do up to 16 as fast as one | A brass funnel there. About three times as much, no extra power. A stack of 64 is too much: it leaves the belt unfinished |
| Saw, press, mill | They take one item at a time, whatever lies on the belt | The second lane |
| Crushing wheels | The wheels, and the Exporter, which brings about 72 items a minute | The second lane, it has its own Exporter |
| Farms | The plants | A second farm |

- Stack Upgrades in the Exporters are not needed for this. Each costs 16 FE/t, all the time.

### Growth order

The factory builds itself, so the order matters as much as the machines.

| What went wrong | Why | Do this |
|---|---|---|
| The order worked as a list of recipes, not as a building | A brick has power and storage only when every brick between it and the spine stands. 8 bricks had a later one in front of them | In every row, the parts count up from the spine outwards |
| Modules of an early part stood on a floor that comes later | The floors were sorted by theme | Sort by what each machine needs, not by floor. A floor can be begun in one part and finished in a later one, as long as its spine and hall stand first |
| The power ran out in the middle of part 4 | 24 water wheels give 12,288 SU. Up to the gold ingots the machines take 11,968, and one more is too much | Steam comes exactly there. Add up the SU in building order, not per floor |
| Steam stopped the whole factory the moment it was connected | Its own pumps and deployers need 1,536 SU before the engines give anything. Together that was 13,504 of 12,288 | Make room first: a lever on the clutch of the two gold machines. With 12,096 SU the engines start, then take the levers off |
| Steam had no fuel | Charcoal stood on the last floor | What a machine burns belongs to the same part as the machine |
| A module needed itself | The press needs iron sheets, which a press makes | The first few are made by hand, once. Count them: they are the real cost of the start |

The print order in [`stages.tsv`](../schematics/1.21.1/factory/stages.tsv) was worked out so that the factory pays for itself, and printed that way in the game. Power used and available: about 10,400 of 12,288 SU before the boiler · 37,056 of 77,824 after part 5 · 73,920 with the storage lines and the alternators of part 6 · about 277,000 of 307,200 at the end.

To check a new order, go through it brick by brick with four questions: can every block in it be made by now, is it connected, is there enough power, and does its ingredient already exist?

### Upgrades, measured

Measured on the test server (CobbleGen Galore 0.2.9, Mystical Agriculture 8.0.29), one block at a time.

| Block Generator | Made of (6 of it, 2 glass) | Blocks a second | A minute |
|---|---|---|---|
| Stone | Smooth stone | 2 | 120 |
| Copper | Copper ingots | 4 | 240 |
| Iron | Iron ingots | 8 | 480 |
| Gold | Gold ingots | 16 | 960 |
| Emerald | Emeralds | 32 | 1,920 |
| Diamond | Diamonds | 64 | 3,840 |
| Netherite | Netherite ingots | 64 | 3,840 |

Each tier doubles the speed, except that emerald is slower than diamond and netherite is no faster than diamond. A plot with four stone generators makes about 480 a minute. Most plots stop at 4096 anyway, so a faster generator only helps where its blocks run out. In the test none did: the Crimsite plot was full while the iron waited for the crusher, so a faster crusher helps the iron more than a faster generator.

| Farmland under an Inferium crop | Inferium Essence a harvest |
|---|---|
| Farmland or Inferium Farmland | 1 |
| Prudentium Farmland | about 1.5 |
| Tertium Farmland | 2 |
| Imperium Farmland | about 2.5 |
| Supremium Farmland | 3 |

Farmland and an essence make that essence's farmland, so the plot can be upgraded tile by tile (or right-clicked in place with `essenceFarmlandConversion = true`). 4 essence and an Infusion Crystal make 1 of the next tier; `1` Master Infusion Crystal (`8` Prosperity Shards, `1` Diamond, `6` Supremium Essence) has infinite uses.

All Growth Accelerator tiers (`Inferium` through `Awakened Supremium`) share the exact same `10 s` cooldown (`growthAcceleratorCooldown = 10` in Mystical Agriculture 8.0.29) and only differ in how far up they reach (`12` to `72` blocks). A better tier is therefore no faster, **Inferium Growth Accelerators are enough**.

#### Growth accelerators add up

Accelerators stacked under the same plant each give their own push. The `_max` files of the eight essence crops put **two** under every plant (`l = -1` and `l = -2`, both inside the floor), also under the 17 tiles the harvest arm covers while the plot is printed. Those 17 are planted by hand once the arm turns. Measured in the running factory on 25 December 2026, harvests a minute for a whole field:

| Field | One layer, 51 plants | Two layers, 68 plants |
|---|---|---|
| Aluminium, Diamond, Glowstone, Inferium, Light Blue Dye, Redstone, Slime | 7 to 8 | 18 to 20 |
| Wood | 7.5 | 19.7 |

The arm keeps up at 64 rpm. A third layer gave Wood only about a quarter more. It would hang into the room below, so it is not in the files.

- **What it costs:** 85 more accelerators for each field, that is about 116 Prosperity Shards, 29 diamonds and 174 Inferium Essence.
- **Where it helps:** Diamond while the factory is being built, and Wood always. All of them are upgrades: the fields work without any accelerator, only slower ([Shards](ontogenesis.md#shards-start-with-60-add-the-rest-later)). The other six pile up in a finished factory, so they come last. Aluminium only looks short: the factory turns all of it into wire, and nothing uses the wire up.

#### Spare seeds

A harvest sometimes gives a second seed: 10% of the time, 20% on farmland of the crop's own tier (not in All the Mods 10, it switches spare seeds off). Wood is a tier 1 crop, so its upgrade uses Inferium Farmland. In the Wood plot a **Seed Reprocessor** in the corner turns each spare seed into 2 essence, about 6 seeds a minute. It burns charcoal and always leaves 64 seeds in the storage. To switch it off, take the item out of its upper Exporter.

### Part 8: Max upgrades (ontogeny)

After Part 7, upgrade the factory to max tiers in this exact order (selectable via **Max tiers (Part 8)** in the floor plan and `8 ... *_max.nbt` in `stages.txt`):

1. **Steam power max (`f2_power_max.nbt` — Stage `8 001`):** Dismantle/wrench the old `f2_power.nbt` boiler machinery first (`65` blocks are omitted, `42` block entities change, and updating `encased_chain_drive` in place disconnects Create's rotation graph), then upgrade `Steam power` inside its `17 × 16` room from 1× `2×2×4` boiler (`4` engines = `65,536 SU`) to **2× `3×3×4` Level-9 boilers (`18` Steam Engines = `294,912 SU`, `307,200 SU` total with Water power)** heated by `18` regular Blaze Burners (Charcoal/Oak Logs via `12` side Deployers + `6` upward Deployers at `l = 0`) and `6` separate Mechanical Pumps at 64 RPM (`96 mB/t` per boiler). Build this first so Part 8 storage, upgrades, and full-factory RS2 power (`~1,936 FE/t` once Floor 4 is wired) never brown out.
2. **Storage & Control max (`f3_storage_max.nbt` — Stage `8 002`):** Upgrade `Storage and control` in place (additive — existing drives/grids/vault stay untouched):
   - **Disk Drives (`12` total, `96` slots):** adds `8` Disk Drives behind the wall (`x = 18..25, y = 9`) with top Exporters (auto-crafting `64k_storage_disk`, plus `4096b_fluid_storage_disk` on the last drive) and CC wired modems (`factory.lua` counts all `96` slots automatically) — up to `~6.0M` items + `16,384 buckets` of fluid.
   - **Autocrafters (`36` total, `324` pattern slots) + Management:** stacks `18` more Autocrafters directly above the existing row (`x = 12..20, y = 6, l = 3..4`, zero extra cables), puts `4× Speed Upgrade` in all `36` Autocrafters, adds **Autocrafter Manager** (`10, 6, 2`) and **Autocrafting Monitor** (`11, 6, 2`) right above the Pattern & Crafting Grids, and loads the `4096b` fluid disk chain (`256b` / `1024b` / `4096b` parts + disk), Manager/Monitor patterns, and Overflow/Utility patterns (`174/324` slots filled in [`patterns.md`](../schematics/1.21.1/factory/patterns.md)).
   - **RS2 Power Bank (`7` Controllers, `15` Alternators):** adds `6` more RS2 Controllers (`7,000 FE` combined buffer, fixing the single-controller `1,000 FE` tick cap) and `12` more 256-RPM Alternators behind the existing 256-RPM gear train (`14 × 256 RPM + 1 × 64 RPM = 5,130 FE/t`; the finished factory uses about 3,700. Each fast alternator takes 16,384 SU, so more of them than you need only blocks the machines), comfortably carrying all `36` Speed-upgraded Autocrafters, `12` Disk Drives, Regulator Upgrades, and Stack Upgrades with zero brownouts.
3. **Second lanes (9 plots — Stage `8 010..018`):** the four ore crushers, quartz, stripped logs, gravel, copper sheets, aluminium plates. Together about 5,000 SU.
4. **Mystical Agriculture → Supremium Farmland (8 crop plots, 544 tiles):** no longer part of the end. The cannon takes plain Dirt for it (`68` per plot), so each `_max` crop file is printed right after its crop in parts 4.2 and 5, and once more when there are accelerators for the second layer. `Inferium` yields `3×` as much on it, and the other crops give more seeds back. Wood gets Inferium Farmland instead.
5. **CobbleGen Galore → Diamond Block Generators (11 plots, 41 generators — Stage `8 200..300`):** Craft `cobblegengalore:block_gen_diamond` (`6` diamonds + `2` glass each; `64/s`, same speed as Netherite), break the old `block_gen_stone` block entities (leave **Protect Block Entities** ON: with it off the Wired Modems are replaced too and come back switched off), and put a **Stack Upgrade** in each generator plot's RS2 Importer (`floors.py upgrades`).
   - Verified from `cobblegengalore-1.21.1-0.2.9.jar` recipes and live tests:
     - `Cobblestone`, `Crimsite`, `Asurine`, `Andesite`, `Veridium`, `Diorite`, `Netherrack`, `Ochrum` (`speed: 2`, no fluid consumed) run at full `64/s`; `Mud` (`speed: 1`, no fluid consumed) runs at `32/s`.
     - `Stone` (`consumeLeft: true`) consumes adjacent water per cycle, but the plot's 2-wide water pool (`wet = [3, 4]`) regenerates indefinitely without draining (`WATER_STILL_PRESENT` verified live).
     - `Obsidian` (`consumeRight: true`) consumes adjacent lava per cycle, supplied by the fluid pipe from Floor 4 Lava.
6. **Module displays (Stage `8 401..404`):** one 2 × 1 display for every slot, the free ones too, always at the same place: on the left wall at eye height, with the modem below it on the computer line.
7. **Free bonus & utility autocrafting patterns (`174` total in [`patterns.md`](../schematics/1.21.1/factory/patterns.md) — `162/162` base + `12` Part 8 patterns):**
   - **Part 8, IE & RS2:** `sugar`, `speed_upgrade`, `stack_upgrade`, `external_storage`, `interface`, `redstone_block`, `iron_bars`, `peripheral_casing`, `rs_bridge`, `block_gen_diamond`, `wired_modem_full`, `redstone_relay`, `ingot_aluminum`, `connector_redstone`, `wirecoil_redstone`, `connector_bundled`.
   - **Create tools & logistics:** `encased_chain_drive`, `speedometer`, `stressometer`, `wrench`, `goggles`, `filter`, `redstone_link`, `content_observer`, `rotation_speed_controller`, `adjustable_chain_gearshift`, `smart_chute`.
   - **Vanilla redstone, building & tools:** `stone_brick_slab`, `repeater`, `observer`, `piston`, `sticky_piston`, `firework_rocket`, `diamond_pickaxe`, `scaffolding`, `bamboo_block`.
6. **Floor 1 Bamboo plot (`[1,32]`, `17` wide, Part 7, `F1-R3-S1`):** Waterless plot (`66` `minecraft:bamboo` shoots on `minecraft:dirt` over `66` `inferium_growth_accelerator`). Because Create's Mechanical Harvester does not cut bamboo stalks in 1.21.1, the arm uses **8 horizontal `create:mechanical_saw` blocks** at `l = 2` (glued to the oak plank arm and geared down via a 2-stage cog reduction to **16 RPM**, matching the tree arm) to harvest at level 2 while leaving the bottom shoot intact to regrow. Feeds the `scaffolding` and `bamboo_block` patterns.
7. **Storage Overflow Valve + Toggleable Incinerator (inside `Storage and control`):** A buffer barrel at `(28,12,1)` connected to the CC wired network receives bulk exports from `rs_bridge.exportItem` and drops 64-stacks through a `create:smart_chute` into a pickup pit bordered by a waist-high `stone_brick_slab` curb (`(28,9,2)`). Underneath sits a **failsafe inverter**: a `redstone_wall_torch` (`(31,9,1)`) keeps a `sticky_piston` extended with a cobblestone floor sealing the `lava` source below by default (`SAFE` pickup mode). Toggle the manual lever once after pouring lava (or let `factory.lua` `v0.6.1+` auto-prime the bound relay) to ensure the cobblestone pit floor extends. Powering that inverter block via either the manual `lever` (`(32,9,2)`) or the CC `redstone_relay` (`(32,9,0)`, `"front"`) extinguishes the torch, retracts the floor to burn dropped items in lava, and lights the `redstone_lamp` indicator (`(32,10,1)`).
8. **Mob-safe Floor 1 doors & Steam Power lighting (handover update):** All 4 Floor 1 east doorways use recessed zombie-proof double **Iron Doors** (`dx = 62`) with an exterior `stone_button` (`dx = 63, dy = 1` / `l = 2`) on the stone-brick jamb and an interior `stone_pressure_plate` (`dx = 61, dy = 0` / `l = 1`), and Steam Power adds two lanterns (`(8,4)` and `(8,14)`) so all 4 floors have **0** unlit spawnable tiles (with a bottom-slab and glass roof).

## 4. Known Quirks & Independent Run Verification

- **Red wool / string throughput:** Three sheep give 1–2 wool/min; keep a `>= 16` buffer on shared `red_wool`, `sand`, and `sugar_cane` if running on-demand crafting tests.
- **Immersive Engineering (`Aluminium Ingot`, `Aluminium Plate`, `Aluminium Wire` + IE connectors/wire):** Verified end-to-end live in `12.4.2-194` after Part 8 (`8 001` + `8 002`) resolves Part 7's `1,936 FE/t` RS2 power demand.
- **Full server restart:** Verified live (`factory.lua` v0.6.1 auto-restarts unattended, reloads `.factory`, re-applies relays, and maintains `307,200 SU` + `SAFE` Overflow Valve at `3.8ms` avg MSPT).
- **Crafted RS2 storage disks do not self-initialize (confirmed in RS2 `2.0.9`):** Both `64k_storage_disk` and `4096b_fluid_storage_disk` crafted and inserted directly by Exporters lack `refinedstorage:storage_reference` (`0` capacity) until held in a player inventory (`inventoryTick()`). Hold newly crafted disks in your inventory before inserting them into Disk Drives, and keep empty Drive Exporters paused/unconfigured until populated; `factory.lua` `v0.6.1` detects uninitialized disks (`UNINIT:n`) and prevents them from falsely releasing the storage guard.
