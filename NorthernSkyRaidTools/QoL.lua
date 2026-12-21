local _, NSI = ... -- Internal namespace

local f = CreateFrame("Frame")

f:SetScript("OnEvent", function(self, e, ...)
    NSI:QoLEvents(e, ...)
end)

local GatewayIcon = "\124T"..C_Spell.GetSpellTexture(111771)..":12:12:0:0:64:64:4:60:4:60\124t"
local ResetBossIcon = "\124T"..C_Spell.GetSpellTexture(57724)..":12:12:0:0:64:64:4:60:4:60\124t"
local CrestIcon = "\124T"..C_CurrencyInfo.GetCurrencyInfo(3347).iconFileID..":12:12:0:0:64:64:4:60:4:60\124t"
local FeastIcon = "\124T"..C_Spell.GetSpellTexture(19705)..":12:12:0:0:64:64:4:60:4:60\124t"
local CauldronIcon = "\124T"..C_Spell.GetSpellTexture(448001)..":12:12:0:0:64:64:4:60:4:60\124t"
local SoulwellIcon = "\124T"..C_Spell.GetSpellTexture(6262)..":12:12:0:0:64:64:4:60:4:60\124t"
local RepairIcon = "\124T"..C_Spell.GetSpellTexture(126462)..":12:12:0:0:64:64:4:60:4:60\124t"
local TextDisplays = {
    Gateway = GatewayIcon..NSI:Loc("Gateway Useable")..GatewayIcon,
    ResetBoss = ResetBossIcon..NSI:Loc("Reset Boss")..ResetBossIcon,
    LootBoss = CrestIcon..NSI:Loc("Loot Boss")..CrestIcon,
    SoulwellDropped = SoulwellIcon..NSI:Loc("%s Dropped a Soulwell")..SoulwellIcon,
    FeastDropped = FeastIcon..NSI:Loc("%s Dropped a Feast")..FeastIcon,
    HeartyFeastDropped = FeastIcon..NSI:Loc("%s Dropped a |cff00ff00Hearty|r Feast")..FeastIcon,
    RepairDropped = RepairIcon..NSI:Loc("%s Dropped a Repair")..RepairIcon,
    CauldronDropped = CauldronIcon..NSI:Loc("%s Dropped a Cauldron")..CauldronIcon,
}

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

local ConsumableSpeech = {
    SOULWELL = {SettingsName = "SoulwellDropped", text = "Soulwell"},
    FEAST = {SettingsName = "FeastDropped", text = "Feast"},
    HEARTY_FEAST = {SettingsName = "FeastDropped", text = "Hearty Feast"},
    CAULDRON = {SettingsName = "CauldronDropped", text = "Cauldron"},
}
local LastConsumableSpeech = {}

local LustDebuffs = {
    57723, -- Exhaustion
    57724, -- Sated
    80354, -- Time Warp
    264689, -- Fatigued
    390435, -- Exhaustion
    95809, -- Insanity
    160455, -- Fatigued
}

function NSI:QoLEvents(e, ...)
    if self.IsBuilding then return end
    if e == "ACTIONBAR_UPDATE_USABLE" then -- only thing needed for Gateway
        if NSRT.QoL.GatewayUseableDisplay and C_Item.IsUsableItem(188152) then
            self.QoLTextDisplays.Gateway = {SettingsName = "GatewayUseableDisplay", text = TextDisplays.Gateway}
        else
            self.QoLTextDisplays.Gateway = nil
        end
        self:UpdateQoLTextDisplay()
    elseif e == "ADDON_RESTRICTION_STATE_CHANGED" then
        C_Timer.After(0, function()
            if C_ChatInfo.InChatMessagingLockdown() then
                self:ToggleQoLEvent("UNIT_SPELLCAST_SUCCEEDED", false)
            else
                self:ToggleQoLEvent("UNIT_SPELLCAST_SUCCEEDED", true, "player")
            end
            if not NSRT.QoL.ResetBossDisplay then -- shouldn't be possible but another safety check
                self.QoLTextDisplays.ResetBoss = nil
                self:UpdateQoLTextDisplay()
                self:ToggleQoLEvent("UNIT_AURA", false)
                return
            elseif self:Restricted() then
                self.QoLTextDisplays.ResetBoss = nil
                self:ToggleQoLEvent("UNIT_AURA", false)
            else
                local inRaid = self:DifficultyCheck({14, 15, 16})
                if not inRaid then return end
                self:ToggleQoLEvent("UNIT_AURA", inRaid, "player")
                local debuffed = self:HasLustDebuff()
                if debuffed then
                    self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
                else
                    self.QoLTextDisplays.ResetBoss = nil
                end
            end
            self:UpdateQoLTextDisplay()
        end)
    elseif e == "PLAYER_REGEN_DISABLED" and NSRT.QoL.ResetBossDisplay then
        self.QoLTextDisplays.ResetBoss = nil
        self:UpdateQoLTextDisplay()
    elseif e == "PLAYER_REGEN_ENABLED" and NSRT.QoL.ResetBossDisplay then
        if self:HasLustDebuff() then
            self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
        else
            self.QoLTextDisplays.ResetBoss = nil
        end
        self:UpdateQoLTextDisplay()
    elseif e == "UNIT_AURA" then
        if self:Restricted() then return end -- shouldn't happen because we unregister but just a safety check
        local unit, updateInfo = ...
        if NSRT.QoL.ResetBossDisplay and unit == "player" then
            if updateInfo.isFullUpdate then
                local debuff = self:HasLustDebuff()
                if debuff then
                    self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
                else
                    self.QoLTextDisplays.ResetBoss = nil
                end
                self:UpdateQoLTextDisplay()
            elseif updateInfo.addedAuras then
                for _, auraData in ipairs(updateInfo.addedAuras) do
                    for _, spellID in ipairs(LustDebuffs) do
                        -- idk how this can ever be secret because I'm checking that at the very start but it can
                        if (not issecretvalue(auraData.spellId)) and auraData.spellId == spellID then
                            self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
                            self:UpdateQoLTextDisplay()
                            return
                        end
                    end
                end
            elseif updateInfo.removedAuraInstanceIDs and self.QoLTextDisplays.ResetBoss then
                if self:HasLustDebuff() then
                    self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
                else
                    self.QoLTextDisplays.ResetBoss = nil
                end
                self:UpdateQoLTextDisplay()
            end
        end
    elseif e == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(0.01, function()
            if self:DifficultyCheck({14, 15, 16}) and NSRT.QoL.ResetBossDisplay and not self:Restricted() then
                if self:HasLustDebuff() then
                    self.QoLTextDisplays.ResetBoss = {SettingsName = "ResetBossDisplay", text = TextDisplays.ResetBoss}
                    self:UpdateQoLTextDisplay()
                end
            end
            self:QoLOnZoneSwap()
        end)
    elseif e == "ENCOUNTER_END" and self:DifficultyCheck({14, 15, 16}) then
        if NSRT.QoL.LootBossReminder then
            local success = select(5, ...)
            if success == 1 then
                self.QoLTextDisplays.LootBoss = {SettingsName = "LootBossReminder", text = TextDisplays.LootBoss}
                self:UpdateQoLTextDisplay()
                self.LootReminderTimer = C_Timer.NewTimer(40, function() -- backup hide in case something goes wrong
                    if self.QoLTextDisplays.LootBoss then
                        self.QoLTextDisplays.LootBoss = nil
                        self:UpdateQoLTextDisplay()
                    end
                end)
            end
        end
    elseif e == "ENCOUNTER_START" and self:DifficultyCheck({14, 15, 16}) then
        self.QoLTextDisplays = {}
        self:UpdateQoLTextDisplay()
    elseif self:DifficultyCheck({14, 15, 16}) and (e == "LOOT_OPENED" or e == "CHAT_MSG_MONEY" or e == "ENCOUNTER_START") then
        if NSRT.QoL.LootBossReminder and self.QoLTextDisplays.LootBoss then
            self.QoLTextDisplays.LootBoss = nil
            self:UpdateQoLTextDisplay()
        end
    elseif e == "MERCHANT_SHOW" and NSRT.QoL.AutoRepair then
        RepairAllItems(CanGuildBankRepair())
    elseif e == "UNIT_SPELLCAST_SUCCEEDED" then
        -- registered only for 'player' so we don't need a unitTarget check or a secret check
        local spellId = select(3, ...)
        if not IsInGroup() then return end
        local kind = ConsumableSpells[spellId]
        if not kind then return end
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
    if enable then
        f:RegisterUnitEvent(event, unit)
    else
        f:UnregisterEvent(event)
    end
end

function NSI:QoLOnZoneSwap() -- only register events while player is in raid
    local InRaid = self:DifficultyCheck({14, 15, 16})
    local InInstance = select(2, GetInstanceInfo()) == "party"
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
    if not self:DifficultyCheck({14, 15, 16}) then return false end
    for _, spellID in ipairs(LustDebuffs) do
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

function NSI:HandleQoLComm(unitName, type)
    -- We can get addon comms from anywhere, but only show notifs from players we can actually see.
    if C_InstanceEncounter.IsEncounterInProgress() then return end -- don't popup anything while in boss combat
    if not UnitIsVisible(unitName) then
        return
    end

    if UnitIsUnit(unitName, "player") then
        return
    end

    local displayTimerSeconds = NSRT.QoL.ConsumableNotificationDurationSeconds or 5
    local displayName = NSAPI:Shorten(unitName, 8, false, "GlobalNickNames")
    if type == "FEAST" or type == "HEARTY_FEAST" then
        -- can't check buff duration/presence in combat
        if self:Restricted() then
            return
        end

        local wellFedBuff = self:UnitAura("player", "Well Fed")
        local okayBuffDurationSeconds = 10 * 60
        if wellFedBuff and wellFedBuff.expirationTime and (wellFedBuff.expirationTime - GetTime() > okayBuffDurationSeconds) then
            return
        end

        local text = type == "HEARTY_FEAST" and TextDisplays.HeartyFeastDropped or TextDisplays.FeastDropped
        self.QoLTextDisplays.FeastDropped = {SettingsName = "FeastDropped", text = string.format(text, displayName)}
        self:UpdateQoLTextDisplay()
        C_Timer.After(displayTimerSeconds, function()
            self.QoLTextDisplays.FeastDropped = nil
            self:UpdateQoLTextDisplay()
        end)
    elseif type == "CAULDRON" then
        -- TODO: check flask buff duration and number of potions in inventory?
        self.QoLTextDisplays.CauldronDropped = {SettingsName = "CauldronDropped", text = string.format(TextDisplays.CauldronDropped, displayName)}
        self:UpdateQoLTextDisplay()
        C_Timer.After(displayTimerSeconds, function()
            self.QoLTextDisplays.CauldronDropped = nil
            self:UpdateQoLTextDisplay()
        end)
    elseif type == "SOULWELL" then
        local healthstoneCharges = C_Item.GetItemCount(5512, false, true)
        local warlockHealthstoneCharges = C_Item.GetItemCount(224464, false, true)
        if healthstoneCharges == 3 or warlockHealthstoneCharges == 3 then
            return
        end
        self.QoLTextDisplays.SoulwellDropped = {SettingsName = "SoulwellDropped", text = string.format(TextDisplays.SoulwellDropped, displayName)}
        self:UpdateQoLTextDisplay()
        C_Timer.After(displayTimerSeconds, function()
            self.QoLTextDisplays.SoulwellDropped = nil
            self:UpdateQoLTextDisplay()
        end)
    elseif type == "REPAIR" then
        -- no repair notifications above this threshold
        local durabilityCutoff = 0.9

        local minDurability = 1
        for i=1, 18 do
            local currentDurability, maxDurability = GetInventoryItemDurability(i)
            if currentDurability ~= nil then
                minDurability = min(minDurability, currentDurability / maxDurability)
            end
        end
        if minDurability >= durabilityCutoff then
            return
        end

        self.QoLTextDisplays.RepairDropped = {SettingsName = "RepairDropped", text = string.format(TextDisplays.RepairDropped, displayName)}
        self:UpdateQoLTextDisplay()
        C_Timer.After(displayTimerSeconds, function()
            self.QoLTextDisplays.RepairDropped = nil
            self:UpdateQoLTextDisplay()
        end)
    end

    local speech = ConsumableSpeech[type]
    if speech and NSRT.QoL.ConsumableNotificationTTS and NSRT.QoL[speech.SettingsName] and NSRT.Settings.TTS then
        local now = GetTime()
        local lastPlayed = LastConsumableSpeech[type]
        if not lastPlayed or now - lastPlayed >= 10 then
            LastConsumableSpeech[type] = now
            NSAPI:TTS(self:Loc(speech.text))
        end
    end
end
