-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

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
CreateFrame = function() return D end
local tickers = {}
C_Timer = { After = function(_, f) end, NewTimer = function() return { Cancel = function() end } end }
function C_Timer.NewTicker(delay, tick)
    local ticker = { delay = delay, tick = tick, Cancel = function(self) tickers[self] = nil end }
    tickers[ticker] = true
    return ticker
end
local function visibilityFrame()
    local f = setmetatable({ visible = false }, { __index = D })
    local hooks = {}
    function f:HookScript(event, fn)
        local prev = hooks[event]
        hooks[event] = function() if prev then prev() end; fn(self) end
    end
    function f:IsVisible() return self.visible end
    f.IsShown = f.IsVisible
    local function setVisible(visible, event)
        if f.visible == visible then return end
        f.visible = visible
        if hooks[event] then hooks[event]() end
    end
    function f:Show() setVisible(true, "OnShow") end
    function f:Hide() setVisible(false, "OnHide") end
    return f
end
_G.NSLCTradesFrame = visibilityFrame()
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
LibStub = function() return nil end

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
    GetSelectedLanguage = function() return NSRT.Settings.Language or "enUS" end,
    LoadKit = function() loaded.NorthernSkyRaidTools_Kit = true return true end,
    Print = function() end, EncounterIDsBySeason = { [3] = { 3541 } }, BossNames = { [3541] = "Test boss" },
    UI = { Components = setmetatable({ STYLE = style }, { __index = function() return stub end }),
        Window = { Create = function(opts) return opts.name == "NSLCTradesFrame" and NSLCTradesFrame or D end },
        Style = style, Pixel = D, Tooltip = D },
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
try("DB.Init", LC.DB.Init)
try("Season 3 history", function()
    LC.DB.History("current")[1] = { id = "previous" }
    assert(LC.History.SeasonKey() == "midnight-s3", "wrong active season")
    assert(#LC.History.Query() == 0, "previous awards leaked into current history")
    assert(LC.DB.History("current")[1].id == "previous", "previous history was lost")
end)
try("State.Start", LC.State.Start)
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
try("candidate changes and award refreshes", function()
    local s, me, winner, other = LC.Session.state, LC.Roster.MyKey(), "First-Realm", "Second-Realm"
    local id = s.order[1]
    assert(LC.Session.Emit({ t = "holder", id = id, holder = me }))
    LC.Session.AddResponse({ id = id, from = winner, response = "bis", seq = 1 }, winner)
    LC.Session.AddVote({ id = id, voter = me, candidate = winner, seq = 1 }, me)
    assert(LC.Awards.Award(id, winner))
    local q = assert(LC.Trade.queue[1])
    assert(q.player == winner and q.dropID == id)

    local record, refresh, voteUI = LC.History.Record, LC.Trade.Refresh, LC.UI.VotingFrame.Refresh
    local records, trades, redraws = 0, 0, 0
    LC.History.Record = function() records = records + 1; return record() end
    LC.Trade.Refresh = function() trades = trades + 1; return refresh() end
    LC.UI.VotingFrame.Refresh = function() redraws = redraws + 1; return voteUI() end
    LC.Session.AddSnapshot({ g = s.guid, from = winner, seq = 2, items = { [id] = { sim = 5 } } }, winner)
    LC.Session.AddResponse({ id = id, from = winner, response = "pass", seq = 3 }, winner)
    LC.Session.AddVote({ id = id, voter = me, candidate = other, seq = 2 }, me)
    LC.Session.ReceiveDetail({ g = s.guid, d = { id = id, r = { [other] = { response = "major", seq = 1 } } } }, me)
    assert(records == 0 and trades == 0 and redraws == 4, "candidate update work changed")
    assert(s.snapshots[id][winner].sim == 5 and s.responses[id][winner].response == "pass")
    local h = LC.History.Get(id)
    assert(h.response == "bis" and h.council[me] == winner and q.player == winner)
    LC.Fire("NSRT_LC_ITEM_READY", s.drops[id].itemID)
    LC.Session.AddResponse({ id = id, from = winner, response = "bis", seq = 4 }, winner)
    assert(records == 1 and trades == 1, "late item update missed")
    LC.Roster.Refresh()
    LC.Roster.All()[winner] = { key = winner, class = "MAGE", index = 2 }
    LC.Session.AddResponse({ id = id, from = winner, response = "minor", seq = 5 }, winner)
    assert(records == 2 and trades == 2 and LC.History.Get(id).class == "MAGE", "roster update missed")
    LC.Roster.All()[winner] = nil
    q.state = "placed"
    assert(LC.Awards.Reassign(id, other))
    h = LC.History.Get(id)
    assert(h.response == "major" and h.council[me] == other and q.player == winner)
    q.state = "waiting"
    LC.Session.AddResponse({ id = id, from = winner, response = "pass", seq = 6 }, winner)
    assert(q.player == other, "cancelled placement kept the previous winner")
    assert(LC.Session.Redo(id))
    assert(records == 5 and trades == 5 and LC.History.Get(id).void and #LC.Trade.queue == 0)
    LC.History.Record, LC.Trade.Refresh, LC.UI.VotingFrame.Refresh = record, refresh, voteUI
end)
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
try("options status ticker", function()
    _G.DetailsFramework = D
    assert(loadfile("NorthernSkyRaidTools_UI/UI/Options/LootCouncil.lua"))()
    local options, tab, enabled = NSI.UI.Options.LootCouncil, visibilityFrame(), false
    NSI.Modules.IsLoaded = function() return enabled end
    NSI.UI.Core = { NSUI = { MenuFrame = { CurrentName = "LootCouncil", AllFramesByName = { LootCouncil = tab } } } }
    local status, redraws = options.BuildOptions()[1].get, 0
    tab.RefreshOptions = function() status(); redraws = redraws + 1 end
    options.BuildDisabledOverlay(tab)
    tab:Show()
    status()
    assert(not next(tickers), "disabled tab polling")
    tab:Hide()
    enabled = true
    tab:Show()
    local ticker = assert(next(tickers))
    ticker.tick()
    ticker.tick()
    assert(redraws == 1 and ticker.delay == 0.5)
    tab:Hide()
    assert(not next(tickers), "hidden tab polling")
    tab:Show()
    assert(next(tickers))
    tab:Hide()
end)
try("trades window", function()
    LC.UI.TradesFrame.Open()
    local ticker = assert(next(tickers))
    LC.UI.TradesFrame.Open()
    assert(ticker.delay == 0.5 and tickers[ticker] and not next(tickers, ticker))
    ticker.tick()
    NSLCTradesFrame:Hide()
    assert(not next(tickers), "hidden trades polling")
    LC.UI.TradesFrame.Open()
    LC.Trade.Add(19019, 15, "Test-Realm")
    LC.Trade.Clear()
    assert(not NSLCTradesFrame:IsVisible() and not next(tickers), "empty queue kept polling")
end)
try("history window", function() LC.UI.HistoryFrame.Open() end)
try("redo an item", function()
    LC.Preview_.Run("council")
    local id = LC.Session.state.order[1]
    assert(LC.Session.Redo(id), "redo refused")
    assert(LC.Session.Round(LC.Session.state, id) == 1 and next(LC.Session.state.votes[id] or {}) == nil, "not reset")
    LC.UI.VotingFrame.Refresh(); LC.Frames.LootFrame.Refresh()
end)
try("pause and resume", function()
    LC.UI.TradesFrame.Open()
    assert(next(tickers))
    LC.Shutdown()
    assert(not next(tickers) and not NSLCTradesFrame:IsVisible(), "trades survived shutdown")
    LC.Restart()
    LC.UI.TradesFrame.Open()
    assert(next(tickers))
    NSLCTradesFrame:Hide()
end)

print(string.format("%d smoke failures", failures))
os.exit(failures == 0 and 0 or 1)
