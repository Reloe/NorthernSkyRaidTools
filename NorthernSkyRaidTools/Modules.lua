-- ============================================================
--  Modules.lua - optional addon modules and the AddOns-menu switch
--
--  Owns: the list of optional modules, whether each is enabled in WoW's AddOns list, loading
--  it, and the in-game participation switch. Two separate things:
--    * Loaded: decided only by the AddOns menu. A module that is unticked there is never
--      loaded. Changing this setting requires confirmation and a reload.
--    * Active: a quick pause (NSI.Modules:SetActive) used by the options tab and /ns lc on|off.
--      A paused module stays loaded but inert. The pause is saved per character, so it survives
--      /reload, and is cleared again on the next login.
--  Also owns: NSI:LoadKit() (the shared UI kit folder) and the /ns lc loot command.
-- ============================================================
local _, NSI = ...
NSI = _G.NorthernSkyRaidTools or NSI

NSI.Modules = NSI.Modules or {}
local Modules = NSI.Modules

local KitAddon = NSI.KitAddonName

local registry = {
    LootCouncil = { addon = "NorthernSkyRaidTools_LootCouncil", label = "Loot Council",
        ui = "NorthernSkyRaidTools_LootCouncil_UI" },
}
local CouncilAddons = {registry.LootCouncil.addon, KitAddon, registry.LootCouncil.ui}

local function Guid() return UnitGUID("player") end

function Modules:IsEnabled(key)
    local m = registry[key]
    if not m then return false end
    return C_AddOns.GetAddOnEnableState(m.addon, Guid()) == 2
end

function Modules:IsLoaded(key)
    local m = registry[key]
    return m ~= nil and C_AddOns.IsAddOnLoaded(m.addon)
end

-- Load a module that is enabled in the AddOns list. Returns true when it is loaded.
function Modules:Load(key)
    local m = registry[key]
    if not m or not self:IsEnabled(key) then return false end
    if C_AddOns.IsAddOnLoaded(m.addon) then return true end
    local ok = C_AddOns.LoadAddOn(m.addon)
    return ok and true or false
end

function Modules:EnableAndReload(key, resume)
    if key ~= "LootCouncil" or not NSI:EnableAddOnsForCharacter(CouncilAddons) then return end
    -- The paused flag lives in the disabled addon's own SavedVariables, unavailable until reload.
    if resume then NSRT.ResumeLootCouncil = Guid() end
    ReloadUI()
end

-- Loaded and not paused: the module is taking part.
function Modules:IsActive(key)
    if not self:IsLoaded(key) then return false end
    local mod = NSI[key]
    return not (mod and mod.dead)
end

-- The quick switch. Only pauses or resumes a module that is already loaded; turning the addon itself
-- on or off is done in the game's AddOns list. Returns false when the addon is not loaded.
function Modules:SetActive(key, on)
    local m = registry[key]
    if not m then return false end
    if not self:IsLoaded(key) then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is not loaded. Enable the addon in the game's AddOns list, then /reload."), "warn")
        return false
    end
    local mod = NSI[key]
    local char = mod and mod.DB and mod.DB.sv and mod.DB.Char()
    if char then char.paused = (not on) or nil end
    if on then
        if mod and mod.Restart then mod.Restart() end
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is on."))
    else
        if mod and mod.Shutdown then mod.Shutdown() end
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is paused: you will not take part until you turn it back on (it turns itself on at your next login)."))
    end
    return true
end

-- A login turns the switch back on; a /reload keeps it as it was.
function Modules:OnEnteringWorld(isInitialLogin, isReloadingUI)
    local resume = isReloadingUI and NSRT.ResumeLootCouncil and NSRT.ResumeLootCouncil == Guid()
    NSRT.ResumeLootCouncil = nil
    local mod = self:IsLoaded("LootCouncil") and NSI.LootCouncil
    local char = mod and mod.DB and mod.DB.sv and mod.DB.Char()
    if not char then return end
    if resume or (isInitialLogin and not isReloadingUI) then
        char.paused = nil
        if mod.dead then mod.Restart() end
    elseif char.paused and not mod.dead then
        mod.Shutdown()
    end
end

-- Shared UI kit, loaded on demand by anything that builds a frame.
function NSI:LoadKit()
    if C_AddOns.IsAddOnLoaded(KitAddon) then return true end
    local ok, reason = C_AddOns.LoadAddOn(KitAddon)
    if not ok then NSI:Print("Could not load " .. KitAddon .. ": " .. tostring(reason), "error") end
    return ok and true or false
end

-- Load enabled modules once the character is in the world.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")     -- only the first one tells login from reload
        Modules:OnEnteringWorld(...)
        return
    end
    self:UnregisterEvent("PLAYER_LOGIN")
    for key in pairs(registry) do
        if Modules:IsEnabled(key) then Modules:Load(key) end
    end
end)

if not NSI:IsForever() then
    local prompt
    local events = CreateFrame("Frame")
    local leader
    local offered = {}

    local function IsRaidLeader(sender)
        if not IsInRaid() or IsInRaid(LE_PARTY_CATEGORY_INSTANCE) or select(3, GetInstanceInfo()) == 17 then return false end
        local index = UnitInRaid(sender)
        if issecretvalue(index) or not index then return false end
        local unit = "raid"..index
        if not UnitIsGroupLeader(unit) or UnitIsUnit(unit, "player") then return false end
        local name, realm = UnitFullName(unit)
        if hasanysecretvalues(name, realm) or not name then return false end
        local home = GetNormalizedRealmName()
        if not realm or realm == "" then realm = home end
        return (sender == name and realm == home) or (realm and sender == name.."-"..realm)
    end

    local function ClearPrompt()
        events:UnregisterEvent("PARTY_LEADER_CHANGED")
        leader = nil
        if prompt then prompt:Hide(); prompt = nil end
    end

    events:SetScript("OnEvent", function(self, event)
        if event == "GROUP_LEFT" then
            wipe(offered)
            self:UnregisterEvent("GROUP_LEFT")
            ClearPrompt()
        elseif not IsRaidLeader(leader) then
            ClearPrompt()
        end
    end)

    LibStub("AceComm-3.0"):RegisterComm("NSLC_USE", function(_, text, channel, sender)
        if channel ~= "RAID" or hasanysecretvalues(text, sender) or (text ~= "1" and text ~= "0") then return end
        if not IsRaidLeader(sender) then return end
        if text == "0" then ClearPrompt(); return end
        if leader == sender or offered[sender] then return end
        if leader then ClearPrompt() end
        leader = sender
        events:RegisterEvent("GROUP_LEFT")
        events:RegisterEvent("PARTY_LEADER_CHANGED")

        local reload = not Modules:IsLoaded("LootCouncil") or not Modules:IsEnabled("LootCouncil")
            or C_AddOns.GetAddOnEnableState(KitAddon, Guid()) == 0
        if not reload and Modules:IsActive("LootCouncil") then return end
        if reload and not NSI:CheckAddOnsInstalled(CouncilAddons) then return end
        local message = reload and NSI:Loc("Your raid leader is using Loot Council. Enable the required addons for this character and reload the interface now?")
            or NSI:Loc("Your raid leader is using Loot Council. Enable it now? No reload is needed.")
        local action = reload and "Enable and Reload" or "Enable"
        prompt = NSI:ShowAddonPrompt("NSRT_LOOT_COUNCIL_ENABLE", "Loot Council", message, action, function()
            if sender ~= leader or not IsRaidLeader(sender) then return end
            if reload then
                Modules:EnableAndReload("LootCouncil", true)
            elseif not Modules:IsActive("LootCouncil") then
                Modules:SetActive("LootCouncil", true)
            end
        end)
        if prompt then offered[sender] = true end
    end)
end

-- /ns lc [on|off|start|test|end|stop|loot|roll|history|trade|status|bags]  ("options" is handled in SlashCommands.lua)
function Modules:HandleLootCommand(arg)
    arg = (arg or ""):lower()
    if arg == "on" then self:SetActive("LootCouncil", true) return end
    if arg == "off" then self:SetActive("LootCouncil", false) return end
    if not self:IsEnabled("LootCouncil") then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is turned off. Enable the addon in the game's AddOns list, then /reload."), "warn")
        return
    end
    if not self:Load("LootCouncil") then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council could not be loaded. Check that the addon is enabled, then /reload."), "warn")
        return
    end
    local LC = NSI.LootCouncil
    if LC.dead then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is paused. Turn it on with |cFF00FFFF/ns lc on|r or the switch in the Loot Council options."), "warn")
        return
    end
    local preview = arg:match("^preview%s*(.*)$")      -- hidden: look at every window with fake data
    if preview then LC.Preview_.Run(preview) return end
    if arg == "end" then
        LC.Session.RequestClose()                       -- also stops a running test/preview (same as stop)
    elseif arg == "test" then LC.Sim.Run()
    elseif arg == "stop" then LC.Sim.StopAny()
    elseif arg == "status" then LC.Sim.Status()
    elseif arg == "bags" then LC.Trade.Report()
    elseif arg == "start" then
        if LC.EnsureKit() then LC.Frames.SetupFrame.Open() end
    elseif arg == "roll" then
        if not LC.Session.IsOpen() then
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r No session is open."), "warn")
        elseif LC.EnsureKit() then
            LC.Frames.LootFrame.Reopen()
        end
    elseif arg == "history" then
        if LC.EnsureUI() then LC.UI.HistoryFrame.Open() end
    elseif arg == "trade" then
        if LC.EnsureUI() then LC.UI.TradesFrame.Open() end
    elseif arg == "" or arg == "loot" then              -- the loot council window
        if LC.UI.Open then LC.UI.Open() elseif LC.EnsureUI() and LC.UI.Open then LC.UI.Open() end
    else
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Unknown loot council command. Type |cFF00FFFF/ns help|r for a list."), "warn")
    end
end
