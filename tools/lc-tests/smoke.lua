-- Smoke harness: loads the whole logic folder against a universal stub of the WoW API and drives the
-- slash-command paths. It cannot prove the UI looks right, but it catches nil globals and call errors.
unpack = unpack or table.unpack
local failures = 0
local Dummy = {}
Dummy.__index = function(t, k) return Dummy.obj end
Dummy.__call = function() return Dummy.obj end
Dummy.__add = function() return 0 end; Dummy.__sub = Dummy.__add; Dummy.__mul = Dummy.__add; Dummy.__div = Dummy.__add
Dummy.__concat = function(a, b) return "x" end
Dummy.obj = setmetatable({}, Dummy)
Dummy.fn = function() return Dummy.obj end
local D = Dummy.obj
D.GetWidth = function() return 800 end
D.GetHeight = function() return 480 end
D.GetFrameLevel = function() return 1 end
local function stub(...) return D end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
tinsert, tremove = table.insert, table.remove
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
date = os.date
_G.UIParent = D; _G.GameTooltip = D; _G.UISpecialFrames = {}
local eventFrames = {}
CreateFrame = function(kind, ...)
    if kind ~= "Frame" or select("#", ...) > 0 then return D end
    local frame = setmetatable({ events = {} }, { __index = D })
    function frame:SetScript(name, fn) self[name] = fn end
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:UnregisterEvent(event) self.events[event] = nil end
    function frame:UnregisterAllEvents() wipe(self.events) end
    eventFrames[#eventFrames + 1] = frame
    return frame
end
local function fire(event, ...)
    for i = 1, #eventFrames do
        local frame = eventFrames[i]
        if frame.events[event] then frame:OnEvent(event, ...) end
    end
end
C_Timer = { After = function(_, f) end, NewTimer = function() return { Cancel = function() end } end, NewTicker = function() return { Cancel = function() end } end }
GetServerTime = function() return os.time() end
GetTime = function() return os.clock() end
UnitName = function() return "Tester" end
UnitClass = function() return "Mage", "MAGE", 8 end
GetNumClasses = function() return 13 end
C_CreatureInfo = { GetClassInfo = function(id)
    if id == 8 then return { classID = id, classFile = "MAGE", className = "Mage" } end
end }
IsMouseButtonDown = function() return false end
GetNormalizedRealmName = function() return "Realm" end
GetRealmName = function() return "Realm" end
UnitGUID = function() return "Player-1-ABCDEF" end
IsInRaid = function() return false end
IsInGroup = function() return false end
IsInGuild = function() return false end
GetNumGroupMembers = function() return 0 end
UnitIsGroupLeader = function() return false end
UnitIsGroupAssistant = function() return false end
UnitExists = function() return false end
UnitIsConnected = function() return true end
UnitIsInMyGuild = function() return false end
InCombatLockdown = function() return false end
C_InstanceEncounter = { IsEncounterInProgress = function() return false end }
geterrorhandler = function()
    return function(e)
        failures = failures + 1
        print("ERROR HANDLER:", debug.traceback(tostring(e), 2))
    end
end
issecretvalue = function() return false end
C_ChatInfo = { InChatMessagingLockdown = function() return false end }
C_Item = {
    GetItemInfoInstant = function(item)
        local id = tonumber(item) or tonumber(item:match("item:(%d+)"))
        if id then return id, "Armor", "Miscellaneous", "INVTYPE_TRINKET", 0, 4, 0 end
    end,
    GetItemNameByID = function() return "Item" end,
    GetItemInfo = function(item)
        local source = type(item) == "number" and "item:" .. item or item:match("|H(item:[^|]+)|h") or item
        return "Item", "|cff0070dd|H" .. source .. "|h[Item]|h|r", 3
    end,
    GetDetailedItemLevelInfo = function() return 250 end,
    IsItemDataCachedByID = function() return true end,
    DoesItemContainSpec = function() return true end,
}
C_TooltipInfo = { GetHyperlink = function() return { lines = { { leftText = "Item" } } } end }
GetInventoryItemLink = function() return nil end
Enum = { SendAddonMessageResult = { Success = 0 }, CompressionMethod = { Deflate = 1 }, CompressionLevel = { OptimizeForSize = 1 }, Base64Variant = { StandardUrlSafe = 1 } }
Enum.ItemClass = { Weapon = 2, Armor = 4 }
Enum.ItemArmorSubclass = { Cosmetic = 5 }
C_EncodingUtil = { SerializeCBOR = function(t) return t end, CompressString = function(s) return s end, EncodeBase64 = function(s) return s end,
    DecodeBase64 = function(s) return s end, DecompressString = function(s) return s end, DeserializeCBOR = function(s) return s end }
local notices = {}
local sync
local aceComm = {}
function aceComm:Embed(target)
    target.RegisterComm, target.UnregisterComm = stub, stub
    function target:SendCommMessage(prefix, text, channel, recipient, priority, callback)
        if prefix == "NSLC_USE" then
            assert(channel == "RAID" and not recipient and (text == "1" or text == "0"), "invalid participation signal")
            notices[#notices + 1] = text
        elseif prefix == "NSLC" and text.t == "SYNC" then
            sync = text
        end
        callback(nil, #text, #text, Enum.SendAddonMessageResult.Success)
    end
end
LibStub = function(name) if name == "AceComm-3.0" then return aceComm end end

local loaded = {}
local color = { 1, 1, 1, 1 }
local style = {
    Accent = function() return unpack(color) end, PaintAccent = function() end,
    text_color = color, text_muted = color, text_soft = color, text_danger = color, danger = color, warning = color,
    surface_panel = color, surface_inset = color, row_stripe_dark = color, row_stripe_light = color,
    hover_color = color, hover_in = 0.1, hover_out = 0.1,
    TierColor = function(token) return type(token) == "table" and token or color end,
}
local NSI = { Loc = function(_, k) return k end, FireCallback = function() end, SetUIFont = stub,
    LoadKit = function() loaded.NorthernSkyRaidTools_Kit = true return true end,
    Print = function() end, IsMidnightSeason3 = function() return false end,
    UI = { Components = setmetatable({ STYLE = style }, { __index = function() return stub end }),
        Window = D, Style = style, Pixel = D, Tooltip = D },
    Modules = {} }
_G.NorthernSkyRaidTools = NSI
NSRT = { Settings = {} }
NSAPI = nil
local function loadfolder(dir)
    local private = {}
    for line in io.lines(dir .. "/" .. dir .. ".toc") do
        line = line:gsub("\r", "")
        if line ~= "" and not line:match("^#") then
            local path = dir .. "/" .. line:gsub("\\", "/")
            local fn, err = loadfile(path)
            if not fn then error(err) end
            local ok, e = xpcall(fn, debug.traceback, dir, private)
            if not ok then
                failures = failures + 1
                print("LOAD ERROR in " .. path .. "\n" .. tostring(e))
            end
        end
    end
    loaded[dir] = true
end
C_AddOns = {
    IsAddOnLoaded = function(n) return loaded[n] or false end,
    LoadAddOn = function(n)
        if not loaded[n] then loadfolder(n) end
        return true
    end,
    GetAddOnEnableState = function() return 2 end, EnableAddOn = stub, DisableAddOn = stub, SaveAddOns = stub,
}
loadfolder("NorthernSkyRaidTools_LootCouncil")
local LC = assert(NSI.LootCouncil, "LC not published")

local function try(name, f)
    local before = failures
    local ok, e = xpcall(f, debug.traceback)
    if not ok then
        failures = failures + 1
        print("FAIL  " .. name .. "\n" .. tostring(e))
    elseif failures == before then
        print("ok    " .. name)
    else
        print("FAIL  " .. name .. " (see errors above)")
    end
end
try("ADDON_LOADED initializes DB and starts state", function()
    fire("ADDON_LOADED", "NorthernSkyRaidTools_LootCouncil")
    assert(LC.DB.sv and LC.started and LC.Events.HasGroup("base"), "module failed to start")
end)
try("Sim.Run #1", function()
    assert(not LC.UI.Loaded, "council UI loaded before simulation")
    LC.Sim.Run()
    assert(LC.UI.Loaded and LC.Sim.loopback, "simulation failed to load")
    assert(not LC.Session.IsOpen() and LC.Queue.Count() > 0, "expected setup before session")
end)
try("Setup open", LC.Frames.SetupFrame.Open)
try("Loot.StartSession", function()
    local queued = LC.Queue.Count()
    assert(LC.Loot.StartSession(), "start failed")
    assert(LC.Session.IsOpen() and #LC.Session.state.order == queued and LC.Queue.Count() == 0, "queued drops missing")
end)
try("LootFrame.Refresh", LC.Frames.LootFrame.Refresh)
try("VotingFrame.Open", LC.UI.VotingFrame.Open)
for attempt = 1, 2 do
    try("Sim.Run while running #" .. attempt, function()
        local session = LC.Session.Get()
        LC.Sim.Run()
        assert(LC.Session.IsOpen() and LC.Session.Get() == session and LC.Queue.Count() == 0, "test session replaced")
    end)
end
try("Sim.Stop", function()
    LC.Sim.Stop()
    assert(not LC.Sim.loopback and not LC.Session.IsOpen() and not LC.Queue.HasOverride(), "test still active")
end)
try("Preview.Run", function()
    LC.Preview_.Run("")
    assert(LC.UI.Loaded and LC.Preview and LC.Session.IsOpen(), "preview failed to open")
end)
for _, sub in ipairs({ "setup", "loot", "trades", "history", "responses", "lead", "council" }) do try("Preview " .. sub, function() LC.Preview_.Run(sub) end) end
try("Preview stop", function()
    LC.Preview_.Run("stop")
    assert(not LC.Preview and not LC.Session.IsOpen() and not LC.Queue.HasOverride(), "preview still active")
end)
try("status", LC.Sim.Status)
try("Trade.Report", LC.Trade.Report)
try("stopany idle", LC.Sim.StopAny)
try("Sim.Run again", LC.Sim.Run)
try("close test during setup", function()
    assert(LC.Sim.loopback and not LC.Session.IsOpen(), "expected setup")
    LC.Session.RequestClose()
    assert(not LC.Sim.loopback and not LC.Queue.HasOverride(), "setup still active")
end)
try("status after close", LC.Sim.Status)
try("stopany", LC.Sim.StopAny)
try("response colour and editor", function() LC.UI.ResponseEditor.Open() end)
try("trades window", function() LC.UI.TradesFrame.Open() end)
try("history window", function() LC.UI.HistoryFrame.Open() end)
try("redo an item", function()
    LC.Preview_.Run("council")
    local id = LC.Session.state.order[1]
    assert(LC.Session.Redo(id), "redo refused")
    assert(LC.Session.Round(LC.Session.state, id) == 1 and next(LC.Session.state.votes[id] or {}) == nil, "not reset")
    LC.UI.VotingFrame.Refresh(); LC.Frames.LootFrame.Refresh()
end)
try("pause and resume", function()
    LC.Shutdown()
    assert(LC.dead and not LC.Events.HasGroup("base"))
    LC.Restart()
    assert(not LC.dead and LC.Events.HasGroup("base"))
end)
try("leader participation signals after resume", function()
    local raid = { "Tester-Realm", "Raider-Realm" }
    local grouped = true
    IsInRaid = function() return grouped end
    IsInGroup = IsInRaid
    UnitIsGroupLeader = function(unit) return unit == "player" end
    GetNumGroupMembers = function() return #raid end
    GetInstanceInfo = function() return "Test", "raid", 16 end
    GetRaidRosterInfo = function(i)
        return raid[i], i == 1 and 2 or 0, 1, 80, "Mage", "MAGE", "Test", true
    end
    LC.Restrict.simChat = true
    assert(LC.State.SetForThisRaid(true) and LC.State.IsArmed())
    assert(#notices == 0 and LC.Comms.QueueLength() > 0, "lockdown did not hold messages")
    local fighting = true
    InCombatLockdown = function() return fighting end
    C_InstanceEncounter.IsEncounterInProgress = InCombatLockdown
    LC.Restrict.simChat = false
    fire("ADDON_RESTRICTION_STATE_CHANGED")
    assert(LC.Comms.QueueLength() > 0 and table.concat(notices) == "1", "only the invite should pass during an encounter")
    LC.Ruleset.Reapply()
    LC.State.Refresh()
    assert(#notices == 1, "unchanged roster prompted twice")
    raid[3] = "Newcomer-OtherRealm"
    LC.State.Refresh()
    LC.State.Refresh()
    assert(table.concat(notices) == "11", "new member should prompt once")
    fighting = false
    fire("ENCOUNTER_END")
    assert(LC.Comms.QueueLength() == 0 and #notices == 2, "ending combat repeated an invitation or lost session traffic")
    local oldState, oldLog = LC.Session.state, LC.Session.log
    LC.Session.state, LC.Session.log = {guid="current", order={}}, {{t="open", rev=1}}
    LC.Comms.Deliver({v=LC.PROTOCOL, t="HELLO", d={}}, raid[3])
    assert(sync and sync.to == raid[3] and sync.d.g == "current" and sync.d.ev[1].t == "open")
    LC.Session.state, LC.Session.log = oldState, oldLog
    assert(LC.State.SetForThisRaid(false) and not LC.State.IsArmed())
    LC.State.Refresh()
    assert(table.concat(notices) == "110", "expected one stop signal")
    LC.Restrict.simChat = true
    LC.State.SetForThisRaid(true)
    grouped = false
    LC.State.Refresh()
    grouped = true
    LC.DB.Settings().onLead = "never"
    LC.State.Refresh()
    LC.Restrict.simChat = false
    fire("ADDON_RESTRICTION_STATE_CHANGED")
    assert(table.concat(notices) == "110", "invitation survived leaving the previous raid")
    fighting = true
    LC.State.SetForThisRaid(true)
    LC.Shutdown()
    assert(table.concat(notices) == "11010", "leader pause did not withdraw the invitation")
end)

print(string.format("%d smoke failures", failures))
os.exit(failures == 0 and 0 or 1)
