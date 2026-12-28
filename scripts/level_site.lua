-- BUOK Metro site leveller. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/level_site.lua
-- One turtle with a Diamond Pickaxe makes the 64 x 64 square of the factory flat: it digs away what stands on it and fills the holes.
-- How to use it: docs/scripts.md
local version = "0.1.0"

-- Settings you can change
local SIZE = 64                    -- the factory
local YARD = { 19, -7, 50, -1 }    -- the yard north of it, counted from the corner: x, z to x, z. false = without
local FILL = { "dirt", "cobblestone", "cobbled_deepslate", "andesite", "diorite", "granite", "tuff", "stone", "deepslate", "netherrack", "gravel" } -- what it fills with, the first ones first
local CRUISE = 20                  -- between its chest and the work it flies this high above the ground floor. Up there it never digs
local DEEP = 30                    -- fills holes down to this depth
local FUEL_FULL = 5000             -- burns coal up to this
local BURN_LOGS = true             -- burns logs too when there is no coal
local CARRY = 6                    -- stacks of filling it keeps with it while it digs
local FILE, LATER = ".level_site", ".level_later"

if not turtle then print("This needs a turtle.") return end
local args = { ... }
local function short(id) return (id:gsub("^[^:]+:", "")) end
local function set(t) local o = {} for _, n in ipairs(t) do o[n] = true end return o end

-- ---- what it may dig: only what grows and lies there by itself. Everything else belongs to somebody
local EARTH = set{ "dirt", "grass_block", "coarse_dirt", "podzol", "mycelium", "rooted_dirt", "mud", "clay", "sand", "red_sand", "gravel", "stone", "deepslate", "granite", "diorite", "andesite", "tuff", "calcite", "sandstone",
  "red_sandstone", "dripstone_block", "moss_block", "snow_block", "ice", "packed_ice", "basalt", "smooth_basalt", "limestone", "asurine", "crimsite", "ochrum", "veridium", "scoria", "scorchia", "marble" }
local PLANT = set{ "short_grass", "tall_grass", "grass", "fern", "large_fern", "dead_bush", "vine", "snow", "seagrass", "tall_seagrass", "kelp", "kelp_plant", "sugar_cane", "lily_pad", "bamboo", "cactus", "pumpkin", "melon",
  "moss_carpet", "pointed_dripstone", "bee_nest", "cobweb", "sweet_berry_bush", "pink_petals", "leaf_litter", "brown_mushroom", "red_mushroom", "mushroom_stem", "brown_mushroom_block", "red_mushroom_block" }
local TAGS = { "minecraft:leaves", "minecraft:logs", "minecraft:saplings", "minecraft:flowers", "minecraft:small_flowers", "minecraft:tall_flowers", "minecraft:replaceable" }
local function liquid(b) return b.name == "minecraft:water" or b.name == "minecraft:lava" or short(b.name):find("^flowing_") ~= nil end
local function soft(b) -- a plant: nothing to build on
  local n = short(b.name)
  if n:find("^stripped_") then return false end
  if PLANT[n] or n:find("leaves$") or n:find("_log$") or n:find("_wood$") or n:find("sapling$") then return true end
  for _, t in ipairs(TAGS) do if b.tags and b.tags[t] then return true end end
  return false
end
local function natural(b) local n = short(b.name) return EARTH[n] or n:find("_ore$") ~= nil or soft(b) end
local isFill = set(FILL)

-- ---- what it remembers. Directions: 0 north, 1 east, 2 south, 3 west
local st = { i = 1, dug = 0, filled = 0, odd = {}, bad = {}, keep = {}, phase = "dig", j = 1 }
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
local last = ""
local function say(t) if t ~= last then last = t print(t) end end
local function stop(t) save() error(t, 0) end
local DX, DZ = { [0] = 0, 1, 0, -1 }, { [0] = -1, 0, 1, 0 }
local NAME = { [0] = "north", "east", "south", "west" }

-- ---- the site
local function kept(x, z) for _, k in ipairs(st.keep) do if x >= k[1] and z >= k[2] and x <= k[3] and z <= k[4] then return true end end return false end
local function inside(x, z)
  local a, b = x - st.ox, z - st.oz
  return a >= 0 and b >= 0 and a < SIZE and b < SIZE or YARD and a >= YARD[1] and b >= YARD[2] and a <= YARD[3] and b <= YARD[4] or false
end
local cells = {}
local function plan() -- row after row, there and back
  local east = true
  for z = st.oz + (YARD and YARD[2] or 0), st.oz + SIZE - 1 do
    local row = {}
    for x = st.ox, st.ox + SIZE - 1 do if inside(x, z) and not kept(x, z) then row[#row + 1] = x end end
    for n = 1, #row do cells[#cells + 1] = { row[east and n or #row + 1 - n], z } end
    if #row > 0 then east = not east end
  end
end
local function odd(what, x, y, z)
  local t = short(what) .. " at " .. x .. " " .. y .. " " .. z
  for _, o in ipairs(st.odd) do if o == t then return end end
  if #st.odd < 60 then st.odd[#st.odd + 1] = t end
  if y == st.y0 then st.bad[x .. "," .. z] = true end
  say("Not mine to dig: " .. t) save()
end
local function later(i) local f = fs.open(LATER, "a") if f then f.writeLine(tostring(i)) f.close() end end

-- ---- moving
local function right() st.d = (st.d + 1) % 4 save() turtle.turnRight() end
local function left() st.d = (st.d + 3) % 4 save() turtle.turnLeft() end
local function face(d) local t = (d - st.d) % 4 if t == 3 then left() else for _ = 1, t do right() end end end
local function moved(k)
  if k == "up" then st.y = st.y + 1 elseif k == "down" then st.y = st.y - 1 else st.x, st.z = st.x + DX[st.d], st.z + DZ[st.d] end
  st.mv = nil save()
end
local function may(b, x, y, z) -- may it dig this block here?
  if short(b.name):find("turtle") then return false end
  if not inside(x, z) then return x == st.hx and z == st.hz and short(b.name):find("leaves$") ~= nil end -- over its chest: only leaves that grew there
  if kept(x, z) then return false end
  if y < st.y0 then return soft(b) end
  return natural(b)
end
local blocked -- the block that was in the way the last time
local function go(k)
  local move, inspect, dig, attack = turtle.forward, turtle.inspect, turtle.dig, turtle.attack
  if k == "up" then move, inspect, dig, attack = turtle.up, turtle.inspectUp, turtle.digUp, turtle.attackUp
  elseif k == "down" then move, inspect, dig, attack = turtle.down, turtle.inspectDown, turtle.digDown, turtle.attackDown end
  local x, y, z = st.x, st.y, st.z
  if k == "up" then y = y + 1 elseif k == "down" then y = y - 1 else x, z = x + DX[st.d], z + DZ[st.d] end
  blocked = nil
  if kept(x, z) and y < st.y0 + 8 then return false end
  if turtle.getFuelLevel() == 0 then stop("Out of fuel at " .. st.x .. " " .. st.y .. " " .. st.z .. ". Put coal into my first slot, type refuel, then start me again.") end
  for n = 1, 60 do
    -- written down before it moves: when the server stops in between, the fuel tells whether it did
    st.mv = { k = k or "on", f = turtle.getFuelLevel() } save()
    if move() then moved(k or "on") return true end
    st.mv = nil
    local ok, b = inspect()
    if ok and not liquid(b) then
      if may(b, x, y, z) then if dig() then st.dug = st.dug + 1 end
      elseif short(b.name):find("turtle") and n < 40 then sleep(0.5) -- the other one goes on in a moment
      else blocked = b.name save() return false end
    else attack() sleep(0.3) end
  end
  blocked = "something" save()
  return false
end
local function toY(y) while st.y < y do if not go("up") then return false end end while st.y > y do if not go("down") then return false end end return true end
local function toX(x) while st.x ~= x do face(st.x < x and 1 or 3) if not go() then return false end end return true end
local function toZ(z) while st.z ~= z do face(st.z < z and 2 or 0) if not go() then return false end end return true end
local function fly(x, z) -- high up, over everything
  if not toY(math.max(st.y, st.y0 + CRUISE)) then stop("Something is above me (" .. tostring(blocked) .. "). I am at " .. st.x .. " " .. st.y .. " " .. st.z .. ". Please clear it and start me again.") end
  for _ = 1, 60 do
    if toX(x) and toZ(z) then return end
    if not go("up") then break end
  end
  stop("I can't get across at " .. st.x .. " " .. st.y .. " " .. st.z .. ".")
end
local function clear(x, z) return inside(x, z) and not kept(x, z) and not st.bad[x .. "," .. z] end
local function goCell(x, z)
  if st.y < st.y0 and clear(st.x, st.z) then toY(st.y0) end
  if st.y == st.y0 and clear(st.x, st.z) then
    local free, a, b = true, st.x, st.z
    while a ~= x do a = a + (a < x and 1 or -1) free = free and clear(a, b) end
    while b ~= z do b = b + (b < z and 1 or -1) free = free and clear(a, b) end
    if free and toX(x) and toZ(z) then return true end
  end
  if st.x ~= x or st.z ~= z then fly(x, z) end
  return toY(st.y0)
end

-- ---- its chest
local function slots() local n = 0 for i = 1, 16 do if turtle.getItemCount(i) == 0 then n = n + 1 end end return n end
local function has(name) for i = 1, 16 do local q = turtle.getItemDetail(i) if q and short(q.name) == name then return i, q.count end end end
local function filler() for _, n in ipairs(FILL) do local i = has(n) if i then return i end end end
local function away() return math.abs(st.x - st.hx) + math.abs(st.z - st.hz) end
local function goHome()
  if st.x ~= st.hx or st.z ~= st.hz then fly(st.hx, st.hz) end
  if not toY(st.hy) then stop("Something is in my place (" .. tostring(blocked) .. "). I am above it.") end
  face(st.hd)
end
local function box() local b = peripheral.hasType("front", "inventory") and peripheral.wrap("front") if not b then stop("My chest is not in front of me.") end return b end
local function fetch(name, n) -- brings up to n of a thing out of the chest
  local b, got = box(), 0
  for i, q in pairs(b.list()) do
    if got < n and short(q.name) == name then
      if i ~= 1 then -- a turtle can only take from the first slot
        if b.list()[1] then
          local l = b.list()
          for k = 2, b.size() do if not l[k] then b.pushItems("front", 1, 64, k) break end end
          if b.list()[1] then return got end
        end
        b.pushItems("front", i, 64, 1)
      end
      local s for k = 1, 16 do if turtle.getItemCount(k) == 0 then s = k break end end
      if not s then return got end
      turtle.select(s)
      turtle.suck(math.min(64, n - got))
      got = got + turtle.getItemCount(s)
    end
  end
  return got
end
local FUEL = { coal = 80, charcoal = 80, coal_block = 800 }
local function burn(want)
  for i = 1, 16 do
    local q = turtle.getItemDetail(i)
    local v = q and (FUEL[short(q.name)] or BURN_LOGS and short(q.name):find("_log$") and 15)
    if v and turtle.getFuelLevel() < want then turtle.select(i) turtle.refuel(math.min(q.count, math.ceil((want - turtle.getFuelLevel()) / v))) end
  end
end
local function need() return 4 * CRUISE + 2 * away() + 400 end -- enough for a good piece of work and the way back
local function refuel()
  if turtle.getFuelLevel() == "unlimited" then return end
  while turtle.getFuelLevel() < FUEL_FULL / 2 do
    burn(FUEL_FULL)
    if turtle.getFuelLevel() >= FUEL_FULL / 2 then break end
    local names, n = { "coal", "charcoal", "coal_block" }, 0
    if BURN_LOGS then for _, q in pairs(box().list()) do if q.name:find("_log$") then names[#names + 1] = short(q.name) end end end
    for _, k in ipairs(names) do if n == 0 and slots() > 0 then n = fetch(k, 64) end end
    if n == 0 then
      if turtle.getFuelLevel() >= 900 then return end
      say("I need fuel: please put coal or charcoal into my chest.") sleep(15)
    end
  end
end
local function unload(keepFill)
  local kept1, k = false, 0
  for i = 1, 16 do
    local q = turtle.getItemDetail(i)
    if q then
      local n = short(q.name)
      if n == "chest" and not kept1 then kept1 = true if q.count > 1 then turtle.select(i) turtle.drop(q.count - 1) end
      elseif isFill[n] and k < keepFill then k = k + 1
      else
        turtle.select(i)
        while turtle.getItemCount(i) > 0 and not turtle.drop() do say("My chest is full: please take something out of it.") sleep(10) end
      end
    end
  end
end
local function trip(fillOnly, open) -- home, empty, full again
  goHome()
  burn(FUEL_FULL)
  unload(fillOnly and 16 or CARRY)
  refuel()
  if fillOnly then
    while true do
      for _, n in ipairs(FILL) do while slots() > 2 and fetch(n, 64) > 0 do end end
      if filler() then break end
      say("Please put dirt or cobblestone into my chest: " .. open .. " places are still too low.") sleep(15)
    end
  end
end
local function tired() return turtle.getFuelLevel() ~= "unlimited" and turtle.getFuelLevel() < away() + 2 * CRUISE + 200 end

-- ---- the work in one place
local function cut() -- false when another turtle is in the way
  local free = true
  if st.peak then toY(st.peak) end -- it was stopped on the way up: there is more above
  while true do
    local ok, b = turtle.inspectUp()
    if not ok or liquid(b) then break end
    if not may(b, st.x, st.y + 1, st.z) then if short(b.name):find("turtle") then free = false else odd(b.name, st.x, st.y + 1, st.z) end break end
    st.peak = st.y + 1
    if not go("up") then break end
  end
  st.peak = nil
  toY(st.y0)
  return free
end
local function low() local ok, b = turtle.inspectDown() return not ok or liquid(b) or soft(b) end
local function fill() -- true when the ground is closed
  if not low() then return true end
  if not filler() then return false end
  while low() and st.y > st.y0 - DEEP do if not go("down") then break end end
  while st.y < st.y0 do
    local s = filler()
    if not s then toY(st.y0) return false end
    if not go("up") then return false end
    turtle.select(s)
    local ok
    for _ = 1, 8 do ok = turtle.placeDown() if ok then break end turtle.attackDown() sleep(0.3) end
    if ok then st.filled = st.filled + 1 elseif low() then toY(st.y0) return false end
  end
  return not low()
end
local function work(i) -- true when this place is finished
  local x, z = cells[i][1], cells[i][2]
  if not goCell(x, z) then
    if blocked and not blocked:find("turtle") and blocked ~= "something" then odd(blocked, st.x, st.y - 1, st.z) st.bad[x .. "," .. z] = true save() return true end
    return false
  end
  local free = cut()
  return fill() and free
end

-- ---- which way it looks: a chest it puts down looks back at it
local WORLD = { north = 0, east = 1, south = 2, west = 3 }
local function compass()
  local up = { turtle.inspectUp, turtle.digUp, turtle.placeUp }
  local down = { turtle.inspectDown, turtle.digDown, turtle.placeDown }
  if st.chest then -- it was stopped while its chest stood there
    local w = st.chest == "up" and up or down
    local ok, b = w[1]() if ok and short(b.name) == "chest" then w[2]() end
    st.chest = nil save()
  end
  local s = has("chest")
  if not s then return end
  for n, w in ipairs{ up, down } do
    local ok, b = w[1]()
    if not ok or liquid(b) then
      st.chest = n == 1 and "up" or "down" save()
      turtle.select(s)
      if w[3]() then
        ok, b = w[1]()
        w[2]()
        st.chest = nil save()
        local d = ok and b.state and WORLD[b.state.facing or ""]
        if d then return (d + 2) % 4 end
      end
      st.chest = nil save()
    end
  end
end

-- ---- start
if args[1] == "status" then
  if not st.go then print("Not started yet.") return end
  plan()
  print("Site leveller " .. version .. ": " .. (st.phase == "dig" and "place " .. st.i .. " of " .. #cells or st.phase) .. ", dug " .. st.dug .. ", filled " .. st.filled)
  for _, o in ipairs(st.odd) do print("Left alone: " .. o) end
  return
elseif args[1] == "again" and st.go then -- looks at every place once more
  st.i, st.j, st.phase, st.odd, st.bad = 1, 1, "dig", {}, {} save()
  if fs.exists(LATER) then fs.delete(LATER) end
elseif args[1] == "forget" then
  if fs.exists(FILE) then fs.delete(FILE) end if fs.exists(LATER) then fs.delete(LATER) end
  print("Forgotten. Start me again for another place.") return
end
local function ask(q, n)
  while true do
    print(q)
    local o = {} for v in read():gmatch("%-?%d+") do o[#o + 1] = tonumber(v) end
    if #o == n or #o == 0 and n == 4 then return o end
    print("I need " .. n .. " numbers with spaces between them.")
  end
end
local function yes(q) while true do write(q .. " (y/n) ") local a = read():lower() if a:find("^y") then return true elseif a:find("^n") then return false end end end

print("Site leveller " .. version)
local awake = st.set
if not st.set then
  -- level_site X Z Y [keep X Z X Z] [at X Y Z]
  local a, mode = { site = {}, keep = {}, at = {} }, "site"
  for _, v in ipairs(args) do if a[v] then mode = v elseif tonumber(v) then a[mode][#a[mode] + 1] = tonumber(v) end end
  local s = #a.site == 3 and a.site or ask("Lowest X, lowest Z and Y of the ground floor of the factory?", 3)
  st.ox, st.oz, st.y0 = s[1], s[2], s[3]
  st.keep = {}
  if #a.keep == 0 and #a.site ~= 3 then a.keep = ask("A corner I must not touch: X Z to X Z? (Enter = none)", 4) end
  for n = 1, #a.keep - 3, 4 do local k = a.keep st.keep[#st.keep + 1] = { math.min(k[n], k[n + 2]), math.min(k[n + 1], k[n + 3]), math.max(k[n], k[n + 2]), math.max(k[n + 1], k[n + 3]) } end
  local p = #a.at == 3 and a.at or ask("Where am I: X, Y and Z of my own block?", 3)
  st.x, st.y, st.z = p[1], p[2], p[3]
  st.hx, st.hy, st.hz = p[1], p[2], p[3]
  if inside(st.x, st.z) then print("I stand on the site. Please put me and my chest beside it, then start me again.") return end
  box()
  st.d = compass()
  if not st.d then print("Please put one more chest into my inventory and leave the block above me free. I find out with it which way I look.") return end
  st.hd, st.set = st.d, true save()
end
local function begin()
  print("I am at " .. st.x .. " " .. st.y .. " " .. st.z .. " and look " .. NAME[st.d] .. ".")
  print("Site: X " .. st.ox .. " to " .. st.ox + SIZE - 1 .. ", Z " .. st.oz .. " to " .. st.oz + SIZE - 1 .. (YARD and ", yard X " .. st.ox + YARD[1] .. " to " .. st.ox + YARD[3] .. ", Z " .. st.oz + YARD[2] .. " to " .. st.oz + YARD[4] or "") .. ". Free from Y " .. st.y0 .. " up, ground up to Y " .. st.y0 - 1 .. ".")
  for _, k in ipairs(st.keep) do print("I leave X " .. k[1] .. " to " .. k[3] .. ", Z " .. k[2] .. " to " .. k[4] .. " alone.") end
  burn(1000)
  if turtle.getFuelLevel() ~= "unlimited" and turtle.getFuelLevel() < 1000 then refuel() end
  if not st.flown and yes("Shall I fly round the edge first, without digging?") then
    local x1, z1, x2, z2 = st.ox, st.oz + (YARD and YARD[2] or 0), st.ox + SIZE - 1, st.oz + SIZE - 1
    for _, c in ipairs{ { x1, z1 }, { x2, z1 }, { x2, z2 }, { x1, z2 }, { x1, z1 } } do fly(c[1], c[2]) end
    goHome()
    st.flown = true save()
  end
  if not yes("Shall I start digging?") then if fs.exists(FILE) then fs.delete(FILE) end return end
  st.go = true save()
end
plan()
if awake then -- started again: where is it, and which way does it look?
  if st.mv then if turtle.getFuelLevel() == st.mv.f - 1 then moved(st.mv.k) else st.mv = nil save() end end
  local d = compass()
  if d then st.d = d save() end
  if not st.go then goHome() end
end
if not st.go then begin() if not st.go then return end end

if st.phase == "dig" then
  if away() == 0 and st.y == st.hy then trip(false) end
  local z
  while st.i <= #cells do
    if slots() < 2 or tired() then trip(false) end
    if cells[st.i][2] ~= z then z = cells[st.i][2] say("Z " .. z .. ", " .. math.floor(100 * st.i / #cells) .. " %, dug " .. st.dug .. ", filled " .. st.filled .. ", fuel " .. turtle.getFuelLevel()) end
    if not work(st.i) then later(st.i) end
    st.i = st.i + 1 save()
  end
  st.phase, st.j = "fill", 1 save()
end
if st.phase == "fill" then
  local list, f = {}, fs.exists(LATER) and fs.open(LATER, "r")
  if f then for v in (f.readAll() or ""):gmatch("%d+") do list[#list + 1] = tonumber(v) end f.close() end
  say(#list .. " places are still to be filled")
  local tries = 0
  while st.j <= #list do
    if not filler() or slots() < 1 or tired() then trip(true, #list - st.j + 1) end
    if work(list[st.j]) then st.j, tries = st.j + 1, 0
    elseif filler() then -- not for want of filling: something is in the way
      tries = tries + 1 sleep(2)
      if tries > 5 then local c = cells[list[st.j]] odd("something", c[1], st.y0, c[2]) st.j, tries = st.j + 1, 0 end
    end
    save()
  end
  st.phase = "done" save()
end
goHome()
unload(0)
say("Done: the site is level. Dug " .. st.dug .. ", filled " .. st.filled .. ".")
if #st.odd > 0 then print("I left " .. #st.odd .. " things alone that are not mine. See them with: level_site status") end
