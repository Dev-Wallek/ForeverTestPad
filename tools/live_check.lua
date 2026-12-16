-- Checks Live.lua outside the game: luajit tools/live_check.lua [folder], from this repo's root.
-- With a folder, each picture "the game" takes is written there as <n>.ppm, for tools/shot_read.py --selftest.
local folder = arg[1]
local WIDTH, HEIGHT, CELL, COLS = 1000, 840, 8, 120

local now, shots, textures = 0, {}, {}
local handlers = {}
local buying, answer = false, "SCREENSHOT_SUCCEEDED"

local function Region(kind)
    local r = { shown = true }
    if kind == "Texture" then textures[#textures + 1] = r end
    function r:SetScript(name, fn) if name == "OnEvent" then handlers[self] = fn else self[name] = fn end end
    function r:SetPoint(_, x, y) self.x, self.y = x or 0, -(y or 0) end
    function r:SetColorTexture(red, green, blue) self.color = { red, green, blue } end
    function r:CreateTexture() return Region("Texture") end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsVisible() return self.shown end
    for _, name in ipairs({ "SetFrameStrata", "SetIgnoreParentScale", "SetIgnoreParentAlpha", "SetSize", "SetScale",
        "RegisterEvent", "UnregisterAllEvents" }) do
        r[name] = function() end
    end
    return r
end

local frames = {}
function CreateFrame()
    frames[#frames + 1] = Region("Frame")
    return frames[#frames]
end
UIParent = Region("Frame")
function GetPhysicalScreenSize() return 3840, 2160 end
function GetTime() return now end
function GetTimePreciseSec() return now end
time, date = os.time, os.date
local secret = "a secret"
function issecretvalue(value) return value == secret end

local pending
function Screenshot()
    pending = answer
    if answer ~= "SCREENSHOT_SUCCEEDED" then return end
    local cells = {}
    for _, t in ipairs(textures) do
        if t.shown then cells[t.y / CELL * COLS + t.x / CELL + 1] = t.color end
    end
    shots[#shots + 1] = { at = now, cells = cells }
end

ImprovedForeverDB = { ahLog = { "old" }, names = { "no log" } }
ImprovedForever = { Auction = { buying = function() return buying end } }
local TP = { probes = {}, Print = function() end }
assert(loadfile("Live.lua"))("ForeverTestPad", TP)
local updater = frames[1]

local function Run(seconds)
    for _ = 1, seconds * 20 do
        now = now + 0.05
        if pending then
            local event = pending
            pending = nil
            handlers[updater](updater, event)
        end
        if updater.OnUpdate then updater.OnUpdate(updater, 0.05) end
    end
end

-- A picture's bytes
local function Read(shot)
    local out, bits = {}, 0
    for i, c in ipairs(shot.cells) do
        bits = bits * 8 + c[1] * 4 + c[2] * 2 + c[3]
        if i % 8 == 0 then
            out[#out + 1] = string.char(math.floor(bits / 65536), math.floor(bits / 256) % 256, bits % 256)
            bits = 0
        end
    end
    return table.concat(out)
end

local function Number(text, from, count)
    local n = 0
    for i = from, from + count - 1 do n = n * 256 + text:byte(i) end
    return n
end

-- The text of the pictures from one on; a number seen before (the picture taken again) counts once
local function Text(from)
    local seen, out = {}, {}
    for i = from, #shots do
        local bytes = Read(shots[i])
        assert(bytes:sub(1, 3) == "TPL", "no mark")
        local number = Number(bytes, 8, 2)
        if not seen[number] then
            seen[number] = true
            assert(number == #out + 1, "picture " .. number .. " after " .. #out)
            out[number] = bytes:sub(16, 15 + Number(bytes, 10, 2))
        end
    end
    return table.concat(out)
end

assert(not updater.OnUpdate, "OnUpdate before it is switched on")
TP.LiveLine("before")
TP.ToggleLive()

-- Lines across pictures, with umlauts, a line break and a secret
local expected = {}
for i = 1, 1000 do
    local line = ("line %d äöüß %s"):format(i, ("x"):rep(i % 23))
    expected[i] = line
    TP.LiveLine(line)
end
TP.LiveLine("two\nlines")
TP.LiveLine(secret)
Run(60)
local text = Text(1)
local lines = {}
for line in text:gmatch("([^\n]*)\n") do
    assert(line:match("^%d+%.%d%d%d "), "no time: " .. line)
    lines[#lines + 1] = line:gsub("^%S+ ", "")
end
assert(lines[1]:find("^live: on"), lines[1])
for i, line in ipairs(expected) do assert(lines[i + 1] == "tp: " .. line, "line " .. i .. ": " .. tostring(lines[i + 1])) end
assert(lines[1002] == "tp: two\rlines", "a line break inside a line")
assert(#shots > 3, "all in " .. #shots .. " pictures")
assert(not text:find("before", 1, true) and not text:find("old", 1, true), "lines from before it was on")
assert(lines[1003] == "tp: <hidden>" and not text:find(secret, 1, true), "a secret value's text")
for i = 2, #shots do assert(shots[i].at - shots[i - 1].at > 1, "two pictures in one second") end
local big = #shots

-- A module's log, alone, within a few seconds; one begun anew from its start; a secret entry hidden
ImprovedForeverDB.ahLog[2] = "new"
Run(2)
assert(#shots == big, "a line doesn't wait for others")
Run(3)
assert(#shots == big + 1, "no picture for a single line")
assert(#shots[#shots].cells < 400, "cells of the last picture left over")
ImprovedForeverDB.ahLog = { "fresh", secret }
Run(5)
text = Text(1)
assert(text:find("ahLog: new\n", 1, true) and text:find("ahLog: fresh\n", 1, true), "the module's log")

-- None during a buy and the second after it, also when the pattern is up already
local before = #shots
buying = true
TP.LiveLine("while buying")
Run(10)
assert(#shots == before, "a picture during a buy")
buying = false
Run(0.9)
assert(#shots == before, "a picture right after a buy")
Run(5)
assert(#shots == before + 1, "none after the buy")
TP.LiveLine("buy begins")
local pattern = frames[#frames]
for _ = 1, 200 do
    if pattern.shown then break end
    Run(0.05)
end
assert(pattern.shown and #shots == before + 1, "the pattern is not up before its picture")
buying = true
Run(2)
assert(#shots == before + 1 and not pattern.shown, "the pattern stays up as a buy begins")
buying = false
Run(5)

-- A failed picture is taken again, with the same number
answer = "SCREENSHOT_FAILED"
TP.LiveLine("again")
Run(6)
answer = "SCREENSHOT_SUCCEEDED"
Run(3)
assert(Text(1):find("tp: again\n", 1, true), "a failed picture's lines are lost")
answer = nil
TP.LiveLine("no answer")
Run(8)
answer = "SCREENSHOT_SUCCEEDED"
Run(5)
assert(Text(1):find("tp: no answer\n", 1, true), "stuck without an answer")

-- Off: the rest goes out first, then nothing runs
TP.LiveLine("the last")
TP.ToggleLive()
Run(5)
assert(Text(1):find("tp: the last\n$"), "the rest is lost")
assert(not updater.OnUpdate and not pattern.shown, "still running when off")

if folder then
    for i, shot in ipairs(shots) do
        local rows = {}
        for y = 0, HEIGHT - 1 do
            local row = {}
            for x = 0, WIDTH - 1 do
                local c = x < COLS * CELL and shot.cells[math.floor(y / CELL) * COLS + math.floor(x / CELL) + 1]
                row[x + 1] = c and string.char(c[1] * 255, c[2] * 255, c[3] * 255) or "\90\120\60"
            end
            rows[y + 1] = table.concat(row)
        end
        local file = assert(io.open(("%s/%03d.ppm"):format(folder, i), "wb"))
        file:write(("P6\n%d %d\n255\n"):format(WIDTH, HEIGHT), table.concat(rows))
        file:close()
    end
    local file = assert(io.open(folder .. "/expected.txt", "wb"))
    file:write(Text(1))
    file:close()
end
print("live_check: ok, " .. #shots .. " pictures")
