-- BUOK Metro Block Generator turtle. Source: https://github.com/ardyln/buokmetro/blob/main/scripts/blockgen_turtle.lua
-- Builds a row of Block Generators (CobbleGen Galore) from a chest of materials,
-- then carries the blocks they make to a second chest. How to use it: docs/scripts.md
local version = "0.2.0"

-- Settings you can change
local WALL = "minecraft:cobblestone" -- floor, walls and lids
local BARREL = "minecraft:barrel"    -- goes on top of each generator
local WAIT = 60                      -- seconds between rounds in "run"
local FILE = ".blockgen"             -- remembers the plan and how far it got

-- Blocks it can make, with their full names. All of these need water on one side and lava on
-- the other, and use up neither. Stone and obsidian are left out because they do use them up.
local BLOCKS = {
  cobblestone = "minecraft:cobblestone", andesite = "minecraft:andesite", diorite = "minecraft:diorite",
  granite = "minecraft:granite", tuff = "minecraft:tuff", calcite = "minecraft:calcite", end_stone = "minecraft:end_stone",
  asurine = "create:asurine", crimsite = "create:crimsite", limestone = "create:limestone",
  ochrum = "create:ochrum", scoria = "create:scoria", veridium = "create:veridium",
}
local GENERATOR = "cobblegengalore:block_gen_" -- any level of generator works
local WATER, LAVA = "minecraft:water_bucket", "minecraft:lava_bucket"
local MAX = 14

local function stop(text) error(text, 0) end
local function short(name)
  if name == GENERATOR then return "block generator" end
  return (name:gsub("^[^:]+:", ""):gsub("_", " "))
end
local function nothing() end
-- What to do with news. The screens further down replace these.
local show = { say = print, step = nothing, round = nothing }
local function same(want, name) return name == want or (want == GENERATOR and name:sub(1, #want) == want) end

-- Where the turtle is, seen from its start spot: f = forward, r = right, y = up.
-- dir: 0 = towards the plot, 1 = right, 2 = materials chest, 3 = finished blocks chest
local at = { f = 0, r = 0, y = 0, dir = 0 }

local function face(dir)
  local turns = (dir - at.dir) % 4
  if turns == 3 then
    turtle.turnLeft()
  else
    for _ = 1, turns do turtle.turnRight() end
  end
  at.dir = dir
end

local function move(go, blocked, axis, step)
  for _ = 1, 20 do
    if go() then
      at[axis] = at[axis] + step
      return
    end
    if turtle.getFuelLevel() == 0 then stop("Out of fuel. Put me back on my start spot, add coal to the materials chest and start again.") end
    if blocked() then stop("Something is in my way. Clear it, put me back on my start spot and start again.") end
    sleep(0.5) -- probably a player or an animal
  end
  stop("I can't move. Is this land claimed? Put me back on my start spot and start again.")
end

local function forward(axis, step) move(turtle.forward, turtle.detect, axis, step) end

local function goTo(f, r, y)
  while at.y < y do move(turtle.up, turtle.detectUp, "y", 1) end
  while at.f ~= f do
    local step = at.f < f and 1 or -1
    face(step == 1 and 0 or 2)
    forward("f", step)
  end
  while at.r ~= r do
    local step = at.r < r and 1 or -1
    face(step == 1 and 1 or 3)
    forward("r", step)
  end
  while at.y > y do move(turtle.down, turtle.detectDown, "y", -1) end
end

local function goHome()
  goTo(0, 0, at.y) -- leave the plot first, then come down
  goTo(0, 0, 0)
end

-- Turns until the materials chest is behind and the other chest is on the left.
local function findHome()
  for _ = 1, 4 do
    if peripheral.hasType("back", "inventory") and peripheral.hasType("left", "inventory") then
      at = { f = 0, r = 0, y = 0, dir = 0 }
      return
    end
    turtle.turnRight()
    sleep(0.1)
  end
  stop("I'm not on my start spot. I need the materials chest behind me, the chest for finished blocks on my left, and the plot in front.")
end

local function chest()
  for _ = 1, 20 do
    local c = peripheral.wrap("front")
    if c and c.list then return c end
    sleep(0.1)
  end
  stop("The chest is gone.")
end

local function count(want)
  local n = 0
  for _, item in pairs(chest().list()) do
    if same(want, item.name) then n = n + item.count end
  end
  return n
end

-- A turtle always takes from the first slot, so the wanted item is moved there first.
local function toFirstSlot(c, slot)
  if slot == 1 then return end
  local list, me = c.list(), peripheral.getName(c)
  if list[1] then
    local free
    for i = 2, c.size() do
      if not list[i] then free = i break end
    end
    if not free then stop("Leave one slot free in the materials chest.") end
    c.pushItems(me, 1, nil, free)
  end
  c.pushItems(me, slot, nil, 1)
end

-- Takes up to n items that match. Must be facing the materials chest.
local function take(n, matches)
  local got = 0
  while got < n do
    local c, slot = chest(), nil
    for i, item in pairs(c.list()) do
      if matches(item.name, i, c) and (not slot or i < slot) then slot = i end
    end
    if not slot then break end
    toFirstSlot(c, slot)
    local amount = math.min(n - got, c.list()[1].count)
    local empty
    for i = 1, 16 do
      if turtle.getItemCount(i) == 0 then empty = i break end
    end
    if not empty then break end
    turtle.select(empty)
    if not turtle.suck(amount) then break end
    got = got + turtle.getItemCount(empty)
  end
  return got
end

-- Puts everything into the chest in front. Returns false if it doesn't fit.
local function putAll()
  local ok = true
  for i = 1, 16 do
    if turtle.getItemCount(i) > 0 then
      turtle.select(i)
      if not turtle.drop() then ok = false end
    end
  end
  turtle.select(1)
  return ok and turtle.getItemCount(1) == 0
end

local function isFuel(name, slot, c)
  if name == "minecraft:coal" or name == "minecraft:charcoal" or name == "minecraft:coal_block" then return true end
  local more = c.getItemDetail(slot)
  return more and more.tags and more.tags["minecraft:logs"] or false
end

-- Burns coal, charcoal or logs from the materials chest until it can make the trip.
local function fuelFor(moves)
  if turtle.getFuelLevel() == "unlimited" then return true end
  face(2)
  while turtle.getFuelLevel() < moves do
    if take(1, isFuel) == 0 then return false end
    for i = 1, 16 do
      if turtle.getItemCount(i) > 0 then
        turtle.select(i)
        turtle.refuel()
      end
    end
  end
  turtle.select(1)
  return true
end

-- The plot is 5 wide: wall, water, generator, lava, wall. One generator per row, a wall at both ends.
--   layer 0: floor, with the sample block under each generator
--   layer 1: walls, generators, water and lava
--   layer 2: lids over the lava (or it sets fire to the barrels' surroundings), barrels on the generators
local function makeSteps(samples)
  local steps, last = {}, #samples + 1
  local function add(layer, f, r, item) steps[#steps + 1] = { y = layer, f = f, r = r, item = item } end
  for f = 0, last do
    for i = 0, 4 do
      local r = f % 2 == 0 and i or 4 - i
      add(0, f + 1, r, r == 2 and samples[f] or WALL)
    end
  end
  for f = 0, last do
    for i = 0, 4 do
      local r = f % 2 == 0 and i or 4 - i
      if f == 0 or f == last or r == 0 or r == 4 then
        add(1, f + 1, r, WALL)
      elseif r == 2 then
        add(1, f + 1, r, GENERATOR)
      end
    end
  end
  for f = 1, #samples do add(1, f + 1, 1, WATER) end
  for f = 1, #samples do add(1, f + 1, 3, LAVA) end
  for f = 0, last do add(2, f + 1, 3, WALL) end
  add(2, last + 1, 2, WALL)
  for f = #samples, 1, -1 do add(2, f + 1, 2, BARREL) end
  add(2, 1, 2, WALL)
  return steps
end

local function save(state)
  local f = fs.open(FILE, "w")
  f.write(textutils.serialize(state))
  f.close()
end

local function load()
  if not fs.exists(FILE) then return nil end
  local f = fs.open(FILE, "r")
  local state = textutils.unserialize(f.readAll())
  f.close()
  return state
end

local function perSlot(item) return (item == WATER or item == LAVA) and 1 or 64 end

-- Counts the items of steps from..to, in the order they are needed.
local function tally(steps, from, to)
  local order, n = {}, {}
  for i = from, to do
    local item = steps[i].item
    if not n[item] then
      n[item] = 0
      order[#order + 1] = item
    end
    n[item] = n[item] + 1
  end
  return order, n
end

-- The last step that still fits in one load of 15 slots.
local function loadEnd(steps, from)
  local to = from
  while to < #steps do
    local slots = 0
    local order, n = tally(steps, from, to + 1)
    for _, item in ipairs(order) do slots = slots + math.ceil(n[item] / perSlot(item)) end
    if slots > 15 then break end
    to = to + 1
  end
  return to
end

-- What steps from..end need, and what the materials chest has of it. Must be facing the chest.
-- halfway: the first step may already be done, so its item may be missing.
local function needs(steps, from, halfway)
  local order, n = tally(steps, from, #steps)
  local rows, ok = {}, true
  for _, item in ipairs(order) do
    local have, need = count(item), n[item]
    local least = need - ((halfway and steps[from].item == item) and 1 or 0)
    rows[#rows + 1] = { item = item, need = need, have = have, missing = have < least and need - have or 0 }
    if have < least then ok = false end
  end
  return rows, ok
end

local function readSamples(args)
  local samples = {}
  for i = 2, #args do
    local name = args[i]:lower():gsub("^[^:]+:", "")
    if not BLOCKS[name] then
      local all = {}
      for k in pairs(BLOCKS) do all[#all + 1] = k end
      table.sort(all)
      stop("I can't make '" .. args[i] .. "'. I can make: " .. table.concat(all, ", "))
    end
    samples[#samples + 1] = BLOCKS[name]
  end
  if #samples > MAX then stop("At most " .. MAX .. " generators fit on one plot.") end
  return samples
end

local function placed(step)
  local there, block = turtle.inspectDown()
  if not there then return false end
  if step.item == WATER or step.item == LAVA then
    return block.name == step.item:gsub("_bucket", "") and block.state.level == 0, block.name
  end
  return same(step.item, block.name), block.name
end

local function fail(text)
  goHome()
  face(2)
  putAll()
  face(0)
  stop(text)
end

local function doStep(step)
  goTo(step.f, step.r, step.y + 1)
  if placed(step) then return end
  for i = 1, 16 do
    local item = turtle.getItemDetail(i)
    if item and same(step.item, item.name) then
      turtle.select(i)
      turtle.placeDown()
      local ok, other = placed(step)
      if ok then return end
      fail("I couldn't place " .. short(step.item) .. (other and (", " .. short(other) .. " is there") or "") .. ". Is the plot clear, and am I allowed to build here?")
    end
  end
  fail("I'm missing " .. short(step.item) .. ". Add it to the materials chest and start again.")
end

-- Looks into every barrel and says which generators work.
local function test(samples)
  show.say("Testing...")
  goTo(at.f, at.r, 3)
  sleep(10)
  local good = true
  for i = #samples, 1, -1 do
    goTo(i + 1, 2, 3)
    local barrel, found = peripheral.wrap("bottom"), nil
    if barrel and barrel.list then
      for _, item in pairs(barrel.list()) do found = item.name end
    end
    local ok = found == samples[i]
    good = good and ok
    show.say(short(samples[i]) .. ": " .. (ok and "works" or found and ("makes " .. short(found)) or "makes nothing"))
  end
  return good
end

-- Goes to the materials chest with empty hands and looks what is there.
local function prepare(state)
  local steps = makeSteps(state.samples)
  findHome()
  face(2)
  if not putAll() then stop("The materials chest is full. Make room for what I'm carrying.") end
  if state.done >= #steps then return steps, {}, true end
  return steps, needs(steps, state.done + 1, state.done > 0 or fs.exists(FILE))
end

local function construct(state, steps)
  save(state)
  while state.done < #steps do
    local from, to = state.done + 1, loadEnd(steps, state.done + 1)
    -- A row is at most 5 steps, plus the way there, back and up and down.
    if not fuelFor((to - from + 1) * 5 + 2 * (#state.samples + 12)) then
      stop("I need fuel. Add coal, charcoal or logs to the materials chest and start again.")
    end
    face(2)
    local order, n = tally(steps, from, to)
    for _, item in ipairs(order) do
      take(n[item], function(name) return same(item, name) end)
    end
    for i = from, to do
      show.step(state.done, #steps, short(steps[i].item))
      doStep(steps[i])
      state.done = i
      save(state)
    end
    goHome()
    face(2)
    if not putAll() then stop("The materials chest is full.") end
    show.say("Built " .. math.floor(100 * state.done / #steps) .. "%")
  end
  if not fuelFor(2 * (#state.samples + 12)) then stop("Built, but I need fuel to test it. Add some and start again.") end
  local good = test(state.samples)
  goHome()
  face(0)
  show.say(good and "Done. To collect: blockgen run" or "Built, but not everything works. Check the water, lava and sample blocks.")
  return good
end

local function build(args, onlyPlan)
  local state = load()
  local samples = readSamples(args)
  if #samples == 0 and state then samples = state.samples end
  if #samples == 0 then stop("Say what to make, for example: blockgen build andesite crimsite") end
  if state and not onlyPlan and table.concat(samples, " ") ~= table.concat(state.samples, " ") then
    stop("I already started another plan here. To forget it: blockgen reset")
  end
  if onlyPlan or not state then state = { samples = samples, done = 0 } end
  local steps, rows, ok = prepare(state)
  if #rows > 0 then
    print("Plot: 5 wide, " .. #samples + 2 .. " long, 3 high")
    for _, x in ipairs(rows) do
      print(x.need .. " " .. short(x.item) .. (x.missing > 0 and "  MISSING " .. x.missing or ""))
    end
  end
  face(0)
  if onlyPlan then return end
  if not ok then stop("Add what's missing and start again.") end
  construct(state, steps)
end

local function isBuilt(state) return state and state.done >= #makeSteps(state.samples) end

-- Collects until stopping.now is set. Then it finishes the round and stays home.
local function run(stopping)
  local state = load()
  if not isBuilt(state) then stop("Nothing is built yet. First: blockgen build") end
  local n = #state.samples
  local each = math.max(1, math.floor(16 / n)) -- stacks per barrel, so every block gets a turn
  local total = {}
  findHome()
  while not stopping.now do
    face(3)
    if not putAll() then
      show.round("The chest for finished blocks is full. Waiting.", total)
    elseif not fuelFor(2 * (n + 12)) then
      show.round("I need fuel in the materials chest. Waiting.", total)
    else
      show.round("Collecting.", total)
      goTo(0, 0, 3)
      for i = 1, n do
        goTo(i + 1, 2, 3)
        for _ = 1, each do
          if not turtle.suckDown() then break end
        end
      end
      goHome()
      for i = 1, 16 do
        local item = turtle.getItemDetail(i)
        if item then total[item.name] = (total[item.name] or 0) + item.count end
      end
      face(3)
      putAll()
      show.round("Waiting for the next round.", total)
    end
    face(0)
    for _ = 1, WAIT do
      if stopping.now then break end
      sleep(1)
    end
  end
end

-- Starting by itself after a restart: a startup file that runs "blockgen run".
local function startFile()
  for _, name in ipairs({ "startup.lua", "startup" }) do
    if fs.exists(name) then
      local f = fs.open(name, "r")
      local text = f.readAll()
      f.close()
      return name, text:find("started by blockgen", 1, true) ~= nil
    end
  end
end

local function auto()
  local name, mine = startFile()
  if mine then
    fs.delete(name)
    return false
  end
  if name then stop("There is already a startup file that isn't mine. I left it alone.") end
  local f = fs.open("startup.lua", "w")
  f.write('shell.run("' .. shell.getRunningProgram() .. '", "run") -- started by blockgen\n')
  f.close()
  return true
end

-- ---- Screens. Keys work on every turtle, the mouse only on advanced ones.
local ENTER = { [keys.enter] = true, [keys.numPadEnter or keys.enter] = true }

local function line(y, text, inverse, colour)
  local w = term.getSize()
  term.setCursorPos(1, y)
  term.setBackgroundColor(inverse and colors.white or colors.black)
  term.setTextColor(inverse and colors.black or colour or colors.white)
  term.write((text .. (" "):rep(w)):sub(1, w))
  term.setBackgroundColor(colors.black)
  term.setTextColor(colors.white)
end

-- Text on the left, text on the right.
local function both(left, right)
  local w = term.getSize()
  left = " " .. left
  return left:sub(1, w - #right - 2) .. (" "):rep(w - #left - #right - 1) .. right .. " "
end

local function frame(title, foot)
  local w, h = term.getSize()
  term.setCursorBlink(false)
  term.setBackgroundColor(colors.black)
  term.clear()
  line(1, " " .. title, true)
  line(h, " " .. foot, false, colors.lightGray)
end

local function wrapped(text)
  local w, lines, now = term.getSize(), {}, ""
  for word in text:gmatch("%S+") do
    if #now + #word + 1 > w - 2 then
      lines[#lines + 1] = now
      now = word
    else
      now = now == "" and word or now .. " " .. word
    end
  end
  lines[#lines + 1] = now
  return lines
end

local function message(title, text)
  frame(title, "Enter: OK")
  for i, l in ipairs(wrapped(text)) do line(i + 2, " " .. l) end
  while true do
    local event, key = os.pullEvent()
    if event == "mouse_click" or (event == "key" and ENTER[key]) then return end
  end
end

-- A list to walk through. rows() gives the lines as { left, right }.
-- keysFor(key, row) may change something, or return a value to leave with.
-- refresh: seconds after which rows() is asked again. Returns the row, or nil for "back".
local function choose(title, foot, rows, keysFor, start, refresh)
  local row, top = start or 1, 1
  local all = rows()
  local timer = refresh and os.startTimer(refresh)
  while true do
    local w, h = term.getSize()
    local room = h - 3
    row = math.max(1, math.min(row, #all))
    if row < top then top = row end
    if row >= top + room then top = row - room + 1 end
    frame(title, foot)
    for i = top, math.min(#all, top + room - 1) do
      line(i - top + 2, both(all[i][1], all[i][2] or ""), i == row, all[i].colour)
    end
    if top > 1 then line(1, both(title, "more above"), true) end
    if top + room <= #all then line(h - 1, " more below", false, colors.lightGray) end

    local event, a, b, c = os.pullEvent()
    if event == "timer" and a == timer then
      all = rows()
      timer = os.startTimer(refresh)
    elseif event == "mouse_scroll" then
      row = row + a
    elseif event == "mouse_click" and c >= 2 and c - 2 + top <= #all and c < h then
      row = c - 2 + top
      if keysFor then
        local result = keysFor(a == 1 and "click" or "right click", row)
        if result ~= nil then return result end
        all = rows()
      else
        return row
      end
    elseif event == "key" then
      if a == keys.up then row = row - 1
      elseif a == keys.down then row = row + 1
      elseif ENTER[a] then return row
      elseif a == keys.q or a == keys.backspace then
        sleep(0) -- swallow the letter that comes with the key
        return nil
      elseif keysFor then
        local result = keysFor(a, row)
        if result ~= nil then return result end
        all = rows()
      end
    end
  end
end

local function sure(title, yes)
  return choose(title, "Enter: choose", function() return { { "No, go back" }, { yes } } end) == 2
end

-- Runs a job while a screen shows how it goes. Problems are shown instead of ending the program.
local function watched(title, job)
  local ok, problem = pcall(job)
  show.say, show.step, show.round = print, nothing, nothing
  if not ok then
    if tostring(problem) == "Terminated" then error(problem, 0) end
    message(title, tostring(problem))
  end
  return ok
end

local function pickBlocks()
  local names, amount = {}, {}
  for name in pairs(BLOCKS) do names[#names + 1] = name end
  table.sort(names)
  local function sum()
    local n = 0
    for _, a in pairs(amount) do n = n + a end
    return n
  end
  while true do
    local picked = choose("What should it make?", "\27 \26 how many   Enter next   Q back", function()
      local rows = {}
      for i, name in ipairs(names) do
        local a = amount[name] or 0
        rows[i] = { short(name), a > 0 and "\27 " .. a .. " \26" or "-", colour = a == 0 and colors.lightGray or nil }
      end
      return rows
    end, function(key, row)
      local name = names[row]
      local a = amount[name] or 0
      if (key == keys.right or key == "click") and sum() < MAX then amount[name] = a + 1 end
      if (key == keys.left or key == "right click") and a > 0 then amount[name] = a - 1 end
      if key == keys.space then amount[name] = a > 0 and 0 or math.min(1, MAX - sum()) end
    end)
    if not picked then return nil end
    if sum() > 0 then
      local samples = {}
      for _, name in ipairs(names) do
        for _ = 1, amount[name] or 0 do samples[#samples + 1] = BLOCKS[name] end
      end
      return samples
    end
    message("What should it make?", "Choose at least 1 block. Use the right arrow key to add one.")
  end
end

local function buildScreen(state)
  local steps, go
  frame("Materials chest", "Looking in the chest...")
  if not watched("Materials", function()
    local rows, ok
    steps, rows, ok = prepare(state)
    if state.done >= #steps then go = true return end
    local function lines()
      rows, ok = needs(steps, state.done + 1, state.done > 0 or fs.exists(FILE))
      local out = {}
      for i, x in ipairs(rows) do
        out[i] = { x.need .. " " .. short(x.item), x.missing > 0 and "missing " .. x.missing or "ok", colour = x.missing > 0 and colors.orange or colors.lightGray }
      end
      out[#out + 1] = { "Plot: 5 wide, " .. #state.samples + 2 .. " long, 3 high" }
      return out
    end
    repeat
      local picked = choose("Materials chest", "Enter: build   Q: back", lines, nil, 1, 2)
      go = picked ~= nil
      if go and not ok then message("Materials chest", "Something is still missing. Put it in the chest behind me. The list updates by itself.") end
    until ok or not go
    face(0)
  end) or not go then return end

  local done, total, what, notes = state.done, #steps, "", {}
  local function draw()
    local w = term.getSize()
    frame("Building", "Fuel: " .. tostring(turtle.getFuelLevel()) .. "   Hold Ctrl+T: stop")
    local filled = math.floor((w - 2) * done / total)
    term.setCursorPos(2, 3)
    term.setBackgroundColor(colors.white)
    term.write((" "):rep(filled))
    term.setBackgroundColor(colors.gray)
    term.write((" "):rep(w - 2 - filled))
    term.setBackgroundColor(colors.black)
    line(5, both(math.floor(100 * done / total) .. "%", done .. " of " .. total .. " blocks"))
    line(6, " " .. what, false, colors.lightGray)
    local _, h = term.getSize()
    local from = math.max(1, #notes - (h - 9))
    for i = from, #notes do line(7 + i - from + 1, " " .. notes[i]) end
  end
  show.step = function(d, t, item)
    done, total, what = d, t, "Placing " .. item
    draw()
  end
  show.say = function(text)
    if text:find("^Built %d") then
      done, what = state.done, ""
    elseif text:find("^Done") then
      return
    else
      notes[#notes + 1] = text
    end
    draw()
  end
  local good
  if watched("Building", function() good = construct(state, steps) end) then
    message("Building", good and "Done. Every generator works." or "Built, but not everything works. Check the water, lava and sample blocks.")
  end
end

local function runScreen()
  local stopping, status, total = {}, "Starting.", {}
  local function draw()
    frame("Collecting", stopping.now and "Stopping after this round" or "Q: stop   Fuel: " .. tostring(turtle.getFuelLevel()))
    local y = 3
    for _, l in ipairs(wrapped(status)) do
      line(y, " " .. l)
      y = y + 1
    end
    local names = {}
    for name in pairs(total) do names[#names + 1] = name end
    table.sort(names, function(a, b) return total[a] > total[b] end)
    local _, h = term.getSize()
    for i = 1, math.min(#names, h - y - 1) do line(y + i, both(short(names[i]), tostring(total[names[i]])), false, colors.lightGray) end
  end
  show.round = function(text, counts)
    status, total = text, counts
    draw()
  end
  draw()
  watched("Collecting", function()
    parallel.waitForAll(function()
      local ok, problem = pcall(run, stopping)
      stopping.over = true
      os.queueEvent("blockgen_over")
      if not ok then error(problem, 0) end
    end, function()
      while not stopping.over do
        local event, key = os.pullEvent()
        if event == "key" and (key == keys.q or key == keys.backspace) then
          stopping.now = true
          if not stopping.over then draw() end
        end
      end
    end)
  end)
end

local function menu()
  local row = 1
  while true do
    local state = load()
    local entries = {}
    local function add(left, right, job) entries[#entries + 1] = { left, right, job = job } end
    if isBuilt(state) then
      add("Collect blocks", #state.samples .. " generators", runScreen)
      add("Test the generators", "", function() buildScreen(state) end)
    elseif state then
      add("Go on building", math.floor(100 * state.done / #makeSteps(state.samples)) .. "%", function() buildScreen(state) end)
    else
      add("Build generators", "", function()
        local samples = pickBlocks()
        if samples then buildScreen({ samples = samples, done = 0 }) end
      end)
    end
    if state then
      add("Forget this plot", "", function()
        if sure("Clear the plot yourself first", "Yes, forget it") then fs.delete(FILE) end
      end)
    end
    local _, mine = startFile()
    add("Start after a restart", mine and "on" or "off", function() watched("Start after a restart", auto) end)
    add("Quit", "", nil)
    row = choose("Block Generators " .. version, "\24 \25 move   Enter choose", function() return entries end, nil, row)
    if not row or not entries[row].job then break end
    entries[row].job()
  end
  term.clear()
  term.setCursorPos(1, 1)
end

local args = { ... }
if not turtle then stop("This program needs a turtle.") end
if not args[1] then menu()
elseif args[1] == "plan" then build(args, true)
elseif args[1] == "build" then build(args, false)
elseif args[1] == "run" then runScreen()
elseif args[1] == "auto" then
  print(auto() and "From now on I collect by myself after a restart. Again to turn it off." or "I no longer start by myself.")
elseif args[1] == "reset" then
  fs.delete(FILE)
  print("Plan forgotten. Clear the plot before building again.")
else
  print("blockgen: opens the menu")
  print("blockgen plan andesite crimsite")
  print("  shows what you need")
  print("blockgen build andesite crimsite")
  print("  builds it, one generator per block")
  print("blockgen run")
  print("  collects the finished blocks")
  print("blockgen auto")
  print("  collects again after a restart")
end
