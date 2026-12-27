-- BUOK Metro growth builder. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/growth_build.lua
-- Runs parts 2 to 6 of the factory over the computer cable, until the storage takes over: empties the machines, feeds them, smelts,
-- crafts, and fills the chests of the Schematicannons, which print as soon as their blocks arrive. For a turtle with a Crafting
-- Table and a Wireless Modem in the carrier yard (early_yard.nbt). Needs growth.lua, growth_data.lua and growth_make.lua beside it.
-- How to use it: docs/scripts.md
local version = "0.3.5"

-- Settings you can change
local CAP = 768           -- take at most this many of a thing that is short, the rest stays in the machines
local KEEP = 256          -- of everything else, so that the chests do not fill up with what nobody needs
local SPARE = 0.1         -- this part of the chests stays free for what is short
local FURNACE = 16        -- items a furnace gets at once
local FUEL = 24           -- charcoal kept in each deployer that feeds a burner
local PAUSE = 2           -- seconds between two rounds
local BURN = { { "minecraft:stick", 32, 64 }, { "minecraft:oak_sapling", 32, 64 }, { "minecraft:coal", 2, 0 }, { "minecraft:charcoal", 2, 0 }, { "minecraft:oak_log", 11, 96 } } -- the last logs are for building
-- ^ what the furnaces burn: item, how many for 16 things, how many to keep. The first one that is there
-- crafted here as well, because their machines are slower than the prints: from how many missing on. {} = never
local HELP = { ["minecraft:stone_bricks"] = 16, ["minecraft:slime_ball"] = 1, ["minecraft:redstone"] = 1, ["minecraft:oak_log"] = 16 }
local WAKE = true         -- switch computers on the cable back on when they stopped (a server that hangs for a moment stops them)
local SAME_ITEM = true    -- packs with Almost Unified: alltheores:brass_plate counts as create:brass_sheet and so on; false: every item only under its own name
local WALL = true         -- print the crafting wall (early_wall.nbt) and make Crushing Wheels and Alternators on it; false: you bring them
local AHEAD = true        -- the wall also makes what the later prints need, because it is taken down before them; from Andesite Alloy on
local MARK = true         -- tick a print off when its cannon has used everything
local AGAIN = true        -- bring a block once more when a cannon stands still and its chest has none of it left (it got lost on its way)
local FILE = ".growth_build"

if not turtle or not turtle.craft then print("This needs a turtle with a Crafting Table.") return end
local here = fs.getDir(shell.getRunningProgram())
local function near(f) local p = fs.combine(here, f) return fs.exists(p) and p or f end
local lib, why = loadfile(near("growth.lua"), nil, _ENV)
if not lib then print("growth.lua is missing: " .. tostring(why)) return end
local G = lib("library")
local ok, bad = G.load(here)
if not ok then print(bad) return end
G.open()
local make = assert(loadfile(near("growth_make.lua"), "t", {}), "growth_make.lua is missing")()
local N = make.names
local SAME = SAME_ITEM and make.same or {}
local short = G.short

-- ---- what it remembers
local st = { wall = {}, ports = {}, store = {}, cannon = {}, other = {}, hand = {}, source = {} }
do
  local f = fs.exists(FILE) and fs.open(FILE, "r")
  if f then local t = textutils.unserialize(f.readAll() or "") f.close() if type(t) == "table" then for k, v in pairs(t) do st[k] = v end end end
  for _, c in pairs(st.cannon) do c.swap, c.since, c.used = nil, nil, nil end -- times of the clock that starts anew with the turtle
end
local function save()
  local f = fs.open(FILE .. ".new", "w")
  if not f then return end
  f.write(textutils.serialize(st, { compact = true })) f.close()
  if fs.exists(FILE) then fs.delete(FILE) end
  fs.move(FILE .. ".new", FILE)
end

-- recipes and plots with real names instead of numbers
local RECIPE, PLOT, MAKER = {}, {}, {}
for i, list in pairs(make.make) do
  local o = {}
  for _, r in ipairs(list) do
    local need, grid = {}, {}
    for k = 3, #r do
      local id = N[r[k]]
      if id then grid[k - 2] = id; need[id] = (need[id] or 0) + 1 end
    end
    o[#o + 1] = { smelt = r[1] == "s", n = r[2], grid = grid, need = need }
  end
  RECIPE[N[i]] = o
end
-- what the crafting wall makes: result, how many, and its 21 fields from the top left as seen from the front ("" = empty)
local WALLMAKES = {
  { "create:crushing_wheel", 2, { "a", "a", "a", "a", "a", "p", "a", "a", "a", "p", "s", "p", "a", "a", "a", "p", "a", "a", "a", "a", "a" } },
  { "createaddition:alternator", 1, { "", "a", "", "", "i", "c", "i", "", "i", "c", "r", "c", "i", "", "i", "c", "i", "", "", "a", "" } },
}
local LETTER = { a = "create:andesite_alloy", p = "minecraft:oak_planks", s = "minecraft:stone", i = "create:iron_sheet", c = "createaddition:copper_spool", r = "createaddition:iron_rod" }
local function wallRecipes(on) -- only while the wall is linked
  for _, m in ipairs(WALLMAKES) do
    local l, o = RECIPE[m[1]] or {}, {}
    for _, r in ipairs(l) do if not r.wall then o[#o + 1] = r end end
    if on then
      local r = { wall = true, n = m[2], grid = {}, need = {} }
      for i, c in ipairs(m[3]) do local id = LETTER[c]; if id then r.grid[i] = id; r.need[id] = (r.need[id] or 0) + 1 else r.gaps = true end end
      table.insert(o, 1, r)
    end
    RECIPE[m[1]] = #o > 0 and o or nil
  end
end
for f, p in pairs(make.plots) do
  local q = { outs = {}, ins = {}, ports = {}, still = p.still }
  for i, o in ipairs(p.outs) do q.outs[i] = N[o]; MAKER[N[o]] = MAKER[N[o]] or {}; table.insert(MAKER[N[o]], f) end
  for a, r in pairs(p.ins) do q.ins[N[a]] = r end
  for i, t in ipairs(p.ports) do
    local items = {}
    for k, a in ipairs(t[6]) do items[k] = N[a] end
    q.ports[i] = { x = t[1], y = t[2], z = t[3], role = t[4], kind = t[5], items = items }
  end
  PLOT[f] = q
end
local function plotOf(e) return e.f and (e.f:gsub("%.nbt$", ""):gsub("_early_glass$", ""):gsub("_early$", "")) end
local function linked(f)
  local p, l = PLOT[f], st.ports[f]
  if not p or not l then return false end
  for i in ipairs(p.ports) do if not l[i] then return false end end
  return true
end

-- ---- inventories
local ME                 -- the turtle's name on the cable
local wraps = {}
local function inv(name)
  local w = wraps[name]
  if not w then w = peripheral.wrap(name); wraps[name] = w end
  return w
end
local function batch(jobs)
  for i = 1, #jobs, 100 do parallel.waitForAll(table.unpack(jobs, i, math.min(#jobs, i + 99))) end
end
local function listAll(names)
  local out, jobs = {}, {}
  for _, n in ipairs(names) do
    jobs[#jobs + 1] = function()
      local w = inv(n)
      local good, l = pcall(function() return w.list() end)
      if good and type(l) == "table" then
        for _, q in pairs(l) do q.name = SAME[q.name] or q.name end
        out[n] = l
      else wraps[n] = nil end
    end
  end
  batch(jobs)
  return out
end

local stock, slots, room = {}, {}, {}
local function scanStore()
  local lists, jobs = listAll(st.store), {}
  stock, slots = {}, {}
  for _, n in ipairs(st.store) do
    local l = lists[n]
    if l then
      if not st.size then st.size = {} end
      if not st.size[n] then st.size[n] = inv(n).size() end
      local used = 0
      for s, q in pairs(l) do
        used = used + 1
        stock[q.name] = (stock[q.name] or 0) + q.count
        slots[q.name] = slots[q.name] or {}
        table.insert(slots[q.name], { n, s, q.count })
      end
      room[n] = st.size[n] - used
    else room[n] = 0 end
  end
end
-- moves that bring n of id to a chest. Books them at once, so that jobs that run side by side never want the same stack
local function give(id, n, to, toSlot, jobs, short) -- short: called with what did not fit after all
  local list, moved = slots[id] or {}, 0
  while n > 0 and #list > 0 do
    local q = list[#list]
    local k = math.min(n, q[3], 64)
    jobs[#jobs + 1] = function()
      local w = inv(q[1])
      local good, m = pcall(function() return w.pushItems(to, q[2], k, toSlot) end)
      if short and (not good or type(m) == "number" and m < k) then short(k - (good and m or 0)) end
    end
    q[3], n, moved = q[3] - k, n - k, moved + k
    if q[3] <= 0 then list[#list] = nil end
  end
  stock[id] = (stock[id] or 0) - moved
  return moved
end
local full = false
-- takes a slot of another inventory into the chests: started stacks of the same thing (id) first, or every chest would fill with scraps
local function take(from, slot, n, id)
  local left = n
  for _, q in ipairs(slots[id] or {}) do
    if left <= 0 then return n end
    local k = math.min(left, 64 - q[3])
    if k > 0 then
      q[3] = q[3] + k
      local good, m = pcall(function() return inv(q[1]).pullItems(from, slot, k, q[2]) end)
      if good and type(m) == "number" then left = left - m end
    end
  end
  for pass = 1, 2 do
    for _, c in ipairs(st.store) do
      if left <= 0 then return n end
      if pass == 2 or (room[c] or 0) > 0 then
        local w = inv(c)
        local good, k = pcall(function() return w.pullItems(from, slot, left) end)
        if good and type(k) == "number" then left = left - k else wraps[c] = nil end
      end
    end
  end
  if left > 0 then -- the slot may simply hold less than it did a moment ago: only call it full when no chest has a free slot
    local free = 0
    for _, c in ipairs(st.store) do free = free + (room[c] or 0) end
    if free == 0 then full = true end
  end
  return n - left
end

-- puts scraps of the same thing together, a few in every round
local alone = {} -- things that do not stack
local function tidy()
  local jobs = {}
  for id, l in pairs(slots) do
    local part = {}
    for _, q in ipairs(l) do if q[3] < 64 then part[#part + 1] = q end end
    table.sort(part, function(a, b) return a[3] < b[3] end)
    local i, j = 1, #part
    while i < j and #jobs < 40 and not alone[id] do
      local a, b = part[i], part[j]
      local k = math.min(a[3], 64 - b[3])
      if k > 0 then
        a[3], b[3] = a[3] - k, b[3] + k
        jobs[#jobs + 1] = function()
          local good, m = pcall(function() return inv(a[1]).pushItems(b[1], a[2], k, b[2]) end)
          if good and m == 0 then alone[id] = true end
        end
      end
      if a[3] <= 0 then i = i + 1 end
      if b[3] >= 64 then j = j - 1 end
      if k <= 0 and a[3] > 0 and b[3] < 64 then break end
    end
  end
  if #jobs > 0 then batch(jobs) scanStore() end
end

-- ---- what is needed: goes from the prints back to the machines, crafts and furnaces
local avail, jobsCraft, jobsSmelt, jobsWall, feed, bring, coming, known
local powered = false -- nothing but the block generators works before the water wheels stand
local function machine(id)
  for _, f in ipairs(MAKER[id] or {}) do if linked(f) and (powered or PLOT[f].still) then return f, PLOT[f] end end
end
-- is there enough for a recipe, or does something make it?
local function enough(r, times)
  for x, k in pairs(r.need) do
    if not st.source[x] and not machine(x) and (avail[x] or stock[x] or 0) < k * times then
      local good = false
      for _, r2 in ipairs(RECIPE[x] or {}) do
        local all = true
        for y, k2 in pairs(r2.need) do
          if not st.source[y] and not machine(y) and (avail[y] or stock[y] or 0) < k2 * math.ceil(k * times / r2.n) then all = false break end
        end
        if all then good = true break end
      end
      if not good then return false end
    end
  end
  return true
end
local function can(id)
  if (stock[id] or 0) > 0 or (coming[id] or 0) > 0 then return true end
  if known[id] ~= nil then return known[id] end
  if st.source[id] then known[id] = true return true end
  known[id] = false -- while it looks: something can't be made from itself
  local _, p = machine(id)
  if p then
    local all = true
    for a in pairs(p.ins) do if not can(a) then all = false end end
    if all then known[id] = true return true end
  end
  for _, r in ipairs(RECIPE[id] or {}) do
    local all = true
    for a in pairs(r.need) do if not can(a) then all = false break end end
    if all then known[id] = true return true end
  end
  return false
end
local want
local wanted = {} -- what was short in the last round: this is fetched first, and more of it
local function wantAll(need, times, path)
  for a, c in pairs(need) do want(a, c * times, path) end
end
local function ask(id, n) -- goes on the list for the person. Ingots are easier to bring than nuggets
  for _, r in ipairs(id:find("_nugget$") and RECIPE[id] or {}) do
    if r.n == 9 and not r.smelt then for x in pairs(r.need) do id, n = x, math.ceil(n / 9) end break end
  end
  bring[id] = (bring[id] or 0) + n
end
function want(id, n, path)
  n = math.ceil(n)
  local a = math.min(avail[id] or stock[id] or 0, n)
  avail[id] = (avail[id] or stock[id] or 0) - a
  n = n - a
  if n <= 0 then return end
  wanted[id] = true
  local c = math.min(coming[id] or 0, n)
  coming[id] = (coming[id] or 0) - c
  n = n - c
  if n <= 0 then return end
  if st.source[id] then return end -- more comes by itself
  if path[id] or path.n > 12 then ask(id, n) return end
  path[id], path.n = true, path.n + 1
  local f, p = machine(id)
  local all = p ~= nil
  if p then for x in pairs(p.ins) do if not can(x) then all = false end end end
  if all then
    for x, r in pairs(p.ins) do
      if id ~= p.outs[1] then r = math.max(r, 1.5) end
      feed[f] = feed[f] or {}
      feed[f][x] = (feed[f][x] or 0) + n * r
    end
    for _, r in ipairs(HELP[id] and n >= HELP[id] and RECIPE[id] or {}) do
      local times = r.smelt and 0 or math.ceil(n / r.n)
      for x, k in pairs(r.need) do times = math.min(times, math.floor((avail[x] or stock[x] or 0) / k)) end
      if times > 0 then
        for x, k in pairs(r.need) do avail[x] = (avail[x] or stock[x] or 0) - k * times end
        jobsCraft[#jobsCraft + 1] = { id = id, r = r, n = times }
      end
    end
  else
    local pick
    for _, r in ipairs(RECIPE[id] or {}) do
      local good = true
      for x in pairs(r.need) do if not can(x) then good = false break end end
      if good and enough(r, math.ceil(n / r.n)) then pick = r break end -- the first one that is not short of anything
      if good and not pick then pick = r end
    end
    if not pick then
      -- nothing leads to it yet: name the first thing a person can help with
      local r
      for _, r2 in ipairs(RECIPE[id] or {}) do -- not by way of an essence: then the thing itself is easier to get
        local plain = not r2.smelt
        for x in pairs(r2.need) do if x:find("_essence$") then plain = false end end
        if plain then r = r2 break end
      end
      if r and not id:find("_nugget$") then
        for x, k in pairs(r.need) do
          want(x, k * math.ceil(n / r.n), path)
        end
      else ask(id, n) end
    else
      local times = math.ceil(n / pick.n)
      local nowTimes = times
      for x, k in pairs(pick.need) do nowTimes = math.min(nowTimes, math.floor((avail[x] or stock[x] or 0) / k)) end
      if nowTimes > 0 then
        for x, k in pairs(pick.need) do avail[x] = (avail[x] or stock[x] or 0) - k * nowTimes end
        local list = pick.smelt and jobsSmelt or pick.wall and jobsWall or jobsCraft
        list[#list + 1] = { id = id, r = pick, n = nowTimes }
      end
      if times > nowTimes then wantAll(pick.need, times - nowTimes, path) end
    end
  end
  path[id], path.n = nil, path.n - 1
end

local GRID = { 1, 2, 3, 5, 6, 7, 9, 10, 11 }
local function clear()
  for s = 1, 16 do
    local n = turtle.getItemCount(s)
    if n > 0 then
      local id = (turtle.getItemDetail(s) or {}).name
      take(ME, s, n, id and SAME[id] or id)
    end
  end
end
local function craft(j)
  local k = math.min(j.n, 64, math.max(1, math.floor(256 / j.r.n)))
  local moves = {}
  for s, id in pairs(j.r.grid) do give(id, k, ME, GRID[s], moves) end
  batch(moves)
  turtle.select(16)
  local good = turtle.craft(k)
  clear()
  return good and k * j.r.n or 0
end

-- ---- the crafting wall: one craft at a time. Its result falls into the chest below it
local function wallReady() return st.wall.crafter and st.wall.chest and true or false end
local function wallTake(look)
  local w = st.wall
  for s, q in pairs(look[w.chest] or {}) do
    take(w.chest, s, q.count, q.name)
    if w.busy and q.name == w.busy.id then w.busy = nil end
  end
end
local function wallCraft(j, note)
  local w = st.wall
  if w.busy or j.n < 1 then return end
  local good, l = pcall(function() return inv(w.crafter).list() end)
  local good2, n = pcall(function() return inv(w.crafter).size() end)
  if good2 and n < 21 then return note("The crafting wall is not whole: " .. n .. " of 21 fields") end
  if not good or next(l) then return note("The crafting wall is not empty: take its items out by hand") end
  local moves, bad = {}, 0
  for s, id in pairs(j.r.grid) do if give(id, 1, w.crafter, s, moves, function(k) bad = bad + k end) < 1 then bad = bad + 1 end end
  batch(moves)
  w.busy = { id = j.id, n = j.r.n, t = os.epoch("utc") }
  if j.r.gaps and w.relay and bad == 0 then -- with empty fields it starts on a pulse
    sleep(0.3)
    for _, on in ipairs({ true, false }) do
      for _, s in ipairs({ "left", "right", "front", "back", "top", "bottom" }) do pcall(peripheral.call, w.relay, "setOutput", s, on) end
      sleep(0.3)
    end
  end
  if bad > 0 then note("The crafting wall did not take everything: look at it") end
end

-- ---- the cannons
local byKey = {}
for _, e in ipairs(G.steps) do byKey[e.k] = e end
local function billOf(e)
  local o, b = {}, e.bill or {}
  for i = 1, #b, 2 do o[G.data.names[b[i]]] = b[i + 1] end
  return o
end
-- the storage lines take a floor's goods away from this program, so they wait until the blocks for all four floors are together
local function lines(e) return e.f and e.f:find("_storage_parts") ~= nil end
local function nextPrint()
  local on, busy = {}, {} -- two prints on the same place at once would get in each other's way
  local function place(e) return e.x .. "," .. e.z .. "," .. e.fl end
  for _, c in pairs(st.cannon) do if c.step then on[c.step] = true; if byKey[c.step] then busy[place(byKey[c.step])] = true end end end
  for _, e in ipairs(G.steps) do
    if (not e.up or WALL and e.f == "early_wall.nbt") and tonumber(e.part:sub(1, 1)) < 7 and not G.isDone(e) and not on[e.k] and not busy[place(e)] and e.bill then
      if lines(e) then -- they go where the modems of this turtle stand: afterwards it can't feed the boiler any more. So the storage room has to stand first
        if not st.together then return nil end
        for _, o in ipairs(G.steps) do if not o.up and o.f and not lines(o) and tonumber(o.part:sub(1, 1)) < 7 and not G.isDone(o) then return nil end end
      end
      return e
    end
  end
end

-- ---- one round
local info = { bring = {}, crafts = 0, rounds = 0, note = "" }
local function round()
  full = false
  if not ME then
    for _, s in ipairs({ "left", "right", "front", "back", "top", "bottom" }) do
      if peripheral.hasType(s, "modem") and not peripheral.call(s, "isWireless") then ME = peripheral.call(s, "getNameLocal") or ME end
    end
    if not ME then info.note = "Right-click the modem beside me until it is red" return end
  end
  if #st.store == 0 then info.note = "Press 4, then L: link the yard" return end
  info.note = ""
  clear()
  scanStore()
  -- look at everything
  local names, furn = {}, {}
  for _, n in ipairs(peripheral.getNames()) do if peripheral.hasType(n, "minecraft:furnace") then furn[#furn + 1] = n; names[#names + 1] = n end end
  for _, l in pairs(st.ports) do for _, n in pairs(l) do names[#names + 1] = n end end
  for _, c in pairs(st.cannon) do names[#names + 1] = c.name end
  for _, n in ipairs(st.other) do names[#names + 1] = n end
  local wall = WALL and wallReady()
  if wall then names[#names + 1] = st.wall.chest end
  wallRecipes(wall)
  local look = listAll(names)
  if wall and next(look[st.wall.chest] or {}) then wallTake(look) scanStore() end
  -- 1. empty the machines
  local jobs, got = {}, {}
  local free, all = 0, 0
  for _, c in ipairs(st.store) do free, all = free + (room[c] or 0), all + (st.size[c] or 0) end
  local tight = free < all * SPARE
  local function drain(n, only, times, busy) -- busy: another product of this machine is short, so nothing may clog it
    for s, q in pairs(look[n] or {}) do
      if not only or only[q.name] then
        local cap = ((wanted[q.name] or busy and not tight) and CAP or tight and not busy and 64 or KEEP) * times
        local k = math.min(q.count, cap - (stock[q.name] or 0) - (got[q.name] or 0))
        if k > 0 then got[q.name] = (got[q.name] or 0) + k; jobs[#jobs + 1] = function() take(n, s, k, q.name) end end
      end
    end
  end
  for f, l in pairs(st.ports) do
    local p = PLOT[f]
    for i, n in pairs(l) do
      local q = p and p.ports[i]
      if q and q.role == "out" then
        local only
        if q.kind == "create:deployer" then only = {} for _, o in ipairs(p.outs) do only[o] = true end end -- not its tool
        local busy = false
        for _, o in ipairs(p.outs) do busy = busy or wanted[o] end
        drain(n, only, (#p.outs > 1 or not q.kind:find("barrel")) and 2 or 1, busy)
      end
    end
  end
  for _, n in ipairs(st.other) do
    for _, q in pairs(look[n] or {}) do st.source[q.name] = true end
    drain(n, nil, 1)
  end
  for _, n in ipairs(furn) do
    local q = look[n] and look[n][3]
    if q then jobs[#jobs + 1] = function() take(n, 3, q.count, q.name) end end
  end
  if #jobs > 0 then batch(jobs) scanStore() end
  tidy()
  -- 2. plan
  wanted = {}
  powered = false
  for _, e in ipairs(G.steps) do if plotOf(e) == "f1_water_power" and G.isDone(e) then powered = true end end
  avail, jobsCraft, jobsSmelt, jobsWall, feed, bring, coming, known = {}, {}, {}, {}, {}, {}, {}, {}
  if wall and st.wall.busy then coming[st.wall.busy.id] = st.wall.busy.n end
  local SM = {}
  for id, l in pairs(RECIPE) do for _, r in ipairs(l) do if r.smelt then SM[r.grid[1]] = id end end end
  for _, n in ipairs(furn) do
    local q = look[n] and look[n][1]
    if q and SM[q.name] then coming[SM[q.name]] = (coming[SM[q.name]] or 0) + q.count end
  end
  local moves = {}
  local function top(n, id, upto, slot) -- fills an inventory up to a number, and asks for what is short
    local have = 0
    for _, q in pairs(look[n] or {}) do if q.name == id then have = have + q.count end end
    local short = upto - have
    if short <= 0 or not look[n] then return end
    local k = math.min(short, avail[id] or stock[id] or 0)
    if k > 0 then avail[id] = (avail[id] or stock[id] or 0) - k; give(id, k, n, slot, moves) look[n]["+" .. id] = { name = id, count = (look[n]["+" .. id] or { count = 0 }).count + k } avail[id] = math.min(avail[id], stock[id]) end
    if short > k then want(id, short - k, { n = 0 }) end
  end
  for f, l in pairs(st.ports) do
    for i, n in pairs(l) do
      local q = PLOT[f] and PLOT[f].ports[i]
      if q and q.role == "fuel" then top(n, q.items[1], f == "f2_power" and (st.together and 64 or FUEL) or 8)
      elseif q and q.role == "tool" then top(n, q.items[1], 1) end
    end
  end
  local order = {}
  for i, c in pairs(st.cannon) do
    local l = look[c.name]
    if c.clear and l then -- a print was taken off: its goods go back first, or the next one is counted wrong
      if next(l) then for s, q in pairs(l) do moves[#moves + 1] = function() take(c.name, s, q.count, q.name) end end c.state = "emptying its chest" else c.clear = nil end
    end
    if c.step and not c.clear then order[#order + 1] = c end
  end
  table.sort(order, function(a, b) return byKey[a.step].i < byKey[b.step].i end)
  for _, c in ipairs(order) do
    local e, l = byKey[c.step], look[c.name]
    c.sent = c.sent or {}
    c.need, c.got, c.lack = 0, 0, nil
    local inside, kinds = {}, 0
    local size, crowd = st.size[c.name], false
    if l and not size then local good, n = pcall(function() return inv(c.name).size() end) size = good and n or 27; st.size[c.name] = size end
    for _, q in pairs(l or {}) do inside[q.name] = (inside[q.name] or 0) + q.count; kinds = kinds + q.count; size = size - 1 end
    local open, missing = false, 0
    local ids = {}
    for id, n in pairs(billOf(e)) do ids[#ids + 1] = { id, n, (c.sent[id] or 0) > 0 and 1 + math.random() or math.random() } end
    table.sort(ids, function(a, b) return a[3] < b[3] end) -- what was never in the chest goes first
    for _, t in ipairs(ids) do
      local id, n = t[1], t[2]
      local left = n - (c.sent[id] or 0)
      c.need, c.got = c.need + n, c.got + math.min(n, c.sent[id] or 0)
      if left > 0 and l then
        open = true
        local here_ = math.min(left, avail[id] or stock[id] or 0)
        avail[id] = (avail[id] or stock[id] or 0) - here_
        local push = math.min(here_, 64 - math.min(64, inside[id] or 0))
        if push > 0 and not inside[id] then
          if size <= 0 then push, crowd = 0, true else size = size - 1 end
        end
        if push > 0 then
          local sent = c.sent
          local k = give(id, push, c.name, nil, moves, function(m) sent[id] = (sent[id] or 0) - m end)
          c.sent[id] = (c.sent[id] or 0) + k
          kinds = kinds + k
        end
        if left > here_ then
          want(id, left - here_, { n = 0 })
          if left - here_ > missing then missing = left - here_; c.lack = id end
        end
      end
    end
    -- is it finished?
    local used = c.got - kinds + (c.extra or 0)
    if c.used ~= used or c.inside ~= kinds then c.used, c.inside, c.since = used, kinds, os.clock() end
    local still = os.clock() - (c.since or os.clock())
    c.state = not l and "chest not found" or open and (c.lack and "waits for " .. short(c.lack) or "printing") or "last blocks"
    -- more kinds of blocks than the chest has slots: when the cannon stands still, some go back and others get their turn
    if crowd and still > 15 and os.clock() - (c.swap or 0) > 15 then
      c.swap = os.clock()
      local list = {}
      for s, q in pairs(l) do list[#list + 1] = { s, q, math.random() } end
      table.sort(list, function(a, b) return a[3] < b[3] end)
      for i = 1, math.min(8, #list) do
        local s, q = list[i][1], list[i][2]
        c.sent[q.name] = math.max(0, (c.sent[q.name] or 0) - q.count)
        moves[#moves + 1] = function() take(c.name, s, q.count, q.name) end
      end
    end
    local rest = kinds <= math.max(16, c.need * 0.04) + (c.extra or 0) -- a few parts are left over at the end, a cannon that hangs leaves more
    -- a block can get lost on its way. What the chest has none of any more is brought once again, a little of each
    if l and AGAIN and not c.finished and still > 60 and used > 0 and (open and not c.once or not open and (c.again or 0) < (rest and 1 or 5)) then
      if open then c.once = true else c.again = (c.again or 0) + 1 end -- while it waits for something else: once, and only what is in stock
      c.since = os.clock()
      for id in pairs(billOf(e)) do
        local k = inside[id] and 0 or math.min(2, c.sent[id] or 0, math.max(stock[id] or 0, (rest or open) and 0 or 1))
        if k > 0 then c.sent[id], c.extra = c.sent[id] - k, (c.extra or 0) + k end
      end
      save()
    end
    if l and kinds > 0 and still > 60 and not c.lack and (open or not rest) then c.state = used <= 0 and "press Play twice" or "stopped. Finished: F, hangs: reload" end -- blocks that stood already are not used up; after a server restart a waiting cannon hangs
    if l and c.finished or MARK and l and not open and (kinds == 0 and still > 20 or used > 0 and rest and still > 120) then
      for s, q in pairs(l) do moves[#moves + 1] = function() take(c.name, s, q.count, q.name) end end
      G.mark(e, true, "auto")
      c.step, c.sent, c.used, c.since, c.finished, c.again, c.extra, c.once = nil, nil, nil, nil, nil, nil, nil, nil
      info.last = e.t
    end
  end
  if wall and AHEAD then
    local go, sum = false, {}
    for _, e in ipairs(G.steps) do
      if e.f and e.f:find("^f2_andesite_alloy") and G.isDone(e) then go = true end
      if not e.up and tonumber(e.part:sub(1, 1)) < 7 and not G.isDone(e) then
        local on = false
        for _, c in pairs(st.cannon) do if c.step == e.k then on = true end end -- that one has asked for itself
        if not on then local b = billOf(e) for _, m in ipairs(WALLMAKES) do sum[m[1]] = (sum[m[1]] or 0) + (b[m[1]] or 0) end end
      end
    end
    if go then for id, n in pairs(sum) do if n > 0 and can(id) then want(id, n, { n = 0 }) end end end -- not before the factory makes the parts itself
  end
  -- too many nuggets become ingots: a full chest behind the washer would stop its redstone too. Too many iron ingots become blocks
  local function press(x, id, r)
    if (stock[x] or 0) > KEEP and (stock[id] or 0) < (id == "minecraft:iron_block" and CAP * 5 or CAP) then -- a block is nine ingots in one place, so many of them are fine
      table.insert(jobsCraft, 1, { id = id, r = r, n = math.floor((stock[x] - KEEP / 2) / 9) })
    end
  end
  for id, l in pairs(RECIPE) do
    for _, r in ipairs(l) do
      local x, k = next(r.need)
      if not r.smelt and x and next(r.need, x) == nil and k == 9 and (x:find("nugget") or x == "minecraft:iron_ingot" and stock[x] and stock[x] > KEEP * 2) then press(x, id, r) end
    end
  end
  local I, B = "minecraft:iron_ingot", "minecraft:iron_block"
  if (stock[I] or 0) < KEEP / 2 and (stock[B] or 0) > 0 then
    table.insert(jobsCraft, 1, { id = I, r = { n = 9, grid = { B }, need = { [B] = 1 } }, n = math.min(stock[B], 14) })
  end
  -- 3. feed the machines. What one of them lacks can put the machine before it on the list, so go on until nothing new comes
  local function feedAll()
    local fed = {}
    while true do
      local f
      for g in pairs(feed) do if not fed[g] then f = g break end end
      if not f then break end
      fed[f] = true
      local p, l, need = PLOT[f], st.ports[f], feed[f]
      for i, n in pairs(l) do
        local q = p.ports[i]
        if q.role == "in" then
          for _, id in ipairs(q.items) do
            if need[id] then top(n, id, math.min(math.ceil(need[id]), (q.kind == "create:basin" or q.kind == "create:deployer") and 16 or 64)) end
          end
        end
      end
    end
  end
  feedAll()
  -- the blocks of the storage lines, once every other print is on a cannon. They come last, or they would take the redstone from the prints
  info.together = nil
  if not st.together then
    local sum, first = {}, nil
    for _, e in ipairs(G.steps) do
      if not e.up and e.bill and tonumber(e.part:sub(1, 1)) < 7 and not G.isDone(e) then
        local on = false
        for _, c in pairs(st.cannon) do on = on or c.step == e.k end
        if not on and not lines(e) then first = nil sum = {} break end
        if lines(e) then first = first or e for id, n in pairs(billOf(e)) do sum[id] = (sum[id] or 0) + n end end
      end
    end
    if first then
      local all, have = 0, 0
      for id, n in pairs(sum) do
        all, have = all + n, have + math.min(n, avail[id] or stock[id] or 0)
        want(id, n, { n = 0 })
      end
      if have >= all then st.together = true else info.together = have / all end
    end
  end
  feedAll()
  -- 4. furnaces: every kind of thing gets its turn
  local empty = {}
  for _, n in ipairs(furn) do if look[n] and not look[n][1] then empty[#empty + 1] = n end end
  local k = 1
  while #empty > 0 and #jobsSmelt > 0 do
    if k > #jobsSmelt then k = 1 end
    local j = jobsSmelt[k]
    local id = j.r.grid[1]
    local n = math.min(j.n, FURNACE)
    local fu = table.remove(empty)
    give(id, n, fu, 1, moves)
    j.n = j.n - n
    if j.n <= 0 then table.remove(jobsSmelt, k) else k = k + 1 end
    look[fu][1] = { name = id, count = n }
  end
  -- something to burn, for every furnace that has work. 2 coal are enough for 16 items
  local smelting, cold = 0, 0
  for _, j in ipairs(jobsSmelt) do smelting = smelting + j.n end
  for _, n in ipairs(furn) do
    local l = look[n]
    if l and l[1] then
      smelting = smelting + l[1].count
      if not l[2] then
        local got_ = 0
        for _, b in ipairs(BURN) do
          if got_ == 0 and (stock[b[1]] or 0) >= b[2] + b[3] then got_ = give(b[1], b[2], n, 2, moves) end
        end
        if got_ == 0 then cold = cold + 1 end
      end
    end
  end
  local coal = (stock["minecraft:coal"] or 0) + (stock["minecraft:charcoal"] or 0)
  if coal < math.min(64, smelting / 8) then
    local k = math.ceil(math.min(64, smelting / 8))
    if machine("minecraft:charcoal") then want("minecraft:charcoal", k, { n = 0 }) else bring["minecraft:coal"] = k end
  end
  if cold > 0 then info.note = cold .. " furnaces need coal" end
  batch(moves)
  if wall then
    if st.wall.busy and os.epoch("utc") - st.wall.busy.t > 600000 then info.note = "The crafting wall stands still: does its water run?" end
    if jobsWall[1] then wallCraft(jobsWall[1], function(t) info.note = t end) end
  end
  -- 5. craft, for a few seconds
  local stop = os.clock() + 6
  info.crafting = nil
  for _, j in ipairs(jobsCraft) do
    while j.n > 0 and os.clock() < stop do
      info.crafting = j.id
      local got_ = craft(j)
      if got_ == 0 then info.note = "Could not craft " .. short(j.id) break end
      j.n = j.n - got_ / j.r.n
      info.crafts = info.crafts + got_
    end
  end
  local list = {}
  for id, n in pairs(bring) do list[#list + 1] = { id, math.ceil(n) } end
  table.sort(list, function(a, b) return a[2] > b[2] end)
  info.bring, info.rounds = list, info.rounds + 1
  if full then info.note = "The chests are full: link one more" end
  save()
end

local function wake()
  while true do
    if WAKE then
      for _, n in ipairs(peripheral.getNames()) do
        if peripheral.hasType(n, "computer") then
          local good, on = pcall(peripheral.call, n, "isOn")
          if good and not on then pcall(peripheral.call, n, "turnOn"); info.woke = (info.woke or 0) + 1 end
        end
      end
    end
    sleep(30)
  end
end

-- ---- screen
local W, H = term.getSize()
local page, sel, linking = 1, 1, nil
local function line(y, text, col)
  if y > H then return end
  term.setCursorPos(1, y)
  if term.isColour() then term.setTextColour(col or colours.white) end
  term.write((text .. (" "):rep(W)):sub(1, W))
end
local function wrap(text)
  local out, l = {}, ""
  for w in text:gmatch("%S+") do
    while #w > W do -- a file name can be longer than the screen
      if l ~= "" then out[#out + 1] = l; l = "" end
      out[#out + 1] = w:sub(1, W); w = w:sub(W + 1)
    end
    if l ~= "" and #l + #w + 1 > W then out[#out + 1] = l; l = w else l = l == "" and w or l .. " " .. w end
  end
  out[#out + 1] = l
  return out
end
local function handList()
  local o = {}
  for _, e in ipairs(G.steps) do
    if (not e.up or WALL and e.f == "early_wall.nbt") and e.hand and G.isDone(e) then
      for i, t in ipairs(e.hand) do if not st.hand[e.k .. i] and not t:find("^Right%-click the") then o[#o + 1] = { e.k .. i, e.t .. ": " .. G.fill(t) } end end
    end
  end
  return o
end
-- modems that still have to be clicked: { title, x, y, z, kinds = { [type] = true }, set = function(type, name), many }
local function clicks()
  local o, y = {}, {}
  local yard = make.yard
  local byPos = {}
  for _, q in ipairs(yard) do
    local k = q[1] .. "," .. q[2] .. "," .. q[3]
    if not byPos[k] then byPos[k] = { t = "Yard", x = q[1], y = q[2], z = q[3], kinds = {}, role = q[4], key = "yard" .. k, set = {} }; y[#y + 1] = byPos[k] end
    byPos[k].kinds[q[5]] = true
    if q[4] == "cannon" then byPos[k].set[q[5]] = { n = q[6], x = q[7], y = q[8], z = q[9] } end
  end
  for _, c in ipairs(y) do if not st.hand[c.key] then o[#o + 1] = c end end
  for _, q in ipairs(make.wall or {}) do -- { x, y, z, kind, name in st.wall }
    local e
    for _, x in ipairs(G.steps) do if x.f == "early_wall.nbt" then e = x end end
    if WALL and e and G.isDone(e) and not st.wall[q[5]] then
      local c = byPos[q[1] .. "," .. q[2] .. "," .. q[3]] or { t = "Crafting wall", x = q[1], y = q[2], z = q[3], kinds = {}, role = "wall", names = {} }
      if not byPos[q[1] .. "," .. q[2] .. "," .. q[3]] then byPos[q[1] .. "," .. q[2] .. "," .. q[3]] = c; o[#o + 1] = c end
      c.kinds[q[4]], c.names[q[4]] = true, q[5]
    end
  end
  for _, e in ipairs(G.steps) do
    local f = plotOf(e)
    if PLOT[f] and not e.up and G.isDone(e) and not linked(f) and not e.f:find("_max", 1, true) then
      local pos = {}
      for i, q in ipairs(PLOT[f].ports) do
        if not (st.ports[f] and st.ports[f][i]) then
          local k = q.x .. "," .. q.y .. "," .. q.z
          if not pos[k] then pos[k] = { t = e.t, x = q.x, y = q.y, z = q.z, kinds = {}, f = f, ports = {}, role = "plot" }; o[#o + 1] = pos[k] end
          pos[k].kinds[q.kind] = true
          pos[k].ports[#pos[k].ports + 1] = { i, q.kind }
        end
      end
    end
  end
  return o
end
local function draw()
  term.setBackgroundColour(colours.black)
  term.clear()
  local s = G.summary()
  local tabs = { "1 Prints", "2 Bring", "3 By hand", "4 Links" }
  local x = 1
  for i, t in ipairs(tabs) do
    term.setCursorPos(x, 1)
    if term.isColour() then term.setTextColour(i == page and colours.yellow or colours.lightGrey) end
    term.write(t); x = x + #t + 1
  end
  local y = 3
  if page == 1 then
    line(2, ("Part %s  %d of %d prints%s"):format(s.part, s.done, s.all, st.paused and "  PAUSED" or ""), colours.lightGrey)
    for i = 1, #st.cannon do
      local c = st.cannon[i]
      if c.step then
        local e = byKey[c.step]
        line(y, ("%s%d %s %d%%"):format(i == sel and ">" or " ", i, e.t, math.floor(100 * (c.got or 0) / math.max(1, c.need or 1))), colours.white)
        line(y + 1, "    " .. (c.state or ""), colours.lightGrey)
        y = y + 2
      elseif not nextPrint() then line(y, ("%s%d free"):format(i == sel and ">" or " ", i), colours.lightGrey); y = y + 1
      else line(y, ("%s%d free: Enter loads a print"):format(i == sel and ">" or " ", i), colours.lime); y = y + 1 end
    end
    if info.together then line(y, ("Storage lines: %d%% of the blocks"):format(math.floor(100 * info.together)), colours.yellow) end
    if info.crafting then line(H - 1, "Crafting " .. short(info.crafting), colours.lightGrey) end
    line(H, info.note ~= "" and info.note or "P pause  F finished  X take it off", info.note ~= "" and colours.orange or colours.grey)
  elseif page == 2 then
    line(2, #info.bring == 0 and "Nothing to bring" or "Put into the yard chests:", colours.lightGrey)
    for i = sel, #info.bring do if y <= H then line(y, ("%6d %s"):format(info.bring[i][2], short(info.bring[i][1]))); y = y + 1 end end
  elseif page == 3 then
    local l = handList()
    line(2, #l == 0 and "Nothing to do by hand" or ("%d of %d. Enter: done"):format(math.min(sel, #l), #l), colours.lightGrey)
    if l[sel] then for _, t in ipairs(wrap(l[sel][2])) do line(y, t); y = y + 1 end end
  else
    local l = clicks()
    local n = 0
    for f in pairs(PLOT) do if linked(f) then n = n + 1 end end
    line(2, ("%d plots linked, %d modems to click"):format(n, #l), colours.lightGrey)
    if linking then
      for _, t in ipairs(wrap(linking)) do line(y, t, colours.yellow); y = y + 1 end
    else
      line(y, "L  click modems now")
      line(y + 1, "O  link one more chest to take goods from")
      line(y + 2, "C  link one more storage chest")
    end
    if info.woke then line(H, info.woke .. " times a computer was switched on again", colours.grey) end
  end
end

local function waitModem(kinds, text)
  linking = text
  draw()
  local got, timer = {}, nil
  local used = {} -- a Portable Storage Interface connects anew whenever its arm docks: what is linked already is not the click
  for _, l in pairs(st.ports) do for _, n in pairs(l) do used[n] = true end end
  for _, c in pairs(st.cannon) do if c.name then used[c.name] = true end end
  for k, n in pairs(st.wall) do if k ~= "busy" then used[n] = true end end
  for _, l in ipairs({ st.store, st.other }) do for _, n in ipairs(l) do used[n] = true end end
  while true do
    local ev, a = os.pullEvent()
    if ev == "peripheral" and not used[a] then
      for k in pairs(kinds) do if peripheral.hasType(a, k) then got[#got + 1] = { k, a } end end
      if #got > 0 then timer = os.startTimer(1) end
    elseif ev == "timer" and a == timer then
      linking = nil
      return got
    elseif ev == "key" and (a == keys.q or a == keys.backspace) then linking = nil return nil
    elseif ev == "key" and a == keys.s then linking = nil return {} end
  end
end
local function linkAll()
  local skipped = {}
  while true do
    local c
    for _, q in ipairs(clicks()) do if not skipped[q.x .. "," .. q.y .. "," .. q.z] then c = q break end end
    if not c then return end
    local kinds = {}
    for k in pairs(c.kinds) do kinds[#kinds + 1] = short(k) end
    local got = waitModem(c.kinds, ("%s: right-click the modem at %s, at the %s. Nothing happens? Its cable comes with a print beside it: S skips it for now. Q stops"):format(c.t, G.fill(("{%d,%d,%d}"):format(c.x, c.y, c.z)), table.concat(kinds, " and ")))
    if not got then return end
    if #got == 0 then skipped[c.x .. "," .. c.y .. "," .. c.z] = true end
    for _, q in ipairs(got) do
      if c.role == "store" then st.store[#st.store + 1] = q[2]; st.hand[c.key] = true
      elseif c.role == "furnace" then st.hand[c.key] = true
      elseif c.role == "wall" then st.wall[c.names[q[1]]] = q[2]
      elseif c.role == "cannon" then
        local t = c.set[q[1]]
        st.cannon[t.n] = st.cannon[t.n] or {}
        st.cannon[t.n].name, st.cannon[t.n].at = q[2], { t.x, t.y, t.z }
        st.hand[c.key] = true
      else
        st.ports[c.f] = st.ports[c.f] or {}
        for _, p in ipairs(c.ports) do if p[2] == q[1] then st.ports[c.f][p[1]] = q[2] end end
      end
    end
    save()
  end
end
local function load(i)
  local c, e = st.cannon[i], nextPrint()
  if not c or c.step or not e then return end
  term.clear()
  local y = 1
  line(y, ("Cannon %d at %s"):format(i, G.fill(("{%d,%d,%d}"):format(c.at[1], c.at[2], c.at[3]))), colours.yellow)
  y = y + 1
  for _, t in ipairs({ e.t .. " (" .. e.part .. ")", "Schematic: " .. e.f, "Position: " .. (G.place(e) or ""), "Rotation: " .. (e.r == 180 and "180" or "none"), "Skip missing blocks: OFF", "Protect Block Entities: " .. (lines(e) and "OFF" or "ON"), "Gunpowder in, then Play twice" }) do
    for _, l in ipairs(wrap(t)) do line(y, l); y = y + 1 end
  end
  line(H, "Enter: done, bring the blocks   Q: back", colours.lime)
  while true do
    local _, k = os.pullEvent("key")
    if k == keys.enter then c.step, c.sent, c.again, c.extra, c.once = e.k, {}, nil, nil, nil; save() return elseif k == keys.q or k == keys.backspace then return end
  end
end
local function ui()
  local t = os.startTimer(1)
  draw()
  while true do
    local ev, a, b, c = os.pullEvent()
    if ev == "timer" and a == t then t = os.startTimer(1) draw()
    elseif ev == "rednet_message" then if G.hear(b, c) then G.save() end
    elseif ev == "key" then
      if a == keys.one or a == keys.two or a == keys.three or a == keys.four then page, sel = a == keys.one and 1 or a == keys.two and 2 or a == keys.three and 3 or 4, 1
      elseif a == keys.up then sel = math.max(1, sel - 1)
      elseif a == keys.down then sel = sel + 1; if page == 1 then sel = math.min(sel, math.max(1, #st.cannon)) end
      elseif a == keys.enter and page == 1 then load(sel)
      elseif a == keys.enter and page == 3 then local l = handList(); if l[sel] then st.hand[l[sel][1]] = true save() end
      elseif a == keys.p and page == 1 then st.paused = not st.paused or nil; save()
      elseif a == keys.f and page == 1 and st.cannon[sel] and st.cannon[sel].step then st.cannon[sel].finished = true; save()
      elseif a == keys.x and page == 1 and st.cannon[sel] then local c = st.cannon[sel] c.finished, c.step, c.sent, c.again, c.extra, c.once, c.used, c.since, c.clear = nil, nil, nil, nil, nil, nil, nil, nil, true; save()
      elseif a == keys.l and page == 4 then linkAll()
      elseif (a == keys.o or a == keys.c) and page == 4 then
        local got = waitModem({ ["inventory"] = true }, "Right-click the modem at that chest. Q stops")
        local used = {}
        for _, n in ipairs(st.store) do used[n] = true end
        for _, n in ipairs(st.other) do used[n] = true end
        for _, q in ipairs(got or {}) do -- not the furnaces beside it
          if not used[q[2]] and not peripheral.hasType(q[2], "minecraft:furnace") then table.insert(a == keys.o and st.other or st.store, q[2]) end
        end
        save()
      elseif a == keys.q then return end
      t = os.startTimer(1)
      draw()
    end
  end
end
local function work()
  while true do
    if not st.paused then
      local good, err = pcall(round)
      if not good then
        if tostring(err):find("Terminated") then error(err, 0) end
        info.note = tostring(err):sub(-W)
        local f = fs.open("growth_build.log", "a")
        if f then f.writeLine(textutils.formatTime(os.time()) .. " " .. tostring(err)) f.close() end
        wraps = {}
      end
    end
    sleep(PAUSE)
  end
end
parallel.waitForAny(ui, work, wake)
term.clear()
term.setCursorPos(1, 1)
