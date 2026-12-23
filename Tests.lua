-- /tp tests: the in-game tests (TestData.lua, made from the test list by
-- tools/tests_to_lua.py) one at a time, like quests. Start runs one: its
-- checks (TestChecks.lua) are asked once a second, a blocked action is kept
-- with the addon the game blames. Passed / failed / skipped go to
-- ForeverTestPadDB.tests[id], with a screenshot for passed and failed;
-- tools/test_results.lua lists them. Escape closes the window (UISpecialFrames).
-- The pad, while it's open: A start, X passed, Y failed, RB skip, LB
-- screenshot, D-pad left / right the test before / after, up / down
-- scroll, RT runs the test's command shown, LT the next command, B close,
-- Select gives the pad back (held a second: taken again).
-- Opening it makes the account macro "Tests", for a wheel or the action bar.
local _, TP = ...

local READY = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t "
local WAITING = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14|t "
local STATE_TEXT = { pass = "|cff33ff33bestanden|r", fail = "|cffff3333nicht bestanden|r", skip = "übersprungen" }

local index = 1
local run            -- the test under way: { id, printed, met, blocked, shots, started }
local win, banner

local function Results()
    ForeverTestPadDB.tests = ForeverTestPadDB.tests or {}
    return ForeverTestPadDB.tests
end

local function Current()
    return TP.TESTS[index]
end

-- The first test from `from` on (wrapping) not yet passed
local function NextOpen(from)
    local n = #TP.TESTS
    for step = 0, n - 1 do
        local i = (from - 1 + step) % n + 1
        local result = Results()[TP.TESTS[i].id]
        if not (result and result.state == "pass") then return i end
    end
    return from
end

---------------------------------------------------------------------------
-- The test's slash commands, run by a press instead of the chat box.
-- ForeverTestPadDB.testCommand = { id, at } is the test and its command up next:
-- saved, as /reload is often one of them
---------------------------------------------------------------------------
local function Command()
    local test, saved = Current(), ForeverTestPadDB.testCommand
    local at = saved and saved.id == test.id and test.commands[saved.at] and saved.at or 1
    return test.commands[at], at
end

local function NextCommand()
    local test, _, at = Current(), Command()
    if #test.commands == 0 then return end
    ForeverTestPadDB.testCommand = { id = test.id, at = at % #test.commands + 1 }
    TP.RefreshTests()
end

-- The game's own table holds the commands once the chat box has read them
-- in, SlashCmdList those it has not yet. Only read: writing would taint the chat.
local function Handler(slash)
    slash = slash:upper()
    if hash_SlashCmdList[slash] then return hash_SlashCmdList[slash] end
    for key, fn in pairs(SlashCmdList) do
        local i = 1
        while _G["SLASH_" .. key .. i] do
            if _G["SLASH_" .. key .. i]:upper() == slash then return fn end
            i = i + 1
        end
    end
end

-- Only from a press: /reload and some probes need one
local function RunCommand()
    local command = Command()
    if not command then return end
    local slash, rest = command:match("^(%S+)%s*(.*)$")
    local fn = Handler(slash)
    if not fn then return TP.Print(command .. " gibt es hier nicht (Addon aus?).") end
    -- (moved on first: /reload ends the call)
    NextCommand()
    TP.Log("test command " .. command)
    TP.Print("Ausgeführt: " .. command)
    fn(rest, DEFAULT_CHAT_FRAME.editBox)
end

---------------------------------------------------------------------------
-- Screenshots: the window and banner hidden for the shot
---------------------------------------------------------------------------
local shotPending = nil
local ShotDone

-- Only from a press (a click, a pad button): the game takes a screenshot
-- only in a hardware event's call. into: the list its line goes to
local function Shot(reason, into)
    if shotPending then return end
    shotPending = { reason = reason, reopen = win and win:IsShown(), into = into }
    if win then win:Hide() end
    banner:Hide()
    Screenshot()
    -- (no SCREENSHOT_* event: the window comes back anyway)
    local pending = shotPending
    C_Timer.After(5, function()
        if shotPending == pending then ShotDone(false) end
    end)
end

function ShotDone(ok)
    local pending = shotPending
    shotPending = nil
    if not pending then return end
    local entry = date("%Y-%m-%d %H:%M:%S") .. " " .. pending.reason .. (ok and "" or " (failed)")
    if pending.into then pending.into[#pending.into + 1] = entry end
    TP.Log("test shot " .. entry)
    if pending.reopen then win:Show() end
    TP.RefreshTests()
end

---------------------------------------------------------------------------
-- A run
---------------------------------------------------------------------------
local function Tick()
    if not run then return end
    local checks = TP.TestChecks(run.id)
    local all = #checks > 0
    for i, check in ipairs(checks) do
        if not run.met[i] then
            local ok, met = pcall(check.met, run)
            run.met[i] = ok and met and true or nil
        end
        all = all and run.met[i]
    end
    if all and checks.auto and #run.blocked == 0 then
        TP.FinishTest("pass", "von selbst")
        return
    end
    TP.RefreshTests()
end

local ticker

function TP.StartTest()
    local test = Current()
    run = { id = test.id, printed = {}, met = {}, blocked = {}, shots = {}, started = date("%Y-%m-%d %H:%M:%S") }
    -- (saved, so a /reload inside the test keeps it)
    ForeverTestPadDB.testRun = run
    TP.Log("test start " .. test.id)
    if not ticker then ticker = C_Timer.NewTicker(1, Tick) end
    Tick()
end

function TP.FinishTest(state, how)
    local test = Current()
    local result = { state = state, at = date("%Y-%m-%d %H:%M:%S"), note = win.note:GetText() }
    if run and run.id == test.id then
        result.started, result.blocked, result.shots = run.started, run.blocked, run.shots
        result.met = {}
        for i, check in ipairs(TP.TestChecks(test.id)) do
            if run.met[i] then result.met[#result.met + 1] = check.label end
        end
    end
    result.how = how
    Results()[test.id] = result
    TP.Log("test " .. test.id .. " " .. state)
    TP.Print("Test " .. test.id .. ": " .. STATE_TEXT[state] .. ".")
    if state ~= "skip" then
        result.shots = result.shots or {}
        Shot(state, result.shots)
    end
    if run and run.id == test.id then
        run, ForeverTestPadDB.testRun = nil, nil
        if ticker then ticker:Cancel(); ticker = nil end
    end
    win.note:SetText("")
    ForeverTestPadDB.testCommand = nil
    index = NextOpen(index % #TP.TESTS + 1)
    TP.RefreshTests()
end

local function Blocked(event, addon, func)
    if not run then return end
    local line = date("%H:%M:%S") .. " " .. event .. " " .. tostring(addon) .. " " .. tostring(func)
    run.blocked[#run.blocked + 1] = line
    TP.RefreshTests()
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Body(test)
    local parts = {}
    if test.prep ~= "" then parts[#parts + 1] = "|cffaaaaaaVorher: " .. test.prep .. "|r" end
    parts[#parts + 1] = test.text
    for _, note in ipairs(test.combat) do parts[#parts + 1] = "|cffffaa55Kampf: " .. note .. "|r" end
    return table.concat(parts, "\n\n")
end

local function Status(test)
    local lines = {}
    for i, check in ipairs(TP.TestChecks(test.id)) do
        local met = run and run.id == test.id and run.met[i]
        lines[#lines + 1] = (met and READY or WAITING) .. check.label
    end
    local result = Results()[test.id]
    if run and run.id == test.id then
        lines[#lines + 1] = "|cff33ff99Läuft seit " .. run.started:sub(12) .. "|r"
            .. (#run.blocked > 0 and ("  |cffff3333Blockiert: " .. #run.blocked .. "×|r") or "")
    elseif result then
        lines[#lines + 1] = "Zuletzt " .. STATE_TEXT[result.state] .. " (" .. result.at .. ")"
    end
    lines[#lines + 1] = win.free and "|cffffd100Pad frei: Select 1 s halten holt es zurück|r"
        or "|cff9d917aSelect: Pad freigeben, das Fenster bleibt|r"
    return table.concat(lines, "\n")
end

function TP.RefreshTests()
    if not win then return end
    local test = Current()
    local open = 0
    for _, t in ipairs(TP.TESTS) do
        local result = Results()[t.id]
        if not (result and result.state == "pass") then open = open + 1 end
    end
    win.TitleText:SetText("Test " .. test.id .. " · " .. test.section .. " (" .. open .. " offen)")
    win.body:SetText(Body(test))
    win.child:SetHeight(win.body:GetStringHeight() + 4)
    win.scroll:UpdateScrollChildRect()
    win.status:SetText(Status(test))
    local command, at = Command()
    win.command:SetText(command and ("Befehl %d/%d:  |cffffffff%s|r"):format(at, #test.commands, command)
        or "|cff9d917aKein Befehl in diesem Test|r")
    win.runCommand:SetEnabled(command ~= nil)
    win.nextCommand:SetEnabled(#test.commands > 1)
    win.start:SetText(run and run.id == test.id and "Neu starten" or "Start")
    if run and not win:IsShown() and not shotPending then
        banner.text:SetText("Test " .. run.id .. " läuft · /tp tests" .. (#run.blocked > 0 and " · blockiert!" or ""))
        banner:Show()
    else
        banner:Hide()
    end
end

local function Button(parent, label, width, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24)
    b:SetText(label)
    b:SetScript("OnClick", onClick)
    return b
end

local function Build()
    win = CreateFrame("Frame", "ForeverTestPadTests", UIParent, "BasicFrameTemplateWithInset")
    win:SetSize(520, 512)
    win:SetPoint("CENTER")
    win:SetFrameStrata("HIGH")
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:SetScript("OnShow", TP.RefreshTests)
    win:SetScript("OnHide", TP.RefreshTests)
    tinsert(UISpecialFrames, "ForeverTestPadTests")

    local scroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 14, -32)
    scroll:SetPoint("BOTTOMRIGHT", -34, 222)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(460, 1)
    scroll:SetScrollChild(child)
    local body = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT")
    body:SetWidth(460)
    body:SetJustifyH("LEFT")
    body:SetSpacing(2)
    win.scroll, win.child, win.body = scroll, child, body

    local status = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    status:SetPoint("TOPLEFT", win, "BOTTOMLEFT", 16, 214)
    status:SetWidth(488)
    status:SetJustifyH("LEFT")
    win.status = status

    local note = CreateFrame("EditBox", nil, win, "InputBoxTemplate")
    note:SetSize(470, 22)
    note:SetPoint("BOTTOMLEFT", 22, 120)
    note:SetAutoFocus(false)
    note:SetScript("OnEnterPressed", note.ClearFocus)
    note:SetScript("OnEscapePressed", note.ClearFocus)
    local noteLabel = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    noteLabel:SetPoint("BOTTOMLEFT", note, "TOPLEFT", -4, 2)
    noteLabel:SetText("Notiz (optional)")
    win.note = note

    local command = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    command:SetPoint("BOTTOMLEFT", 16, 98)
    command:SetWidth(488)
    command:SetWordWrap(false)
    command:SetJustifyH("LEFT")
    win.command = command

    local function Move(step)
        index = (index - 1 + step) % #TP.TESTS + 1
        TP.RefreshTests()
    end
    local actions = {
        PADDLEFT = function() Move(-1) end,
        PADDRIGHT = function() Move(1) end,
        PAD1 = function() TP.StartTest() end,
        PADLSHOULDER = function() Shot("manual", run and run.shots) end,
        PAD3 = function() TP.FinishTest("pass") end,
        PAD4 = function() TP.FinishTest("fail") end,
        PADRSHOULDER = function() TP.FinishTest("skip") end,
        PADLTRIGGER = NextCommand,
        PADRTRIGGER = RunCommand,
        PAD2 = function() win:Hide() end,
        PADDUP = function() scroll:SetVerticalScroll(math.max(0, scroll:GetVerticalScroll() - 40)) end,
        PADDDOWN = function()
            scroll:SetVerticalScroll(math.min(scroll:GetVerticalScrollRange(), scroll:GetVerticalScroll() + 40))
        end,
    }
    win.nextCommand = Button(win, "Nächster (LT)", 150, NextCommand)
    win.nextCommand:SetPoint("BOTTOMLEFT", 16, 68)
    win.runCommand = Button(win, "Ausführen (RT)", 150, RunCommand)
    win.runCommand:SetPoint("LEFT", win.nextCommand, "RIGHT", 8, 0)
    local row1 = {
        Button(win, "<", 56, actions.PADDLEFT),
        Button(win, "Start (A)", 110, actions.PAD1),
        Button(win, "Screenshot (LB)", 130, actions.PADLSHOULDER),
        Button(win, ">", 56, actions.PADDRIGHT),
    }
    local row2 = {
        Button(win, "Bestanden (X)", 150, actions.PAD3),
        Button(win, "Nicht bestanden (Y)", 150, actions.PAD4),
        Button(win, "Überspringen (RB)", 150, actions.PADRSHOULDER),
    }
    -- (the pad's presses while it's open; never switched in a fight)
    win:SetScript("OnGamePadButtonDown", function(_, button)
        if actions[button] then actions[button]() end
    end)
    win:EnableGamePadButton(false)
    local function Pad(on)
        if not InCombatLockdown() then win:EnableGamePadButton(on) end
    end
    -- Select: the pad given back to the game, the window kept up (dimmed) to
    -- read while testing; Select held a second takes it again (read from
    -- the pad's state: the window hears no press while it lets go)
    local HOLD_BACK = 1
    local watch = CreateFrame("Frame", nil, win)
    watch:Hide()
    local function Free(on)
        win.free = on
        win:SetAlpha(on and 0.6 or 1)
        Pad(not on)
        watch:SetShown(on)
        TP.RefreshTests()
    end
    actions.PADBACK = function() Free(true) end
    watch:SetScript("OnUpdate", function(self)
        local state = C_GamePad.GetDeviceMappedState(C_GamePad.GetActiveDeviceID())
        local index = C_GamePad.ButtonBindingToIndex("PADBACK")
        local held = state and state.buttons and index and state.buttons[index + 1]
        if not held then
            self.since = nil
        elseif not self.since then
            self.since = GetTime()
        elseif GetTime() - self.since >= HOLD_BACK and not InCombatLockdown() then
            self.since = nil
            Free(false)
        end
    end)
    win:HookScript("OnShow", function() Pad(true) end)
    win:HookScript("OnHide", function()
        if win.free then Free(false) end
        Pad(false)
    end)
    win.start = row1[2]
    for i, b in ipairs(row1) do
        b:SetPoint("BOTTOMLEFT", row1[i - 1] or win, row1[i - 1] and "BOTTOMRIGHT" or "BOTTOMLEFT",
            row1[i - 1] and 8 or 16, row1[i - 1] and 0 or 40)
    end
    for i, b in ipairs(row2) do
        b:SetPoint("BOTTOMLEFT", row2[i - 1] or win, row2[i - 1] and "BOTTOMRIGHT" or "BOTTOMLEFT",
            row2[i - 1] and 8 or 16, row2[i - 1] and 0 or 12)
    end
    win:Hide()
end

local function BuildBanner()
    banner = CreateFrame("Frame", nil, UIParent)
    banner:SetSize(420, 22)
    banner:SetPoint("TOP", 0, -6)
    banner:SetFrameStrata("HIGH")
    local bg = banner:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.6)
    banner.text = banner:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    banner.text:SetPoint("CENTER")
    banner:Hide()
end

-- The macro that opens the window from a wheel or the action bar, for all characters
local MACRO, MACRO_ICON = "Tests", 134400
local function MakeMacro()
    if InCombatLockdown() or GetMacroIndexByName(MACRO) > 0 then return end
    if GetNumMacros() >= (MAX_ACCOUNT_MACROS or 120) then
        return TP.Print("Kein Platz für das Makro „" .. MACRO .. "“ (allgemeine Makros voll).")
    end
    if CreateMacro(MACRO, MACRO_ICON, "/tp tests") then
        TP.Print("Makro „" .. MACRO .. "“ angelegt: auf ein Rad legen, dann öffnet das Pad dieses Fenster.")
    end
end

function TP.ToggleTests()
    MakeMacro()
    if not win then
        Build()
        index = NextOpen(1)
        -- (kept over /reload: the test under way, else the one whose command ran)
        local kept = run or ForeverTestPadDB.testCommand
        for i, t in ipairs(TP.TESTS) do
            if kept and t.id == kept.id then index = i end
        end
    end
    win:SetShown(not win:IsShown())
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
BuildBanner()
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_ACTION_BLOCKED")
events:RegisterEvent("ADDON_ACTION_FORBIDDEN")
events:RegisterEvent("SCREENSHOT_SUCCEEDED")
events:RegisterEvent("SCREENSHOT_FAILED")
events:SetScript("OnEvent", function(_, event, addon, func)
    if event == "PLAYER_LOGIN" then
        run = ForeverTestPadDB.testRun
        if run then ticker = C_Timer.NewTicker(1, Tick) end
        local IF = rawget(_G, "ImprovedForever")
        if IF and IF.Print then
            hooksecurefunc(IF, "Print", function(msg)
                if run then run.printed[#run.printed + 1] = tostring(msg) end
            end)
        end
    elseif event == "SCREENSHOT_SUCCEEDED" or event == "SCREENSHOT_FAILED" then
        ShotDone(event == "SCREENSHOT_SUCCEEDED")
    else
        Blocked(event, addon, func)
    end
end)
