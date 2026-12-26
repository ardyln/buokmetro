-- BUOK Metro growth tracker. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/growth.lua
-- Shows the next print of the factory with its position, what to bring and what to do by hand, keeps the list of what
-- stands and of the upgrades, and lets a turtle with a Geo Scanner look by itself. Runs on a turtle or a computer, and
-- factory.lua uses it for its Growth page. Needs growth_data.lua beside it. How to use it: docs/scripts.md
local version = "0.1.1"

-- Settings you can change
local HOME = { 32, 0, 44 }     -- where the turtle waits, counted from the corner of the factory. Keep 32, and the last number between 26 and 46
local ENOUGH = 0.8             -- a print stands when this share of the blocks looked at is there
local WIRELESS = true          -- share the list with the factory computer over a wireless modem
local CHANNEL = "buok_growth"  -- name of the shared list. Give each factory its own if two are near each other
local FILE = ".growth"         -- the list itself
local FLIGHT = ".growth_fly"   -- where the turtle is, so that it finds home after a restart
local DATA = "growth_data.lua"

local G = { version = version, steps = {}, data = nil }
local state = { done = {} }
local byKey = {}

local ACC, SHARD, DIAMOND, INF = "mysticalagriculture:inferium_growth_accelerator", "mysticalagriculture:prosperity_shard", "minecraft:diamond", "mysticalagriculture:inferium_essence"

-- ---- the list

local function dir() return fs.getDir(shell and shell.getRunningProgram() or "") end
local function readTable(path)
  if not fs.exists(path) then return nil end
  local f = fs.open(path, "r")
  local t = textutils.unserialize(f.readAll() or "")
  f.close()
  return type(t) == "table" and t or nil
end
local function writeTable(path, t)
  local f = fs.open(path .. ".new", "w")
  if not f then return end
  f.write(textutils.serialize(t, { compact = true }))
  f.close()
  if fs.exists(path) then fs.delete(path) end
  fs.move(path .. ".new", path)
end

function G.load(where)
  local path = fs.combine(where or dir(), DATA)
  if not fs.exists(path) then path = DATA end
  if not fs.exists(path) then return false, DATA .. " is missing" end
  local chunk, why = loadfile(path, "t", {})
  if not chunk then return false, why end
  G.data = chunk()
  G.steps = G.data.steps
  for i, e in ipairs(G.steps) do e.i = i; byKey[e.k] = e end
  state = readTable(FILE) or state
  state.done = state.done or {}
  return true
end

function G.save() writeTable(FILE, state) end
function G.origin(x, y, z)
  if x then state.origin = { x, y, z }; G.save() end
  return state.origin
end
function G.isDone(e) local d = state.done[e.k]; return d ~= nil and d.v == true end
function G.count(e) local d = state.done[e.k]; return d and (d.n or (d.v and e.acc)) or 0 end

-- shards it still takes
function G.shards(e)
  if e.acc then return G.isDone(e) and 0 or 4 * math.ceil(math.max(0, e.acc - G.count(e)) / 3) end
  return e.shards or 0
end

-- v: true = stands. by: "hand", "scan" or "auto". n: how many accelerators are there
function G.mark(e, v, by, n)
  local d = state.done[e.k]
  if d and d.v == v and d.n == n then return false end
  state.done[e.k] = { v = v, n = n, by = by, t = os.epoch("utc") }
  G.save()
  G.send()
  return true
end

function G.next()
  for _, e in ipairs(G.steps) do if not e.up and not G.isDone(e) then return e end end
end

function G.find(file)
  for _, e in ipairs(G.steps) do if e.f == file and not e.up then return e end end
end

-- what the factory computer can tell by itself. f.slots: slot -> module that is linked there, f.storage: the storage answers,
-- f.power: SU the boilers can give, f.drives: places for disks, f.signs: floor -> has displays. What you marked by hand stays
function G.auto(f)
  local t, changed = os.epoch("utc"), false
  local function tick(e)
    local d = e and state.done[e.k]
    if not e or d and (d.v or d.by == "hand") then return end
    state.done[e.k] = { v = true, by = "auto", t = t }
    changed = true
  end
  local store = G.find("f3_storage.nbt")
  for _, e in ipairs(G.steps) do
    if not e.up and e.slot and f.slots[e.slot] == e.t then tick(e) end
    if not e.up and f.storage and store and e.i <= store.i then tick(e) end -- the storage room comes after all of these
    if e.up and e.f and e.f:find("slot_signs", 1, true) and f.signs[e.fl] then tick(e) end
  end
  for slot in pairs(f.slots) do -- a module can only be linked once its floor has the storage lines
    if slot ~= "F3-ST-ALT" then tick(G.find("f" .. slot:sub(2, 2) .. "_storage_parts.nbt")) end
  end
  if (f.power or 0) > 250000 then tick(G.find("f2_power_max.nbt")) end
  if (f.drives or 0) >= 90 then tick(G.find("f3_storage_max.nbt")) end
  if changed then G.save(); G.send() end
  return changed
end

-- everything needed before e counts as done too
function G.upto(e)
  local t = os.epoch("utc")
  for _, o in ipairs(G.steps) do
    if o == e then break end
    if not o.up and not G.isDone(o) then state.done[o.k] = { v = true, by = "hand", t = t } end
  end
  G.save()
  G.send()
end

function G.summary()
  local s = { done = 0, all = 0, upDone = 0, upAll = 0, shards = 0, upShards = 0, partDone = 0, partAll = 0 }
  local nxt = G.next()
  s.next, s.part = nxt, nxt and nxt.part or "all"
  for _, e in ipairs(G.steps) do
    local d = G.isDone(e)
    if e.up then
      s.upAll = s.upAll + 1
      if d then s.upDone = s.upDone + 1 else s.upShards = s.upShards + G.shards(e) end
    else
      s.all = s.all + 1
      if d then s.done = s.done + 1 else s.shards = s.shards + G.shards(e) end
      if e.part == s.part then s.partAll = s.partAll + 1; if d then s.partDone = s.partDone + 1 end end
    end
  end
  return s
end

-- upgrades of parts that are reached and not done, in the order of the list
function G.upgrades()
  local out, nxt = {}, G.next()
  for _, e in ipairs(G.steps) do
    if nxt and e.i > nxt.i then break end
    if e.up and not G.isDone(e) then out[#out + 1] = e end
  end
  return out
end

-- what an upgrade or print takes: a list of { name, count }
function G.bill(e, stock)
  local out, names = {}, G.data.names
  if e.acc then
    local left = math.max(0, e.acc - G.count(e) - (stock and stock[ACC] or 0))
    local n = math.ceil(left / 3)
    if n > 0 then
      out[1], out[2], out[3] = { SHARD, 4 * n }, { DIAMOND, n }, { INF, 6 * n }
    end
  elseif e.shards and not (e.up and stock) then
    out[1] = { SHARD, e.shards }
  end
  local b = e.bill or {}
  for i = 1, #b, 2 do out[#out + 1] = { names[b[i]], b[i + 1], G.data.craft[b[i]] } end
  return out
end

-- which of it is not in the storage. What the storage can craft by itself is not counted as missing
function G.missing(e, stock)
  local out = {}
  for _, q in ipairs(G.bill(e, stock)) do
    local have = stock[q[1]] or 0
    if have < q[2] and not q[3] then out[#out + 1] = { q[1], q[2] - have } end
  end
  return out
end

function G.short(id) return (id:gsub("^[^:]+:", ""):gsub("_", " ")) end
function G.place(e)
  local o = state.origin
  if not e.f then return nil end
  if not o then return ("corner + %d %d %d"):format(e.x, e.y, e.z) end
  return ("%d %d %d"):format(o[1] + e.x, o[2] + e.y, o[3] + e.z)
end
function G.fill(text)
  local o = state.origin
  return (text:gsub("{(%-?%d+),(%-?%d+),(%-?%d+)}", function(x, y, z)
    if not o then return "corner + " .. x .. " " .. y .. " " .. z end
    return (o[1] + x) .. " " .. (o[2] + y) .. " " .. (o[3] + z)
  end))
end
function G.set(q) -- one line of "what to set"
  local o = state.origin or { 0, 0, 0 }
  return ("%s %d %d %d: %s"):format(q[1], o[1] + q[2], o[2] + q[3], o[3] + q[4], q[5])
end
-- upgrades of one building slot, for the panel of a module
function G.slot(id)
  local out = {}
  for _, e in ipairs(G.steps) do if e.slot == id and e.up then out[#out + 1] = e end end
  return out
end

-- ---- sharing the list

local open = false
function G.open()
  if not WIRELESS or not rednet then return false end
  local m = peripheral.find("modem", function(_, p) return p.isWireless() end)
  if m then rednet.open(peripheral.getName(m)); open = true end
  return open
end
function G.send(hello)
  if open then rednet.broadcast({ hello = hello, done = state.done, origin = state.origin }, CHANNEL) end
end
-- takes a rednet message. The newer mark wins. Returns true when something changed
function G.hear(msg, channel)
  if channel ~= CHANNEL or type(msg) ~= "table" or type(msg.done) ~= "table" then return false end
  local changed = false
  for k, d in pairs(msg.done) do
    local mine = state.done[k]
    if byKey[k] and type(d) == "table" and type(d.t) == "number" and type(d.v) == "boolean" and (not mine or d.t > mine.t) then
      state.done[k] = { v = d.v, n = type(d.n) == "number" and d.n or nil, by = tostring(d.by), t = d.t }
      changed = true
    end
  end
  local o = msg.origin
  if not state.origin and type(o) == "table" and tonumber(o[1]) and tonumber(o[2]) and tonumber(o[3]) then state.origin = { o[1], o[2], o[3] }; changed = true end
  if changed then G.save() end
  if msg.hello then G.send() end
  return changed
end

if ... == "library" then return G end

-- ---- the turtle: flying and looking

local function stop(text) error(text, 0) end
local at -- where it is, counted from the corner of the factory; d: 0 = east, 1 = south, 2 = west, 3 = north
local trail = {} -- corners of the way back
local STEP = { [0] = { 1, 0, 0 }, { 0, 0, 1 }, { -1, 0, 0 }, { 0, 0, -1 } }

local function remember(moving) writeTable(FLIGHT, { at = at, trail = trail, moving = moving, fuel = turtle.getFuelLevel() }) end

local function turn(d)
  while at.d ~= d do
    local right = (d - at.d) % 4 ~= 3
    at.d = nil -- unknown until the turn is over
    local old = trail.d
    remember()
    if right then turtle.turnRight() else turtle.turnLeft() end
    at.d = (old + (right and 1 or -1)) % 4
    trail.d = at.d
    remember()
  end
end

local function step(dx, dy, dz)
  local go = dy > 0 and turtle.up or dy < 0 and turtle.down or turtle.forward
  if dy == 0 then turn(dx > 0 and 0 or dz > 0 and 1 or dx < 0 and 2 or 3) end
  remember({ dx, dy, dz })
  for try = 1, 20 do
    if go() then
      at.x, at.y, at.z = at.x + dx, at.y + dy, at.z + dz
      remember()
      return true
    end
    if turtle.getFuelLevel() == 0 then break end
    if try < 20 then sleep(0.5) end -- probably a player or an animal
  end
  remember()
  return false
end

local function sign(n) return n > 0 and 1 or n < 0 and -1 or 0 end
local function fly(x, y, z)
  while at.y ~= y do if not step(0, sign(y - at.y), 0) then return false end end
  while at.x ~= x do if not step(sign(x - at.x), 0, 0) then return false end end
  while at.z ~= z do if not step(0, 0, sign(z - at.z)) then return false end end
  return true
end

local scanner
local function look()
  scanner = scanner or peripheral.find("geo_scanner") or stop("This needs a Geo Scanner on the turtle.")
  local why
  for _ = 1, 20 do
    local list
    list, why = (scanner.scanBlocks or scanner.scan)(8) -- scanBlocks: Advanced Peripherals 0.8
    if list then
      local seen = {}
      for _, b in ipairs(list) do seen[b.x .. "," .. b.y .. "," .. b.z] = b.name end
      return seen
    end
    sleep(0.5)
  end
  stop("The Geo Scanner does not answer: " .. tostring(why))
end

-- Which way does it look? Take one step and see which way the blocks moved
local function findFacing()
  local a, turned = look(), 0
  while not turtle.forward() do
    turned = turned + 1
    if turned == 4 then stop("I am walled in and can't find out which way I look.") end
    turtle.turnRight()
  end
  local b = look()
  turtle.back()
  local score = {}
  for d = 0, 3 do
    local n, s = 0, STEP[d]
    for k, name in pairs(b) do
      local x, y, z = k:match("(%-?%d+),(%-?%d+),(%-?%d+)")
      if a[(x + s[1]) .. "," .. y .. "," .. (z + s[3])] == name then n = n + 1 end
    end
    score[#score + 1] = { n, d }
  end
  table.sort(score, function(p, q) return p[1] > q[1] end)
  if score[1][1] <= score[2][1] then stop("Everything around me looks the same, so I can't find out which way I look. Print more of the factory first.") end
  at.d = score[1][2]
  trail.d = at.d
  remember()
  return a
end

local function route(p)
  local n, x, street, z = p[1], p[2], p[3], p[4]
  local cx, y = HOME[1], 10 * n - 5
  local w = { { cx, 5, HOME[3] } }
  local function add(...) w[#w + 1] = { ... } end
  if n > 1 then
    add(cx, 5, 25)
    for f = 2, n do -- through the open stairwell
      add(cx, 10 * f - 14, 25)
      add(cx - 2, 10 * f - 14, 25)
      add(cx - 2, 10 * f - 6, 25)
      add(cx, 10 * f - 6, 25)
      add(cx, 10 * f - 5, 25)
    end
  end
  add(cx, y, street)
  w.hub = #w
  add(x, y, street)
  add(x, y, z)
  return w
end
local function same(a, b) return a and b and a[1] == b[1] and a[2] == b[2] and a[3] == b[3] end
local function back() -- to the corner before
  trail[#trail] = nil
  local p = trail[#trail] or HOME
  return fly(p[1], p[2], p[3])
end
local function goHome()
  while #trail > 0 do
    if not back() then stop(("Something is in my way at %s. Clear it and run: growth home"):format(G.fill(("{%d,%d,%d}"):format(at.x, at.y, at.z)))) end
  end
  fs.delete(FLIGHT)
end
local function flyTo(w)
  local k = 0
  while same(trail[k + 1], w[k + 1]) do k = k + 1 end
  local street = k >= w.hub and #trail > w.hub -- the same street: no need to go back to the middle
  while #trail > (street and w.hub + 1 or k) do if not back() then return false end end
  if street then trail[#trail] = nil end
  for i = #trail + 1, #w do
    trail[i] = w[i]
    if not fly(w[i][1], w[i][2], w[i][3]) then
      trail[i] = nil
      local p = trail[#trail] or HOME
      if not fly(p[1], p[2], p[3]) then stop("Something is in my way, on both sides. Clear it and run: growth home") end
      return false
    end
  end
  return true
end
local function length(w)
  local n, p = 0, HOME
  for _, q in ipairs(w) do n = n + math.abs(q[1] - p[1]) + math.abs(q[2] - p[2]) + math.abs(q[3] - p[3]); p = q end
  return n
end

-- Is the turtle where it thinks? Compares a look with the prints that stand
local function atRightPlace(seen)
  local hit, all = 0, 0
  for _, e in ipairs(G.steps) do
    if e.see and not e.up and G.isDone(e) then
      for i = 1, #e.see, 4 do
        local a, b, c = e.see[i] - at.x, e.see[i + 1] - at.y, e.see[i + 2] - at.z
        if math.abs(a) < 9 and math.abs(b) < 9 and math.abs(c) < 9 then
          all = all + 1
          if seen[a .. "," .. b .. "," .. c] == G.data.names[e.see[i + 3]] then hit = hit + 1 end
        end
      end
    end
  end
  if all >= 8 and hit < all * 0.4 then
    fs.delete(FLIGHT)
    stop("I am not where I should be, or the corner of the factory is wrong. Put me at " .. G.fill(("{%d,%d,%d}"):format(HOME[1], HOME[2], HOME[3])) .. " and start again.")
  end
end

local function wake()
  local old = readTable(FLIGHT)
  if old and old.at then -- it was stopped on the way
    at, trail = old.at, old.trail or {}
    local m = old.moving
    if m and type(old.fuel) == "number" and turtle.getFuelLevel() < old.fuel then at.x, at.y, at.z = at.x + m[1], at.y + m[2], at.z + m[3] end
    atRightPlace(findFacing())
    if #trail > 0 then local p = trail[#trail]; if not fly(p[1], p[2], p[3]) then stop("Something is in my way.") end end
    goHome()
  end
end

-- how much of one entry is in a look taken at x, y, z. nil: too far away to tell
local function compare(e, seen, x, y, z)
  local hit, all, names = 0, 0, G.data.names
  for i = 1, #e.see, 4 do
    local a, b, c = e.see[i] - x, e.see[i + 1] - y, e.see[i + 2] - z
    if math.abs(a) > 8 or math.abs(b) > 8 or math.abs(c) > 8 then return nil end
    all = all + 1
    if seen[a .. "," .. b .. "," .. c] == names[e.see[i + 3]] then hit = hit + 1 end
  end
  return hit, all
end
function G.verdict(e, hit, all) return hit >= (e.all and all or math.ceil(all * ENOUGH)) end

-- flies to the entries and looks. say(text) gets the news. Returns { [key] = { hit, all } }
function G.check(list, say)
  if not turtle then stop("Only a turtle can look by itself.") end
  wake()
  local spots, order, need, prev = {}, {}, 0, 0
  for _, e in ipairs(list) do
    if e.see then
      local k = table.concat(e.at, ",")
      if not spots[k] then spots[k] = e.at; order[#order + 1] = k end
    end
  end
  table.sort(order, function(p, q)
    local a, b = spots[p], spots[q]
    for i, j in ipairs({ 1, 3, 2, 4 }) do if a[j] ~= b[j] then return a[j] < b[j] end end
    return false
  end)
  local far = 0
  for _, k in ipairs(order) do
    local w = route(spots[k])
    far = math.max(far, length(w))
    need = need + 2 * length({ w[w.hub], w[#w - 1], w[#w] }) - 2 * length({ w[w.hub] })
  end
  need = need + 2 * far + 60
  for s = 1, 16 do
    if turtle.getFuelLevel() == "unlimited" or turtle.getFuelLevel() >= need then break end
    turtle.select(s)
    while turtle.getFuelLevel() < need and turtle.refuel(1) do end
  end
  turtle.select(1)
  if turtle.getFuelLevel() ~= "unlimited" and turtle.getFuelLevel() < need then stop(("I need %d more fuel, about %d charcoal. Put it in me."):format(need - turtle.getFuelLevel(), math.ceil((need - turtle.getFuelLevel()) / 80))) end
  at = { x = HOME[1], y = HOME[2], z = HOME[3] }
  trail = {}
  say("Finding out which way I look")
  atRightPlace(findFacing())
  local found, blocked = {}, {}
  for i, k in ipairs(order) do
    say(("Looking, stop %d of %d"):format(i, #order))
    if flyTo(route(spots[k])) then
      local seen = look()
      for _, e in ipairs(list) do
        if e.see and (not found[e.k] or table.concat(e.at, ",") == k) then
          local h, n = compare(e, seen, at.x, at.y, at.z)
          if h then found[e.k] = { h, n } end
        end
      end
    else
      blocked[#blocked + 1] = k
    end
  end
  say("Flying home")
  goHome()
  return found, blocked
end

-- looks and writes it down. Nothing is unmarked by itself: what is marked but not there comes back as a list
function G.checkAndMark(list, say)
  local found, blocked = G.check(list, say)
  local news, gone = {}, {}
  for _, e in ipairs(list) do
    local r = found[e.k]
    if r then
      local ok = G.verdict(e, r[1], r[2])
      if e.acc then
        if G.mark(e, ok, "scan", r[1]) then news[#news + 1] = e end
      elseif ok then
        if not G.isDone(e) then G.mark(e, true, "scan"); news[#news + 1] = e end
      elseif G.isDone(e) then
        gone[#gone + 1] = e
      end
    end
  end
  return news, gone, blocked, found
end

-- ---- commands

local ok, why = G.load()
if not ok then stop(why .. ". Download it with: wget https://raw.githubusercontent.com/ardyln/buokmetro/factory/scripts/growth_data.lua") end
G.open()
local args = { ... }
if args[1] == "origin" and tonumber(args[4]) then
  G.origin(tonumber(args[2]), tonumber(args[3]), tonumber(args[4]))
  print("Corner of the factory: " .. table.concat(state.origin, " "))
  return
elseif args[1] == "home" then
  wake()
  print("I am home.")
  return
elseif args[1] == "check" then
  local list = args[2] == "all" and G.steps or { G.next() }
  local news, gone, blocked, found = G.checkAndMark(list, print)
  for _, e in ipairs(#list < 5 and list or news) do
    local r = found[e.k]
    print(("%s %s: %s"):format(e.part, e.t, r and (r[1] .. " of " .. r[2] .. " blocks" .. (G.isDone(e) and ", done" or "")) or "not seen"))
  end
  for _, e in ipairs(gone) do print(("Marked as done but not there: %s %s (%d of %d)"):format(e.part, e.t, found[e.k][1], found[e.k][2])) end
  if args[2] == "all" then
    for _, e in ipairs(list) do
      local r = found[e.k]
      if r and not G.isDone(e) and r[1] > r[2] / 2 then print(("Not complete: %s %s (%d of %d)"):format(e.part, e.t, r[1], r[2])) end
    end
  end
  if #blocked > 0 then print(#blocked .. " places could not be reached") end
  return
elseif args[1] then
  print("growth                 the list")
  print("growth check [all]     fly there and look (turtle with Geo Scanner)")
  print("growth home            come home after a stop")
  print("growth origin X Y Z    the corner of the factory")
  return
end

-- ---- the screen

if not state.origin then
  term.clear()
  term.setCursorPos(1, 1)
  print("Where is the corner of the factory? That is the lowest X and Z of the 64 x 64 square, and Y of the ground floor (-60 on a flat world).")
  local v = {}
  for i, n in ipairs({ "X", "Y", "Z" }) do
    repeat write(n .. ": "); v[i] = tonumber(read()) until v[i]
  end
  G.origin(math.floor(v[1]), math.floor(v[2]), math.floor(v[3]))
end

local w, h = term.getSize()
local page, tab, sel, scroll, note, zones = "print", "print", nil, 0, nil, {}
local colour = term.isColour()
local function ink(fg, bg)
  term.setTextColour(colour and fg or (bg == colors.white and colors.black or colors.white))
  term.setBackgroundColour(colour and bg or (bg == colors.white and bg or colors.black))
end
local function put(x, y, text, fg, bg)
  if y < 1 or y > h then return end
  term.setCursorPos(x, y)
  ink(fg or colors.white, bg or colors.black)
  term.write(text:sub(1, math.max(0, w - x + 1)))
end
local function button(x, y, text, what, lit)
  put(x, y, (colour and " %s " or lit and "[%s]" or " %s "):format(text), lit and colors.black or colors.white, lit and colors.lime or colors.gray)
  zones[#zones + 1] = { x, y, #text + 2, what }
  return x + #text + 3
end
local function wrap(list, text, fg, what)
  local lead, line = "", ""
  for word in text:gmatch("%S+") do
    while #word > w - 3 do -- a file name can be longer than the screen
      if line ~= "" then list[#list + 1] = { lead .. line, fg, what }; lead, line = "  ", "" end
      list[#list + 1] = { lead .. word:sub(1, w - 3), fg, what }; lead, word = "  ", word:sub(w - 2)
    end
    if #line + #word + 1 > w - 1 and line ~= "" then list[#list + 1] = { lead .. line, fg, what }; lead, line = "  ", "" end
    line = line == "" and word or line .. " " .. word
  end
  if line ~= "" then list[#list + 1] = { lead .. line, fg, what } end
end

local function lines(e)
  local o = {}
  if page == "steps" or page == "upgrades" then
    local nxt = G.next()
    for _, q in ipairs(G.steps) do
      if (page == "upgrades") == (q.up == true) then
        local d = G.isDone(q)
        local extra = q.up and q.shards and not d and ("  %d shards"):format(G.shards(q)) or ""
        if q.acc and not d and G.count(q) > 0 then extra = ("  %d/%d"):format(G.count(q), q.acc) end
        o[#o + 1] = { ("%s %-3s %s%s"):format(d and "x" or q == nxt and ">" or "-", q.part, q.t, extra), d and colors.gray or q == nxt and colors.yellow or colors.white, q }
      end
    end
    return o
  end
  if tab == "bring" then
    for _, q in ipairs(G.bill(e)) do o[#o + 1] = { ("%5d %s"):format(q[2], G.short(q[1])), q[1] == SHARD and colors.magenta or colors.white } end
    if #o == 0 then o[1] = { "Nothing", colors.lightGray } end
  elseif tab == "hand" then
    for i, t in ipairs(e.hand or {}) do wrap(o, i .. ". " .. G.fill(t)) end
    if #o == 0 then o[1] = { "Nothing", colors.lightGray } end
  elseif tab == "set" then
    for _, q in ipairs(e.set or {}) do wrap(o, G.set(q)) end
    if #o == 0 then o[1] = { "Nothing", colors.lightGray } end
  else
    if e.f then
      wrap(o, e.f, colors.lightBlue)
      wrap(o, "Position " .. G.place(e), colors.yellow)
      wrap(o, "Rotation " .. (e.r == 180 and "180" or "none"), colors.yellow)
      wrap(o, "Replace Solid with Any, Protect Block Entities, Skip missing", colors.lightGray)
    end
    wrap(o, ("Bring %d kinds of parts%s. By hand: %d. To set: %d."):format(#G.bill(e), G.shards(e) > 0 and (", " .. G.shards(e) .. " shards") or "", #(e.hand or {}), #(e.set or {})), colors.lightGray)
    if e.acc and G.count(e) > 0 then wrap(o, ("%d of %d accelerators are there"):format(G.count(e), e.acc), colors.lime) end
  end
  return o
end

local function draw()
  zones = {}
  ink(colors.white, colors.black)
  term.clear()
  local s = G.summary()
  local e = sel or s.next or G.steps[#G.steps]
  put(1, 1, (" " .. (s.next and ("Part %s: %d/%d"):format(s.part, s.partDone, s.partAll) or "Every part stands") .. ("  All %d%%  Upgr. %d/%d"):format(math.floor(100 * s.done / s.all), s.upDone, s.upAll) .. (" "):rep(w)), colors.black, colors.yellow)
  local x = button(1, 2, "Next", { "next" }, page == "print" and not sel)
  x = button(x, 2, "Steps", { "steps" }, page == "steps")
  button(x, 2, "Upgrades", { "upgrades" }, page == "upgrades")
  local top = 3
  if page == "print" then
    put(1, 3, ((G.isDone(e) and "x " or "") .. e.part .. "  " .. e.t), G.isDone(e) and colors.lime or colors.white)
    x = button(1, 4, "Print", { "tab", "print" }, tab == "print")
    x = button(x, 4, "Bring", { "tab", "bring" }, tab == "bring")
    x = button(x, 4, "By hand", { "tab", "hand" }, tab == "hand")
    button(x, 4, "Set", { "tab", "set" }, tab == "set")
    top = 5
  end
  local list, room = lines(e), h - 1 - top
  scroll = math.max(0, math.min(scroll, #list - room))
  for i = 1, room do
    local l = list[i + scroll]
    if l then
      put(1, top + i - 1, l[1], l[2])
      if l[3] then zones[#zones + 1] = { 1, top + i - 1, w, { "open", l[3] } } end
    end
  end
  if #list > room then put(w, top, scroll > 0 and "^" or " ", colors.yellow); put(w, h - 2, scroll < #list - room and "v" or " ", colors.yellow) end
  if note then put(1, h - 1, note, colors.orange) end
  if page == "print" then
    x = button(1, h, G.isDone(e) and "Not done" or "Done", { "done", e }, not G.isDone(e))
    if turtle and e.see then x = button(x, h, "Check", { "check", { e } }) end
    x = button(x, h, "<", { "go", -1, e })
    x = button(x, h, ">", { "go", 1, e })
    if not e.up and s.next and e.i > s.next.i then button(x, h, "All before", { "upto", e }) end
  else
    x = button(1, h, "Quit", { "quit" })
    if turtle then button(x, h, "Check all", { "check", G.steps }) end
  end
  return e
end

local e, running = nil, true
local function act(what)
  local a = what[1]
  note = nil
  if a == "next" then page, sel, scroll, tab = "print", nil, 0, "print"
  elseif a == "steps" or a == "upgrades" then
    page, scroll = a, 0
    if a == "steps" and G.next() then
      local n = 0
      for _, q in ipairs(G.steps) do if q == G.next() then break end; if not q.up then n = n + 1 end end
      scroll = math.max(0, n - 3)
    end
  elseif a == "open" then page, sel, scroll, tab = "print", what[2], 0, "print"
  elseif a == "tab" then tab, scroll = what[2], 0
  elseif a == "go" then
    local i = what[3].i + what[2]
    if G.steps[i] then sel, scroll = G.steps[i], 0 end
  elseif a == "upto" then G.upto(what[2])
  elseif a == "done" then
    local q = what[2]
    local v = not G.isDone(q)
    G.mark(q, v, "hand", nil)
    if v and not q.up then sel, tab, scroll = nil, "print", 0 end
  elseif a == "check" then
    local good, news, gone, blocked, found = pcall(G.checkAndMark, what[2], function(t) note = t; put(1, h - 1, t .. (" "):rep(w), colors.orange) end)
    if not good then note = tostring(news)
    elseif #what[2] == 1 then
      sel = what[2][1] -- stay on it, so that the result belongs to what is on the screen
      local r = found[what[2][1].k]
      note = r and ("%d of %d blocks are there"):format(r[1], r[2]) or "I could not get there"
    else
      note = ("%d new, %d marked but missing, %d not reached"):format(#news, #gone, #blocked)
    end
    if not good and #note > w then
      term.clear(); term.setCursorPos(1, 1); ink(colors.orange, colors.black); print(note); ink(colors.white, colors.black); print("Press a key"); os.pullEvent("key"); note = nil
    end
  elseif a == "quit" then running = false end
end

if turtle and fs.exists(FLIGHT) then print("I was stopped on the way. Flying home..."); wake() end
G.send(true)
local timer = os.startTimer(300)
while running do
  e = draw()
  local ev, a, b, c = os.pullEvent()
  if ev == "mouse_click" then
    for _, z in ipairs(zones) do if c == z[2] and b >= z[1] and b < z[1] + z[3] then act(z[4]); break end end
  elseif ev == "mouse_scroll" then scroll = scroll + a * 2
  elseif ev == "key" then
    if a == keys.down then scroll = scroll + 1 elseif a == keys.up then scroll = scroll - 1
    elseif a == keys.pageDown then scroll = scroll + 5 elseif a == keys.pageUp then scroll = scroll - 5
    elseif page == "print" and a == keys.right then act({ "go", 1, e }) elseif page == "print" and a == keys.left then act({ "go", -1, e }) end
  elseif ev == "char" then
    a = a:lower()
    if a == "q" then running = false
    elseif a == "n" then act({ "next" }) elseif a == "s" then act({ "steps" }) elseif a == "u" then act({ "upgrades" })
    elseif page == "print" and a == "d" then act({ "done", e })
    elseif page == "print" and a == "c" and turtle and e.see then act({ "check", { e } })
    elseif page == "print" and tonumber(a) and ({ "print", "bring", "hand", "set" })[tonumber(a)] then act({ "tab", ({ "print", "bring", "hand", "set" })[tonumber(a)] }) end
  elseif ev == "rednet_message" then G.hear(b, c)
  elseif ev == "timer" and a == timer then G.send(true); timer = os.startTimer(300)
  elseif ev == "term_resize" then w, h = term.getSize() end
end
ink(colors.white, colors.black)
term.clear()
term.setCursorPos(1, 1)
