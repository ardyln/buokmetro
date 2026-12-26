-- BUOK Metro factory. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/factory.lua
-- Shows every building slot on the main monitor with what it makes per minute, auto-detects moved modules,
-- switches machines on and off, guards the power and storage, and drives per-slot signs. Manual: docs/scripts.md
local version = "0.7.1"

-- Settings you can change
local SCALE = 1            -- text size on the main monitor
local SIGN_SCALE = 1       -- text size on per-slot and wayfinding signs
local SIGN_DETAIL = 1      -- text size on a slot sign after you tap it. 0.5 fits everything on one page, but it is hard to read
local SIGN_FRESH = 20      -- seconds a new sign shows which slot it belongs to
local SIGN_WIDE = 3        -- a monitor up to this many blocks wide is a sign, a wider one shows the main screen
local IDLE = 120           -- seconds without ingredients before a machine goes to sleep
local FIRST = { "Fast Alternators", "Oak Log", "Charcoal" } -- these get power first, then slots in order
local KEEP = { ["Fast Alternators"] = true }                -- "Stop all" leaves these on: they run the storage
local FUEL = {             -- keeps the boiler burning: a big one takes about 13 charcoal a minute, the trees alone give 9 logs
  units = { "Oak Log", "Charcoal", "Wood Essence" }, -- while fuel is low no guard pauses these, and they get power right after FIRST
  low = 2048,              -- fuel is low below this many charcoal + logs + logs the essence would make (0 = off)
  worth = { ["minecraft:charcoal"] = 1, ["minecraft:oak_log"] = 1, ["mysticalagriculture:wood_essence"] = 16 / 3 },
  spare = { "Stripped Oak Log" }, -- these use the same logs, and wait from below `reserve` charcoal until there is twice that
  reserve = 128,           -- (0 = they never wait)
}
local WINDOW = 15          -- seconds it counts a group of machines before it goes on to the next group
local GROUP = 12           -- machines in a group. It looks at them every tick, so more cost the server more
local FILE = ".factory"    -- remembers slot links, modules, what you switched off, and measured loads
local FULL, ROOM = 0.5, 0.3 -- when the vault is this full, only 64k-disk modules keep running until a new disk or ROOM. FULL = 2 turns this off
local STUCK = 0.95         -- at this vault fill, everything except power waits so crafting has room for new disks
local DISK_GRACE = 60      -- seconds after a new disk goes in before backed-up output chests re-arm the guard
local FULL_CHESTS = 2      -- how many backed-up output chests re-arm the guard when the vault stays full (0 = off)
local DISK_ROOM = 65536    -- estimated items produced after a new disk before re-arming (0 = off)
local DISK_FREE = 0.8      -- while the storage disks are less full than this, a full vault alone stops nothing (0 = off)
local DROPDOWN = true      -- true: tapping a slot on the main monitor opens a detail panel; false: toggles off/on directly
local SIGNS = true         -- true: drive per-slot and wayfinding signs; false: switch signs off
local SIGN_WALK = true     -- true: new slot signs link themselves in slot order, walk past them and switch on their modems; false: a sign goes to the slot chosen in Connect slots
local PLAN_LABELS = true   -- true: until its chests show what it is, a linked slot is called what the floor plan puts there
local SETTLE = 3           -- after a start: go on once no new device has shown up for this many seconds (0 = do not wait)
local WATCHDOG = 120       -- a part of the program that has not answered for this many seconds is started again (0 = off)
local AUTO_DETECT = true   -- true: identify modules from slot inventories when unambiguous
local TOP_INFO = true      -- true: show static overview at the top and push clickable slots down into player reach
local GROWTH = true        -- true: show the Growth page (needs growth.lua and growth_data.lua beside this program) and share its list with the turtle over a wireless modem
local RS_BRIDGE = true     -- true: use Advanced Peripherals RS Bridge when connected for live stock & Keep/Cap limits
-- Packs with Almost Unified (All the Mods 10 and others) swap some results for the same item from another mod:
-- a press then gives alltheores:brass_plate, not create:brass_sheet. Left the name in such a pack, right the
-- name this program uses. Both count as one item; a pack without the left ones is not affected
local SAME_ITEM = true     -- false: every item only under its own name
local SAME = {
  ["alltheores:brass_ingot"] = "create:brass_ingot",
  ["alltheores:brass_nugget"] = "create:brass_nugget",
  ["alltheores:brass_plate"] = "create:brass_sheet",
  ["alltheores:copper_nugget"] = "create:copper_nugget",
  ["alltheores:copper_plate"] = "create:copper_sheet",
  ["alltheores:gold_plate"] = "create:golden_sheet",
  ["alltheores:iron_plate"] = "create:iron_sheet",
  ["mekanism:dust_obsidian"] = "create:powdered_obsidian",
  ["alltheores:zinc_ingot"] = "create:zinc_ingot",
  ["alltheores:zinc_nugget"] = "create:zinc_nugget",
  ["alltheores:electrum_nugget"] = "createaddition:electrum_nugget",
  ["alltheores:iron_rod"] = "createaddition:iron_rod",
  ["alltheores:aluminum_ingot"] = "immersiveengineering:ingot_aluminum",
  ["alltheores:aluminum_nugget"] = "immersiveengineering:nugget_aluminum",
  ["alltheores:aluminum_plate"] = "immersiveengineering:plate_aluminum",
  ["alltheores:aluminum_block"] = "immersiveengineering:storage_aluminum",
  ["ae2:silicon"] = "refinedstorage:silicon",
}

local DOCTOR = {           -- Storage Doctor, Overflow Valve, Pattern Verifier & Auto-Stock defaults (editable live & saved in .factory)
  mode = "auto",           -- "auto" (pause hogs before overages), "advise" (inspect + manual toggle), "off"
  high = 0.80,             -- RS2 fill fraction where Doctor starts pausing top hogs
  low = 0.65,              -- RS2 fill fraction where Doctor releases auto-paused hogs (hysteresis)
  crit = 0.92,             -- RS2 fill fraction where Doctor pauses all non-protected producers
  share = 0.15,            -- max share of RS2 capacity for one farmed item before pausing its module (0 = off)
  minFree = 16384,         -- minimum free RS2 item slots to preserve before pausing hogs (0 = off)
  keepSafe = true,         -- true: leave Keep / 64k-disk modules running; when critical, disk ingredients only below 1024 of them
  -- Overflow Valve & Toggleable Incinerator
  valveEnabled = true,     -- true: allow exporting excess items into valve barrel -> Smart Chute drop pit
  valveBarrel = "",        -- wired peripheral name of valve barrel ("" = auto-discover unlinked barrel)
  valveRelay = "",         -- wired peripheral name of incinerator relay ("" = auto-discover unlinked relay)
  valveSide = "front",     -- relay output side wired to the incinerator piston-torch block
  valveBatch = 256,        -- default items per manual or auto overflow dump
  valveAutoDump = 0,       -- RS2 fill fraction above which it dumps the biggest stock by itself, down to 5% below it (0 = manual only)
  valveKeep = 4096,        -- minimum RS2 count kept in storage when dumping excess
  valveAutoBurn = true,    -- true: an auto-dump opens the lava itself and closes it afterwards; false: it only drops the items
  valveIncin = false,      -- true: retract floor to burn drops in lava; false: safe solid floor pickup
  -- Live Pattern Craft Verifier
  verifyEnabled = true,    -- true: enable live pattern craft verification via RS Bridge
  verifyMode = "craft",    -- "craft" = live test-craft via rs_bridge.craftItem, "check" = isCraftable pattern check only
  verifyCount = 1,         -- item count requested per craft test
  verifyTimeout = 20,      -- seconds before an unfinished craft test times out
  verifySkipCrystals = true, -- true: skip infusion_crystal essence-tier recipes (prudentium..supremium)
  verifyAutoCancel = true, -- true: cancel timed-out / stopped RS2 test craft jobs automatically
  -- Configurable Auto-Stock (keeps Scaffolding and optional targets stocked in RS2)
  -- WARNING: with Advanced Peripherals 0.7.62b the whole server crashes when the computer is restarted, broken or cut
  -- off from the RS Bridge while a craft it ordered is still open. So use Settings > "Restart safely", never Ctrl+R
  stockEnabled = false,    -- true: periodically top up configured Auto-Stock items via RS2 autocrafting
  stockInterval = 30,      -- seconds between auto-stock checks
  stockBatch = 256,        -- most items of one kind ordered in one check
  stockScaffolding = 256,  -- target stock for minecraft:scaffolding (0 = off)
  stockBambooBlock = 0,    -- target stock for minecraft:bamboo_block (0 = off)
  stockList = {
    { id = "minecraft:scaffolding", key = "stockScaffolding", label = "Scaffolding" },
    { id = "minecraft:bamboo_block", key = "stockBambooBlock", label = "Bamboo Block" },
    -- A module makes these, and the storage can make them too (wood and redstone from essence, metal
    -- from the crushers' nuggets). Nobody orders that by itself, so it would pile up beside a module
    -- that waits. goal = target stock (0 = off). Not here: what an exporter orders for its own machine
    -- (iron ingots, clay, rose quartz, raw processors); a stock of those eats what its detector watches
    { id = "minecraft:redstone", key = "stockRedstone", label = "Redstone", goal = 1024 },
    { id = "minecraft:oak_log", key = "stockOakLog", label = "Oak Log", goal = 512 },
    { id = "minecraft:copper_ingot", key = "stockCopperIngot", label = "Copper Ingot", goal = 512 },
    { id = "minecraft:gold_ingot", key = "stockGoldIngot", label = "Gold Ingot", goal = 512 },
    { id = "create:zinc_ingot", key = "stockZincIngot", label = "Zinc Ingot", goal = 512 },
  },
}

-- Upgrade tier tables used in drop-downs and slot signs (looked up by module type, never by slot)
local TIERS = {
  gen = {
    { name = "Stone",   rate = "2/s",  gain = "base",      cost = "6 smooth stone + 2 glass" },
    { name = "Copper",  rate = "4/s",  gain = "+2/s (2x)", cost = "6 copper + 2 glass" },
    { name = "Iron",    rate = "8/s",  gain = "+4/s (2x)", cost = "6 iron + 2 glass" },
    { name = "Gold",    rate = "16/s", gain = "+8/s (2x)", cost = "6 gold + 2 glass" },
    { name = "Emerald", rate = "32/s", gain = "+16/s (2x)",cost = "6 emerald + 2 glass" },
    { name = "Diamond", rate = "64/s", gain = "+32/s (2x)",cost = "6 diamond + 2 glass" },
  },
  crop = {
    { name = "Plain/Inf", rate = "1.0/harv",  gain = "base",       cost = "farmland (+1 inferium)" },
    { name = "Prudentium",       rate = "1.45/harv", gain = "+45%",       cost = "farmland + 1 prudentium" },
    { name = "Tertium",          rate = "2.0/harv",  gain = "+0.55/harv", cost = "farmland + 1 tertium" },
    { name = "Imperium",         rate = "2.45/harv", gain = "+0.45/harv", cost = "farmland + 1 imperium" },
    { name = "Supremium",        rate = "3.0/harv",  gain = "+0.55/harv", cost = "farmland + 1 supremium" },
  },
}

-- Physical building slots (generated from the floor plan by setup/machines.py; no module positions baked in)
local SLOTS = {
-- BEGIN SLOTS
  { id = "F3-ST-ALT", floor = 3, row = 1, col = 0, far = true, label = "Storage - Alternators", fixed = "Fast Alternators" },
  { id = "F1-R1-S1", floor = 1, row = 1, col = 1, far = true, plan = "Sugar Cane" },
  { id = "F1-R1-S2", floor = 1, row = 1, col = 2, far = true },
  { id = "F1-R1-S5", floor = 1, row = 1, col = 5, far = true, plan = "Oak Log" },
  { id = "F1-R1-S6", floor = 1, row = 1, col = 6, far = true },
  { id = "F1-R1-S7", floor = 1, row = 1, col = 7, far = true, plan = "Crushed Iron" },
  { id = "F1-R2-S1", floor = 1, row = 2, col = 1, far = false, plan = "Crushed Zinc" },
  { id = "F1-R2-S2", floor = 1, row = 2, col = 2, far = false, plan = "Stripped Oak Log" },
  { id = "F1-R2-S3", floor = 1, row = 2, col = 3, far = false, plan = "Crimsite" },
  { id = "F1-R2-S5", floor = 1, row = 2, col = 5, far = false, plan = "Red Wool" },
  { id = "F1-R2-S6", floor = 1, row = 2, col = 6, far = false, plan = "Oak Planks" },
  { id = "F1-R2-S7", floor = 1, row = 2, col = 7, far = false, plan = "Iron Nugget" },
  { id = "F1-R3-S1", floor = 1, row = 3, col = 1, far = true, plan = "Bamboo" },
  { id = "F1-R3-S2", floor = 1, row = 3, col = 2, far = true },
  { id = "F1-R3-S5", floor = 1, row = 3, col = 5, far = true, plan = "Slime Essence" },
  { id = "F1-R3-S6", floor = 1, row = 3, col = 6, far = true },
  { id = "F1-R3-S7", floor = 1, row = 3, col = 7, far = true },
  { id = "F1-R4-S1", floor = 1, row = 4, col = 1, far = false, plan = "String" },
  { id = "F1-R4-S2", floor = 1, row = 4, col = 2, far = false, plan = "Cobblestone" },
  { id = "F1-R4-S3", floor = 1, row = 4, col = 3, far = false, plan = "Stone" },
  { id = "F1-R4-S4", floor = 1, row = 4, col = 4, far = false, plan = "Asurine" },
  { id = "F1-R4-S5", floor = 1, row = 4, col = 5, far = false, plan = "Smooth Stone" },
  { id = "F1-R4-S6", floor = 1, row = 4, col = 6, far = false, plan = "Gunpowder" },
  { id = "F1-R4-S7", floor = 1, row = 4, col = 7, far = false, plan = "Stone Bricks" },
  { id = "F2-R1-S1", floor = 2, row = 1, col = 1, far = true, plan = "Inferium Essence" },
  { id = "F2-R1-S2", floor = 2, row = 1, col = 2, far = true },
  { id = "F2-R1-S5", floor = 2, row = 1, col = 5, far = true, plan = "Sand" },
  { id = "F2-R1-S6", floor = 2, row = 1, col = 6, far = true, plan = "Crushed Copper" },
  { id = "F2-R1-S7", floor = 2, row = 1, col = 7, far = true, plan = "Nether Quartz" },
  { id = "F2-R2-S1", floor = 2, row = 2, col = 1, far = false, plan = "Gravel" },
  { id = "F2-R2-S2", floor = 2, row = 2, col = 2, far = false, plan = "Andesite Alloy" },
  { id = "F2-R2-S3", floor = 2, row = 2, col = 3, far = false, plan = "Andesite" },
  { id = "F2-R2-S5", floor = 2, row = 2, col = 5, far = false, plan = "Iron Sheet" },
  { id = "F2-R2-S6", floor = 2, row = 2, col = 6, far = false, plan = "Kelp" },
  { id = "F2-R2-S7", floor = 2, row = 2, col = 7, far = false, plan = "Shaft" },
  { id = "F2-R3-S1", floor = 2, row = 3, col = 1, far = true, plan = "Wood Essence" },
  { id = "F2-R3-S2", floor = 2, row = 3, col = 2, far = true },
  { id = "F2-R3-S3", floor = 2, row = 3, col = 3, far = true },
  { id = "F2-R3-S5", floor = 2, row = 3, col = 5, far = true, plan = "Charcoal" },
  { id = "F2-R3-S6", floor = 2, row = 3, col = 6, far = true, plan = "Golden Sheet" },
  { id = "F2-R3-S7", floor = 2, row = 3, col = 7, far = true, plan = "Netherrack" },
  { id = "F2-R4-S1", floor = 2, row = 4, col = 1, far = false, plan = "Veridium" },
  { id = "F2-R4-S2", floor = 2, row = 4, col = 2, far = false, plan = "Glass" },
  { id = "F2-R4-S3", floor = 2, row = 4, col = 3, far = false, plan = "Dried Kelp" },
  { id = "F2-R4-S4", floor = 2, row = 4, col = 4, far = false, plan = "Andesite Casing" },
  { id = "F2-R4-S5", floor = 2, row = 4, col = 5, far = false, plan = "Copper Ingot" },
  { id = "F2-R4-S6", floor = 2, row = 4, col = 6, far = false, plan = "Paper" },
  { id = "F2-R4-S7", floor = 2, row = 4, col = 7, far = false, plan = "Diorite" },
  { id = "F3-R1-S5", floor = 3, row = 1, col = 5, far = true, plan = "Crushed Gold" },
  { id = "F3-R1-S6", floor = 3, row = 1, col = 6, far = true, plan = "Slimeball" },
  { id = "F3-R1-S7", floor = 3, row = 1, col = 7, far = true },
  { id = "F3-R2-S1", floor = 3, row = 2, col = 1, far = false, plan = "Zinc Ingot" },
  { id = "F3-R2-S2", floor = 3, row = 2, col = 2, far = false, plan = "Brass Ingot" },
  { id = "F3-R2-S3", floor = 3, row = 2, col = 3, far = false, plan = "Rose Quartz" },
  { id = "F3-R2-S5", floor = 3, row = 2, col = 5, far = false, plan = "Copper Sheet" },
  { id = "F3-R2-S6", floor = 3, row = 2, col = 6, far = false, plan = "Brass Sheet" },
  { id = "F3-R2-S7", floor = 3, row = 2, col = 7, far = false, plan = "Brass Casing" },
  { id = "F3-R3-S1", floor = 3, row = 3, col = 1, far = true, plan = "Obsidian" },
  { id = "F3-R3-S2", floor = 3, row = 3, col = 2, far = true, plan = "Powdered Obsidian" },
  { id = "F3-R3-S3", floor = 3, row = 3, col = 3, far = true, plan = "Train Casing" },
  { id = "F3-R3-S5", floor = 3, row = 3, col = 5, far = true, plan = "Improved Proc." },
  { id = "F3-R3-S6", floor = 3, row = 3, col = 6, far = true, plan = "Advanced Proc." },
  { id = "F3-R3-S7", floor = 3, row = 3, col = 7, far = true, plan = "Copper Wire" },
  { id = "F3-R4-S1", floor = 3, row = 4, col = 1, far = false, plan = "Iron Rod" },
  { id = "F3-R4-S2", floor = 3, row = 4, col = 2, far = false, plan = "Mech. Crafter" },
  { id = "F3-R4-S3", floor = 3, row = 4, col = 3, far = false, plan = "Copper Casing" },
  { id = "F3-R4-S4", floor = 3, row = 4, col = 4, far = false, plan = "Ochrum" },
  { id = "F3-R4-S5", floor = 3, row = 4, col = 5, far = false, plan = "Gold Ingot" },
  { id = "F3-R4-S6", floor = 3, row = 4, col = 6, far = false, plan = "Silicon" },
  { id = "F3-R4-S7", floor = 3, row = 4, col = 7, far = false, plan = "Basic Processor" },
  { id = "F4-R1-S1", floor = 4, row = 1, col = 1, far = true, plan = "Redstone Essence" },
  { id = "F4-R1-S2", floor = 4, row = 1, col = 2, far = true },
  { id = "F4-R1-S3", floor = 4, row = 1, col = 3, far = true, plan = "Lava" },
  { id = "F4-R1-S4", floor = 4, row = 1, col = 4, far = true },
  { id = "F4-R1-S5", floor = 4, row = 1, col = 5, far = true, plan = "Light Blue Dye" },
  { id = "F4-R1-S6", floor = 4, row = 1, col = 6, far = true },
  { id = "F4-R1-S7", floor = 4, row = 1, col = 7, far = true, plan = "Precision Mech." },
  { id = "F4-R2-S1", floor = 4, row = 2, col = 1, far = false, plan = "Aluminium Ingot" },
  { id = "F4-R2-S2", floor = 4, row = 2, col = 2, far = false },
  { id = "F4-R2-S3", floor = 4, row = 2, col = 3, far = false },
  { id = "F4-R2-S5", floor = 4, row = 2, col = 5, far = false, plan = "Glowstone Dust" },
  { id = "F4-R2-S6", floor = 4, row = 2, col = 6, far = false },
  { id = "F4-R2-S7", floor = 4, row = 2, col = 7, far = false, plan = "Mud" },
  { id = "F4-R3-S1", floor = 4, row = 3, col = 1, far = true, plan = "Train Track" },
  { id = "F4-R3-S2", floor = 4, row = 3, col = 2, far = true, plan = "Sturdy Sheet" },
  { id = "F4-R3-S3", floor = 4, row = 3, col = 3, far = true, plan = "Clay" },
  { id = "F4-R3-S5", floor = 4, row = 3, col = 5, far = true, plan = "Terracotta" },
  { id = "F4-R3-S6", floor = 4, row = 3, col = 6, far = true, plan = "Aluminium Plate" },
  { id = "F4-R3-S7", floor = 4, row = 3, col = 7, far = true, plan = "Aluminium Wire" },
  { id = "F4-R4-S1", floor = 4, row = 4, col = 1, far = false },
  { id = "F4-R4-S2", floor = 4, row = 4, col = 2, far = false },
  { id = "F4-R4-S3", floor = 4, row = 4, col = 3, far = false, plan = "Diamond" },
  { id = "F4-R4-S4", floor = 4, row = 4, col = 4, far = false },
  { id = "F4-R4-S5", floor = 4, row = 4, col = 5, far = false, plan = "Stone Slab" },
  { id = "F4-R4-S6", floor = 4, row = 4, col = 6, far = false, plan = "Brick Stairs" },
  { id = "F4-R4-S7", floor = 4, row = 4, col = 7, far = false, plan = "Cut Asurine" },
-- END SLOTS
}

-- Module catalog keyed by module type (generated by setup/machines.py)
local MODULES = {
-- BEGIN MODULES
  ["Advanced Proc."] = { name = "Advanced Proc.", kind = "io", item = "refinedstorage:raw_advanced_processor", makes = "refinedstorage:advanced_processor", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "stock 256", tierKind = nil, disks = true },
  ["Aluminium Ingot"] = { name = "Aluminium Ingot", kind = "crop", item = nil, makes = "mysticalagriculture:aluminum_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = false, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:aluminum_seeds" } },
  ["Aluminium Plate"] = { name = "Aluminium Plate", kind = "io", item = "immersiveengineering:ingot_aluminum", makes = "immersiveengineering:plate_aluminum", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Aluminium Wire"] = { name = "Aluminium Wire", kind = "io", item = "immersiveengineering:plate_aluminum", makes = "immersiveengineering:wire_aluminum", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Andesite"] = { name = "Andesite", kind = "gen", item = nil, makes = "minecraft:andesite", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "minecraft:andesite" } },
  ["Andesite Alloy"] = { name = "Andesite Alloy", kind = "mix", item = "minecraft:andesite", makes = "create:andesite_alloy", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Andesite Casing"] = { name = "Andesite Casing", kind = "asm", item = "minecraft:stripped_oak_log", makes = "create:andesite_casing", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Asurine"] = { name = "Asurine", kind = "gen", item = nil, makes = "create:asurine", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "create:asurine" } },
  ["Bamboo"] = { name = "Bamboo", kind = "crop", item = nil, makes = "minecraft:bamboo", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = nil, disks = false },
  ["Basic Processor"] = { name = "Basic Processor", kind = "io", item = "refinedstorage:raw_basic_processor", makes = "refinedstorage:basic_processor", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "stock 256", tierKind = nil, disks = true },
  ["Brass Casing"] = { name = "Brass Casing", kind = "asm", item = "minecraft:stripped_oak_log", makes = "create:brass_casing", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Brass Ingot"] = { name = "Brass Ingot", kind = "mix", item = "minecraft:copper_ingot", makes = "create:brass_ingot", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Brass Sheet"] = { name = "Brass Sheet", kind = "io", item = "create:brass_ingot", makes = "create:brass_sheet", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Brick Stairs"] = { name = "Brick Stairs", kind = "io", item = "minecraft:stone_bricks", makes = "minecraft:stone_brick_stairs", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Charcoal"] = { name = "Charcoal", kind = "io", item = "minecraft:oak_log", makes = "minecraft:charcoal", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "stock 512", tierKind = nil, disks = false },
  ["Clay"] = { name = "Clay", kind = "own", item = nil, makes = "minecraft:clay_ball", also = nil, chests = 6, side = "left", su = 3072, times = 1, arm = false, width = 1, reserve = "no limit", tierKind = nil, disks = false, extra = { "minecraft:stick", "minecraft:mud", "minecraft:clay" }, idItems = { "minecraft:clay_ball", "minecraft:stick", "minecraft:mud" } },
  ["Cobblestone"] = { name = "Cobblestone", kind = "gen", item = nil, makes = "minecraft:cobblestone", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = true, idItems = { "minecraft:cobblestone" } },
  ["Copper Casing"] = { name = "Copper Casing", kind = "asm", item = "minecraft:stripped_oak_log", makes = "create:copper_casing", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Copper Ingot"] = { name = "Copper Ingot", kind = "io", item = "create:crushed_raw_copper", makes = "minecraft:copper_ingot", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Copper Sheet"] = { name = "Copper Sheet", kind = "io", item = "minecraft:copper_ingot", makes = "create:copper_sheet", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Copper Wire"] = { name = "Copper Wire", kind = "io", item = "create:copper_sheet", makes = "createaddition:copper_wire", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Crimsite"] = { name = "Crimsite", kind = "gen", item = nil, makes = "create:crimsite", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = true, idItems = { "create:crimsite" } },
  ["Crushed Copper"] = { name = "Crushed Copper", kind = "io", item = "create:veridium", makes = "create:crushed_raw_copper", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false, extra = { "create:copper_nugget" } },
  ["Crushed Gold"] = { name = "Crushed Gold", kind = "io", item = "create:ochrum", makes = "create:crushed_raw_gold", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true, extra = { "minecraft:gold_nugget" } },
  ["Crushed Iron"] = { name = "Crushed Iron", kind = "io", item = "create:crimsite", makes = "create:crushed_raw_iron", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true, extra = { "minecraft:iron_nugget" } },
  ["Crushed Zinc"] = { name = "Crushed Zinc", kind = "io", item = "create:asurine", makes = "create:crushed_raw_zinc", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false, extra = { "create:zinc_nugget" } },
  ["Cut Asurine"] = { name = "Cut Asurine", kind = "io", item = "create:asurine", makes = "create:cut_asurine", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Diamond"] = { name = "Diamond", kind = "crop", item = nil, makes = "mysticalagriculture:diamond_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = true, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:diamond_seeds" } },
  ["Diorite"] = { name = "Diorite", kind = "gen", item = nil, makes = "minecraft:diorite", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = true, idItems = { "minecraft:diorite" } },
  ["Dried Kelp"] = { name = "Dried Kelp", kind = "io", item = "minecraft:kelp", makes = "minecraft:dried_kelp", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Fast Alternators"] = { name = "Fast Alternators", kind = "power", item = nil, makes = nil, also = nil, chests = 0, side = "left", su = 32768, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Glass"] = { name = "Glass", kind = "io", item = "minecraft:sand", makes = "minecraft:glass", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = true },
  ["Glowstone Dust"] = { name = "Glowstone Dust", kind = "crop", item = nil, makes = "mysticalagriculture:glowstone_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = false, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:glowstone_seeds" } },
  ["Gold Ingot"] = { name = "Gold Ingot", kind = "io", item = "create:crushed_raw_gold", makes = "minecraft:gold_ingot", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true },
  ["Golden Sheet"] = { name = "Golden Sheet", kind = "io", item = "minecraft:gold_ingot", makes = "create:golden_sheet", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 256", tierKind = nil, disks = false },
  ["Gravel"] = { name = "Gravel", kind = "io", item = "minecraft:cobblestone", makes = "minecraft:gravel", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true },
  ["Gunpowder"] = { name = "Gunpowder", kind = "io", item = "create:crushed_raw_zinc", makes = "minecraft:gunpowder", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false, extra = { "create:zinc_nugget" } },
  ["Improved Proc."] = { name = "Improved Proc.", kind = "io", item = "refinedstorage:raw_improved_processor", makes = "refinedstorage:improved_processor", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "stock 256", tierKind = nil, disks = true },
  ["Inferium Essence"] = { name = "Inferium Essence", kind = "crop", item = nil, makes = "mysticalagriculture:inferium_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = false, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:inferium_seeds" } },
  ["Iron Nugget"] = { name = "Iron Nugget", kind = "io", item = "create:crushed_raw_iron", makes = "minecraft:iron_nugget", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true, extra = { "minecraft:redstone" } },
  ["Iron Rod"] = { name = "Iron Rod", kind = "io", item = "minecraft:iron_ingot", makes = "createaddition:iron_rod", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 1024", tierKind = nil, disks = false },
  ["Iron Sheet"] = { name = "Iron Sheet", kind = "io", item = "minecraft:iron_ingot", makes = "create:iron_sheet", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 1024", tierKind = nil, disks = false },
  ["Kelp"] = { name = "Kelp", kind = "own", item = nil, makes = "minecraft:kelp", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 1, reserve = "no limit", tierKind = nil, disks = false },
  ["Lava"] = { name = "Lava", kind = "own", item = nil, makes = "minecraft:lava", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = false, width = 2, reserve = "no limit", tierKind = nil, disks = true },
  ["Light Blue Dye"] = { name = "Light Blue Dye", kind = "crop", item = nil, makes = "mysticalagriculture:dye_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = false, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:dye_seeds" } },
  ["Mech. Crafter"] = { name = "Mech. Crafter", kind = "hand", item = nil, makes = "create:mechanical_crafter", also = nil, chests = 1, side = "left", su = 3200, times = 1, arm = false, width = 1, reserve = "no limit", tierKind = nil, disks = false },
  ["Mud"] = { name = "Mud", kind = "gen", item = nil, makes = "minecraft:mud", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "minecraft:mud" } },
  ["Nether Quartz"] = { name = "Nether Quartz", kind = "io", item = "minecraft:diorite", makes = "minecraft:quartz", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true },
  ["Netherrack"] = { name = "Netherrack", kind = "gen", item = nil, makes = "minecraft:netherrack", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "minecraft:netherrack" } },
  ["Oak Log"] = { name = "Oak Log", kind = "own", item = nil, makes = "minecraft:oak_log", also = nil, chests = 1, side = "left", su = 64, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = nil, disks = false, extra = { "minecraft:oak_sapling", "minecraft:apple", "minecraft:stick" }, idItems = { "minecraft:oak_log", "minecraft:oak_sapling", "minecraft:apple" } },
  ["Oak Planks"] = { name = "Oak Planks", kind = "io", item = "minecraft:stripped_oak_log", makes = "minecraft:oak_planks", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "stock 256", tierKind = nil, disks = false },
  ["Obsidian"] = { name = "Obsidian", kind = "gen", item = nil, makes = "minecraft:obsidian", also = nil, chests = 1, side = nil, su = 0, times = 1, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "minecraft:obsidian" } },
  ["Ochrum"] = { name = "Ochrum", kind = "gen", item = nil, makes = "create:ochrum", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = true, idItems = { "create:ochrum" } },
  ["Paper"] = { name = "Paper", kind = "io", item = "minecraft:sugar_cane", makes = "minecraft:paper", also = nil, chests = 2, side = "left", su = 512, times = 1, arm = false, width = 1, reserve = "keep 32", tierKind = nil, disks = false },
  ["Powdered Obsidian"] = { name = "Powdered Obsidian", kind = "io", item = "minecraft:obsidian", makes = "create:powdered_obsidian", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Precision Mech."] = { name = "Precision Mech.", kind = "asm", item = nil, makes = "create:precision_mechanism", also = nil, chests = 1, side = "left", su = 768, times = 1, arm = false, width = 1, reserve = "leave 64 oak planks", tierKind = nil, disks = false, extra = { "create:golden_sheet", "create:incomplete_precision_mechanism", "minecraft:gold_nugget", "create:cogwheel", "create:large_cogwheel", "create:shaft", "create:andesite_alloy", "minecraft:iron_nugget", "minecraft:clock" }, idItems = { "create:precision_mechanism", "create:incomplete_precision_mechanism", "minecraft:clock" } },
  ["Red Wool"] = { name = "Red Wool", kind = "own", item = nil, makes = "minecraft:red_wool", also = nil, chests = 3, side = "left", su = 768, times = 1, arm = false, width = 1, reserve = "no limit", tierKind = nil, disks = true, extra = { "minecraft:shears" }, idItems = { "minecraft:red_wool", "minecraft:shears" } },
  ["Redstone Essence"] = { name = "Redstone Essence", kind = "crop", item = nil, makes = "mysticalagriculture:redstone_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = true, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:redstone_seeds" } },
  ["Rose Quartz"] = { name = "Rose Quartz", kind = "asm", item = "create:rose_quartz", makes = "create:polished_rose_quartz", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 256", tierKind = nil, disks = false },
  ["Sand"] = { name = "Sand", kind = "io", item = "minecraft:gravel", makes = "minecraft:sand", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = true, extra = { "minecraft:flint", "minecraft:clay_ball" } },
  ["Shaft"] = { name = "Shaft", kind = "io", item = "create:andesite_alloy", makes = "create:shaft", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Silicon"] = { name = "Silicon", kind = "io", item = "minecraft:quartz", makes = "refinedstorage:silicon", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "keep 64", tierKind = nil, disks = true },
  ["Slime Essence"] = { name = "Slime Essence", kind = "crop", item = nil, makes = "mysticalagriculture:slime_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = true, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:slime_seeds" } },
  ["Slimeball"] = { name = "Slimeball", kind = "own", item = nil, makes = "minecraft:slime_ball", also = nil, chests = 1, side = "left", su = 1536, times = 1, arm = false, width = 2, reserve = "no limit", tierKind = nil, disks = true },
  ["Smooth Stone"] = { name = "Smooth Stone", kind = "io", item = "minecraft:stone", makes = "minecraft:smooth_stone", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "keep 64", tierKind = nil, disks = false },
  ["Stone"] = { name = "Stone", kind = "gen", item = nil, makes = "minecraft:stone", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "minecraft:stone" } },
  ["Stone Bricks"] = { name = "Stone Bricks", kind = "io", item = "minecraft:stone", makes = "minecraft:stone_bricks", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 64", tierKind = nil, disks = false },
  ["Stone Slab"] = { name = "Stone Slab", kind = "io", item = "minecraft:stone", makes = "minecraft:stone_slab", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 64", tierKind = nil, disks = false },
  ["String"] = { name = "String", kind = "io", item = "minecraft:red_wool", makes = "minecraft:string", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = true },
  ["Stripped Oak Log"] = { name = "Stripped Oak Log", kind = "io", item = "minecraft:oak_log", makes = "minecraft:stripped_oak_log", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "always on", tierKind = nil, disks = false },
  ["Sturdy Sheet"] = { name = "Sturdy Sheet", kind = "asm", item = "create:powdered_obsidian", makes = "create:sturdy_sheet", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false, extra = { "create:unprocessed_obsidian_sheet" } },
  ["Sugar Cane"] = { name = "Sugar Cane", kind = "crop", item = nil, makes = "minecraft:sugar_cane", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = nil, disks = false },
  ["Terracotta"] = { name = "Terracotta", kind = "io", item = "minecraft:clay", makes = "minecraft:terracotta", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "none", tierKind = nil, disks = false },
  ["Train Casing"] = { name = "Train Casing", kind = "asm", item = "create:brass_casing", makes = "create:railway_casing", also = nil, chests = 2, side = "left", su = 256, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
  ["Train Track"] = { name = "Train Track", kind = "asm", item = "minecraft:stone_slab", makes = "create:track", also = nil, chests = 2, side = "left", su = 1024, times = 1, arm = false, width = 1, reserve = "leave 16 sturdy sheet", tierKind = nil, disks = false, extra = { "create:incomplete_track" } },
  ["Veridium"] = { name = "Veridium", kind = "gen", item = nil, makes = "create:veridium", also = nil, chests = 1, side = nil, su = 0, times = 4, arm = false, width = 1, reserve = "cap 4096", tierKind = "gen", disks = false, idItems = { "create:veridium" } },
  ["Wood Essence"] = { name = "Wood Essence", kind = "crop", item = nil, makes = "mysticalagriculture:wood_essence", also = nil, chests = 1, side = "left", su = 256, times = 1, arm = true, width = 2, reserve = "no limit", tierKind = "crop", disks = false, extra = { "mysticalagriculture:fertilized_essence" }, idItems = { "mysticalagriculture:wood_seeds" } },
  ["Zinc Ingot"] = { name = "Zinc Ingot", kind = "io", item = "create:crushed_raw_zinc", makes = "create:zinc_ingot", also = nil, chests = 2, side = "right", su = 384, times = 1, arm = false, width = 1, reserve = "keep 16", tierKind = nil, disks = false },
-- END MODULES
}

local MODULE_NAMES = {
-- BEGIN MODULE_NAMES
  "Advanced Proc.", "Aluminium Ingot", "Aluminium Plate", "Aluminium Wire", "Andesite", "Andesite Alloy", "Andesite Casing", "Asurine", "Bamboo", "Basic Processor", "Brass Casing", "Brass Ingot", "Brass Sheet", "Brick Stairs", "Charcoal", "Clay", "Cobblestone", "Copper Casing", "Copper Ingot", "Copper Sheet", "Copper Wire", "Crimsite", "Crushed Copper", "Crushed Gold", "Crushed Iron", "Crushed Zinc", "Cut Asurine", "Diamond", "Diorite", "Dried Kelp", "Fast Alternators", "Glass", "Glowstone Dust", "Gold Ingot", "Golden Sheet", "Gravel", "Gunpowder", "Improved Proc.", "Inferium Essence", "Iron Nugget", "Iron Rod", "Iron Sheet", "Kelp", "Lava", "Light Blue Dye", "Mech. Crafter", "Mud", "Nether Quartz", "Netherrack", "Oak Log", "Oak Planks", "Obsidian", "Ochrum", "Paper", "Powdered Obsidian", "Precision Mech.", "Red Wool", "Redstone Essence", "Rose Quartz", "Sand", "Shaft", "Silicon", "Slime Essence", "Slimeball", "Smooth Stone", "Stone", "Stone Bricks", "Stone Slab", "String", "Stripped Oak Log", "Sturdy Sheet", "Sugar Cane", "Terracotta", "Train Casing", "Train Track", "Veridium", "Wood Essence", "Zinc Ingot"
-- END MODULE_NAMES
}

local FIRSTS = {}
for _, name in ipairs(FIRST) do FIRSTS[name] = true end
FUEL.is, FUEL.waits = {}, {}
for _, name in ipairs(FUEL.units) do FUEL.is[name] = true end
for _, name in ipairs(FUEL.spare) do FUEL.waits[name] = true end

local colour = {
  run = colors.lime, sleep = colors.lightGray, power = colors.orange, hand = colors.red,
  store = colors.cyan, doc = colors.magenta, full = colors.yellow, cap = colors.lightBlue, still = colors.magenta, lost = colors.red, short = colors.orange, none = colors.gray,
}
local mark = { run = "\16", sleep = "z", power = "!", hand = "x", store = "s", doc = "D", full = "\19", cap = "=", still = "?", lost = "#", short = "o", none = "-" }
local means = {
  { "run", "running" }, { "short", "no ingredients" }, { "sleep", "asleep" }, { "power", "no power" }, { "hand", "off" },
  { "store", "storage full" }, { "doc", "doctor held" }, { "full", "chest full" }, { "cap", "at stock cap" }, { "still", "stuck" }, { "lost", "not found" },
}

local now = os.clock
local list, byId, slotGrid, order = {}, {}, {}, {}
local saved = { version = 2, slots = {}, wayfind = {}, cfg = {}, guard = true, sleep = true, stopped = false }
local CFG_DEF = {
  idle = IDLE, full = FULL, room = ROOM, stuck = STUCK,
  diskGrace = DISK_GRACE, fullChests = FULL_CHESTS, diskRoom = DISK_ROOM, diskFree = DISK_FREE, signWalk = SIGN_WALK, growth = GROWTH, sameItem = SAME_ITEM, watchdog = WATCHDOG,
  autoDetect = AUTO_DETECT, planLabels = PLAN_LABELS, topInfo = TOP_INFO, signs = SIGNS, dropdown = DROPDOWN, rsBridge = RS_BRIDGE,
  docMode = DOCTOR.mode, docHigh = DOCTOR.high, docLow = DOCTOR.low, docCrit = DOCTOR.crit,
  docShare = DOCTOR.share, docMinFree = DOCTOR.minFree, docKeepSafe = DOCTOR.keepSafe,
  valveEnabled = DOCTOR.valveEnabled, valveBarrel = DOCTOR.valveBarrel, valveRelay = DOCTOR.valveRelay,
  valveSide = DOCTOR.valveSide, valveBatch = DOCTOR.valveBatch, valveAutoDump = DOCTOR.valveAutoDump,
  valveKeep = DOCTOR.valveKeep, valveIncin = DOCTOR.valveIncin, valveAutoBurn = DOCTOR.valveAutoBurn,
  verifyEnabled = DOCTOR.verifyEnabled, verifyMode = DOCTOR.verifyMode, verifyCount = DOCTOR.verifyCount,
  verifyTimeout = DOCTOR.verifyTimeout, verifySkipCrystals = DOCTOR.verifySkipCrystals,
  verifyAutoCancel = DOCTOR.verifyAutoCancel,
  stockEnabled = DOCTOR.stockEnabled, stockInterval = DOCTOR.stockInterval,
  stockScaffolding = DOCTOR.stockScaffolding, stockBambooBlock = DOCTOR.stockBambooBlock,
}
CFG_DEF.stockBatch = DOCTOR.stockBatch
for _, e in ipairs(DOCTOR.stockList) do if e.goal then CFG_DEF[e.key] = e.goal end end
local function cfg(k)
  local v = saved.cfg and saved.cfg[k]
  if v ~= nil then return v end
  return CFG_DEF[k]
end
local power = { load = 0, cap = 0, meter = false }
local store, vaultItems -- vault slot fraction 0..1 and total items in the vault
local vaultUsed, vaultSize, diskCount, diskSlots
local diskExpItemCap, diskExpFluidCap = 0, 0
local rsName, rsOnline = nil, false
local rsStock = {}
local rsTotalItems, rsUsedDisk, rsMaxDisk, rsMaxExt, rsEnergy = 0, 0, 0, 0, 0
local doctor = {
  active = false, crit = false, powerLow = false,
  fillPct = 0, fluidPct = 0, freeItems = 0, paused = 0, uninitDisks = 0,
  feStored = 0, feCap = 0, fluidUsed = 0, fluidCap = 0,
  hogs = {}, manualHold = {}, autoHold = {},
  valve = { barrel = nil, relay = nil, brlItems = 0, incinActive = false, leverOn = false, ambiguousB = false, ambiguousR = false, primedRelay = nil, lastMsg = "Ready", busy = false, lastAutoAt = 0, candsB = {}, candsR = {} },
  verify = { running = false, stop = false, onlyFailed = false, done = 0, total = 0, pass = 0, fail = 0, skip = 0, cur = "", summary = "Not run yet", fails = {} },
  stock = { items = {}, size = {}, jobs = {}, lastRun = 0, msg = "Idle" },
  crystalSkip = {
    ["mysticalagriculture:prudentium_essence"] = true,
    ["mysticalagriculture:tertium_essence"] = true,
    ["mysticalagriculture:imperium_essence"] = true,
    ["mysticalagriculture:supremium_essence"] = true,
  },
}
local tight, stuck = false, false
local tightDisks, tightCap, lastFill, lastVaultItems = 0, 0, nil, nil
local diskSince, diskEst, lastStoreAt = nil, 0, nil
local dirty, running, screen = false, true, "main"
local signOwner = {} -- monitor peripheral name -> slot

-- ---- helpers

local function link(s) return saved.slots[s.id] end

local function slotMod(s)
  local l = link(s)
  local mname = s.fixed or (l and l.module)
  return mname and MODULES[mname] or nil
end

local function works(s)
  local l = link(s)
  return l ~= nil and l.relay ~= nil
end

local function seen(s)
  local l = link(s)
  return l ~= nil and (l.relay ~= nil or #(l.chests or {}) > 0 or s.fixed ~= nil)
end

local function su(s)
  local l, mod = link(s), slotMod(s)
  return (l and l.su) or (mod and mod.su) or 256
end

local function side(s)
  local l, mod = link(s), slotMod(s)
  return (l and l.side) or (mod and mod.side) or "left"
end

local function slotPriority(s)
  local l, mod = link(s), slotMod(s)
  if l and l.priority then return l.priority end
  if mod and FIRSTS[mod.name] then return "high" end
  return "norm"
end

local function slotKeep(s)
  local l, mod = link(s), slotMod(s)
  if l and l.keep ~= nil then return l.keep end
  return mod ~= nil and KEEP[mod.name] == true
end

local function slotStoreRule(s)
  local l = link(s)
  return (l and l.storeRule) or "auto"
end

local function slotIdle(s)
  local l = link(s)
  if l and l.idle ~= nil then return l.idle end
  return cfg("idle")
end

local function slotFullStop(s)
  local l = link(s)
  return l ~= nil and l.fullStop == true
end

local function slotKeepMin(s)
  local l = link(s)
  return (l and l.keepMin) or 0
end

local function slotCapMax(s)
  local l = link(s)
  return (l and l.capMax) or 0
end

local function clearSlotOverrides(l)
  if not l then return end
  l.priority, l.storeRule, l.keep, l.idle, l.fullStop, l.suManual, l.keepMin, l.capMax = nil, nil, nil, nil, nil, nil, nil, nil
end

local function complete(s)
  if not seen(s) then return false end
  local l, mod = link(s), slotMod(s)
  local chests = l.chests or {}
  if not mod then return l.relay ~= nil or #chests > 0 end
  if mod.side and not l.relay then return false end
  return #chests >= mod.chests
end

local function shortId(id)
  if not id then return "none" end
  local s = id:gsub("^[^:]+:", ""):gsub("_", " ")
  return s:sub(1, 1):upper() .. s:sub(2)
end

local function partnerOf(s)
  if s.col <= 1 or s.col == 5 then return nil end
  local left = slotGrid[s.floor] and slotGrid[s.floor][s.row] and slotGrid[s.floor][s.row][s.col - 1]
  if not left then return nil end
  local lmod = slotMod(left)
  if lmod and lmod.width == 2 then return left, lmod end
  return nil
end

local function rebuildOrder()
  order = {}
  local taken = {}
  for _, name in ipairs(FIRST) do
    for _, s in ipairs(list) do
      local mod = slotMod(s)
      if mod and mod.name == name and slotPriority(s) == "high" and not taken[s] then
        order[#order + 1] = s
        taken[s] = true
      end
    end
  end
  for _, name in ipairs(FUEL.low > 0 and FUEL.units or {}) do
    for _, s in ipairs(list) do
      local mod = slotMod(s)
      if mod and mod.name == name and slotPriority(s) ~= "low" and not taken[s] then
        order[#order + 1] = s
        taken[s] = true
      end
    end
  end
  for _, prio in ipairs({ "high", "norm", "low" }) do
    for _, s in ipairs(list) do
      if not taken[s] and slotPriority(s) == prio then
        order[#order + 1] = s
        taken[s] = true
      end
    end
  end
end

local function rebuildSignOwners()
  signOwner = {}
  for _, s in ipairs(list) do
    local l = link(s)
    if l and l.sign then signOwner[l.sign] = s end
  end
end

-- ---- persistence

local function save()
  dirty = false
  local f = fs.open(FILE, "w")
  f.write(textutils.serialize(saved))
  f.close()
end

local function indexModules()
  for _, mod in pairs(MODULES) do
    local allowed, primary = {}, {}
    local function addP(id)
      if id then primary[id] = true; allowed[id] = true end
    end
    local function addA(id)
      if id then allowed[id] = true end
    end
    addP(mod.item)
    addP(mod.makes)
    addP(mod.also)
    for _, id in ipairs(mod.idItems or {}) do addP(id) end
    for _, id in ipairs(mod.extra or {}) do addA(id) end
    mod.allowed = allowed
    mod.primary = primary
  end
end

local function load()
  indexModules()
  if fs.exists(FILE) then
    local f = fs.open(FILE, "r")
    local data = textutils.unserialize(f.readAll())
    f.close()
    if type(data) == "table" and type(data.slots) == "table" then
      for k, v in pairs(data) do saved[k] = v end
    elseif type(data) == "table" then
      -- v0.3.0 files had machine-name keys; start clean slot map while keeping guard/sleep toggles
      if data.guard ~= nil then saved.guard = data.guard end
      if data.sleep ~= nil then saved.sleep = data.sleep end
      if data.stopped ~= nil then saved.stopped = data.stopped end
    end
  end
  saved.version = 2
  saved.slots = saved.slots or {}
  saved.wayfind = saved.wayfind or {}
  saved.cfg = saved.cfg or {}
  for i, row in ipairs(SLOTS) do
    local s = {
      i = i, id = row.id, floor = row.floor, row = row.row, col = row.col, far = row.far,
      label = row.label, fixed = row.fixed, plan = row.plan,
      on = true, seen = now(), curItems = {}, recentItems = {},
    }
    list[i] = s
    byId[s.id] = s
    slotGrid[s.floor] = slotGrid[s.floor] or {}
    slotGrid[s.floor][s.row] = slotGrid[s.floor][s.row] or {}
    slotGrid[s.floor][s.row][s.col] = s
    local l = saved.slots[s.id]
    if l then
      l.chests = l.chests or {}
      if s.fixed then l.module, l.source = s.fixed, "fixed" end
    end
  end
  rebuildOrder()
  rebuildSignOwners()
end

-- ---- peripheral reading and switching

local function ask(name, ...)
  if not name then return nil end
  local ok, answer = pcall(peripheral.call, name, ...)
  if ok then return answer end
end

local function together(jobs)
  for from = 1, #jobs, 100 do
    parallel.waitForAll(table.unpack(jobs, from, math.min(#jobs, from + 99)))
  end
end

local function readPower()
  local name = power.name
  if not name or not peripheral.isPresent(name) then
    local meter = peripheral.find("Create_Stressometer")
    name = meter and peripheral.getName(meter)
    power.name = name
  end
  local used, can = ask(name, "getStress"), ask(name, "getStressCapacity")
  power.meter = used ~= nil and can ~= nil
  if power.meter then power.load, power.cap = used, can end
end

local function set(s, on)
  s.on = on
  s.since = now()
  ask(link(s).relay, "setOutput", side(s), not on)
end

local function readMachines()
  local jobs = {}
  for _, s in ipairs(list) do
    if works(s) then
      local l = link(s)
      jobs[#jobs + 1] = function()
        local signal = ask(l.relay, "getOutput", side(s))
        s.gone = signal == nil
        if signal ~= nil and signal == s.on then set(s, s.on) end
      end
      if l.meter then jobs[#jobs + 1] = function() s.speed = ask(l.meter, "getSpeed") end end
    end
  end
  together(jobs)
end

local function bursts(chest) return not (chest:find("chest") or chest:find("barrel")) end

local function recordSeen(s, id)
  if id then s.recentItems[id] = now() end
end

-- ---- module auto-detection (certain match only; never overwrites a manual pick silently)

local function slotHardware(s)
  local l = link(s)
  local hw = {
    hasRelay = l.relay ~= nil,
    hasBarrel = false,
    hasArm = false,
    hasTank = false,
    hasDeployer = false,
    chestCount = #(l.chests or {}),
  }
  for _, ch in ipairs(l.chests or {}) do
    if ch:find("barrel") then hw.hasBarrel = true end
    if ch:find("portable_storage") then hw.hasArm = true end
    if ch:find("fluid_tank") then hw.hasTank = true end
    if ch:find("deployer") then hw.hasDeployer = true end
  end
  return hw
end

local function hwMatches(mod, hw)
  if (mod.side ~= nil) ~= hw.hasRelay then return false end
  if (mod.kind == "gen") ~= hw.hasBarrel then return false end
  if (mod.arm == true) ~= hw.hasArm then return false end
  if (mod.makes == "minecraft:lava") ~= hw.hasTank then return false end
  local needsDep = (mod.name == "Red Wool" or mod.name == "Clay")
  if needsDep ~= hw.hasDeployer then return false end
  if hw.hasDeployer then return hw.chestCount <= mod.chests end
  if not (hw.hasBarrel or hw.hasArm or hw.hasTank) then
    if hw.chestCount >= 2 then return mod.chests == 2 end
    return hw.chestCount >= 1 and mod.chests >= 1
  end
  return true
end

local function matchObs(hw, obs)
  if not obs or next(obs) == nil then return nil end
  local cands, plaus = {}, {}
  for name, mod in pairs(MODULES) do
    if hwMatches(mod, hw) then
      local allAllowed, hasPrimary = true, false
      for id in pairs(obs) do
        if not mod.allowed[id] then allAllowed = false; break end
        if mod.primary[id] then hasPrimary = true end
      end
      if allAllowed then
        plaus[#plaus + 1] = name
        if hasPrimary then cands[#cands + 1] = name end
      end
    end
  end
  if #cands == 1 and #plaus == 1 then return cands[1] end
  return nil
end

local function detectSlot(s)
  if not cfg("autoDetect") or s.fixed then return end
  local l = link(s)
  if not l or #(l.chests or {}) == 0 then return end
  local hw = slotHardware(s)
  local det = matchObs(hw, s.curItems)
  if not det then
    local tNow, recent = now(), {}
    for id, ts in pairs(s.recentItems or {}) do
      if tNow - ts <= 180 then recent[id] = true else s.recentItems[id] = nil end
    end
    det = matchObs(hw, recent)
  end
  if not det then
    -- nothing to go by yet: the floor plan's module, if the parts in the slot fit it. What the
    -- chests show later wins, so a module that stands somewhere else gets its own name
    local plan = s.plan and MODULES[s.plan]
    if cfg("planLabels") and plan and not l.module and not l.source and hwMatches(plan, hw) then
      l.module, l.source = s.plan, "plan"
      dirty = true
      rebuildOrder()
    end
    return
  end
  if l.source ~= "manual" then
    if l.module ~= det or l.source ~= "auto" then
      l.module = det
      l.source = "auto"
      s.conflict = nil
      s.ignoredConflict = nil
      dirty = true
      rebuildOrder()
    end
  else
    if det == l.module then
      s.conflict = nil
      s.ignoredConflict = nil
    elseif s.ignoredConflict ~= det then
      s.conflict = det
    end
  end
end

local function readChests()
  local jobs = {}
  for _, s in ipairs(list) do
    local l = link(s)
    if seen(s) and l and #(l.chests or {}) > 0 then
      local mod = slotMod(s)
      local busy, full, left, there = false, false, #l.chests, false
      local usedTot, sizeTot = 0, 0
      local snap = {}
      for _, chest in ipairs(l.chests) do
        jobs[#jobs + 1] = function()
          local items, size = ask(chest, "list"), ask(chest, "size")
          if items or peripheral.isPresent(chest) then there = true end
          if not items then
            local tanks = ask(chest, "tanks")
            if tanks then
              for _, tk in pairs(tanks) do
                if (tk.amount or 0) > 0 and tk.name then
                  snap[tk.name] = true
                  recordSeen(s, tk.name)
                end
              end
            end
            busy = true
          end
          local slots, mine = 0, false
          for _, item in pairs(items or {}) do
            slots = slots + 1
            if item.name then
              item.name = cfg("sameItem") and SAME[item.name] or item.name
              snap[item.name] = true
              recordSeen(s, item.name)
              if mod and item.name == mod.item then mine = true end
            end
          end
          if items and size and size > 0 and not bursts(chest) then
            usedTot = usedTot + slots
            sizeTot = sizeTot + size
          end
          busy = busy or mine
          full = full or (mod ~= nil and not mine and not bursts(chest) and size ~= nil and slots >= size)
          left = left - 1
          if left == 0 then
            s.curItems = snap
            s.full, s.lost = full, not there
            s.chestUsed, s.chestSize = sizeTot > 0 and usedTot or nil, sizeTot > 0 and sizeTot or nil
            if busy or not mod then s.seen = now() end
            detectSlot(s)
          end
        end
      end
    end
  end
  together(jobs)
end

local function readStore()
  local tNow = now()
  local dt = lastStoreAt and math.max(0, tNow - lastStoreAt) or 0
  lastStoreAt = tNow
  if diskSince and dt > 0 then
    for _, s in ipairs(list) do
      if s.rate and s.rate > 0 then diskEst = diskEst + s.rate / 60 * dt end
    end
  end
  store, vaultItems, vaultUsed, vaultSize = nil, nil, nil, nil
  local DISK_ITEM_CAPS = {
    ["refinedstorage:1k_storage_disk"] = 1024,
    ["refinedstorage:4k_storage_disk"] = 4096,
    ["refinedstorage:16k_storage_disk"] = 16384,
    ["refinedstorage:64k_storage_disk"] = 65536,
  }
  local DISK_FLUID_CAPS = {
    ["refinedstorage:64b_fluid_storage_disk"] = 64000,
    ["refinedstorage:256b_fluid_storage_disk"] = 256000,
    ["refinedstorage:1024b_fluid_storage_disk"] = 1024000,
    ["refinedstorage:4096b_fluid_storage_disk"] = 4096000,
  }
  local disks, slotsTotal, expItemCap, expFluidCap = 0, 0, 0, 0
  for _, d in ipairs({ peripheral.find("inventory", function(name) return name:find("disk_drive") end) }) do
    local fine, inside, dSize = pcall(function() return d.list(), d.size() end)
    if fine then
      if type(dSize) == "number" then slotsTotal = slotsTotal + dSize end
      if type(inside) == "table" then
        for _, it in pairs(inside) do
          disks = disks + 1
          if it.name then
            local cnt = it.count or 1
            if DISK_ITEM_CAPS[it.name] then expItemCap = expItemCap + DISK_ITEM_CAPS[it.name] * cnt end
            if DISK_FLUID_CAPS[it.name] then expFluidCap = expFluidCap + DISK_FLUID_CAPS[it.name] * cnt end
          end
        end
      end
    end
  end
  diskCount, diskSlots, diskExpItemCap, diskExpFluidCap = disks, slotsTotal, expItemCap, expFluidCap

  local vault = peripheral.find("inventory", function(name) return name:find("item_vault") end)
  if vault then
    local ok, items, size = pcall(function() return vault.list(), vault.size() end)
    if ok and items and size and size > 0 then
      local used, totalCount = 0, 0
      for _, item in pairs(items) do
        used = used + 1
        totalCount = totalCount + (item.count or 1)
      end
      vaultUsed, vaultSize = used, size
      store, vaultItems = used / size, totalCount
    end
  end

  local fullLim, roomLim, stuckLim = cfg("full"), cfg("room"), cfg("stuck")
  local graceLim, chestsLim, diskRoomLim = cfg("diskGrace"), cfg("fullChests"), cfg("diskRoom")
  if fullLim >= 2 or not store then
    tight, stuck = false, false
    return
  end

  -- the disks still have room: a full vault alone is no reason to stop anything
  if rsOnline and (rsMaxDisk or 0) > 0 and (rsUsedDisk or 0) < rsMaxDisk * cfg("diskFree") then
    tight, stuck = false, false
    lastFill, lastVaultItems, diskSince, diskEst = store, vaultItems, nil, 0
    return
  end

  local fullChests = 0
  for _, s in ipairs(list) do
    if works(s) and s.full then fullChests = fullChests + 1 end
  end

  if tight then
    if disks < tightDisks then tightDisks = disks end
    if rsOnline and (rsMaxDisk or 0) < (tightCap or 0) then tightCap = rsMaxDisk or 0 end
    local capGrew = rsOnline and (rsMaxDisk or 0) > (tightCap or 0)
    local diskAdded = rsOnline and (capGrew or (diskExpItemCap <= (rsMaxDisk or 0) and disks > tightDisks)) or (not rsOnline and disks > tightDisks)
    if diskAdded or store < roomLim then
      tight, stuck = false, false
      lastFill, lastVaultItems = store, vaultItems
      diskSince = diskAdded and tNow or nil
      diskEst = 0
    end
  elseif store >= fullLim then
    local vaultGrew = store > (lastFill or 0) + 0.02 or (lastVaultItems and vaultItems > lastVaultItems + 128)
    local graceOver = not diskSince or (tNow - diskSince) >= graceLim
    local chestsBackedUp = chestsLim > 0 and graceOver and fullChests >= chestsLim
    local diskUsedUp = diskRoomLim > 0 and diskSince and diskEst >= diskRoomLim
    if vaultGrew or chestsBackedUp or diskUsedUp then
      tight, tightDisks, tightCap = true, disks, rsOnline and (rsMaxDisk or 0) or 0
      diskSince, diskEst = nil, 0
    end
  end
  if tight and store >= stuckLim then stuck = true end
  if store < roomLim then
    lastFill, lastVaultItems, diskSince, diskEst = nil, nil, nil, 0
  end
end

local function findRSBridge()
  if rsName and peripheral.isPresent(rsName) then return rsName end
  local p = peripheral.find("rs_bridge") or peripheral.find("rsBridge")
  rsName = p and peripheral.getName(p) or nil
  return rsName
end

local function readRS()
  if not cfg("rsBridge") then
    rsOnline, rsStock, rsTotalItems, rsUsedDisk, rsMaxDisk, rsMaxExt, rsEnergy = false, {}, 0, 0, 0, 0, 0
    return
  end
  local name = findRSBridge()
  if not name then
    rsOnline, rsStock, rsTotalItems, rsUsedDisk, rsMaxDisk, rsMaxExt, rsEnergy = false, {}, 0, 0, 0, 0, 0
    return
  end
  local p = peripheral.wrap(name)
  if not p then rsOnline = false; return end
  local online = true
  if p.isConnected then
    local ok, v = pcall(p.isConnected)
    if ok and v == false then online = false end
  end
  if online and p.isOnline then
    local ok, v = pcall(p.isOnline)
    if ok and v == false then online = false end
  end
  if not online then
    rsOnline = false
    return
  end

  local stock, total, forms = {}, 0, {}
  local same = cfg("sameItem") and SAME or {}
  local okI, items
  if p.getItems then
    okI, items = pcall(p.getItems, {})
    if not okI or type(items) ~= "table" then okI, items = pcall(p.getItems) end
  elseif p.listItems then
    okI, items = pcall(p.listItems)
  end
  if okI and type(items) == "table" then
    for _, it in ipairs(items) do
      local id = it.name or it.id
      local cnt = it.count or it.amount or 0
      if id and cnt > 0 then
        local our = same[id] or id
        stock[our] = (stock[our] or 0) + cnt
        forms[our] = forms[our] or {}
        forms[our][id] = (forms[our][id] or 0) + cnt
        total = total + cnt
      end
    end
  end

  local okF, fluids
  if p.getFluids then
    okF, fluids = pcall(p.getFluids, {})
    if not okF or type(fluids) ~= "table" then okF, fluids = pcall(p.getFluids) end
  elseif p.listFluids then
    okF, fluids = pcall(p.listFluids)
  end
  if okF and type(fluids) == "table" then
    for _, fl in ipairs(fluids) do
      local id = fl.name or fl.id
      local cnt = fl.count or fl.amount or 0
      if id and cnt > 0 then
        stock[id] = (stock[id] or 0) + cnt
      end
    end
  end

  local usedD, maxD, maxE, fe, feS, feC, flU, flC = 0, 0, 0, 0, 0, 0, 0, 0
  local maxItems = p.getTotalItemStorage or p.getMaxItemStorage -- the second name is Advanced Peripherals 0.8
  if maxItems then
    local ok, v = pcall(maxItems)
    if ok and type(v) == "number" and v > 0 then maxD = v end
  elseif p.getMaxItemDiskStorage then
    local ok, v = pcall(p.getMaxItemDiskStorage)
    if ok and type(v) == "number" and v > 0 then maxD = v end
  end
  if p.getUsedItemStorage then
    local ok, v = pcall(p.getUsedItemStorage)
    if ok and type(v) == "number" and v >= 0 then usedD = v end
  else
    usedD = total
  end
  local maxExtern = p.getTotalExternalItemStorage or p.getMaxExternalItemStorage
  if maxExtern then
    local ok, v = pcall(maxExtern)
    if ok and type(v) == "number" and v > 0 then maxE = v end
  elseif p.getMaxItemExternalStorage then
    local ok, v = pcall(p.getMaxItemExternalStorage)
    if ok and type(v) == "number" and v > 0 then maxE = v end
  end
  if p.getEnergyUsage then
    local ok, v = pcall(p.getEnergyUsage)
    if ok and type(v) == "number" and v >= 0 then fe = v end
  end
  if p.getStoredEnergy then
    local ok, v = pcall(p.getStoredEnergy)
    if ok and type(v) == "number" and v >= 0 then feS = v end
  end
  if p.getEnergyCapacity then
    local ok, v = pcall(p.getEnergyCapacity)
    if ok and type(v) == "number" and v > 0 then feC = v end
  end
  if p.getUsedFluidStorage then
    local ok, v = pcall(p.getUsedFluidStorage)
    if ok and type(v) == "number" and v >= 0 then flU = v end
  end
  local maxFluid = p.getTotalFluidStorage or p.getMaxFluidStorage
  if maxFluid then
    local ok, v = pcall(maxFluid)
    if ok and type(v) == "number" and v > 0 then flC = v end
  end
  rsOnline, rsStock, rsTotalItems, rsUsedDisk, rsMaxDisk, rsMaxExt, rsEnergy = true, stock, total, usedD, maxD, maxE, fe
  doctor.feStored, doctor.feCap, doctor.fluidUsed, doctor.fluidCap = feS, feC, flU, flC
  doctor.forms = forms
end

-- The name under which the storage holds most of an item, and how many of that one
function doctor.storedAs(id)
  local best, n = id, 0
  for name, cnt in pairs((doctor.forms or {})[id] or {}) do
    if cnt > n then best, n = name, cnt end
  end
  return best, n
end

-- The name a pattern makes it under: our own, or the one of the other mod
function doctor.madeAs(p, id)
  if not cfg("sameItem") or not p.isCraftable then return id end
  local ok, yes = pcall(p.isCraftable, { name = id })
  if ok and yes == true then return id end
  for name, our in pairs(SAME) do
    if our == id then
      ok, yes = pcall(p.isCraftable, { name = name })
      if ok and yes == true then return name end
    end
  end
  return id
end

-- Is there too little fuel for the boiler? Without the RS Bridge nobody knows, so the answer is yes:
-- better some wood too much than a boiler that goes out. Off again at one and a half times the limit.
function doctor.fuelLow()
  if FUEL.low <= 0 then return false end
  if not rsOnline then return true end
  local have = 0
  for id, worth in pairs(FUEL.worth) do have = have + (rsStock[id] or 0) * worth end
  doctor.noFuel = have < FUEL.low * (doctor.noFuel and 1.5 or 1)
  return doctor.noFuel
end

function doctor.isProtected(s, critMode)
  if not works(s) then return true end
  local l, mod = link(s), slotMod(s)
  if not mod or mod.kind == "power" then return true end
  local sr = slotStoreRule(s)
  if sr == "keep" then return true end
  -- What always gets power first (the fuel for the boiler) must not be paused either: without
  -- charcoal the boiler goes out, and then everything stands still.
  if slotKeep(s) or slotPriority(s) == "high" then return true end
  if FUEL.is[mod.name] and doctor.fuelLow() then return true end
  -- Even in a full storage the disks' own ingredients go on while there are few of them: without
  -- them there is never a new disk, and nothing would ever start again.
  if cfg("docKeepSafe") and mod.disks and (not critMode or (mod.makes and (rsStock[mod.makes] or 0) < 1024)) then return true end
  return false
end

function doctor.run()
  local mode = cfg("docMode")
  local rsCap = (rsMaxDisk or 0) + (rsMaxExt or 0)
  local fill = (rsOnline and rsCap > 0) and (rsUsedDisk / rsCap) or (store or 0)
  local freeItems = (rsOnline and rsCap > 0) and math.max(0, rsCap - rsUsedDisk) or 0
  local flFill = (rsOnline and doctor.fluidCap > 0) and (doctor.fluidUsed / doctor.fluidCap) or 0
  local powerLow = rsOnline and doctor.feCap > 0 and (rsEnergy > doctor.feCap or doctor.feStored < doctor.feCap * 0.25)

  doctor.fillPct = math.floor(math.min(1, math.max(0, fill)) * 100 + 0.5)
  doctor.fluidPct = math.floor(math.min(1, math.max(0, flFill)) * 100 + 0.5)
  doctor.freeItems = freeItems
  doctor.powerLow = powerLow
  local missItem = (rsOnline and diskExpItemCap > (rsMaxDisk or 0)) and math.max(1, math.ceil((diskExpItemCap - (rsMaxDisk or 0)) / 65536)) or 0
  local missFluid = (rsOnline and diskExpFluidCap > (doctor.fluidCap or 0)) and math.max(1, math.ceil((diskExpFluidCap - (doctor.fluidCap or 0)) / 4096000)) or 0
  doctor.uninitDisks = missItem + missFluid

  -- Map each RS2 item id to controllable producer slots (and note detector-capped gen slots)
  local prodByItem, genByItem = {}, {}
  for _, s in ipairs(list) do
    local mod = slotMod(s)
    if mod then
      if works(s) then
        if mod.makes then
          prodByItem[mod.makes] = prodByItem[mod.makes] or {}
          table.insert(prodByItem[mod.makes], s)
        end
        if mod.also then
          prodByItem[mod.also] = prodByItem[mod.also] or {}
          table.insert(prodByItem[mod.also], s)
        end
      elseif mod.kind == "gen" and mod.makes then
        genByItem[mod.makes] = true
      end
    end
  end

  -- Build ranked list of top storage hogs from live RS2 stock
  local hogs = {}
  if rsOnline then
    local shareLim = cfg("docShare")
    for id, cnt in pairs(rsStock) do
      if cnt > 0 and not id:find("lava") then
        local pct = rsCap > 0 and (cnt / rsCap) or 0
        local plist = prodByItem[id]
        local slot = plist and plist[1] or nil
        hogs[#hogs + 1] = {
          id = id,
          name = shortId(id),
          count = cnt,
          pct = pct,
          slots = plist,
          slot = slot,
          genOnly = (not slot) and (genByItem[id] == true),
          overShare = shareLim > 0 and rsCap > 0 and pct >= shareLim and (fill >= 0.40 or cnt >= 32768),
        }
      end
    end
    table.sort(hogs, function(a, b)
      if a.count ~= b.count then return a.count > b.count end
      return a.id < b.id
    end)
  end
  doctor.hogs = hogs

  if mode == "off" then
    doctor.active, doctor.crit = false, false
    doctor.autoHold = {}
    doctor.manualHold = {}
    for _, s in ipairs(list) do s.docPaused, s.docWhy = false, nil end
    doctor.paused = 0
    return
  end

  local hi, lo, cr = cfg("docHigh"), cfg("docLow"), cfg("docCrit")
  local minFree, shareLim = cfg("docMinFree"), cfg("docShare")
  local lowRoom = rsOnline and rsCap > 0 and minFree > 0 and freeItems < minFree
  local roomOk = not (rsOnline and rsCap > 0 and minFree > 0 and freeItems < math.floor(minFree * 1.5))

  if mode == "auto" then
    -- Hysteresis for overall fill pressure
    if doctor.active then
      if fill < lo and roomOk then doctor.active = false end
    elseif fill >= hi or lowRoom then
      doctor.active = true
    end
    if doctor.crit then
      if fill < hi then doctor.crit = false end
    elseif fill >= cr then
      doctor.crit = true
    end

    local nextAuto = {}
    -- 1) Per-item share guard with 10% hysteresis
    if rsOnline and rsCap > 0 and shareLim > 0 then
      local relShare = shareLim * 0.90
      for _, h in ipairs(hogs) do
        if h.slots then
          for _, s in ipairs(h.slots) do
            if not doctor.isProtected(s, false) then
              local was = doctor.autoHold[s.id] ~= nil
              if h.overShare or (was and h.pct >= relShare and (fill >= 0.35 or h.count >= 24576)) then
                nextAuto[s.id] = "hog " .. math.floor(h.pct * 100 + 0.5) .. "%"
              end
            end
          end
        end
      end
    end
    -- 2) Overall high fill: pause top controllable hogs until fill recovers below low
    if doctor.active then
      local nPaused = 0
      for _, h in ipairs(hogs) do
        if h.slots and (h.pct >= 0.03 or h.count >= 4096) then
          for _, s in ipairs(h.slots) do
            if not doctor.isProtected(s, false) then
              nextAuto[s.id] = nextAuto[s.id] or ("RS2 " .. doctor.fillPct .. "%")
              nPaused = nPaused + 1
            end
          end
        end
        if nPaused >= 12 and not doctor.crit then break end
      end
    end
    -- 3) Critical fill: pause all controllable non-protected modules
    if doctor.crit then
      for _, s in ipairs(list) do
        if not doctor.isProtected(s, true) then
          nextAuto[s.id] = "crit " .. doctor.fillPct .. "%"
        end
      end
    end
    doctor.autoHold = nextAuto
  else
    doctor.active, doctor.crit = false, false
    doctor.autoHold = {}
  end

  local held = 0
  for _, s in ipairs(list) do
    local man = doctor.manualHold[s.id]
    local aut = doctor.autoHold[s.id]
    if works(s) and (man or aut) then
      s.docPaused = true
      s.docWhy = man or aut
      held = held + 1
    else
      s.docPaused = false
      s.docWhy = nil
    end
  end
  doctor.paused = held
end

function doctor.findValve()
  local used = {}
  for _, l in pairs(saved.slots) do
    if l.relay then used[l.relay] = true end
    if l.meter then used[l.meter] = true end
    if l.sign then used[l.sign] = true end
    for _, ch in ipairs(l.chests or {}) do used[ch] = true end
  end
  local candsB, candsR = {}, {}
  for _, name in ipairs(peripheral.getNames()) do
    if not used[name] then
      if peripheral.hasType(name, "redstone_relay") then
        candsR[#candsR + 1] = name
      elseif name:find("barrel") and peripheral.hasType(name, "inventory") then
        candsB[#candsB + 1] = name
      end
    end
  end
  table.sort(candsB)
  table.sort(candsR)
  doctor.valve.candsB = candsB
  doctor.valve.candsR = candsR
  local bindB, bindR = cfg("valveBarrel"), cfg("valveRelay")
  doctor.valve.barrel = (bindB ~= "" and peripheral.isPresent(bindB)) and bindB or (#candsB == 1 and candsB[1] or nil)
  doctor.valve.relay = (bindR ~= "" and peripheral.isPresent(bindR)) and bindR or (#candsR == 1 and candsR[1] or nil)
  doctor.valve.ambiguousB = (doctor.valve.barrel == nil and #candsB > 1)
  doctor.valve.ambiguousR = (doctor.valve.relay == nil and #candsR > 1)
  return doctor.valve.barrel, doctor.valve.relay
end

function doctor.valveSync()
  local v = doctor.valve
  local barrel, relay = doctor.findValve()
  local pcIncin = cfg("valveEnabled") and (cfg("valveIncin") == true or now() < (v.burnUntil or 0))
  local sideV = cfg("valveSide") or "front"
  if relay then
    v.leverOn = (not pcIncin) and (ask(relay, "getInput", sideV) == true) or false
    if not pcIncin and not v.leverOn and cfg("valvePrimed") ~= relay and v.primedRelay ~= relay then
      ask(relay, "setOutput", sideV, true)
      sleep(0.25)
      ask(relay, "setOutput", sideV, false)
      saved.cfg = saved.cfg or {}
      saved.cfg.valvePrimed = relay
      v.primedRelay = relay
      save()
    else
      v.primedRelay = cfg("valvePrimed") or v.primedRelay
    end
    ask(relay, "setOutput", sideV, pcIncin)
    v.leverOn = (not pcIncin) and (ask(relay, "getInput", sideV) == true) or false
  else
    v.leverOn = false
  end
  v.incinActive = pcIncin or v.leverOn

  local brlCnt = 0
  if barrel then
    local items = ask(barrel, "list")
    if type(items) == "table" then
      for _, it in pairs(items) do brlCnt = brlCnt + (it.count or 1) end
    end
  end
  v.brlItems = brlCnt

  local ad = cfg("valveAutoDump")
  if cfg("valveEnabled") and ad > 0 and rsOnline and barrel and not v.busy and (now() - (v.lastAutoAt or 0) >= 10) then
    local rsCap = (rsMaxDisk or 0) + (rsMaxExt or 0)
    local fill = rsCap > 0 and rsUsedDisk / rsCap or 0
    v.dumping = fill >= (v.dumping and ad - 0.05 or ad)
    if v.dumping and cfg("valveAutoBurn") and relay then
      -- open the floor for this dump and the next one, and drop nothing before it is open
      v.burnUntil = now() + 30
      if not v.incinActive then return end
    end
    if v.dumping then
      local keep = cfg("valveKeep")
      for _, h in ipairs(doctor.hogs) do
        if h.count > math.max(64, keep) and not h.id:find("^refinedstorage:") and not h.id:find("crystal") then
          local amt = math.min(cfg("valveBatch"), h.count - keep)
          if amt > 0 then
            v.lastAutoAt = now()
            doctor.valveDump(h.id, amt)
            break
          end
        end
      end
    end
  end
end

function doctor.valveDump(itemId, amount)
  local v = doctor.valve
  if not cfg("valveEnabled") then v.lastMsg = "Valve disabled in config"; return false end
  if not rsOnline or not rsName then v.lastMsg = "RS Bridge offline"; return false end
  local barrel = doctor.findValve()
  if not barrel then v.lastMsg = "No valve barrel wired"; return false end
  local amt = math.floor(amount or 0)
  if amt <= 0 then v.lastMsg = "Nothing above Keep limit"; return false end
  local p = peripheral.wrap(rsName)
  if not p or not p.exportItem then v.lastMsg = "RS Bridge lacks exportItem"; return false end
  v.busy = true
  local real, have = doctor.storedAs(itemId)
  local what = { name = real, count = have > 0 and math.min(amt, have) or amt }
  local ok, moved, err
  if p.getMaxItemStorage then -- Advanced Peripherals 0.8: the target comes first
    ok, moved, err = pcall(p.exportItem, barrel, what)
  else
    ok, moved, err = pcall(p.exportItem, what, barrel)
  end
  v.busy = false
  if ok and type(moved) == "number" and moved > 0 then
    v.lastMsg = "Dumped " .. moved .. " " .. shortId(itemId) .. (v.incinActive and " -> LAVA" or " -> pit")
    doctor.valveSync()
    readRS()
    doctor.run()
    return true, moved
  end
  v.lastMsg = "Dump err: " .. tostring(err or moved or "0 moved"):sub(1, 32)
  return false, err
end

function doctor.getPatternIds(p)
  local seenIds, ids = {}, {}
  local function addId(id)
    if type(id) == "string" and id ~= "" and not seenIds[id] then
      seenIds[id] = true
      ids[#ids + 1] = id
    end
  end
  if p.getCraftableItems then
    local ok, items = pcall(p.getCraftableItems)
    if ok and type(items) == "table" then
      for _, it in ipairs(items) do
        addId(type(it) == "string" and it or it.name or it.id or (it.item and it.item.name))
      end
    end
  end
  if #ids == 0 and p.getPatterns then
    local ok, pats = pcall(p.getPatterns)
    if ok and type(pats) == "table" then
      for _, pat in ipairs(pats) do
        for _, out in ipairs(pat.outputs or {}) do
          addId(out.name or out.id or (out.item and out.item.name))
        end
      end
    end
  end
  table.sort(ids)
  return ids
end

function doctor.verifyOne(p, id)
  local ro = doctor.verify.runOpts or {}
  local skipCrys = (ro.skipCrystals ~= nil) and ro.skipCrystals or cfg("verifySkipCrystals")
  local vMode = ro.mode or cfg("verifyMode")
  if skipCrys and doctor.crystalSkip[id] then
    return "skip", "needs crystal"
  end
  if vMode == "check" then
    if not p.isCraftable then return "fail", "no isCraftable" end
    local ok, yes = pcall(p.isCraftable, { name = id })
    return (ok and yes == true) and "pass" or "fail", (ok and yes == true) and "craftable" or "not craftable"
  end
  if not p.craftItem then return "fail", "no craftItem" end
  local function itemCount()
    if not p.getItem then return nil end
    local okG, it = pcall(p.getItem, { name = id })
    if not okG then return nil end
    if type(it) == "table" then return it.count or it.amount or 0 end
    return 0
  end
  local before = itemCount()
  local cnt = ro.count or cfg("verifyCount")
  local tLim = ro.timeout or cfg("verifyTimeout")
  local t0 = now()
  local ok, job, err = doctor.order(p, { name = id, count = cnt })
  if not ok then return "fail", tostring(job):sub(1, 24) end
  if not job then return "fail", tostring(err or "rejected"):sub(1, 24) end

  if type(job) == "table" then
    while running and not doctor.verify.stop do
      if job.isCalculationNotSuccessful and job.isCalculationNotSuccessful() then
        local miss = job.getMissingItems and job.getMissingItems() or nil
        if type(miss) == "table" and #miss > 0 then
          local m = miss[1]
          local mName = m.name or (m.item and m.item.name) or "?"
          return "fail", "miss: " .. shortId(mName) .. " x" .. tostring(m.count or "?")
        end
        return "fail", "calc failed"
      end
      if (job.isDone and job.isDone()) or (job.isJobDone and job.isJobDone()) then
        return "pass", string.format("%.1fs", now() - t0)
      end
      if (job.isCanceled and job.isCanceled()) or (job.isJobCanceled and job.isJobCanceled()) then
        -- AP 0.7.62b RSCraftJob reports canceled once fast 1-tick RS2 tasks leave getStatuses()
        local hasErr = job.hasErrorOccurred and job.hasErrorOccurred()
        local started = job.isCraftingStarted and job.isCraftingStarted()
        local after = itemCount()
        if not hasErr and before ~= nil and after ~= nil and after > before then
          return "pass", string.format("%.1fs", now() - t0)
        end
        sleep(0.15)
        after = itemCount()
        if not hasErr and before ~= nil and after ~= nil and after > before then
          return "pass", string.format("%.1fs", now() - t0)
        end
        if not hasErr and started and (not doctor.verify.stop) and (now() - t0) < 2.0 then
          return "pass", string.format("%.1fs*", now() - t0)
        end
        return "fail", "canceled"
      end
      if now() - t0 >= tLim then break end
      sleep(0.2)
    end
    if cfg("verifyAutoCancel") then
      if job.cancel then pcall(job.cancel) end
      if p.cancelCraftingTasks then pcall(p.cancelCraftingTasks, { name = id }) end
    end
    return "fail", doctor.verify.stop and "aborted" or ("timeout " .. tLim .. "s")
  else
    while running and not doctor.verify.stop and (now() - t0) < tLim do
      local okC, busy = pcall(p.isCrafting, { name = id })
      if okC and busy == false then return "pass", string.format("%.1fs", now() - t0) end
      sleep(0.25)
    end
    if cfg("verifyAutoCancel") and p.cancelCraftingTasks then pcall(p.cancelCraftingTasks, { name = id }) end
    return "fail", doctor.verify.stop and "aborted" or ("timeout " .. tLim .. "s")
  end
end

function doctor.verifyRun()
  local vr = doctor.verify
  if not cfg("verifyEnabled") then
    vr.running, vr.summary = false, "Verifier disabled"
    return
  end
  if not rsOnline or not rsName then
    vr.running, vr.summary = false, "RS Bridge offline"
    return
  end
  local p = peripheral.wrap(rsName)
  if not p then vr.running, vr.summary = false, "RS Bridge missing"; return end

  local todo, rep = {}, {}
  if vr.onlyFailed then
    for _, f in ipairs(vr.fails) do
      if f.kind == "fail" then todo[#todo + 1] = f.id end
    end
  else
    for _, id in ipairs(doctor.getPatternIds(p)) do
      if not vr.filter or id:find(vr.filter, 1, true) then
        todo[#todo + 1] = id
      end
    end
  end

  vr.done, vr.total, vr.pass, vr.fail, vr.skip = 0, #todo, 0, 0, 0
  vr.fails = {}
  vr.cur = ""
  for _, id in ipairs(todo) do
    if not running or vr.stop then break end
    vr.cur = shortId(id)
    doctor.beat.doctor = now()
    local res, msg = doctor.verifyOne(p, id)
    vr.done = vr.done + 1
    rep[#rep + 1] = res:upper() .. " " .. id .. " " .. (msg or "")
    if res == "pass" then
      vr.pass = vr.pass + 1
    elseif res == "skip" then
      vr.skip = vr.skip + 1
      vr.fails[#vr.fails + 1] = { id = id, kind = "skip", msg = msg }
    else
      vr.fail = vr.fail + 1
      vr.fails[#vr.fails + 1] = { id = id, kind = "fail", msg = msg }
    end
  end
  vr.cur = ""
  vr.running = false
  vr.stop = false
  vr.summary = vr.pass .. "/" .. vr.total .. " passed, " .. vr.fail .. " failed, " .. vr.skip .. " skipped"
  local ro = vr.runOpts or {}
  local f = fs.open("verify_report.txt", "w")
  if f then
    f.writeLine(string.format("SUMMARY total=%d done=%d pass=%d fail=%d skip=%d mode=%s", vr.total, vr.done, vr.pass, vr.fail, vr.skip, tostring(ro.mode or cfg("verifyMode"))))
    for _, ln in ipairs(rep) do f.writeLine(ln) end
    f.writeLine("DONE")
    f.close()
  end
  vr.runOpts = nil
  readRS()
  doctor.run()
end

-- Every craft goes through here, so the program knows which ones are still open
doctor.open, doctor.beat, doctor.hung = {}, {}, { n = 0 }
function doctor.order(p, what)
  local ok, job, err = pcall(p.craftItem, what)
  if ok and type(job) == "table" then table.insert(doctor.open, job) end
  return ok, job, err
end

function doctor.openJobs()
  for i = #doctor.open, 1, -1 do
    for _, f in ipairs({ "isDone", "isJobDone", "isCanceled", "isJobCanceled", "isCalculationNotSuccessful" }) do
      local job = doctor.open[i]
      if job and job[f] and select(2, pcall(job[f])) == true then table.remove(doctor.open, i) end
    end
  end
  return #doctor.open
end

-- Waits until no craft is open. true = safe to turn the computer off
function doctor.finishJobs(limit)
  local till, p = now() + limit, rsName and peripheral.wrap(rsName)
  while doctor.openJobs() > 0 and now() < till do sleep(0.5) end
  if #doctor.open > 0 then
    for _, job in ipairs(doctor.open) do if job.cancel then pcall(job.cancel) end end
    if p and p.cancelCraftingTasks then pcall(p.cancelCraftingTasks, {}) end
    till = now() + 10
    while doctor.openJobs() > 0 and now() < till do sleep(0.5) end
  end
  sleep(1)
  return #doctor.open == 0
end

-- The computer keeps only 256 waiting events. When many devices connect at once, an answer can get lost and the
-- part of the program that waits for it hangs for good. This finds such a part
function doctor.stalled()
  local limit = cfg("watchdog")
  if limit <= 0 then return nil end
  for name, at in pairs(doctor.beat) do
    if now() - at > limit then return name end
  end
end

function doctor.stockTick(force)
  local st = doctor.stock
  if not cfg("stockEnabled") then st.msg = "Off"; return end
  if not rsOnline or not rsName then st.msg = "No RS2"; return end
  if saved.stopped or tight or stuck or doctor.crit then st.msg = "Guarded"; return end
  if doctor.verify.running then st.msg = "Verifying"; return end
  if not force and (now() - (st.lastRun or 0) < cfg("stockInterval")) then return end
  st.lastRun = now()
  local p = peripheral.wrap(rsName)
  if not p then st.msg = "No RS2"; return end
  local ordered = 0
  for _, entry in ipairs(DOCTOR.stockList) do
    local goal = cfg(entry.key) or 0
    local cur = rsStock[entry.id] or 0
    local made = goal > 0 and cur < goal and doctor.madeAs(p, entry.id) or entry.id
    local itemSt = "off"
    if goal > 0 then
      if cur >= goal then
        itemSt = "ok"
      elseif p.isCrafting and (select(2, pcall(p.isCrafting, { name = made })) == true) then
        itemSt = "craft"
      elseif p.isCraftable and (select(2, pcall(p.isCraftable, { name = made })) ~= true) then
        itemSt = "nopat"
      elseif p.craftItem then
        -- The storage works out only after the order whether it has enough. So look at how the last
        -- order went: refused = ask for a quarter of it next time, accepted = twice as much again
        local size, last = st.size[entry.id] or 64, st.jobs[entry.id]
        local refused = false
        if type(last) == "table" and last.isCalculationNotSuccessful then
          local good, bad = pcall(last.isCalculationNotSuccessful)
          refused = good and bad == true
          size = refused and math.floor(size / 4) or size * 2
        end
        size = math.max(1, math.min(size, cfg("stockBatch")))
        local ok, job = doctor.order(p, { name = made, count = math.min(goal - cur, size) })
        st.size[entry.id], st.jobs[entry.id] = size, ok and job or nil
        if ok and job then
          itemSt = (refused and size == 1) and "miss" or "craft"
          if itemSt == "craft" then ordered = ordered + 1 end
        else
          itemSt = "wait"
        end
      end
    end
    st.items[entry.id] = { cur = cur, goal = goal, state = itemSt }
  end
  st.msg = ordered > 0 and ("Crafting +" .. ordered) or "OK"
end

-- Dispatch an external text command (from `factory_cmd.txt` or a Command Computer's `computer_command`).
local function dispatchCmd(rawA, subArg)
  if type(rawA) ~= "string" then return false end
  local cmd = rawA:match("^%S+") or ""
  local sub = type(subArg) == "string" and subArg or rawA:match("^%S+%s+(%S+)")
  if cmd == "verify_run" then
    os.queueEvent("verify_run", {
      onlyFailed = (sub == "retry"),
      mode = (sub == "check") and "check" or nil,
    })
  elseif cmd == "valve_status" then
    os.queueEvent("valve_cmd", { op = "status" })
  elseif cmd == "valve_incin_on" then
    os.queueEvent("valve_cmd", { op = "incin", on = true })
  elseif cmd == "valve_incin_off" then
    os.queueEvent("valve_cmd", { op = "incin", on = false })
  elseif cmd == "stock_now" then
    os.queueEvent("valve_cmd", { op = "stockNow" })
  else
    return false
  end
  return true
end

function doctor.loop()
  while running do
    doctor.beat.doctor = now()
    if fs.exists("factory_cmd.txt") then
      local f = fs.open("factory_cmd.txt", "r")
      local body = f and f.readAll() or ""
      if f then f.close() end
      fs.delete("factory_cmd.txt")
      for line in body:gmatch("[^\r\n]+") do dispatchCmd(line) end
    end
    doctor.valveSync()
    if doctor.growthTick then doctor.growthTick() end
    if doctor.verify.running then
      doctor.verifyRun()
    else
      doctor.stockTick(false)
    end
    sleep(1.5)
  end
end

-- Returns count of target (if given) and records all seen IDs for auto-detection.
local function amount(s, chest, what)
  local n = 0
  local items = ask(chest, "list")
  if items then
    for _, item in pairs(items) do
      if item.name then
        item.name = cfg("sameItem") and SAME[item.name] or item.name
        recordSeen(s, item.name)
        if what and item.name == what then n = n + item.count end
      end
    end
    return n
  end
  local tanks = ask(chest, "tanks")
  if not tanks then return nil end
  for _, tank in pairs(tanks) do
    if tank.name then
      recordSeen(s, tank.name)
      if what and tank.name == what then n = n + tank.amount end
    end
  end
  return n
end

local function docked(chest) return (ask(chest, "size") or 0) > 0 end

local function counting()
  local last, at = {}, 0
  while running do
    doctor.beat.counting = now()
    local group, others = {}, {}
    for _, s in ipairs(list) do
      local l = link(s)
      if seen(s) and l and #(l.chests or {}) > 0 then
        local mod = slotMod(s)
        s.burst = bursts(l.chests[1])
        table.insert((mod and mod.makes and s.burst) and group or others, s)
      end
    end
    for i = 1, math.min(GROUP, #others) do
      local s = others[(at + i - 1) % #others + 1]
      for _, chest in ipairs(link(s).chests) do last[chest] = nil end
      group[#group + 1] = s
    end
    at = #others > 0 and (at + GROUP) % #others or 0
    if #group == 0 then
      sleep(2)
    else
      local from, got = now(), {}
      repeat
        local jobs = {}
        for _, s in ipairs(group) do
          local l, mod = link(s), slotMod(s)
          local target = mod and mod.makes or nil
          for _, chest in ipairs(l and l.chests or {}) do
            jobs[#jobs + 1] = function()
              local n = amount(s, chest, target)
              if mod and mod.arm and n == 0 then n = docked(chest) and amount(s, chest, target) or nil end
              if target and n and last[chest] and n > last[chest] then
                got[s] = (got[s] or 0) + n - last[chest]
              end
              if n or not (mod and mod.arm) then last[chest] = n end
            end
          end
        end
        together(jobs)
        if #jobs == 0 then sleep(0.05) end
      until now() - from >= WINDOW or not running
      for _, s in ipairs(group) do
        local mod = slotMod(s)
        if mod and mod.makes then
          s.counts = s.counts or {}
          table.insert(s.counts, { got[s] or 0, now() - from })
          if #s.counts > (s.burst and 20 or 4) then table.remove(s.counts, 1) end
          local made, time = 0, 0
          for _, c in ipairs(s.counts) do made, time = made + c[1], time + c[2] end
          s.rate = time > 0 and (made / time * 60 * mod.times) or 0
        else
          s.rate = nil
        end
        if not mod or (link(s) and link(s).source == "manual") then detectSlot(s) end
      end
    end
  end
end

-- ---- deciding and power guarding

local function asleep(s)
  local l, mod = link(s), slotMod(s)
  local lim = slotIdle(s)
  return saved.sleep and lim > 0 and mod and mod.item and #(l and l.chests or {}) > 0 and now() - s.seen > lim
end

local function overloaded() return power.meter and power.load > power.cap end

local function choose()
  local want, room = {}, math.huge
  -- A Stressometer that shows nothing at all is not turning: its shaft is cut, or there is no power.
  -- Then nobody knows what fits, so only the few small units that make the fuel run.
  local blind = saved.guard and power.meter and power.cap <= 0
  local fuelLow = doctor.fuelLow()
  -- They go on at twice the reserve, so that they don't switch on and off all the time.
  if rsOnline then
    doctor.woodShort = (rsStock["minecraft:charcoal"] or 0) < FUEL.reserve * (doctor.woodShort and 2 or 1)
  end
  if saved.guard and power.meter and not blind then
    local rest = power.load
    for _, s in ipairs(list) do if works(s) and s.on then rest = rest - su(s) end end
    room = power.cap - math.max(0, rest)
  end
  for _, s in ipairs(order) do
    if works(s) then
      local l, mod = link(s), slotMod(s)
      local mname = mod and mod.name
      local keepIt = slotKeep(s)
      local firstIt = (mname and FIRSTS[mname]) or slotPriority(s) == "high"
      local diskIt = mod and mod.disks
      local fuelIt = mname and fuelLow and FUEL.is[mname]
      local sr = slotStoreRule(s)
      local runDisk = sr == "keep" or (sr == "auto" and (not mod or diskIt or keepIt or firstIt or fuelIt))
      local runStuck = keepIt or (mname and FIRSTS[mname]) or fuelIt
      local keepMin = slotKeepMin(s)
      local capMax = slotCapMax(s)
      local lowIng = rsOnline and mod and mod.item and keepMin > 0 and (rsStock[mod.item] or 0) < keepMin
      local atCap = false
      if rsOnline and mod and mod.makes and capMax > 0 then
        local curOut = rsStock[mod.makes] or 0
        local resumeAt = math.max(0, capMax - math.max(1, math.floor(capMax * 0.05)))
        if s.atCap then atCap = curOut >= resumeAt else atCap = curOut >= capMax end
      end
      s.atCap = atCap
      if l.off or (saved.stopped and not keepIt) then
        s.why = "hand"
      elseif tight and ((stuck and not runStuck) or (not stuck and not runDisk)) then
        s.why = "store"
      elseif s.docPaused then
        s.why = "doc"
      elseif asleep(s) then
        s.why = "sleep"
      elseif slotFullStop(s) and s.full then
        s.why = "full"
      elseif lowIng or (mname and rsOnline and doctor.woodShort and FUEL.waits[mname]) then
        s.why = "short"
      elseif atCap then
        s.why = "cap"
      elseif su(s) > room or (blind and not (mname and FUEL.is[mname])) then
        s.why = "power"
      else
        s.why = nil
        want[s] = true
        room = room - su(s)
      end
    end
  end
  return want
end

-- More than this can't come from the unit itself: something else sped up in the same moment.
local function suLimit(mod)
  return mod and math.max(1024, (mod.su or 256) * 4) or 4096
end

local function start(s)
  local before, l, mod = power.load, link(s), slotMod(s)
  set(s, true)
  -- The alternators' shafts need longer to speed up; read too early, their load would be booked on
  -- whichever unit starts next.
  for _ = 1, mod and mod.kind == "power" and 10 or 1 do
    sleep(0.3)
    readPower()
    if power.load > before then break end
  end
  local took = power.load - before
  if power.meter and l and not l.suManual and took > 0 and took <= suLimit(mod) and took ~= su(s) then
    l.su = took
    dirty = true
  end
end

local taken = false
local function exclusive(job)
  while taken do sleep(0.05) end
  taken = true
  job()
  taken = false
end

local function control()
  local calm
  while running do
    doctor.beat.control = now()
    exclusive(function()
      readPower()
      local want, off, nextOne = choose(), {}, nil
      for _, s in ipairs(order) do
        if works(s) then
          if s.on and not want[s] then
            off[#off + 1] = function() set(s, false) end
          elseif not s.on and want[s] and not nextOne and not (saved.guard and power.meter and power.cap > 0 and power.load + su(s) > power.cap) then
            nextOne = s
          end
        end
      end
      calm = false
      if #off > 0 then
        together(off)
        sleep(0.3)
      elseif nextOne then
        start(nextOne)
      else
        calm = true
        if dirty then save() end
      end
    end)
    sleep(calm and 1 or 0.05)
  end
end

local function watch()
  local round = 0
  while running do
    doctor.beat.watch = now()
    readMachines()
    if round % 3 == 0 then
      readChests()
      readRS()
      doctor.run()
    end
    if round % 15 == 0 then
      readStore()
      doctor.run()
    end
    round = round + 1
    sleep(2)
  end
end

local function state(s)
  if not seen(s) then return "none" end
  if s.gone or s.lost then return "lost" end
  if not works(s) then return s.full and "full" or "run" end
  if not s.on then return s.why or "power" end
  if overloaded() then return "power" end
  if s.speed == 0 and now() - (s.since or 0) > 5 then return "still" end
  if s.full then return "full" end
  local mod, l = slotMod(s), link(s)
  if mod and mod.item and #(l and l.chests or {}) > 0 and now() - s.seen > 14 then return "short" end
  return "run"
end

local UI = {}
local stateLabel = {}
for _, pair in ipairs(means) do stateLabel[pair[1]] = pair[2] end
stateLabel.none = "not connected"

-- ---- screens

local shows = {}
local DIRECT = { top = true, bottom = true, left = true, right = true, front = true, back = true }

local function isSignMonitor(name, w)
  if name == "term" then return false end
  if signOwner[name] or saved.wayfind[name] then return true end
  return false
end

local function addShow(name, target, signOverride)
  local w, h = target.getSize()
  local prev = shows[name]
  shows[name] = {
    win = window.create(target, 1, 1, w, h, false),
    w = w, h = h, zones = {},
    page = prev and prev.page or 1,
    open = prev and prev.open or nil,
    pick = prev and prev.pick or nil,
    tune = prev and prev.tune or nil,
    settings = prev and prev.settings or false,
    doctor = prev and prev.doctor or false,
    docTab = prev and prev.docTab or "inspect",
    docCtrlOnly = prev and prev.docCtrlOnly or false,
    verPage = prev and prev.verPage or 1,
    stockPage = prev and prev.stockPage or 1,
    pickPage = prev and prev.pickPage or 1,
    mode = prev and prev.mode or "card",
    fresh = prev and prev.fresh or nil,
    name = name, rowPage = prev and prev.rowPage or 1,
    isSign = (signOverride ~= nil) and signOverride or isSignMonitor(name, w),
    lastKey = nil,
  }
end

-- big text on the card, small text where there is a lot to read or tap
function UI.signScale(name, show)
  if saved.wayfind[name] or not cfg("signs") then return SIGN_SCALE end
  if not signOwner[name] or show and (show.fresh or show.mode ~= "card") then return SIGN_DETAIL end
  return SIGN_SCALE
end

function UI.rescale(show)
  local monitor = peripheral.wrap(show.name)
  local want = UI.signScale(show.name, show)
  if monitor and monitor.setTextScale and math.abs(monitor.getTextScale() - want) > 0.01 then
    monitor.setTextScale(want)
    addShow(show.name, monitor, true)
  end
end

local function findScreens()
  local termShow = shows.term
  local prevs = shows
  shows = {}
  if termShow then shows.term = termShow else addShow("term", term.current()) end
  for _, name in ipairs(peripheral.getNames()) do
    if peripheral.hasType(name, "monitor") then
      local monitor = peripheral.wrap(name)
      local w0, _ = monitor.getSize()
      local scale = (monitor.getTextScale and monitor.getTextScale()) or SCALE
      local w1 = w0 * scale
      local sign = signOwner[name] ~= nil or saved.wayfind[name] ~= nil or (not DIRECT[name] and w1 < SIGN_WIDE * 10 + 4)
      local wantScale = sign and UI.signScale(name, prevs[name]) or SCALE
      if not monitor.getTextScale or math.abs(scale - wantScale) > 0.01 then
        monitor.setTextScale(wantScale)
      end
      shows[name] = prevs[name]
      addShow(name, monitor, sign)
    end
  end
end

local function write(show, x, y, text, fg, bg)
  if y < 1 or y > show.h or x > show.w then return end
  local room = show.w - x + 1
  if #text > room then text = text:sub(1, room) end
  show.win.setCursorPos(x, y)
  show.win.setTextColour(fg or colors.white)
  show.win.setBackgroundColour(bg or colors.black)
  show.win.write(text)
end

local function fillLine(show, y, bg)
  write(show, 1, y, (" "):rep(show.w), colors.white, bg or colors.black)
end

local function button(show, x, y, text, what, lit, bgOff)
  local bg = lit and colors.lime or (bgOff or colors.gray)
  local fg = lit and colors.black or colors.white
  write(show, x, y, " " .. text .. " ", fg, bg)
  show.zones[#show.zones + 1] = { x = x, y = y, w = #text + 2, what = what }
  return x + #text + 3
end

local function thousands(n)
  local text = tostring(math.floor(n + 0.5))
  local more
  repeat text, more = text:gsub("^(%d+)(%d%d%d)", "%1,%2") until more == 0
  return text
end

local function rate(s)
  local mod = slotMod(s)
  if not mod or not s.rate then return nil end
  local n = s.rate < 9.95 and ("%.1f"):format(s.rate):gsub("%.0$", "") or thousands(s.rate)
  local unit = mod.makes == "minecraft:lava" and " mB" or (mod.makes:find("essence$") and not mod.name:find("Essence") and " ess" or "")
  return n, unit
end

local function slotTitle(s)
  local mod = slotMod(s)
  if mod then return mod.name end
  if seen(s) then return "What is here?" end
  return "Free (" .. s.id .. ")"
end

local function srcBadge(s)
  local l = link(s)
  if s.fixed then return "F" end
  if not l or not l.module then return "?" end
  return l.source == "manual" and "M" or "A"
end

local function tierInfo(s)
  local mod, l = slotMod(s), link(s)
  if not mod or not mod.tierKind then return nil end
  local listT = TIERS[mod.tierKind]
  local idx = math.max(1, math.min(#listT, (l and l.tier) or 1))
  return listT[idx], listT[idx + 1], idx, #listT
end

local function drawPower(show)
  local w = show.w
  local text = "No Stressometer: power guard is off"
  local part, bar = 0, colors.gray
  if power.meter then
    local tooMuch = overloaded()
    text = thousands(power.load) .. " of " .. thousands(power.cap) .. " SU" .. (tooMuch and "  OVERLOADED" or "")
    part = power.cap > 0 and math.min(1, power.load / power.cap) or 1
    bar = tooMuch and colors.red or part > 0.95 and colors.orange or colors.green
  end
  local badge = stuck and " STUCK" or tight and " DISK" or ""
  if store and w >= #text + 20 then
    text = text .. "   Vault " .. math.floor(store * 100 + 0.5) .. "% full" .. badge
  end
  text = (" " .. text .. (" "):rep(w)):sub(1, w)
  local cut = math.floor(part * w + 0.5)
  write(show, 1, 1, text:sub(1, cut), colors.white, bar)
  write(show, cut + 1, 1, text:sub(cut + 1), colors.white, colors.gray)
end

local OPT = {
  idle = { 0, 30, 60, 120, 300, 600 },
  prio = { "low", "norm", "high" },
  prioLbl = { low = "Low", norm = "Normal", high = "High" },
  store = { "auto", "keep", "pause" },
  storeLbl = { auto = "Auto", keep = "Keep", pause = "Pause" },
  side = { "left", "right", "front", "back", "top", "bottom" },
  full = { 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 2 },
  room = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8 },
  stuck = { 0.8, 0.85, 0.9, 0.95, 0.98, 0.99 },
  diskGrace = { 15, 30, 60, 120, 300 },
  watchdog = { 0, 60, 120, 300, 600 },
  diskFree = { 0, 0.5, 0.65, 0.8, 0.9, 0.95 },
  fullChests = { 0, 1, 2, 3, 4, 6 },
  keepMin = { 0, 16, 64, 256, 1024, 4096, 16384 },
  capMax = { 0, 64, 256, 1024, 4096, 16384, 65536 },
  docHigh = { 0.50, 0.60, 0.70, 0.75, 0.80, 0.85, 0.90, 0.95 },
  docLow = { 0.30, 0.40, 0.50, 0.60, 0.65, 0.70, 0.75, 0.80, 0.85 },
  docCrit = { 0.70, 0.80, 0.85, 0.90, 0.92, 0.95, 0.98 },
  docShare = { 0, 0.05, 0.08, 0.10, 0.12, 0.15, 0.20, 0.25, 0.35, 0.50 },
  docMinFree = { 0, 4096, 8192, 16384, 32768, 65536, 131072 },
  valveSide = { "left", "right", "front", "back", "top", "bottom" },
  valveBatch = { 64, 256, 1024, 4096 },
  valveAutoDump = { 0, 0.60, 0.70, 0.75, 0.85, 0.90, 0.95 },
  valveKeep = { 0, 256, 1024, 4096, 16384, 65536 },
  verifyCount = { 1, 2, 4, 8 },
  verifyTimeout = { 5, 10, 20, 30, 60 },
  stockInterval = { 10, 15, 30, 60, 120 },
  stockScaffolding = { 0, 64, 128, 256, 512, 1024, 2048, 4096 },
  stockBambooBlock = { 0, 64, 128, 256, 512, 1024, 2048, 4096 },
  stockBatch = { 16, 64, 128, 256, 512, 1024 },
}
for _, e in ipairs(DOCTOR.stockList) do OPT[e.key] = OPT[e.key] or OPT.stockScaffolding end

local function fmtIdle(v)
  return v == 0 and "Off" or (v .. "s")
end

local function fmtCompact(n)
  n = math.floor((n or 0) + 0.5)
  if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
  if n >= 10000 then return string.format("%dk", math.floor(n / 1000 + 0.5)) end
  if n >= 1000 then return string.format("%.1fk", n / 1000) end
  return tostring(n)
end

local function fmtLimit(v)
  return (not v or v == 0) and "Off" or fmtCompact(v)
end

local function slotRuleSummary(s)
  local l = link(s)
  if not l then return nil end
  local tags = {}
  if l.priority then tags[#tags + 1] = OPT.prioLbl[l.priority] end
  if l.storeRule and l.storeRule ~= "auto" then tags[#tags + 1] = "St:" .. OPT.storeLbl[l.storeRule] end
  if l.keep ~= nil then tags[#tags + 1] = l.keep and "Keep" or "NoKeep" end
  if l.idle ~= nil then tags[#tags + 1] = "Slp:" .. fmtIdle(l.idle) end
  if l.fullStop then tags[#tags + 1] = "FullStop" end
  if l.keepMin and l.keepMin > 0 then tags[#tags + 1] = "Kp:" .. fmtCompact(l.keepMin) end
  if l.capMax and l.capMax > 0 then tags[#tags + 1] = "Cap:" .. fmtCompact(l.capMax) end
  if l.suManual then tags[#tags + 1] = "SU*" end
  return #tags > 0 and table.concat(tags, ",") or nil
end

-- Draws the inline drop-down or detail card for slot s; returns lines used.
function UI.drawDropPanel(show, s, x, y, wide, maxY)
  local l, mod = link(s), slotMod(s)
  local inner = wide - 2
  local bg = colors.gray
  local r0 = y
  local function ln(txt, fg, bgCol)
    if y > maxY then return end
    write(show, x + 1, y, (" " .. txt .. (" "):rep(inner)):sub(1, inner), fg or colors.white, bgCol or bg)
    y = y + 1
  end

  local srcTxt = s.fixed and "fixed" or (l and l.source) or "unassigned"
  ln(s.id .. " [" .. srcTxt .. "]  R" .. s.row .. " S" .. s.col, colors.yellow, colors.blue)

  if s.conflict and y <= maxY then
    local ctxt = "! Sees: " .. s.conflict
    write(show, x + 1, y, (" " .. ctxt .. (" "):rep(inner)):sub(1, inner), colors.black, colors.orange)
    local bx = x + 1 + math.max(1, inner - 14)
    if inner >= 24 then
      bx = button(show, bx, y, "Use", { cmd = "useConflict", slot = s }, true)
      button(show, bx, y, "Keep", { cmd = "keepConflict", slot = s }, false, colors.black)
    end
    y = y + 1
  end

  local st = state(s)
  if mod then
    local inOut = mod.item and (shortId(mod.item) .. " -> " .. shortId(mod.makes)) or ("Makes: " .. shortId(mod.makes))
    if mod.also then inOut = inOut .. " + " .. shortId(mod.also) end
    ln(inOut, colors.white)
    local n, unit = rate(s)
    local rStr = n and (n .. unit .. "/m") or "--"
    local rpmStr = s.speed and ("  " .. math.floor(math.abs(s.speed) + 0.5) .. " RPM") or ""
    local suTag = thousands(su(s)) .. (l and l.suManual and "* SU" or " SU")
    ln("Rate: " .. rStr .. "  " .. suTag .. rpmStr, colors.lightBlue)
    local chStr = s.chestSize and ("  Chest: " .. s.chestUsed .. "/" .. s.chestSize) or ""
    if rsOnline then
      local stkStr
      if mod.item and mod.makes then
        stkStr = "Stock: " .. fmtCompact(rsStock[mod.item] or 0) .. " -> " .. fmtCompact(rsStock[mod.makes] or 0)
      elseif mod.makes then
        stkStr = "Stock: " .. fmtCompact(rsStock[mod.makes] or 0)
      else
        stkStr = "RS2: " .. mod.reserve
      end
      ln(stkStr .. chStr, colors.cyan)
    else
      ln("RS2: " .. mod.reserve .. chStr, colors.lightGray)
    end
    local rules = slotRuleSummary(s)
    local whyStr = (st == "doc" and s.docWhy) and (" (" .. s.docWhy .. ")") or ""
    local stLine = "State: " .. (stateLabel[st] or st) .. whyStr .. (rules and ("  [" .. rules .. "]") or "")
    ln(stLine, st == "run" and colors.lime or st == "doc" and colors.magenta or colors.white)
    local curT, nxtT, idx, totT = tierInfo(s)
    if curT then
      if y <= maxY then
        local tStr = " Tier: " .. curT.name .. " (" .. curT.rate .. ")"
        write(show, x + 1, y, (tStr .. (" "):rep(inner)):sub(1, inner), colors.white, bg)
        if inner >= 28 then
          local bx = x + inner - 7
          bx = button(show, bx, y, "-", { cmd = "tier", slot = s, delta = -1 }, false, colors.black)
          button(show, bx, y, "+", { cmd = "tier", slot = s, delta = 1 }, false, colors.black)
        end
        y = y + 1
      end
      if nxtT then
        ln("Next: " .. nxtT.name .. " (" .. nxtT.rate .. ", " .. nxtT.gain .. ")", colors.lime)
        ln("Cost: " .. nxtT.cost, colors.lightGray)
      else
        ln("Max tier (" .. idx .. "/" .. totT .. ")", colors.lime)
      end
    end
    if UI.growth.lib then
      for _, e in ipairs(UI.growth.lib.slot(s.id)) do
        if e.t:match("^(.-):") == mod.name and not UI.growth.lib.isDone(e) then
          local text, ready = UI.growth.lack(e, 99)
          ln("Upgrade" .. e.t:match(":.*") .. (e.shards and (", " .. UI.growth.lib.shards(e) .. " shards") or "") .. (rsOnline and ready and " (ready)" or ""), rsOnline and ready and colors.lime or colors.yellow)
          break
        end
      end
    end
  else
    ln("Unassigned slot. Pick what is here.", colors.orange)
  end

  if y <= maxY then
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
    local bx = x + 2
    if works(s) then
      if st == "doc" then
        bx = button(show, bx, y, "Release", { cmd = "docToggleSlot", slot = s }, true, colors.black)
      else
        bx = button(show, bx, y, s.on and "Off" or "On", { cmd = "toggle", slot = s }, not (l and l.off), colors.black)
      end
    end
    if not s.fixed then
      bx = button(show, bx, y, inner >= 36 and "What is here?" or "Mod?", { cmd = "pickOpen", slot = s }, false, colors.black)
    end
    if l then
      bx = button(show, bx, y, "Tune", { cmd = "tuneOpen", slot = s }, slotRuleSummary(s) ~= nil, colors.black)
    end
    button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

function UI.drawSlotControls(show, s, x, y, wide, maxY)
  local l, mod = link(s), slotMod(s)
  local inner = wide - 2
  local bg = colors.gray
  local r0 = y
  local st = state(s)
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  local function hdr(txt)
    if y > maxY then return end
    write(show, x + 1, y, (" " .. txt .. (" "):rep(inner)):sub(1, inner), colors.yellow, colors.blue)
    y = y + 1
  end

  hdr(s.id .. " Controls - " .. slotTitle(s))

  if y <= maxY then
    local pr = slotPriority(s)
    rowBg()
    write(show, x + 2, y, "Priority:   " .. OPT.prioLbl[pr] .. (l and l.priority and "*" or ""), pr == "high" and colors.lime or pr == "low" and colors.lightGray or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "<", { cmd = "prio", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, ">", { cmd = "prio", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local sr = slotStoreRule(s)
    rowBg()
    write(show, x + 2, y, "Storage:    " .. OPT.storeLbl[sr], sr == "keep" and colors.cyan or sr == "pause" and colors.orange or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "<", { cmd = "storeRule", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, ">", { cmd = "storeRule", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local kp = slotKeep(s)
    rowBg()
    write(show, x + 2, y, "Stop-all:   " .. (kp and "Keep" or "Pause"), kp and colors.lime or colors.white, bg)
    button(show, x + inner - 7, y, kp and "Keep" or "Pause", { cmd = "keep", slot = s }, kp, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local idl = slotIdle(s)
    local isDef = not (l and l.idle ~= nil)
    rowBg()
    write(show, x + 2, y, "Idle sleep: " .. fmtIdle(idl) .. (isDef and " (def)" or ""), idl == 0 and colors.orange or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "idle", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "idle", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local fsOn = slotFullStop(s)
    rowBg()
    write(show, x + 2, y, "Full stop:  " .. (fsOn and "On" or "Off"), fsOn and colors.lime or colors.white, bg)
    button(show, x + inner - 5, y, fsOn and "On" or "Off", { cmd = "fullStop", slot = s }, fsOn, colors.black)
    y = y + 1
  end

  if mod and mod.item and y <= maxY then
    local km = slotKeepMin(s)
    rowBg()
    local hint = (not rsOnline and km > 0) and " (no RS)" or ""
    write(show, x + 2, y, "Keep ing:   " .. fmtLimit(km) .. hint, km > 0 and (rsOnline and colors.cyan or colors.orange) or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "keepMin", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "keepMin", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if mod and mod.makes and y <= maxY then
    local cm = slotCapMax(s)
    rowBg()
    local hint = (not rsOnline and cm > 0) and " (no RS)" or ""
    write(show, x + 2, y, "Stock cap:  " .. fmtLimit(cm) .. hint, cm > 0 and (rsOnline and colors.lightBlue or colors.orange) or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "capMax", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "capMax", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local suVal = su(s)
    local man = l and l.suManual
    rowBg()
    write(show, x + 2, y, "Power SU:   " .. thousands(suVal) .. (man and "*" or " (auto)"), man and colors.yellow or colors.lightBlue, bg)
    local bx = button(show, x + inner - 11, y, "-", { cmd = "su", slot = s, delta = -64 }, false, colors.black)
    bx = button(show, bx, y, "+", { cmd = "su", slot = s, delta = 64 }, false, colors.black)
    button(show, bx, y, "A", { cmd = "suAuto", slot = s }, not man, colors.black)
    y = y + 1
  end

  if works(s) and y <= maxY then
    rowBg()
    write(show, x + 2, y, "Relay side: " .. side(s), colors.white, bg)
    local bx = button(show, x + inner - 7, y, "<", { cmd = "relaySide", slot = s, delta = -1 }, false, colors.black)
    button(show, bx, y, ">", { cmd = "relaySide", slot = s, delta = 1 }, false, colors.black)
    y = y + 1
  end

  if y <= maxY then
    local rsTag = rsOnline and "RS Bridge OK" or "no RS Bridge"
    local rNote = "Det: " .. (mod and mod.reserve or "none") .. "  [" .. rsTag .. "]"
    write(show, x + 1, y, (" " .. rNote .. (" "):rep(inner)):sub(1, inner), rsOnline and colors.cyan or colors.lightGray, bg)
    y = y + 1
  end

  if y <= maxY then
    rowBg()
    local bx = x + 2
    if works(s) then
      if st == "doc" then
        bx = button(show, bx, y, "Release", { cmd = "docToggleSlot", slot = s }, true, colors.black)
      else
        bx = button(show, bx, y, s.on and "Off" or "On", { cmd = "toggle", slot = s }, not (l and l.off), colors.black)
      end
    end
    bx = button(show, bx, y, "Info", { cmd = "tuneBack" }, false, colors.black)
    bx = button(show, bx, y, "Reset", { cmd = "resetSlot", slot = s }, false, colors.black)
    if (st == "sleep" or st == "short") and bx + 13 <= x + inner then
      bx = button(show, bx, y, "Wake", { cmd = "wake", slot = s }, false, colors.black)
    end
    button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

UI.settingsRows = 17 -- the title, 15 settings and the buttons
function UI.drawSettings(show, x, y, wide, maxY)
  local inner = wide - 2
  local bg = colors.gray
  local r0 = y
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  if y <= maxY then
    write(show, x + 1, y, (" Factory Settings (.factory)" .. (" "):rep(inner)):sub(1, inner), colors.yellow, colors.blue)
    y = y + 1
  end

  local function stepRow(label, valTxt, key, valCol)
    if y > maxY then return end
    rowBg()
    write(show, x + 2, y, string.format("%-18s %s", label, valTxt), valCol or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = key, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "cfgStep", key = key, delta = 1 }, false, colors.black)
    y = y + 1
  end
  local function togRow(label, key)
    if y > maxY then return end
    local on = cfg(key)
    rowBg()
    write(show, x + 2, y, string.format("%-18s %s", label, on and "On" or "Off"), on and colors.lime or colors.lightGray, bg)
    button(show, x + inner - 5, y, on and "On" or "Off", { cmd = "cfgToggle", key = key }, on, colors.black)
    y = y + 1
  end

  local fullV = cfg("full")
  stepRow("Vault full guard:", fullV >= 2 and "Off" or (math.floor(fullV * 100 + 0.5) .. "%"), "full", fullV >= 2 and colors.orange or colors.cyan)
  stepRow("Vault room goal:", math.floor(cfg("room") * 100 + 0.5) .. "%", "room", colors.cyan)
  stepRow("Vault stuck lim:", math.floor(cfg("stuck") * 100 + 0.5) .. "%", "stuck", colors.red)
  stepRow("Default idle:", fmtIdle(cfg("idle")), "idle", colors.white)
  local df = cfg("diskFree")
  stepRow("Guard waits till disk:", df == 0 and "Off" or (math.floor(df * 100 + 0.5) .. "%"), "diskFree", colors.cyan)
  stepRow("Disk grace:", cfg("diskGrace") .. "s", "diskGrace", colors.white)
  local fc = cfg("fullChests")
  stepRow("Full chests arm:", fc == 0 and "Off" or tostring(fc), "fullChests", colors.white)
  togRow("Auto-detect:", "autoDetect")
  togRow("Empty units by plan:", "planLabels")
  togRow("Displays link in order:", "signWalk")
  togRow("Top overview:", "topInfo")
  togRow("Slot signs:", "signs")
  togRow("RS2 bridge:", "rsBridge")
  togRow("Growth page:", "growth")
  togRow("Count same items of other mods together:", "sameItem")
  local wd = cfg("watchdog")
  stepRow("Watchdog:", (wd == 0 and "Off" or wd .. "s") .. (doctor.hung.n > 0 and "  (" .. doctor.hung.n .. "x " .. doctor.hung.name .. ")" or ""), "watchdog", colors.white)

  if y <= maxY then
    rowBg()
    local bx = button(show, x + 2, y, "Restart safely", { cmd = "restart" }, false, colors.black)
    bx = button(show, bx, y, "Reset defaults", { cmd = "cfgReset" }, false, colors.black)
    button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

function UI.drawDoctorCfg(show, x, y, inner, maxY, bg, mode)
  local r0, big = y, inner >= 64
  local modeLbl = mode == "auto" and "Auto" or mode == "advise" and "Manual" or "Off"
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  local function stepRow(label, valTxt, key, valCol)
    if y > maxY then return end
    rowBg()
    write(show, x + 2, y, string.format("%-20s %s", label, valTxt), valCol or colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = key, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "cfgStep", key = key, delta = 1 }, false, colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local mCol = mode == "auto" and colors.lime or mode == "advise" and colors.yellow or colors.lightGray
    write(show, x + 2, y, string.format("%-20s %s", "Auto-pause mode:", modeLbl), mCol, bg)
    button(show, x + inner - #modeLbl - 2, y, modeLbl, { cmd = "docCycleMode" }, mode == "auto", colors.black)
    y = y + 1
  end
  stepRow("Pause hogs above:", math.floor(cfg("docHigh") * 100 + 0.5) .. "%", "docHigh", colors.orange)
  stepRow("Resume hogs below:", math.floor(cfg("docLow") * 100 + 0.5) .. "%", "docLow", colors.lime)
  stepRow("Stop all above:", math.floor(cfg("docCrit") * 100 + 0.5) .. "%", "docCrit", colors.red)
  local sh = cfg("docShare")
  stepRow("Max share per item:", sh == 0 and "Off" or (math.floor(sh * 100 + 0.5) .. "%"), "docShare", sh == 0 and colors.lightGray or colors.cyan)
  local mf = cfg("docMinFree")
  stepRow("Keep free space:", mf == 0 and "Off" or fmtCompact(mf), "docMinFree", mf == 0 and colors.lightGray or colors.lightBlue)
  if y <= maxY then
    local ks = cfg("docKeepSafe")
    rowBg()
    write(show, x + 2, y, string.format("%-20s %s", "Protect 64k disks:", ks and "On" or "Off"), ks and colors.lime or colors.orange, bg)
    button(show, x + inner - 5, y, ks and "On" or "Off", { cmd = "cfgToggle", key = "docKeepSafe" }, ks, colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local bx = button(show, x + 2, y, big and "Back to Storage" or "Items", { cmd = "docTab", tab = "inspect" }, false, colors.black)
    bx = button(show, bx, y, big and "Reset defaults" or "Reset", { cmd = "docReset" }, false, colors.black)
    button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

function UI.drawDoctorValve(show, x, y, inner, maxY, bg)
  local r0, v, big = y, doctor.valve, inner >= 64
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  if y <= maxY then
    rowBg()
    local bStr = big and ("Drop barrel: " .. (v.barrel and ("Ready (" .. v.brlItems .. " items)") or (v.ambiguousB and ("Pick (" .. #v.candsB .. ")") or ("Missing (" .. #v.candsB .. ")")))) or ("Barrel:" .. (v.barrel and ("OK(" .. v.brlItems .. ")") or (v.ambiguousB and ("Pick(" .. #v.candsB .. ")") or "None")))
    local rStr = big and ("Lava switch: " .. (v.relay and "Ready" or (v.ambiguousR and ("Pick (" .. #v.candsR .. ")") or ("Missing (" .. #v.candsR .. ")")))) or ("Relay:" .. (v.relay and "OK" or (v.ambiguousR and ("Pick(" .. #v.candsR .. ")") or "None")))
    local iStr = v.incinActive and (v.leverOn and (big and "LEVER ON!" or "LEVER!") or (big and "LAVA ON!" or "LAVA!")) or "SAFE"
    write(show, x + 2, y, (bStr .. (big and "   " or "  ") .. rStr):sub(1, math.max(10, inner - #iStr - 4)), (v.barrel and v.relay) and colors.lime or colors.orange, bg)
    write(show, math.max(x + 2, x + inner - #iStr - 1), y, iStr, v.incinActive and colors.red or colors.lime, bg)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local shTxt
    if big then
      shTxt = v.incinActive and (v.leverOn and "Pit floor: OPEN (physical lever is ON!)" or "Pit floor: OPEN (items drop into LAVA!)") or (cfg("valveEnabled") and "Pit floor: CLOSED (safe to pick up)" or "Pit floor: CLOSED (valve disabled)")
    else
      shTxt = v.incinActive and (v.leverOn and "Floor: OPEN (LEVER!)" or "Floor: OPEN (LAVA!)") or (cfg("valveEnabled") and "Floor: SAFE (pickup)" or "Floor: SAFE (off)")
    end
    local bTxt = big and (cfg("valveIncin") and "Burn items: ON " or "Burn items: OFF") or (cfg("valveIncin") and "Burn: ON " or "Burn: OFF")
    write(show, x + 2, y, shTxt:sub(1, inner - #bTxt - 5), v.incinActive and colors.red or colors.lime, bg)
    button(show, x + inner - #bTxt - 2, y, bTxt, { cmd = "cfgToggle", key = "valveIncin" }, false, cfg("valveIncin") and colors.red or colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local en, ad = cfg("valveEnabled"), cfg("valveAutoDump")
    local vLbl = big and "Overflow valve:" or "Valve:"
    write(show, x + 2, y, vLbl, colors.white, bg)
    local bx = button(show, x + 3 + #vLbl, y, en and "On" or "Off", { cmd = "cfgToggle", key = "valveEnabled" }, en, colors.black)
    local adTxt = (big and "Auto-dump above: " or "Auto-dump:") .. (ad == 0 and "Off" or (math.floor(ad * 100 + 0.5) .. "%"))
    write(show, bx + (big and 1 or 0), y, adTxt, ad == 0 and colors.lightGray or colors.cyan, bg)
    local sbx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = "valveAutoDump", delta = -1 }, false, colors.black)
    button(show, sbx, y, "+", { cmd = "cfgStep", key = "valveAutoDump", delta = 1 }, false, colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local bTxt = (big and "Dump size: " or "Size:") .. fmtCompact(cfg("valveBatch"))
    write(show, x + 2, y, bTxt, colors.white, bg)
    local bx = button(show, x + (big and 18 or 11), y, "-", { cmd = "cfgStep", key = "valveBatch", delta = -1 }, false, colors.black)
    bx = button(show, bx, y, "+", { cmd = "cfgStep", key = "valveBatch", delta = 1 }, false, colors.black)
    local kTxt = (big and " Always keep: " or "Keep:") .. fmtLimit(cfg("valveKeep"))
    write(show, bx + (big and 1 or 0), y, kTxt, colors.lightBlue, bg)
    local kbx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = "valveKeep", delta = -1 }, false, colors.black)
    button(show, kbx, y, "+", { cmd = "cfgStep", key = "valveKeep", delta = 1 }, false, colors.black)
    y = y + 1
  end
  local hogSlots = math.max(0, maxY - y - 1)
  local shown = 0
  for _, h in ipairs(doctor.hogs) do
    if shown >= hogSlots or y > maxY - 2 then break end
    if not h.id:find("crystal") then
      rowBg()
      local nameW = math.max(8, inner - (big and 30 or 25))
      write(show, x + 2, y, (h.name .. (" "):rep(nameW)):sub(1, nameW) .. string.format(" %5s", fmtCompact(h.count)), colors.white, bg)
      local bx = button(show, x + inner - (big and 21 or 16), y, "Dump", { cmd = "valveDump", id = h.id, mode = "batch" }, false, colors.black)
      button(show, bx, y, big and "Dump excess" or "Excess", { cmd = "valveDump", id = h.id, mode = "excess" }, h.count > cfg("valveKeep"), colors.black)
      y = y + 1
      shown = shown + 1
    end
  end
  if shown == 0 and y <= maxY - 2 then
    rowBg()
    write(show, x + 2, y, rsOnline and "No items in RS2 to dump." or "RS Bridge offline.", colors.lightGray, bg)
    y = y + 1
  end
  if y <= maxY - 1 then
    rowBg()
    local msg = v.lastMsg or "Ready"
    if big and msg == "Ready" then msg = "Ready - click Dump to drop items into the pit." end
    write(show, x + 2, y, msg:sub(1, inner - 2), colors.yellow, bg)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local sideName = cfg("valveSide") or "front"
    local bx = button(show, x + 2, y, big and "Auto-find" or "Auto", { cmd = "valveBindAuto" }, cfg("valveBarrel") == "" and cfg("valveRelay") == "", colors.black)
    bx = button(show, bx, y, big and "Next barrel" or "Barrel>", { cmd = "valveNextBarrel" }, cfg("valveBarrel") ~= "", colors.black)
    bx = button(show, bx, y, big and "Next relay" or "Relay>", { cmd = "valveNextRelay" }, cfg("valveRelay") ~= "", colors.black)
    bx = button(show, bx, y, (big and "Relay side: " or "Side:") .. sideName, { cmd = "cfgStep", key = "valveSide", delta = 1, wrap = true }, false, colors.black)
    if bx + 7 <= x + inner then button(show, bx, y, "Close", { cmd = "close" }, false, colors.black) end
    y = y + 1
  end
  return y - r0
end

function UI.drawDoctorVerify(show, x, y, inner, maxY, bg)
  local r0, vr, big = y, doctor.verify, inner >= 64
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  if y <= maxY then
    rowBg()
    if vr.running then
      local pTxt = string.format("Testing %d/%d: %s", vr.done, vr.total, vr.cur or "")
      write(show, x + 2, y, pTxt:sub(1, inner - 2), colors.yellow, bg)
    else
      local col = vr.fail > 0 and colors.orange or vr.pass > 0 and colors.lime or colors.white
      write(show, x + 2, y, ("Last test: " .. (vr.summary or "Not run yet")):sub(1, inner - 2), col, bg)
    end
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local en, md, sk = cfg("verifyEnabled"), cfg("verifyMode"), cfg("verifySkipCrystals")
    local vLbl = big and "Verifier:" or "Tests:"
    write(show, x + 2, y, vLbl, colors.white, bg)
    local bx = button(show, x + 3 + #vLbl, y, en and "On" or "Off", { cmd = "cfgToggle", key = "verifyEnabled" }, en, colors.black)
    write(show, bx, y, "Mode:", colors.white, bg)
    local mdTxt = big and (md == "craft" and "Craft test" or "Check only") or (md == "craft" and "Craft" or "Check")
    bx = button(show, bx + 5, y, mdTxt, { cmd = "verifyMode" }, md == "craft", colors.black)
    local cLbl = big and "Crystals:" or "Crystal:"
    write(show, bx, y, cLbl, colors.white, bg)
    button(show, bx + #cLbl, y, sk and "Skip" or (big and "Include" or "All"), { cmd = "cfgToggle", key = "verifySkipCrystals" }, sk, colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local tm, cn, ac = cfg("verifyTimeout"), cfg("verifyCount"), cfg("verifyAutoCancel")
    local tTxt = (big and "Timeout: " or "Wait:") .. tm .. "s"
    write(show, x + 2, y, tTxt, colors.white, bg)
    local bx = button(show, x + (big and 15 or 11), y, "-", { cmd = "cfgStep", key = "verifyTimeout", delta = -1 }, false, colors.black)
    bx = button(show, bx, y, "+", { cmd = "cfgStep", key = "verifyTimeout", delta = 1 }, false, colors.black)
    local qTxt = (big and "Amount: " or "Qty:") .. cn
    write(show, bx + (big and 1 or 0), y, qTxt, colors.white, bg)
    bx = button(show, bx + (big and 11 or 6), y, "-", { cmd = "cfgStep", key = "verifyCount", delta = -1 }, false, colors.black)
    bx = button(show, bx, y, "+", { cmd = "cfgStep", key = "verifyCount", delta = 1 }, false, colors.black)
    local acLbl = big and "Auto-cancel:" or "Cancel:"
    local acBtnX = x + inner - 5
    write(show, math.max(bx, acBtnX - #acLbl), y, acLbl, colors.white, bg)
    button(show, acBtnX, y, ac and "On" or "Off", { cmd = "cfgToggle", key = "verifyAutoCancel" }, ac, colors.black)
    y = y + 1
  end
  local listRows = math.max(1, maxY - y)
  local pages = math.max(1, math.ceil(#vr.fails / listRows))
  show.verPage = math.max(1, math.min(pages, show.verPage or 1))
  if #vr.fails == 0 then
    if y <= maxY - 1 then
      rowBg()
      local msg = vr.running and "Testing patterns live in RS2..." or vr.pass > 0 and "All tested patterns passed!" or (big and "Press Test all to verify every autocrafting pattern." or "Press Test all to verify all RS2 patterns.")
      write(show, x + 2, y, msg:sub(1, inner - 2), colors.lime, bg)
      y = y + 1
    end
  else
    local from = (show.verPage - 1) * listRows + 1
    for i = from, math.min(#vr.fails, from + listRows - 1) do
      if y > maxY - 1 then break end
      local f = vr.fails[i]
      rowBg()
      local ln = string.format("%s %s: %s", f.kind == "skip" and "SKIP" or "FAIL", shortId(f.id), f.msg or "")
      write(show, x + 2, y, ln:sub(1, inner - 2), f.kind == "skip" and colors.lightBlue or colors.orange, bg)
      y = y + 1
    end
  end
  if y <= maxY then
    rowBg()
    local bx = button(show, x + 2, y, "Test all", { cmd = "verifyStart", onlyFailed = false }, vr.running and not vr.onlyFailed, colors.black)
    bx = button(show, bx, y, big and "Retry failed" or "Retry", { cmd = "verifyStart", onlyFailed = true }, vr.running and vr.onlyFailed, colors.black)
    bx = button(show, bx, y, "Stop", { cmd = "verifyStop" }, false, colors.black)
    if pages > 1 then
      bx = button(show, bx, y, "<", { cmd = "verPrev" }, false, colors.black)
      bx = button(show, bx, y, ">", { cmd = "verNext", pages = pages }, false, colors.black)
    end
    bx = button(show, bx, y, big and "Cancel jobs" or "Cancel", { cmd = "verifyCancelAll" }, false, colors.black)
    if bx + 7 <= x + inner then button(show, bx, y, "Close", { cmd = "close" }, false, colors.black) end
    y = y + 1
  end
  return y - r0
end

function UI.drawDoctorStock(show, x, y, inner, maxY, bg)
  local r0, st, big = y, doctor.stock, inner >= 64
  local stateWord = { ok = "stocked", off = "off", craft = "crafting", miss = "missing", nopat = "no pattern", wait = "waiting" }
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  if y <= maxY then
    rowBg()
    local hdr = (big and "Storage: " or "RS2: ") .. (rsOnline and "Online" or "Offline") .. (big and "   Auto-Stock: " or "  Status: ") .. (st.msg or "Idle")
    write(show, x + 2, y, hdr:sub(1, inner - 2), rsOnline and colors.cyan or colors.orange, bg)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local en, iv = cfg("stockEnabled"), cfg("stockInterval")
    write(show, x + 2, y, "Auto-Stock:", colors.white, bg)
    local bx = button(show, x + 14, y, en and "On" or "Off", { cmd = "cfgToggle", key = "stockEnabled" }, en, colors.black)
    write(show, bx + (big and 1 or 0), y, (big and "Check every: " or "Every:") .. iv .. "s", colors.white, bg)
    bx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = "stockInterval", delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "cfgStep", key = "stockInterval", delta = 1 }, false, colors.black)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local bv = cfg("stockBatch")
    write(show, x + 2, y, (big and "Most of one item per check: " or "Per check: ") .. bv, colors.white, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = "stockBatch", delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "cfgStep", key = "stockBatch", delta = 1 }, false, colors.black)
    y = y + 1
  end
  -- the list is longer than most screens: pages, with room kept for the last two lines
  local rows = math.max(1, maxY - 1 - y)
  local pages = math.max(1, math.ceil(#DOCTOR.stockList / rows))
  local page = math.min(show.stockPage or 1, pages)
  for i = (page - 1) * rows + 1, math.min(#DOCTOR.stockList, page * rows) do
    local entry = DOCTOR.stockList[i]
    if y > maxY - 2 then break end
    rowBg()
    local goal = cfg(entry.key) or 0
    local cur = rsStock[entry.id] or 0
    local info = st.items[entry.id]
    local rawTag = goal == 0 and "off" or (info and info.state) or (cur >= goal and "ok" or "wait")
    local tag = stateWord[rawTag] or rawTag
    local col = goal == 0 and colors.lightGray or cur >= goal and colors.lime or rawTag == "miss" and colors.orange or colors.yellow
    local nameW = math.max(10, inner - (big and 36 or 31))
    local txt = string.format("%-" .. nameW .. "s %4s/%-4s [%s]", entry.label:sub(1, nameW), fmtCompact(cur), goal == 0 and "Off" or fmtCompact(goal), tag)
    write(show, x + 2, y, txt:sub(1, inner - 9), col, bg)
    local bx = button(show, x + inner - 7, y, "-", { cmd = "cfgStep", key = entry.key, delta = -1 }, false, colors.black)
    button(show, bx, y, "+", { cmd = "cfgStep", key = entry.key, delta = 1 }, false, colors.black)
    y = y + 1
  end
  if y <= maxY - 1 then
    rowBg()
    local help = big and "Automatically crafts these items in RS2 when below target." or "Auto-crafts items via RS2 when below target."
    write(show, x + 2, y, help:sub(1, inner - 2), colors.lightGray, bg)
    y = y + 1
  end
  if y <= maxY then
    rowBg()
    local bx = button(show, x + 2, y, "Craft now", { cmd = "stockNow" }, false, colors.black)
    if pages > 1 then bx = button(show, bx, y, (big and "More " or "") .. page .. "/" .. pages, { cmd = "stockPage", page = page % pages + 1 }, false, colors.black) end
    bx = button(show, bx, y, big and "Overflow" or "Valve", { cmd = "docTab", tab = "valve" }, false, colors.black)
    bx = button(show, bx, y, big and "Storage" or "Items", { cmd = "docTab", tab = "inspect" }, false, colors.black)
    button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

-- Growth page: what to print next, which upgrades the storage can pay, and what stands. growth.lua keeps the list
UI.growth = { lib = nil, why = nil, last = -99 }
function UI.growth.start()
  UI.growth.lib, UI.growth.why, UI.growth.hello = nil, nil, nil
  if not cfg("growth") then return end
  local here = fs.getDir(shell and shell.getRunningProgram() or "")
  local path = fs.combine(here, "growth.lua")
  if not fs.exists(path) then UI.growth.why = "growth.lua is missing"; return end
  local ok, lib = pcall(function()
    local g = assert(loadfile(path, "t", _ENV))("library")
    assert(g.load(here))
    return g
  end)
  if not ok then UI.growth.why = tostring(lib); return end
  UI.growth.lib = lib
  pcall(lib.open)
end
function UI.growth.tick() -- marks what the program can see by itself
  local g = UI.growth.lib
  if not g or now() - UI.growth.last < 20 then return end
  UI.growth.last = now()
  if now() > (UI.growth.hello or -1) then UI.growth.hello = now() + 300; g.send(true) end -- ask the turtle for its list
  local f = { slots = {}, signs = {}, storage = rsOnline, power = power.cap, drives = diskSlots }
  for _, s in ipairs(list) do
    local mod = slotMod(s)
    if works(s) and mod then f.slots[s.id] = mod.name end
  end
  for _, s in pairs(signOwner) do f.signs[s.floor] = true end
  g.auto(f)
end
doctor.growthTick = UI.growth.tick -- the Doctor's loop comes round every few seconds
-- "ready", or what the storage lacks for it
function UI.growth.lack(e, room)
  local miss = UI.growth.lib.missing(e, rsStock)
  if #miss == 0 then return "ready", true end
  local parts = {}
  for _, q in ipairs(miss) do parts[#parts + 1] = fmtCompact(q[2]) .. " " .. UI.growth.lib.short(q[1]) end
  local text = "lacks " .. table.concat(parts, ", ")
  if #text > room then text = text:sub(1, math.max(1, room - 2)) .. ".." end
  return text, false
end

function UI.drawGrowth(show, x, y, wide, maxY)
  local inner, bg, r0, g = wide - 2, colors.gray, y, UI.growth.lib
  local big, tab = inner >= 64, show.grTab or "next"
  local function row(text, fg, back)
    if y > maxY then return false end
    write(show, x + 1, y, (" " .. (text or "") .. (" "):rep(inner)):sub(1, inner), fg or colors.white, back or bg)
    y = y + 1
    return true
  end
  if not g then
    row("Growth", colors.yellow, colors.purple)
    row(UI.growth.why or "Switched off in Settings", colors.orange)
    row("How to install it: docs/scripts.md", colors.lightGray)
    return y - r0
  end
  local sum = g.summary()
  row(big and "Growth" or "", colors.yellow, colors.purple)
  local bx = x + (big and 10 or 1)
  bx = button(show, bx, y - 1, "Next", { cmd = "grTab", tab = "next" }, tab == "next", colors.black)
  bx = button(show, bx, y - 1, "Upgrades", { cmd = "grTab", tab = "up" }, tab == "up", colors.black)
  bx = button(show, bx, y - 1, "All steps", { cmd = "grTab", tab = "all" }, tab == "all", colors.black)
  if rsOnline then
    row((big and "Prosperity Shards: %s in storage, %s to finish, %s for all upgrades" or "Shards: %s, need %s + %s"):format(thousands(rsStock["mysticalagriculture:prosperity_shard"] or 0), thousands(sum.shards), thousands(sum.upShards)), colors.magenta)
  end
  row(("%s   All steps %d of %d (%d%%)   Upgrades %d of %d"):format(sum.next and ("Part %s: %d of %d"):format(sum.part, sum.partDone, sum.partAll) or "Every part stands", sum.done, sum.all, math.floor(100 * sum.done / sum.all), sum.upDone, sum.upAll), colors.lime)

  if tab == "next" then
    local e = sum.next
    if not e then
      row("Nothing left to print. More: Upgrades", colors.white)
    else
      row(e.part .. "  " .. e.t .. "   " .. (e.f or ""), colors.yellow)
      if e.f then row("Position " .. g.place(e) .. "   Rotation " .. (e.r == 180 and "180" or "none"), colors.white) end
      if rsOnline then local text, ready = UI.growth.lack(e, inner - 4); row(ready and "The storage has or can craft everything for it" or text, ready and colors.lime or colors.orange) end
      for _, t in ipairs(e.hand or {}) do
        t = "- " .. g.fill(t)
        while t ~= "" and y < maxY do
          local cut = #t
          if #t > inner - 2 then cut = inner - 2; while cut > 20 and t:sub(cut, cut) ~= " " do cut = cut - 1 end end
          row(t:sub(1, cut), colors.lightGray)
          t = t:sub(cut + 1)
          if t ~= "" then t = "  " .. t end
        end
      end
      if e.set and y < maxY then row(#e.set .. " storage blocks to set: see growth on the turtle, or settings.md", colors.lightGray) end
    end
    if row("") then
      local b2 = x + 2
      if e then b2 = button(show, b2, y - 1, "Done", { cmd = "grMark", step = e, v = true }, true) end
      button(show, b2, y - 1, "Close", { cmd = "close" }, false, colors.black)
    end
    return y - r0
  end

  local rows = {}
  if tab == "up" then rows = g.upgrades() else for _, e in ipairs(g.steps) do rows[#rows + 1] = e end end
  local room = math.max(1, maxY - y)
  local pages = math.max(1, math.ceil(#rows / room))
  if tab == "all" and not show.grPage and sum.next then show.grPage = math.ceil(sum.next.i / room) end
  local page = math.max(1, math.min(show.grPage or 1, pages))
  if show.grPage then show.grPage = page end
  if #rows == 0 then row("No upgrades open. They show up when the build gets to them", colors.white) end
  for i = (page - 1) * room + 1, math.min(#rows, page * room) do
    local e = rows[i]
    local d = g.isDone(e)
    local text = ("%s %-3s %s"):format(d and "x" or e == sum.next and ">" or "-", e.part, e.t)
    local fg = d and colors.lightGray or e == sum.next and colors.yellow or colors.white
    if e.acc and not d and g.count(e) > 0 then text = text .. (" (%d of %d)"):format(g.count(e), e.acc) end
    if tab == "up" then
      local left = inner - #text - 12
      if left > 8 and rsOnline then
        local lack, ready = UI.growth.lack(e, left)
        text = text .. "  " .. lack
        fg = ready and colors.lime or colors.white
      end
    end
    if not row(text, fg) then break end
    local lbl = d and "Undo" or "Done"
    button(show, x + inner - 6, y - 1, lbl, { cmd = "grMark", step = e, v = not d }, false, colors.black)
  end
  if row("") then
    local b2 = button(show, x + 2, y - 1, "<", { cmd = "grPage", d = -1 }, false, colors.black)
    b2 = button(show, b2, y - 1, ">", { cmd = "grPage", d = 1 }, false, colors.black)
    b2 = button(show, b2, y - 1, "Close", { cmd = "close" }, false, colors.black)
    write(show, b2, y - 1, "Page " .. page .. " of " .. pages, colors.lightGray, bg)
  end
  return y - r0
end

function UI.drawDoctor(show, x, y, wide, maxY)
  local inner = wide - 2
  local big = inner >= 64
  local bg = colors.gray
  local r0 = y
  local tab = show.docTab or "inspect"
  local mode = cfg("docMode")
  local modeLbl = mode == "auto" and "Auto" or mode == "advise" and "Manual" or "Off"
  local function rowBg()
    write(show, x + 1, y, (" "):rep(inner), colors.white, bg)
  end
  if y <= maxY then
    local hdr = big and " Storage Doctor" or " Doctor"
    write(show, x + 1, y, (hdr .. (" "):rep(inner)):sub(1, inner), colors.yellow, colors.purple)
    local bx = big and (x + inner - 48) or math.max(x + 9, x + inner - 39)
    bx = button(show, bx, y, big and "Storage" or "Items", { cmd = "docTab", tab = "inspect" }, tab == "inspect", colors.black)
    bx = button(show, bx, y, big and "Overflow" or "Valve", { cmd = "docTab", tab = "valve" }, tab == "valve", colors.black)
    bx = button(show, bx, y, big and "Patterns" or "Tests", { cmd = "docTab", tab = "verify" }, tab == "verify", colors.black)
    bx = button(show, bx, y, big and "Auto-Stock" or "Stock", { cmd = "docTab", tab = "stock" }, tab == "stock", colors.black)
    button(show, bx, y, "Rules", { cmd = "docTab", tab = "cfg" }, tab == "cfg", colors.black)
    y = y + 1
  end

  if tab == "cfg" then return (y - r0) + UI.drawDoctorCfg(show, x, y, inner, maxY, bg, mode) end
  if tab == "valve" then return (y - r0) + UI.drawDoctorValve(show, x, y, inner, maxY, bg) end
  if tab == "verify" then return (y - r0) + UI.drawDoctorVerify(show, x, y, inner, maxY, bg) end
  if tab == "stock" then return (y - r0) + UI.drawDoctorStock(show, x, y, inner, maxY, bg) end

  -- Inspect tab: health summary + top storage items with Pause/Resume & Dump controls
  local rsCap = (rsMaxDisk or 0) + (rsMaxExt or 0)
  if y <= maxY then
    rowBg()
    if rsOnline and rsCap > 0 then
      local flStr = doctor.fluidCap > 0 and ((big and "   Fluids: " or " Fl:") .. doctor.fluidPct .. "%") or ""
      local txt = (big and (" Storage: " .. doctor.fillPct .. "% (" .. fmtCompact(rsUsedDisk) .. " / " .. fmtCompact(rsCap) .. ")   Free: ") or (" Storage:" .. doctor.fillPct .. "% (" .. fmtCompact(rsUsedDisk) .. "/" .. fmtCompact(rsCap) .. ") Free:")) .. fmtCompact(doctor.freeItems) .. flStr
      local col = doctor.crit and colors.red or doctor.active and colors.orange or colors.lime
      write(show, x + 1, y, txt:sub(1, inner), col, bg)
    else
      local vPct = store and math.floor(store * 100 + 0.5) or nil
      write(show, x + 2, y, (rsOnline and "RS2 capacity 0 (no drives?)" or ("RS Bridge offline" .. (vPct and ("  Vault:" .. vPct .. "%") or ""))), colors.orange, bg)
    end
    y = y + 1
  end

  if y <= maxY then
    rowBg()
    local uTag = ((doctor.uninitDisks or 0) > 0) and (" UNINIT:" .. doctor.uninitDisks) or ""
    local dStr = (big and "Disks: " or "Disk:") .. (diskCount or 0) .. "/" .. (diskSlots or 0) .. uTag
    if rsOnline then
      local pTxt = big and (" Power: " .. fmtCompact(rsEnergy) .. " FE/t   Buffer: " .. fmtCompact(doctor.feStored) .. "/" .. fmtCompact(doctor.feCap) .. (doctor.powerLow and " LOW!" or " OK") .. "   " .. dStr) or (" Power:" .. fmtCompact(rsEnergy) .. "/t  Buf:" .. fmtCompact(doctor.feStored) .. "/" .. fmtCompact(doctor.feCap) .. (doctor.powerLow and "!" or " OK") .. "  " .. dStr)
      local pCol = (doctor.powerLow or (doctor.uninitDisks or 0) > 0) and colors.red or colors.lightBlue
      write(show, x + 1, y, pTxt:sub(1, inner), pCol, bg)
    else
      write(show, x + 2, y, (dStr .. "   Paused: " .. doctor.paused):sub(1, inner - 1), colors.lightGray, bg)
    end
    y = y + 1
  end

  if y <= maxY then
    rowBg()
    local hdrTxt = (big and "Largest items (" or "Top items (") .. doctor.paused .. " paused):"
    local fTxt = show.docCtrlOnly and (big and "Machines only" or "Machines") or (big and "All items" or "All")
    write(show, x + 2, y, hdrTxt, colors.yellow, bg)
    button(show, x + inner - #fTxt - 2, y, fTxt, { cmd = "docFilter" }, show.docCtrlOnly, colors.black)
    y = y + 1
  end

  local canDmp = cfg("valveEnabled") and doctor.valve.barrel ~= nil
  local maxHogs = math.min(6, math.max(1, maxY - y - 1))
  local viewHogs = {}
  for _, h in ipairs(doctor.hogs) do
    if not show.docCtrlOnly or (h.slot and works(h.slot)) then
      viewHogs[#viewHogs + 1] = h
      if #viewHogs >= maxHogs then break end
    end
  end
  if #viewHogs == 0 then
    if y <= maxY then
      rowBg()
      write(show, x + 2, y, rsOnline and "No matching items in RS2." or "Connect RS Bridge to inspect items.", colors.lightGray, bg)
      y = y + 1
    end
  else
    for i = 1, #viewHogs do
      if y > maxY - 1 then break end
      local h = viewHogs[i]
      rowBg()
      local pctStr = string.format("%2d%%", math.floor(h.pct * 100 + 0.5))
      local cntStr = fmtCompact(h.count)
      local s = h.slot
      local hasBtn = s ~= nil and works(s)
      local nameW = math.max(8, inner - (big and 36 or (canDmp and 28 or 21)))
      local label = (h.name .. (" "):rep(nameW)):sub(1, nameW)
      local col = h.overShare and colors.orange or (s and s.docPaused) and colors.magenta or colors.white
      write(show, x + 2, y, label .. " " .. string.format("%5s %s", cntStr, pctStr), col, bg)
      if canDmp and not h.id:find("crystal") then
        button(show, x + inner - (big and 20 or 15), y, "Dump", { cmd = "valveDump", id = h.id, mode = "batch" }, false, colors.black)
      end
      if hasBtn then
        local paused = s.docPaused or (link(s) and link(s).off)
        local bTxt = paused and "Resume" or "Pause"
        button(show, x + inner - #bTxt - 2, y, bTxt, { cmd = "docToggleSlot", slot = s }, paused, colors.black)
      else
        local tag = h.genOnly and (big and "gen (4k cap)" or "4k cap") or (big and "no machine" or "other")
        write(show, x + inner - #tag - 1, y, tag, colors.lightGray, bg)
      end
      y = y + 1
    end
  end

  if y <= maxY then
    rowBg()
    local bx = button(show, x + 2, y, (big and "Mode: " or "Mode:") .. modeLbl, { cmd = "docCycleMode" }, mode == "auto", colors.black)
    bx = button(show, bx, y, "Pause top", { cmd = "docPauseHogs" }, false, colors.black)
    bx = button(show, bx, y, "Resume all", { cmd = "docReleaseAll" }, doctor.paused > 0, colors.black)
    if bx + 7 <= x + inner then
      button(show, bx, y, "Close", { cmd = "close" }, false, colors.black)
    end
    y = y + 1
  end
  return y - r0
end

function UI.drawInlinePicker(show, s, x, y, wide, maxY)
  local inner = wide - 2
  local l = link(s)
  local curMod = l and l.module
  local perPage = math.min(12, math.max(3, maxY - y - 2))
  local pages = math.max(1, math.ceil(#MODULE_NAMES / perPage))
  local r0 = y
  show.pickPage = math.max(1, math.min(pages, show.pickPage))
  write(show, x + 1, y, (" Pick " .. s.id .. " (" .. show.pickPage .. "/" .. pages .. ")" .. (" "):rep(inner)):sub(1, inner), colors.black, colors.orange)
  y = y + 1
  local from = (show.pickPage - 1) * perPage + 1
  for i = from, math.min(#MODULE_NAMES, from + perPage - 1) do
    if y > maxY - 1 then break end
    local name = MODULE_NAMES[i]
    local cur = (name == curMod)
    write(show, x + 1, y, ((cur and "\16 " or "  ") .. name .. (" "):rep(inner)):sub(1, inner), cur and colors.black or colors.white, cur and colors.lime or colors.gray)
    show.zones[#show.zones + 1] = { x = x + 1, y = y, w = inner, what = { cmd = "setMod", slot = s, name = name } }
    y = y + 1
  end
  if y <= maxY then
    write(show, x + 1, y, (" "):rep(inner), colors.white, colors.gray)
    local bx = button(show, x + 2, y, "<", { cmd = "pickPrev" }, false, colors.black)
    bx = button(show, bx, y, ">", { cmd = "pickNext", pages = pages }, false, colors.black)
    bx = button(show, bx, y, "Auto", { cmd = "setAuto", slot = s }, false, colors.black)
    bx = button(show, bx, y, "Free", { cmd = "setFree", slot = s }, false, colors.black)
    button(show, bx, y, "Back", { cmd = "pickBack" }, false, colors.black)
    y = y + 1
  end
  return y - r0
end

-- Non-clickable factory overview rendered in the upper out-of-reach rows (1..maxY)
function UI.drawStaticTop(show, maxY, byFloor, freeCount)
  local w = show.w
  local barTxt, part, bar = " No Stressometer: power guard is off", 0, colors.gray
  if power.meter then
    local pct = power.cap > 0 and math.floor(power.load / power.cap * 100 + 0.5) or 100
    local tooMuch = overloaded()
    barTxt = " Power: " .. thousands(power.load) .. " / " .. thousands(power.cap) .. " SU (" .. pct .. "%)" .. (tooMuch and " OVERLOADED" or "")
    part = power.cap > 0 and math.min(1, power.load / power.cap) or 1
    bar = tooMuch and colors.red or part > 0.95 and colors.orange or colors.green
  end
  local titleTag = "BUOK FACTORY "
  if w >= #barTxt + #titleTag + 2 then
    barTxt = barTxt .. (" "):rep(w - #barTxt - #titleTag) .. titleTag
  else
    barTxt = (barTxt .. (" "):rep(w)):sub(1, w)
  end
  local cut = math.floor(part * w + 0.5)
  write(show, 1, 1, barTxt:sub(1, cut), colors.white, bar)
  write(show, cut + 1, 1, barTxt:sub(cut + 1), colors.white, colors.gray)

  if maxY >= 2 then
    local vTxt, vPart, vBar
    local dStr = (diskSlots and diskSlots > 0) and ("Disks: " .. (diskCount or 0) .. "/" .. diskSlots) or ("Disks: " .. (diskCount or 0))
    local fullLim = cfg("full")
    local rsCap = (rsMaxDisk or 0) + (rsMaxExt or 0)
    if rsOnline and rsCap > 0 then
      local rsPct = math.floor(math.min(1, (rsUsedDisk or 0) / rsCap) * 100 + 0.5)
      local vPct = store and math.floor(store * 100 + 0.5) or nil
      local badge = fullLim >= 2 and " Guard OFF" or stuck and " STUCK" or tight and " DISK" or ""
      local feStr = (rsEnergy and rsEnergy > 0) and ("  " .. fmtCompact(rsEnergy) .. " FE/t" .. (doctor.powerLow and " LOW!" or "")) or ""
      vTxt = " RS2: " .. rsPct .. "% (" .. fmtCompact(rsUsedDisk) .. "/" .. fmtCompact(rsCap) .. ")" .. (vPct and ("  Vault: " .. vPct .. "%") or "") .. feStr
      local rSide = dStr .. badge .. " "
      if w >= #vTxt + #rSide + 1 then
        vTxt = vTxt .. (" "):rep(w - #vTxt - #rSide) .. rSide
      else
        vTxt = (vTxt .. "  " .. rSide .. (" "):rep(w)):sub(1, w)
      end
      vPart = (tight or stuck) and (store or 1) or math.min(1, math.max(0, (rsUsedDisk or 0) / rsCap))
      vBar = (stuck or doctor.powerLow) and colors.red or (tight or doctor.active or (store and store >= fullLim)) and colors.orange or colors.cyan
    elseif store then
      local pct = math.floor(store * 100 + 0.5)
      local badge = fullLim >= 2 and " Guard OFF" or stuck and " STUCK" or tight and " DISK" or ""
      vTxt = " Vault: " .. pct .. "% (" .. thousands(vaultUsed or 0) .. "/" .. thousands(vaultSize or 0) .. ")  " .. thousands(vaultItems or 0) .. " items"
      local rSide = dStr .. badge .. " "
      if w >= #vTxt + #rSide + 1 then
        vTxt = vTxt .. (" "):rep(w - #vTxt - #rSide) .. rSide
      else
        vTxt = (vTxt .. "  " .. rSide .. (" "):rep(w)):sub(1, w)
      end
      vPart = math.min(1, math.max(0, store))
      vBar = stuck and colors.red or (tight or store >= fullLim) and colors.orange or colors.cyan
    else
      vTxt = " Vault: not connected"
      local rSide = dStr .. (fullLim >= 2 and " Guard OFF " or " ")
      vTxt = w >= #vTxt + #rSide + 1 and (vTxt .. (" "):rep(w - #vTxt - #rSide) .. rSide) or (vTxt .. (" "):rep(w)):sub(1, w)
      vPart, vBar = 0, colors.gray
    end
    local vCut = math.floor(vPart * w + 0.5)
    write(show, 1, 2, vTxt:sub(1, vCut), colors.white, vBar)
    write(show, vCut + 1, 2, vTxt:sub(vCut + 1), colors.white, colors.gray)
  end

  local states = { "run", "short", "sleep", "power", "hand", "store", "doc", "full", "cap", "still", "lost" }
  local cnt, flStats = {}, { {}, {}, {}, {} }
  for _, st in ipairs(states) do cnt[st] = 0 end
  for f = 1, 4 do for _, st in ipairs(states) do flStats[f][st] = 0 end end
  local linkedN, autoN, manN, unassignedN, conflictN = 0, 0, 0, 0, 0
  local freeTotal = (freeCount[1] or 0) + (freeCount[2] or 0) + (freeCount[3] or 0) + (freeCount[4] or 0)
  local alerts, buckets, prods = {}, { conflict = {}, lost = {}, still = {}, power = {}, short = {}, full = {} }, {}

  for _, s in ipairs(list) do
    local mod, l = slotMod(s), link(s)
    if seen(s) or mod then
      linkedN = linkedN + 1
      local st = state(s)
      if cnt[st] ~= nil then cnt[st] = cnt[st] + 1 end
      if flStats[s.floor] and flStats[s.floor][st] ~= nil then flStats[s.floor][st] = flStats[s.floor][st] + 1 end
      if s.fixed or (l and (l.source == "auto" or l.source == "plan")) then
        autoN = autoN + 1
      elseif l and l.source == "manual" and mod then
        manN = manN + 1
      elseif not mod then
        unassignedN = unassignedN + 1
      end
      if s.conflict then
        conflictN = conflictN + 1
        buckets.conflict[#buckets.conflict + 1] = { sym = "!", col = colors.orange, name = slotTitle(s) }
      elseif buckets[st] then
        buckets[st][#buckets[st] + 1] = { sym = mark[st], col = colour[st], name = slotTitle(s) }
      end
      if s.rate and s.rate > 0 then
        local n = rate(s)
        if n then prods[#prods + 1] = { id = s.id, name = slotTitle(s), n = n, rate = s.rate } end
      end
    end
  end
  for _, key in ipairs({ "conflict", "lost", "still", "power", "short", "full" }) do
    for _, item in ipairs(buckets[key]) do alerts[#alerts + 1] = item end
  end
  table.sort(prods, function(a, b)
    if a.rate ~= b.rate then return a.rate > b.rate end
    return a.id < b.id
  end)

  local y = 3
  if maxY >= 15 then y = y + 1 end

  if y + 6 <= maxY then
    local mid = math.floor(w / 2) + 1
    local c1, c2, rx = 2, 2 + math.floor((mid - 3) / 2), mid + 1
    write(show, c1, y, "STATUS", colors.lightBlue)
    write(show, c1 + 8, y, linkedN .. " linked, " .. freeTotal .. " free", colors.lightGray)
    write(show, rx, y, "FLOORS", colors.lightBlue)

    local function drawStat(ix, iy, sym, col, label, val)
      local fg = val > 0 and col or colors.gray
      local lblFg = val > 0 and colors.lightGray or colors.gray
      write(show, ix, iy, sym, fg)
      write(show, ix + #sym + 1, iy, string.format("%-" .. (12 - #sym) .. "s%3d", label, val), lblFg)
    end
    drawStat(c1, y + 1, mark.run, colour.run, "Running:", cnt.run)
    drawStat(c1, y + 2, mark.store, colour.store, "Storage:", cnt.store + cnt.doc)
    drawStat(c1, y + 3, mark.sleep, colour.sleep, "Asleep:", cnt.sleep)
    drawStat(c1, y + 4, mark.hand, colour.hand, "Hand off:", cnt.hand)

    drawStat(c2, y + 1, mark.short, colour.short, "No ingred:", cnt.short)
    drawStat(c2, y + 2, mark.full, colour.full, "Chest full:", cnt.full)
    drawStat(c2, y + 3, mark.power, colour.power, "No power:", cnt.power)
    drawStat(c2, y + 4, "?/#", colors.magenta, "Bad:", cnt.still + cnt.lost)

    local chipOrder = { "store", "doc", "full", "cap", "short", "power", "hand", "still", "lost", "sleep" }
    for f = 1, 4 do
      local ry = y + f
      local totalF = #byFloor[f] + (freeCount[f] or 0)
      write(show, rx, ry, "Floor " .. f, colors.white)
      write(show, rx + 7, ry, string.format(" %2d/%-2d", #byFloor[f], totalF), colors.lightGray)
      local cx = rx + 14
      local runN = flStats[f].run
      local runChip = mark.run .. runN
      write(show, cx, ry, runChip, runN > 0 and colour.run or colors.gray)
      cx = cx + #runChip + 1
      for _, st in ipairs(chipOrder) do
        local v = flStats[f][st]
        if v > 0 then
          local chip = mark[st] .. v
          if cx + #chip <= w then
            write(show, cx, ry, chip, colour[st])
            cx = cx + #chip + 1
          end
        end
      end
    end

    local gy = y + 5
    local lx = c1
    local modeTxt = "Auto:" .. autoN .. "  Man:" .. manN
    write(show, lx, gy, modeTxt:sub(1, mid - lx - 1), colors.lightGray)
    lx = lx + #modeTxt
    if rsOnline and lx + 7 < mid then
      write(show, lx, gy, "  RS2:ON", colors.lime)
      lx = lx + 8
    end
    if unassignedN > 0 and lx + 9 < mid then
      local uTxt = " Unasgn:" .. unassignedN
      write(show, lx, gy, uTxt:sub(1, mid - lx - 1), colors.orange)
      lx = lx + #uTxt
    end
    if conflictN > 0 and lx + 4 < mid then
      write(show, lx, gy, (" !:" .. conflictN):sub(1, mid - lx - 1), colors.orange)
    end

    local gx = rx
    local function gPiece(txt, col)
      if gx <= w then
        write(show, gx, gy, txt, col)
        gx = gx + #txt
      end
    end
    gPiece("G:", colors.lightGray)
    gPiece("Pwr ", colors.lightGray)
    gPiece(saved.guard and "ON " or "OFF ", saved.guard and colors.lime or colors.gray)
    gPiece("Slp ", colors.lightGray)
    gPiece(saved.sleep and "ON " or "OFF ", saved.sleep and colors.lime or colors.gray)
    gPiece("St ", colors.lightGray)
    if saved.stopped then
      gPiece("STOPPED", colors.red)
    elseif cfg("full") >= 2 then
      gPiece("OFF", colors.gray)
    elseif stuck then
      gPiece("STUCK", colors.red)
    elseif tight then
      gPiece("DISK", colors.cyan)
    else
      gPiece("OK", colors.lime)
    end
    local dMode = cfg("docMode")
    gPiece(" Doc ", colors.lightGray)
    if doctor.powerLow then
      gPiece("PWR!", colors.red)
    elseif dMode == "off" then
      gPiece("OFF", colors.gray)
    elseif doctor.paused > 0 then
      gPiece("H" .. doctor.paused, colors.magenta)
    else
      gPiece(dMode == "auto" and "OK" or "MAN", dMode == "auto" and colors.lime or colors.yellow)
    end
    if doctor.valve.incinActive then
      gPiece(" LAVA!", colors.red)
    elseif doctor.verify.running then
      gPiece(" TEST", colors.yellow)
    end
    y = y + 6
  end

  if maxY >= 14 and y + 5 <= maxY then y = y + 1 end

  if y < maxY then
    write(show, 2, y, "Watch: ", colors.lightBlue)
    if saved.stopped then
      write(show, 9, y, "ALL STOPPED (except Keep list)", colors.red)
    elseif #alerts == 0 then
      write(show, 9, y, "All clear", colors.lime)
    else
      local cx, shown = 9, 0
      for i, al in ipairs(alerts) do
        local prefix = (i > 1) and ", " or ""
        local needMore = (i < #alerts) and 10 or 0
        if cx + #prefix + 1 + #al.name + needMore <= w then
          if prefix ~= "" then write(show, cx, y, prefix, colors.gray); cx = cx + #prefix end
          write(show, cx, y, al.sym, al.col)
          write(show, cx + 1, y, al.name, colors.white)
          cx = cx + 1 + #al.name
          shown = i
        else
          break
        end
      end
      local rem = #alerts - shown
      if rem > 0 then
        local moreTxt = (shown > 0 and " " or "") .. "(+" .. rem .. " more)"
        write(show, cx, y, moreTxt, colors.lightGray)
      end
    end
    y = y + 1
  end

  if y < maxY then
    write(show, 2, y, "Output: ", colors.lightBlue)
    if #prods == 0 then
      write(show, 10, y, "none producing", colors.lightGray)
      if stuck then
        write(show, 24, y, " (storage stuck)", colors.red)
      elseif saved.stopped then
        write(show, 24, y, " (stopped)", colors.red)
      end
    else
      local cx, shown = 10, 0
      for i, pr in ipairs(prods) do
        local prefix = (i > 1) and ", " or ""
        local rateTxt = " " .. pr.n .. "/m"
        local needMore = (i < #prods) and 10 or 0
        if cx + #prefix + #pr.name + #rateTxt + needMore <= w then
          if prefix ~= "" then write(show, cx, y, prefix, colors.gray); cx = cx + #prefix end
          write(show, cx, y, pr.name, colors.white)
          write(show, cx + #pr.name, y, rateTxt, colors.lime)
          cx = cx + #pr.name + #rateTxt
          shown = i
        else
          break
        end
      end
      local rem = #prods - shown
      if rem > 0 and cx + 9 <= w then
        write(show, cx, y, (shown > 0 and " " or "") .. "(+" .. rem .. " more)", colors.lightGray)
      end
    end
    y = y + 1
  end

  if y + 2 <= maxY then
    local l1 = {
      { mark.run, colour.run, " running" }, { mark.short, colour.short, " no ingredients" },
      { mark.sleep, colour.sleep, " asleep" }, { mark.power, colour.power, " no power" }, { mark.hand, colour.hand, " off" },
    }
    local l2 = {
      { mark.store, colour.store, " storage" }, { mark.doc, colour.doc, " doctor" }, { mark.full, colour.full, " chest full" },
      { mark.cap, colour.cap, " at cap" }, { mark.still, colour.still, " stuck" },
      { mark.lost, colour.lost, " lost" }, { "!", colors.orange, " mismatch" },
    }
    for rowOff, rowItems in ipairs({ l1, l2 }) do
      local lx = 2
      for _, it in ipairs(rowItems) do
        if lx + #it[1] + #it[3] <= w then
          write(show, lx, y + rowOff - 1, it[1], it[2])
          write(show, lx + #it[1], y + rowOff - 1, it[3], colors.lightGray)
          lx = lx + #it[1] + #it[3] + 3
        end
      end
    end
    y = y + 2
  elseif y < maxY then
    local lx = 2
    for _, pair in ipairs(means) do
      if lx + #pair[2] + 3 <= w then
        write(show, lx, y, mark[pair[1]], colour[pair[1]])
        write(show, lx + 2, y, pair[2], colors.lightGray)
        lx = lx + #pair[2] + 4
      end
    end
    y = y + 1
  end

  if maxY >= 3 then
    local msg = cfg("dropdown") and " Click a slot below for details & controls " or " Click a slot below to toggle on / off "
    if w < #msg + 4 then msg = " Click below " end
    local padL = math.max(1, math.floor((w - #msg) / 2))
    local padR = math.max(1, w - padL - #msg)
    write(show, 1, maxY, ("-"):rep(padL), colors.gray)
    write(show, padL + 1, maxY, msg, colors.lightBlue)
    write(show, padL + #msg + 1, maxY, ("-"):rep(padR), colors.gray)
  end
end

local function drawMain(show, isTerm)
  local w, h = show.w, show.h
  local dropOn = cfg("dropdown")
  if (show.open or show.tune) and not dropOn then show.open, show.pick, show.tune = nil, nil, nil end

  -- Narrow screens (e.g. 51x19 terminal) show a clean full-width overlay when a panel is open
  if w < 60 and (show.settings or show.doctor or show.growth or show.open or show.pick or show.tune) then
    drawPower(show)
    if show.settings then
      UI.drawSettings(show, 0, 2, w, h - 1)
    elseif show.doctor then
      UI.drawDoctor(show, 0, 2, w, h - 1)
    elseif show.growth then
      UI.drawGrowth(show, 0, 2, w, h - 1)
    else
      local target = show.pick or show.tune or show.open
      if show.pick then
        UI.drawInlinePicker(show, target, 0, 2, w, h - 1)
      elseif show.tune then
        UI.drawSlotControls(show, target, 0, 2, w, h - 1)
      else
        UI.drawDropPanel(show, target, 0, 2, w, h - 1)
      end
    end
    button(show, 1, h, "Back", { cmd = "close" })
    if isTerm then button(show, 9, h, "Menu", "menu") end
    return
  end

  local byFloor, freeCount, columns = { {}, {}, {}, {} }, { 0, 0, 0, 0 }, { 1, 2, 3, 4 }
  for _, s in ipairs(list) do
    local mod = slotMod(s)
    if seen(s) or mod or show.open == s or show.pick == s or show.tune == s then
      table.insert(byFloor[s.floor], s)
    elseif not partnerOf(s) then
      freeCount[s.floor] = freeCount[s.floor] + 1
    end
  end
  local most = 1
  for _, f in ipairs(columns) do most = math.max(most, #byFloor[f]) end
  local fit = math.max(1, math.min(#columns, math.floor(w / 20)))
  local pages = math.ceil(#columns / fit)
  show.page = math.max(1, math.min(pages, show.page))
  local wide = math.floor(w / fit)
  local openExtra = (dropOn and wide >= 30 and (show.open or show.pick or show.tune)) and 10 or 0
  local step = h >= (most + 4) * 2 + openExtra and 2 or 1
  local extraReserve = (dropOn and wide >= 30 and h >= most * 2 + 25) and 10 or 0
  local needClick = 1 + most * step + extraReserve + 2
  local spare = h - needClick
  local useTopInfo = cfg("topInfo") and w >= 60 and spare >= 8
  local top, hasLegend
  if useTopInfo then
    top = spare + 1
    UI.drawStaticTop(show, top - 1, byFloor, freeCount)
    hasLegend = false
  else
    drawPower(show)
    top = 2
    hasLegend = (step == 2 or most + 5 <= h)
  end
  local rowLimit = useTopInfo and (h - 1) or (h - (hasLegend and 1 or 0))
  local openX, openY

  for c = 1, fit do
    local f = columns[(show.page - 1) * fit + c]
    if f then
      local x = (c - 1) * wide + 1
      local hdr = "Floor " .. f .. (freeCount[f] > 0 and wide >= 26 and (" (" .. freeCount[f] .. " free)") or "")
      write(show, x + 1, top, hdr, colors.lightBlue)
      local y = top + 1
      for _, s in ipairs(byFloor[f]) do
        if y >= rowLimit then break end
        local st = state(s)
        local n, unit = rate(s)
        local title = slotTitle(s)
        local isOpen = (show.open == s or show.pick == s or show.tune == s)
        local bgRow = isOpen and colors.blue or colors.black
        local fgRow = isOpen and colors.white or (st == "run" and colors.white or st == "sleep" and colors.lightGray or colour[st])
        local sym = s.conflict and "!" or mark[st]
        local symCol = s.conflict and colors.orange or colour[st]
        local room = wide - 3
        if n and step == 2 then
          local rLine = ("   " .. n .. unit .. " per min"):sub(1, wide - 1)
          write(show, x + 1, y + 1, rLine, s.rate > 0 and colors.lime or colors.gray, colors.black)
          show.zones[#show.zones + 1] = { x = x, y = y + 1, w = wide - 1, what = { cmd = "slot", slot = s } }
        elseif n and (wide >= 24 or (wide >= 19 and s.rate and s.rate > 0)) then
          local rTag = n .. "/m"
          room = room - #rTag - 1
          write(show, x + wide - #rTag - 1, y, rTag, s.rate > 0 and colors.lime or colors.gray, bgRow)
        end
        if wide >= 32 and (step == 2 or not n) then
          local sb = "[" .. srcBadge(s) .. "]"
          room = room - #sb - 1
          write(show, x + wide - #sb - 1, y, sb, colors.lightGray, bgRow)
        end
        write(show, x + 1, y, sym, symCol, bgRow)
        write(show, x + 3, y, (title .. (" "):rep(math.max(0, room))):sub(1, math.max(1, room)), fgRow, bgRow)
        show.zones[#show.zones + 1] = { x = x, y = y, w = wide - 1, what = { cmd = "slot", slot = s } }
        y = y + step
        if dropOn and wide >= 30 and show.pick == s then
          y = y + UI.drawInlinePicker(show, s, x, y, wide, h - (hasLegend and 2 or 1))
        elseif dropOn and wide >= 30 and show.tune == s then
          y = y + UI.drawSlotControls(show, s, x, y, wide, h - (hasLegend and 2 or 1))
        elseif dropOn and wide >= 30 and show.open == s then
          y = y + UI.drawDropPanel(show, s, x, y, wide, h - (hasLegend and 2 or 1))
        elseif dropOn and isOpen then
          openX, openY = x, y
        end
      end
    end
  end

  if show.settings and w >= 60 then
    local panelW = 44
    local px = 1
    local minPy = top + 1
    local py = math.max(minPy, h - 1 - UI.settingsRows) -- as low as it can go with every row on the screen
    local panelIdx = #show.zones + 1
    local used = UI.drawSettings(show, px, py, panelW, h - 2)
    table.insert(show.zones, panelIdx, { x = px + 1, y = py, w = panelW - 2, h = used, what = "nop" })
  elseif show.doctor and w >= 60 then
    local panelW = math.min(w - 2, 80)
    local px = 1
    local minPy = top + 1
    local py = math.max(minPy, h - 16)
    local panelIdx = #show.zones + 1
    local used = UI.drawDoctor(show, px, py, panelW, h - 2)
    table.insert(show.zones, panelIdx, { x = px + 1, y = py, w = panelW - 2, h = used, what = "nop" })
  elseif show.growth and w >= 60 then
    local panelW = math.min(w - 2, 80)
    local py = math.max(top + 1, h - 18)
    local panelIdx = #show.zones + 1
    local used = UI.drawGrowth(show, 1, py, panelW, h - 2)
    table.insert(show.zones, panelIdx, { x = 2, y = py, w = panelW - 2, h = used, what = "nop" })
  elseif dropOn and wide < 30 and w >= 60 and openX and (show.open or show.pick or show.tune) then
    local target = show.pick or show.tune or show.open
    local panelW = 42
    local px = math.max(1, math.min(openX, w - panelW + 1))
    local minPy = top + 1
    local maxPy = show.pick and math.max(minPy, h - 15) or show.tune and math.max(minPy, h - 13) or math.max(minPy, h - 12)
    local py = math.max(minPy, math.min(openY, maxPy))
    local panelIdx = #show.zones + 1
    local used
    if show.pick then
      used = UI.drawInlinePicker(show, target, px, py, panelW, h - 2)
    elseif show.tune then
      used = UI.drawSlotControls(show, target, px, py, panelW, h - 2)
    else
      used = UI.drawDropPanel(show, target, px, py, panelW, h - 2)
    end
    table.insert(show.zones, panelIdx, { x = px + 1, y = py, w = panelW - 2, h = used, what = "nop" })
  end

  if pages > 1 then
    local bx = button(show, w - 9, top, "<", "back")
    button(show, bx, top, ">", "next")
  end
  if hasLegend then
    local lx = 2
    for _, pair in ipairs(means) do
      if lx + #pair[2] + 3 <= w then
        write(show, lx, h - 1, mark[pair[1]], colour[pair[1]])
        write(show, lx + 2, h - 1, pair[2], colors.lightGray)
        lx = lx + #pair[2] + 4
      end
    end
  end
  local bx = button(show, 1, h, saved.stopped and "Start all" or "Stop all", "stop", saved.stopped)
  bx = button(show, bx, h, "Guard " .. (saved.guard and "on" or "off"), "guard", saved.guard)
  bx = button(show, bx, h, "Sleep " .. (saved.sleep and "on" or "off"), "sleep", saved.sleep)
  local docLbl = (w >= 58 and "Doctor" or "Doc") .. (doctor.powerLow and "!" or (doctor.paused > 0 and ("(" .. doctor.paused .. ")") or ""))
  bx = button(show, bx, h, docLbl, { cmd = "doctorToggle" }, show.doctor or doctor.powerLow or doctor.paused > 0)
  bx = button(show, bx, h, w >= 54 and "Settings" or "Cfg", { cmd = "settingsToggle" }, show.settings)
  if cfg("growth") and w - bx >= (isTerm and 14 or 7) then bx = button(show, bx, h, "Growth", { cmd = "growthToggle" }, show.growth) end
  if isTerm then button(show, bx, h, "Menu", "menu") end
end

-- ---- per-slot & wayfinding signs

local function signContentKey(name, show)
  if not cfg("signs") then return "SIGNS_OFF" end
  local wf = saved.wayfind[name]
  if wf then
    local parts = { "WF", tostring(wf) }
    for _, s in ipairs(list) do
      if s.floor == wf and seen(s) then
        parts[#parts + 1] = s.id .. ":" .. state(s)
      end
    end
    return table.concat(parts, "|")
  end
  local s = signOwner[name]
  if not s then
    local free = UI.signSlot and UI.signSlot()
    return "UNLINKED|" .. show.w .. "x" .. show.h .. (free and free.id or "")
  end
  if show.fresh or show.mode == "slot" then return "SLOT|" .. s.id .. (show.rowPage or 1) end
  local l, mod = link(s), slotMod(s)
  local st = state(s)
  local n, unit = rate(s)
  local curT = tierInfo(s)
  return table.concat({
    show.mode, tostring(show.pickPage), s.id,
    mod and mod.name or "?", l and l.source or "?",
    st, tostring(s.on), tostring(l and l.off),
    tostring(n), tostring(unit), tostring(su(s)), tostring(l and l.suManual),
    tostring(slotPriority(s)), tostring(slotStoreRule(s)), tostring(slotKeep(s)),
    tostring(slotIdle(s)), tostring(slotFullStop(s)), tostring(side(s)),
    tostring(slotKeepMin(s)), tostring(slotCapMax(s)), tostring(rsOnline), tostring(show.rowPage),
    rsOnline and mod and mod.makes and tostring(rsStock[mod.makes] or 0) or "",
    tostring(s.conflict or ""), tostring(curT and curT.name or ""),
  }, "|")
end

local function drawWayfindSign(show, floorNum)
  local w, h = show.w, show.h
  local total, runningN, bad = 0, 0, {}
  for _, s in ipairs(list) do
    if s.floor == floorNum and seen(s) then
      total = total + 1
      local st = state(s)
      if st == "run" then
        runningN = runningN + 1
      elseif st ~= "sleep" and st ~= "none" then
        bad[#bad + 1] = { s = s, st = st }
      end
    end
  end
  fillLine(show, 1, colors.blue)
  write(show, 1, 1, (" Floor " .. floorNum .. "  " .. runningN .. "/" .. total .. " run"):sub(1, w), colors.white, colors.blue)
  if #bad == 0 then
    write(show, 2, 3, "All clear on Floor " .. floorNum, colors.lime)
  else
    for i = 1, math.min(#bad, h - 2) do
      local item = bad[i]
      write(show, 1, 1 + i, (" " .. mark[item.st] .. " " .. slotTitle(item.s)):sub(1, w - 12), colour[item.st])
      write(show, math.max(2, w - 10), 1 + i, (stateLabel[item.st] or item.st):sub(1, 10), colors.lightGray)
    end
  end
end

-- the pages of a small sign: a list with a few lines at a time, and one line of buttons below
function UI.signRows(name, show, s)
  local l, mod, st, rows = link(s), slotMod(s), state(s), {}
  local function row(text, tint, ...) rows[#rows + 1] = { text, tint or colors.white, ... } end
  local function step(text, tint, cmd, a, b) row(text, tint, { a or "-", { cmd = cmd, slot = s, delta = -1 } }, { b or "+", { cmd = cmd, slot = s, delta = 1 } }) end
  if show.mode == "pick" then
    row("Find it yourself", colors.lime, { cmd = "setAuto", slot = s, sign = true })
    row("Nothing here", colors.orange, { cmd = "setFree", slot = s, sign = true })
    for _, mname in ipairs(MODULE_NAMES) do
      local cur = l and l.module == mname
      row((cur and "\16" or "") .. mname, cur and colors.lime or colors.white, { cmd = "setMod", slot = s, name = mname, sign = true })
    end
  elseif show.mode == "tune" then
    step("Prio " .. OPT.prioLbl[slotPriority(s)], nil, "prio", "<", ">")
    step("Vault " .. OPT.storeLbl[slotStoreRule(s)], nil, "storeRule", "<", ">")
    step("Sleep " .. fmtIdle(slotIdle(s)), nil, "idle")
    if mod and mod.item then step("Keep " .. fmtLimit(slotKeepMin(s)), nil, "keepMin") end
    if mod and mod.makes then step("Cap " .. fmtLimit(slotCapMax(s)), nil, "capMax") end
    if works(s) then step("Side " .. side(s), nil, "relaySide", "<", ">") end
    row("Stop all " .. (slotKeep(s) and "no" or "yes"), nil, { "Set", { cmd = "keep", slot = s } })
    row("Full: " .. (slotFullStop(s) and "stop" or "run"), nil, { "Set", { cmd = "fullStop", slot = s } })
    row(thousands(su(s)) .. " SU" .. (l and l.suManual and "*" or ""), nil, { "-", { cmd = "su", slot = s, delta = -64 } }, { "+", { cmd = "su", slot = s, delta = 64 } })
    row("Measure SU again", colors.lightBlue, { cmd = "suAuto", slot = s })
    row("Reset settings", colors.orange, { cmd = "resetSlot", slot = s })
  else
    if s.conflict then
      row(s.conflict .. "?", colors.orange)
      row("Wrong module?", colors.orange, { "Yes", { cmd = "useConflict", slot = s } }, { "No", { cmd = "keepConflict", slot = s } })
    end
    if works(s) then row(stateLabel[st] or st, colour[st], { (l and l.off) and "Start" or "Stop", { cmd = "toggle", slot = s } }) else row(stateLabel[st] or st, colour[st]) end
    if st == "sleep" or st == "short" then row("Wake it up", colors.lightBlue, { cmd = "wake", slot = s }) end
    if mod then
      local n, unit = rate(s)
      row("Makes " .. (n and (n .. unit .. "/min") or "?"))
      if rsOnline and mod.makes then row("Stock " .. fmtCompact(rsStock[mod.makes] or 0), colors.cyan) end
      if rsOnline and mod.item then row("Needs " .. shortId(mod.item), colors.lightGray); row(" of it: " .. fmtCompact(rsStock[mod.item] or 0), colors.lightGray) end
      row(thousands(su(s)) .. " SU", colors.lightBlue)
      local tier = tierInfo(s)
      if tier then step(tier.name, nil, "tier") end
    end
    row("Settings...", colors.yellow, { cmd = "signMode", mode = "tune" })
    if not s.fixed then row("What is here?...", colors.yellow, { cmd = "signMode", mode = "pick" }) end
    row("Which slot?...", colors.yellow, { cmd = "signMode", mode = "slot" })
  end
  return rows
end

function UI.smallSign(name, show, s)
  local w, h = show.w, show.h
  if show.fresh or show.mode == "slot" then
    write(show, 1, 1, "This sign is for", colors.lightGray)
    write(show, 1, 2, "Floor " .. s.floor .. " Row " .. s.row, colors.yellow)
    write(show, 1, 3, "Slot " .. s.col, colors.yellow)
    local bx = button(show, 1, h, "<", { cmd = "signMove", name = name, slot = s, delta = -1 })
    bx = button(show, bx, h, ">", { cmd = "signMove", name = name, slot = s, delta = 1 })
    button(show, bx, h, "OK", { cmd = "signMode", mode = "card" }, true)
    return
  end
  local rows, per = UI.signRows(name, show, s), h - 1
  local pages = math.max(1, math.ceil(#rows / per))
  show.rowPage = ((show.rowPage or 1) - 1) % pages + 1
  for i = 1, per do
    local r = rows[(show.rowPage - 1) * per + i]
    if not r then break end
    write(show, 1, i, r[1], r[2])
    if r[3] and r[3].cmd then
      show.zones[#show.zones + 1] = { x = 1, y = i, w = w, what = r[3] }
    elseif r[3] then
      local x = w + 2
      for k = 3, #r do x = x - #r[k][1] - 3 end
      write(show, x - 1, i, (" "):rep(w))
      for k = 3, #r do x = button(show, x, i, r[k][1], r[k][2]) end
    end
  end
  local bx = button(show, 1, h, "Back", { cmd = "signMode", mode = (show.mode == "tune" or show.mode == "pick") and slotMod(s) and "detail" or "card" }, true)
  if pages > 1 then
    bx = button(show, bx, h, "<", { cmd = "signPage", delta = -1 })
    button(show, bx, h, ">", { cmd = "signPage", delta = 1 })
    local t = show.rowPage .. "/" .. pages
    write(show, w - #t + 1, h, t, colors.lightGray)
  end
end

local function drawSign(name, show)
  local w, h = show.w, show.h
  if not cfg("signs") then
    fillLine(show, 1, colors.gray)
    write(show, 1, 1, " Signs off", colors.lightGray, colors.gray)
    return
  end
  local wf = saved.wayfind[name]
  if wf then drawWayfindSign(show, wf); return end
  local s = signOwner[name]
  if not s then
    fillLine(show, 1, colors.gray)
    write(show, 1, 1, " Unlinked sign", colors.yellow, colors.gray)
    write(show, 1, 2, "Whose is this?", colors.lightGray)
    local free = UI.signSlot and UI.signSlot()
    if free then button(show, 1, math.min(5, h), free.id .. "?", { cmd = "signMove", name = name, slot = free, delta = 0 }, true) end
    return
  end
  if h < 9 and (show.fresh or show.mode ~= "card") then UI.smallSign(name, show, s); return end
  if show.fresh or show.mode == "slot" then
    fillLine(show, 1, colors.blue)
    write(show, 1, 1, " Sign of slot", colors.white, colors.blue)
    write(show, 2, 3, "Floor " .. s.floor .. "  Row " .. s.row .. "  Slot " .. s.col, colors.yellow)
    write(show, 2, 4, s.id, colors.lightGray)
    write(show, 2, 6, "Not right? Move it:", colors.lightGray)
    local bx = button(show, 2, 7, "<", { cmd = "signMove", name = name, slot = s, delta = -1 })
    button(show, bx, 7, ">", { cmd = "signMove", name = name, slot = s, delta = 1 })
    button(show, 1, h, "OK", { cmd = "signMode", mode = "card" }, true)
    return
  end

  local l, mod = link(s), slotMod(s)
  local st = state(s)
  local title = slotTitle(s)
  local badge = "[" .. srcBadge(s) .. "]"

  if show.mode == "pick" then
    local cols = w >= 32 and 2 or 1
    local perCol = math.max(2, h - 3)
    local perPage = cols * perCol
    local pages = math.max(1, math.ceil(#MODULE_NAMES / perPage))
    show.pickPage = math.max(1, math.min(pages, show.pickPage))
    fillLine(show, 1, colors.orange)
    write(show, 1, 1, (" What is here? " .. s.id):sub(1, w), colors.black, colors.orange)
    local colW = math.floor(w / cols)
    local from = (show.pickPage - 1) * perPage + 1
    for idx = 0, perPage - 1 do
      local mname = MODULE_NAMES[from + idx]
      if not mname then break end
      local c = math.floor(idx / perCol)
      local r = (idx % perCol) + 2
      local x = c * colW + 1
      local cur = l and l.module == mname
      write(show, x, r, ((cur and ">" or " ") .. mname):sub(1, colW - 1), cur and colors.lime or colors.white)
      show.zones[#show.zones + 1] = { x = x, y = r, w = colW, what = { cmd = "setMod", slot = s, name = mname, sign = true } }
    end
    local bx = button(show, 1, h - 1, "<", { cmd = "pickPrev", sign = true })
    bx = button(show, bx, h - 1, ">", { cmd = "pickNext", pages = pages, sign = true })
    write(show, bx, h - 1, show.pickPage .. "/" .. pages, colors.lightGray)
    bx = button(show, 1, h, "Auto", { cmd = "setAuto", slot = s, sign = true })
    bx = button(show, bx, h, "Free", { cmd = "setFree", slot = s, sign = true })
    button(show, bx, h, "Back", { cmd = "signMode", mode = "card" })
    return
  end

  local hdrBg = st == "run" and colors.green or (st == "sleep" or st == "none") and colors.gray or colors.red
  local hdrFg = colors.white
  fillLine(show, 1, hdrBg)
  write(show, 1, 1, (" " .. mark[st] .. " " .. title):sub(1, math.max(1, w - #badge - 1)), hdrFg, hdrBg)
  write(show, math.max(1, w - #badge), 1, badge, colors.yellow, hdrBg)

  if show.mode == "tune" then
    local pr = slotPriority(s)
    write(show, 1, 2, (" Prio:  " .. OPT.prioLbl[pr]):sub(1, w - 9), pr == "high" and colors.lime or colors.white)
    local bx = button(show, math.max(2, w - 7), 2, "<", { cmd = "prio", slot = s, delta = -1 })
    button(show, bx, 2, ">", { cmd = "prio", slot = s, delta = 1 })

    local sr = slotStoreRule(s)
    write(show, 1, 3, (" Store: " .. OPT.storeLbl[sr]):sub(1, w - 9), sr == "keep" and colors.cyan or sr == "pause" and colors.orange or colors.white)
    bx = button(show, math.max(2, w - 7), 3, "<", { cmd = "storeRule", slot = s, delta = -1 })
    button(show, bx, 3, ">", { cmd = "storeRule", slot = s, delta = 1 })

    local kp = slotKeep(s)
    write(show, 1, 4, (" Stop:  " .. (kp and "Keep" or "Pause")):sub(1, w - 9), kp and colors.lime or colors.white)
    button(show, math.max(2, w - 7), 4, kp and "Keep" or "Pause", { cmd = "keep", slot = s }, kp)

    local idl = slotIdle(s)
    write(show, 1, 5, (" Sleep: " .. fmtIdle(idl)):sub(1, w - 9), idl == 0 and colors.orange or colors.white)
    bx = button(show, math.max(2, w - 7), 5, "-", { cmd = "idle", slot = s, delta = -1 })
    button(show, bx, 5, "+", { cmd = "idle", slot = s, delta = 1 })

    local fsOn = slotFullStop(s)
    write(show, 1, 6, (" Full:  " .. (fsOn and "On" or "Off")):sub(1, w - 7), fsOn and colors.lime or colors.white)
    button(show, math.max(2, w - 5), 6, fsOn and "On" or "Off", { cmd = "fullStop", slot = s }, fsOn)

    local km = slotKeepMin(s)
    local cm = slotCapMax(s)
    if mod and mod.item then
      write(show, 1, 7, (" Keep:  " .. fmtLimit(km)):sub(1, w - 9), km > 0 and (rsOnline and colors.cyan or colors.orange) or colors.white)
      bx = button(show, math.max(2, w - 7), 7, "-", { cmd = "keepMin", slot = s, delta = -1 })
      button(show, bx, 7, "+", { cmd = "keepMin", slot = s, delta = 1 })
    elseif works(s) then
      write(show, 1, 7, (" Side:  " .. side(s)):sub(1, w - 9), colors.white)
      bx = button(show, math.max(2, w - 7), 7, "<", { cmd = "relaySide", slot = s, delta = -1 })
      button(show, bx, 7, ">", { cmd = "relaySide", slot = s, delta = 1 })
    end

    if mod and mod.makes and h >= 9 then
      write(show, 1, 8, (" Cap:   " .. fmtLimit(cm)):sub(1, w - 9), cm > 0 and (rsOnline and colors.lightBlue or colors.orange) or colors.white)
      bx = button(show, math.max(2, w - 7), 8, "-", { cmd = "capMax", slot = s, delta = -1 })
      button(show, bx, 8, "+", { cmd = "capMax", slot = s, delta = 1 })
    end

    if h >= 10 then
      local man = l and l.suManual
      write(show, 1, 9, (" SU:    " .. thousands(su(s)) .. (man and "*" or "")):sub(1, w - 12), man and colors.yellow or colors.lightBlue)
      bx = button(show, math.max(2, w - 11), 9, "-", { cmd = "su", slot = s, delta = -64 })
      bx = button(show, bx, 9, "+", { cmd = "su", slot = s, delta = 64 })
      button(show, bx, 9, "A", { cmd = "suAuto", slot = s }, not man)
    end
    bx = button(show, 1, h, "Reset", { cmd = "resetSlot", slot = s })
    if st == "sleep" or st == "short" then
      bx = button(show, bx, h, "Wake", { cmd = "wake", slot = s })
    end
    button(show, bx, h, "Back", { cmd = "signMode", mode = "detail" })
    return
  end

  if show.mode == "detail" then
    write(show, 1, 2, (" " .. s.id .. " - " .. (stateLabel[st] or st)):sub(1, w), colour[st])
    if mod then
      local ioTxt = mod.item and (shortId(mod.item) .. " -> " .. shortId(mod.makes)) or ("Makes: " .. shortId(mod.makes))
      write(show, 1, 3, (" " .. ioTxt):sub(1, w), colors.white)
      local n, unit = rate(s)
      write(show, 1, 4, (" Rate: " .. (n and (n .. unit .. "/m") or "--") .. " - " .. thousands(su(s)) .. " SU"):sub(1, w), colors.lightBlue)
      if rsOnline and mod.makes then
        local stk = mod.item and (fmtCompact(rsStock[mod.item] or 0) .. " -> " .. fmtCompact(rsStock[mod.makes] or 0)) or fmtCompact(rsStock[mod.makes] or 0)
        write(show, 1, 5, (" Stock: " .. stk):sub(1, w), colors.cyan)
      else
        write(show, 1, 5, (" Reserve: " .. mod.reserve):sub(1, w), colors.lightGray)
      end
      if s.conflict then
        write(show, 1, 6, (" ! Looks like " .. s.conflict):sub(1, w), colors.orange)
        local bx = button(show, 2, 7, "Use", { cmd = "useConflict", slot = s }, true)
        button(show, bx, 7, "Keep", { cmd = "keepConflict", slot = s })
      else
        local curT, nxtT = tierInfo(s)
        if curT then
          write(show, 1, 6, (" Tier: " .. curT.name .. " (" .. curT.rate .. ")"):sub(1, w - 9), colors.white)
          local bx = button(show, math.max(2, w - 8), 6, "-", { cmd = "tier", slot = s, delta = -1 })
          button(show, bx, 6, "+", { cmd = "tier", slot = s, delta = 1 })
          if nxtT then
            write(show, 1, 7, (" Next: " .. nxtT.name .. " (" .. nxtT.rate .. ")"):sub(1, w), colors.lime)
            write(show, 1, 8, (" Cost: " .. nxtT.cost):sub(1, w), colors.lightGray)
          else
            write(show, 1, 7, " Max tier reached", colors.lime)
          end
        end
      end
    else
      write(show, 1, 3, " No module picked yet.", colors.orange)
    end
    local bx = 1
    if works(s) then bx = button(show, bx, h, s.on and "Off" or "On", { cmd = "toggle", slot = s }, not (l and l.off)) end
    if not s.fixed then bx = button(show, bx, h, "Mod?", { cmd = "signMode", mode = "pick" }) end
    if l then bx = button(show, bx, h, "Tune", { cmd = "signMode", mode = "tune" }, slotRuleSummary(s) ~= nil) end
    if w >= 34 then bx = button(show, bx, h, "Slot?", { cmd = "signMode", mode = "slot" }) end
    button(show, bx, h, "Back", { cmd = "signMode", mode = "card" })
    return
  end

  local _, big = partnerOf(s)
  if not mod and (big or not seen(s)) then
    fillLine(show, 1, colors.gray)
    write(show, 1, 1, big and "2nd half of" or "Free plot", colors.white, colors.gray)
    write(show, 1, 2, big and big.name or "", colors.white)
    write(show, 1, h, s.id, colors.lightGray)
    show.zones[#show.zones + 1] = { x = 1, y = 1, w = w, h = h, what = { cmd = "signMode", mode = "slot" } }
    return
  end

  -- Card mode (default compact sign view); register fallback zone first so buttons override it
  show.zones[#show.zones + 1] = { x = 1, y = 1, w = w, h = h, what = { cmd = "signMode", mode = mod and "detail" or "pick" } }
  if h < 9 then
    local n, unit = rate(s)
    fillLine(show, 1, hdrBg)
    write(show, 1, 1, title, hdrFg, hdrBg)
    write(show, 1, 2, stateLabel[st] or st, colour[st])
    if s.conflict then write(show, 1, 3, s.conflict .. "?", colors.orange)
    elseif not mod then write(show, 1, 3, "Tap to choose", colors.orange)
    elseif n then write(show, 1, 3, n .. unit .. "/min", colors.white)
    elseif rsOnline and mod.makes then write(show, 1, 3, "Stock " .. fmtCompact(rsStock[mod.makes] or 0), colors.cyan) end
    if h > 3 and mod and rsOnline and mod.makes and n then write(show, 1, 4, "Stock " .. fmtCompact(rsStock[mod.makes] or 0), colors.cyan) end
    if h > 4 then write(show, 1, 5, s.id, colors.lightGray) end
    return
  end
  write(show, 1, 2, (" State: " .. (stateLabel[st] or st)):sub(1, w), colour[st])
  local n, unit = rate(s)
  local rTxt = n and (n .. unit .. "/m") or "--"
  local suTxt = thousands(su(s)) .. " SU"
  write(show, 1, 3, (" Rate: " .. rTxt):sub(1, w - #suTxt - 2), n and (s.rate > 0 and colors.lime or colors.lightGray) or colors.gray)
  write(show, math.max(2, w - #suTxt), 3, suTxt, colors.lightBlue)
  if mod then
    write(show, 1, 4, (" Reserve: " .. mod.reserve):sub(1, w), colors.lightGray)
    if s.conflict then
      fillLine(show, 5, colors.orange)
      write(show, 1, 5, (" ! Looks like " .. s.conflict):sub(1, w), colors.black, colors.orange)
      local bx = button(show, 2, 6, "Use", { cmd = "useConflict", slot = s }, true)
      button(show, bx, 6, "Keep", { cmd = "keepConflict", slot = s })
    else
      local curT, nxtT = tierInfo(s)
      if curT then
        write(show, 1, 5, (" Tier: " .. curT.name .. " (" .. curT.rate .. ")"):sub(1, w), colors.white)
        write(show, 1, 6, nxtT and (" Next: " .. nxtT.name .. " (" .. nxtT.rate .. ")"):sub(1, w) or " Max tier", colors.lime)
      else
        local ioTxt = mod.item and (shortId(mod.item) .. " -> " .. shortId(mod.makes)) or ("Makes: " .. shortId(mod.makes))
        write(show, 1, 5, (" " .. ioTxt):sub(1, w), colors.white)
      end
    end
  else
    write(show, 1, 4, " Tap to pick module", colors.orange)
  end
  write(show, 1, h, (" " .. s.id):sub(1, w - 12), colors.lightGray)
  button(show, math.max(2, w - 10), h, mod and "Details" or "Pick?", { cmd = "signMode", mode = mod and "detail" or "pick" })
end

-- ---- terminal menu and slot-based connect mode

local STARTUP = "startup/factory.lua"
local choice, scroll, message = 1, 0, nil

local function menuRows()
  local linked = 0
  for _, s in ipairs(list) do if seen(s) then linked = linked + 1 end end
  return {
    { "Connect slots (" .. linked .. " linked)", "connect" },
    { "Start after a restart: " .. (fs.exists(STARTUP) and "on" or "off"), "startup" },
    { "Back", "main" },
    { "Quit", "quit" },
  }
end

local function drawMenu(show)
  write(show, 2, 1, "Factory " .. version, colors.lightBlue)
  for i, row in ipairs(menuRows()) do
    write(show, 2, 2 + i, (" " .. row[1] .. (" "):rep(show.w)):sub(1, show.w - 2), i == choice and colors.black or colors.white, i == choice and colors.white or colors.black)
    show.zones[#show.zones + 1] = { x = 1, y = 2 + i, w = show.w, what = row[2] }
  end
  write(show, 2, 8, "After Quit nobody guards the power. Machines that", colors.lightGray)
  write(show, 2, 9, "are off for lack of power stay off.", colors.lightGray)
end

local function slotSummary(s)
  local l, mod = link(s), slotMod(s)
  local _, pmod = partnerOf(s)
  if not l or not (l.relay or l.meter or l.module or #(l.chests or {}) > 0) then
    local signed = l and l.sign and "[S] " or ""
    if pmod then return signed .. "(2nd half: " .. pmod.name .. ")", colors.lightGray end
    return signed .. "(free)", colors.gray
  end
  if s.gone or s.lost then return "not found, clear slot", colors.red end
  local bits = {}
  if l.relay then bits[#bits + 1] = "R" end
  if #(l.chests or {}) > 0 then bits[#bits + 1] = #l.chests .. "C" end
  if l.sign then bits[#bits + 1] = "S" end
  local hwTxt = "[" .. table.concat(bits, ",") .. "] "
  local modTxt = mod and (mod.name .. " [" .. srcBadge(s) .. "]") or "auto?"
  return hwTxt .. modTxt, complete(s) and colors.lime or colors.orange
end

local function drawConnect(show)
  write(show, 2, 1, "Select a slot and right-click its modems (relay,", colors.lightBlue)
  write(show, 2, 2, "chests, sign). Already red? Off and on again.", colors.lightBlue)
  local rows = show.h - 5
  if choice <= scroll then scroll = choice - 1 end
  if choice > scroll + rows then scroll = choice - rows end
  for i = 1, rows do
    local s = list[scroll + i]
    if s then
      local here = scroll + i == choice
      local text, tint = slotSummary(s)
      write(show, 1, 3 + i, (here and "\16" or " ") .. s.id .. (" "):rep(show.w), here and colors.black or colors.white, here and colors.white or colors.black)
      write(show, 13, 3 + i, text, here and colors.black or tint, here and colors.white or colors.black)
      show.zones[#show.zones + 1] = { x = 1, y = 3 + i, w = show.w, what = scroll + i }
    end
  end
  write(show, 2, show.h - 1, (message or ""):sub(1, show.w - 2), colors.yellow)
  local bx = button(show, 1, show.h, "Done", "menu", true)
  bx = button(show, bx, show.h, "Clear module", "forgetModule")
  button(show, bx, show.h, "Clear slot", "forget")
end

local function draw(forceSigns)
  if UI.drawing then return end
  UI.drawing = true
  local ok, err = pcall(function()
    for _, show in pairs(shows) do
      if show.fresh and now() - show.fresh > SIGN_FRESH then
        show.fresh = nil
        UI.rescale(show)
      end
    end
    for name, show in pairs(shows) do
      if show.isSign then
        local key = signContentKey(name, show)
        if forceSigns or key ~= show.lastKey then
          show.lastKey = key
          show.win.setVisible(false)
          show.win.setBackgroundColour(colors.black)
          show.win.clear()
          show.zones = {}
          drawSign(name, show)
          show.win.setVisible(true)
        end
      else
        show.win.setVisible(false)
        show.win.setBackgroundColour(colors.black)
        show.win.clear()
        show.zones = {}
        if name == "term" and screen == "menu" then
          drawMenu(show)
        elseif name == "term" and screen == "connect" then
          drawConnect(show)
        else
          drawMain(show, name == "term")
        end
        show.win.setVisible(true)
      end
    end
  end)
  UI.drawing = false
  if not ok then error(err, 0) end
end

-- ---- connecting slots to peripherals

local known = {}

local function learnKnown()
  known = {}
  for sid, l in pairs(saved.slots) do
    if l.relay then known[l.relay] = sid end
    if l.meter then known[l.meter] = sid end
    if l.sign then known[l.sign] = sid end
    for _, chest in ipairs(l.chests or {}) do known[chest] = sid end
  end
  if cfg("valveBarrel") ~= "" then known[cfg("valveBarrel")] = "VALVE" end
  if cfg("valveRelay") ~= "" then known[cfg("valveRelay")] = "VALVE" end
end

local function nextFree(relay)
  for i = 1, #list do
    local k = (choice + i - 1) % #list + 1
    local s = list[k]
    if not complete(s) and not partnerOf(s) and (not relay or s.fixed or not slotMod(s) or slotMod(s).side) then
      choice = k
      return
    end
  end
end

local function measure(s)
  if not power.meter then return s.id .. " connected" end
  local mod = slotMod(s)
  local pref = (mod and mod.side) or "left"
  local sides = { pref, pref == "left" and "right" or "left" }
  if not s.on then set(s, true); sleep(0.4) end
  for _, try in ipairs(sides) do
    readPower()
    local before = power.load
    link(s).side = try
    set(s, false)
    sleep(0.4)
    readPower()
    local took = before - power.load
    set(s, true)
    sleep(0.4)
    if took > 0 then
      link(s).su = took
      return s.id .. " connected, " .. thousands(took) .. " SU"
    end
  end
  link(s).side = nil
  return s.id .. " connected, no power yet"
end

local toMeasure = {}

local function waitingFarm()
  for i = 0, #list - 1 do
    local s = list[(choice - 1 - i) % #list + 1]
    local mod = slotMod(s)
    if link(s) and link(s).relay and ((mod and mod.arm and not complete(s)) or (not mod and #(link(s).chests or {}) == 0)) then
      return s
    end
  end
end

-- the slot a new sign belongs to. Signs hang in every slot, second halves and free slots too, so they keep their own place in the list
function UI.signSlot()
  local s = list[choice]
  if not cfg("signWalk") then return s end
  if UI.picked and not s.fixed and not (link(s) and link(s).sign) then return s end
  for i = 1, #list do
    local t = list[((saved.signAt or 0) + i - 1) % #list + 1]
    if not t.fixed and not (link(t) and link(t).sign) then return t end
  end
end

function UI.putSign(name, s)
  local old, l = signOwner[name], link(s)
  if not l then l = { chests = {} }; saved.slots[s.id] = l end
  local other = l.sign
  if old and old ~= s and link(old) then
    local o = link(old)
    o.sign = other
    if not (other or o.relay or o.meter or o.module or #(o.chests or {}) > 0) then saved.slots[old.id] = nil end
  end
  l.sign = name
  known[name] = s.id
  if other and old then known[other] = old.id end
  for i, t in ipairs(list) do if t == s then saved.signAt = i end end
  rebuildSignOwners()
end

local function add(name, kind)
  if known[name] then return end
  if kind == "sign" and cfg("signWalk") then
    local s = UI.signSlot()
    if not s then return end
    UI.putSign(name, s)
    UI.picked = nil
    if not shows[name] then findScreens() end
    if shows[name] then shows[name].fresh = now(); UI.rescale(shows[name]) end
    message = s.id .. " has a sign now"
    return
  end
  local s = list[choice]
  local l = link(s)
  local mod = slotMod(s)
  local dock = name:find("portable_storage") ~= nil
  if dock and not (l and l.relay and ((mod and mod.arm and not complete(s)) or (not mod and #(l.chests or {}) == 0))) then
    s = waitingFarm()
    if not s then return end
    l, mod = link(s), slotMod(s)
  elseif l and (
    (kind == "sign" and l.sign) or
    (kind == "chest" and mod and mod.arm and not dock) or
    (kind == "chest" and mod and #(l.chests or {}) >= mod.chests) or
    (kind ~= "chest" and kind ~= "sign" and l[kind]) or
    (kind ~= "chest" and kind ~= "sign" and mod and not mod.side) or
    s.fixed
  ) then
    nextFree(kind ~= "chest" and kind ~= "sign")
    s = list[choice]
    l, mod = link(s), slotMod(s)
  end
  if not l then
    l = { chests = {} }
    if s.fixed then l.module, l.source = s.fixed, "fixed" end
    saved.slots[s.id] = l
  end
  if kind == "chest" then
    if mod and #l.chests >= mod.chests then return end
    table.insert(l.chests, name)
    s.curItems, s.recentItems = {}, {}
  elseif kind == "sign" then
    l.sign = name
    rebuildSignOwners()
    findScreens()
  else
    l[kind] = name
  end
  known[name] = s.id
  s.seen = now()
  return s
end

local function arrived(names)
  local new = {}
  for _, kind in ipairs { "relay", "meter", "chest", "sign" } do
    for _, name in ipairs(names) do
      local is = peripheral.hasType(name, "redstone_relay") and "relay"
        or peripheral.hasType(name, "Create_Speedometer") and "meter"
        or (peripheral.hasType(name, "monitor") and not DIRECT[name]) and "sign"
        or (name:find("chest") or name:find("barrel") or name:find("portable_storage") or name:find("deployer") or name:find("fluid_tank")) and "chest"
      local s = is == kind and add(name, kind)
      if s then new[s] = true end
    end
  end
  save()
  for s in pairs(new) do
    if complete(s) and works(s) then toMeasure[#toMeasure + 1] = s end
  end
  if new[list[choice]] and slotMod(list[choice]) and complete(list[choice]) then nextFree() end
end

local function measuring()
  while running do
    local s = table.remove(toMeasure, 1)
    if s and works(s) then
      exclusive(function() message = measure(s) end)
      save()
    else
      sleep(0.3)
    end
  end
end

-- ---- interaction

local function setManualModule(s, name)
  local l = link(s)
  if not l then l = { chests = {} }; saved.slots[s.id] = l end
  l.module = name
  l.source = "manual"
  s.conflict = nil
  s.ignoredConflict = nil
  s.counts, s.rate = nil, nil
  rebuildOrder()
  save()
end

local function stepIn(tbl, cur, delta, wrap)
  local idx = 1
  for i, v in ipairs(tbl) do
    if v == cur then idx = i; break end
    if type(v) == "number" and type(cur) == "number" and math.abs(v - cur) < 1e-6 then idx = i; break end
    if type(v) == "number" and type(cur) == "number" and v < cur then idx = i end
  end
  local n = idx + delta
  if wrap then
    if n < 1 then n = #tbl elseif n > #tbl then n = 1 end
  else
    n = math.max(1, math.min(#tbl, n))
  end
  return tbl[n]
end

-- CFG_STEPS lives in OPT

local function act(what, show)
  if type(what) == "table" and what.cmd then
    local cmd, s = what.cmd, what.slot
    if cmd == "slot" then
      show.settings = false
      show.doctor = false
      show.growth = false
      if cfg("dropdown") then
        if show.open == s or show.tune == s or show.pick == s then
          show.open, show.pick, show.tune = nil, nil, nil
        else
          show.open, show.pick, show.tune = s, nil, nil
        end
      elseif works(s) then
        local l = link(s)
        l.off = not l.off or nil
        if not l.off then s.seen = now() end
        save()
      end
    elseif cmd == "close" then
      show.open, show.pick, show.tune, show.settings, show.doctor, show.growth = nil, nil, nil, false, false, false
    elseif cmd == "toggle" then
      if works(s) then
        local l = link(s)
        l.off = not l.off or nil
        if not l.off then s.seen = now() end
        save()
      end
    elseif cmd == "pickOpen" then
      show.pick = s
      show.tune = nil
      show.settings = false
      show.pickPage = 1
    elseif cmd == "pickBack" then
      show.pick = nil
    elseif cmd == "tuneOpen" then
      show.tune = s
      show.pick = nil
      show.settings = false
    elseif cmd == "tuneBack" then
      show.tune = nil
    elseif cmd == "prio" then
      local l, mod = link(s), slotMod(s)
      if l then
        local nxt = stepIn(OPT.prio, slotPriority(s), what.delta, true)
        local def = (mod and FIRSTS[mod.name]) and "high" or "norm"
        l.priority = (nxt ~= def) and nxt or nil
        rebuildOrder()
        save()
      end
    elseif cmd == "storeRule" then
      local l = link(s)
      if l then
        local nxt = stepIn(OPT.store, slotStoreRule(s), what.delta, true)
        l.storeRule = (nxt ~= "auto") and nxt or nil
        save()
      end
    elseif cmd == "keep" then
      local l, mod = link(s), slotMod(s)
      if l then
        local nxt = not slotKeep(s)
        local def = (mod ~= nil and KEEP[mod.name] == true)
        l.keep = (nxt ~= def) and nxt or nil
        save()
      end
    elseif cmd == "idle" then
      local l = link(s)
      if l then
        local nxt = stepIn(OPT.idle, slotIdle(s), what.delta, false)
        l.idle = (nxt ~= cfg("idle")) and nxt or nil
        save()
      end
    elseif cmd == "fullStop" then
      local l = link(s)
      if l then
        l.fullStop = (not slotFullStop(s)) or nil
        save()
      end
    elseif cmd == "keepMin" then
      local l = link(s)
      if l then
        local nxt = stepIn(OPT.keepMin, slotKeepMin(s), what.delta, false)
        l.keepMin = nxt > 0 and nxt or nil
        save()
      end
    elseif cmd == "capMax" then
      local l = link(s)
      if l then
        local nxt = stepIn(OPT.capMax, slotCapMax(s), what.delta, false)
        l.capMax = nxt > 0 and nxt or nil
        s.atCap = false
        save()
      end
    elseif cmd == "su" then
      local l = link(s)
      if l then
        l.su = math.max(0, su(s) + what.delta)
        l.suManual = true
        save()
      end
    elseif cmd == "suAuto" then
      local l = link(s)
      if l then
        l.su, l.suManual = nil, nil
        save()
      end
    elseif cmd == "relaySide" then
      local l = link(s)
      if l and l.relay then
        local oldS = side(s)
        local newS = stepIn(OPT.side, oldS, what.delta, true)
        if newS ~= oldS then
          ask(l.relay, "setOutput", oldS, false)
          l.side = newS
          set(s, s.on)
          save()
        end
      end
    elseif cmd == "wake" then
      if s then s.seen = now() end
    elseif cmd == "resetSlot" then
      local l = link(s)
      if l then
        clearSlotOverrides(l)
        l.su = nil
        rebuildOrder()
        save()
      end
    elseif cmd == "settingsToggle" then
      show.settings = not show.settings
      if show.settings then show.open, show.pick, show.tune, show.doctor, show.growth = nil, nil, nil, false, false end
    elseif cmd == "growthToggle" then
      show.growth = not show.growth
      if show.growth then show.open, show.pick, show.tune, show.settings, show.doctor, show.grPage = nil, nil, nil, false, false, nil end
    elseif cmd == "grTab" then
      show.grTab, show.grPage = what.tab, nil
    elseif cmd == "grPage" then
      show.grPage = (show.grPage or 1) + what.d
    elseif cmd == "grMark" then
      UI.growth.lib.mark(what.step, what.v, "hand")
    elseif cmd == "doctorToggle" then
      show.doctor = not show.doctor
      if show.doctor then
        show.open, show.pick, show.tune, show.settings, show.growth = nil, nil, nil, false, false
        show.docTab = show.docTab or "inspect"
        readRS()
        doctor.run()
        doctor.valveSync()
      end
    elseif cmd == "docTab" then
      show.docTab = what.tab or "inspect"
      if show.docTab == "valve" then doctor.valveSync() end
    elseif cmd == "docFilter" then
      show.docCtrlOnly = not show.docCtrlOnly
    elseif cmd == "docCycleMode" then
      saved.cfg = saved.cfg or {}
      local nxt = stepIn({ "auto", "advise", "off" }, cfg("docMode"), 1, true)
      saved.cfg.docMode = (nxt ~= CFG_DEF.docMode) and nxt or nil
      doctor.run()
      save()
    elseif cmd == "docToggleSlot" then
      if s and works(s) then
        local l = link(s)
        if s.docPaused then
          doctor.manualHold[s.id] = nil
          doctor.autoHold[s.id] = nil
          if l and l.off then l.off = nil end
        elseif l and l.off then
          l.off = nil
          s.seen = now()
        else
          doctor.manualHold[s.id] = "manual"
        end
        doctor.run()
        save()
      end
    elseif cmd == "docPauseHogs" then
      local n = 0
      for _, h in ipairs(doctor.hogs) do
        if h.slots and (h.overShare or h.pct >= 0.05 or h.count >= 8192) then
          for _, hs in ipairs(h.slots) do
            if not doctor.isProtected(hs, false) then
              doctor.manualHold[hs.id] = "hog " .. math.floor(h.pct * 100 + 0.5) .. "%"
              n = n + 1
            end
          end
        end
        if n >= 6 then break end
      end
      doctor.run()
    elseif cmd == "docReleaseAll" then
      doctor.manualHold = {}
      doctor.autoHold = {}
      doctor.active, doctor.crit = false, false
      for _, hs in ipairs(list) do hs.docPaused, hs.docWhy = false, nil end
      doctor.paused = 0
    elseif cmd == "docReset" then
      saved.cfg = saved.cfg or {}
      for _, k in ipairs({ "docMode", "docHigh", "docLow", "docCrit", "docShare", "docMinFree", "docKeepSafe" }) do
        saved.cfg[k] = nil
      end
      doctor.run()
      save()
    elseif cmd == "cfgStep" then
      local steps = OPT[what.key]
      if steps then
        saved.cfg = saved.cfg or {}
        if what.key == "valveSide" and doctor.valve.relay then
          ask(doctor.valve.relay, "setOutput", cfg("valveSide") or "front", false)
        end
        local nxt = stepIn(steps, cfg(what.key), what.delta, what.wrap == true)
        saved.cfg[what.key] = (nxt ~= CFG_DEF[what.key]) and nxt or nil
        if what.key == "full" and nxt < 2 and cfg("room") >= nxt then
          local r = math.max(0.1, nxt - 0.1)
          saved.cfg.room = (math.abs(r - CFG_DEF.room) > 1e-6) and r or nil
        elseif what.key == "room" and cfg("full") < 2 and nxt >= cfg("full") then
          local r = math.max(0.1, cfg("full") - 0.1)
          saved.cfg.room = (math.abs(r - CFG_DEF.room) > 1e-6) and r or nil
        elseif what.key == "docHigh" and cfg("docLow") >= nxt then
          local r = math.max(0.30, nxt - 0.10)
          saved.cfg.docLow = (math.abs(r - CFG_DEF.docLow) > 1e-6) and r or nil
        elseif what.key == "docLow" and nxt >= cfg("docHigh") then
          local r = math.min(0.95, nxt + 0.10)
          saved.cfg.docHigh = (math.abs(r - CFG_DEF.docHigh) > 1e-6) and r or nil
        elseif what.key == "docCrit" and cfg("docHigh") >= nxt then
          local r = math.max(0.50, nxt - 0.05)
          saved.cfg.docHigh = (math.abs(r - CFG_DEF.docHigh) > 1e-6) and r or nil
        end
        if what.key == "full" or what.key == "room" or what.key == "stuck" then readStore() end
        if what.key:sub(1, 3) == "doc" then doctor.run() end
        if what.key:sub(1, 5) == "valve" then doctor.valveSync() end
        if what.key:sub(1, 5) == "stock" then doctor.stockTick(true) end
        save()
      end
    elseif cmd == "cfgToggle" then
      saved.cfg = saved.cfg or {}
      local nxt = not cfg(what.key)
      saved.cfg[what.key] = (nxt ~= CFG_DEF[what.key]) and nxt or nil
      if what.key == "dropdown" and not nxt then show.open, show.pick, show.tune = nil, nil, nil end
      if what.key == "rsBridge" then readRS() end
      if what.key:sub(1, 3) == "doc" or what.key == "rsBridge" then doctor.run() end
      if what.key:sub(1, 5) == "valve" then doctor.valveSync() end
      if what.key:sub(1, 5) == "stock" then doctor.stockTick(true) end
      if what.key == "growth" then UI.growth.start() end
      save()
    elseif cmd == "valveDump" then
      if what.mode == "excess" then
        local cur = rsStock[what.id] or 0
        local amt = math.min(4096, cur - cfg("valveKeep"))
        doctor.valveDump(what.id, amt)
      else
        doctor.valveDump(what.id, cfg("valveBatch"))
      end
    elseif cmd == "valveBindAuto" then
      saved.cfg = saved.cfg or {}
      saved.cfg.valveBarrel, saved.cfg.valveRelay, saved.cfg.valveSide = nil, nil, nil
      learnKnown()
      doctor.valveSync()
      save()
    elseif cmd == "valveNextBarrel" or cmd == "valveNextRelay" then
      doctor.findValve()
      local isB = (cmd == "valveNextBarrel")
      local key = isB and "valveBarrel" or "valveRelay"
      local cands = isB and doctor.valve.candsB or doctor.valve.candsR
      saved.cfg = saved.cfg or {}
      if #cands == 0 then
        saved.cfg[key] = nil
      else
        local opts = { "" }
        for _, n in ipairs(cands) do opts[#opts + 1] = n end
        local nxt = stepIn(opts, cfg(key), 1, true)
        saved.cfg[key] = (nxt ~= "") and nxt or nil
      end
      learnKnown()
      doctor.valveSync()
      save()
    elseif cmd == "verifyStart" then
      doctor.verify.onlyFailed = (what.onlyFailed == true)
      doctor.verify.filter = nil
      doctor.verify.runOpts = nil
      doctor.verify.stop = false
      doctor.verify.running = true
      show.verPage = 1
    elseif cmd == "verifyStop" then
      doctor.verify.stop = true
    elseif cmd == "verifyMode" then
      saved.cfg = saved.cfg or {}
      local nxt = (cfg("verifyMode") == "craft") and "check" or "craft"
      saved.cfg.verifyMode = (nxt ~= CFG_DEF.verifyMode) and nxt or nil
      save()
    elseif cmd == "verifyCancelAll" then
      local p = rsName and peripheral.wrap(rsName) or nil
      if p and p.cancelCraftingTasks then pcall(p.cancelCraftingTasks, {}) end
      doctor.verify.stop = true
    elseif cmd == "verPrev" then
      show.verPage = math.max(1, (show.verPage or 1) - 1)
    elseif cmd == "verNext" then
      show.verPage = math.min(what.pages or 1, (show.verPage or 1) + 1)
    elseif cmd == "stockPage" then
      show.stockPage = what.page
    elseif cmd == "stockNow" then
      doctor.stockTick(true)
    elseif cmd == "restart" then
      doctor.reboot, running = true, false
    elseif cmd == "cfgReset" then
      saved.cfg = {}
      learnKnown()
      readStore()
      readRS()
      doctor.run()
      doctor.valveSync()
      save()
    elseif cmd == "pickPrev" then
      show.pickPage = math.max(1, show.pickPage - 1)
    elseif cmd == "pickNext" then
      show.pickPage = math.min(what.pages or 1, show.pickPage + 1)
    elseif cmd == "setMod" then
      setManualModule(s, what.name)
      if what.sign then show.mode = "card" else show.pick = nil; show.open = s end
    elseif cmd == "setAuto" then
      local l = link(s)
      if l and not s.fixed then
        l.module, l.source, s.conflict, s.ignoredConflict = nil, nil, nil, nil
        s.counts, s.rate = nil, nil
        rebuildOrder()
        detectSlot(s)
        save()
      end
      if what.sign then show.mode = "card" else show.pick = nil end
    elseif cmd == "setFree" then
      local l = link(s)
      if l and not s.fixed then
        l.module, l.source, s.conflict, s.ignoredConflict = nil, "manual", nil, nil
        clearSlotOverrides(l)
        s.counts, s.rate = nil, nil
        rebuildOrder()
        save()
      end
      if what.sign then show.mode = "card" else show.pick, show.open, show.tune = nil, nil, nil end
    elseif cmd == "useConflict" then
      local l = link(s)
      if l and s.conflict then
        l.module, l.source, s.conflict, s.ignoredConflict = s.conflict, "auto", nil, nil
        s.counts, s.rate = nil, nil
        rebuildOrder()
        save()
      end
    elseif cmd == "keepConflict" then
      s.ignoredConflict = s.conflict
      s.conflict = nil
    elseif cmd == "tier" then
      local l = link(s)
      local _, _, idx, totT = tierInfo(s)
      if l and idx then
        l.tier = math.max(1, math.min(totT, idx + what.delta))
        save()
      end
    elseif cmd == "signMove" then
      local at = 1
      for i, t in ipairs(list) do if t == s then at = i end end
      if what.delta ~= 0 then repeat at = (at - 1 + what.delta) % #list + 1 until not list[at].fixed end
      UI.putSign(what.name, list[at])
      show.fresh = now()
      save()
    elseif cmd == "signPage" then
      show.rowPage = (show.rowPage or 1) + what.delta
    elseif cmd == "signMode" then
      show.fresh, show.rowPage = nil, 1
      show.mode = what.mode or "card"
      if show.mode == "pick" then show.pickPage = 1 end
    end
  elseif type(what) == "number" then
    choice = what
    UI.picked = true
  elseif what == "stop" then
    saved.stopped = not saved.stopped
    save()
  elseif what == "guard" or what == "sleep" then
    saved[what] = not saved[what]
    save()
  elseif what == "back" then
    show.page = show.page - 1
  elseif what == "next" then
    show.page = show.page + 1
  elseif what == "menu" then
    screen, choice = "menu", 1
  elseif what == "connect" then
    screen, choice, scroll, message = "connect", #list, 0, nil
    UI.picked = nil
    nextFree()
  elseif what == "main" then
    screen = "main"
  elseif what == "startup" then
    if fs.exists(STARTUP) then
      fs.delete(STARTUP)
    else
      local f = fs.open(STARTUP, "w")
      f.write(("shell.run(%q)"):format("/" .. shell.getRunningProgram()))
      f.close()
    end
  elseif what == "forgetModule" then
    local s = list[choice]
    local l = link(s)
    if l and not s.fixed then
      l.module, l.source, s.conflict, s.ignoredConflict = nil, nil, nil, nil
      clearSlotOverrides(l)
      s.counts, s.rate = nil, nil
      rebuildOrder()
      save()
    end
  elseif what == "forget" then
    local s = list[choice]
    if works(s) then set(s, true) end
    s.on, s.conflict, s.ignoredConflict = true, nil, nil
    s.counts, s.rate = nil, nil
    saved.slots[s.id] = nil
    learnKnown()
    rebuildSignOwners()
    rebuildOrder()
    findScreens()
    save()
  elseif what == "quit" then
    running = false
  end
end

local function pressed(show, x, y)
  if not show then return end
  for i = #show.zones, 1, -1 do
    local z = show.zones[i]
    local h = z.h or 1
    if y >= z.y and y < z.y + h and x >= z.x and x < z.x + z.w then
      act(z.what, show)
      if show.isSign then UI.rescale(show) end
      return
    end
  end
  if not show.isSign and (show.open or show.pick or show.tune or show.settings or show.doctor or show.growth) then
    show.open, show.pick, show.tune, show.settings, show.doctor, show.growth = nil, nil, nil, false, false, false
  elseif show.isSign and show.mode ~= "card" then
    show.mode = "card"
    UI.rescale(show)
  end
end

function UI.refresh()
  while running do
    sleep(1)
    if running then draw() end
  end
end

local function listen()
  local new, newTimer, left, pulse = {}, nil, {}, -99
  draw(true)
  while running do
    local event, a, b, c = os.pullEventRaw()
    local redraw = true
    if now() - pulse > 10 then
      pulse = now()
      os.startTimer(11) -- so that this check comes round even if all other timers are lost
    end
    local hung = doctor.stalled()
    if hung then
      doctor.hung.n, doctor.hung.name = doctor.hung.n + 1, hung
      return
    end
    if event == "timer" and a == newTimer then
      if screen == "connect" then arrived(new) end
      new = {}
    elseif event == "terminate" then
      running = false
    elseif event == "mouse_click" then
      pressed(shows.term, b, c)
    elseif event == "monitor_touch" then
      pressed(shows[a], b, c)
    elseif event == "key" then
      if screen == "main" then
        if a == keys.left then act("back", shows.term) elseif a == keys.right then act("next", shows.term) end
      else
        local last = screen == "menu" and #menuRows() or #list
        if a == keys.up then choice, UI.picked = math.max(1, choice - 1), true end
        if a == keys.down then choice, UI.picked = math.min(last, choice + 1), true end
        if a == keys.enter and screen == "menu" then act(menuRows()[choice][2], shows.term) end
        if a == keys.delete and screen == "connect" then act("forget") end
      end
    elseif event == "char" and a:lower() == "q" then
      if screen == "main" or screen == "connect" then act("menu") else act("main") end
    elseif event == "peripheral" and left[a] and now() - left[a] < 0.1 then
      redraw = false
    elseif event == "peripheral" then
      new[#new + 1] = a
      newTimer = os.startTimer(0.2)
      if peripheral.hasType(a, "monitor") then findScreens() end
    elseif event == "monitor_resize" and shows[a] and shows[a].isSign and peripheral.isPresent(a) and peripheral.call(a, "getSize") == shows[a].w then
      redraw = false -- that was our own change of the text size
    elseif event == "peripheral_detach" or event == "monitor_resize" then
      redraw = shows[a] ~= nil
      if event == "peripheral_detach" then left[a] = now() end
      if shows[a] then findScreens() end
    elseif event == "verify_run" then
      local opts = type(a) == "table" and a or {}
      if fs.exists("verify_report.txt") then fs.delete("verify_report.txt") end
      doctor.verify.onlyFailed = (opts.onlyFailed == true)
      doctor.verify.filter = (opts.filter and opts.filter ~= "") and opts.filter or nil
      doctor.verify.runOpts = { mode = opts.mode, timeout = opts.timeout, count = opts.count, skipCrystals = opts.skipCrystals }
      doctor.verify.stop = false
      doctor.verify.running = true
    elseif event == "valve_cmd" then
      local opts = type(a) == "table" and a or {}
      if opts.op == "incin" then
        saved.cfg = saved.cfg or {}
        saved.cfg.valveIncin = (opts.on == true) or nil
        save()
        doctor.valveSync()
      elseif opts.op == "dump" then
        doctor.valveDump(opts.id or "minecraft:cobblestone", opts.count or cfg("valveBatch"))
      elseif opts.op == "stockNow" then
        doctor.stockTick(true)
      elseif opts.op == "status" then
        readStore()
        readRS()
        doctor.run()
        local f = fs.open("valve_status.txt", "w")
        if f then
          f.write(textutils.serialize({
            barrel = doctor.valve.barrel, relay = doctor.valve.relay,
            brlItems = doctor.valve.brlItems, incinActive = doctor.valve.incinActive,
            leverOn = doctor.valve.leverOn, ambiguousB = doctor.valve.ambiguousB,
            ambiguousR = doctor.valve.ambiguousR, primedRelay = doctor.valve.primedRelay,
            uninitDisks = doctor.uninitDisks, diskExpItemCap = diskExpItemCap,
            rsMaxDisk = rsMaxDisk, diskExpFluidCap = diskExpFluidCap,
            fluidCap = doctor.fluidCap, lastMsg = doctor.valve.lastMsg,
            stock = doctor.stock, candsB = doctor.valve.candsB, candsR = doctor.valve.candsR,
          }))
          f.close()
        end
      end
    elseif event == "rednet_message" then
      redraw = UI.growth.lib ~= nil and UI.growth.lib.hear(b, c)
    elseif event == "computer_command" then
      if not dispatchCmd(a, b) then redraw = false end
    else
      redraw = false
    end
    if redraw and running then draw() end
  end
end

-- ---- start

load()
-- After a server start the devices come one by one, for some seconds. Reading them before they are all there loses answers
if SETTLE > 0 then
  print("Waiting for the cables...")
  local count, timer, till = -1, os.startTimer(0), now() + 60
  while now() < till do
    local event, a = os.pullEvent()
    if event == "timer" and a == timer then
      local n, all = #peripheral.getNames(), true
      for _, l in pairs(saved.slots) do
        if type(l) == "table" and l.relay and not peripheral.isPresent(l.relay) then all = false end
      end
      if n == count and (all or now() > till - 30) then break end
      count, timer = n, os.startTimer(SETTLE)
    end
  end
end
learnKnown()
UI.growth.start()
findScreens()
readPower()
readRS()
doctor.run()
doctor.valveSync()
do
  local jobs = {}
  for _, s in ipairs(list) do
    if works(s) then jobs[#jobs + 1] = function() s.on = not ask(link(s).relay, "getOutput", side(s)) end end
  end
  together(jobs)
end
if next(saved.slots) == nil then act("connect") end

local ok, problem, before
repeat
  before, taken = doctor.hung.n, false
  for _, name in ipairs({ "control", "watch", "counting", "doctor" }) do doctor.beat[name] = now() end
  ok, problem = pcall(parallel.waitForAny, listen, UI.refresh, control, watch, counting, measuring, doctor.loop)
until not (ok and running and doctor.hung.n > before)
running = false
save()
local jobs, waiting = {}, 0
for _, s in ipairs(list) do
  if works(s) and not s.on then
    if s.why == "sleep" then jobs[#jobs + 1] = function() set(s, true) end elseif s.why == "power" then waiting = waiting + 1 end
  end
end
together(jobs)
for name, show in pairs(shows) do
  show.win.setVisible(false)
  if name ~= "term" then
    local monitor = peripheral.wrap(name)
    if monitor then
      monitor.setBackgroundColour(colors.black)
      monitor.clear()
      if show.isSign then
        local mw, mh = monitor.getSize()
        monitor.setTextColour(colors.lightGray)
        monitor.setCursorPos(1, math.max(1, math.floor(mh / 2)))
        monitor.write((" Factory off"):sub(1, mw))
      end
    end
  end
end
term.setBackgroundColour(colors.black)
term.setTextColour(colors.white)
term.clear()
term.setCursorPos(1, 1)
if doctor.openJobs() > 0 then print("Waiting for " .. #doctor.open .. " crafts to finish. Do not turn the computer off yet...") end
local safe = doctor.finishJobs(60)
if not safe then
  term.setTextColour(colors.red)
  print("A craft is still open. Do NOT restart or break this computer now, that can crash the server. Wait until the storage is done")
  term.setTextColour(colors.white)
elseif doctor.reboot then
  os.reboot()
end
if not ok then error(problem, 0) end
print("Factory stopped. The machines run on, except the ones you switched off" .. (waiting > 0 and " and " .. waiting .. " that had no power." or "."))
