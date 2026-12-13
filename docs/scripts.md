# CC:Tweaked Scripts

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts**

## Station Controller ([`startup.lua`](../startup.lua), `v0.0.8`)

Runs on Computer `#45` in both [`west_facing_station.nbt`](../schematics/1.18.2/west_facing_station.nbt) (1 platform) and [`northsouth.nbt`](../schematics/1.18.2/northsouth.nbt) (2 platforms, each with its own Computer `#45`). It mirrors Create train schedule/status information to overhead platform monitors and controls 16 platform screen doors and indicator lamps over Immersive Engineering bundled redstone.

### Hardware & Peripherals (`wrap()`, `terminal()`)

- **`train_station`** — `create:track_station` peripheral (via CCCBridge); supplies `getPresentTrain()`, `getTrainName()`, and `getStationName()`.
- **`create_target`** — `cccbridge:target_block` fed by two Create `display_link`s mounted on the Train Station:
  - Line 1 (`TargetLine: 0`, `target.getLine(1)`): `create:track_station_source_station_summary` (upcoming train arrival summary).
  - Line 2 (`TargetLine: 1`, `target.getLine(2)`): `create:track_station_source_train_status` (docked train status).
  - `target.setWidth(144)` is called each tick so long schedule rows are not truncated.
- **`monitor` (`multiTerm` proxy)** — discovers all wired `monitor` peripherals on the overhead CC:Tweaked cable bus. Each platform beam places five `2×1` `computercraft:monitor_advanced` screens (wired via `modem=down_off_peripheral`) separated by six single-block `computercraft:monitor_normal` spacer blocks so CC:Tweaked keeps them as 5 distinct color displays instead of merging them into one wide strip. `terminal()` builds a dynamic proxy table (`multiTerm`) that forwards every `term` method call to all attached monitors simultaneously at `textScale = 0.5`.
- **`bottom` bundled redstone** — outputs directly into an `immersiveengineering:connector_bundled` beneath the computer, wired via Redstone Wire Coils to 16 `immersiveengineering:connector_redstone` outputs (`ioMode = 2`, channels `0–15`) under the platform screen door wall.
- *(Both station schematics also wire a `computercraft:speaker` onto the cable bus, unused in `v0.0.8`.)*

### Platform Screen Door `[bitmask]` Protocol (`door()`)

Instead of keeping per-station lookup tables, every train carries its own door alignment as a decimal `[bitmask]` suffix in its Create train name. When a train arrives, `door()` parses it with:

```lua
tonumber(string.match(station.getTrainName(), "%[(%d+)%]"))
```

and passes the result directly to `rs.setBundledOutput("bottom", mask)`.

Each bit `2^ch` (`ch = 0..15`, CC bundled colors `white` = `1` through `black` = `32768`) maps 1:1 to Immersive Engineering redstone channel `ch`, powering the Chipped indicator lamp (`y = 3`) and platform screen door (`y = 4..5`) above that connector. Across channels `0–15`, the 16-block platform wall follows a repeating `W, S, S` rhythm:

- **Channels `0, 3, 6, 9, 12, 15`** (`1, 8, 64, 512, 4096, 32768`): single hinged `mcwdoors:warped_stem_glass_door` + `chipped:redstone_lamp_15` (`chipped:reinforced_redstone_lamp` in 1.21.1).
- **Channels `1–2, 4–5, 7–8, 10–11, 13–14`** (`2/4, 16/32, 128/256, 1024/2048, 8192/16384`): five `right`/`left` pairs of sliding `create:framed_glass_door`s + `chipped:redstone_lamp_6` (`chipped:reinforced_white_redstone_lamp` in 1.21.1).

| Train / Mode | Bitmask | Binary (`ch 15 → 0`) | Active Channels | Doors Opened |
|---|---:|---|---|---|
| `(M1) Spawn – Agaköy [16770]` | `16770` | `0100 0001 1000 0010` | `1, 7, 8, 14` | 4 sliding door leaves across bays 1, 3, and 5 (3-carriage M1) |
| `(M2) Spawn – Penbeköy [65]` / `(AGARAY) Agaköy – Agatepe [65]` | `65` | `0000 0000 0100 0001` | `0, 6` | 2 hinged warped doors (2-carriage M2 / AGARAY) |
| `(M2) Fabrika – Penbeköy [73]` | `73` | `0000 0000 0100 1001` | `0, 3, 6` | 3 hinged warped doors (1-carriage M2 Fabrika) |
| `bakım aracı [1]` | `1` | `0000 0000 0000 0001` | `0` | 1 hinged warped door (maintenance cart) |
| **Failsafe fallback** (no valid `[bitmask]`) | `28086` | `0110 1101 1011 0110` | `1, 2, 4, 5, 7, 8, 10, 11, 13, 14` | All 10 sliding door leaves |

To configure a new train, sum `2^ch` for every channel `ch` (`0–15`) you want opened at stations and include `[<sum>]` in the train's name.

### Main Loop & Monitor Display (`loop()`)

Runs on a 1-second tick (`os.sleep(1)`), redirecting output to `multiTerm` and redrawing:
- **Row 1:** `<stationName> - <os.time()>`
- **Row 3:** `target.getLine(1)` (train arrival summary)
- **Row 8:** `target.getLine(2)` (docked train status)

Door output and monitor background color reflect the docking state:
- **Idle (`getPresentTrain() == false`):** `rs.setBundledOutput("bottom", 0)` closes all doors and turns off indicator lamps; monitor background is **black**.
- **Docked with valid `[bitmask]` (`pcall(door)` succeeds):** outputs the parsed bitmask and sets the monitor background to **green**.
- **Docked without a valid `[bitmask]` (`pcall(door)` errors):** sets the monitor background to **red**, prints `"HATA: Kapi pozisyonu tespit edilemiyor. Tüm sürgülü kapilar açlacak"` on row 7, and outputs the failsafe bitmask `28086`.

### Hourly Auto-Updater (`updater()`)

Called at the end of every loop iteration; when `os.clock() > 3600` (1 hour uptime), it prints `"Metro Yazilimi Guncelleniyor"`, removes `startup`, downloads the latest script with `wget` from the GitHub Gist (`.../raw/startup?<os.clock()>=<os.time()>` to bust caches), waits 10 seconds, and calls `os.reboot()`.

### Notes

- `updater()` writes to `startup` (without `.lua`), while this repo stores the file as [`startup.lua`](../startup.lua). Keep the filename consistent on the in-game computer (or comment out `updater()` if running offline/self-hosted).
- `if pcall(door) then door() ...` calls `door()` once inside `pcall` and once immediately after on success (harmless because `rs.setBundledOutput` is idempotent).

## Ferry & Elevator Scripts

- [`scripts/vapur_startup.lua`](../scripts/vapur_startup.lua) — Sanayi Ferry Pier (`vapur`, Computer `#11`): 30s stop / 5s start loop on `top` for the tug dock.
- [`scripts/asansor_startup.lua`](../scripts/asansor_startup.lua) — Spawn – Belediye Elevator (`asansor`, Computer `#49`): 1s pulse / 10s wait loop on `left` triggering the sequenced gearshift.

---

[Home](../README.md) · [Transit Map](map.md) · [Signalling & Junctions](signalling.md) · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · **CC:Tweaked Scripts**
