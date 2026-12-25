-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3178

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1255612, sound = "Targeted"}, -- Dread Breath
    {spellID = 1270497, sound = "Spread"}, -- Shadowmark
}})

-- /run NSAPI:DebugEncounter(3178)

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local data = {internalID = "Spread", text = "Spread", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = nil,
    timers = {
            [16] = {37.7, 77.7, 170.5, 205.5, 245.5, 285.5, 307.1, 373.2, 418.2, 450.2},
        },
    }
    self:AddEncounterAlert(data)
    data.internalID, data.text = "Tether", "Tether"
    data.timers = {
        [16] = { 39.8, 89.8, 149.4, 187.5, 237.5, 287.5, 441.7 },
    }
    self:AddEncounterAlert(data)
    data.internalID, data.text = "Breath", "Breath"
    data.timers = {
        [16] = {5.3, 70.3, 133.8, 145.9, 191, 248, 316.6, 360.7, 420.7},
    }
    self:AddEncounterAlert(data)
    data.internalID = "HealthDisplay"
    data.text = nil
    data.timers = nil
    data.id = 0
    data.phase = nil
    data.Preview = [[return function(NSI) NSI:Print(NSI:EncounterAlertLoc("|cFF00FFFFNSRT:|r no preview available for this Alert. It uses the settings of the Text Display from General tab.")) end]]
    data.difficulties = {14, 15, 16}
    data.BlockCopy = true
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self, id) -- on ENCOUNTER_START
    local id = id or self:DifficultyCheck({14, 15, 16}) or 0

    local hpDisplay = NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][id] and NSRT.EncounterAlerts[encID][id].HealthDisplay
    if hpDisplay and hpDisplay.enabled and self:EvaluateLoad(hpDisplay) then
        if not self.VaelgorEzzorakFrame then
            self.VaelgorEzzorakFrame = CreateFrame("Frame", nil, NSI.NSRTFrame, "BackdropTemplate")
            self.VaelgorEzzorakFrame:SetScript("OnEvent", function(_, e, u)
                if e == "UNIT_HEALTH" then
                    local text = ""
                    local name1 = UnitExists("boss1") and UnitName("boss1") or ""
                    local name2 = UnitExists("boss2") and UnitName("boss2") or ""
                    local health1 = name1 and C_StringUtil.RoundToNearestString(UnitHealthPercent("boss1", true, CurveConstants.ScaleTo100)) or ""
                    local health2 = name2 and C_StringUtil.RoundToNearestString(UnitHealthPercent("boss2", true, CurveConstants.ScaleTo100)) or ""
                    self:DisplaySecretText("%s %s\n%s %s", false, { health1, name1, health2, name2 })
                end
            end)
        end
        local name1 = UnitExists("boss1") and UnitName("boss1") or ""
        local name2 = UnitExists("boss2") and UnitName("boss2") or ""
        self:DisplaySecretText("%s %s\n%s %s", false, { "100", name1, "100", name2 })
        self.VaelgorEzzorakFrame:RegisterUnitEvent("UNIT_HEALTH", "boss1", "boss2")
        self.VaelgorEzzorakFrame:Show()
    end
end

NSI.EncounterAlertStop[encID] = function(self) -- on ENCOUNTER_END
    if self.VaelgorEzzorakFrame then
        self.VaelgorEzzorakFrame:UnregisterEvent("UNIT_HEALTH")
        self.VaelgorEzzorakFrame:Hide()
    end
    self:DisplaySecretText(false, true)
    if self.VaelgorPhaseTimer then
        self.VaelgorPhaseTimer:Cancel()
        self.VaelgorPhaseTimer = nil
    end
end

NSI.AddAssignments[encID] = function(self, id) -- on ENCOUNTER_START
    if not (self.Assignments and self.Assignments[encID] and self.Assignments[encID].Soaks) then return end
    if (not (id and id == 16)) and not self:DifficultyCheck({16}) then return end -- Mythic only
    local subgroup = self:GetSubGroup("player")
    if not subgroup then return end
    if UnitGroupRolesAssigned("player") == "TANK" then return end
    local Soak = self:CreateDefaultAlert("", "Text", nil, 8, 1, encID, true)
    local timers = {14.2, 114.2, 213, 314.6, 409.7}
    for i, v in ipairs(timers) do
        Soak.time = v
        Soak.text = subgroup <= 2 and NSI:EncounterAlertLoc("|cFF00FF00SOAK") or NSI:EncounterAlertLoc("|cFFFF0000DON'T SOAK")
        Soak.TTS = subgroup <= 2 and NSI:EncounterAlertLoc("Soak") or NSI:EncounterAlertLoc("Don't soak")
        self:AddToReminder(Soak)
    end
    timers = {64.2, 262, 359.6, 479.2}
    for i, v in ipairs(timers) do
        Soak.time = v
        Soak.text = subgroup >= 3 and NSI:EncounterAlertLoc("|cFF00FF00SOAK") or NSI:EncounterAlertLoc("|cFFFF0000DON'T SOAK")
        Soak.TTS = subgroup >= 3 and NSI:EncounterAlertLoc("Soak") or NSI:EncounterAlertLoc("Don't soak")
        self:AddToReminder(Soak)
    end

    if NSRT.AssignmentSettings.OnPull then
        local group = (subgroup <= 2 and "First") or (subgroup >= 3 and "Second")
        self:DisplayText(string.format(NSI:EncounterAlertLoc("You are assigned to soak |cFF00FF00Gloom|r in the |cFF00FF00%s|r Group"), NSI:EncounterAlertLoc(group)), 5)
    end
end

local detectedDurations = {
    [14] = { { time = 8, phase = function(num) return 2 end } },
    [15] = { { time = 8, phase = function(num) return 2 end } },
}

NSI.DetectPhaseChange[encID] = function(self, e, info)
    local now = GetTime()
    if e == "ENCOUNTER_TIMELINE_EVENT_REMOVED" or (not info) or (not self.PhaseSwapTime) or (not (now > self.PhaseSwapTime + 5)) or (not self.EncounterID) or (not self.Phase) then return end
    local difficultyID = self:DifficultyCheck({14, 15, 16})
    local phaseinfo = difficultyID and detectedDurations[difficultyID] and detectedDurations[difficultyID][self.Phase]
    if phaseinfo and info.duration == phaseinfo.time then
        self.VaelgorPhaseTimer = nil
        self.VaelgorPhaseTimer = C_Timer.NewTimer(8, function()
            if not self.EncounterID then return end
            local newphase = phaseinfo.phase(self.Phase)
            if newphase > self.Phase then
                self.Phase = newphase
                self:StartReminders(self.Phase)
                self.PhaseSwapTime = now
            end
        end)
    end
end
