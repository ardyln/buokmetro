# CC:Tweaked Scripts

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts** · [Building a Factory Module](modules.md)

## Station Controller ([`startup.lua`](../startup.lua), `v0.0.9`)

Runs on computer `#45` in both station schematics: [`west_facing_station.nbt`](../schematics/1.18.2/west_facing_station.nbt) (1 platform) and [`northsouth.nbt`](../schematics/1.18.2/northsouth.nbt) (2 platforms, each with its own computer `#45`). It shows Create's train information on the monitors above the platform, and opens the right platform doors and lamps for the train that has stopped.

### What it's wired to

- **`train_station`:** the Create Train Station, seen through CCCBridge (`create:track_station`). The script asks it whether a train is there (`getPresentTrain()`), the train's name (`getTrainName()`) and the station's name (`getStationName()`).
- **`create_target`:** a CCCBridge target block (`cccbridge:target_block`) fed by two Create Display Links on the Train Station:
  - line 1 (`target.getLine(1)`): the next arriving trains (`create:track_station_source_station_summary`);
  - line 2 (`target.getLine(2)`): the status of the train at the platform (`create:track_station_source_train_status`).

  The script sets the width to 144 (`target.setWidth(144)`) every second so long lines aren't cut off.
- **`monitor`:** all monitors on the cable above the platform. Each platform beam has five `2×1` advanced monitors, with six single-block normal monitors between and around them. The gaps keep CC:Tweaked from merging the five into one long screen. `terminal()` makes a stand-in screen (`multiTerm`) that sends every drawing call to all of them, at text scale 0.5.
- **`bottom`:** bundled redstone into an Immersive Engineering bundled connector under the computer. Redstone Wire Coils run from it to 16 Immersive Engineering redstone connectors under the door wall, set to output (`ioMode = 2`) on channels `0–15`.
- Both stations also have a speaker on the cable. The script doesn't use it.

### Door codes

Each train's name ends in a number in brackets, like `[16770]`. The number says which doors to open, so the stations need no list of trains. When a train stops, `door()` reads the number:

```lua
tonumber(string.match(station.getTrainName(), "%[(%d+)%]"))
```

and sends it straight to `rs.setBundledOutput("bottom", mask)`.

Each bit of the number is one channel: channel `ch` is worth `2^ch` (CC's bundled colours, from `white` = `1` to `black` = `32768`). Channel `ch` powers the lamp (`y = 3`) and the door (`y = 4..5`) above its connector. Along the 16-block door wall the doors go hinged, sliding, sliding, and repeat:

- **Channels `0, 3, 6, 9, 12, 15`** (`1, 8, 64, 512, 4096, 32768`): one hinged door (`mcwdoors:warped_stem_glass_door`) with lamp `chipped:redstone_lamp_15` (`chipped:reinforced_redstone_lamp` in 1.21.1).
- **Channels `1–2, 4–5, 7–8, 10–11, 13–14`** (`2/4, 16/32, 128/256, 1024/2048, 8192/16384`): five pairs of sliding doors (`create:framed_glass_door`, right and left leaf) with lamp `chipped:redstone_lamp_6` (`chipped:reinforced_white_redstone_lamp` in 1.21.1).

| Train | Code | Binary (`ch 15 → 0`) | Channels | Doors that open |
|---|---:|---|---|---|
| `(M1) Spawn – Agaköy [16770]` | `16770` | `0100 0001 1000 0010` | `1, 7, 8, 14` | 4 sliding leaves, in bays 1, 3 and 5 (3 carriages) |
| `(M2) Spawn – Penbeköy [65]` / `(AGARAY) Agaköy – Agatepe [65]` | `65` | `0000 0000 0100 0001` | `0, 6` | 2 hinged doors (2 carriages) |
| `(M2) Fabrika – Penbeköy [73]` | `73` | `0000 0000 0100 1001` | `0, 3, 6` | 3 hinged doors (1 carriage) |
| `bakım aracı [1]` | `1` | `0000 0000 0000 0001` | `0` | 1 hinged door (maintenance cart) |
| No code in the name | `28086` | `0110 1101 1011 0110` | `1, 2, 4, 5, 7, 8, 10, 11, 13, 14` | All 10 sliding leaves |

To set up a new train, add up `2^ch` for every channel whose door should open, and put the sum in brackets in the train's name.

### Main Loop (`loop()`)

Every second (`os.sleep(1)`) it redraws the monitors:

- **Row 1:** `<station name> - <os.time()>`
- **Row 3:** the next trains (`target.getLine(1)`)
- **Row 8:** the train at the platform (`target.getLine(2)`)

Then it sets the doors and the screen colour:

- **No train** (`getPresentTrain() == false`): output `0`, so all doors close and the lamps go off. Black screen.
- **Train with a code** (`pcall(door)` works): the doors in the code open. Green screen.
- **Train without a code** (`pcall(door)` fails): red screen, `"HATA: Kapi pozisyonu tespit edilemiyor. Tüm sürgülü kapilar açlacak"` on row 7 ("Error: can't find the door positions. All sliding doors will open"), and output `28086`, which opens all the sliding doors.

### Hourly Update (`updater()`)

Runs at the end of every loop. Once the computer has been up for an hour (`os.clock() > 3600`), it shows `"Metro Yazilimi Guncelleniyor"` ("updating the metro software"), deletes `startup`, downloads the newest [`startup.lua`](../startup.lua) from this repo (`raw.githubusercontent.com/ardyln/buokmetro/main/startup.lua`) with `wget`, waits 10 seconds and reboots (`os.reboot()`). The download URL ends in `?<os.clock()>=<os.time()>`, which changes every time, so no old cached copy comes back.

### Notes

- Up to version `0.0.8` the script downloaded itself from a GitHub Gist. The Gist now holds version `0.0.9`, so stations still on an old version move to this repo at their next hourly update.
- `updater()` saves the file as `startup`, without `.lua`, but this repo calls it [`startup.lua`](../startup.lua). Use one name on the in-game computer, or comment out `updater()` if you run your own copy or have no internet.
- `updater()` needs CC:Tweaked's internet access. The server turns it on or off with `enabled` under `[http]` in `computercraft-server.toml` (on by default).
- `if pcall(door) then door() ...` runs `door()` twice when it works: once inside `pcall` and once right after. This does no harm, because sending the same output twice changes nothing.

## Ferry & Elevator Scripts

- [`scripts/vapur_startup.lua`](../scripts/vapur_startup.lua): Sanayi ferry pier (`vapur`, computer `#11`). Turns `top` on for 30 seconds (prints "stop"), then off for 5 (prints "start"), over and over, for the tug dock.
- [`scripts/asansor_startup.lua`](../scripts/asansor_startup.lua): Spawn – Belediye elevator (`asansor`, computer `#49`). Turns `left` on for 1 second, then waits 10, over and over. The pulse starts the sequenced gearshift.

## Block Generator Turtle ([`scripts/blockgen_turtle.lua`](../scripts/blockgen_turtle.lua), `v0.2.0`)

Builds the first farm of the [dependency tree](https://ardyln.github.io/buokmetro/tree/) from a chest of materials: a row of Block Generators (CobbleGen Galore), one for each kind of block you want. Then it carries the blocks they make to a second chest. Tested in the game (Create 6.0.10, CobbleGen Galore 0.2.9, CC:Tweaked 1.120.2): building, collecting, and going on after the turtle was taken away halfway.

### Setting up

1. Clear a flat plot, 5 wide and as long as the number of generators plus 2. The turtle never breaks blocks.
2. Put the turtle on the ground in front of the plot's **left** corner, facing the plot. The plot starts 1 block ahead and goes to the right.
3. Put a chest **behind** the turtle for the materials, and one on its **left** for the finished blocks. Leave one slot of the materials chest free.
4. Put the script on the turtle as `blockgen`: drag the file onto its screen, or

   ```
   wget https://raw.githubusercontent.com/ardyln/buokmetro/main/scripts/blockgen_turtle.lua blockgen
   ```

### Using it

Type `blockgen` to open the menu. Arrow keys move, Enter chooses, Q goes back. On an advanced turtle the mouse works too.

- **Build generators:** choose the blocks and how many generators each gets. The next screen lists what the chest needs and what is missing, and updates while you fill it.
- **Collect blocks:** carries the finished blocks to the second chest every minute and counts them. Q stops after the round, with the turtle back on its spot.
- **Test the generators:** checks again that each one makes the right block.
- **Start after a restart:** collects again by itself when the server restarts.
- **Forget this plot:** to build something else. Clear the plot yourself first.

The same without the menu:

| Command | What it does |
|---|---|
| `blockgen plan andesite crimsite` | Lists what the chest needs, and what is missing |
| `blockgen build andesite crimsite` | Builds it and tests it |
| `blockgen run` | Collects the blocks |
| `blockgen auto` | Turns starting after a restart on or off |
| `blockgen reset` | Forgets the plot |

It can make cobblestone, andesite, diorite, granite, tuff, calcite, end_stone, asurine, crimsite, limestone, ochrum, scoria and veridium, up to 14 generators in a row. Stone and obsidian are left out because they use up the water or the lava.

### Materials for 4 generators

52 cobblestone, 4 Block Generators, 4 water buckets, 4 lava buckets, 4 barrels, 1 of each block you want to make, and about 5 coal (charcoal or logs work too). Cobblestone needs no sample of its own, only 1 more from the same stack. The empty buckets come back.

### What it builds

From left to right: wall, water, generator, lava, wall. The sample block goes under the generator and a barrel on top. The lava gets a lid, because open lava can start a fire next to a wooden barrel. One generator makes 2 blocks per second (calcite and end stone: 1) and stops when its barrel is full.

### If it stops halfway

After a server restart or an unloaded chunk, put the turtle back on its start spot, facing the plot, and choose **Go on building** (or give the same command again). It goes on where it stopped. Turtles only work in loaded chunks, and in claimed land the claim has to allow them.

The wall block, the barrel and the waiting time can be changed at the top of the script.

## Growth tracker ([`scripts/growth.lua`](../scripts/growth.lua), `v0.1.1`)

A checklist for [building the factory](ontogenesis.md). It knows all 155 steps and 47 upgrades, in printing order. Works on a turtle or a computer, alone or together with `factory.lua`.

```
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth.lua
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_data.lua
growth
```

At the first start it asks for the corner of the factory (lowest X and Z, and Y of the ground floor).

| Page | What it shows |
|---|---|
| **Next** | The next print: file, position and rotation for the Schematic, what to **Bring**, what to do **By hand**, which storage blocks to **Set**. **Done** goes on to the next one |
| **Steps** | All steps. `x` stands, `>` is next. Click one to open it. **All before** ticks off everything up to there |
| **Upgrades** | What can wait: accelerators, Seed Reprocessor, second lanes, Diamond Generators, displays |

Keys: `N` next, `S` steps, `U` upgrades, `1` to `4` the pages of a step, `D` done, `C` check, `Q` quit, arrows to scroll.

### A turtle that looks by itself

A turtle with a **Geo Scanner** (Advanced Peripherals) has a **Check** button. It flies to the plot, looks 8 blocks around itself, compares what it sees with the schematic, and flies home. It counts accelerators one by one (`10/16`).

- **Home:** put the turtle at `dx 32, dy 0, dz 44` from the corner, in the print yard. Its flights start and end there. `HOME` at the top of the script changes that.
- **Fuel:** put charcoal in the turtle. One look takes 1 to 5 pieces, **Check all** about 20 and 11 minutes. It says so when it needs more, and does not leave without enough.
- It has no pickaxe and never breaks or places anything. If something is in its way it waits 10 seconds, then turns back.
- If the server stops while it is in the air, it finds its way home when you start `growth` again.
- It never takes the mark off a print by itself: what is marked but not there it only reports. Only accelerators are counted anew each time.

A turtle **can't start a print**. The Schematicannon takes nothing from a turtle, does not react to redstone, and computers can't talk to it (tried with Create 6.0.10). Loading the Schematic and pressing Play stays with you. But a cannon that is running already waits for its blocks, and a turtle can bring those: see [Growth builder](#growth-builder-scriptsgrowth_buildlua-v035).

### Sharing the list

Put a **Wireless Modem** on the turtle and one on a free side of the factory's computer. Both then keep the same list, and the newer mark counts. The turtle can lead you through parts 2 to 5, and the monitor takes over from part 6. Change `CHANNEL` in the script if two factories are near each other, or set `WIRELESS = false` to keep the lists apart.

## Growth gatherer ([`scripts/growth_gather.lua`](../scripts/growth_gather.lua), `v0.6.3`)

Part 1 of the factory: one turtle that starts with a little coal and fells trees, mines, smelts and crafts what the first prints need. It needs CC:Tweaked, and Advanced Peripherals for the Geo Scanner that it makes itself.

> Tested on 27 December 2026 in normal terrain with the versions and recipes of All the Mods 10, in one clean run from 16 coal, 1 Nether Quartz and 15 string through all lists, 50 diamonds and 210 Prosperity Shards included. The goods of an earlier run fed a factory from nothing. Times at normal speed, with the area loaded:
>
> | Until | Hours, about |
> |:---|---:|
> | Geo Scanner and first cannon | 1 |
> | Spine and yard: you can start to print | 4 |
> | Part 2 and floor 2 | 12 |
> | Everything for the crops | 13 |
>
> It asked for two things: 4 Ochrum and 4 Asurine, which were not within its range, and to empty its chests when they were full. It stands still while they are full, says so on its screen and in its reports, and goes on when there is room, so take finished goods out now and then. A bug that is fixed now cost it more than an hour.
>
> Have the Nether Quartz and the string in its chest **from the start**: without them it can't make the scanner and digs blindly.

1. Take a turtle with a **Diamond Pickaxe on the left** and a **Crafting Table on the right**. Put it on level ground in a forest, looking at the trunk of an oak, with 16 coal in its first slot.
2. Start it with the height it stands at (the second number of F3): `growth_gather 63`.
3. Look into its chest now and then. It shows on its screen and in `gather.log` what it can't find itself, for example *1 quartz (the Nether)*. Put that into the chest in front of it. It goes on with other things meanwhile.

- **It works through lists**, one after the other: tools for itself, the Geo Scanner, the first cannon, coal, the blocks of the spine and the yard, part 2, floor 2 until its machines are linked, the crops. They are in `GOALS` at the top of the script; change the numbers or leave lines out.
- **Fuel is wood.** It plants a sapling where it felled a tree and a grove around its home (`TREES`, 16), comes back when they have grown (`GROW`, 20 real minutes, so skipped nights don't matter), searches the woods again 45 minutes after it found no more trees (`AGAIN`), and makes its own charcoal. It comes home with at least `FUEL_MIN` left. When it is low on fuel it fells the trees next to its home and makes short trips for coal, down to about 120 fuel; below that it asks for coal. `REPLANT = false` switches the planting off.
- **It digs:** trees and tunnels up to `RANGE` (64) blocks around its home. `set gatherer.range 32` on the turtle changes that and survives an update of the script. After a start with a larger range it looks again for what it had given up on. Don't start it beside something you have built. With the scanner it takes dirt and sand from the surface, more than 30 blocks away from home.
- **Areas it must not dig in** (optional), for example the site of the factory: `set gatherer.keepout -23,-56,40,14` on the turtle, then start it again. The numbers are two opposite corners seen from its home: to the right, forward, to the right, forward (left and back are negative). Four more numbers add another area. It takes nothing there, plants nothing there and flies over whatever stands in it, but still digs its own shaft and tunnels more than 3 blocks below its home. `set gatherer.keepout ""` turns it off.
- **It stays above the bedrock** (`FLOOR`, height -59) and leaves ores that lie deeper.
- **When an ore is used up** at one height within `RANGE`, it looks 16 blocks higher, then deeper. When there is none left it asks for it. Then put it into the chest, or start a turtle at another place.
- **It throws away what no list needs,** for example darkstone, clay, fruit, flowers and spare stone, so that its chests don't fill up. `JUNK` says how much of each it keeps. What a list still needs always stays.
- **The area has to stay loaded.** Trees only grow while a player is within about 128 blocks.
- **Leave it about 32 coal** when you empty its chests. It needs fuel to go on.
- **It can report to you** (optional): type `set gatherer.report https://ntfy.sh/<a long random name>` on the turtle and start it again. Then it sends its list, position, fuel, chest contents and what it needs as JSON to that [ntfy](https://ntfy.sh) topic, every `REPORT` (6) minutes and at once when it needs something, has finished a list or stops. Anybody who knows the name can read it, so choose one that can't be guessed. ntfy.sh allows 250 messages a day. `set gatherer.report nil` switches it off.
- **After a restart** start it again: it remembers its lists and where it is. It waits a minute for chests that don't answer yet, and after an error it tries again up to five times before it stops. It carries a chest and puts it down for a moment to see which way it looks. If its first chest is not in front of it at home, it stops and says so: put it back at its place and start it again. When you have carried it home by hand, it notices that too: it needs its first chest in front and a furnace below or at its left.

## Site leveller ([`scripts/level_site.lua`](../scripts/level_site.lua), `v0.1.0`)

One turtle makes the 64 x 64 square of the factory and the yard north of it flat: it digs away everything natural from the ground floor (`Y0`) up and fills the holes up to `Y0 - 1`. It needs CC:Tweaked only.

> New. Tested only in a simulation so far, with the real ground of a site: about 2,200 blocks to dig and 3,900 to fill took 3.5 hours, 20,000 fuel (250 coal) and about 1,700 blocks of filling from outside. The simulation also stopped the server 200 times and put another turtle in its way.

1. Put a turtle with a **Diamond Pickaxe** beside the site, not on it, with a **double chest in front of it** and nothing above it.
2. Put **one more chest into the turtle** (it finds out with it which way it looks), and **coal** and **dirt or cobblestone** into the chest in front.
3. Start it with the corner of the factory (lowest X, lowest Z, `Y0`), a corner it must not touch if there is one, and its own position: `level_site 576 592 66 keep 628 621 637 630 at 641 67 625`. Without numbers it asks for them.
4. It offers to fly once round the edge without digging, so that you can see whether it is the right place. It only starts to dig after you say yes.

- **It digs only what is natural:** earth, stone, ores, trees and plants. It leaves everything else alone, goes round it and lists it: `level_site status`. It never digs outside the site. Trunks and stones that somebody has built with look natural to it, so put such places into `keep`.
- **It fills with what it digs** and asks for more when that is used up. The kinds are in `FILL`.
- **Leaves** without a trunk fall by themselves after a while. Branches of big trees can stay in the air.
- **After a restart** start it again: it remembers where it is and what is done. For that make a `startup.lua` with `shell.run("level_site")`.
- `level_site again` looks at every place once more. `level_site forget` forgets the site.

## Growth builder ([`scripts/growth_build.lua`](../scripts/growth_build.lua), `v0.3.5`)

Supplies the Schematicannons of [parts 2 to 6](ontogenesis.md#the-cannon-yard-prints-that-start-by-themselves), until the storage takes over. It empties the machines over the computer cable, feeds them, smelts, crafts, and fills the cannons' chests. It needs CC:Tweaked only.

> New. Tested in three runs from nothing through the storage lines of part 6, two of them with the versions and recipes of All the Mods 10. A script stood in for the player.

It runs on a **turtle with a Crafting Table and a Wireless Modem**, in the yard (`early_yard.nbt`) at `dx 36, dy 0, dz -5` from the corner of the factory:

```
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth.lua
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_data.lua
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_make.lua
wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_build.lua
growth origin <X> <Y> <Z>
growth_build
```

| Page | What it shows | Keys |
|---|---|---|
| **1 Prints** | The four cannons and what each waits for | `Enter` loads the next print, `P` pause, `F` ticks a print off that the cannon has finished, `X` takes a print off without ticking it |
| **2 Bring** | What nothing in the factory makes yet: put it into the yard's chests | |
| **3 By hand** | Water, lava, planting, clutches | `Enter` done |
| **4 Links** | Modems to right-click | `L` shows them one after the other, `O` one more chest to take goods from, `C` one more storage chest |

- **First of all** press `4`, then `L`, and right-click the modems it names.
- **The crafting wall** (`early_wall.nbt`, right after the first prints of part 2): 21 linked Mechanical Crafters and one Large Water Wheel beside the yard. Crushing Wheels and Alternators need a 5 × 5 grid, long before the factory has its own crafters. The turtle fills the wall over the cable and takes the results out. It makes what the prints ask for, and from the Andesite Alloy print on also what later prints will need (`AHEAD`). Pour one block of water between the four cobblestones at its top. Its modems are on page 4 like all others. Leave it standing until it has made 3 Alternators in part 5. `WALL = false`: no wall, you bring the wheels and Alternators.
- **Cobblestone and andesite:** link the chest of your [Block Generator Turtle](#block-generator-turtle-scriptsblockgen_turtlelua-v020) with `O`.
- **When a cannon says *Finished* but the turtle shows *stopped* or still waits for something:** some of the blocks stood already, so blocks are left over. Select that cannon and press `F`. The turtle takes the rest back and ticks the print off.
- **A waiting cannon can hang for good** (Create 6.0.10): after a server restart, or when the block it waits for stands there by now. So don't place a missing block by hand while a cannon waits for it. The turtle shows *stopped*. Reload it: take the Schematic out of the cannon, put it back in, and press Play. It goes on where it was. Only a few computer cables may be used twice.
- **A block that got lost on its way** is brought again after a minute (`AGAIN`).
- **After a restart** start `growth_build` again, it remembers everything. If the turtle itself was switched off by a hanging server and does not come back on, break it and place it again. Computers on the cable that a hanging server switched off are switched on again (`WAKE`).
- The numbers at the top of the script can be changed: how much to keep (`CAP`), what the furnaces burn (`BURN`), whether finished prints are ticked off (`MARK`), and more.

## Factory Control

[`scripts/factory.lua`](../scripts/factory.lua), `v0.7.1`. For the computer in the storage room of the [factory floor plan](https://ardyln.github.io/buokmetro/floors/). It keeps track of **slots** rather than fixed machine locations: each building slot owns its wired peripherals, while module types carry their ingredients, reserves, power defaults, and upgrade tiers. If you swap modules between plots, the program re-detects them from their chests or lets you pick on a slot's sign without re-wiring. Tested in the game with all floors running (Create 6.0.10, CC:Tweaked 1.120.2, Refined Storage 2.0.9, Advanced Peripherals 0.7.62b).

### Packs with Almost Unified, and Advanced Peripherals 0.8

- **Two names for one item:** in All the Mods 10 a press gives *Iron Plate* (AllTheOres), not *Iron Sheet* (Create). The program counts both as one item, burns and orders the right one, and shows it under the name used here. Switch it off under **Settings → Count same items of other mods together**, or with `SAME_ITEM = false`. The names are in the table `SAME` at the top of the script; other packs can be added there.
- **Advanced Peripherals 0.7 and 0.8** both work. 0.8 has other names for some functions, and the program picks the ones it finds.

### Restarts and server stops

The program needs nobody after a server start: the computer starts by itself, waits until all cables have answered (`SETTLE = 3` seconds without a new device), and then goes on. Tested with 78 linked units: three server starts, stops, unloaded chunks and one hard kill, each with crafts open. Every unit was back after at most 10 seconds.

- **Never restart, break or cut off the computer with Ctrl+R while the storage crafts something the *computer* ordered.** With Advanced Peripherals 0.7.62b that crashes the whole server (`NotAttachedException` in `RSCraftJob`). Only Auto-Stock and the pattern test order through the computer. Use **Settings → Restart safely**: it waits for open crafts, cancels them after a minute, and restarts then. **Quit** waits too. Stopping the server or leaving is safe.
- If the server does go down while the computer restarts, the computer can come back switched off. Right-click it once.
- **Watchdog** (`WATCHDOG = 120`, 0 = off, also in Settings): ComputerCraft keeps only 256 waiting events per computer. When hundreds of devices connect at once an answer can get lost, and in v0.6.4 the program then showed every unit as *not found* for good. Now a part that hangs is started again.
- **The boiler's fuel is never paused:** when the storage is almost full, the Storage Doctor switches off nearly everything. It used to switch off Charcoal and Oak Log too. Then the boiler went out and the whole factory stood still. Now everything with high priority goes on (by default Fast Alternators, Oak Log, Charcoal), and so do the ingredients of a 64k disk while there are fewer than 1,024 of them. Otherwise a full storage could never get a new disk.
- **Wood Essence counts as fuel too** (`FUEL`, v0.6.7): the big boiler burns about 13 charcoal a minute and the trees give 9 logs, the rest is made from essence. While charcoal, logs and essence together are worth less than `FUEL.low` (2,048) charcoal, no guard pauses the units in `FUEL.units`. Below `FUEL.reserve` (128) charcoal, the units in `FUEL.spare` (Stripped Oak Log) wait until there is twice that, and show *no ingredients*, because they use the same logs. 0 switches either one off.

### Setting up

1. Print the storage room (with its 8 × 6 advanced monitor) and everything up to part 7: the computer, wired modems, Redstone Relays, and any per-slot or wayfinding signs.
2. Right-click the modems in the storage room until they light up red: the one under the computer, the one next to the Stressometer, the one on the Item Vault, behind the RS Bridge, on the overflow valve barrel and incinerator relay at the back, and the four (or more in Part 8) behind the Disk Drives. Set the External Storage on the vault to priority −1, so the vault fills last. Leave the one above the relay for step 4.
3. Put the script on the computer as `factory`: drag the file onto its screen, or

   ```
   wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/factory.lua factory
   ```

4. Type `factory`. The first time it opens **Connect slots**. Select a slot (`F1-R1-S1`, etc., or `F3-ST-ALT` for the fast alternators) and right-click its modems (relay, chests/barrels/interfaces, speedometer, and optional slot sign). The program notes which hardware belongs to that slot, measures how much power it takes, and advances to the next unlinked slot. Use **Clear module** to re-detect or re-pick what sits in a slot while keeping its sign and wiring, or **Clear slot** to unlink everything.
5. Open the menu and turn on **Start after a restart**.

You don't have to connect everything at once. An unlinked slot shows `-` and runs all the time.

### Auto-detect and manual picking

- When a slot is linked, the program inspects the items or fluids seen in its chests/barrels/tanks/interfaces (`AUTO_DETECT = true`). When only one module type fits both the hardware shape and the items seen, it assigns that module automatically (`[A]`).
- As long as the chests are empty or fit several modules, the slot gets the name of the module that the floor plan puts there, if its wired parts match (`PLAN_LABELS = true`, **Empty units by plan** in Settings). As soon as the chests show something else, the real module takes its place, so you can still put any module anywhere.
- With `PLAN_LABELS = false`, or when the parts don't match the plan, the slot stays unassigned (`What is here?`) until you pick a module (`[M]`) from the **What is here?** button in the slot's drop-down or on its sign.
- A manual pick stays until you change it. If auto-detect later sees a different module unambiguously, the drop-down and sign keep the manual pick and show a `! Looks like …` notice with **Use** and **Keep** buttons instead of flipping silently.

### The main monitor and drop-downs

With `TOP_INFO = true` on the 8 × 6 monitor, the upper out-of-reach rows display a non-clickable factory overview: power SU & load bar, vault fill / item count / disk drives bar (`DISK` when the full-storage guard is active, `STUCK` above 95%), per-state totals, per-floor summaries, active guard flags, a prioritized attention list (`Watch`), top live outputs, and the full 9-icon legend. All clickable floor columns, floating drop-downs/pickers, and bottom buttons sit in the lower reachable rows. Set `TOP_INFO = false` (or on narrow screens like the 51 × 19 terminal) to revert to the compact power-and-vault top bar with floor lists starting on row 2.

- With `DROPDOWN = true` (`SCALE = 1` default on the 8 × 6 monitor, or `0.5` for smaller two-line rows), tap any slot row to open a drop-down panel underneath it showing: slot ID and source (`auto`, `manual`, or `fixed`), ingredient → product, rate per minute, power draw and live RPM, chest fill and RS2 detector reserve note, current state (plus any custom rules), and—for Block Generators and Mystical Agriculture crops—the current tier (`-`/`+`) plus the next tier's rate, gain, and cost. From the panel you can toggle the machine **Off**/**On**, open **What is here?**, open **Tune**, or **Close** (tapping the row again or tapping empty space—including the top static area—also closes it).
- **Tune (per-slot controls):** Available from **Tune** in any slot's drop-down or on its local sign. Persists per-slot overrides in `.factory`: **Priority** (`Low` / `Normal` / `High`, sets SU allocation order), **Storage** (`Auto` / `Keep` / `Pause` during the `DISK` guard), **Stop-all** (`Pause` / `Keep` when **Stop all** is pressed), **Idle sleep** (`Off`, `30s`–`600s` per-slot timeout, plus **Wake** when asleep/short), **Full stop** (`On` pauses the clutch while the output chest is full to save SU), **Keep ing** (`Off`, `16`–`16k` minimum ingredient reserve in RS2), **Stock cap** (`Off`, `64`–`64k` maximum output stock in RS2, with 5% hysteresis so machines don't chatter), **Power SU** (`-64` / `+64` manual budget or `A` to auto-measure on next start), **Relay side** (`left`/`right`/`front`/`back`/`top`/`bottom` for clutch wiring), and **Reset**. **Keep ing** and **Stock cap** are enforced live whenever an Advanced Peripherals **RS Bridge** (`rs_bridge`) is connected to both the RS2 network and the CC wired network (the physical RS2 Detector threshold shown as `Det: ...` is still changed on the Detector block itself).
- **Storage Doctor (overage inspector, overflow valve, pattern verifier & auto-stock):** Tap **Doctor** (**Doc** on narrow screens) on the bottom bar to open the 5-tab Storage Doctor panel (all defaults live in `DOCTOR` at the top of the script and persist live changes in `.factory`):
  - **Storage** (`Items` on narrow screens): Inspects live RS2 storage % & capacity, free slots, fluid %, disk drives (flagging `UNINIT:n` in red if any drive holds an uninitialized crafted disk without RS2 capacity, and refusing to drop the storage guard until RS2 item capacity actually grows), and power FE/t vs controller buffer (`LOW!` alert on brownout), and lists the **largest items** matched to their producing slots (`All items` / `Machines only` filter, 1-click **Pause** / **Resume** / **Dump** per item, **Pause top**, **Resume all**, and **Mode** switch: `Auto`, `Manual`, or `Off`).
  - **Overflow** (`Valve` on narrow screens): Safely binds unlinked drop barrel & lava switch relay peripherals (`Auto-find` only auto-binds when unambiguous so unrelated module relays are never hijacked; otherwise use **Next barrel** / **Next relay** / **Relay side**), primes the Overflow Valve piston into `SAFE` pickup mode once on initial relay binding, exports overflow batches via `rs_bridge.exportItem` (**Dump** batch / **Dump excess** down to `valveKeep`), lets you toggle **Burn items** (closed safe pickup pit vs retracting the piston floor to burn drops in lava, also showing when the physical lever overrides burning), and optionally auto-dumps the largest stock while the storage is fuller than `valveAutoDump`, until it is 5% below that. With `valveAutoBurn` (on by default) an auto-dump opens the lava first and closes it about 30 seconds after the last dump, so don't leave anything on the pit floor while auto-dump is on. **Auto-dump is off by default, because it burns things. A factory that runs for days on its own needs it:** by-products such as zinc nuggets fill every disk, and then not even logs fit in. `75%` with a dump size of `1024` works.
  - **Patterns** (`Tests` on narrow screens): Configurable live pattern verifier across all `174` RS2 autocrafting patterns (**Test all**, **Retry failed**, **Stop**, **Cancel jobs**, paginated results, `verify_report.txt`, plus writing `verify_run` / `valve_status` / `valve_incin_on` / `valve_incin_off` / `stock_now` to `factory_cmd.txt` on any computer—or `/computercraft queue <id> ...` on a Command Computer). Supports **Craft test** (`rs_bridge.craftItem`, checking both completion flags and immediate RS2 stock-delta so 1-tick crafting-table completions under AP `0.7.62b` are caught accurately) and **Check only** (`isCraftable`), configurable amount (`verifyCount`), timeout (`verifyTimeout`), skipping infusion-crystal essence tiers (`verifySkipCrystals`), and auto-canceling unfinished tasks (`verifyAutoCancel`).
  - **Auto-Stock** (`Stock` on narrow screens; **off by default**, see [Restarts](#restarts-and-server-stops)): Configurable periodic Auto-Stock (`stockEnabled`, `stockInterval` default `30 s`, `stockBatch` default `256`) that orders RS2 crafts whenever stock dips below target: scaffolding (`256`), redstone (`1024`), oak logs, copper, gold and zinc ingots (`512` each), bamboo blocks (`0` = off). The factory runs without it: the Exporters with an Autocrafting Upgrade order what their machines need. When the storage refuses an order because something is missing, the next one is a quarter as big; when it goes through, twice as big. More items can be added to `stockList` at the top of the script. Leave out what an Exporter orders for its own machine (iron ingots, clay, rose quartz, raw processors), with **Craft now** for immediate execution.
  - **Rules:** Live tuning for `DOCTOR.mode` (`Auto-pause mode`), `high` (`Pause hogs above`, `80%`), `low` (`Resume hogs below`, `65%`), `crit` (`Stop all above`, `92%`), `share` (`Max share per item`, `15%`), `minFree` (`Keep free space`, `16k`), and `keepSafe` (`Protect 64k disks`), plus **Reset defaults**.
- **Growth:** Tap **Growth** on the bottom bar for the [Growth tracker](#growth-tracker-scriptsgrowthlua-v011): the next print, the open upgrades with what the storage lacks for each, and all steps. The program ticks off what it can see by itself: linked modules, the storage, the big boiler, the disk places and the displays. A mark you set by hand is never changed that way. The drop-down of a module shows its next upgrade. It needs `growth.lua` and `growth_data.lua` beside the program. Off: `GROWTH = false` or **Growth page** in Settings.
- **Settings (factory-wide):** Tap **Settings** (**Cfg** on narrow screens) on the bottom bar to adjust and save `FULL`, `ROOM`, `STUCK`, default `IDLE`, `DISK_GRACE`, `FULL_CHESTS`, `AUTO_DETECT`, `TOP_INFO`, `SIGNS`, and `RS_BRIDGE` directly in `.factory` (with **Reset defaults** to return to the script-top values).
- Set `DROPDOWN = false` at the top of the script to make tapping a row toggle the machine directly.

The `n/m` number next to a running slot (or below the slot name when `SCALE = 0.5`) is what the machine really makes per minute. The program counts the items that arrive in the output chest, so a machine that runs without making anything shows `0` (hidden in compact 1-line mode). It counts 12 slots at a time for 15 seconds, so after a change it takes a few minutes before every number is right. Farms that give an essence show the essence, and lava is in thousandths of a bucket (mB).

| Sign | What it means |
|---|---|
| `►` | Running |
| `o` | No ingredients: the storage is out of what this module needs. Make more of that, or double the plot that makes it |
| `z` | Asleep: no ingredients for 2 minutes. It starts again when they arrive |
| `!` | Waits for power (or, on the left of a row, a manual-vs-detected module mismatch) |
| `x` | You switched it off |
| `s` | The storage is full: it waits for the next 64k disk |
| `D` | Paused by Storage Doctor to prevent a storage overage (tap **Doctor** or the slot's **Release** button to override) |
| `‼` | Its output chest is full |
| `=` | At software stock cap (`Stock cap` reached via RS Bridge) |
| `?` | Stuck: it doesn't turn |
| `#` | Not found. Either its floor isn't loaded, or you printed the plot again. In that case open **Connect slots**, choose the slot, press **Clear slot** and right-click its modems again |

### Per-slot and wayfinding signs

With `SIGNS = true`, any small monitor (`< 45` chars wide) linked to a slot acts as that slot's local sign, and monitors listed in `saved.wayfind` act as floor wayfinding boards. In Part 8 of the floor plan every slot has a 2 × 1 display at eye height. The display shows the module, its state and its rate in large letters; tap it for details, settings and the module picker, page by page.

- **Linking the displays:** with **Connect slots** open, right-click the display modems in walking order. A new display goes to the slot that is chosen and the program moves on to the next one (`SIGN_WALK = true`, **Displays link in order** in Settings). A display that belongs to no slot yet offers the next free slot when you tap it.
- **Text size:** `SIGN_SCALE = 1` for the card, `SIGN_DETAIL = 1` for the pages behind it. `0.5` fits more, `1.5` is larger.

Signs only redraw when their displayed content changes, show card / detail / tune / module-picker screens on touch, and write `Factory off` when the program exits cleanly.

### Guards and toggles

- **Stop all:** stops every slot except the two fast alternators, because the storage needs them.
- **Guard:** when the machines need more power than there is, everything in the network stops, including the pumps of the steam engines. The guard switches off what doesn't fit and brings it back one by one when there is power again. `FIRST` modules (alternators, oak logs, charcoal) come first regardless of which slot they sit in, followed by the units that make fuel while it is low, and then the remaining connected slots in floor/row/column order. If the Stressometer shows 0 of 0 SU, it isn't turning (usually its shaft is cut). Then only the units in `FUEL.units` run, until it turns again.
- **Sleep:** switches off machines that have nothing to do.
- **Full storage:** nothing stops because there is enough of it. The exporters on the Disk Drives keep ordering 64k disks, and the storage grows. The vault fills last, so when it reaches `FULL` (50%), only the modules needed for 64k disks (plus `FIRST` and `KEEP`) go on running until a new disk appears or the vault drops below `ROOM` (30%). At `STUCK` (95%) everything except power waits so disk crafting has room. When the vault stays at 100% across disks, the guard re-arms after `DISK_GRACE` (60 s) once `FULL_CHESTS` (2) non-generator output chests back up, vault item count rises, or estimated production hits `DISK_ROOM` (65,536). `FULL = 2` switches this off.

Guard and Sleep can both be turned off. On the computer's own screen, the arrow keys show the other floors and Q opens the menu.

### When the steam engines go out

The guard leaves on what the water wheels can carry, so the pumps keep turning. The engines start again by themselves as long as the deployers next to the burners have charcoal. The storage is too weak to bring them new charcoal without the fast alternators, so if they are empty, put a full stack in each by hand. A stack lasts about 85 minutes.

### Changing it

At the top of the script: `SCALE`, `SIGN_SCALE`, `SIGN_DETAIL`, `SIGN_WALK`, `SIGN_FRESH`, `SIGN_WIDE`, `IDLE`, `WINDOW`, `GROUP`, `FIRST`, `KEEP`, `FUEL` (`units`, `low`, `worth`, `spare`, `reserve`), `FULL`, `ROOM`, `STUCK`, `DISK_GRACE`, `FULL_CHESTS`, `DISK_ROOM`, `DROPDOWN`, `SIGNS`, `AUTO_DETECT`, `PLAN_LABELS`, `DISK_FREE`, `TOP_INFO`, `RS_BRIDGE`, `DOCTOR` (`mode`, `high`, `low`, `crit`, `share`, `minFree`, `keepSafe`, `valveEnabled`, `valveBarrel`, `valveRelay`, `valveSide`, `valveBatch`, `valveAutoDump`, `valveKeep`, `valveAutoBurn`, `valveIncin`, `verifyEnabled`, `verifyMode`, `verifyCount`, `verifyTimeout`, `verifySkipCrystals`, `verifyAutoCancel`, `stockEnabled`, `stockInterval`, `stockScaffolding`, `stockBambooBlock`, `stockList`), `TIERS`, and the `SLOTS` / `MODULES` tables generated by `setup/machines.py`. `.factory` on the computer holds the slot links, module assignments, and live configuration overrides. Delete it to start over.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts**
