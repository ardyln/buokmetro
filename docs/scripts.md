# CC:Tweaked Scripts

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts**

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

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts**
