-- BUOK Metro factory. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/factory.lua
-- Shows every machine of the floor plan on one monitor with what it makes per minute,
-- switches them on and off, and keeps the power from being overloaded. How to use it: docs/scripts.md
local version = "0.3.0"

-- Settings you can change
local SCALE = 0.5   -- text size on the monitor
local IDLE = 120    -- seconds without ingredients before a machine goes to sleep
local FIRST = { "Fast Alternators", "Oak Log", "Charcoal" } -- these get power first, then the list below in order
local KEEP = { ["Fast Alternators"] = true }                -- "Stop all" leaves these on: they run the storage
local WINDOW = 15   -- seconds it counts a group of machines before it goes on to the next group
local GROUP = 12    -- machines in a group. It looks at them every tick, so more of them cost the server more
local FILE = ".factory" -- remembers the connections, what you switched off, and the loads it measured
local FULL, ROOM = 0.5, 0.3 -- when the vault is this full, only the machines the 64k disks need go on running,
                            -- until a new disk is in a Disk Drive or the vault is down to ROOM. FULL = 2 switches this off
local STUCK = 0.95          -- this full, everything but the power waits, so the disk orders can finish from what is there
-- The machines the 64k disks need. The new disks are what makes room, so these never stop for a full storage
local DISKS = { ["Crushed Iron"] = true, ["Crimsite"] = true, ["Red Wool"] = true, ["Iron Nugget"] = true, ["String"] = true, ["Cobblestone"] = true, ["Slime Essence"] = true, ["Sand"] = true, ["Nether Quartz"] = true, ["Diorite"] = true, ["Gravel"] = true, ["Glass"] = true, ["Basic Processor"] = true, ["Crushed Gold"] = true, ["Slimeball"] = true, ["Gold Ingot"] = true, ["Silicon"] = true, ["Improved Proc."] = true, ["Advanced Proc."] = true, ["Ochrum"] = true, ["Lava"] = true, ["Diamond"] = true, ["Redstone Essence"] = true }
local FIRSTS = {}
for _, name in ipairs(FIRST) do FIRSTS[name] = true end -- the power comes first, also when the storage is full

-- The machines, in the order you walk past them: floor by floor, row by row, left to right.
-- Change the list if your floors are different.
-- { floor, name, what it works on, what it makes, chests with a modem, side of the relay that faces the clutch, power in SU, times, arm }
-- A machine that names nothing to work on never goes to sleep. The power is a first guess, the program measures it.
-- Without a side there is no relay: that machine can't be switched off. times: how many blocks like the one with the modem the plot has
-- arm: true for a farm that hands over through a Portable Storage Interface
local MACHINES = {
  { 1, "Sugar Cane", nil, "minecraft:sugar_cane", 1, "left", 256, nil, true },
  { 1, "Oak Log", nil, "minecraft:oak_log", 1, "left", 64, nil, true },
  { 1, "Crushed Iron", "create:crimsite", "create:crushed_raw_iron", 2, "left", 1024 },
  { 1, "Crushed Zinc", "create:asurine", "create:crushed_raw_zinc", 2, "left", 1024 },
  { 1, "Stripped Oak Log", "minecraft:oak_log", "minecraft:stripped_oak_log", 2, "left", 256 },
  { 1, "Crimsite", nil, "create:crimsite", 1, nil, 0, 4 },
  { 1, "Red Wool", nil, "minecraft:red_wool", 3, "left", 768 },
  { 1, "Oak Planks", "minecraft:stripped_oak_log", "minecraft:oak_planks", 2, "left", 256 },
  { 1, "Iron Nugget", "create:crushed_raw_iron", "minecraft:iron_nugget", 2, "right", 384 },
  { 1, "Slime Essence", nil, "mysticalagriculture:slime_essence", 1, "left", 256, nil, true },
  { 1, "String", "minecraft:red_wool", "minecraft:string", 2, "left", 256 },
  { 1, "Cobblestone", nil, "minecraft:cobblestone", 1, nil, 0, 4 },
  { 1, "Stone", nil, "minecraft:stone", 1, nil, 0, 4 },
  { 1, "Asurine", nil, "create:asurine", 1, nil, 0, 4 },
  { 1, "Smooth Stone", "minecraft:stone", "minecraft:smooth_stone", 2, "right", 384 },
  { 1, "Gunpowder", "create:crushed_raw_zinc", "minecraft:gunpowder", 2, "right", 384 },
  { 1, "Stone Bricks", "minecraft:stone", "minecraft:stone_bricks", 2, "left", 256 },
  { 2, "Inferium Essence", nil, "mysticalagriculture:inferium_essence", 1, "left", 256, nil, true },
  { 2, "Sand", "minecraft:gravel", "minecraft:sand", 2, "left", 1024 },
  { 2, "Crushed Copper", "create:veridium", "create:crushed_raw_copper", 2, "left", 1024 },
  { 2, "Nether Quartz", "minecraft:diorite", "minecraft:quartz", 2, "left", 1024 },
  { 2, "Gravel", "minecraft:cobblestone", "minecraft:gravel", 2, "left", 256 },
  { 2, "Andesite Alloy", "minecraft:andesite", "create:andesite_alloy", 2, "left", 256 },
  { 2, "Andesite", nil, "minecraft:andesite", 1, nil, 0, 4 },
  { 2, "Iron Sheet", "minecraft:iron_ingot", "create:iron_sheet", 2, "left", 512 },
  { 2, "Kelp", nil, "minecraft:kelp", 1, "left", 256, nil, true },
  { 2, "Shaft", "create:andesite_alloy", "create:shaft", 2, "left", 256 },
  { 2, "Wood Essence", nil, "mysticalagriculture:wood_essence", 1, "left", 256, nil, true },
  { 2, "Charcoal", "minecraft:oak_log", "minecraft:charcoal", 2, "right", 384 },
  { 2, "Golden Sheet", "minecraft:gold_ingot", "create:golden_sheet", 2, "left", 512 },
  { 2, "Netherrack", nil, "minecraft:netherrack", 1, nil, 0, 4 },
  { 2, "Veridium", nil, "create:veridium", 1, nil, 0, 4 },
  { 2, "Glass", "minecraft:sand", "minecraft:glass", 2, "right", 384 },
  { 2, "Dried Kelp", "minecraft:kelp", "minecraft:dried_kelp", 2, "right", 384 },
  { 2, "Andesite Casing", "minecraft:stripped_oak_log", "create:andesite_casing", 2, "left", 256 },
  { 2, "Copper Ingot", "create:crushed_raw_copper", "minecraft:copper_ingot", 2, "right", 384 },
  { 2, "Paper", "minecraft:sugar_cane", "minecraft:paper", 2, "left", 512 },
  { 2, "Diorite", nil, "minecraft:diorite", 1, nil, 0, 4 },
  { 3, "Fast Alternators", nil, nil, 0, "left", 32768 },
  { 3, "Crushed Gold", "create:ochrum", "create:crushed_raw_gold", 2, "left", 1024 },
  { 3, "Slimeball", nil, "minecraft:slime_ball", 1, "left", 1536 },
  { 3, "Zinc Ingot", "create:crushed_raw_zinc", "create:zinc_ingot", 2, "right", 384 },
  { 3, "Brass Ingot", "minecraft:copper_ingot", "create:brass_ingot", 2, "left", 512 },
  { 3, "Rose Quartz", "create:rose_quartz", "create:polished_rose_quartz", 2, "left", 256 },
  { 3, "Copper Sheet", "minecraft:copper_ingot", "create:copper_sheet", 2, "left", 512 },
  { 3, "Brass Sheet", "create:brass_ingot", "create:brass_sheet", 2, "left", 512 },
  { 3, "Brass Casing", "minecraft:stripped_oak_log", "create:brass_casing", 2, "left", 256 },
  { 3, "Obsidian", nil, "minecraft:obsidian", 1, nil, 0, 1 },
  { 3, "Powdered Obsidian", "minecraft:obsidian", "create:powdered_obsidian", 2, "left", 1024 },
  { 3, "Train Casing", "create:brass_casing", "create:railway_casing", 2, "left", 256 },
  { 3, "Improved Proc.", "refinedstorage:raw_improved_processor", "refinedstorage:improved_processor", 2, "right", 384 },
  { 3, "Advanced Proc.", "refinedstorage:raw_advanced_processor", "refinedstorage:advanced_processor", 2, "right", 384 },
  { 3, "Copper Wire", "create:copper_sheet", "createaddition:copper_wire", 2, "left", 512 },
  { 3, "Iron Rod", "minecraft:iron_ingot", "createaddition:iron_rod", 2, "left", 512 },
  { 3, "Mech. Crafter", nil, "create:mechanical_crafter", 1, "left", 3200 },
  { 3, "Copper Casing", "minecraft:stripped_oak_log", "create:copper_casing", 2, "left", 256 },
  { 3, "Ochrum", nil, "create:ochrum", 1, nil, 0, 4 },
  { 3, "Gold Ingot", "create:crushed_raw_gold", "minecraft:gold_ingot", 2, "right", 384 },
  { 3, "Silicon", "minecraft:quartz", "refinedstorage:silicon", 2, "right", 384 },
  { 3, "Basic Processor", "refinedstorage:raw_basic_processor", "refinedstorage:basic_processor", 2, "right", 384 },
  { 4, "Redstone Essence", nil, "mysticalagriculture:redstone_essence", 1, "left", 256, nil, true },
  { 4, "Lava", nil, "minecraft:lava", 1, "left", 256 },
  { 4, "Light Blue Dye", nil, "mysticalagriculture:dye_essence", 1, "left", 256, nil, true },
  { 4, "Precision Mech.", nil, "create:precision_mechanism", 1, "left", 768 },
  { 4, "Aluminium Ingot", nil, "mysticalagriculture:aluminum_essence", 1, "left", 256, nil, true },
  { 4, "Glowstone Dust", nil, "mysticalagriculture:glowstone_essence", 1, "left", 256, nil, true },
  { 4, "Mud", nil, "minecraft:mud", 1, nil, 0, 4 },
  { 4, "Train Track", "minecraft:stone_slab", "create:track", 2, "left", 1024 },
  { 4, "Sturdy Sheet", "create:powdered_obsidian", "create:sturdy_sheet", 2, "left", 1024 },
  { 4, "Clay", nil, "minecraft:clay_ball", 6, "left", 3072 },
  { 4, "Terracotta", "minecraft:clay", "minecraft:terracotta", 2, "right", 384 },
  { 4, "Aluminium Plate", "immersiveengineering:ingot_aluminum", "immersiveengineering:plate_aluminum", 2, "left", 512 },
  { 4, "Aluminium Wire", "immersiveengineering:plate_aluminum", "immersiveengineering:wire_aluminum", 2, "left", 256 },
  { 4, "Diamond", nil, "mysticalagriculture:diamond_essence", 1, "left", 256, nil, true },
  { 4, "Stone Slab", "minecraft:stone", "minecraft:stone_slab", 2, "left", 256 },
  { 4, "Brick Stairs", "minecraft:stone_bricks", "minecraft:stone_brick_stairs", 2, "left", 256 },
  { 4, "Cut Asurine", "create:asurine", "create:cut_asurine", 2, "left", 256 },
}

local colour = {
  run = colors.lime, sleep = colors.lightGray, power = colors.orange, hand = colors.red,
  store = colors.cyan, full = colors.yellow, still = colors.magenta, lost = colors.red, short = colors.orange, none = colors.gray,
}
local mark = { run = "\16", sleep = "z", power = "!", hand = "x", store = "s", full = "\19", still = "?", lost = "#", short = "o", none = "-" }
local means = {
  { "run", "running" }, { "short", "no ingredients" }, { "sleep", "asleep" }, { "power", "no power" }, { "hand", "off" },
  { "store", "storage full" }, { "full", "chest full" }, { "still", "stuck" }, { "lost", "not found" },
}

local now = os.clock
local list, byName, order = {}, {}, {}
local saved = { links = {}, off = {}, guard = true, sleep = true, stopped = false }
local power = { load = 0, cap = 0, meter = false }
local store -- how full the vault is, 0 to 1
local tight = false -- the vault is full and no new disk has come yet
local stuck = false -- the vault is so full that crafting has no room
local tightDisks, lastFill = 0, nil -- the disks when it got full, and how full the vault was when a new disk came
local dirty, running, screen = false, true, "main"

-- ---- what it remembers

local function save()
  dirty = false
  local f = fs.open(FILE, "w")
  f.write(textutils.serialize(saved))
  f.close()
end

local function load()
  if fs.exists(FILE) then
    local f = fs.open(FILE, "r")
    local data = textutils.unserialize(f.readAll())
    f.close()
    if type(data) == "table" then for k, v in pairs(data) do saved[k] = v end end
  end
  for i, row in ipairs(MACHINES) do
    local m = { i = i, floor = row[1], name = row[2], item = row[3], makes = row[4], chests = row[5], side = row[6], su = row[7], times = row[8] or 1, arm = row[9], on = true, seen = now() }
    list[i], byName[m.name] = m, m
  end
  local taken = {}
  for _, name in ipairs(FIRST) do
    if byName[name] then
      order[#order + 1] = byName[name]
      taken[name] = true
    end
  end
  for _, m in ipairs(list) do if not taken[m.name] then order[#order + 1] = m end end
end

local function link(m) return saved.links[m.name] end
local function su(m) return link(m) and link(m).su or m.su end
local function side(m) return link(m) and link(m).side or m.side end
local function works(m) return link(m) and link(m).relay end
local function seen(m) return works(m) or not m.side and link(m) end
local function complete(m) return seen(m) and #link(m).chests >= m.chests end

-- ---- reading and switching

-- Asks a block on the network. Returns nothing when the block is gone.
local function ask(name, ...)
  if not name then return nil end
  local ok, answer = pcall(peripheral.call, name, ...)
  if ok then return answer end
end

-- Does all jobs at the same time, because every question to a block takes one tick.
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

-- A signal stops the machine. Without one the clutch lets the power through.
local function set(m, on)
  m.on = on
  m.since = now()
  ask(link(m).relay, "setOutput", side(m), not on)
end

local function readMachines()
  local jobs = {}
  for _, m in ipairs(list) do
    if works(m) then
      local l = link(m)
      jobs[#jobs + 1] = function()
        local signal = ask(l.relay, "getOutput", side(m))
        m.gone = signal == nil
        -- the relay forgets its signal when its floor is unloaded
        if signal ~= nil and signal == m.on then set(m, m.on) end
      end
      if l.meter then jobs[#jobs + 1] = function() m.speed = ask(l.meter, "getSpeed") end end
    end
  end
  together(jobs)
end

-- Farms hand over through a deployer, a tank or a Portable Storage Interface: a lot at once, then nothing for a while.
local function bursts(chest) return not (chest:find("chest") or chest:find("barrel")) end

local function readChests()
  local jobs = {}
  for _, m in ipairs(list) do
    if seen(m) and #link(m).chests > 0 then
      local busy, full, left, there = false, false, #link(m).chests, false
      for _, chest in ipairs(link(m).chests) do
        jobs[#jobs + 1] = function()
          local items, size = ask(chest, "list"), ask(chest, "size")
          if items or peripheral.isPresent(chest) then there = true end -- a tank has no list
          if not items then busy = true end -- can't see it: better let it run
          local slots, mine = 0, false
          for _, item in pairs(items or {}) do
            slots = slots + 1
            if item.name == m.item then mine = true end
          end
          busy = busy or mine
          full = full or (not mine and not bursts(chest) and size and slots >= size)
          left = left - 1
          if left == 0 then
            m.full, m.lost = full, not there
            if busy then m.seen = now() end
          end
        end
      end
    end
  end
  together(jobs)
end

local function readStore()
  store = nil
  local vault = peripheral.find("inventory", function(name) return name:find("item_vault") end)
  if not vault then return end
  local ok, items, size = pcall(function() return vault.list(), vault.size() end)
  if not ok or not items or not size or size == 0 then return end
  local slots = 0
  for _ in pairs(items) do slots = slots + 1 end
  store = slots / size
  -- the vault has the lowest priority, so it only fills when the disks are full
  local disks = 0
  for _, d in ipairs({ peripheral.find("inventory", function(name) return name:find("disk_drive") end) }) do
    local fine, inside = pcall(d.list)
    if fine and inside then for _ in pairs(inside) do disks = disks + 1 end end
  end
  if tight then
    if disks > tightDisks or store < ROOM then tight, stuck, lastFill = false, false, store end
  elseif store >= FULL and store > (lastFill or 0) + 0.02 then
    tight, tightDisks = true, disks
  end
  if tight and store >= STUCK then stuck = true end
  if store < ROOM then lastFill = nil end
end

-- How much of an item, or of a liquid, is in there.
local function amount(chest, what)
  local n = 0
  local items = ask(chest, "list")
  if items then
    for _, item in pairs(items) do if item.name == what then n = n + item.count end end
    return n
  end
  local tanks = ask(chest, "tanks")
  if not tanks then return nil end
  for _, tank in pairs(tanks) do if tank.name == what then n = n + tank.amount end end
  return n
end

-- A Portable Storage Interface without an arm in front of it has no room for anything.
local function docked(chest) return (ask(chest, "size") or 0) > 0 end

-- Counts what the machines make. The importers empty the chests all the time, so it has to look every tick to see
-- everything that arrives. To go easy on the server it does that for one group of machines after the other.
-- The farms are always in the group, because they hand over so rarely.
local function counting()
  local last, at = {}, 0
  while running do
    local group, others = {}, {}
    for _, m in ipairs(list) do
      if m.makes and seen(m) and #link(m).chests > 0 then
        m.burst = bursts(link(m).chests[1])
        table.insert(m.burst and group or others, m)
      end
    end
    for i = 1, math.min(GROUP, #others) do
      local m = others[(at + i - 1) % #others + 1]
      for _, chest in ipairs(link(m).chests) do last[chest] = nil end
      group[#group + 1] = m
    end
    at = #others > 0 and (at + GROUP) % #others or 0
    if #group == 0 then
      sleep(2)
    else
      local from, got = now(), {}
      repeat
        local jobs = {}
        for _, m in ipairs(group) do
          for _, chest in ipairs(link(m) and link(m).chests or {}) do
            jobs[#jobs + 1] = function()
              local n = amount(chest, m.makes)
              if m.arm and n == 0 then n = docked(chest) and amount(chest, m.makes) or nil end
              if n and last[chest] and n > last[chest] then got[m] = (got[m] or 0) + n - last[chest] end
              -- while the arm is away: remember what it took along, or it would count again at every stop
              if n or not m.arm then last[chest] = n end
            end
          end
        end
        together(jobs)
        if #jobs == 0 then sleep(0.05) end
      until now() - from >= WINDOW or not running
      for _, m in ipairs(group) do
        m.counts = m.counts or {}
        table.insert(m.counts, { got[m] or 0, now() - from })
        if #m.counts > (m.burst and 20 or 4) then table.remove(m.counts, 1) end
        local made, time = 0, 0
        for _, c in ipairs(m.counts) do made, time = made + c[1], time + c[2] end
        m.rate = made / time * 60 * m.times
      end
    end
  end
end

-- ---- deciding

local function asleep(m) return saved.sleep and m.item and #link(m).chests > 0 and now() - m.seen > IDLE end
local function overloaded() return power.meter and power.load > power.cap end

-- Which machines should run. With the power guard on, they get power in order for as long as there is some.
local function choose()
  local want, room = {}, math.huge
  if saved.guard and power.meter then
    local rest = power.load -- what runs without a relay, like the pumps of the steam engines
    for _, m in ipairs(list) do if works(m) and m.on then rest = rest - su(m) end end
    room = power.cap - math.max(0, rest)
  end
  for _, m in ipairs(order) do
    if works(m) then
      if saved.off[m.name] or (saved.stopped and not KEEP[m.name]) then
        m.why = "hand"
      elseif tight and (stuck or not DISKS[m.name]) and not KEEP[m.name] and not FIRSTS[m.name] then
        m.why = "store"
      elseif asleep(m) then
        m.why = "sleep"
      elseif su(m) > room then
        m.why = "power"
      else
        m.why = nil
        want[m] = true
        room = room - su(m)
      end
    end
  end
  return want
end

-- Switches on one machine and measures what it takes.
local function start(m)
  local before = power.load
  set(m, true)
  sleep(0.3)
  readPower()
  local took = power.load - before
  if power.meter and took > 0 and took ~= su(m) then
    link(m).su = took
    dirty = true
  end
end

-- Only one thing switches and measures at a time.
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
    exclusive(function()
      readPower()
      local want, off, nextOne = choose(), {}, nil
      for _, m in ipairs(order) do
        if works(m) then
          if m.on and not want[m] then
            off[#off + 1] = function() set(m, false) end
          elseif not m.on and want[m] and not nextOne and not (saved.guard and power.meter and power.load + su(m) > power.cap) then
            nextOne = m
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
    readMachines()
    if round % 3 == 0 then readChests() end
    if round % 15 == 0 then readStore() end
    round = round + 1
    sleep(2)
  end
end

local function state(m)
  if not seen(m) then return "none" end
  if m.gone or m.lost then return "lost" end -- printed again, or on a floor that isn't loaded
  if not works(m) then return m.full and "full" or "run" end
  if not m.on then return m.why or "power" end
  if overloaded() then return "power" end
  if m.speed == 0 and now() - (m.since or 0) > 5 then return "still" end
  if m.full then return "full" end
  if m.item and #link(m).chests > 0 and now() - m.seen > 14 then return "short" end
  return "run"
end

-- ---- the screens

local shows = {} -- every screen it draws on: { win, zones, page }

local function addShow(name, target)
  local w, h = target.getSize()
  shows[name] = { win = window.create(target, 1, 1, w, h, false), w = w, h = h, zones = {}, page = 1 }
end

local function findScreens()
  shows = { term = shows.term }
  if not shows.term then addShow("term", term.current()) end
  for _, name in ipairs(peripheral.getNames()) do
    if peripheral.hasType(name, "monitor") then
      local monitor = peripheral.wrap(name)
      monitor.setTextScale(SCALE)
      addShow(name, monitor)
    end
  end
end

local function write(show, x, y, text, fg, bg)
  show.win.setCursorPos(x, y)
  show.win.setTextColour(fg or colors.white)
  show.win.setBackgroundColour(bg or colors.black)
  show.win.write(text)
end

local function button(show, x, y, text, what, lit)
  write(show, x, y, " " .. text .. " ", lit and colors.black or colors.white, lit and colors.lime or colors.gray)
  show.zones[#show.zones + 1] = { x = x, y = y, w = #text + 2, what = what }
  return x + #text + 3
end

local function thousands(n)
  local text = tostring(math.floor(n + 0.5))
  local more
  repeat text, more = text:gsub("^(%d+)(%d%d%d)", "%1,%2") until more == 0
  return text
end

-- What a machine makes per minute. Some farms give an essence, the storage crafts the rest. Lava counts in thousandths of a bucket.
local function rate(m)
  if not m.rate then return nil end
  local n = m.rate < 9.95 and ("%.1f"):format(m.rate):gsub("%.0$", "") or thousands(m.rate)
  return n, m.makes == "minecraft:lava" and " mB" or m.makes:find("essence$") and not m.name:find("Essence") and " essence" or ""
end

local function drawPower(show)
  local w = show.w
  local text = "No Stressometer: the power guard is off"
  local part, bar = 0, colors.gray
  if power.meter then
    local tooMuch = overloaded()
    text = thousands(power.load) .. " of " .. thousands(power.cap) .. " SU" .. (tooMuch and "  OVERLOADED" or "")
    part = power.cap > 0 and math.min(1, power.load / power.cap) or 1
    bar = tooMuch and colors.red or part > 0.95 and colors.orange or colors.green
  end
  if store and w >= #text + 20 then text = text .. "   Vault " .. math.floor(store * 100 + 0.5) .. "% full" end
  text = (" " .. text .. (" "):rep(w)):sub(1, w)
  local cut = math.floor(part * w + 0.5)
  write(show, 1, 1, text:sub(1, cut), colors.white, bar)
  write(show, cut + 1, 1, text:sub(cut + 1), colors.white, colors.gray)
end

local function drawMain(show, isTerm)
  local w, h = show.w, show.h
  drawPower(show)
  local floors, columns = {}, {}
  for _, m in ipairs(list) do
    if not floors[m.floor] then
      floors[m.floor] = {}
      columns[#columns + 1] = m.floor
    end
    table.insert(floors[m.floor], m)
  end
  local most = 1
  for _, f in ipairs(columns) do most = math.max(most, #floors[f]) end
  local fit = math.max(1, math.min(#columns, math.floor(w / 20)))
  local pages = math.ceil(#columns / fit)
  show.page = math.max(1, math.min(pages, show.page))
  local wide = math.floor(w / fit)
  local step = h >= most * 2 + 4 and 2 or 1
  local top = 2
  for c = 1, fit do
    local f = columns[(show.page - 1) * fit + c]
    if f then
      local x = (c - 1) * wide + 1
      write(show, x + 1, top, "Floor " .. f, colors.lightBlue)
      for i, m in ipairs(floors[f]) do
        local s, y = state(m), top + (i - 1) * step + 1
        if y < h then
          local n, unit = rate(m)
          local room = wide - 3
          if n and step == 2 then
            write(show, x + 3, y + 1, (n .. unit .. " per min"):sub(1, wide - 3), m.rate > 0 and colors.lime or colors.gray)
            show.zones[#show.zones + 1] = { x = x, y = y + 1, w = wide - 1, what = m }
          elseif n and wide >= 24 then
            room = room - #n - 3
            write(show, x + wide - #n - 3, y, n .. "/m", m.rate > 0 and colors.lime or colors.gray)
          end
          local name = m.name:sub(1, room)
          write(show, x + 1, y, mark[s], colour[s])
          write(show, x + 3, y, name, s == "run" and colors.white or s == "sleep" and colors.lightGray or colour[s])
          show.zones[#show.zones + 1] = { x = x, y = y, w = wide - 1, what = m }
        end
      end
    end
  end
  if pages > 1 then
    local x = button(show, w - 9, top, "<", "back")
    button(show, x, top, ">", "next")
  end
  if step == 2 then
    local x = 2
    for _, s in ipairs(means) do
      if x + #s[2] + 2 <= w then
        write(show, x, h - 1, mark[s[1]], colour[s[1]])
        write(show, x + 2, h - 1, s[2], colors.lightGray)
        x = x + #s[2] + 4
      end
    end
  end
  local x = button(show, 1, h, saved.stopped and "Start all" or "Stop all", "stop", saved.stopped)
  x = button(show, x, h, "Guard " .. (saved.guard and "on" or "off"), "guard", saved.guard)
  x = button(show, x, h, "Sleep " .. (saved.sleep and "on" or "off"), "sleep", saved.sleep)
  if isTerm then button(show, x, h, "Menu", "menu") end
end

local STARTUP = "startup/factory.lua"
local choice, scroll, message = 1, 0, nil

local function menuRows()
  local left = 0
  for _, m in ipairs(list) do if not seen(m) then left = left + 1 end end
  return {
    { left > 0 and ("Connect machines (" .. left .. " left)") or "Connect machines (all done)", "connect" },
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

local function found(m)
  local l = link(m)
  if not l then return "", colors.white end
  if m.gone or m.lost then return "not found, disconnect it", colors.red end
  local done = complete(m)
  if m.arm and l.relay and not done then return "relay, wait for the arm", colors.orange end
  local text = (m.side and (l.relay and "relay, " or "no relay, ") or "") .. (m.chests > 0 and (#l.chests .. " of " .. m.chests .. (m.chests > 1 and " chests" or " chest")) or "")
  return text, done and colors.lime or colors.orange
end

local function drawConnect(show)
  write(show, 2, 1, "Go to the marked machine and right-click its", colors.lightBlue)
  write(show, 2, 2, "modems until they light up red. Already red? Off", colors.lightBlue)
  write(show, 2, 3, "and on again.", colors.lightBlue)
  local rows = show.h - 5
  if choice <= scroll then scroll = choice - 1 end
  if choice > scroll + rows then scroll = choice - rows end
  for i = 1, rows do
    local m = list[scroll + i]
    if m then
      local here = scroll + i == choice
      local text, tint = found(m)
      write(show, 1, 3 + i, (here and "\16" or " ") .. m.floor .. " " .. m.name .. (" "):rep(show.w), here and colors.black or colors.white, here and colors.white or colors.black)
      write(show, 26, 3 + i, text, here and colors.black or tint, here and colors.white or colors.black)
      show.zones[#show.zones + 1] = { x = 1, y = 3 + i, w = show.w, what = scroll + i }
    end
  end
  write(show, 2, show.h - 1, (message or ""):sub(1, show.w - 2), colors.yellow)
  local x = button(show, 1, show.h, "Done", "menu", true)
  button(show, x, show.h, "Disconnect this one", "forget")
end

local function draw()
  for name, show in pairs(shows) do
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

-- ---- connecting

local known = {} -- which machine a block belongs to

local function learnKnown()
  known = {}
  for name, l in pairs(saved.links) do
    if l.relay then known[l.relay] = name end
    if l.meter then known[l.meter] = name end
    for _, chest in ipairs(l.chests) do known[chest] = name end
  end
end

local function nextFree(relay)
  for i = 1, #list do
    local k = (choice + i - 1) % #list + 1
    if not complete(list[k]) and (list[k].side or not relay) then
      choice = k
      return
    end
  end
end

-- Switches a new machine off for a moment: this shows which side of the relay works, and the power it takes.
local function measure(m)
  if not power.meter then return m.name .. " is connected" end
  local sides = { m.side, m.side == "left" and "right" or "left" }
  if not m.on then
    set(m, true)
    sleep(0.4)
  end
  for _, try in ipairs(sides) do
    readPower()
    local before = power.load
    link(m).side = try
    set(m, false)
    sleep(0.4)
    readPower()
    local took = before - power.load
    set(m, true)
    sleep(0.4)
    if took > 0 then
      link(m).su = took
      return m.name .. " is connected, " .. thousands(took) .. " SU"
    end
  end
  link(m).side = nil
  return m.name .. " is connected, but it has no power yet"
end

local toMeasure = {}

-- A Portable Storage Interface shows up only when its arm gets there. You may have walked on by then, so it goes to the
-- farm that still waits for one.
local function waitingFarm()
  for i = 0, #list - 1 do
    local m = list[(choice - 1 - i) % #list + 1]
    if m.arm and link(m) and not complete(m) then return m end
  end
end

local function add(name, kind)
  if known[name] then return end
  local m = list[choice]
  local l = link(m)
  local dock = name:find("portable_storage") ~= nil
  if dock and not (m.arm and not complete(m)) then
    m = waitingFarm()
    if not m then return end
    l = link(m)
  -- this machine has one already, or can't have one, so you must have walked on
  elseif l and (kind == "chest" and m.arm and not dock or kind == "chest" and #l.chests >= m.chests or kind ~= "chest" and l[kind]) or kind ~= "chest" and not m.side then
    nextFree(kind ~= "chest")
    m = list[choice]
    l = link(m)
  end
  if not l then
    l = { chests = {} }
    saved.links[m.name] = l
  end
  if kind == "chest" then
    if #l.chests >= m.chests then return end
    table.insert(l.chests, name)
  else
    l[kind] = name
  end
  known[name] = m.name
  m.seen = now()
  return m
end

-- One click on a modem brings in every block that touches it. The relay goes first, because it says which machine this is.
local function arrived(names)
  local new = {}
  for _, kind in ipairs { "relay", "meter", "chest" } do
    for _, name in ipairs(names) do
      local is = peripheral.hasType(name, "redstone_relay") and "relay" or peripheral.hasType(name, "Create_Speedometer") and "meter"
        or (name:find("chest") or name:find("barrel") or name:find("portable_storage") or name:find("deployer") or name:find("fluid_tank")) and "chest"
      local m = is == kind and add(name, kind)
      if m then new[m] = true end
    end
  end
  save()
  for m in pairs(new) do
    if complete(m) and works(m) then toMeasure[#toMeasure + 1] = m end
  end
  if new[list[choice]] and complete(list[choice]) then nextFree() end
end

local function measuring()
  while running do
    local m = table.remove(toMeasure, 1)
    if m and works(m) then
      exclusive(function() message = measure(m) end)
      save()
    else
      sleep(0.3)
    end
  end
end

-- ---- what you press

local function act(what, show)
  if type(what) == "table" then
    if works(what) then
      saved.off[what.name] = not saved.off[what.name] or nil
      if not saved.off[what.name] then what.seen = now() end
      save()
    end
  elseif type(what) == "number" then
    choice = what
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
  elseif what == "forget" then
    local m = list[choice]
    if works(m) then set(m, true) end
    m.on = true
    saved.links[m.name] = nil
    learnKnown()
    save()
  elseif what == "quit" then
    running = false
  end
end

local function pressed(show, x, y)
  if not show then return end
  for _, z in ipairs(show.zones) do
    if y == z.y and x >= z.x and x < z.x + z.w then
      act(z.what, show)
      return
    end
  end
end

local function listen()
  local tick = os.startTimer(1)
  local new, newTimer, left = {}, nil, {}
  draw()
  while running do
    local event, a, b, c = os.pullEventRaw()
    local redraw = true
    if event == "timer" and a == tick then
      tick = os.startTimer(1)
    elseif event == "timer" and a == newTimer then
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
        if a == keys.up then choice = math.max(1, choice - 1) end
        if a == keys.down then choice = math.min(last, choice + 1) end
        if a == keys.enter and screen == "menu" then act(menuRows()[choice][2], shows.term) end
        if a == keys.delete and screen == "connect" then act("forget") end
      end
    elseif event == "char" and a:lower() == "q" then
      if screen == "main" or screen == "connect" then act("menu") else act("main") end
    elseif event == "peripheral" and left[a] and now() - left[a] < 0.1 then
      redraw = false -- a Portable Storage Interface logs out and in when its arm arrives. A click on a modem takes longer
    elseif event == "peripheral" then
      new[#new + 1] = a
      newTimer = os.startTimer(0.2)
      if peripheral.hasType(a, "monitor") then findScreens() end
    elseif event == "peripheral_detach" or event == "monitor_resize" then
      redraw = shows[a] ~= nil
      if event == "peripheral_detach" then left[a] = now() end
      if shows[a] then findScreens() end
    else
      redraw = false
    end
    if redraw and running then draw() end
  end
end

-- ---- start

load()
learnKnown()
findScreens()
readPower()
do -- go on with what the relays say
  local jobs = {}
  for _, m in ipairs(list) do
    if works(m) then jobs[#jobs + 1] = function() m.on = not ask(link(m).relay, "getOutput", side(m)) end end
  end
  together(jobs)
end
if next(saved.links) == nil then act("connect") end

local ok, problem = pcall(parallel.waitForAny, listen, control, watch, counting, measuring)
save()
local jobs, waiting = {}, 0
for _, m in ipairs(list) do
  if works(m) and not m.on then
    if m.why == "sleep" then jobs[#jobs + 1] = function() set(m, true) end elseif m.why == "power" then waiting = waiting + 1 end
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
    end
  end
end
term.setBackgroundColour(colors.black)
term.setTextColour(colors.white)
term.clear()
term.setCursorPos(1, 1)
if not ok then error(problem, 0) end
print("Factory stopped. The machines run on, except the ones you switched off" .. (waiting > 0 and " and " .. waiting .. " that had no power." or "."))
