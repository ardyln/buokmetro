-- BUOK Metro gatherer. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/growth_gather.lua
-- Part 1 of the factory: one turtle with a Diamond Pickaxe fells trees, mines, smelts and crafts what the first prints need.
-- How to use it: docs/scripts.md
local version = "0.6.3"

-- Settings you can change
local RANGE = settings and tonumber(settings.get("gatherer.range")) or 64 -- never further from home than this (a turtle stops in chunks that are not loaded). To change it for good: set gatherer.range 32
local KEEPOUT = settings and settings.get("gatherer.keepout") or "" -- areas it must not dig in, from its home: right,forward,right,forward of two corners. Several one after the other. For good: set gatherer.keepout -20,10,43,73
local KEEPLOW = -3        -- in these areas it leaves everything alone from this height up (0 is its home). It may dig deeper down
local FUEL_MIN = 600      -- comes home with at least this much, so that it can always go and fell trees
local FUEL_TRIP = 1200    -- what a mining trip may burn on top of the way there and back. Wood is enough for it
local FUEL_FULL = 4000    -- burns coal up to this
local FUEL_LATER = 8000   -- and up to this from part 2 on, so that it can go on when you empty its chests
local REPLANT = true      -- plants a sapling where it felled a tree and comes back for the new one
local TREES = 16          -- how many trees it keeps: it plants spare saplings in a grove around its home
local GROW = 20           -- real minutes until it looks at a planted tree again (not the time of the game: servers skip nights)
local AGAIN = 45          -- real minutes until it searches the woods again after it found no more trees
local REPORT = 6          -- minutes between two reports. It only reports when you set an address: set gatherer.report https://ntfy.sh/<a long random name>
local SCAN = 8            -- blocks around it that the Geo Scanner looks at
local LANE = 40           -- length of a tunnel while there is no Geo Scanner
local FLOOR = -59         -- never lower than this: below it lies bedrock, between which it gets stuck
local LEVEL = { redstone = -56, diamond = -56, gold_ingot = -20, iron_ingot = 14, zinc_ingot = 14, copper_ingot = 44, coal = 64, prosperity_shard = -30, inferium_essence = 6, aluminum_ingot = 20, andesite = 14, diorite = 8, ochrum = -24, asurine = -10, crimsite = -10, veridium = -10, sand = 60, dirt = 999 }
-- ^ the height at which it looks for each of them
local FILE = ".growth_gather"

-- What to have at home, one list after the other. Change the numbers or leave lines out as you like
local GOALS = {
  { "Tools", { chest = 4, furnace = 2, bucket = 1, charcoal = 16 } }, -- for itself
  { "Scanner", { geo_scanner = 1 } },
  { "First cannon", { schematicannon = 1, schematic_table = 1 } },
  { "Coal", { coal = 192 } }, -- or it makes charcoal from its trees for every batch of stone
  -- the blocks of brick_spine_early.nbt and early_yard.nbt
  { "Spine and yard", { stone_bricks = 306, wired_modem = 88, encased_chain_drive = 36, lantern = 8, chest = 20, furnace = 15, wired_modem_full = 8, schematicannon = 5, barrel = 2 } },
  { "Part 2", { iron_ingot = 125, redstone = 400, oak_log = 256, andesite_casing = 180, zinc_ingot = 40, gold_ingot = 20, brass_sheet = 28, brass_casing = 8, iron_sheet = 56, copper_ingot = 40, coal = 256, glass = 32, dirt = 256, diorite = 4, ochrum = 4, asurine = 4, crimsite = 4, veridium = 4 } }, -- measured on 27 December 2026
  { "Floor 2", { andesite_casing = 240, glass = 72, iron_sheet = 112, brass_sheet = 24, golden_sheet = 4 } }, -- until the machines of floor 2 are linked
  { "Crops and later", { diamond = 50, prosperity_shard = 210, inferium_essence = 256, redstone = 430, copper_ingot = 80, gold_ingot = 20, coal = 256, dirt = 1100 } },
}

if not turtle then print("This needs a turtle.") return end
local args = { ... }

-- ---- names: everything is counted under its short name, whatever mod it comes from
local ALIAS = { brass_plate = "brass_sheet", iron_plate = "iron_sheet", copper_plate = "copper_sheet", gold_plate = "golden_sheet" }
local function short(id) local s = id:gsub("^[^:]+:", "") return ALIAS[s] or s end
local ORE = { iron = "iron_ingot", copper = "copper_ingot", gold = "gold_ingot", zinc = "zinc_ingot", redstone = "redstone", diamond = "diamond", coal = "coal", prosperity = "prosperity_shard", inferium = "inferium_essence", aluminum = "aluminum_ingot" }
local PLAIN = { dirt = "dirt", grass_block = "dirt", sand = "sand", andesite = "andesite", diorite = "diorite", ochrum = "ochrum", asurine = "asurine", crimsite = "crimsite", veridium = "veridium" } -- dug as they are
local function oreOf(block)
  local o = short(block):gsub("^deepslate_", ""):match("^(%a+)_ore$")
  return o and ORE[o] or PLAIN[short(block)]
end

-- recipes: result, how many, three rows of short names ("" = empty). "smelt" and "click" are done without the grid
local R = {
  oak_planks = { 4, { "oak_log" } }, stick = { 4, { "oak_planks", "", "", "oak_planks" } }, crafting_table = { 1, { "oak_planks", "oak_planks", "", "oak_planks", "oak_planks" } },
  chest = { 1, { "oak_planks", "oak_planks", "oak_planks", "oak_planks", "", "oak_planks", "oak_planks", "oak_planks", "oak_planks" } },
  furnace = { 1, { "cobblestone", "cobblestone", "cobblestone", "cobblestone", "", "cobblestone", "cobblestone", "cobblestone", "cobblestone" } },
  bucket = { 1, { "iron_ingot", "", "iron_ingot", "", "iron_ingot" } },
  iron_nugget = { 9, { "iron_ingot" } }, iron_block = { 1, { "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot" } },
  copper_block = { 1, { "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot", "copper_ingot" } },
  redstone_block = { 1, { "redstone", "redstone", "redstone", "redstone", "redstone", "redstone", "redstone", "redstone", "redstone" } },
  iron_bars = { 16, { "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot", "iron_ingot" } },
  andesite_alloy = { 1, { "iron_nugget", "andesite", "", "andesite", "iron_nugget" } },
  copper_ore_hammer = { 1, { "", "copper_block", "stick", "", "stick", "copper_block", "stick" } },
  copper_dust = { 2, { "copper_ore_hammer", "raw_copper" }, keep = "copper_ore_hammer" }, zinc_dust = { 2, { "copper_ore_hammer", "raw_zinc" }, keep = "copper_ore_hammer" },
  brass_dust = { 4, { "copper_dust", "copper_dust", "copper_dust", "zinc_dust" } },
  oak_slab = { 6, { "oak_planks", "oak_planks", "oak_planks" } },
  bow = { 1, { "", "stick", "string", "stick", "", "string", "", "stick", "string" } },
  dispenser = { 1, { "cobblestone", "cobblestone", "cobblestone", "cobblestone", "bow", "cobblestone", "cobblestone", "redstone", "cobblestone" } },
  schematicannon = { 1, { "", "iron_block", "", "oak_log", "iron_block", "oak_log", "smooth_stone", "dispenser", "smooth_stone" } },
  schematic_table = { 1, { "oak_slab", "oak_slab", "oak_slab", "", "smooth_stone", "", "", "smooth_stone" } },
  stone_bricks = { 4, { "stone", "stone", "", "stone", "stone" } }, barrel = { 1, { "oak_planks", "oak_slab", "oak_planks", "oak_planks", "", "oak_planks", "oak_planks", "oak_slab", "oak_planks" } },
  torch = { 4, { "charcoal", "", "", "stick" } }, lantern = { 1, { "iron_nugget", "iron_nugget", "iron_nugget", "iron_nugget", "torch", "iron_nugget", "iron_nugget", "iron_nugget", "iron_nugget" } },
  encased_chain_drive = { 1, { "andesite_casing", "iron_nugget", "iron_nugget", "iron_nugget" } }, wired_modem_full = { 1, { "wired_modem" } },
  brass_sheet = { 1, { "", "", "", "copper_ore_hammer", "brass_ingot", "", "brass_ingot" }, keep = "copper_ore_hammer" }, iron_sheet = { 1, { "", "", "", "copper_ore_hammer", "iron_ingot", "", "iron_ingot" }, keep = "copper_ore_hammer" }, golden_sheet = { 1, { "", "", "", "copper_ore_hammer", "gold_ingot", "", "gold_ingot" }, keep = "copper_ore_hammer" },
  cable = { 6, { "", "stone", "", "stone", "redstone", "stone", "", "stone" } },
  wired_modem = { 1, { "stone", "stone", "stone", "stone", "redstone", "stone", "stone", "stone", "stone" } },
  observer = { 1, { "cobblestone", "cobblestone", "cobblestone", "redstone", "redstone", "quartz", "cobblestone", "cobblestone", "cobblestone" } },
  peripheral_casing = { 1, { "iron_ingot", "iron_bars", "iron_ingot", "iron_bars", "redstone_block", "iron_bars", "iron_ingot", "iron_bars", "iron_ingot" } },
  geo_scanner = { 1, { "diamond", "wired_modem_full", "diamond", "diamond", "peripheral_casing", "diamond", "redstone_block", "observer", "redstone_block" } },
}
local OTHER = { "birch", "spruce", "jungle", "acacia", "dark_oak", "cherry", "mangrove" } -- wood that is only burned
for _, w in ipairs(OTHER) do R[w .. "_planks"] = { 4, { w .. "_log" } } end
local SMELT = { iron_ingot = "raw_iron", copper_ingot = "raw_copper", gold_ingot = "raw_gold", zinc_ingot = "raw_zinc", aluminum_ingot = "raw_aluminum", stone = "cobblestone", smooth_stone = "stone", glass = "sand", brass_ingot = "brass_dust", charcoal = "oak_log" }
local CLICK = { andesite_casing = { "oak_log", "andesite_alloy" }, brass_casing = { "oak_log", "brass_ingot" } } -- strips the log and clicks it
local MINED = { redstone = true, diamond = true, coal = true, prosperity_shard = true, inferium_essence = true, andesite = true, raw_iron = "iron_ingot", raw_copper = "copper_ingot", raw_gold = "gold_ingot", raw_zinc = "zinc_ingot", cobblestone = "cobblestone", raw_aluminum = "aluminum_ingot", dirt = true, sand = true, diorite = true, ochrum = true, asurine = true, crimsite = true, veridium = true }
local YOURS = { string = "spiders, or cobwebs in a mineshaft", quartz = "the Nether", sand = "a beach", gunpowder = "creepers" }
local JUNK = { cobblestone = 128, andesite = 320, raw_tin = 0, raw_lead = 0, raw_nickel = 0, raw_osmium = 0, raw_silver = 0, raw_uranium = 0, raw_platinum = 0, cinnabar = 0, fluorite = 0, cobbled_deepslate = 0, deepslate = 0, tuff = 0, granite = 0, diorite = 8, gravel = 32, dirt = 128, calcite = 0, flint = 8, oak_sapling = 64, darkstone = 0, clay_ball = 0, kivi = 0,
  poppy = 0, plum = 0, blackcurrant = 0, redcurrant = 0, whitecurrant = 0, elderberry = 0, nightshade = 0, stick = 64, apple = 8, raw_iron = 999, sand = 64,
  raw_copper = 192, raw_zinc = 128, raw_gold = 64, raw_aluminum = 64, raw_iridium = 0, lapis_lazuli = 0, sapphire = 0, ruby = 0, peridot = 0, sulfur = 0, fluorite_gem = 0, limestone = 0, smooth_basalt = 0, lilac = 0,
  birch_sapling = 0, birch_log = 64, seed = 0, wheat_seeds = 64 } -- above this it is thrown away, unless a list asks for more

-- ---- where it is. Home is 0, 0, 0; d: 0 = the way it looked at the start, 1 = right, 2 = back, 3 = left
local st = { x = 0, y = 0, z = 0, d = 0, h = nil, turn = nil, built = false, lane = 0, spots = {}, goal = 1, trips = 0, mined = {}, bare = {}, trees = {}, none = {}, wide = 0, dug = 0, lv = {} }
do
  local f = fs.exists(FILE) and fs.open(FILE, "r")
  if f then local t = textutils.unserialize(f.readAll() or "") f.close() if type(t) == "table" then for k, v in pairs(t) do st[k] = v end end end
end
local function save()
  local f = fs.open(FILE .. ".new", "w") if not f then return end
  f.write(textutils.serialize(st, { compact = true })) f.close()
  if fs.exists(FILE) then fs.delete(FILE) end
  fs.move(FILE .. ".new", FILE)
end
-- ---- reports: what it does, where it is and what it needs, as JSON to the address in the setting gatherer.report. Without that nothing is sent
local where = settings and settings.get("gatherer.report")
local seen = { list = "", need = {}, miss = {}, box = {}, last = -1e9, text = "", hot = "" } -- what it knew when it was at home
local URGENT = { "^Please put", "^I need fuel", "^My chests are full", "^Done:", "^Everything on", "^Waiting for my trees", "^Stopped:" }
local function report(text)
  if not where or not http then return end
  local t = os.epoch("utc") / 60000
  local hot = false
  if text then seen.text = text for _, p in ipairs(URGENT) do if text:find(p) then hot = true end end end
  if hot and text == seen.hot then hot = false end -- the same call for help only as often as everything else
  if t - seen.last < (hot and 0.5 or REPORT) and not (text and text:find("^Stopped:")) then return end
  if hot then seen.hot = text end
  seen.last = t
  local last = text and text:find("^Stopped:") and http.post -- waits for the answer: a program that ends takes its report with it
  local ok, sent = pcall(function()
    return (last or http.request){ url = where, method = "POST", headers = { Title = "Growth gatherer" }, body = textutils.serializeJSON({
      version = version, text = seen.text, list = seen.list, number = st.goal, lists = #GOALS, trips = st.trips, fuel = turtle.getFuelLevel(),
      right = st.x, up = st.y, forward = st.z, height = (st.h or 0) + st.y, need = seen.need, missing = seen.miss, chest = seen.box }) }
  end)
  if last and ok and sent then sent.close() return true end
end
local logText = ""
local function say(...)
  local t = table.concat({ ... }, " ")
  if t == logText then report(t) return end -- still the same: say so again every few minutes, or nobody hears that it is stuck
  logText = t
  print(t)
  report(t)
  local f = fs.open("gather.log", "a") if f then f.writeLine(os.day() .. "/" .. textutils.formatTime(os.time(), true) .. " " .. t) f.close() end
end
local halted = false -- it stopped by itself and said why
local function stop(t) halted = true say(t) error(t, 0) end
local DX, DZ = { [0] = 0, 1, 0, -1 }, { [0] = 1, 0, -1, 0 }

-- ---- areas that belong to something else, for example the factory. It flies over them and digs nothing there but its own shaft
local KEEP = {}
do
  local n = {}
  for k in tostring(KEEPOUT):gmatch("-?%d+") do n[#n + 1] = tonumber(k) end
  if #n % 4 ~= 0 then print("gatherer.keepout needs four numbers for every area: right,forward,right,forward") return end
  for i = 1, #n, 4 do KEEP[#KEEP + 1] = { math.min(n[i], n[i + 2]), math.min(n[i + 1], n[i + 3]), math.max(n[i], n[i + 2]), math.max(n[i + 1], n[i + 3]) } end
end
local function barred(x, y, z)
  if y < KEEPLOW or x >= -1 and x <= 3 and z >= -1 and z <= 1 then return false end -- its home and its shaft
  for _, k in ipairs(KEEP) do if x >= k[1] and x <= k[3] and z >= k[2] and z <= k[4] then return true end end
  return false
end
local function ahead() return barred(st.x + DX[st.d], st.y, st.z + DZ[st.d]) end

-- written down before it turns: a restart in between is found out by whichWay()
local function right() st.d = (st.d + 1) % 4 save() turtle.turnRight() end
local function left() st.d = (st.d + 3) % 4 save() turtle.turnLeft() end
local function face(d) local t = (d - st.d) % 4 if t == 3 then left() else for _ = 1, t do right() end end end

local function slots() local n = 0 for i = 1, 16 do if turtle.getItemCount(i) == 0 then n = n + 1 end end return n end
local function find(name) for i = 1, 16 do local q = turtle.getItemDetail(i) if q and short(q.name) == name then return i, q end end end
local function pick(name) local i = find(name) if i then turtle.select(i) return true end return false end

-- the pickaxe and the scanner take turns on the left side
local function tool(name)
  local q = turtle.getEquippedLeft and turtle.getEquippedLeft()
  if q and short(q.name) == name then return true end
  local i = find(name)
  if not i then return false end
  turtle.select(i)
  return turtle.equipLeft()
end

-- When the server stops while it turns, it can't know whether it did. A chest always looks at who placed it, so it puts one down for a moment and reads that.
local WORLD = { north = 0, east = 1, south = 2, west = 3 }
local function chestSide()
  if not pick("chest") then return end
  for _, w in ipairs{ { turtle.detectUp, turtle.digUp, turtle.placeUp, turtle.inspectUp, 1 }, { turtle.detectDown, turtle.digDown, turtle.placeDown, turtle.inspectDown, -1 } } do
    for _ = 1, 10 do if not w[1]() or barred(st.x, st.y + w[5], st.z) or not w[2]() then break end sleep(0.3) end
    if w[3]() then
      local ok, b = w[4]()
      w[2]()
      if ok and b.state and WORLD[b.state.facing or ""] then return WORLD[b.state.facing] end
    end
  end
end
local function whichWay() -- after every start
  if st.x == 0 and st.y == 0 and st.z == 0 then
    local function oven(side) return (peripheral.getType(side) or ""):find("furnace") end
    if oven("front") then st.d = 3 elseif oven("back") then st.d = 1 elseif oven("left") then st.d = 0 end
  elseif st.north then
    local w = chestSide()
    if w then
      local d = (w - st.north) % 4
      if d ~= st.d then say("I was looking the other way than I thought. Put right.") st.d = d end
    end
  end
  save()
end

local function home() return math.abs(st.x) + math.abs(st.y) + math.abs(st.z) end
local LOG = {}
local function keepWood(name) if name:find("_log$") then LOG[short(name)] = true end end
local PROTECT = { chest = true, furnace = true, spawner = true, computer = true }
local function digWith(inspect, dig, attack, leave)
  for _ = 1, 40 do
    local ok, b = inspect()
    if not ok or b.name == "minecraft:water" or b.name == "minecraft:lava" then return true end
    if PROTECT[short(b.name)] or b.name:find("turtle") then return false end
    if b.name == "minecraft:bedrock" or leave then return false end
    keepWood(b.name)
    if not dig() then if attack then attack() end sleep(0.3) local ok2, b2 = inspect() if ok2 and b2.name == b.name then return false end end
  end
  return false
end
local function moved(kind)
  if kind == "up" then st.y = st.y + 1 elseif kind == "down" then st.y = st.y - 1 else st.x, st.z = st.x + DX[st.d], st.z + DZ[st.d] end
  st.mv = nil save() report()
end
local function go(kind)
  local move, inspect, dig, attack
  if kind == "up" then move, inspect, dig, attack = turtle.up, turtle.inspectUp, turtle.digUp, turtle.attackUp
  elseif kind == "down" then move, inspect, dig, attack = turtle.down, turtle.inspectDown, turtle.digDown, turtle.attackDown
  else move, inspect, dig, attack = turtle.forward, turtle.inspect, turtle.dig, turtle.attack end
  if kind == "down" and st.h and st.y + st.h <= FLOOR then return false end
  local leave
  if kind then leave = barred(st.x, st.y + (kind == "up" and 1 or -1), st.z) else leave = ahead() end
  if turtle.getFuelLevel() == 0 then
    for i = 1, 16 do turtle.select(i) if turtle.refuel(1) then break end end
    if turtle.getFuelLevel() == 0 then stop("Out of fuel at " .. st.x .. " " .. st.y .. " " .. st.z .. " from home (right, up, forward).") end
  end
  for i = 1, 30 do
    -- written down before it moves: when the server stops in between, the fuel tells whether it did
    st.mv = { k = kind or "on", f = turtle.getFuelLevel() } save()
    if move() then moved(kind or "on") return true end
    st.mv = nil
    if not digWith(inspect, dig, attack, leave) then return false end
    if i > 2 then attack() sleep(0.2) end
  end
  return false
end
local function toY(y) while st.y < y do if not go("up") then return false end end while st.y > y do if not go("down") then return false end end return true end
-- on, and up over whatever stands in an area where it must not dig
local function hop()
  for _ = 1, 300 do
    if go() then return true end
    if not ahead() then return false end
    if not go("up") then -- there is something above it too: back until there is sky
      local d, free = st.d, false
      face((d + 2) % 4)
      for _ = 1, 24 do if not go() then break end if go("up") then free = true break end end
      face(d)
      if not free then return false end
    end
  end
  return false
end
local function toX(x) while st.x ~= x do face(st.x < x and 1 or 3) if not hop() then return false end end return true end
local function toZ(z) while st.z ~= z do face(st.z < z and 0 or 2) if not hop() then return false end end return true end
-- a way round a block it must not dig: up, higher every time, and across. Where it can't go up it steps aside first
local function to(x, y, z)
  for k = 1, 8 do
    if toY(y) and toX(x) and toZ(z) then return true end
    for _ = 1, k do
      if not go("up") then
        local d = st.d
        for _, t in ipairs{ 0, 1, 3, 2 } do face((d + t) % 4) if go() then break end end
      end
    end
    if not toX(x) then toZ(z) toX(x) end
    toZ(z)
  end
  return st.x == x and st.y == y and st.z == z
end

-- ---- home: chest in front, second chest behind, furnaces below and at the left, the way out is up. The shaft is 2 to the right
local SHAFT = 2
local function atHome() -- does it stand at home, whatever it remembers? Then it puts its position right
  local function is(side, what) return (peripheral.getType(side) or ""):find(what) ~= nil end
  for _ = 1, 4 do
    if peripheral.hasType("front", "minecraft:chest") and (is("left", "furnace") or is("bottom", "furnace") and not peripheral.hasType("back", "minecraft:chest")) then
      st.x, st.y, st.z, st.d, st.mv = 0, 0, 0, 0, nil save() say("Found home again") return true
    end
    turtle.turnRight()
  end
  return false
end
local function goHome()
  if home() == 0 then return true end
  tool("diamond_pickaxe")
  if st.y < 0 then
    -- back through its own shaft
    if not (toX(SHAFT) and toZ(0)) then to(SHAFT, st.y, 0) end
    toY(1)
  else toY(math.max(st.y, 1)) end
  toX(0) toZ(0) toY(0)
  if home() ~= 0 then to(0, 1, 0) toY(0) end
  if home() ~= 0 and st.built then -- a block beside it? Home is where the chest and the furnace are
    for _, p in ipairs{ { 0, 0 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
      toY(1) toX(p[1]) toZ(p[2])
      if not turtle.detectDown() and turtle.down() then
        if atHome() then return true end
        turtle.up()
      end
    end
  end
  if home() ~= 0 then stop("I can't get home. I am at " .. st.x .. " " .. st.y .. " " .. st.z .. " from it (right, up, forward).") end
  face(0)
  return true
end

local sides = { "front", "back" }
local function boxes() local o = {} for _, s in ipairs(sides) do if peripheral.hasType(s, "inventory") and not (peripheral.getType(s) or ""):find("furnace") then o[#o + 1] = s end end return o end
-- not at the right: its Crafting Table hides what stands there
local function ovens() local o = {} for _, s in ipairs{ "bottom", "left" } do if (peripheral.getType(s) or ""):find("furnace") then o[#o + 1] = s end end return o end
-- what is in it. For a moment after the world was loaded a chest does not answer: it waits for it
local function listOf(s)
  for _ = 1, 60 do
    local ok, l = pcall(peripheral.call, s, "list")
    if ok and l then return l end
    if not ok and l == "Terminated" then error(l, 0) end
    sleep(1)
  end
  error("The chest or furnace at my " .. s .. " does not answer", 0)
end
local function sizeOf(s) listOf(s) return peripheral.call(s, "size") or 27 end
local function stock()
  local c = {}
  for _, s in ipairs(boxes()) do for _, q in pairs(listOf(s)) do local n = short(q.name) c[n] = (c[n] or 0) + q.count end end
  for i = 1, 16 do local q = turtle.getItemDetail(i) if q then local n = short(q.name) c[n] = (c[n] or 0) + q.count end end
  return c
end
local function dropTo(s, n) if s == "front" then face(0) return turtle.drop(n) end face(2) local ok = turtle.drop(n) face(0) return ok end
local function want(n) -- as much as one of the lists asks for is never thrown away
  local k = (st.need or {})[n] or 0
  for _, g in ipairs(GOALS) do k = math.max(k, g[2][n] or 0) end
  return k
end
local function unload(keep)
  face(0)
  local have = stock()
  for i = 1, 16 do
    local q = turtle.getItemDetail(i)
    if q and not (keep and keep[short(q.name)]) then
      turtle.select(i)
      local n = short(q.name)
      if JUNK[n] and (have[n] or 0) - q.count >= math.max(JUNK[n], want(n)) then turtle.dropUp() have[n] = have[n] - q.count
      else for _, s in ipairs(boxes()) do if turtle.getItemCount(i) > 0 then dropTo(s) end end end
    end
  end
  turtle.select(1)
end
-- brings n of a thing out of the chests into a slot of the turtle
local function fetchOnce(name, n, slot)
  local got, held = 0, nil
  for _, s in ipairs(boxes()) do
    face(0)
    local b = peripheral.wrap(s)
    for i, q in pairs(listOf(s)) do
      if got < n and short(q.name) == name then
        -- the first slot is the only one a turtle can take from
        if i ~= 1 then
          local first = listOf(s)[1]
          if first then
            local size, l, free = sizeOf(s), listOf(s), nil
            for k = 2, size do -- onto the same things first, or the chest fills up with scraps
              if l[k] and l[k].name == first.name and l[k].count < 64 and k ~= i then b.pushItems(s, 1, 64, k) if not listOf(s)[1] then break end end
            end
            for k = 2, size do if not l[k] then free = k break end end
            if not listOf(s)[1] then -- all of it found a place
            elseif free then b.pushItems(s, 1, 64, free)
            else for _, s2 in ipairs(boxes()) do if s2 ~= s then b.pushItems(s2, 1, 64) end end end -- this chest is full: into the other one
            if listOf(s)[1] then -- both chests are full: hold it for a moment
              if s == "back" then face(2) end
              for k = 16, 1, -1 do if k ~= slot and turtle.getItemCount(k) == 0 then turtle.select(k) turtle.suck(64) held = k break end end
              face(0)
              if listOf(s)[1] then return got end
            end
          end
          b.pushItems(s, i, n - got, 1)
        end
        turtle.select(slot)
        if s == "back" then face(2) end
        local before = turtle.getItemCount(slot)
        turtle.suck(n - got)
        got = got + turtle.getItemCount(slot) - before
        face(0)
        if held then turtle.select(held) for _, s2 in ipairs(boxes()) do if turtle.getItemCount(held) > 0 then dropTo(s2) end end held = nil end
      end
    end
  end
  return got
end

local function fetch(name, n, slot)
  local got = 0
  for _ = 1, 4 do local k = got < n and fetchOnce(name, n - got, slot) or 0 got = got + k if k == 0 then break end end
  return got
end

-- throws out what is over the limits of JUNK, so that the chests never fill up with stone
local function merge() -- scraps of the same thing together
  for _, s in ipairs(boxes()) do
    local b, open = peripheral.wrap(s), {}
    local l = listOf(s)
    for i = 1, sizeOf(s) do
      local q = l[i]
      if q and q.count < 64 then
        local left = q.count
        while left > 0 and open[q.name] do
          local m = b.pushItems(s, i, 64, open[q.name])
          left = left - m
          if left > 0 then open[q.name] = nil end
        end
        if left > 0 then open[q.name] = i end
      end
    end
  end
end
local function roomy() -- is there a free slot at home?
  for _, s in ipairs(boxes()) do local n = 0 for _ in pairs(listOf(s)) do n = n + 1 end if n < sizeOf(s) then return true end end
  return #boxes() == 0
end
local function thin()
  local have = stock()
  for n, max in pairs(JUNK) do
    local over = (have[n] or 0) - math.max(max, want(n))
    while over > 0 do
      local k = fetch(n, math.min(64, over), 1)
      if k == 0 then break end
      turtle.select(1) turtle.dropUp()
      over = over - k
    end
  end
end

-- burns coal up to full, and wood when it is below must. make and wood come further down
local make, wood
local function refuel(full, must, stay)
  if full == FUEL_FULL and st.goal > 5 then full = FUEL_LATER end
  for _ = 1, 60 do
    local fuel, have, burn, k = turtle.getFuelLevel(), stock(), nil, 0
    if fuel >= full then return true end
    for _, n in ipairs{ "coal", "charcoal" } do if not burn and (have[n] or 0) > (fuel < must and 0 or 24) then burn, k = n, math.min(16, have[n], math.ceil((full - fuel) / 80)) end end
    if not burn then
      if fuel >= must then return true end
      for _, w in ipairs(OTHER) do
        if not burn and #boxes() > 0 then
          if (have[w .. "_log"] or 0) > 0 then make(w .. "_planks", math.min(64, (have[w .. "_planks"] or 0) + have[w .. "_log"] * 4)) have = stock() end
          if (have[w .. "_planks"] or 0) > 0 then burn, k = w .. "_planks", math.min(64, have[w .. "_planks"]) end
        end
      end
      if burn then
      elseif #boxes() == 0 then return false
      elseif (have.oak_planks or 0) >= 8 then burn, k = "oak_planks", math.min(64, have.oak_planks)
      elseif (have.oak_log or 0) >= 2 then if not make("oak_planks", math.min(64, have.oak_log * 4)) then return false end
      elseif stay or wood(24) < 2 then return false end
    end
    if burn then
      unload({})
      if fetch(burn, k, 1) == 0 then return false end
      turtle.select(1) turtle.refuel()
    end
  end
  return turtle.getFuelLevel() >= must
end

-- ---- making things
local function craft(name, times)
  local r = R[name]
  local per = math.min(times, r.keep and 1 or 16)
  while times > 0 do
    local k = math.min(per, times)
    unload({})
    if find("oak_log") or slots() < 16 then for i = 1, 16 do local q = turtle.getItemDetail(i) if q then return false, ("the chests are full (%d %s does not fit)"):format(q.count, short(q.name)) end end end
    for c = 1, 9 do
      local n = r[2][c]
      if n and n ~= "" then
        local slot = c + math.floor((c - 1) / 3)
        if fetch(n, k, slot) < k then unload({}) return false, "lost " .. n end
      end
    end
    turtle.select(16)
    if not turtle.craft then return false, "no Crafting Table on the turtle" end
    local ok, why = turtle.craft(k)
    unload({})
    if not ok then return false, name .. ": " .. tostring(why) end
    times = times - k
  end
  return true
end
local BURNS = { coal = 8, charcoal = 8, oak_planks = 1.5 } -- how many items one of them smelts
local function stoke(f, planks) -- fuel for what lies in this furnace. A slot with planks in it takes only planks
  local l = listOf(f)
  if not l[1] then return end
  local left = l[1].count - (l[2] and l[2].count * (BURNS[short(l[2].name)] or 1) or 0)
  for _, w in ipairs{ "coal", "charcoal", planks and "oak_planks" or nil } do
    for _, s in ipairs(boxes()) do
      for i, q in pairs(listOf(s)) do
        if left > 0 and short(q.name) == w then left = left - BURNS[w] * peripheral.call(s, "pushItems", f, i, math.ceil(left / BURNS[w]), 2) end
      end
    end
  end
end
local function smelt(name, n)
  local from, o = SMELT[name], ovens()
  if #o == 0 then return false, "no furnace" end
  unload({})
  local left = n
  while left > 0 do
    local put, half = 0, math.min(32, math.ceil(left / #o)) -- every furnace gets its share
    for _, f in ipairs(o) do
      local oven = peripheral.wrap(f)
      local l = listOf(f)
      if left - put > 0 and not l[1] then
        local k = math.min(half, left - put)
        for _, s in ipairs(boxes()) do
          local b = peripheral.wrap(s)
          for i, q in pairs(listOf(s)) do
            if k > 0 and short(q.name) == from then local m = b.pushItems(f, i, k, 1) k = k - m put = put + m end
          end
        end
      end
      stoke(f, true) -- also when it went out with something still in it
    end
    local work = false
    for _, f in ipairs(o) do local l = listOf(f) if l[1] and l[2] or l[3] then work = true end end
    if put == 0 and not work then return false, "nothing to smelt or no fuel for " .. name end
    local quiet, stuck = 0, false
    repeat
      sleep(2)
      local busy = false
      stuck = false
      quiet = quiet + 2
      for _, f in ipairs(o) do
        local l = listOf(f)
        if l[3] then
          local m = 0
          for _, s in ipairs(boxes()) do m = m + peripheral.call(f, "pushItems", s, 3) end
          if m > 0 then quiet = 0 else stuck = true end
        end
        if l[1] then busy = true if not l[2] and quiet > 20 then stoke(f, true) end end
      end
    until not busy or quiet > 60
    if quiet > 60 then return false, stuck and "the chests are full, the furnace can't unload" or "the furnace has no fuel" end
    sleep(1)
    for _, f in ipairs(o) do for _, s in ipairs(boxes()) do if listOf(f)[3] then peripheral.call(f, "pushItems", s, 3) end end end
    if put == 0 then return true end -- that was the rest of an earlier batch: count again
    left = left - put
  end
  return true
end
-- strips a log with an axe and clicks alloy or brass on it, above itself
local function click(name, n)
  local a, b = CLICK[name][1], CLICK[name][2]
  unload({})
  if fetch("diamond_axe", 1, 3) + fetch("stone_axe", 1, 3) + fetch("iron_axe", 1, 3) == 0 then return false, "an axe is missing" end
  tool("diamond_pickaxe")
  while n > 0 do
    local k = math.min(n, 32)
    fetch(a, k, 1) fetch(b, k, 2)
    for _ = 1, k do
      if turtle.detectUp() then turtle.digUp() end
      turtle.select(1) if not turtle.placeUp() then unload({}) return false, "no " .. a end
      if turtle.getItemCount(3) == 0 then turtle.digUp() unload({}) return false, "the axe broke" end
      turtle.select(3) turtle.placeUp()
      turtle.select(2) turtle.placeUp()
      turtle.select(4) turtle.digUp()
    end
    n = n - k
    for i = 4, 16 do if turtle.getItemCount(i) > 0 then turtle.select(i) for _, s in ipairs(boxes()) do dropTo(s) end end end
  end
  unload({})
  return true
end
R.stone_axe = { 1, { "cobblestone", "cobblestone", "", "cobblestone", "stick", "", "", "stick" } }

-- makes n of a thing. Returns false and the list of what has to be found first
local lacks
local function plan(name, n, have, steps, depth)
  local h = math.min(have[name] or 0, n)
  have[name] = (have[name] or 0) - h
  n = n - h
  if n <= 0 then return end
  if depth > 12 then lacks[name] = (lacks[name] or 0) + n return end
  if CLICK[name] then
    for _, i in ipairs(CLICK[name]) do plan(i, n, have, steps, depth + 1) end
    if (have.diamond_axe or 0) + (have.iron_axe or 0) == 0 then plan("stone_axe", math.ceil(n / 120), have, steps, depth + 1) end
    steps[#steps + 1] = { click, name, n }
  elseif SMELT[name] then plan(SMELT[name], n, have, steps, depth + 1) steps[#steps + 1] = { smelt, name, n }
  elseif R[name] then
    local r = R[name]
    local times, need = math.ceil(n / r[1]), {}
    for c = 1, 9 do local i = r[2][c] if i and i ~= "" then need[i] = (need[i] or 0) + 1 end end
    for i, k in pairs(need) do
      if i == r.keep then if (have[i] or 0) < 1 then plan(i, 1, have, steps, depth + 1) have[i] = (have[i] or 0) + 1 end
      else plan(i, k * times, have, steps, depth + 1) end
    end
    steps[#steps + 1] = { craft, name, times }
    have[name] = (have[name] or 0) + times * r[1] - n
  else lacks[name] = (lacks[name] or 0) + n end
end
make = function(name, n)
  lacks = {}
  local steps = {}
  plan(name, n, stock(), steps, 0)
  if next(lacks) then return false, lacks end
  for _, s in ipairs(steps) do
    say("Making " .. s[3] .. (s[1] == craft and " x " or " ") .. s[2])
    local ok, why = s[1](s[2], s[3])
    if not ok then say("Not made: " .. tostring(why)) return false, {} end
  end
  return true
end

local function compass() -- takes a chest along, for whichWay(). At home it learns once how a chest stands when it looks ahead
  unload({})
  if fetch("chest", 1, 3) == 0 and (not make("chest", 1) or fetch("chest", 1, 3) == 0) then return end
  if not st.north then face(0) st.north = chestSide() save() end
end

-- ---- wood: walks over the ground in growing squares and fells every trunk in its way
local function now() return os.epoch("utc") / 60000 end -- minutes. A state from before 0.5.9 has hours of the game: far in the past, so it looks right away
local function count1(name) local c = 0 for i = 1, 16 do local q = turtle.getItemDetail(i) if q and short(q.name) == name then c = c + q.count end end return c end
local function isLog(ok, b) return ok and b.name:find("_log$") ~= nil end
local function isLeaf(ok, b) return ok and b.name:find("_leaves$") ~= nil end
-- cuts the leaves around it: that is where saplings come from. Goes further in only while it has none
local function leaves()
  for _ = 1, 4 do
    if not ahead() and isLeaf(turtle.inspect()) then
      turtle.dig()
      if REPLANT and (count1("oak_sapling") < 2 or #st.trees < TREES and count1("oak_sapling") < 4) and turtle.getFuelLevel() > home() + 200 and slots() > 2 and go() then
        local function cut() if not ahead() and isLeaf(turtle.inspect()) then turtle.dig() end end
        cut() left() cut() right() right() cut()
        right() go() right() right()
      end
    end
    right()
  end
end
local function plant() -- it stands on the ground
  if not REPLANT or math.abs(st.x) < 4 and math.abs(st.z) < 4 or barred(st.x, 0, st.z) then return end -- not where its chests and its shaft are
  local t
  for _, q in ipairs(st.trees) do if q.x == st.x and q.z == st.z then t = q end end
  local y = st.y
  go("up")
  local ok = pick("oak_sapling") and turtle.placeDown()
  if not t and ok then t = { x = st.x, z = st.z } st.trees[#st.trees + 1] = t end
  if t and ok then t.y, t.at = y, now()
  elseif t then for i, q in ipairs(st.trees) do if q == t then table.remove(st.trees, i) break end end end -- no sapling: nothing grows here, so it does not come back for it
  save()
end
local function fell()
  -- the trunk is in front
  if not go() then return end
  while isLog(turtle.inspectUp()) do if not go("up") then break end end
  while true do
    leaves()
    local ok, b = turtle.inspectDown()
    if ok and not isLog(ok, b) and not isLeaf(ok, b) then break end
    if not go("down") then break end
  end
  plant()
end
local function visit(t) -- a tree it planted: in at the height of the third log, up, and down to the ground
  local y = t.y + 2
  if st.y < y then toY(y) end
  if not (toX(t.x) and toZ(t.z)) then to(t.x, t.y + 9, t.z) end
  if st.x ~= t.x or st.z ~= t.z then t.at = now() save() return end
  while isLog(turtle.inspectUp()) do if not go("up") then break end end
  while st.y > t.y do
    local ok, b = turtle.inspectDown()
    if ok and b.name:find("_sapling$") then t.at = now() - GROW * 0.7 save() return end
    if not go("down") then break end
    leaves()
  end
  if st.y == t.y then plant() else t.at = now() save() end
end
local function grove() -- plants the spare saplings around its home, five blocks apart
  if not REPLANT then return end
  local sites = {}
  local rows = #KEEP > 0 and math.floor(math.min(RANGE, 40) / 5) or 3 -- around the areas it must leave alone it has to go further out
  for a = -rows, rows do for b = -rows, rows do
    local x, z = a * 5, b * 5
    local free = (a ~= 0 or b ~= 0) and not barred(x, 0, z) and not st.bare[x .. "," .. z]
    for _, t in ipairs(st.trees) do if math.abs(t.x - x) < 4 and math.abs(t.z - z) < 4 then free = false end end
    if free then sites[#sites + 1] = { x, z } end
  end end
  while #sites > 0 and #st.trees < TREES and count1("oak_sapling") > 0 and turtle.getFuelLevel() > home() + 150 and slots() > 1 do
    local best, k = nil, 1e9
    for i, q in ipairs(sites) do
      local far = math.abs(q[1] - st.x) + math.abs(q[2] - st.z) + (math.abs(q[1]) + math.abs(q[2])) / 2
      if far < k then best, k = i, far end
    end
    local q = table.remove(sites, best)
    if st.y < 4 then toY(4) end
    local n = #st.trees
    if toX(q[1]) and toZ(q[2]) then
      while true do
        local ok, b = turtle.inspectDown()
        if ok and not isLog(ok, b) and not isLeaf(ok, b) and not b.name:find("grass$") and not b.name:find("fern") then break end
        if not go("down") then break end
      end
      plant()
    end
    if #st.trees == n then st.bare[q[1] .. "," .. q[2]] = true save() end -- nothing grows there
  end
end
local HOVER = 3 -- blocks above the ground while it looks for trees
local function soft(ok, b) return not ok or b.name:find("_leaves$") or b.name:find("grass$") or b.name:find("fern") or b.name:find("flower") or b.name:find("_log$") end
local function hover() -- down to the ground and up again
  for _ = 1, 40 do if soft(turtle.inspectDown()) then if not go("down") then break end else break end end
  for _ = 1, HOVER do go("up") end
end
local function around(deep) -- in the leaves: is there a trunk beside it, or (deep) one block further?
  local d = st.d
  for _, t in ipairs{ 0, 1, 3 } do
    face((d + t) % 4)
    if isLog(turtle.inspect()) then fell() hover() face(d) return true end
  end
  if deep then
    for _, t in ipairs{ 1, 3 } do
      face((d + t) % 4)
      if isLeaf(turtle.inspect()) and go() then
        if isLog(turtle.inspect()) then fell() hover() face(d) return true end
        face((d + t + 2) % 4) go()
      end
    end
  end
  face(d)
  return false
end
wood = function(n)
  if turtle.getFuelLevel() < 800 then refuel(800, 800, true) end
  tool("diamond_pickaxe")
  compass()
  if REPLANT then fetch("oak_sapling", 16, 2) end
  n = math.max(n, 24)
  if st.woodOut and now() - (type(st.woodOut) == "number" and st.woodOut or 0) >= AGAIN then -- trees may have grown there that are not on its list
    st.woodOut, st.woodAt, st.woodLeg, st.woodDir = nil, nil, nil, nil
    save()
  end
  local ripe = false
  for _, t in ipairs(st.trees) do if now() - (t.at or 0) >= GROW then ripe = true end end
  if st.woodOut and not ripe then return 0 end
  local far = st.woodAt and math.abs(st.woodAt[1]) + math.abs(st.woodAt[3]) or 0 -- the way to where it looks for the next tree
  if far > 0 and turtle.getFuelLevel() < far * 2 + 300 and now() - (st.nearAt or 0) >= GROW then -- too little fuel to go on out there: the trees next to its home first
    st.woodAt, st.woodLeg, st.woodDir, st.nearAt, far = nil, nil, nil, now(), 0
    save()
  end
  local near = turtle.getFuelLevel() < (far > 0 and far * 2 + 300 or 120) -- weak() brings it home in time
  if near and not ripe then return 0 end -- it would only burn its last fuel
  say("Looking for " .. n .. " logs")
  local start = (stock().oak_log or 0)
  local function got() local c = 0 for i = 1, 16 do local q = turtle.getItemDetail(i) if q and short(q.name) == "oak_log" then c = c + q.count end end return c end
  -- goes home in time, and burns some of what it cut only when it would not get there
  local function weak()
    while turtle.getFuelLevel() < home() + 80 do
      local i = find("coal") or find("charcoal")
      for _, w in ipairs(OTHER) do i = i or find(w .. "_log") end
      if not i then
        if got() >= 6 or turtle.getFuelLevel() < home() + 30 and got() > 1 then return true end -- at home it becomes planks, which burn four times as long
        i = find("oak_log")
        if not i then return turtle.getFuelLevel() < home() + 30 end
      end
      turtle.select(i) if not turtle.refuel(math.min(2, turtle.getItemCount(i))) then return true end
    end
    return false
  end
  for i = #st.trees, 1, -1 do if barred(st.trees[i].x, 0, st.trees[i].z) then table.remove(st.trees, i) end end
  -- first the trees it planted
  local all = {} for i, t in ipairs(st.trees) do all[i] = t end -- the list gets shorter on the way
  for _, t in ipairs(all) do
    if got() >= n or slots() <= 3 or weak() then break end
    if now() - (t.at or 0) >= GROW then visit(t) end
  end
  if got() >= n or st.woodOut or near or weak() then grove() toY(st.y + 3) goHome() unload({}) return (stock().oak_log or 0) - start end
  for _ = 1, HOVER do go("up") end
  local legs, d = st.woodLeg or 5, st.woodDir or 0
  if not st.woodAt then -- its first squares may lie in an area where it must not cut anything
    local k = 0
    local function inside(a) return barred(a, 0, a) and barred(a, 0, -a) and barred(-a, 0, a) and barred(-a, 0, -a) end
    while k * 5 + 5 < RANGE and inside(k * 5 + 5) do k = k + 1 end
    if k > 0 then legs, d, st.woodAt = k * 10 + 5, 0, { -k * 5, st.y, -k * 5 } end
  end
  if st.woodAt then to(st.woodAt[1], math.max(st.y, st.woodAt[2] + HOVER), st.woodAt[3]) hover() end
  local out, inLeaf = false, 0
  while got() < n and slots() > 2 and not out do
    for s = 1, legs do
      face(d)
      local ok, b = turtle.inspect()
      inLeaf = isLeaf(ok, b) and inLeaf + 1 or 0
      if ahead() then inLeaf = 0 if not hop() then out = true break end
      elseif isLog(ok, b) then fell() hover()
      elseif soft(ok, b) then go() if isLeaf(ok, b) and around(inLeaf == 2 or inLeaf == 3) then inLeaf = -2 end
      else for _ = 1, 24 do if not go("up") then break end if soft(turtle.inspect()) then break end end go() end
      if s % 8 == 0 then hover() end
      if got() >= n or slots() <= 2 or weak() then out = true break end
      if math.max(math.abs(st.x), math.abs(st.z)) > RANGE then break end
    end
    if out then break end
    if math.max(math.abs(st.x), math.abs(st.z)) > RANGE then say("No more trees within " .. RANGE .. " blocks") st.woodOut = now() break end
    d = (d + 1) % 4 legs = legs + (d % 2 == 0 and 5 or 0)
    st.woodLeg, st.woodDir, st.woodAt = legs, d, { st.x, st.y, st.z }
  end
  if count1("oak_sapling") > 0 and #st.trees < TREES then toY(st.y + 3) grove() end
  toY(st.y + 3) goHome() unload({})
  return (stock().oak_log or 0) - start
end

-- ---- mining
local wanted = {}
local sent = {} -- what this trip went out for: that is never junk, also when there is enough of it
local function tidyBag()
  for i = 1, 16 do local q = turtle.getItemDetail(i)
    if q then local n = short(q.name) if JUNK[n] and not sent[MINED[n] == true and n or MINED[n] or n] and not (n:find("^raw_") and JUNK[n] > 0) and not (n == "cobblestone" and (st.need or {}).cobblestone) then turtle.select(i) turtle.dropDown() end end
  end
  turtle.select(1)
end
local function count(block) local o = oreOf(block) if o then st.mined[o] = (st.mined[o] or 0) + 1 end end
local function full() if slots() > 1 then return false end tidyBag() return slots() < 3 end
local reserve = FUEL_MIN
local function low() return turtle.getFuelLevel() < home() + reserve end

local function took(block) -- counts it and stops looking once there is enough. Coal is always welcome
  count(block)
  local o = oreOf(block)
  if o and o ~= "coal" and wanted[o] then wanted[o] = wanted[o] - 1 if wanted[o] <= 0 then wanted[o] = nil end end
end
local function enough()
  for n, k in pairs(wanted) do
    if n ~= "cobblestone" and n ~= "coal" then return false end
    local c = 0 for i = 1, 16 do local q = turtle.getItemDetail(i) if q and short(q.name) == n then c = c + q.count end end
    if c < k then return false end
  end
  return true
end
local function look(depth) -- follows a vein without a scanner
  if depth > 24 then return end
  local function try(inspect, dig, ahead, back)
    local ok, b = inspect()
    if ok and wanted[oreOf(b.name) or ""] then took(b.name) if ahead() then look(depth + 1) back() end end
  end
  try(turtle.inspectUp, turtle.digUp, function() return go("up") end, function() go("down") end)
  try(turtle.inspectDown, turtle.digDown, function() return go("down") end, function() go("up") end)
  for _ = 1, 4 do
    try(turtle.inspect, turtle.dig, go, function() right() right() go() right() right() end)
    right()
  end
end
local function lane(y) -- one tunnel, sees what is above, below and in front. Every height has its own count
  st.lanes = st.lanes or {}
  local n = st.lanes[y] or 0
  st.lanes[y] = n + 1
  local off = (n % 2 == 0 and 1 or -1) * (math.floor(n / 2) * 2 + 1)
  if math.abs(off) > RANGE then st.lanes[y] = 0 return false, "all" end -- every tunnel at this height is dug: on to the next height
  if not toX(SHAFT + off) then return true end
  face(st.z > LANE / 2 and 2 or 0) -- out and back, so that it stays near home
  for _ = 1, LANE do
    for _, ins in ipairs{ turtle.inspect, turtle.inspectUp, turtle.inspectDown } do
      local ok, b = ins()
      if ok and wanted[oreOf(b.name) or ""] then
        local d = st.d look(0) face(d) break
      end
    end
    if full() or low() or enough() then return false end
    if math.abs(st.z + DZ[st.d]) > RANGE or not go() then break end
  end
  return true
end

local function heading() -- which way it looks in the world: from the chest in front of it at home
  if st.turn then return true end
  face(0)
  if not tool("geo_scanner") then return false end
  local s = peripheral.wrap("left")
  local list = (s.scanBlocks or s.scan)(1)
  for _ = 1, 10 do if list then break end sleep(1) list = (s.scanBlocks or s.scan)(1) end
  local back = peripheral.hasType("back", "inventory")
  for _, b in ipairs(list or {}) do
    if b.y == 0 and b.name:find("furnace") and math.abs(b.x) + math.abs(b.z) == 1 then -- the one at the left
      for t = 0, 3 do -- t: how often to turn (x east, z south) so that it fits
        local x, z = b.x, b.z
        for _ = 1, t do x, z = -z, x end
        if x == -1 and z == 0 then st.turn = t save() end
      end
    end
  end
  tool("diamond_pickaxe")
  return st.turn ~= nil
end
local function scan(high) -- high: it comes from above, so nothing under an area it must leave alone
  if not tool("geo_scanner") then return nil end
  local s, list, why = peripheral.wrap("left"), nil, nil
  for _ = 1, 12 do list, why = (s.scanBlocks or s.scan)(SCAN) if list then break end sleep(1) end
  tool("diamond_pickaxe")
  if not list then say("Scanner: " .. tostring(why)) return {} end
  local o = {}
  for _, b in ipairs(list) do
    local w = oreOf(b.name)
    if w and wanted[w] and st.y + b.y + st.h >= FLOOR then
      local x, z = b.x, b.z
      for _ = 1, st.turn do x, z = -z, x end
      if not barred(st.x + x, high and 0 or st.y + b.y, st.z - z) then o[#o + 1] = { x = st.x + x, y = st.y + b.y, z = st.z - z, w = w, n = b.name } end
    end
  end
  return o
end
local function hunt(y, from) -- with the scanner: straight to every ore. from: how far out it begins, so that dirt and sand do not come from under its trees
  local ring = from < 1 and { { 0, 0 } } or {}
  for r = math.max(1, from), math.floor(RANGE / 16) do -- once around, not to and fro
    for b = -r, r do ring[#ring + 1] = { -r * 16, b * 16 } end
    for a = -r + 1, r do ring[#ring + 1] = { a * 16, r * 16 } end
    for b = r - 1, -r, -1 do ring[#ring + 1] = { r * 16, b * 16 } end
    for a = r - 1, -r + 1, -1 do ring[#ring + 1] = { a * 16, -r * 16 } end
  end
  for i, p in ipairs(ring) do
    local key = y .. ":" .. i
    local bad = false
    for w in pairs(wanted) do if not (st.bare[key] or {})[w] then bad = true end end
    if bad and #KEEP > 0 then -- nothing to dig anywhere around it?
      local all, x, z = true, SHAFT + p[1], p[2]
      for _, q in ipairs{ { 0, 0 }, { SCAN, SCAN }, { SCAN, -SCAN }, { -SCAN, SCAN }, { -SCAN, -SCAN } } do if not barred(x + q[1], y > -4 and 0 or y - SCAN, z + q[2]) then all = false end end
      if all then bad = false end
    end
    if bad then
      if y > -4 and st.y < 6 then toY(6) end
      if not (y > -4 and (toX(SHAFT + p[1]) and toZ(p[2]) and (toY(y) or true)) or to(SHAFT + p[1], y, p[2])) then st.bare[key] = {} for w in pairs(wanted) do st.bare[key][w] = true end
      else
        local list = scan(y > -4) or {}
        while #list > 0 do
          local best, bi = 1e9, nil
          for k, q in ipairs(list) do local c = math.abs(q.x - st.x) + math.abs(q.y - st.y) + math.abs(q.z - st.z) if c < best then best, bi = c, k end end
          local q = table.remove(list, bi)
          if wanted[q.w] then
            count(q.n) to(q.x, q.y, q.z)
            local all = true
            for w, n in pairs(wanted) do
              local c = 0 for s = 1, 16 do local d = turtle.getItemDetail(s) if d then local nm = short(d.name) if nm == w or MINED[nm] == w then c = c + d.count end end end
              if c < n then all = false elseif q.w == w then wanted[w] = nil end
            end
            if all or not next(wanted) then return true end
          end
          if full() or low() then return false end
        end
        st.bare[key] = st.bare[key] or {}
        for w in pairs(wanted) do st.bare[key][w] = true end
        save()
      end
      if full() or low() then return false end
    end
  end
  return true, "all"
end

-- an ore that is used up at one height is looked for higher, then deeper. false: there is none left within RANGE
local BASE, STEPS = {}, { 0, 16, 32, 48, -16, -32, -48, -64 }
for n, y in pairs(LEVEL) do BASE[n] = y end
local function height(n) -- the height of the step it is at, nil when that is above the ground or in the bedrock
  local y = math.min(BASE[n], st.h - 10) + STEPS[st.lv[n] or 1]
  return y <= st.h - 10 and y >= -58 and y or nil
end
local function nextHeight(n)
  if not BASE[n] or PLAIN[n] then return false end
  repeat st.lv[n] = (st.lv[n] or 1) + 1 until not STEPS[st.lv[n]] or height(n)
  if not STEPS[st.lv[n]] then st.lv[n] = nil return false end
  LEVEL[n] = height(n)
  return true
end
local function mine(list)
  for n in pairs(st.lv) do if BASE[n] and height(n) then LEVEL[n] = height(n) end end
  wanted = {}
  local top, y, best = nil, nil, 0
  for n, k in pairs(list) do wanted[n] = k end
  for n, k in pairs(wanted) do if (LEVEL[n] and k > best) then best, top, y = k, n, LEVEL[n] end end
  if wanted.diamond and wanted.redstone then top, y = "redstone", LEVEL.redstone end
  if wanted.coal and turtle.getFuelLevel() < FUEL_FULL / 2 then top, y = "coal", LEVEL.coal end -- fuel first
  local top_ = PLAIN[top] and (y or 0) >= st.h - 10 -- dirt and sand: right at the surface
  y = top_ and math.min(y - st.h, -1) or math.min(y or 14, st.h - 10) - st.h
  if find("geo_scanner") or (stock().geo_scanner or 0) > 0 then -- it goes straight for what lies here. The rest gets its own trip
    for n in pairs(wanted) do if n ~= top and (top_ or math.min(LEVEL[n] or 14, st.h - 10) - st.h - y > 24 or y - (math.min(LEVEL[n] or 14, st.h - 10) - st.h) > 24 or PLAIN[n] and (LEVEL[n] or 0) > st.h) then wanted[n] = nil end end
  end
  sent = {} for n in pairs(wanted) do sent[n] = true end
  st.last = {} for n in pairs(wanted) do if not top or n == top then st.last[n] = true end end -- only what this height was chosen for can be used up here
  local names = {} for n, k in pairs(wanted) do names[#names + 1] = k .. " " .. n end
  st.trips = st.trips + 1
  -- a trip for coal brings its own fuel: it also goes with little, and comes home with less
  local poor = top == "coal" and turtle.getFuelLevel() < math.abs(y) * 2 + FUEL_MIN + FUEL_TRIP and (stock().coal or 0) + (stock().charcoal or 0) == 0
  reserve = poor and 100 or FUEL_MIN
  if not refuel(FUEL_FULL, math.abs(y) * 2 + (poor and 300 or FUEL_MIN + FUEL_TRIP)) then return false, "fuel" end
  local have = stock()
  compass()
  unload({ geo_scanner = true, diamond_pickaxe = true, chest = true })
  if (have.geo_scanner or 0) > 0 and not find("geo_scanner") then fetch("geo_scanner", 1, 1) end
  local scanner = find("geo_scanner") and heading()
  tool("diamond_pickaxe")
  say("Trip " .. st.trips .. (scanner and " with the scanner" or "") .. " to height " .. (y + st.h) .. " for " .. table.concat(names, ", "))
  go("up") toX(SHAFT) if not (scanner and top_) then toY(y) end
  local why
  if scanner then local _, w = hunt(y, top_ and 2 or 0) why = w
  else
    for _ = 1, 40 do
      local on, w = lane(y)
      if not on then why = w break end
      if full() or low() then break end
      toY(y)
    end
  end
  goHome() unload({})
  return true, why
end

-- ---- the first minutes
local function build()
  if st.built then return end
  while turtle.suckDown() do end -- stopped in the middle of its first chest: its things are still in the hole
  for i = 1, 16 do local q = turtle.getItemDetail(i) if q and (short(q.name) == "coal" or short(q.name) == "charcoal") and turtle.getFuelLevel() < 1000 then turtle.select(i) turtle.refuel() end end
  tool("diamond_pickaxe")
  if (stock().oak_log or 0) < 8 then
    local ok, b = turtle.inspect()
    if ok and b.name:find("_log$") then
      fell() toY(math.max(st.y, 1)) goHome()
    end
    if (stock().oak_log or 0) < 8 then wood(12) end
  end
  if turtle.detect() and not peripheral.hasType("front", "inventory") then turtle.dig() end
  if not pick("chest") then
    local logs = find("oak_log")
    if not logs then stop("I found no oak. Put me in front of an oak tree and start again.") end
    face(0)
    -- crafting needs an empty turtle: everything else waits in a hole below it. Thrown upwards, some of it would fall beside the turtle and be lost
    if turtle.detectDown() then turtle.digDown() end
    if go("down") then
      for d = 0, 3 do face(d) if not turtle.detect() and (pick("dirt") or pick("cobblestone")) then turtle.place() end end
      if not turtle.detectDown() and (pick("dirt") or pick("cobblestone")) then turtle.placeDown() end
      go("up") face(0)
    end
    logs = find("oak_log")
    for i = 1, 16 do if i ~= logs and turtle.getItemCount(i) > 0 then turtle.select(i) turtle.dropDown() end end
    turtle.select(logs) local extra = turtle.getItemCount() - 4 if extra > 0 then turtle.dropDown(extra) end
    turtle.transferTo(1) turtle.select(1) turtle.craft(4)
    -- 16 planks in slot 1: a chest needs 8
    for _, s in ipairs{ 2, 3, 5, 7, 9, 10, 11 } do turtle.select(1) turtle.transferTo(s, 1) end
    turtle.select(1) turtle.transferTo(16, turtle.getItemCount(1) - 1)
    turtle.select(16) turtle.dropDown()
    turtle.select(4) turtle.craft(1)
  end
  if not pick("chest") then stop("I could not make a chest.") end
  if not turtle.place() then stop("There is no room for a chest in front of me.") end
  for _ = 1, 20 do if peripheral.hasType("front", "inventory") then break end sleep(0.1) end -- a moment until the computer sees its chest
  repeat
    while turtle.suckDown() do end
    unload({})
  until not turtle.suckDown()
  unload({})
  st.built = true save()
end
local function furnish() -- second chest and the furnaces, as soon as they are there
  local have = stock()
  if not peripheral.hasType("back", "inventory") and (have.chest or 0) > 0 then
    unload({}) if fetch("chest", 1, 1) > 0 then face(2) if turtle.detect() then turtle.dig() end pick("chest") turtle.place() face(0) say("Second chest stands") end
  end
  have = stock()
  if st.wide < 2 and #boxes() == 2 and (have.chest or 0) > 0 then -- a second half for each chest
    unload({}) if fetch("chest", 1, 1) > 0 then
      tool("diamond_pickaxe")
      toX(1) face(st.wide == 0 and 0 or 2) if turtle.detect() then turtle.dig() end
      pick("chest") turtle.place() st.wide = st.wide + 1 goHome() say("Bigger chest")
    end
  end
  have = stock()
  if #ovens() < 2 and (have.furnace or 0) > 0 then
    unload({}) if fetch("furnace", 1, 1) > 0 then
      if not (peripheral.getType("bottom") or ""):find("furnace") then tool("diamond_pickaxe") if turtle.detectDown() then turtle.digDown() end pick("furnace") turtle.placeDown()
      else face(3) if turtle.detect() then turtle.dig() end pick("furnace") turtle.place() face(0) end
      say("Furnace stands")
    end
  end
  unload({})
end

-- stone: a tunnel under its home, three blocks high. The first few come from the sides of the shaft
local function stone(n)
  refuel(500, 250, true)
  if turtle.getFuelLevel() < 80 then return false end
  say("Digging " .. n .. " cobblestone")
  unload({}) tool("diamond_pickaxe")
  toY(1) toX(SHAFT)
  local function side() local ok, b = turtle.inspect() if ok and (b.name == "minecraft:stone" or b.name == "minecraft:cobblestone") then if not ahead() then turtle.dig() end end end
  local function more() return count1("cobblestone") < n and slots() > 2 and turtle.getFuelLevel() > home() + 60 end
  local k = st.dug
  local y = n <= 24 and -30 or -10 - math.floor(k / 4) * 4
  while more() and st.y > y do
    if not go("down") then break end
    if n <= 24 then for _ = 1, 4 do side() right() end end
  end
  if more() then
    st.dug = k + 1
    face(k % 4)
    for _ = 1, 40 do
      if not more() or math.max(math.abs(st.x), math.abs(st.z)) > RANGE or not go() then break end
      turtle.digUp() turtle.digDown()
      if slots() < 3 then tidyBag() end
    end
  end
  local got = count1("cobblestone")
  goHome() unload({})
  return got > 0
end
-- fills the furnaces before it goes away, and empties them
local function bank(steps)
  for _, f in ipairs(ovens()) do
    local l = listOf(f)
    if l[3] then for _, b in ipairs(boxes()) do pcall(peripheral.call, f, "pushItems", b, 3) end end
    if not l[1] then
      for _, q in ipairs(steps) do
        if q[1] == smelt and (q[3] or 0) > 0 then
          local from, k = SMELT[q[2]], math.min(64, q[3])
          for _, b in ipairs(boxes()) do for i, it in pairs(listOf(b)) do
            if k > 0 and short(it.name) == from then local m = peripheral.call(b, "pushItems", f, i, k, 1) k = k - m q[3] = q[3] - m end
          end end
          if listOf(f)[1] then break end
        end
      end
    end
    stoke(f)
  end
end

-- ---- what is still missing for the list it works on
local yours = {}
local function missing(list)
  lacks = {}
  local have, steps = stock(), {}
  local later = st.wait and GOALS[st.goal + 1] -- a list that only waits for you keeps what is there for it
  if later and later[2] ~= list then for n, k in pairs(later[2]) do have[n] = math.max(0, (have[n] or 0) - k) end end
  for n, k in pairs(list) do
    if n == "chest" and st.goal == 1 then k = k - #boxes() - st.wide elseif n == "furnace" and st.goal == 1 then k = k - #ovens() elseif n == "coal" then k = k - (have.charcoal or 0) elseif n == "charcoal" and #ovens() == 0 then k = 0 end
    if k > 0 then plan(n, k, have, steps, 0) end
  end
  return lacks, steps
end
local function back() -- you brought what the list before was waiting for: that one first again
  if not st.wait or not GOALS[st.goal + 1] then st.wait = nil return end
  local have = stock()
  for n, k in pairs(st.wait) do if (have[n] or 0) < k then return end end
  GOALS[st.goal], GOALS[st.goal + 1] = GOALS[st.goal + 1], GOALS[st.goal]
  st.order = {} for i, g in ipairs(GOALS) do st.order[i] = g[1] end
  st.wait = nil save() say("Thank you. Back to: " .. GOALS[st.goal][1])
end
local function round()
  face(0)
  for _ = 1, 30 do -- a moment after the world was loaded they are not there yet
    if not st.built or peripheral.hasType("front", "inventory") and (st.wide < 2 or peripheral.hasType("back", "inventory")) then break end
    sleep(1)
  end
  if st.built and not peripheral.hasType("front", "inventory") then -- better to say so than to wander about
    st.x, st.y, st.z, st.d, st.mv = 0, 0, 0, 0, nil save()
    stop("I lost my way, my chest is not in front of me. Please break me, put me back at my place, looking at the first chest, and start me again.")
  end
  back()
  local g = GOALS[st.goal]
  if not g then return false end
  furnish()
  merge()
  thin()
  if not roomy() then say("My chests are full: please take out what you need") sleep(30) if not roomy() then return true end end
  bank({})
  local lack, steps = missing(g[2])
  yours = {}
  local s = stock()
  seen.list, seen.miss = g[1], lack
  local all = {} for n, k in pairs(s) do all[#all + 1] = { n, k } end
  table.sort(all, function(a, b) return a[2] > b[2] end)
  seen.box = {} for i = 1, math.min(#all, 50) do seen.box[all[i][1]] = all[i][2] end -- a report stays under 4 kB
  report()
  if (s.coal or 0) + (s.charcoal or 0) < 12 then -- or the furnaces stay cold: charcoal from its own trees, coal only when there is no wood
    if #ovens() > 0 then
      if (s.oak_log or 0) < 24 and wood(32) > 0 then return true end
      if (stock().oak_log or 0) >= 12 and make("oak_planks", 12) and make("charcoal", math.min(16, stock().oak_log)) then return true end
    end
    lack.coal = math.max(lack.coal or 0, 48)
  end
  if st.needFor ~= g[1] then st.need, st.needFor = {}, g[1] end -- until the list is done, what it has gathered enough of is not thrown away either
  for n, k in pairs(lack) do st.need[n] = k + (s[n] or 0) end -- all it wants to have, not only what is missing: the rest may be thrown away
  local dig, log = {}, 0
  for n, k in pairs(lack) do
    if n == "oak_log" then log = k
    elseif MINED[n] and not st.none[n] and not st.none[MINED[n]] and (not PLAIN[n] or n == "andesite" or (s.geo_scanner or 0) > 0) then dig[type(MINED[n]) == "string" and MINED[n] or n] = k
    else yours[n] = k end
  end
  if next(lack) == nil and #steps == 0 then say("Done: " .. g[1]) st.goal, st.wait = st.goal + 1, nil save() return true end
  -- first what can be made now
  local did = false
  local later = st.wait and GOALS[st.goal + 1] -- what is kept for the waiting list does not count here either
  for n, k in pairs(g[2]) do
    if later then k = k + (later[2][n] or 0) end
    if n == "chest" and st.goal == 1 then k = k - #boxes() - st.wide elseif n == "furnace" and st.goal == 1 then k = k - #ovens() elseif n == "charcoal" and #ovens() == 0 then k = 0 end
    if k > 0 and (stock()[n] or 0) < k then
      local ok = make(n, k)
      if ok then did = true
      else -- a part of it
        local h = stock()[n] or 0
        for _, p in ipairs{ 32, 8, 1 } do if not did and h + p < k and make(n, h + p) then did = true end end
      end
    end
  end
  if did then return true end
  if next(dig) or log > 0 then bank(steps) end
  if (dig.cobblestone or 0) > 0 and stone(math.min(dig.cobblestone, 128)) then return true end
  if log > 0 and wood(math.min(log, 192)) > 0 then return true end
  if log > 0 and not next(dig) then say(turtle.getFuelLevel() < 100 and "I need fuel: coal or charcoal into the chest" or "Waiting for my trees to grow") sleep(60) end
  if dig.cobblestone then dig.andesite = dig.andesite or 1 end
  if dig.coal then dig.coal = dig.coal + 64 end -- some for the way, or it goes again for the last few
  if next(dig) then
    local ok, why = mine(dig)
    if not ok then say("I need fuel: coal or charcoal into the chest") yours.coal = 16 sleep(20) end
    if why == "all" then
      for n in pairs(st.last) do
        local at = LEVEL[n]
        if nextHeight(n) then say("No more " .. n:gsub("_", " ") .. " at height " .. at .. " within " .. RANGE .. " blocks. Next: height " .. LEVEL[n])
        else st.none[n] = true say("No more " .. n:gsub("_", " ") .. " within " .. RANGE .. " blocks. Raise RANGE, move me, or put it into my chest") end
      end
      save()
    end
    return true
  end
  seen.need = yours
  if next(yours) then
    local t = {} for n, k in pairs(yours) do t[#t + 1] = k .. " " .. n:gsub("_", " ") .. (YOURS[n] and (" (" .. YOURS[n] .. ")") or "") end
    say("Please put into my chest: " .. table.concat(t, ", "))
    -- the next list can start meanwhile
    if st.goal < #GOALS and not st.wait then
      local keep = st.goal
      st.goal = keep + 1
      local l2 = missing(GOALS[st.goal][2])
      local can = false for n in pairs(l2) do if MINED[n] or n == "oak_log" then can = true end end
      if can then
        GOALS[st.goal], GOALS[keep] = GOALS[keep], GOALS[st.goal]
        st.goal, st.order = keep, {}
        for i, g2 in ipairs(GOALS) do st.order[i] = g2[1] end
        st.wait = {} for n, k in pairs(yours) do st.wait[n] = k + (s[n] or 0) end
        save() return true
      end
      st.goal = keep
    end
    sleep(30)
  end
  return true
end

-- ---- start
if args[1] == "status" then
  print("Growth gatherer " .. version .. ", list " .. tostring((GOALS[st.goal] or { "finished" })[1]) .. ", trips " .. st.trips)
  for n, k in pairs(st.mined) do print(k .. " " .. n .. " ore") end
  return
end
if not st.h then
  local h = tonumber(args[1])
  while not h do write("Which height am I at? (the second number of F3) ") h = tonumber(read()) end
  st.h = h save()
end
if st.order then -- a list that waits for you was moved back: keep it so after a restart
  local by = {} for _, g in ipairs(GOALS) do by[g[1]] = g end
  local o = {} for _, n in ipairs(st.order) do if by[n] then o[#o + 1] = by[n] by[n] = nil end end
  for _, g in ipairs(GOALS) do if by[g[1]] then o[#o + 1] = g end end
  GOALS = o
end
say("Growth gatherer " .. version)
if RANGE ~= st.range then
  if RANGE > (st.range or 0) then st.none, st.lv, st.woodOut = {}, {}, nil end -- it may go further now: look again for what it had given up on
  st.range = RANGE save()
end
local function settle() if st.mv then if turtle.getFuelLevel() == st.mv.f - 1 then moved(st.mv.k) else st.mv = nil save() end end end
settle()
if home() == 0 or not st.built or not atHome() then whichWay() end -- you may have brought it home by hand
local ok, why
local tries, t = 0, now()
while true do
  ok, why = pcall(function()
    if home() ~= 0 then goHome() end
    build()
    while round() do sleep(0.2) end
  end)
  if now() - t > 10 then tries = 0 end -- it went well for a while
  tries, t = tries + 1, now()
  if ok or halted or why == "Terminated" or tries > 5 then break end
  say("Something went wrong, I try again in a minute: " .. tostring(why))
  sleep(60)
  settle()
end
if not ok then
  for _ = 1, 3 do if not where or not http or report("Stopped: " .. tostring(why)) then break end sleep(5) end
  error(why, 0)
end
say("Everything on the lists is in the chests.")
