-- /tp live: the log's lines out of the game without a /reload. They are drawn as a pattern of coloured cells in the
-- screen's top left corner, the game takes a screenshot of it, tools/shot_read.py reads the lines from the picture.
-- Sent are TP.Log's lines and every list in ImprovedForeverDB named "...Log" (the modules' probes), from the moment
-- it is switched on. While an auction house buy is under way, and a second after, no picture is taken.
--
-- A picture is one packet: "TPL", the run (4 bytes), its number in the run (2), the payload's length (2), the Adler-32
-- of all that and the payload (4), the payload. Numbers have their high byte first. Three bytes fill eight cells,
-- a cell holds three bits: red, green, blue.
-- The payloads in a row are one text. A line ends with \n, a line break inside a line is \r.
local _, TP = ...

local CELL, COLS, ROWS = 8, 120, 100 -- a cell in pixels, the pattern in cells
local HEADER = 15
local ROOM = COLS * ROWS * 3 / 8 - HEADER
local FLUSH = 3       -- seconds a line waits for others at most
local DRAWN = 0.1     -- seconds the pattern is up before the picture
local ANSWER = 3      -- seconds the game has to take it
local APART = 1.1     -- seconds between two pictures: the file's name counts in seconds
local AFTER_BUY = 1
local MAX_WAITING = 300000 -- bytes

local frame = CreateFrame("Frame")
local pattern
local live -- while on: { run, number, text (to send), lines, waiting (bytes), since, read = { [log] = lines read }, ... }

local function Bytes(n, count)
    local out = {}
    for i = count, 1, -1 do
        out[i] = string.char(n % 256)
        n = math.floor(n / 256)
    end
    return table.concat(out)
end

local function Adler(text)
    local a, b = 1, 0
    for i = 1, #text do
        a = (a + text:byte(i)) % 65521
        b = (b + a) % 65521
    end
    return Bytes(b, 2) .. Bytes(a, 2)
end

local function Packet(run, number, payload)
    local head = "TPL" .. Bytes(run, 4) .. Bytes(number, 2) .. Bytes(#payload, 2)
    return head .. Adler(head .. payload) .. payload
end

local function Cell(n)
    local cell = pattern.cells[n]
    if not cell then
        cell = pattern:CreateTexture(nil, "OVERLAY")
        cell:SetSize(CELL, CELL)
        cell:SetPoint("TOPLEFT", (n - 1) % COLS * CELL, -math.floor((n - 1) / COLS) * CELL)
        pattern.cells[n] = cell
    end
    return cell
end

local function Draw(packet)
    if not pattern then
        pattern = CreateFrame("Frame", nil, UIParent)
        pattern:SetFrameStrata("TOOLTIP")
        pattern:SetIgnoreParentScale(true)
        pattern:SetIgnoreParentAlpha(true)
        pattern:SetPoint("TOPLEFT")
        pattern:SetSize(COLS * CELL, ROWS * CELL)
        pattern.cells, pattern.used = {}, 0
    end
    -- One unit is one pixel
    pattern:SetScale(768 / select(2, GetPhysicalScreenSize()))
    local n = 0
    for i = 1, #packet, 3 do
        local a, b, c = packet:byte(i, i + 2)
        local bits = a * 65536 + (b or 0) * 256 + (c or 0)
        for k = 7, 0, -1 do
            n = n + 1
            local v = math.floor(bits / 8 ^ k) % 8
            local cell = Cell(n)
            cell:SetColorTexture(math.floor(v / 4), math.floor(v / 2) % 2, v % 2)
            cell:Show()
        end
    end
    for i = n + 1, pattern.used do pattern.cells[i]:Hide() end
    pattern.used = n
    pattern:Show()
end

-- A line to send, with the time it came in and the log it is from
local function Add(from, text)
    if issecretvalue and issecretvalue(text) then text = "<hidden>" end
    if live.waiting > MAX_WAITING then
        live.lost = (live.lost or 0) + 1
        return
    end
    if live.lost then
        local lost = live.lost
        live.lost = nil
        Add("live", lost .. " lines lost: too many at once")
    end
    local line = ("%.3f %s: %s"):format(GetTimePreciseSec() % 1000, from, (text:gsub("\r?\n", "\r"))) .. "\n"
    live.lines[#live.lines + 1] = line
    live.waiting = live.waiting + #line
    live.since = live.since or GetTime()
end

-- The modules' logs: what came in since the last frame. A list begun anew is read from its start.
-- ponytail: a full log that drops its oldest lines (taintLog) looks unchanged; compare its last line if that matters.
local function ReadLogs(skip)
    for name, log in pairs(ImprovedForeverDB or {}) do
        if type(name) == "string" and name:find("Log$") and type(log) == "table" then
            local from = live.read[log] or 0
            if #log > from then
                live.read[log] = #log
                for i = from + 1, skip and 0 or #log do
                    if type(log[i]) == "string" then Add(name, log[i]) end
                end
            end
        end
    end
end

local function Buying()
    local auction = ImprovedForever and ImprovedForever.Auction
    return auction and auction.buying and auction.buying() or false
end

local function Off()
    frame:SetScript("OnUpdate", nil)
    frame:UnregisterAllEvents()
    TP.Print(("live aus: %d Bilder."):format(live.number))
    live = nil
end

local function PutAway()
    pattern:Hide()
    live.drawnAt, live.shotAt = nil, nil
end

local function Update()
    local now = GetTime()
    ReadLogs()
    if Buying() then live.holdTill = now + AFTER_BUY end
    local hold = now < (live.holdTill or 0)
    if live.shotAt then
        -- No answer: the same packet once more
        if now - live.shotAt > ANSWER then PutAway() end
    elseif live.drawnAt then
        if hold then return PutAway() end
        if now - live.drawnAt >= DRAWN then
            live.shotAt, live.lastShot = now, now
            Screenshot()
        end
    elseif live.waiting == 0 then
        if live.stopping then Off() end
    elseif not hold and UIParent:IsVisible() and now - (live.lastShot or 0) >= APART
        and (live.stopping or live.waiting >= ROOM or now - live.since >= FLUSH) then
        live.text = live.text .. table.concat(live.lines)
        live.lines = {}
        live.payload = live.text:sub(1, ROOM)
        Draw(Packet(live.run, live.number + 1, live.payload))
        live.drawnAt = now
    end
end

frame:SetScript("OnEvent", function(_, event)
    if not (live and live.shotAt) then return end
    PutAway()
    if event ~= "SCREENSHOT_SUCCEEDED" then return end
    live.number = live.number + 1
    live.text = live.text:sub(#live.payload + 1)
    live.waiting = live.waiting - #live.payload
    if live.waiting == 0 then live.since = nil end
end)

-- What TP.Log writes
function TP.LiveLine(text)
    if live then Add("tp", text) end
end

function TP.ToggleLive()
    if live then
        live.stopping = true
        TP.Print("live: der Rest wird noch fotografiert.")
        return
    end
    live = { run = time(), number = 0, text = "", lines = {}, waiting = 0, read = {} }
    ReadLogs(true)
    frame:RegisterEvent("SCREENSHOT_SUCCEEDED")
    frame:RegisterEvent("SCREENSHOT_FAILED")
    frame:SetScript("OnUpdate", Update)
    Add("live", "on, " .. date("%Y-%m-%d %H:%M:%S"))
    TP.Print("live an: Logzeilen kommen als Screenshots, /tp live schaltet aus.")
end

-- For the test in the game: numbered lines
function TP.probes.lines(arg)
    for i = 1, tonumber(arg) or 1000 do TP.Log(("line %d äöüß"):format(i)) end
    TP.Print("Zeilen geschrieben.")
end
