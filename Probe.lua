-- /tp probe start|stop|clear: logs into ForeverTestPadDB.probe every change of
-- the frame manager's focus and row, and every pad button press. Presses are
-- polled with IsKeyDown, not caught by a frame of ours, so the probe takes no
-- input away from the game.
local _, TP = ...
local P = TP.probes

local SHOULDERS = { "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER" }
local BUTTONS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
    "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK", "PADBACK", "PADFORWARD",
    "PADSOCIAL", "PADPADDLE1", "PADPADDLE2", "PADPADDLE3", "PADPADDLE4" }

-- tostring errors on secret values.
local function Str(value)
    local ok, text = pcall(tostring, value)
    return ok and text or "<hidden>"
end

local function Name(frame)
    if not frame then return "nil" end
    local ok, name = pcall(function() return frame:GetName() or frame:GetDebugName() end)
    return ok and Str(name) or "<forbidden>"
end

local function FocusState()
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    if not manager then return "no FrameControlsManager" end
    local shown = {}
    for i, frame in ipairs(manager.shownFrames or {}) do shown[i] = Name(frame) end
    return "focus=" .. Name(manager.focusedFrame) .. " uiFocused=" .. Str(manager.isUIFocused)
        .. " shown={" .. table.concat(shown, ",") .. "}"
end

local function Bindings()
    local parts = {}
    for i, key in ipairs(SHOULDERS) do parts[i] = key .. "=" .. Str(GetBindingAction(key, true)) end
    return table.concat(parts, " ")
end

local function NavButton()
    local ok, button = pcall(function() return SmartNavigation:GetCurrentButton() end)
    return ok and Name(button) or "?"
end

-- Shown frames that take pad buttons themselves (OnGamePadButtonDown).
local function Receivers()
    local names = {}
    local frame = EnumerateFrames()
    while frame do
        local ok, on = pcall(function() return frame:IsGamePadButtonEnabled() and frame:IsVisible() end)
        if ok and on then names[#names + 1] = Name(frame) end
        frame = EnumerateFrames(frame)
    end
    return table.concat(names, ",")
end

local watcher = CreateFrame("Frame")
local held, lastState = {}, nil
local watched, lastWatched -- name of a frame whose shown state and anchors the probe follows

local function WatchedState()
    local frame = _G[watched]
    if not frame then return "missing" end
    local points = {}
    for i = 1, frame:GetNumPoints() do
        local point, relative, relativePoint, x, y = frame:GetPoint(i)
        points[i] = Str(point) .. ">" .. Name(relative) .. ":" .. Str(relativePoint) .. " " .. Str(x) .. "," .. Str(y)
    end
    return "shown=" .. Str(frame:IsShown()) .. " visible=" .. Str(frame:IsVisible()) .. " alpha=" .. Str(frame:GetAlpha())
        .. " points={" .. table.concat(points, ";") .. "}"
end

local function Watch()
    for _, button in ipairs(BUTTONS) do
        local down = IsKeyDown(button)
        if down and not held[button] then
            TP.Log("press " .. button .. " action=" .. Str(GetBindingAction(button, true)) .. " nav=" .. NavButton()
                .. " receivers={" .. Receivers() .. "} " .. FocusState())
        end
        held[button] = down
    end
    local state = FocusState() .. " " .. Bindings()
    if state ~= lastState then
        lastState = state
        TP.Log("state " .. state)
    end
    if watched then
        local now = WatchedState()
        if now ~= lastWatched then
            lastWatched = now
            TP.Log("watch " .. watched .. " " .. now)
        end
    end
end

-- arg: global frame name the running probe also follows; without arg, none.
function P.watch(arg)
    watched, lastWatched = arg, nil
    TP.Print("Beobachte " .. Str(arg) .. ". Läuft mit /tp probe start.")
end

function P.start()
    lastState = nil
    TP.Log("start " .. date("%Y-%m-%d %H:%M:%S") .. " build=" .. Str(select(4, GetBuildInfo()))
        .. " version=" .. Str(GetBuildInfo()))
    watcher:SetScript("OnUpdate", Watch)
    TP.Print("Sonde läuft. /tp probe stop, dann /reload zum Speichern.")
end

function P.stop()
    watcher:SetScript("OnUpdate", nil)
    TP.Log("stop")
    TP.Print("Sonde gestoppt, " .. #ForeverTestPadDB.probe .. " Zeilen. /reload zum Speichern.")
end

function P.clear()
    wipe(ForeverTestPadDB.probe)
    TP.Print("Log geleert.")
end

local function Done(name, text)
    TP.Log(name .. ": " .. text)
    TP.Print("Sonde " .. name .. ": " .. text)
end

-- arg: global frame name; logs its anchors, children and parent chain.
function P.frame(arg)
    local frame = arg and _G[arg]
    if type(frame) ~= "table" or not frame.GetParent then return Done("frame", "no frame " .. Str(arg)) end
    local points, children = {}, {}
    for i = 1, frame:GetNumPoints() do
        local point, relative, relativePoint = frame:GetPoint(i)
        points[i] = Str(point) .. ">" .. Name(relative) .. ":" .. Str(relativePoint)
    end
    for i, child in ipairs({ frame:GetChildren() }) do children[i] = Name(child) .. (child:IsShown() and "+" or "-") end
    Done("frame", Name(frame) .. " points={" .. table.concat(points, ",") .. "} children={" .. table.concat(children, ",") .. "}")
    while frame do
        local ok, info = pcall(function()
            return Name(frame) .. " shown=" .. Str(frame:IsShown()) .. " visible=" .. Str(frame:IsVisible())
                .. " alpha=" .. Str(frame:GetAlpha()) .. " effAlpha=" .. Str(frame:GetEffectiveAlpha())
                .. " strata=" .. Str(frame:GetFrameStrata()) .. " mouse=" .. Str(frame:IsMouseEnabled())
        end)
        Done("frame", ok and info or Str(info))
        frame = frame:GetParent()
    end
end

---------------------------------------------------------------------------
-- S-3 taint experiments, one subcommand each. Each may taint the game's
-- state until /reload; that is what they measure. Blocked actions land in the
-- log through ForeverTestPad.lua's ADDON_ACTION_* handler.
---------------------------------------------------------------------------

local function Keys(map)
    local keys = {}
    for key in pairs(map) do keys[#keys + 1] = Str(key) end
    table.sort(keys)
    return table.concat(keys, ",")
end

local function BagView()
    for _, name in ipairs(UISpecialFrames) do
        local frame = _G[name]
        if name:find("^Baganator_.*BackpackViewFrame") and frame and frame:IsVisible() then return frame end
    end
end

local function FirstItem(frame)
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsVisible() then
            if child.GetBagID then return child end
            local found = FirstItem(child)
            if found then return found end
        end
    end
end

-- A button of ours on top of everything, for experiments that need a click.
local function ClickButton(name, text, y, template)
    local button = _G[name]
    if not button then
        button = CreateFrame("Button", name, UIParent, (template and template .. "," or "") .. "UIPanelButtonTemplate")
        button:SetSize(220, 28)
        button:SetPoint("TOP", 0, y)
        button:SetFrameStrata("FULLSCREEN_DIALOG")
        button:SetText(text)
    end
    button:Show()
    return button
end

-- A shown frame of ours for OnClick handlers that anchor menus or tooltips.
local anchor = CreateFrame("Frame", "ForeverTestPadProbeAnchor", UIParent)
anchor:SetSize(32, 32)
anchor:SetPoint("TOP", 0, -200)

-- Forever's real cursor on a Baganator item, through SmartNavigation (the
-- frame manager is not involved).
function P.cursor()
    local view = BagView()
    local item = view and FirstItem(view)
    if not item then return Done("cursor", "no Baganator backpack window with items open") end
    local before = NavButton()
    local ok, err = pcall(function() SmartNavigation:SelectButton(item) end)
    local pointer = SmartNavigation and SmartNavigation.Pointer
    Done("cursor", "SelectButton ok=" .. Str(ok) .. " err=" .. Str(err) .. " nav " .. before .. " -> " .. NavButton()
        .. " pointerShown=" .. Str(pointer and pointer:IsShown()) .. " " .. FocusState())
end

local function CategoriesByName()
    local found = {}
    pcall(function()
        for _, category in ipairs(SettingsPanel:GetCategoryList():GetAllCategories()) do
            found[category:GetName()] = category
        end
    end)
    return found
end

-- arg: category name as shown in the AddOns tab. Opens it the way ForeverCore
-- does: the client's restricted opener through securecallfunction, since
-- Settings.OpenToCategory runs Blizzard Lua under our call path. The opener
-- wants a number; some addons (Baganator) set a string ID, so the log lists
-- the category's numeric fields as candidates.
function P.settings(arg)
    arg = arg or "KeepOrSell"
    local category = CategoriesByName()[arg]
    if not category then return Done("settings", "no category " .. Str(arg) .. ", known={" .. Keys(CategoriesByName()) .. "}") end
    local numbers = {}
    for key, value in pairs(category) do
        if type(value) == "number" then numbers[#numbers + 1] = Str(key) .. "=" .. value end
    end
    local id = category:GetID()
    if type(id) ~= "number" then return Done("settings", arg .. " id=" .. Str(id) .. " numbers={" .. table.concat(numbers, ",") .. "}") end
    local ok, err = pcall(securecallfunction, C_SettingsUtil.OpenSettingsPanel, id)
    Done("settings", arg .. " id=" .. id .. " ok=" .. Str(ok) .. " err=" .. Str(err))
end

-- arg: addon name.
function P.compartment(arg)
    arg = arg or "Baganator"
    local func = C_AddOns.GetAddOnMetadata(arg, "AddonCompartmentFunc")
    local fn = func and _G[strtrim(func)]
    if type(fn) ~= "function" then return Done("compartment", arg .. " has no AddonCompartmentFunc (" .. Str(func) .. ")") end
    local ok, err = pcall(fn, arg, "LeftButton", anchor)
    Done("compartment", arg .. " " .. func .. " ok=" .. Str(ok) .. " err=" .. Str(err))
end

-- arg: LibDataBroker object name; without it, logs the known names.
function P.ldb(arg)
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    if not ldb then return Done("ldb", "no LibDataBroker loaded") end
    local names = {}
    for name in ldb:DataObjectIterator() do names[name] = true end
    local object = arg and ldb:GetDataObjectByName(arg)
    if not (object and object.OnClick) then return Done("ldb", "no launcher " .. Str(arg) .. ", known={" .. Keys(names) .. "}") end
    local icon = _G["LibDBIcon10_" .. arg]
    local frame = icon and icon:IsVisible() and icon or anchor
    local ok, err = pcall(object.OnClick, frame, "LeftButton")
    Done("ldb", arg .. " OnClick on " .. Name(frame) .. " ok=" .. Str(ok) .. " err=" .. Str(err))
end

local PAD1_SECONDS = 10
local padOwner = CreateFrame("Frame")
local padTarget = CreateFrame("Button", "ForeverTestPadProbePad1", UIParent)
padTarget:RegisterForClicks("AnyUp", "AnyDown")
padTarget:SetScript("OnClick", function(_, button, down)
    TP.Log("pad1: click reached ForeverTestPadProbePad1 " .. Str(button) .. " down=" .. Str(down))
end)

local function PadStop(reason)
    padOwner:SetScript("OnUpdate", nil)
    padOwner:UnregisterAllEvents()
    ClearOverrideBindings(padOwner)
    TP.Log("pad1: stopped (" .. reason .. ")")
end
padOwner:SetScript("OnEvent", function() PadStop("combat") end)

-- Binds PAD1 without priority to a button of ours while a Baganator window is
-- open, and logs every change of what PAD1 runs, read each frame.
function P.pad1()
    if InCombatLockdown() then return Done("pad1", "in combat") end
    local view = BagView()
    if not view then return Done("pad1", "no Baganator backpack window open") end
    SetOverrideBindingClick(padOwner, false, "PAD1", padTarget:GetName())
    padOwner:RegisterEvent("PLAYER_REGEN_DISABLED")
    local started, frames, last = GetTime(), 0, nil
    padOwner:SetScript("OnUpdate", function()
        frames = frames + 1
        local action = Str(GetBindingAction("PAD1", true))
        if action ~= last then
            last = action
            TP.Log("pad1: frame " .. frames .. " PAD1=" .. action)
        end
        if not view:IsVisible() then
            PadStop("window closed after " .. frames .. " frames")
        elseif GetTime() - started > PAD1_SECONDS then
            PadStop(PAD1_SECONDS .. "s, " .. frames .. " frames")
        end
    end)
    Done("pad1", "bound for " .. PAD1_SECONDS .. "s, press A on the Baganator window")
end

local function EnableStates()
    local states, player = {}, UnitName("player")
    for i = 1, C_AddOns.GetNumAddOns() do
        local ok, state = pcall(C_AddOns.GetAddOnEnableState, i, player)
        states[C_AddOns.GetAddOnInfo(i)] = ok and state or "error"
    end
    return states
end

-- Shows a button that saves the addon list and reloads; the next login logs
-- whether the enable states survived.
function P.addons()
    local button = ClickButton("ForeverTestPadProbeAddons", "TP: Speichern + neu laden", -60)
    button:SetScript("OnClick", function()
        ForeverTestPadDB.addonsBefore = EnableStates()
        TP.Log("addons: SaveAddOns + ReloadUI")
        C_AddOns.SaveAddOns()
        ReloadUI()
    end)
    Done("addons", "button shown")
end

local loginCheck = CreateFrame("Frame")
loginCheck:RegisterEvent("PLAYER_LOGIN")
loginCheck:SetScript("OnEvent", function()
    local before = ForeverTestPadDB.addonsBefore
    if not before then return end
    ForeverTestPadDB.addonsBefore = nil
    local after, changed, count = EnableStates(), {}, 0
    for name, state in pairs(before) do
        count = count + 1
        if after[name] ~= state then changed[#changed + 1] = name .. " " .. Str(state) .. "->" .. Str(after[name]) end
    end
    TP.Log("addons: after reload " .. count .. " compared, changed={" .. table.concat(changed, ",") .. "}")
end)

-- Rare creatures seen through unit events only, never a nameplate frame: each
-- creature once a run (its first event), the rare ones flagged; a hidden GUID once an
-- event. A second /tp probe rares turns it off.
local rareWatch = CreateFrame("Frame")
local RARE_EVENTS = { "NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED" }
local RARE_CLASSES = { rare = true, rareelite = true, worldboss = true }
local rareSeen, hiddenSeen
rareWatch:SetScript("OnEvent", function(_, event, unit)
    unit = unit or (event == "UPDATE_MOUSEOVER_UNIT" and "mouseover" or "target")
    local guid = UnitGUID(unit)
    if issecretvalue and issecretvalue(guid) then
        if not hiddenSeen[event] then TP.Log("rares: " .. event .. " guid <hidden>") end
        hiddenSeen[event] = true
        return
    end
    if type(guid) ~= "string" or rareSeen[guid] or not guid:find("^Creature") then return end
    rareSeen[guid] = true
    local class = UnitClassification(unit)
    local npc = select(6, strsplit("-", guid))
    TP.Log("rares: " .. event .. " " .. Str(unit) .. " class=" .. Str(class) .. " name=" .. Str(UnitName(unit))
        .. " npc=" .. Str(npc) .. (RARE_CLASSES[class] and " RARE" or ""))
    if RARE_CLASSES[class] then TP.Print("Sonde rares: " .. Str(UnitName(unit)) .. " (" .. Str(class) .. ")") end
end)

function P.rares()
    if rareSeen then
        for _, e in ipairs(RARE_EVENTS) do rareWatch:UnregisterEvent(e) end
        local n = 0
        for _ in pairs(rareSeen) do n = n + 1 end
        rareSeen = nil
        return Done("rares", "off, " .. n .. " creatures seen")
    end
    rareSeen, hiddenSeen = {}, {}
    for _, e in ipairs(RARE_EVENTS) do rareWatch:RegisterEvent(e) end
    Done("rares", "on: nameplates, mouseover and target")
end

-- Threat of player, pet and party on the target, at most once a second while
-- threat events come: every threat query and whether the game keeps it secret.
-- A second /tp probe threat turns it off.
local threatWatch = CreateFrame("Frame")
local THREAT_EVENTS = { "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE", "PLAYER_TARGET_CHANGED" }
local THREAT_UNITS = { "player", "pet", "party1", "party2", "party3", "party4" }
local threatOn, threatLast = false, 0

local function Secret(value)
    return issecretvalue and issecretvalue(value) and "<hidden>" or Str(value)
end

local function ThreatLine(unit)
    local detailed = { UnitDetailedThreatSituation(unit, "target") }
    for i = 1, 5 do detailed[i] = Secret(detailed[i]) end
    return unit .. " sit=" .. Secret(UnitThreatSituation(unit, "target"))
        .. " detailed=" .. table.concat(detailed, "/", 1, 5)
        .. " lead=" .. Secret(UnitThreatLeadSituation(unit, "target"))
        .. " ofLead=" .. Secret(UnitThreatPercentageOfLead(unit, "target"))
        .. " secretState=" .. Str(C_Secrets.ShouldUnitThreatStateBeSecret(unit, "target"))
        .. " secretValues=" .. Str(C_Secrets.ShouldUnitThreatValuesBeSecret(unit, "target"))
end

-- (each event's count since the last line: how often they come)
local threatCounts = {}

threatWatch:SetScript("OnEvent", function(_, event)
    threatCounts[event] = (threatCounts[event] or 0) + 1
    if not UnitExists("target") or GetTime() - threatLast < 1 then return end
    threatLast = GetTime()
    local counts = {}
    for name, n in pairs(threatCounts) do counts[#counts + 1] = name .. "=" .. n end
    wipe(threatCounts)
    TP.Log(("threat: t=%.1f target=%s class=%s boss=%s combat=%s events={%s}"):format(GetTime() % 1000,
        Secret(UnitName("target")), Secret(UnitClassification("target")),
        Secret(UnitIsBossMob("target")), Str(InCombatLockdown()), table.concat(counts, ",")))
    for _, unit in ipairs(THREAT_UNITS) do
        if UnitExists(unit) then TP.Log("threat:   " .. ThreatLine(unit)) end
    end
end)

function P.threat()
    threatOn = not threatOn
    for _, e in ipairs(THREAT_EVENTS) do
        if threatOn then threatWatch:RegisterEvent(e) else threatWatch:UnregisterEvent(e) end
    end
    if not threatOn then return Done("threat", "off") end
    Done("threat", "on; warning=" .. Str(IsThreatWarningEnabled())
        .. " threatWarning=" .. Str(GetCVar("threatWarning")) .. " threatShowNumeric=" .. Str(GetCVar("threatShowNumeric"))
        .. " nameplateThreatDisplay=" .. Str(GetCVar("nameplateThreatDisplay")))
end

-- Interact icons and gathering tracking: the soft-target CVars, each soft
-- interact target (kind, name, dead or not) and the minimap's tracking types.
-- "/tp probe loot all" also turns on every interact icon as temporary values,
-- as ImprovedForever_Minimap/Highlight.lua does, until "/tp probe loot" puts the
-- Gamepad UI's back (or none without it) and logs the CVars again.
local lootWatch = CreateFrame("Frame")
local SOFT_CVARS = { "SoftTargetInteract", "SoftTargetIconEnemy", "SoftTargetIconInteract", "SoftTargetIconGameObject",
    "SoftTargetLowPriorityIcons", "SoftTargetNameplateInteract", "SoftTargetInteractRange", "SoftTargetInteractArc" }
local ICONS = { "SoftTargetIconEnemy", "SoftTargetIconInteract", "SoftTargetIconGameObject", "SoftTargetLowPriorityIcons" }
local PAD_VALUES = { SoftTargetIconEnemy = "0", SoftTargetIconInteract = "1", SoftTargetIconGameObject = "1" }
local lootOn, lootAll = false, false

local function SoftCVars()
    local parts = {}
    for _, name in ipairs(SOFT_CVARS) do parts[#parts + 1] = name .. "=" .. Str(GetCVar(name)) end
    return table.concat(parts, " ")
end

lootWatch:SetScript("OnEvent", function()
    local guid = UnitGUID("softinteract")
    if not guid then return TP.Log("loot: softinteract none") end
    local kind = not (issecretvalue and issecretvalue(guid)) and guid:match("^(%a+)") or "<hidden>"
    TP.Log("loot: softinteract kind=" .. kind
        .. " name=" .. Secret(UnitName("softinteract")) .. " dead=" .. Secret(UnitIsDead("softinteract")))
end)

function P.loot(arg)
    lootOn = not lootOn
    if not lootOn then
        lootWatch:UnregisterEvent("PLAYER_SOFT_INTERACT_CHANGED")
        TP.Log("loot: before restore " .. SoftCVars())
        if lootAll then
            local pad = GetCVarBool("GamePadEnable")
            for _, name in ipairs(ICONS) do
                if pad and PAD_VALUES[name] then
                    C_CVar.SetTempCVar(name, PAD_VALUES[name])
                else
                    C_CVar.RemoveTempCVar(name)
                end
            end
            lootAll = false
        end
        return Done("loot", "off, " .. SoftCVars())
    end
    TP.Log("loot: " .. SoftCVars())
    for i = 1, C_Minimap.GetNumTrackingTypes() do
        local info = C_Minimap.GetTrackingInfo(i)
        if info then
            TP.Log(("loot: tracking %d %s type=%s sub=%s spell=%s active=%s"):format(i, Str(info.name),
                Str(info.type), Str(info.subType), Str(info.spellID), Str(info.active)))
        end
    end
    if arg == "all" then
        for _, name in ipairs(ICONS) do C_CVar.SetTempCVar(name, "1") end
        lootAll = true
    end
    lootWatch:RegisterEvent("PLAYER_SOFT_INTERACT_CHANGED")
    Done("loot", "on" .. (lootAll and ", all icons" or "") .. ": look at corpses, herbs, ore, chests")
end

-- With the mailbox's send tab open: puts the first item of the backpack that
-- isn't soulbound into the mail by the API and, with an arg, writes it as
-- recipient. Logs the player's name forms and which banks the game has.
function P.mail(arg)
    TP.Log("mail: name=" .. Str(UnitName("player")) .. " full=" .. Str(GetUnitName("player", false))
        .. " withRealm=" .. Str(GetUnitName("player", true)))
    for key, value in pairs(Enum.BankType) do
        TP.Log("mail: bank " .. key .. "=" .. value .. " canView=" .. Str(C_Bank.CanViewBank(value)))
    end
    if not (SendMailFrame and SendMailFrame:IsShown()) then return Done("mail", "open the send tab first") end
    local free
    for i = 1, ATTACHMENTS_MAX_SEND do
        if not GetSendMailItem(i) then free = i break end
    end
    if not free then return Done("mail", "no free attachment slot") end
    for slot = 1, C_Container.GetContainerNumSlots(0) do
        local info = C_Container.GetContainerItemInfo(0, slot)
        if info and not info.isBound then
            ClearCursor()
            C_Container.PickupContainerItem(0, slot)
            ClickSendMailItemButton(free)
            local name = GetSendMailItem(free)
            if arg then SendMailNameEditBox:SetText(arg) end
            return Done("mail", "slot " .. slot .. " -> attachment " .. free .. ": " .. Str(name)
                .. (arg and (", recipient " .. arg) or ""))
        end
    end
    Done("mail", "no unbound item in the backpack")
end

local XP_ITEMS = { 274709, 274710, 274711, 274712, 289334 }

-- Rest and XP bonuses: rested XP, resting, every aura on the player (with
-- its tooltip's text), and what the XP items' tooltips say.
function P.xp()
    TP.Log(("xp: rested=%s resting=%s level=%s"):format(Secret(GetXPExhaustion()), Secret(IsResting()),
        Secret(UnitLevel("player"))))
    for i = 1, 40 do
        local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if not aura then break end
        local lines = {}
        local tip = C_TooltipInfo.GetUnitBuffByAuraInstanceID("player", aura.auraInstanceID)
        for _, line in ipairs(tip and tip.lines or {}) do lines[#lines + 1] = Secret(line.leftText) end
        TP.Log("xp: aura " .. Secret(aura.name) .. " spell=" .. Secret(aura.spellId) .. " | " .. table.concat(lines, " / "))
    end
    for _, id in ipairs(XP_ITEMS) do
        local lines = {}
        local tip = C_TooltipInfo.GetItemByID(id)
        for _, line in ipairs(tip and tip.lines or {}) do lines[#lines + 1] = Secret(line.leftText) end
        TP.Log("xp: item " .. id .. " count=" .. Str(C_Item.GetItemCount(id)) .. " | " .. table.concat(lines, " / "))
    end
    Done("xp", "logged; run again with a food or XP buff on")
end

-- Layer clues: the server, instance and zone parts of the target's GUID, on
-- every target, party and zone change, with whether you lead the party.
local layerWatch = CreateFrame("Frame")
local LAYER_EVENTS = { "PLAYER_TARGET_CHANGED", "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED", "ZONE_CHANGED_NEW_AREA" }
local layerOn = false

layerWatch:SetScript("OnEvent", function(_, event)
    local guid = UnitGUID("target")
    local parts = "none"
    if type(guid) == "string" and not (issecretvalue and issecretvalue(guid)) and guid:find("^Creature") then
        local _, _, server, instance, zone, npc = strsplit("-", guid)
        parts = ("server=%s instance=%s zone=%s npc=%s"):format(server, instance, zone, npc)
    elseif guid then
        parts = Secret(guid)
    end
    TP.Log(("layer: %s %s group=%s leader=%s map=%s"):format(event, parts, Str(IsInGroup()),
        Str(UnitIsGroupLeader("player")), Str(C_Map.GetBestMapForUnit("player"))))
end)

function P.layer()
    layerOn = not layerOn
    for _, e in ipairs(LAYER_EVENTS) do
        if layerOn then layerWatch:RegisterEvent(e) else layerWatch:UnregisterEvent(e) end
    end
    Done("layer", layerOn and "on: target an NPC before and after each party change" or "off")
end

local MACRO_LINES = 30

-- A secure macro button whose macrotext is far over 255 characters; each line
-- logs its number, so the log shows how far it ran.
function P.macro()
    if InCombatLockdown() then return Done("macro", "in combat") end
    local lines = {}
    for i = 1, MACRO_LINES do
        lines[i] = "/run local l=ForeverTestPadDB.probe l[#l+1]=\"macro: line " .. i .. " of " .. MACRO_LINES .. " ran\""
    end
    local text = table.concat(lines, "\n")
    local button = ClickButton("ForeverTestPadProbeMacro", "TP: Makro", -95, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "macro")
    button:SetAttribute("macrotext", text)
    Done("macro", "macrotext " .. #text .. " chars, " .. MACRO_LINES .. " lines, button shown")
end

---------------------------------------------------------------------------
-- Data out through a screenshot: bands of cells in the screen's top left
-- corner, one under the other, each with a cell size and either black / white
-- cells (1 bit) or the 8 corner colours (3 bits: red, green, blue).
---------------------------------------------------------------------------
local SHOT_BANDS = { { 4, 1 }, { 6, 1 }, { 8, 1 }, { 8, 3 }, { 12, 3 }, { 16, 3 } } -- { cell in pixels, bits }
local SHOT_WIDTH, SHOT_HEIGHT = 960, 96 -- of a band, in pixels
local shotFrame, shotTries, shotAt
local shotEvents = CreateFrame("Frame")

-- The pattern's bits, the same for every reader that starts with the seed
local function ShotBits(seed)
    local x = seed
    return function()
        x = x * 16807 % 2147483647
        return x > 1073741823 and 1 or 0
    end
end

local function DrawShot(seed)
    if not shotFrame then
        shotFrame = CreateFrame("Frame", nil, UIParent)
        shotFrame:SetFrameStrata("TOOLTIP")
        shotFrame:SetIgnoreParentScale(true)
        shotFrame:SetIgnoreParentAlpha(true)
        shotFrame:SetPoint("TOPLEFT")
        shotFrame:SetSize(SHOT_WIDTH, SHOT_HEIGHT * #SHOT_BANDS)
        shotFrame.cells = {}
    end
    -- One unit is one pixel
    shotFrame:SetScale(768 / select(2, GetPhysicalScreenSize()))
    local bit, n = ShotBits(seed), 0
    for band, b in ipairs(SHOT_BANDS) do
        local size, bits = b[1], b[2]
        for row = 0, SHOT_HEIGHT / size - 1 do
            for col = 0, SHOT_WIDTH / size - 1 do
                n = n + 1
                local cell = shotFrame.cells[n]
                if not cell then
                    cell = shotFrame:CreateTexture(nil, "OVERLAY")
                    cell:SetSize(size, size)
                    cell:SetPoint("TOPLEFT", col * size, -(band - 1) * SHOT_HEIGHT - row * size)
                    shotFrame.cells[n] = cell
                end
                local red = bit()
                if bits == 3 then
                    cell:SetColorTexture(red, bit(), bit())
                else
                    cell:SetColorTexture(red, red, red)
                end
            end
        end
    end
    shotFrame:Show()
    return n
end

local function TakeShot(how)
    shotTries = shotTries + 1
    shotAt = GetTime()
    TP.Log(("shot %d: %s %s"):format(shotTries, how, date("%m%d%y_%H%M%S")))
    Screenshot()
end

local function EndShots(text)
    shotEvents:UnregisterAllEvents()
    shotFrame:Hide()
    Done("shot", text)
end

shotEvents:SetScript("OnEvent", function(_, event)
    TP.Log(("shot %d: %s after %.2f s"):format(shotTries, event, GetTime() - shotAt))
    if shotTries > 1 then return EndShots("done, /reload saves the log") end
    -- The second one without a press. The file's name counts in seconds.
    C_Timer.After(1.5, function()
        TP.Log("shot: cells " .. DrawShot(2))
        C_Timer.After(0.2, function()
            local try = shotTries + 1
            TakeShot("timer")
            C_Timer.After(5, function()
                if shotTries == try and shotFrame:IsShown() then EndShots("no answer without a press") end
            end)
        end)
    end)
end)

function P.shot()
    shotTries = 0
    shotEvents:RegisterEvent("SCREENSHOT_SUCCEEDED")
    shotEvents:RegisterEvent("SCREENSHOT_FAILED")
    local started = debugprofilestop()
    local cells = DrawShot(1)
    TP.Log(("shot: screen %d x %d, cells %d, drawn in %.0f ms"):format(GetPhysicalScreenSize(), select(2, GetPhysicalScreenSize()),
        cells, debugprofilestop() - started))
    local button = ClickButton("ForeverTestPadProbeShot", "TP: Foto", -130)
    button:SetScript("OnClick", function(self)
        self:Hide()
        TakeShot("press")
    end)
    Done("shot", "click the button, then wait for the second shot")
end

---------------------------------------------------------------------------
-- How fast the auction house buys: the item open in ImprovedForever's
-- auction window, refreshed and bought by buttons of ours, that window's
-- own messages held meanwhile. It really buys: at most BUY_MAX auctions
-- or units, each only at the lowest price up at the start.
---------------------------------------------------------------------------
local BUY_MAX, STRESS_SECONDS, ANSWER_WAIT = 5, 60, 3
local BUY_EVENTS = { "AUCTION_HOUSE_THROTTLED_MESSAGE_SENT", "AUCTION_HOUSE_THROTTLED_MESSAGE_QUEUED",
    "AUCTION_HOUSE_THROTTLED_MESSAGE_RESPONSE_RECEIVED", "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED",
    "AUCTION_HOUSE_THROTTLED_SYSTEM_READY", "ITEM_SEARCH_RESULTS_UPDATED", "COMMODITY_SEARCH_RESULTS_UPDATED",
    "COMMODITY_PRICE_UPDATED", "COMMODITY_PRICE_UNAVAILABLE", "COMMODITY_PURCHASE_SUCCEEDED",
    "COMMODITY_PURCHASE_FAILED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "AUCTION_HOUSE_SHOW_ERROR", "AUCTION_HOUSE_CLOSED" }
local buyFrame = CreateFrame("Frame")
local buy                       -- the run: item, what it may spend, the refreshes to go, the module's functions to put back
local buyButtons = {}

local function BuyLog(text)
    TP.Log(("buytest %.3f %s"):format(GetTimePreciseSec() - buy.started, text))
end

local function HouseReady()
    return C_AuctionHouse.IsThrottledMessageSystemReady()
end

local function Refresh(why)
    buy.askedAt, buy.sends = GetTimePreciseSec(), buy.sends + 1
    BuyLog("refresh " .. why .. (HouseReady() and " ready" or " busy"))
    if buy.commodity then
        C_AuctionHouse.RefreshCommoditySearchResults(buy.itemID)
    else
        C_AuctionHouse.RefreshItemSearchResults(buy.key)
    end
end

local function EndBuy(text)
    if not buy then return end
    buyFrame:UnregisterAllEvents()
    buyFrame:SetScript("OnUpdate", nil)
    buy.auction.buying, buy.window.IsShown = buy.oldBuying, buy.oldShown
    for _, button in ipairs(buyButtons) do button:Hide() end
    BuyLog(("end: %d refreshes, %d answered, %d dropped, %d bought"):format(buy.sends, buy.answers, buy.drops, buy.bought))
    buy = nil
    Done("buy", text .. ", /reload saves the log")
end

local function BuyCaption()
    buyButtons[2]:SetText(buy.commodity and "TP: Preis fragen" or ("TP: Sofort bieten (" .. (buy.max - buy.bought) .. ")"))
    buyButtons[3]:SetText(buy.commodity and ("TP: 1 Stück kaufen (" .. (buy.max - buy.bought) .. ")") or "TP: Suchen + bieten")
end

-- One auction of the list taken at the start, straight from the click
local function BidNext(why)
    local row = buy.bought < buy.max and table.remove(buy.rows, 1)
    if not row then return TP.Print("Nichts mehr zum günstigsten Preis.") end
    buy.bought = buy.bought + 1
    BuyLog(("bid %s %s %d %s"):format(why, Str(row.auctionID), row.price, HouseReady() and "ready" or "busy"))
    local ok, err = pcall(C_AuctionHouse.PlaceBid, row.auctionID, row.price)
    if not ok then BuyLog("bid error " .. Str(err)) end
    BuyCaption()
end

-- How long a price asked holds, also over a refresh of the listings
local function WatchQuote()
    local run = buy
    local function Look()
        if buy ~= run or not run.quote then return end
        local left = C_AuctionHouse.GetQuoteDurationRemaining()
        BuyLog("quote left " .. Str(left))
        if left <= 0 then run.quote = nil return end
        C_Timer.After(5, Look)
    end
    Look()
    C_Timer.After(1, function() if buy == run and run.quote then Refresh("over a quote") end end)
end

local function Confirm()
    if not buy.quote then return TP.Print("Erst „Preis fragen“.") end
    if buy.quote > buy.price or buy.bought >= buy.max then
        return Done("buy", "not bought: " .. buy.quote .. " asked, " .. buy.price .. " allowed, " .. buy.bought .. " bought")
    end
    buy.quote, buy.bought = nil, buy.bought + 1
    BuyLog("confirm " .. (HouseReady() and "ready" or "busy"))
    C_AuctionHouse.ConfirmCommoditiesPurchase(buy.itemID, 1)
    BuyCaption()
end

local BUY_STEPS = {
    { "TP: 10x aktualisieren", function() buy.toGo, buy.till = 10, nil end },
    { "", function()
        if not buy.commodity then return BidNext("alone") end
        BuyLog("price asked " .. (HouseReady() and "ready" or "busy"))
        C_AuctionHouse.StartCommoditiesPurchase(buy.itemID, 1)
    end },
    { "", function()
        if buy.commodity then return Confirm() end
        Refresh("before a bid")
        BidNext("after a refresh")
    end },
    { "TP: 60 s Dauertakt", function() buy.toGo, buy.till = math.huge, GetTimePreciseSec() + STRESS_SECONDS end },
    { "TP: Fertig", function() EndBuy("done") end },
}

buyFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "AUCTION_HOUSE_CLOSED" then return EndBuy("auction house closed") end
    local text = event:gsub("AUCTION_HOUSE_", "") .. " " .. Str((...))
    if event:find("SEARCH_RESULTS_UPDATED", 1, true) then
        local count = buy.commodity and C_AuctionHouse.GetNumCommoditySearchResults(buy.itemID)
            or C_AuctionHouse.GetNumItemSearchResults(buy.key)
        text = text .. " results " .. Str(count)
        if buy.askedAt then
            text = text .. (" after %.3f"):format(GetTimePreciseSec() - buy.askedAt)
            buy.askedAt, buy.answers = nil, buy.answers + 1
        end
    elseif event == "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" then
        buy.drops = buy.drops + 1
    elseif event == "COMMODITY_PRICE_UPDATED" then
        buy.quote = select(2, ...)
        text = text .. " total " .. Str(buy.quote)
    end
    BuyLog(text)
    if event == "COMMODITY_PRICE_UPDATED" then WatchQuote() end
end)

local function BuyTick()
    local now = GetTimePreciseSec()
    if buy.till and now > buy.till then
        buy.toGo, buy.till = 0, nil
        Done("buy", "60 s over, " .. buy.sends .. " refreshes, " .. buy.drops .. " dropped")
    end
    if buy.toGo <= 0 or not HouseReady() then return end
    if buy.askedAt and now - buy.askedAt < ANSWER_WAIT then return end
    buy.toGo = buy.toGo - 1
    Refresh("timed")
    if buy.toGo == 0 then TP.Print("Aktualisieren fertig.") end
end

function P.buy()
    if buy then return EndBuy("stopped") end
    local IF = ImprovedForever
    local detail = IF and IF.AuctionDetail and IF.AuctionDetail.Get()
    if not (detail and detail.listings[1]) or InCombatLockdown() then
        return Done("buy", "open an item with listings in the Buy tab first")
    end
    buy = { started = GetTimePreciseSec(), itemID = detail.itemID, key = detail.result.itemKey, commodity = detail.commodity,
        price = detail.listings[1].unit, rows = {}, bought = 0, sends = 0, answers = 0, drops = 0, toGo = 0,
        auction = IF.Auction, window = IF.AuctionBuy, oldBuying = IF.Auction.buying, oldShown = IF.AuctionBuy.IsShown }
    for _, l in ipairs(detail.listings) do
        local price = l.total or l.unit * l.count
        if not buy.commodity and l.unit == buy.price and (l.own or 0) == 0 and #buy.rows < BUY_MAX then
            buy.rows[#buy.rows + 1] = { auctionID = l.auctionID, price = price }
        end
    end
    buy.max = buy.commodity and BUY_MAX or #buy.rows
    -- That window's refreshes wait while a buy is under way, and it hears the answers only while shown
    buy.auction.buying = function() return true end
    buy.window.IsShown = function() return false end
    for _, event in ipairs(BUY_EVENTS) do pcall(buyFrame.RegisterEvent, buyFrame, event) end
    buyFrame:SetScript("OnUpdate", BuyTick)
    for i, step in ipairs(BUY_STEPS) do
        local button = ClickButton("ForeverTestPadProbeBuy" .. i, step[1], -100 - i * 32)
        button:SetScript("OnClick", step[2])
        buyButtons[i] = button
    end
    BuyCaption()
    BuyLog(("item %d %s, %d at %d each, %.0f fps"):format(buy.itemID, buy.commodity and "commodity" or "gear", buy.max,
        buy.price, GetFramerate()))
    TP.Print(("Tempo-Test: kauft höchstens %d Stück zu je %s."):format(buy.max, GetCoinTextureString and GetCoinTextureString(buy.price)
        or (buy.price .. " Kupfer")))
end

---------------------------------------------------------------------------
-- Many items looked up in one message (SearchForItemKeys), with the items
-- of the list on screen: how many it takes, how fast it answers, whether
-- it runs into the limit of 100 searches a minute. Before that, whether a
-- commodity names its price without its own search. Buys nothing.
---------------------------------------------------------------------------
local KEY_STEPS, KEY_SECONDS, KEY_WAIT = { 1, 10, 50, 100 }, 75, 5
local KEY_EVENTS = { "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED",
    "AUCTION_HOUSE_BROWSE_FAILURE", "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED", "AUCTION_HOUSE_SHOW_ERROR",
    "COMMODITY_PRICE_UPDATED", "COMMODITY_PRICE_UNAVAILABLE", "AUCTION_HOUSE_CLOSED" }
local keyFrame = CreateFrame("Frame")
local keyRun            -- the run: the keys, the steps to go, what is asked and since when

local function KeyLog(text)
    TP.Log(("keytest %.3f %s"):format(GetTimePreciseSec() - keyRun.started, text))
end

local function EndKeys(text)
    if not keyRun then return end
    keyFrame:UnregisterAllEvents()
    keyFrame:SetScript("OnUpdate", nil)
    keyRun.auction.buying = keyRun.oldBuying
    KeyLog(("end: %d sent, %d answered, %d dropped"):format(keyRun.sends, keyRun.answers, keyRun.drops))
    keyRun = nil
    Done("keys", text .. ", /reload saves the log")
end

local function AskKeys(count)
    local keys = {}
    for i = 1, math.min(count, #keyRun.keys) do keys[i] = keyRun.keys[i] end
    keyRun.askedAt, keyRun.sends = GetTimePreciseSec(), keyRun.sends + 1
    KeyLog("ask " .. #keys)
    C_AuctionHouse.SearchForItemKeys(keys, { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } })
end

keyFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "AUCTION_HOUSE_CLOSED" then return EndKeys("auction house closed") end
    local text = event:gsub("AUCTION_HOUSE_", "") .. " " .. Str((...))
    if event:find("COMMODITY", 1, true) then
        text = text .. " total " .. Str((select(2, ...)))
        keyRun.quoteAt = nil
        C_AuctionHouse.CancelCommoditiesPurchase()
    elseif event:find("BROWSE", 1, true) then
        local rows = C_AuctionHouse.GetBrowseResults()
        local first = rows[1]
        text = text .. (" rows %d full %s first %s x %s"):format(#rows, Str(C_AuctionHouse.HasFullBrowseResults()),
            Str(first and first.minPrice), Str(first and first.totalQuantity))
        if keyRun.askedAt then
            text = text .. (" after %.3f"):format(GetTimePreciseSec() - keyRun.askedAt)
            keyRun.askedAt, keyRun.answers = nil, keyRun.answers + 1
        end
    elseif event == "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" then
        keyRun.drops = keyRun.drops + 1
    end
    KeyLog(text)
end)

local function KeyTick()
    local now = GetTimePreciseSec()
    if keyRun.quoteAt then
        if now - keyRun.quoteAt < KEY_WAIT then return end
        KeyLog("no price without a search")
        keyRun.quoteAt = nil
        C_AuctionHouse.CancelCommoditiesPurchase()
    end
    if keyRun.askedAt and now - keyRun.askedAt < KEY_WAIT then return end
    if not HouseReady() then return end
    local count = table.remove(keyRun.steps, 1)
    if count then return AskKeys(count) end
    keyRun.till = keyRun.till or now + KEY_SECONDS
    if now > keyRun.till then return EndKeys("done") end
    AskKeys(20)
end

function P.keys()
    if keyRun then return EndKeys("stopped") end
    local IF = ImprovedForever
    local rows = C_AuctionHouse.GetBrowseResults()
    if not (IF and IF.Auction and rows and #rows >= 20) or InCombatLockdown() then
        return Done("keys", "show a category with at least 20 items in the Buy tab first")
    end
    keyRun = { started = GetTimePreciseSec(), keys = {}, steps = {}, sends = 0, answers = 0, drops = 0,
        auction = IF.Auction, oldBuying = IF.Auction.buying }
    for i = 1, math.min(#rows, 100) do keyRun.keys[i] = rows[i].itemKey end
    for _, count in ipairs(KEY_STEPS) do
        for _ = 1, 3 do keyRun.steps[#keyRun.steps + 1] = count end
    end
    -- That window's background waits while a buy is under way
    IF.Auction.buying = function() return true end
    for _, event in ipairs(KEY_EVENTS) do pcall(keyFrame.RegisterEvent, keyFrame, event) end
    keyFrame:SetScript("OnUpdate", KeyTick)
    KeyLog("keys " .. #keyRun.keys)
    -- Asked in the command itself: a price needs the player's own key press
    for _, row in ipairs(rows) do
        local info = C_AuctionHouse.GetItemKeyInfo(row.itemKey)
        if info and info.isCommodity then
            keyRun.quoteAt = GetTimePreciseSec()
            KeyLog("price asked without a search " .. row.itemKey.itemID)
            C_AuctionHouse.StartCommoditiesPurchase(row.itemKey.itemID, 1)
            break
        end
    end
    TP.Print("Läuft rund 90 Sekunden, kauft nichts. Auktionshaus offen lassen, nichts anklicken.")
end

---------------------------------------------------------------------------
-- Versions of gear in the scan image: for 20 gear items with several
-- listings, every listing's price, link and item level, and the rows of the
-- Buy tab's list with their itemKey. Shows what tells versions apart there.
---------------------------------------------------------------------------
local VERSION_ITEMS, VERSION_LISTINGS, VERSION_ROWS = 20, 8, 40

function P.versions()
    local AH = C_AuctionHouse
    local total = AH.GetNumReplicateItems() or 0
    if total == 0 then return Done("versions", "open the auction house and wait for the scan first") end
    local byItem, picked = {}, {}
    for i = 0, total - 1 do
        local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = AH.GetReplicateItemInfo(i)
        local classID = itemID and select(6, GetItemInfoInstant(itemID))
        -- (2 weapon, 4 armor)
        if (classID == 2 or classID == 4) and buyout and buyout > 0 and count and count > 0 then
            local list = byItem[itemID]
            if not list then
                list = {}
                byItem[itemID] = list
            end
            list[#list + 1] = { i, buyout / count }
        end
    end
    for itemID, list in pairs(byItem) do
        if #list >= 2 and #picked < VERSION_ITEMS then picked[#picked + 1] = itemID end
    end
    for _, itemID in ipairs(picked) do
        local list = byItem[itemID]
        table.sort(list, function(a, b) return a[2] < b[2] end)
        for n = 1, math.min(#list, VERSION_LISTINGS) do
            local link = AH.GetReplicateItemLink(list[n][1])
            local level = link and GetDetailedItemLevelInfo(link)
            TP.Log(("versions item %d of %d listings: %d each, level %s, %s"):format(itemID, #list,
                math.floor(list[n][2]), Str(level), Str(link and link:gsub("|", "||"))))
        end
    end
    local rows = AH.GetBrowseResults() or {}
    for i = 1, math.min(#rows, VERSION_ROWS) do
        local key = rows[i].itemKey
        TP.Log(("versions row item %d level %s suffix %s pet %s: from %s, %s listed"):format(key.itemID,
            Str(key.itemLevel), Str(key.itemSuffix), Str(key.battlePetSpeciesID), Str(rows[i].minPrice),
            Str(rows[i].totalQuantity)))
    end
    Done("versions", #picked .. " gear items, " .. math.min(#rows, VERSION_ROWS) .. " list rows, /reload saves the log")
end

---------------------------------------------------------------------------
-- The damage meter's other views (S-316): after each fight, every source and
-- spell of every meter type (taken, healing, absorbs, ...) of the newest
-- session, with the spell details. Shows who hit, who healed whom, and what
-- stays secret after the fight. /tp probe meter toggles it; /tp probe meter now
-- logs the newest session at once.
---------------------------------------------------------------------------
local METER_SOURCES, METER_SPELLS, METER_DETAILS = 12, 15, 8
local meterFrame, meterOn = CreateFrame("Frame"), false

local function MeterTypes()
    local list = {}
    for name, value in pairs(Enum.DamageMeterType or {}) do list[#list + 1] = { name, value } end
    table.sort(list, function(a, b) return a[2] < b[2] end)
    return list
end

local function MeterSpells(id, type, source)
    local ok, info = pcall(C_DamageMeter.GetCombatSessionSourceFromID, id, type, source.sourceGUID, source.sourceCreatureID)
    if not ok or not info then return TP.Log("    spells: " .. (ok and "none" or "error " .. Str(info))) end
    TP.Log(("    spells %d total=%s max=%s"):format(#info.combatSpells, Str(info.totalAmount), Str(info.maxAmount)))
    for i = 1, math.min(#info.combatSpells, METER_SPELLS) do
        local s = info.combatSpells[i]
        local name = s.spellID and C_Spell and C_Spell.GetSpellName and select(2, pcall(C_Spell.GetSpellName, s.spellID))
        TP.Log(("    spell %s %s amount=%s aps=%s creature=%s overkill=%s"):format(Str(s.spellID), Str(name),
            Str(s.totalAmount), Str(s.amountPerSecond), Str(s.creatureName), Str(s.overkillAmount)))
        local d = s.combatSpellDetails
        -- (one structure per spell in the docs; a list in practice would show here as a table without unitName)
        local list = d and d.unitName == nil and #d > 0 and d or { d }
        for n = 1, math.min(#list, METER_DETAILS) do
            local u = list[n]
            if u then
                TP.Log(("      detail unit=%s class=%s classification=%s pet=%s mob=%s amount=%s"):format(Str(u.unitName),
                    Str(u.unitClassFilename), Str(u.classification), Str(u.isPet), Str(u.isMob), Str(u.amount)))
            end
        end
    end
end

local function MeterLog(why)
    local sessions = C_DamageMeter.GetAvailableCombatSessions() or {}
    local last = sessions[#sessions]
    if not last then return Done("meter", why .. ": no session") end
    local id = last.sessionID
    TP.Log(("meter %s: %d sessions, newest id=%s name=%s duration=%s"):format(why, #sessions, Str(id), Str(last.name),
        Str(last.durationSeconds)))
    for _, t in ipairs(MeterTypes()) do
        local ok, session = pcall(C_DamageMeter.GetCombatSessionFromID, id, t[2])
        if not ok or not session then
            TP.Log("  type " .. t[1] .. ": " .. (ok and "none" or "error " .. Str(session)))
        else
            TP.Log(("  type %s=%d sources=%d total=%s duration=%s"):format(t[1], t[2], #session.combatSources,
                Str(session.totalAmount), Str(session.durationSeconds)))
            for i = 1, math.min(#session.combatSources, METER_SOURCES) do
                local c = session.combatSources[i]
                TP.Log(("   source %s creature=%s guid=%s me=%s class=%s classification=%s display=%s amount=%s aps=%s"):format(
                    Str(c.name), Str(c.sourceCreatureID), c.sourceGUID and Str(c.sourceGUID) or "nil", Str(c.isLocalPlayer),
                    Str(c.classFilename), Str(c.classification), Str(c.sourceDisplayType), Str(c.totalAmount),
                    Str(c.amountPerSecond)))
                MeterSpells(id, t[2], c)
            end
        end
    end
    Done("meter", why .. " logged, " .. #ForeverTestPadDB.probe .. " lines")
end

meterFrame:SetScript("OnEvent", function()
    -- (the meter settles a moment after the fight)
    C_Timer.After(2, function() MeterLog("after fight") end)
end)

function P.meter(arg)
    if not C_DamageMeter then return Done("meter", "no C_DamageMeter in this client") end
    if arg == "now" then return MeterLog("now") end
    meterOn = not meterOn
    if meterOn then meterFrame:RegisterEvent("PLAYER_REGEN_ENABLED") else meterFrame:UnregisterEvent("PLAYER_REGEN_ENABLED") end
    Done("meter", meterOn and "on: logs after every fight; /tp probe meter again stops, /reload saves" or "off")
end

---------------------------------------------------------------------------
-- The flight map (test from S-314): on opening it at a flight master, which
-- window shows, the taxi map, every node in both lists, and Elwynn's
-- rectangle on its continent with Marshal Dughan's spot worked out.
-- /tp probe taxi toggles it.
---------------------------------------------------------------------------
local taxiFrame, taxiOn = CreateFrame("Frame"), false
-- Marshal Dughan in Goldshire: Elwynn (uiMap 1429) at 42.1, 65.9; expected on 1415 0.4524, 0.7215
local DUGHAN_MAP, DUGHAN_X, DUGHAN_Y, CONTINENT = 1429, 0.421, 0.659, 1415

local function Shown(frame)
    return frame and Str(frame:IsShown()) or "nil"
end

local function TaxiLog(system)
    local mapID = GetTaxiMapID and GetTaxiMapID()
    TP.Log(("taxi opened system=%s TaxiFrame=%s FlightMapFrame=%s taxiMap=%s nodes=%s"):format(Str(system),
        Shown(TaxiFrame), Shown(FlightMapFrame), Str(mapID), Str(NumTaxiNodes())))
    local inset = TaxiFrame and TaxiFrame.InsetBg
    if inset then TP.Log(("taxi InsetBg %s x %s"):format(Str(inset:GetWidth()), Str(inset:GetHeight()))) end
    for i = 1, NumTaxiNodes() do
        local x, y = TaxiNodePosition(i)
        TP.Log(("taxi slot %d %s at %s, %s"):format(i, Str(TaxiNodeName(i)), Str(x), Str(y)))
    end
    local ok, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, mapID or 0)
    for _, n in ipairs(ok and nodes or {}) do
        TP.Log(("taxi node %s slot=%s %s at %s, %s state=%s"):format(Str(n.nodeID), Str(n.slotIndex), Str(n.name),
            Str(n.position and n.position.x), Str(n.position and n.position.y), Str(n.state)))
    end
    if not ok then TP.Log("taxi GetAllTaxiNodes error " .. Str(nodes)) end
    local rok, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, DUGHAN_MAP, CONTINENT)
    TP.Log(("taxi rect 1429 on 1415: %s %s %s %s (expected 0.411 0.510 0.657 0.755)"):format(Str(minX), Str(maxX),
        Str(minY), Str(maxY)))
    if not rok then TP.Log("taxi rect error " .. Str(minX)) end
    local wok, continent, world = pcall(C_Map.GetWorldPosFromMapPos, DUGHAN_MAP, CreateVector2D(DUGHAN_X, DUGHAN_Y))
    if wok and world then
        local target = mapID and mapID > 0 and mapID or CONTINENT
        local _, pos = C_Map.GetMapPosFromWorldPos(continent, world, target)
        TP.Log(("taxi Dughan continent=%s world=%s, %s on map %s at %s, %s (expected on 1415 0.4524 0.7215)"):format(
            Str(continent), Str(world.x), Str(world.y), Str(target), Str(pos and pos.x), Str(pos and pos.y)))
    else
        TP.Log("taxi Dughan world error " .. Str(continent))
    end
end

taxiFrame:SetScript("OnEvent", function(_, _, system)
    -- (FlightMapFrame loads on demand: look a moment later)
    C_Timer.After(0.5, function()
        TaxiLog(system)
        Done("taxi", "logged, " .. #ForeverTestPadDB.probe .. " lines; /reload saves")
    end)
end)

function P.taxi()
    taxiOn = not taxiOn
    if taxiOn then taxiFrame:RegisterEvent("TAXIMAP_OPENED") else taxiFrame:UnregisterEvent("TAXIMAP_OPENED") end
    Done("taxi", taxiOn and "on: talk to a flight master" or "off")
end

---------------------------------------------------------------------------
-- Spoken's quest voice: when Spoken_Quests reads a quest window. Logs every
-- stage its own debug records (VoiceOver.Debug:Record and :Note, hooked
-- once), the quest events with GetQuestID and which quest panel is visible,
-- and four times a second while an NPC window is open Spoken's head clip,
-- whether it plays and why it is held. /tp probe spoken toggles it.
---------------------------------------------------------------------------
local spokenFrame, spokenOn, spokenHooked = CreateFrame("Frame"), false, false
local SPOKEN_EVENTS = { "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED",
    "QUEST_ACCEPTED", "QUEST_TURNED_IN", "GOSSIP_SHOW", "GOSSIP_CLOSED" }
local PANELS = { "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel", "QuestFrameGreetingPanel" }
local lastSpokenState

local function Visible(name)
    local f = _G[name]
    return f and f:IsVisible() and name:gsub("QuestFrame", ""):gsub("Panel", "") or nil
end

local function QuestState()
    local shown = {}
    for _, name in ipairs(PANELS) do shown[#shown + 1] = Visible(name) end
    local ok, id = pcall(GetQuestID)
    return ("questID=%s quest=%s gossip=%s panels={%s} alpha=%s"):format(ok and Str(id) or "error", Shown(QuestFrame),
        Shown(GossipFrame), table.concat(shown, ","), QuestFrame and Str(QuestFrame:GetEffectiveAlpha()) or "nil")
end

local function SpokenState()
    local s = Spoken
    if type(s) ~= "table" or not s.GetCurrent then return "no Spoken API" end
    local head = s:GetCurrent()
    local present = type(head) == "table" and head.present or {}
    local held = head and select(2, pcall(s.GetHeldReason, s, head))
    return ("head=%s|%s playing=%s paused=%s queue=%s held=%s"):format(Str(present.header), Str(present.label),
        Str(head ~= nil and s:IsPlaying(head)), Str(s:IsPaused()), Str(s:GetQueueSize()), Str(held))
end

local function HookSpoken()
    local debug = type(VoiceOver) == "table" and VoiceOver.Debug
    if spokenHooked or type(debug) ~= "table" then return end
    spokenHooked = true
    hooksecurefunc(debug, "Record", function(_, stage, message)
        if spokenOn then TP.Log("spoken stage " .. Str(stage) .. ": " .. Str(message)) end
    end)
    hooksecurefunc(debug, "Note", function(_, topic, key)
        if spokenOn then TP.Log("spoken note " .. Str(topic) .. " " .. Str(key)) end
    end)
end

spokenFrame:SetScript("OnEvent", function(_, event)
    TP.Log("spoken event " .. event .. " " .. QuestState() .. " " .. SpokenState())
end)
spokenFrame:SetScript("OnUpdate", function(self, elapsed)
    self.t = (self.t or 0) + elapsed
    if self.t < 0.25 then return end
    self.t = 0
    if not ((QuestFrame and QuestFrame:IsShown()) or (GossipFrame and GossipFrame:IsShown()) or Spoken:IsPlaying()) then return end
    local now = QuestState() .. " " .. SpokenState()
    if now ~= lastSpokenState then
        lastSpokenState = now
        TP.Log("spoken state " .. now)
    end
end)
spokenFrame:Hide()

function P.spoken()
    if type(Spoken) ~= "table" then return Done("spoken", "Spoken is not loaded") end
    HookSpoken()
    spokenOn = not spokenOn
    for _, event in ipairs(SPOKEN_EVENTS) do
        if spokenOn then pcall(spokenFrame.RegisterEvent, spokenFrame, event) else spokenFrame:UnregisterEvent(event) end
    end
    spokenFrame:SetShown(spokenOn)
    lastSpokenState = nil
    Done("spoken", spokenOn and ("on" .. (spokenHooked and "" or ", Spoken_Quests' debug not found"))
        .. ": accept a quest with a voice; /tp probe spoken again stops, /reload saves" or "off")
end

---------------------------------------------------------------------------
-- A fish biting: can an addon read the splash? During every channel, logs
-- the soft interact target (the bobber) with its cursor on every change and
-- all events of the game. Each cast is confirmed in the chat.
-- /tp probe fish toggles it.
---------------------------------------------------------------------------
local fishFrame, fishOn, fishing, lastSoft = CreateFrame("Frame"), false, false, nil
local casts, perCast, others = 0, {}, 0
local fishCursor = fishFrame:CreateTexture()
-- Always logged, all other events a few times per cast and up to a total (the log holds 3000 lines).
local FISH_EVENTS = { PLAYER_SOFT_INTERACT_CHANGED = true, UI_ERROR_MESSAGE = true, UI_INFO_MESSAGE = true,
    LOOT_READY = true, LOOT_OPENED = true }
local PER_CAST, OTHERS_MAX = 3, 1000

local function Plain(value)
    if issecretvalue and issecretvalue(value) then return "<secret>" end
    return Str(value)
end

local function SoftState()
    local u = "softinteract"
    local ok, drawn = pcall(SetUnitCursorTexture, fishCursor, u, nil, nil, false)
    return ("exists=%s guid=%s name=%s cursor=%s %s %s"):format(Plain(UnitExists(u)), Plain(UnitGUID(u)),
        Plain(UnitName(u)), Plain(ok and drawn), Plain(fishCursor:GetTexture()), Plain(fishCursor:GetAtlas()))
end

fishFrame:Hide()
fishFrame:SetScript("OnUpdate", function()
    if not fishing then return end
    local now = SoftState()
    if now == lastSoft then return end
    lastSoft = now
    TP.Log(("fish %.2f soft %s"):format(GetTime() % 1000, now))
end)
fishFrame:SetScript("OnEvent", function(_, event, ...)
    local unit, _, id = ...
    local own = not (issecretvalue and issecretvalue(unit)) and unit == "player"
    if event == "UNIT_SPELLCAST_CHANNEL_START" and own then
        casts, perCast, fishing, lastSoft = casts + 1, {}, true, nil
        TP.Log(("fish %.2f cast %d id=%s name=%s SoftTargetInteract=%s"):format(GetTime() % 1000, casts, Plain(id),
            Plain((UnitChannelInfo("player"))), Plain(GetCVar("SoftTargetInteract"))))
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" and own then
        if not fishing then return end
        -- (the loot comes just after the stop)
        local cast = casts
        TP.Log(("fish %.2f stop %d"):format(GetTime() % 1000, cast))
        C_Timer.After(1, function() if casts == cast then fishing = false end end)
        TP.Print("Sonde fish: Wurf " .. cast .. " aufgezeichnet")
    elseif fishing then
        if not FISH_EVENTS[event] then
            perCast[event] = (perCast[event] or 0) + 1
            if perCast[event] > PER_CAST or others >= OTHERS_MAX then return end
            others = others + 1
        end
        local args = {}
        for i = 1, select("#", ...) do args[i] = Plain((select(i, ...))) end
        TP.Log(("fish %.2f %s %s"):format(GetTime() % 1000, event, table.concat(args, " ")))
    end
end)

function P.fish()
    fishOn, fishing = not fishOn, false
    if fishOn then
        casts, others = 0, 0
        for _, e in ipairs({ "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP" }) do
            fishFrame:RegisterEvent(e)
        end
        for e in pairs(FISH_EVENTS) do fishFrame:RegisterEvent(e) end
        pcall(fishFrame.RegisterAllEvents, fishFrame)
    else
        fishFrame:UnregisterAllEvents()
    end
    fishFrame:SetShown(fishOn)
    Done("fish", fishOn and "on: fish, each cast is confirmed here" or
        ("off, %d casts recorded; /reload saves"):format(casts))
end
