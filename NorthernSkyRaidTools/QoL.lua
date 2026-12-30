-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local f = CreateFrame("Frame")

f:SetScript("OnEvent", function(self, e, ...)
    NSI:QoLEvents(e, ...)
end)

local function WithIcon(icon, text)
    local texture = "|T"..icon..":12:12:0:0:64:64:4:60:4:60|t"
    return texture..text..texture
end

local StaticDisplays = {
    Gateway = {SettingsName="GatewayUseableDisplay", text=WithIcon(C_Spell.GetSpellTexture(111771), NSI:Loc("Gateway Useable"))},
    ResetBoss = {SettingsName="ResetBossDisplay", text=WithIcon(C_Spell.GetSpellTexture(57724), NSI:Loc("Reset Boss"))},
    LootBoss = {SettingsName="LootBossReminder", text=WithIcon(C_CurrencyInfo.GetCurrencyInfo(3347).iconFileID, NSI:Loc("Loot Boss"))},
}
NSI.QoLStaticDisplays = StaticDisplays

local function SetStaticDisplay(self, key, show)
    local display = show and StaticDisplays[key] or nil
    if self.QoLTextDisplays[key] == display and not self.IsQoLTextPreview then return end
    self.QoLTextDisplays[key] = display
    self:UpdateQoLTextDisplay()
end

local ConsumableSpells = {
    [1259657] = "FEAST", -- Quel'dorei Medley
    [1278915] = "HEARTY_FEAST", -- Hearty Quel'dorei Medley

    [1259658] = "FEAST", -- Harandar Celebration
    [1278929] = "HEARTY_FEAST", -- Hearty Harandar Celebration

    [1237104] = "FEAST", -- Blooming Feast (legacy)
    [1259656] = "FEAST", -- Blooming Feast
    [1278909] = "HEARTY_FEAST", -- Hearty Blooming Feast

    [1259659] = "FEAST", -- Silvermoon Parade
    [1278895] = "HEARTY_FEAST", -- Hearty Silvermoon Parade

    [1296432] = "FEAST", -- Amani Cornucopia
    [1303407] = "HEARTY_FEAST", -- Hearty Amani Cornucopia

    [1296433] = "FEAST", -- Loa's Gathering
    [1303408] = "HEARTY_FEAST", -- Hearty Loa's Gathering

    [1296434] = "FEAST", -- Feast of Knowledge
    [1303409] = "HEARTY_FEAST", -- Hearty Feast of Knowledge

    [1240267] = "CAULDRON", -- Voidlight Potion Cauldron (rank 2)
    [1240195] = "CAULDRON", -- Cauldron of Sin'dorei Flasks (rank 2)

    [29893] = "SOULWELL",

    [199109] = "REPAIR", -- Auto-Hammer
    [67826] = "REPAIR", -- Jeeves
}

local FeastIcon = C_Spell.GetSpellTexture(19705)
local ConsumableDisplays = {
    SOULWELL = {key="SoulwellDropped", speech="Soulwell", text=WithIcon(C_Spell.GetSpellTexture(6262), NSI:Loc("%s Dropped a Soulwell"))},
    FEAST = {key="FeastDropped", speech="Feast", text=WithIcon(FeastIcon, NSI:Loc("%s Dropped a Feast"))},
    HEARTY_FEAST = {key="FeastDropped", speech="Hearty Feast", text=WithIcon(FeastIcon, NSI:Loc("%s Dropped a |cff00ff00Hearty|r Feast"))},
    CAULDRON = {key="CauldronDropped", speech="Cauldron", text=WithIcon(C_Spell.GetSpellTexture(448001), NSI:Loc("%s Dropped a Cauldron"))},
    REPAIR = {key="RepairDropped", text=WithIcon(C_Spell.GetSpellTexture(126462), NSI:Loc("%s Dropped a Repair"))},
}
local LastConsumableSpeech = {}

local LustDebuffs = {
    [57723] = true, -- Exhaustion
    [57724] = true, -- Sated
    [80354] = true, -- Time Warp
    [264689] = true, -- Fatigued
    [390435] = true, -- Exhaustion
    [95809] = true, -- Insanity
    [160455] = true, -- Fatigued
}

local restrictionRefreshPending = false

local function RefreshQoLRestrictions()
    restrictionRefreshPending = false
    NSI:ToggleQoLEvent("UNIT_SPELLCAST_SUCCEEDED", not C_ChatInfo.InChatMessagingLockdown(), "player")
    local track = NSRT.QoL.ResetBossDisplay and not NSI:Restricted() and NSI:GetRaidDifficulty()
    NSI:ToggleQoLEvent("UNIT_AURA", track, "player")
    SetStaticDisplay(NSI, "ResetBoss", track and NSI:HasLustDebuff())
end

function NSI:QoLEvents(e, ...)
    if self.IsBuilding then return end
    if e == "ACTIONBAR_UPDATE_USABLE" then
        SetStaticDisplay(self, "Gateway", NSRT.QoL.GatewayUseableDisplay and C_Item.IsUsableItem(188152))
    elseif e == "ADDON_RESTRICTION_STATE_CHANGED" then
        if not restrictionRefreshPending then
            restrictionRefreshPending = true
            C_Timer.After(0, RefreshQoLRestrictions)
        end
    elseif e == "PLAYER_REGEN_DISABLED" or e == "PLAYER_REGEN_ENABLED" then
        SetStaticDisplay(self, "ResetBoss", e == "PLAYER_REGEN_ENABLED" and NSRT.QoL.ResetBossDisplay and self:HasLustDebuff())
    elseif e == "UNIT_AURA" then
        local unit, updateInfo = ...
        if unit ~= "player" or not NSRT.QoL.ResetBossDisplay or self:Restricted() then return end
        if not updateInfo.isFullUpdate and updateInfo.addedAuras then
            for _, auraData in ipairs(updateInfo.addedAuras) do
                local spellID = auraData.spellId
                if not issecretvalue(spellID) and LustDebuffs[spellID] then
                    SetStaticDisplay(self, "ResetBoss", true)
                    return
                end
            end
        end
        if updateInfo.isFullUpdate or (updateInfo.removedAuraInstanceIDs and self.QoLTextDisplays.ResetBoss) then
            SetStaticDisplay(self, "ResetBoss", self:HasLustDebuff())
        end
    elseif e == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(0.01, function()
            self:QoLOnZoneSwap()
            SetStaticDisplay(self, "ResetBoss", NSRT.QoL.ResetBossDisplay and self:HasLustDebuff())
        end)
    elseif e == "ENCOUNTER_END" and NSRT.QoL.LootBossReminder and select(5, ...) == 1 and self:GetRaidDifficulty() then
        SetStaticDisplay(self, "LootBoss", true)
        if self.LootReminderTimer then self.LootReminderTimer:Cancel() end
        self.LootReminderTimer = C_Timer.NewTimer(40, function()
            self.LootReminderTimer = nil
            SetStaticDisplay(self, "LootBoss", false)
        end)
    elseif e == "ENCOUNTER_START" and self:GetRaidDifficulty() then
        if next(self.QoLTextDisplays) then
            wipe(self.QoLTextDisplays)
            self:UpdateQoLTextDisplay()
        end
    elseif (e == "LOOT_OPENED" or e == "CHAT_MSG_MONEY") and self.QoLTextDisplays.LootBoss then
        SetStaticDisplay(self, "LootBoss", false)
    elseif e == "MERCHANT_SHOW" and NSRT.QoL.AutoRepair then
        RepairAllItems(CanGuildBankRepair())
    elseif e == "UNIT_SPELLCAST_SUCCEEDED" then
        -- registered only for 'player' so we don't need a unitTarget check or a secret check
        local spellId = select(3, ...)
        local kind = ConsumableSpells[spellId]
        if not kind or not IsInGroup() then return end
        if self.CountWrappedEvent then self:CountWrappedEvent(kind) end
        self:Broadcast("QoL_Comms", "RAID", kind)
    elseif e == "QoL_Comms" then
        self:HandleQoLComm(...)
    end
end

function NSI:InitQoL()
    self.QoLTextDisplays = {}
    if NSRT.QoL.AddSpellIDToTooltips then
        C_CVar.SetCVar("tooltipShowAuraSpellIDs", "1")
    end
    -- stuff in here is ALWAYS enabled.
    self:ToggleQoLEvent("PLAYER_ENTERING_WORLD", true)
    self:ToggleQoLEvent("ENCOUNTER_START", true)
    if NSRT.QoL.AutoRepair then self:ToggleQoLEvent("MERCHANT_SHOW", true) end
end

function NSI:ToggleQoLEvent(event, enable, unit)
    if self.IsBuilding then return end
    if not enable then
        f:UnregisterEvent(event)
    elseif unit then
        f:RegisterUnitEvent(event, unit)
    else
        f:RegisterEvent(event)
    end
end

function NSI:QoLOnZoneSwap() -- only register events while player is in raid
    local instanceType, difficulty = select(2, GetInstanceInfo())
    local InRaid = self:GetRaidDifficulty(difficulty)
    local InInstance = instanceType == "party"
    if NSRT.QoL.ResetBossDisplay then
        self:ToggleQoLEvent("PLAYER_REGEN_ENABLED", true)
        self:ToggleQoLEvent("PLAYER_REGEN_DISABLED", true)
        if InRaid and not self:Restricted() then
            self:ToggleQoLEvent("UNIT_AURA", true, "player")
        else
            self:ToggleQoLEvent("UNIT_AURA", false)
        end
    end

    if NSRT.QoL.LootBossReminder then -- Loot Reminder is active in raid and any non-m+ dungeon
        self:ToggleQoLEvent("ENCOUNTER_END", InRaid)
        self:ToggleQoLEvent("LOOT_OPENED", InRaid)
        self:ToggleQoLEvent("CHAT_MSG_MONEY", InRaid)
        self:ToggleQoLEvent("ENCOUNTER_START", InRaid)
    end

    if NSRT.QoL.GatewayUseableDisplay then self:ToggleQoLEvent("ACTIONBAR_UPDATE_USABLE", InRaid or InInstance) end

    -- always keeping these enabled when in a raid or instance as they are required for addon comms to work and addon restriction is used for multiple checks.
    self:ToggleQoLEvent("UNIT_SPELLCAST_SUCCEEDED", InRaid or InInstance, "player")
    self:ToggleQoLEvent("ADDON_RESTRICTION_STATE_CHANGED", InRaid or InInstance)

    if (not InRaid) and (not InInstance) then -- if zoning outside of raid&dungeon -> remove all displays
        self.QoLTextDisplays = {}
        self:UpdateQoLTextDisplay()
    end
end

function NSI:HasLustDebuff()
    if self:Restricted() then return false end
    if not self:GetRaidDifficulty() then return false end
    for spellID in pairs(LustDebuffs) do
        local debuff = self:UnitAura("player", spellID)
        if (not issecretvalue(debuff)) and debuff then
            return true
        end
    end
    return false
end

function NSI:VantusRuneCheck()
    if self:Restricted() then self:Print("Auras are currently secret so this is unavailable.", "warn") return end
    if not UnitInRaid("player") then return end
    local name = C_Spell.GetSpellInfo(1276691).name
    local prefix = name:match("^([^:]+)") -- get localized name of vantus runes
    if issecretvalue(prefix) then return end
    local maxgroup = self:DifficultyCheck({16}) and 4 or 6 -- if outside raidlead checks this always goes to 6 but guess that's fine
    local text = ""
    for i=1, 40 do
        local name, _, subgroup = GetRaidRosterInfo(i)
        if name and subgroup and subgroup <= maxgroup then
            local index = UnitInRaid(name)
            local unitid = index and "raid"..index
            if unitid then
                local found = false
                for j=1, 100 do
                    local buff = C_UnitAuras.GetAuraDataByIndex(unitid, j, "HELPFUL")
                    if not buff then break end
                    if (not issecretvalue(buff.name)) and buff.name:find(prefix) then
                        found = true
                        break
                    end
                end
                if not found then
                    if text == "" then text = name else text = text..", "..name end
                end
            end
        end
    end
    if text ~= "" then
        text = NSI:Loc("Missing Vantus Runes: ")..text
        NSI:Print(text)
    else
        NSI:Print(NSI:Loc("Everyone has a Vantus Rune!"))
    end
end

function NSI:HandleQoLComm(unitName, kind)
    local display = ConsumableDisplays[kind]
    if not display or C_InstanceEncounter.IsEncounterInProgress() then return end
    if not UnitIsVisible(unitName) or UnitIsUnit(unitName, "player") then return end

    if kind == "FEAST" or kind == "HEARTY_FEAST" then
        if self:Restricted() then return end
        local wellFed = self:UnitAura("player", "Well Fed")
        if wellFed and wellFed.expirationTime and wellFed.expirationTime - GetTime() > 600 then return end
    elseif kind == "SOULWELL" then
        if C_Item.GetItemCount(5512, false, true) == 3 or C_Item.GetItemCount(224464, false, true) == 3 then return end
    elseif kind == "REPAIR" then
        local needsRepair = false
        for slot = 1, 18 do
            local current, maximum = GetInventoryItemDurability(slot)
            if current and current < maximum * 0.9 then
                needsRepair = true
                break
            end
        end
        if not needsRepair then return end
    end

    local key = display.key
    local name = NSAPI:Shorten(unitName, 8, false, "GlobalNickNames")
    local entry = {SettingsName = key, text = string.format(display.text, name)}
    self.QoLTextDisplays[key] = entry
    self:UpdateQoLTextDisplay()
    C_Timer.After(NSRT.QoL.ConsumableNotificationDurationSeconds or 5, function()
        if self.QoLTextDisplays[key] ~= entry then return end
        self.QoLTextDisplays[key] = nil
        self:UpdateQoLTextDisplay()
    end)

    if display.speech and NSRT.QoL.ConsumableNotificationTTS and NSRT.QoL[key] and NSRT.Settings.TTS then
        local now = GetTime()
        local lastPlayed = LastConsumableSpeech[kind]
        if not lastPlayed or now - lastPlayed >= 10 then
            LastConsumableSpeech[kind] = now
            NSAPI:TTS(self:Loc(display.speech))
        end
    end
end
