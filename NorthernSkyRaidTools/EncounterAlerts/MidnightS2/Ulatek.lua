-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3492

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1673145000 },
    thresholds = {
        {phase = 1, time = 0, unit = "boss1", expected = 100},
        {phase = 1, time = 10, unit = "boss1", expected = 98.3},
        {phase = 1, time = 20, unit = "boss1", expected = 95.7},
        {phase = 1, time = 30, unit = "boss1", expected = 93.6},
        {phase = 1, time = 40, unit = "boss1", expected = 92.3},
        {phase = 1, time = 50, unit = "boss1", expected = 91.2},
        {phase = 1, time = 60, unit = "boss1", expected = 89.3},
        {phase = 1, time = 70, unit = "boss1", expected = 87.8},
        {phase = 1, time = 80, unit = "boss1", expected = 86.8},
        {phase = 1, time = 90, unit = "boss1", expected = 86.1},
        {phase = 1, time = 100, unit = "boss1", expected = 84.8},
        {phase = 1, time = 110, unit = "boss1", expected = 83.4},
        {phase = 1, time = 120, unit = "boss1", expected = 82.4},
        {phase = 1, time = 130, unit = "boss1", expected = 81.5},
        {phase = 1, time = 140, unit = "boss1", expected = 80.8},
        {phase = 1, time = 145.5, unit = "boss1", expected = 80.4},
        {phase = 1, time = 155.5, unit = "boss1", expected = 73.8},
        {phase = 1, time = 165.5, unit = "boss1", expected = 66.1},
        {phase = 1, time = 284.5, unit = "boss1", expected = 66.1},
        {phase = 1, time = 294.5, unit = "boss1", expected = 65.3},
        {phase = 1, time = 304.5, unit = "boss1", expected = 55.8},
        {phase = 1, time = 314.5, unit = "boss1", expected = 44.5},
        {phase = 1, time = 319, unit = "boss1", expected = 44},
        {phase = 1, time = 375, unit = "boss1", expected = 44},
        {phase = 1, time = 385, unit = "boss1", expected = 42.9},
        {phase = 1, time = 395, unit = "boss1", expected = 41.3},
        {phase = 1, time = 405, unit = "boss1", expected = 39.5},
        {phase = 1, time = 415, unit = "boss1", expected = 38.1},
        {phase = 1, time = 425, unit = "boss1", expected = 36.7},
        {phase = 1, time = 435, unit = "boss1", expected = 35.3},
        {phase = 1, time = 445, unit = "boss1", expected = 34.7},
        {phase = 1, time = 455, unit = "boss1", expected = 33.2},
        {phase = 1, time = 465, unit = "boss1", expected = 30.9},
        {phase = 1, time = 475, unit = "boss1", expected = 28.8},
        {phase = 1, time = 485, unit = "boss1", expected = 27.5},
        {phase = 1, time = 495, unit = "boss1", expected = 26.6},
        {phase = 1, time = 505, unit = "boss1", expected = 25.4},
        {phase = 1, time = 515, unit = "boss1", expected = 23.8},
        {phase = 1, time = 525, unit = "boss1", expected = 22.2},
        {phase = 1, time = 535, unit = "boss1", expected = 20.4},
        {phase = 1, time = 545, unit = "boss1", expected = 18.9},
        {phase = 1, time = 555, unit = "boss1", expected = 18},
        {phase = 1, time = 565, unit = "boss1", expected = 17.3},
        {phase = 1, time = 575, unit = "boss1", expected = 15.6},
        {phase = 1, time = 583.6, unit = "boss1", expected = 15.1},
        {phase = 1, time = 593.6, unit = "boss1", expected = 8.7},
        {phase = 1, time = 603.6, unit = "boss1", expected = 0},
    },
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1305163, sound = "Targeted"}, -- Petrifying Sting
    {spellID = 1293046, sound = "Targeted"}, -- Serpent's Bite
    {spellID = 1312967, sound = "Spread"}, -- Volatile Purge
    {spellID = 1301118, sound = "Debuff"}, -- Grasping Fangs
    {spellID = 1311611, sound = "Break"}, -- Grasping Fangs
}})

-- /run NSAPI:DebugEncounter(3492)

local p3WavesSoakGlowKey = "UlatekP3WavesSoak"

NSI:RegisterBuiltinAuraGlow(p3WavesSoakGlowKey, {
    name = NSI:Loc("Ula'tek P3 Waves & Soak-dot"),
    triggerDescription = NSI:Loc("Glows on debuffs with a maximum total duration of 20 seconds. Excludes boss or role auras. Activates 400 seconds into the encounter for Phase 3."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1316356,
    roles = {HEALER = true},
    color = {1, 0, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 20, isBossOrRoleAura = false},
})

local GRASPING_FANGS_LEFT = "UlatekGraspingFangsLeftSide"
local GRASPING_FANGS_RIGHT = "UlatekGraspingFangsRightSide"
local WaveDirectionEvents = {"CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER"}
local WaveDirectionTexts = {
    {key = "FirstWaveLeft", label = "1st Wave - Left", text = "< Left + Dodge"},
    {key = "FirstWaveRight", label = "1st Wave - Right", text = "Right > + Dodge"},
    {key = "SecondWaveLeftLeft", label = "2nd Wave - Submerge Left, Wave Left", text = "< Left + Dodge"},
    {key = "SecondWaveLeftRight", label = "2nd Wave - Submerge Left, Wave Right", text = "Right > + Dodge"},
    {key = "SecondWaveRightLeft", label = "2nd Wave - Submerge Right, Wave Left", text = "< Left + Dodge"},
    {key = "SecondWaveRightRight", label = "2nd Wave - Submerge Right, Wave Right", text = "Right > + Dodge"},
}
local transitionSoakTimes = {336.3, 338.3, 342.4, 344.4, 348.4, 350.9, 352.9, 354.5}
local transitionPatterns = {
    CHAT_MSG_YELL = {7, 3, 4, 2, 8, 6, 1, 5},
    CHAT_MSG_RAID = {1, 3, 6, 8, 4, 2, 7, 5},
    CHAT_MSG_RAID_LEADER = {1, 3, 6, 8, 4, 2, 7, 5},
    CHAT_MSG_RAID_WARNING = {4, 2, 7, 5, 1, 3, 6, 8},
}
local transitionGroupMarkers = {
    CHAT_MSG_YELL = {{7, 2, 1}, {3, 8, 5}, {4, 6}},
    CHAT_MSG_RAID = {{1, 2, 8}, {4, 3, 5}, {7, 6}},
    CHAT_MSG_RAID_LEADER = {{1, 2, 8}, {4, 3, 5}, {7, 6}},
    CHAT_MSG_RAID_WARNING = {{1, 2, 8}, {4, 3, 5}, {7, 6}},
}

local function ScheduleUlatekTimer(self, delay, callback)
    local timers = self.UlatekScheduledTimers
    local entry = {expires = GetTime() + delay}
    entry.callback = function()
        timers[entry] = nil
        callback()
    end
    function entry:Cancel()
        self.timer:Cancel()
        timers[self] = nil
    end
    entry.timer = C_Timer.NewTimer(math.max(delay, 0), entry.callback)
    self.UlatekScheduledTimers[entry] = true
    return entry
end

local function StopUlatekTimerTracking(self)
    self:EncounterRegister("UlatekEarlyTransition", {"UNIT_SPELLCAST_CHANNEL_STOP", "ENCOUNTER_WARNING"}, false)
    for entry in pairs(self.UlatekScheduledTimers or {}) do
        entry:Cancel()
    end
    self.UlatekScheduledTimers = {}
    self.UlatekTimerOffset = 0
end

local function GetGraspingFangsAlert()
    local diffData = NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][16]
    return diffData and diffData.GraspingFangsOverview
end

-- Each side gets its own subgroup string like "1,2"/"3,4" or "1,3,5,7"/"2,4,6,8"
local function ParseGroupList(text)
    local subgroups = {}
    for value in tostring(text or ""):gmatch("%d+") do
        subgroups[#subgroups + 1] = tonumber(value)
    end
    return subgroups
end

local function HideUlatekWaveText(self, key)
    local display = self[key]
    if not display then return end
    self:HideReminder(display.info, display.frame)
    self[key] = nil
end

local function ShowUlatekWaveText(self, alert, text, duration, key, isPreview)
    if key then HideUlatekWaveText(self, key) end
    local info = self:CreateReminder({
        internalID = alert.internalID,
        text = text,
        DisplayType = "Text",
        textColors = alert.textColors,
        dur = duration,
        time = duration,
        encID = encID,
        phase = self.Phase or 1,
        HideTimer = true,
        TTS = alert.TTS,
        countdown = false,
        IsAlert = true,
        ReloeReminder = true,
    })
    if not info then return end
    local frame = self:DisplayReminder(info, isPreview)
    if key then self[key] = {frame = frame, info = info} end
end

local function StopUlatekWaveDirection(self)
    self:EncounterRegister("UlatekWaveDirection", WaveDirectionEvents, false)
    self.UlatekWaveDirectionWindow = nil
    self.UlatekSubmergeDirection = nil
    HideUlatekWaveText(self, "UlatekWaveDirectionDisplay")
    HideUlatekWaveText(self, "UlatekWaveDirectionPrompt")
    if self.UlatekWaveDirectionTimers then
        for timerIndex, timer in ipairs(self.UlatekWaveDirectionTimers) do
            timer:Cancel()
        end
        self.UlatekWaveDirectionTimers = nil
    end
end

local function StopUlatekTransition(self)
    self:EncounterRegister("UlatekTransitionPattern", {"CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"}, false)
    self.UlatekTransitionListening = false
    if self.UlatekTransitionTimers then
        for _, timer in ipairs(self.UlatekTransitionTimers) do
            timer:Cancel()
        end
        self.UlatekTransitionTimers = nil
    end
end

local function GetUlatekTransitionAssignments()
    local personal, shared = NSAPI:GetReminderString()
    local mrtNote = C_AddOns.IsAddOnLoaded("MRT") and _G.VMRT.Note.Text1 or ""
    local note = (shared or "").."\n"..(personal or "").."\n"..mrtNote
    local assignments = {}
    local inTransition = false
    local group = 0
    note = note:gsub("||r", ""):gsub("||c%x%x%x%x%x%x%x%x", "")
    for rawLine in note:gmatch("[^\r\n]+") do
        local line = strtrim(rawLine)
        if strlower(line) == "transitionstart" then
            inTransition = true
        elseif strlower(line) == "transitionend" then
            break
        elseif inTransition and line ~= "" then
            group = group + 1
            if group > 3 then break end
            for name in line:gmatch("%S+") do
                local unit = NSAPI:GetChar(name, true, "GlobalNickNames")
                if unit and UnitIsUnit(unit, "player") then
                    assignments[group] = true
                    break
                end
            end
        end
    end
    return assignments
end

function NSI:PreviewUlatekTransitionSoak()
    local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
    if not alerts or not alerts.TransitionPatternSoaks then return end

    local marker = math.random(1, 8)
    local alert = CopyTable(alerts.TransitionPatternSoaks)
    alert.text = (alert.text or "").." {rt"..marker.."}"
    alert.time = alert.dur
    local info = self:CreateReminder(alert)
    if info then self:DisplayReminder(info, true) end
end

local function BuildGraspingFangsOverrides(alert, isLeftSide)
    local rightGroups = ParseGroupList(alert.RightGroups)
    local previewColumns = {{backgroundColors = alert.LeftBackgroundColor, inactiveColors = alert.LeftInactiveColor}}
    if #rightGroups > 0 then previewColumns[2] = {backgroundColors = alert.RightBackgroundColor, inactiveColors = alert.RightInactiveColor} end
    return {
        backgroundColors = isLeftSide and alert.LeftBackgroundColor or alert.RightBackgroundColor,
        inactiveColors = isLeftSide and alert.LeftInactiveColor or alert.RightInactiveColor,
        showInactive = alert.ShowAllPlayers ~= false,
        height = alert.BarHeight,
        subgroups = isLeftSide and ParseGroupList(alert.LeftGroups) or rightGroups,
        sortByRole = alert.SortByRole == true,
        backgroundOnly = true,
        hideValue = true,
        previewColumns = previewColumns,
    }
end

function NSI:UpdateUlatekGraspingFangsOverviews(alert)
    alert = alert or GetGraspingFangsAlert()
    if not alert then return end
    self:CreateDebuffOverviewContainers("HARMFUL|!PLAYER|!DISPELLABLE", {isBossAura = true}, 1, 1, GRASPING_FANGS_LEFT, false, true, false, 1, BuildGraspingFangsOverrides(alert, true))
    self:CreateDebuffOverviewContainers("HARMFUL|!PLAYER|!DISPELLABLE", {isBossAura = true}, 1, 1, GRASPING_FANGS_RIGHT, false, true, false, 1, BuildGraspingFangsOverrides(alert, false))
end

function NSI:SetUlatekGraspingFangsOverviewsShown(shown)
    self:SetDebuffOverviewContainersShown(shown, GRASPING_FANGS_LEFT, true)
    self:SetDebuffOverviewContainersShown(shown, GRASPING_FANGS_RIGHT)
end

function NSI:PreviewUlatekGraspingFangsOverviews()
    local alert = GetGraspingFangsAlert()
    if not alert then return end
    self:UpdateUlatekGraspingFangsOverviews(alert)
    self:PreviewDebuffOverviewContainers(nil, nil, nil, nil, GRASPING_FANGS_LEFT, false, true, false, 1, 6, BuildGraspingFangsOverrides(alert, true))
end

local function GetUlatekInterruptNames(self)
    return self.Interrupts and self.Interrupts.myTable or {}
end

local function GetUlatekInterruptFocusedBossUnit()
    for bossIndex = 2, 5 do
        local bossUnit = "boss"..bossIndex
        local isBoss = UnitIsUnit("focus", bossUnit)
        if issecretvalue(isBoss) then return end
        if isBoss and UnitLevel(bossUnit) == 92 then return bossUnit end
    end
end

local function ConsumeUlatekInterruptCastStart(self, unit)
    if UnitLevel(unit) ~= 92 then return false end
    local castStartTime = self.UlatekInterruptCastStarts[unit]
    if not castStartTime then return false end
    self.UlatekInterruptCastStarts[unit] = nil
    if GetTime() - castStartTime > 5 then return false end
    return true
end

local function HideUlatekInterruptDisplay(self)
    if self.UlatekInterruptNameplateBox then
        self.UlatekInterruptNameplateBox:Hide()
    end
end

function NSI:DisplayUlatekInterruptAssignment()
    local interruptSettings = NSRT.InterruptSettings
    local castCount = self.Interrupts.castCount
    local unit = self.Interrupts.myTable[castCount]
    local name = unit and UnitExists(unit) and NSAPI:Shorten(unit, 12, false, "GlobalNickNames", false, false) or ""
    local boxColor = interruptSettings.InterruptDefaultColor
    local textColor = interruptSettings.InterruptDefaultTextColor
    if self:IsMyInterrupt(castCount) then
        boxColor = interruptSettings.InterruptNowColor
        textColor = interruptSettings.InterruptNowTextColor
    elseif self:IsMyInterrupt(castCount == self.Interrupts.max and 1 or castCount + 1) then
        boxColor = interruptSettings.InterruptNextColor
        textColor = interruptSettings.InterruptNextTextColor
    end
    self:DisplayInterruptAssignment(castCount, name, boxColor, textColor)
end

function NSI:UpdateUlatekInterruptDisplay()
    local alert = self.UlatekInterruptAlert
    if not alert then return end
    if not GetUlatekInterruptFocusedBossUnit() then
        HideUlatekInterruptDisplay(self)
        return
    end
    if not self.Interrupts or self.Interrupts.disabled or self.Interrupts.myTrackedID == 0 then
        HideUlatekInterruptDisplay(self)
        return
    end

    local interruptNames = GetUlatekInterruptNames(self)
    local castCount = self.Interrupts and self.Interrupts.castCount or 1
    local currentName = #interruptNames > 0 and interruptNames[castCount] or nil
    local nextName = #interruptNames > 0 and interruptNames[castCount % #interruptNames + 1] or nil
    local interruptSettings = NSRT.InterruptSettings
    local boxSize = alert.BoxSize or 30
    local fontScale = boxSize / 30
    local numberFontSize = alert.NumberFontSize or interruptSettings.NumberFontSize
    local nameFontSize = alert.NameFontSize or interruptSettings.NameFontSize
    local boxColor = interruptSettings.InterruptDefaultColor
    local textColor = interruptSettings.InterruptDefaultTextColor
    if currentName and UnitIsUnit(currentName, "player") then
        boxColor = interruptSettings.InterruptNowColor
        textColor = interruptSettings.InterruptNowTextColor
    elseif nextName and UnitIsUnit(nextName, "player") then
        boxColor = interruptSettings.InterruptNextColor
        textColor = interruptSettings.InterruptNextTextColor
    end
    local displayName = currentName and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or ""
    local boxAnchor, plateAnchor = "BOTTOM", "TOP"
    if alert.NameplateAnchor == "CENTER" then
        boxAnchor, plateAnchor = "CENTER", "CENTER"
    elseif alert.NameplateAnchor == "LEFT" then
        boxAnchor, plateAnchor = "RIGHT", "LEFT"
    elseif alert.NameplateAnchor == "RIGHT" then
        boxAnchor, plateAnchor = "LEFT", "RIGHT"
    elseif alert.NameplateAnchor == "BOTTOM" then
        boxAnchor, plateAnchor = "TOP", "BOTTOM"
    end

    local displays = {}
    local plate = C_NamePlate.GetNamePlateForUnit("focus")
    if plate and not alert.HideNameplateBox then
        if not self.UlatekInterruptNameplateBox then
            self.UlatekInterruptNameplateBox = self:CreateInterruptAssignmentDisplay(UIParent)
            self.UlatekInterruptNameplateBox:SetFrameStrata("HIGH")
            self.UlatekInterruptNameplateBox:SetFrameLevel(1)
        end
        local nameplateBox = self.UlatekInterruptNameplateBox
        nameplateBox:ClearAllPoints()
        nameplateBox:SetPoint(boxAnchor, plate, plateAnchor, alert.NameplateXOffset or 0, alert.NameplateYOffset or 0)
        nameplateBox:SetScale(self:GetInterruptNameplateScale(plate))
        displays[#displays + 1] = nameplateBox
    elseif self.UlatekInterruptNameplateBox then
        self.UlatekInterruptNameplateBox:Hide()
    end

    for _, box in ipairs(displays) do
        box.Background:SetColorTexture(unpack(boxColor))
        box.Number:SetTextColor(unpack(textColor))
        box:SetSize(boxSize, boxSize)
        box.Number:ClearAllPoints()
        box.Number:SetPoint(interruptSettings.NumberAnchor, box, interruptSettings.NumberRelativeTo, interruptSettings.NumberxOffset, interruptSettings.NumberyOffset)
        box.Number:SetFont(self.LSM:Fetch("font", interruptSettings.NumberFont), numberFontSize * fontScale, interruptSettings.NumberFontFlags)
        box.Name:ClearAllPoints()
        box.Name:SetPoint(interruptSettings.NameAnchor, box, interruptSettings.NameRelativeTo, interruptSettings.NamexOffset, interruptSettings.NameyOffset)
        box.Name:SetFont(self.LSM:Fetch("font", interruptSettings.NameFont), nameFontSize * fontScale, interruptSettings.NameFontFlags)
        box.Number:SetText(castCount)
        box.Name:SetText(displayName)
        box:Show()
    end
end

function NSI:PreviewUlatekInterruptDisplay()
    local alert = self.UlatekInterruptAlert or (NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][16] and NSRT.EncounterAlerts[encID][16].InterruptAssignments)
    if not alert then return false end

    self:ReadInterruptNote(1)
    local interruptNames = GetUlatekInterruptNames(self)
    local currentName = interruptNames[1]
    local nextName = interruptNames[2]
    local interruptSettings = NSRT.InterruptSettings
    local boxColor = interruptSettings.InterruptDefaultColor
    local textColor = interruptSettings.InterruptDefaultTextColor
    if currentName and UnitIsUnit(currentName, "player") then
        boxColor = interruptSettings.InterruptNowColor
        textColor = interruptSettings.InterruptNowTextColor
    elseif nextName and UnitIsUnit(nextName, "player") then
        boxColor = interruptSettings.InterruptNextColor
        textColor = interruptSettings.InterruptNextTextColor
    end
    local displayName = currentName and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or NSAPI:Shorten("player", 12, false, "GlobalNickNames", true, false)

    return self:PreviewInterruptDisplay(1, displayName, boxColor, textColor)
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
    for i = 14, 16 do
        self:RemoveEncounterAlert(encID, i, "TankDrag")
    end

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local data = {Version = {versionNumber = 1, [1] = {dur = 10}}, group = "Ula'tek", internalID = "HitKnock", name = "Mother's Wrath", text = "Hit+Knock", DisplayType = "Text", encID = encID, TTS = "Knock", dur = 10, spellID = 1298367, phase = 1,
        textColors = {1, 0, 0, 1}, loadConditions = tankConditions,
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [=[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]=],
        },
        timers = {
            [15] = {14.9, 81.9, 118.9, 377.1, 452.1, 528.1, 617.1, 732.1, 828.1},
            [16] = {27, 96.9, 387.2, 472.1, 540.2},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "Waves", name = "Caustic Wave", text = "Waves", DisplayType = "Text", encID = encID, TTS = "Waves", dur = 5, spellID = 1292403, phase = 1,
        timers = {
            [15] = {48, 100, 416.7, 471.7, 521.7, 566.7},
            [16] = {56, 113, 426.7, 481.6, 531.7, 575.7},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "DragOut", name = "Drag out", text = "Drag out", DisplayType = "Text", encID = encID, TTS = false, dur = 5, phase = 1,
        loadConditions = tankConditions,
        timers = {
            [16] = {178.5},
        },
    }
    self:AddEncounterAlert(data)

    local UlatekDamageAmpTimers = {
        [15] = {135.4, 284.5, 573.5},
        [16] = {145.4, 294.5, 583.6},
    }
    local data = {Version = {versionNumber = 3, [1] = {dur = 15}, [2] = {customIcon = 1299526}, [3] = {name = "Dmg amp in"}}, group = "Ula'tek", internalID = "DamageAmpIn", name = "Dmg amp in", text = "Dmg amp in", customIcon = 1299526, DisplayType = "Text", encID = encID, TTS = false, dur = 15, spellID = 1286860, phase = 1,
        timers = UlatekDamageAmpTimers,
    }
    self:AddEncounterAlert(data)

    local UlatekDamageAmpEndTimers = {
        [15] = {155.4, 304.5, 597},
        [16] = {165.4, 314.5, 603.6},
    }
    local data = {Version = {versionNumber = 2, [1] = {customIcon = 1299526}, [2] = {name = "Dmg amp Timer"}}, group = "Ula'tek", internalID = "DamageAmp", name = "Dmg amp Timer", text = "Dmg amp", customIcon = 1299526, DisplayType = "Bar", encID = encID, TTS = false, dur = 20, spellID = 1299526, phase = 1,
        barColors = {1, 0, 0, 1},
        timers = UlatekDamageAmpEndTimers,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "WrongTarget", name = "Wrong Target", text = "WRONG TARGET", DisplayType = "Text", encID = encID, TTS = false, dur = 20, sticky = 20, phase = 1,
        textColors = {1, 0, 0, 1}, HideTimer = true, isSpecialDisplay = true, BlockCopy = true,
        timers = UlatekDamageAmpTimers,
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {dur = 10}}, group = "Ula'tek", internalID = "PlatformBreak", name = "Circling Prey", text = "Platform Break", DisplayType = "Text", encID = encID, TTS = false, dur = 10, spellID = 1315341, phase = 1,
        timers = {
            [15] = {430.1, 481.2, 542.1},
            [16] = {440.2, 491.2, 552.2},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {dur = 8}}, group = "Ula'tek", internalID = "Debuffs", name = "Serpent's Bite", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1288879, phase = 1,
        timers = {
            [15] = {392.7, 463.7, 500.6, 560.7},
            [16] = {397, 461, 565},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "EggDeadline", name = "Egg Deadline", text = "Egg Deadline", DisplayType = "Text", encID = encID, TTS = false, dur = 8, phase = 1,
        difficulties = {16},
        timers = {
            [16] = {29, 113},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "AddSoak", name = "Add Soak", text = "Add Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1310763, phase = 1,
        difficulties = {16},
        timers = {
            [16] = {38.4, 70.5, 107.8, 140.3, 464.9, 497},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {dur = 8}}, group = "Ula'tek", internalID = "Eggs", name = "Eggs", text = "Eggs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1304012, phase = 1,
        timers = {
            [15] = {82, 319},
            [16] = {82, 319},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {dur = 8}}, group = "Ula'tek", internalID = "Adds", name = "P3 Adds", text = "Adds", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1300751,  phase = 1,
        timers = {
            [15] = {372.2, 402.1, 447.1, 507.2},
            [16] = {382.3, 412.1, 510.2},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "BossSpawn", name = "Boss Spawn", text = "Boss Spawn", DisplayType = "Text", encID = encID, TTS = false, dur = 8, phase = 1,
        difficulties = {16},
        timers = {
            [16] = {284.5},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "PrePot", name = "Pre-Pot", text = "Pre-Pot", DisplayType = "Text", encID = encID, TTS = "Pre-Pot", TTSTimer = 2, dur = 8, spellID = 1295132, phase = 1,
        timers = {
            [16] = {-15},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {enabled = true}}, group = "Ula'tek", internalID = "AutoRelease", name = "Auto Release", text = "Auto Release", customIcon = 20484, DisplayType = "Text", encID = encID, TTS = false, dur = 1, phase = 1,
        difficulties = {15, 16}, enabled = true, BlockCopy = true, NoEdit = true,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "FirstBreak", name = "First Break", text = "First Break", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1311602, phase = 1,
        timers = {
            [16] = {207},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "SecondBreak", name = "Second Break", text = "Second Break", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1311602, phase = 1,
        timers = {
            [16] = {215},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "FirstGate", name = "First Gate", text = "Gate", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 113942, phase = 1,
        timers = {
            [16] = {173},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "SecondGate", name = "Second Gate", text = "Gate", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 113942, phase = 1,
        timers = {
            [16] = {174.5},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "Sweep", name = "Sweep", text = "Sweep", DisplayType = "Text", encID = encID, TTS = false, dur = 5, spellID = 1296301, phase = 1,
        timers = {
            [15] = {38.9, 90.9},
            [16] = {49, 106},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 2, [1] = {dur = 8}, [2] = {DisplayType = "Bar", Ticks = {4.8, 4.8}}}, group = "Ula'tek", internalID = "Soak", name = "Soak", text = "Soak", DisplayType = "Bar", encID = encID, TTS = false, dur = 8, spellID = 1299010, phase = 1,
        Ticks = {4.8},
        timers = {
            [15] = {30.4, 125.6},
            [16] = {43.7, 137.8},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "TransitionSoakFirst", name = "First Soak", text = "First Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 5, spellID = 1299010, phase = 1,
        textColors = {0, 1, 0, 1},
        difficulties = {15},
        timers = {
            [15] = {326.3, 334.5, 341.4},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "TransitionSoakSecond", name = "Second Soak", text = "Second Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 5, spellID = 1299010, phase = 1,
        textColors = {1, 0, 0, 1},
        difficulties = {15},
        timers = {
            [15] = {329.6, 337.3, 344.6},
        },
    }
    self:AddEncounterAlert(data)

    function NSI:PreviewUlatekWaveDirection()
        local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
        local alert = alerts and alerts.WaveDirection
        if not alert then return end

        local choice = WaveDirectionTexts[math.random(#WaveDirectionTexts)]
        ShowUlatekWaveText(self, alert, alert[choice.key] or NSI:Loc(choice.text), alert.dur, nil, true)
    end

    local waveDirectionOptions = {
        {Type = "Label", text = NSI:Loc("Use /yell for left or /raid for Right during the input windows, from 6 seconds before until 6 seconds after each wave and submerge. The second wave combines the submerge and wave inputs."), height = 70},
        {Type = "Button", label = NSI:Loc("Create Macros"), width = 180,
            func = [[return function(NSI)
                local macros = {
                    {name = NSI:Loc("Ula'tek Left"), icon = 450906, message = "/yell ".. NSI:Loc("Left")},
                    {name = NSI:Loc("Ula'tek Right"), icon = 450908, message = "/raid ".. NSI:Loc("Right")},
                }
                for macroIndex, macro in ipairs(macros) do
                    if GetMacroInfo(macro.name) then
                        EditMacro(macro.name, macro.name, macro.icon, macro.message)
                    else
                        CreateMacro(macro.name, macro.icon, macro.message)
                    end
                end
            end]],
            tooltip = {title = NSI:Loc("Create Macros"), desc = NSI:Loc("Creates a yell macro for Left and a raid macro for Right, or updates the existing macros.")}},
        {Type = "Slider", label = NSI:Loc("Duration Seconds"), min = 1, max = 30, step = 1,
            get = [[return function() return NSRT.EncounterAlerts[3492][16].WaveDirection.dur end]],
            set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].WaveDirection.dur = value end]],},
        {Type = "Checkbox", label = NSI:Loc("Enable TTS"),
            get = [[return function() return NSRT.EncounterAlerts[3492][16].WaveDirection.TTS == true end]],
            set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].WaveDirection.TTS = value == true end]],},
    }
    for choiceIndex, choice in ipairs(WaveDirectionTexts) do
        waveDirectionOptions[#waveDirectionOptions + 1] = {
            Type = "TextEntry", label = NSI:Loc(choice.label), inputWidth = 250,
            get = string.format([[return function() return NSRT.EncounterAlerts[3492][16].WaveDirection[%q] or %q end]], choice.key, NSI:Loc(choice.text)),
            set = string.format([[return function(NSI, value) NSRT.EncounterAlerts[3492][16].WaveDirection[%q] = value end]], choice.key),
        }
    end
    local data = {Version = {versionNumber = 1, [1] = {enabled = true, pinned = true, name = "Wave Direction Display"}},group = "Ula'tek", internalID = "WaveDirection", name = "Wave Direction Display", text = "", DisplayType = "Text", encID = encID, TTS = false, dur = 8,
        HideTimer = true, isSpecialDisplay = true, BlockCopy = true, enabled = true, NoEdit = true, pinned = true, Preview = [[return function(self) self:PreviewUlatekWaveDirection() end]],
        extraOptions = waveDirectionOptions,
        timers = {
            [16] = {56, 113},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Ula'tek", internalID = "WaveDirectionPrompt", name = "Wave Direction Input", text = "Input Direction", DisplayType = "Text", encID = encID, TTS = false, dur = 12, phase = 1,
        difficulties = {16}, enabled = false, HideTimer = true, BlockCopy = true, NoEdit = true,
    }
    self:AddEncounterAlert(data)

    local UlatekGraspingFangsPreview = [[return function(self) self:PreviewUlatekGraspingFangsOverviews() end]]
    local graspingFangsOverviewOptions = {
        {Type = "Color", label = "Left Side Background Color",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview local c = a.LeftBackgroundColor or {1, 0, 0, 1} return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.LeftBackgroundColor = {r, g, b, a} end NSI:UpdateUlatekGraspingFangsOverviews() end]],},
        {Type = "Color", label = "Right Side Background Color",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview local c = a.RightBackgroundColor or {0, 0.45, 1, 1} return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.RightBackgroundColor = {r, g, b, a} end NSI:UpdateUlatekGraspingFangsOverviews() end]],},
        {Type = "Color", label = "Left Side Inactive Color",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview local c = a.LeftInactiveColor or {0.32, 0.02, 0.02, 0.85} return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.LeftInactiveColor = {r, g, b, a} end NSI:UpdateUlatekGraspingFangsOverviews() end]],
            tooltip = {title = "Left Side Inactive Color", desc = "Color of the left side's rows while that player does not have the debuff."}},
        {Type = "Color", label = "Right Side Inactive Color",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview local c = a.RightInactiveColor or {0.02, 0.155, 0.32, 0.85} return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.RightInactiveColor = {r, g, b, a} end NSI:UpdateUlatekGraspingFangsOverviews() end]],
            tooltip = {title = "Right Side Inactive Color", desc = "Color of the right side's rows while that player does not have the debuff."}},
        {Type = "Checkbox", label = "Show All Players",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview return a.ShowAllPlayers ~= false end]],
            set = [[return function(NSI, value) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.ShowAllPlayers = value and true or false end NSI:UpdateUlatekGraspingFangsOverviews() end]],
            tooltip = {title = "Show All Players", desc = "Keeps a row up for every player on that side, in the inactive color, and switches it to the regular color while they have the debuff. Turn off to only show players who currently have the debuff."}},
        {Type = "TextEntry", label = "Left Side Groups", inputWidth = 120,
            get = [[return function() return NSRT.EncounterAlerts[3492][16].GraspingFangsOverview.LeftGroups or "1,2,3,4,5,6,7,8" end]],
            set = [[return function(NSI, value) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.LeftGroups = value end NSI:UpdateUlatekGraspingFangsOverviews() end]],
            tooltip = {title = "Left Side Groups", desc = "Raid subgroups shown on the left side, comma separated. Use 1,2 and 3,4 to split by halves, or 1,3,5,7 and 2,4,6,8 for odds and evens."}},
        {Type = "TextEntry", label = "Right Side Groups", inputWidth = 120,
            get = [[return function() return NSRT.EncounterAlerts[3492][16].GraspingFangsOverview.RightGroups or "" end]],
            set = [[return function(NSI, value) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.RightGroups = value end NSI:UpdateUlatekGraspingFangsOverviews() end]],
            tooltip = {title = "Right Side Groups", desc = "Raid subgroups shown on the right side, comma separated. Empty by default, so only the left side is shown. A group left out of both sides is not tracked."}},
        {Type = "Checkbox", label = "Sort by Role",
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview return a.SortByRole == true end]],
            set = [[return function(NSI, value) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.SortByRole = value and true or false end NSI:UpdateUlatekGraspingFangsOverviews() end]],},
        {Type = "Slider", label = "Bar Height", min = 10, max = 100, step = 1,
            get = [[return function() local a = NSRT.EncounterAlerts[3492][16].GraspingFangsOverview return a.BarHeight or NSRT.ReminderSettings.DebuffOverviewSettings.Height end]],
            set = [[return function(NSI, value) for i = 15, 16 do NSRT.EncounterAlerts[3492][i].GraspingFangsOverview.BarHeight = value end NSI:UpdateUlatekGraspingFangsOverviews() end]],},
    }
    local data = {group = "Ula'tek", internalID = "GraspingFangsOverview", name = "Grasping Fangs Overview", text = nil, DisplayType = "Bar", encID = encID, phase = 1, TTS = false, dur = 30,
        Version = {versionNumber = 2, [1] = {LeftBackgroundColor = {1, 0, 0, 1}, RightBackgroundColor = {0, 0.45, 1, 1},
            LeftInactiveColor = {0.32, 0.02, 0.02, 0.85}, RightInactiveColor = {0.02, 0.155, 0.32, 0.85},
            LeftGroups = "1,2", RightGroups = "3,4", SortByRole = true, ShowAllPlayers = true},
            [2] = {dur = 30}},
        spellID = 1311611, id = 0.2, difficulties = {15, 16}, isSpecialDisplay = true, BlockCopy = true, NoEdit = true, Preview = UlatekGraspingFangsPreview, enabled = false,
        LeftBackgroundColor = {1, 0, 0, 1}, RightBackgroundColor = {0, 0.45, 1, 1}, LeftGroups = "1,2", RightGroups = "3,4", SortByRole = true, extraOptions = graspingFangsOverviewOptions,
        LeftInactiveColor = {0.32, 0.02, 0.02, 0.85}, RightInactiveColor = {0.02, 0.155, 0.32, 0.85}, ShowAllPlayers = true,
        timers = {
            [15] = {180},
            [16] = {190},
        },
    }
    self:AddEncounterAlert(data)

    local nameplateAnchorOptions = {
        {label = NSI:Loc("Top"), value = "TOP"},
        {label = NSI:Loc("Center"), value = "CENTER"},
        {label = NSI:Loc("Left"), value = "LEFT"},
        {label = NSI:Loc("Right"), value = "RIGHT"},
        {label = NSI:Loc("Bottom"), value = "BOTTOM"},
    }
    local data = {Version = {versionNumber = 1, [1] = {group = "Ula'tek"}}, group = "Ula'tek", internalID = "InterruptAssignments", name = "Interrupt Assignments", text = "Interrupts", customIcon = 6552, DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 1, Preview = [[return function(NSI)
        if NSI:PreviewUlatekInterruptDisplay() then
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT:|r the live display uses the global Interrupt Display settings during this encounter."))
        end
    end]],
        difficulties = {16}, enabled = true, pinned = true, BlockCopy = true, NoEdit = true, BoxSize = 30, NumberFontSize = 12, NameFontSize = 12,
        NameplateAnchor = "TOP", NameplateXOffset = 0, NameplateYOffset = 0, HideNameplateBox = false,
        extraOptions = {
            {Type = "Label", text = NSI:Loc("The Interrupt display will be displayed for the add that you focused. The order of lines in the interrupt note does not matter since it's not assigned to an actual boss unit but just to whatever you focus. Use raidmarker to ensure that people are focusing the same add."), height = 60},
            {Type = "Slider", label = NSI:Loc("Number Font Size"), min = 8, max = 40, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.NumberFontSize or 12 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.NumberFontSize = value NSI:UpdateUlatekInterruptDisplay() end]],
            },
            {Type = "Slider", label = NSI:Loc("Name Font Size"), min = 8, max = 40, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameFontSize or 12 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameFontSize = value NSI:UpdateUlatekInterruptDisplay() end]],
            },
            {Type = "Slider", label = NSI:Loc("Box Size"), min = 30, max = 150, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.BoxSize or 30 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.BoxSize = value NSI:UpdateUlatekInterruptDisplay() end]],
            },
            {Type = "Dropdown", label = NSI:Loc("Nameplate Anchor"),
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateAnchor or "TOP" end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateAnchor = value NSI:UpdateUlatekInterruptDisplay() end]],
                values = nameplateAnchorOptions,
            },
            {Type = "Slider", label = NSI:Loc("Nameplate X Offset"), min = -200, max = 200, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateXOffset or 0 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateXOffset = value NSI:UpdateUlatekInterruptDisplay() end]],
            },
            {Type = "Slider", label = NSI:Loc("Nameplate Y Offset"), min = -200, max = 200, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateYOffset or 0 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.NameplateYOffset = value NSI:UpdateUlatekInterruptDisplay() end]],
            },
            {Type = "Checkbox", label = NSI:Loc("Hide nameplate box"),
                get = [[return function() return NSRT.EncounterAlerts[3492][16].InterruptAssignments.HideNameplateBox or false end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].InterruptAssignments.HideNameplateBox = value NSI:UpdateUlatekInterruptDisplay() end]],
                tooltip = {title = NSI:Loc("Hide nameplate box"), desc = NSI:Loc("Hide the nameplate box while keeping the static box visible.")},
            },
        },
    }
    self:AddEncounterAlert(data)

    self:RemoveEncounterAlert(encID, 16, "TransitionSoakFirst")
    self:RemoveEncounterAlert(encID, 16, "TransitionSoakSecond")
    self:RemoveEncounterAlert(encID, 16, "WaveLines")
    self:RemoveEncounterAlert(encID, 16, "TransitionPatternArrow")

    local transitionSoakDescription = [[Use the following note format to assign players to one of the 3 soaking groups:
transitionStart
Reloe Senfi Ponky
Impy Liebre Gladrien
Hori Shiru Robin
transitionEnd
There are 3 possible patterns. To determine the correct pattern, one player (who must either be raidleader or have assist) creates the 3 macros at the bottom and presses the corresponding macro for the first appearing Slam. From there on assignments will happen automatically.
From the following screenshot Group1 is soaking the 3 orange-marked positions, Group2 the purple-marked positions, and Group3 the red-marked positions.
For one of the patterns all assigned soaks are shifted counter-clockwise by 1]]
    local transitionSoakOptions = {
        {Type = "Custom", build = function(parent, width, name)
            local label = NSI.UI.Components.CreateLabel(parent, NSI:Loc(transitionSoakDescription), width, 1, name)
            label:SetLocaleKey(transitionSoakDescription)
            label.label:ClearAllPoints()
            label.label:SetPoint("TOPLEFT", label.frame)
            label.label:SetPoint("TOPRIGHT", label.frame)
            label.label:SetJustifyV("TOP")
            local height = 245
            label:SetSize(width, height)
            return label, height
        end},
        {Type = "Checkbox", label = NSI:Loc("Show all Soak timers"),
            get = [[return function() return NSRT.EncounterAlerts[3492][16].TransitionPatternSoaks.ShowAllSoakTimers == true end]],
            set = [[return function(NSI, value) NSRT.EncounterAlerts[3492][16].TransitionPatternSoaks.ShowAllSoakTimers = value == true end]],
        },
        {Type = "Link", label = NSI:Loc("Copy Group Assignment Image Link"), url = "https://i.imgur.com/kHYHnkv.png", width = 250,
            tooltip = {title = NSI:Loc("Copy Group Assignment Image Link"), desc = "https://i.imgur.com/kHYHnkv.png"}},
        {Type = "Button", label = NSI:Loc("Create Macros"), width = 180,
            func = [[return function(NSI)
                local macros = {
                    {name = NSI:Loc("Ula'tek Pattern Yell"), icon = 137007, message = NSI:Loc("/yell X")},
                    {name = NSI:Loc("Ula'tek Pattern Raid"), icon = 137001, message = NSI:Loc("/raid Star")},
                    {name = NSI:Loc("Ula'tek Pattern Warning"), icon = 137004, message = NSI:Loc("/rw Triangle")},
                }
                for _, macro in ipairs(macros) do
                    if GetMacroInfo(macro.name) then
                        EditMacro(macro.name, macro.name, macro.icon, macro.message)
                    else
                        CreateMacro(macro.name, macro.icon, macro.message)
                    end
                end
            end]],
            tooltip = {title = NSI:Loc("Create Macros"), desc = NSI:Loc("Creates the three chat macros used to select Ula'tek's transition pattern.")}},
    }
    local data = {group = "Ula'tek", internalID = "TransitionPatternSoaks", name = "Transition Soaks", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1299010,
        difficulties = {16}, enabled = true, pinned = true, BlockCopy = true, ShowAllSoakTimers = false, Preview = [[return function(NSI) NSI:PreviewUlatekTransitionSoak() end]], extraOptions = transitionSoakOptions,
    }
    self:AddEncounterAlert(data)

end

local function HideUlatekWrongTarget(self)
    local info = self.UlatekWrongTargetInfo
    if not info then return end
    self:HideReminder(info, self.UlatekWrongTargetFrame)
    self.UlatekWrongTargetInfo = nil
    self.UlatekWrongTargetFrame = nil
end

NSI.EncounterAlertStart[encID] = function(self, id, isPreview)
    id = id or self:DifficultyCheck({15, 16})
    local diffData = self:GetEncounterAlertsForDifficulty(encID, id)
    local overviewAlert = diffData and diffData.GraspingFangsOverview
    local wrongTargetAlert = diffData and diffData.WrongTarget
    local waveDirectionAlert = diffData and diffData.WaveDirection
    local waveDirectionPromptAlert = diffData and diffData.WaveDirectionPrompt
    local wavesAlert = diffData and diffData.Waves
    local transitionSoakAlert = diffData and diffData.TransitionPatternSoaks

    StopUlatekTransition(self)
    if isPreview then return end
    if self.UlatekP3GlowTimer then self.UlatekP3GlowTimer:Cancel() end
    StopUlatekTimerTracking(self)
    self.UlatekEncounterStartTime = GetTime()
    self:DeactivateBuiltinAuraGlow(p3WavesSoakGlowKey)
    self.UlatekP3GlowTimer = ScheduleUlatekTimer(self, 400, function()
        self.UlatekP3GlowTimer = nil
        if self.EncounterID == encID then self:ActivateBuiltinAuraGlow(p3WavesSoakGlowKey) end
    end)
    if id == 16 then
        self:EncounterFunction("UlatekEarlyTransition", function(frame, event, info)
            if self.EncounterID ~= encID then return end
            local expectedTime
            if event == "UNIT_SPELLCAST_CHANNEL_STOP" and info == "boss1" then
                expectedTime = 165.5
            elseif event == "ENCOUNTER_WARNING" and info.duration == 3.5 and info.severity == 1 then
                expectedTime = 319.23
            else
                return
            end
            self:EncounterRegister("UlatekEarlyTransition", event, false)
            local now = GetTime()
            -- The second transition is already earlier by the first transition's offset.
            expectedTime = self.UlatekEncounterStartTime + expectedTime + self.UlatekTimerOffset
            if now > expectedTime - 0.5 then return end
            local offset = now - expectedTime
            self:DelayAllReminders(offset)
            self.UlatekTimerOffset = self.UlatekTimerOffset + offset
            if self.UlatekWrongTargetEndTime then
                self.UlatekWrongTargetEndTime = self.UlatekWrongTargetEndTime + offset
            end
            for entry in pairs(self.UlatekScheduledTimers) do
                entry.timer:Cancel()
                entry.expires = entry.expires + offset
                entry.timer = C_Timer.NewTimer(math.max(entry.expires - now, 0), entry.callback)
            end
        end)
        ScheduleUlatekTimer(self, 145.5, function()
            self:EncounterRegister("UlatekEarlyTransition", "UNIT_SPELLCAST_CHANNEL_STOP", true, "boss1")
        end)
        ScheduleUlatekTimer(self, 166, function()
            self:EncounterRegister("UlatekEarlyTransition", "UNIT_SPELLCAST_CHANNEL_STOP", false)
        end)
        ScheduleUlatekTimer(self, 290, function()
            self:EncounterRegister("UlatekEarlyTransition", "ENCOUNTER_WARNING", true)
        end)
        ScheduleUlatekTimer(self, 319.73, function()
            self:EncounterRegister("UlatekEarlyTransition", "ENCOUNTER_WARNING", false)
        end)
    end
    if transitionSoakAlert and transitionSoakAlert.enabled and self:EvaluateLoad(transitionSoakAlert) then
        self.UlatekTransitionTimers = {}
        self:EncounterFunction("UlatekTransitionPattern", function(_, event)
            if not self.UlatekTransitionListening then return end
            local pattern = transitionPatterns[event]
            if not pattern then return end

            self.UlatekTransitionListening = false
            self:EncounterRegister("UlatekTransitionPattern", {"CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"}, false)
            local assignedGroups = GetUlatekTransitionAssignments()
            local assignments = {}
            for group, markers in ipairs(transitionGroupMarkers[event]) do
                if assignedGroups[group] then
                    for _, marker in ipairs(markers) do
                        assignments[marker] = true
                    end
                end
            end
            local now = GetTime()
            local assignedSoaks = {}
            for index, marker in ipairs(pattern) do
                if assignments[marker] then
                    local remaining = transitionSoakTimes[index] + self.UlatekTimerOffset - (now - self.UlatekEncounterStartTime)
                    if remaining > 0 then
                        assignedSoaks[#assignedSoaks + 1] = {marker = marker, remaining = remaining}
                        if transitionSoakAlert.enabled and self:EvaluateLoad(transitionSoakAlert) then
                            local reminderMarker = marker
                            local soakTime = transitionSoakTimes[index]
                            local reminderRemaining = remaining
                            local reminderDelay = 0
                            if not transitionSoakAlert.ShowAllSoakTimers then
                                reminderDelay = math.max(0, reminderRemaining - transitionSoakAlert.dur)
                                local previousSoak = assignedSoaks[#assignedSoaks - 1]
                                if previousSoak then
                                    reminderDelay = math.min(reminderDelay, previousSoak.remaining)
                                end
                            end
                            self.UlatekTransitionTimers[#self.UlatekTransitionTimers + 1] = ScheduleUlatekTimer(self, reminderDelay, function()
                                if self.EncounterID ~= encID or not transitionSoakAlert.enabled or not self:EvaluateLoad(transitionSoakAlert) then return end
                                local reminderDuration = self.UlatekEncounterStartTime + soakTime + self.UlatekTimerOffset - GetTime()
                                if reminderDuration <= 0 then return end
                                local alert = CopyTable(transitionSoakAlert)
                                alert.text = (alert.text or "").." {rt"..reminderMarker.."}"
                                alert.dur = reminderDuration
                                alert.time = reminderDuration
                                alert.phase = self.Phase
                                local info = self:CreateReminder(alert)
                                if info then self:DisplayReminder(info) end
                            end)
                        end
                    end
                end
            end
        end)
        self.UlatekTransitionTimers[#self.UlatekTransitionTimers + 1] = ScheduleUlatekTimer(self, 325, function()
            if self.EncounterID ~= encID then return end
            self.UlatekTransitionListening = true
            self:EncounterRegister("UlatekTransitionPattern", {"CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"}, true)
        end)
        self.UlatekTransitionTimers[#self.UlatekTransitionTimers + 1] = ScheduleUlatekTimer(self, 340, function()
            if self.EncounterID ~= encID then return end
            self.UlatekTransitionListening = false
            self:EncounterRegister("UlatekTransitionPattern", {"CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"}, false)
        end)
    end

    if self.UlatekGraspingFangsTimers then
        for _, timer in ipairs(self.UlatekGraspingFangsTimers) do timer:Cancel() end
        self.UlatekGraspingFangsTimers = nil
    end

    if overviewAlert and overviewAlert.enabled and self:EvaluateLoad(overviewAlert) then
        self:UpdateUlatekGraspingFangsOverviews(overviewAlert)
        self.UlatekGraspingFangsTimers = {}
        for _, applyTime in ipairs(overviewAlert.timers or {}) do
            self.UlatekGraspingFangsTimers[#self.UlatekGraspingFangsTimers + 1] = ScheduleUlatekTimer(self, applyTime, function()
                if self.EncounterID == encID then self:SetUlatekGraspingFangsOverviewsShown(true) end
            end)
            self.UlatekGraspingFangsTimers[#self.UlatekGraspingFangsTimers + 1] = ScheduleUlatekTimer(self, applyTime + (overviewAlert.dur or 40), function()
                if self.EncounterID == encID then self:SetUlatekGraspingFangsOverviewsShown(false) end
            end)
        end
    else
        self:SetUlatekGraspingFangsOverviewsShown(false)
    end

    StopUlatekWaveDirection(self)
    local waveDirectionActive = waveDirectionAlert and waveDirectionAlert.enabled and self:EvaluateLoad(waveDirectionAlert)
    local waveDirectionPromptActive = waveDirectionPromptAlert and waveDirectionPromptAlert.enabled and self:EvaluateLoad(waveDirectionPromptAlert)
    if (waveDirectionActive or waveDirectionPromptActive) and wavesAlert then
        self:EncounterFunction("UlatekWaveDirection", function(frame, event)
            local window = self.UlatekWaveDirectionWindow
            if not window then return end
            HideUlatekWaveText(self, "UlatekWaveDirectionPrompt")
            local direction = event == "CHAT_MSG_YELL" and "Left" or "Right"
            if window == "Submerge" then
                self.UlatekSubmergeDirection = direction
                return
            end
            if not waveDirectionActive then return end
            local textKey
            if window == "FirstWave" then
                textKey = "FirstWave"..direction
            elseif self.UlatekSubmergeDirection then
                textKey = "SecondWave"..self.UlatekSubmergeDirection..direction
            else
                return
            end
            local text = waveDirectionAlert[textKey] or (direction == "Left" and NSI:Loc("< Left + Dodge") or NSI:Loc("Right > + Dodge"))
            ShowUlatekWaveText(self, waveDirectionAlert, text, waveDirectionAlert.dur, "UlatekWaveDirectionDisplay")
        end)
        self.UlatekWaveDirectionTimers = {}
        local windows = {
            {name = "FirstWave", time = wavesAlert.timers[1]},
            {name = "Submerge", time = 79.4},
            {name = "SecondWave", time = wavesAlert.timers[2]},
        }
        for windowIndex, window in ipairs(windows) do
            self.UlatekWaveDirectionTimers[#self.UlatekWaveDirectionTimers + 1] = ScheduleUlatekTimer(self, window.time - 6, function()
                if self.EncounterID ~= encID then return end
                self.UlatekWaveDirectionWindow = window.name
                self:EncounterRegister("UlatekWaveDirection", WaveDirectionEvents, true)
                if waveDirectionPromptActive then
                    ShowUlatekWaveText(self, waveDirectionPromptAlert, waveDirectionPromptAlert.text, 12, "UlatekWaveDirectionPrompt")
                end
            end)
            self.UlatekWaveDirectionTimers[#self.UlatekWaveDirectionTimers + 1] = ScheduleUlatekTimer(self, window.time + 6, function()
                if self.EncounterID ~= encID then return end
                self.UlatekWaveDirectionWindow = nil
                self:EncounterRegister("UlatekWaveDirection", WaveDirectionEvents, false)
                HideUlatekWaveText(self, "UlatekWaveDirectionPrompt")
            end)
        end
    end

    local interruptAlert = diffData and diffData.InterruptAssignments
    local interruptAlertActive = interruptAlert and interruptAlert.enabled and self:EvaluateLoad(interruptAlert)
    self.UlatekInterruptAlert = interruptAlert
    if self.UlatekInterruptResetTimer then
        self.UlatekInterruptResetTimer:Cancel()
        self.UlatekInterruptResetTimer = nil
    end
    if interruptAlertActive then
        self:ReadInterruptNote(1)
        self:ResetInterrupts()
        self:HideInterruptBar()
        self.UlatekInterruptBossCounts = {boss2 = 1, boss3 = 1, boss4 = 1, boss5 = 1}
        self.UlatekInterruptCastStarts = {}
        self.UlatekInterruptFocusedBossUnit = nil
        self.UlatekInterruptTrackingEnabled = false
        self:EncounterRegister("UlatekInterruptFocus", "PLAYER_FOCUS_CHANGED", true)
        self:EncounterRegister("UlatekInterruptFocus", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, true, "focus")
        self:EncounterRegister("UlatekInterruptBossCounts", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, true, {"boss2", "boss3", "boss4", "boss5"})
        self:EncounterFunction("UlatekInterruptFocus", function(_, event, unit)
            if not self.UlatekInterruptTrackingEnabled then return end
            if event == "PLAYER_FOCUS_CHANGED" then
                self.UlatekInterruptFocusedBossUnit = GetUlatekInterruptFocusedBossUnit()
                self:ResetInterrupts()
                if self.UlatekInterruptFocusedBossUnit then
                    self.Interrupts.castCount = self.UlatekInterruptBossCounts[self.UlatekInterruptFocusedBossUnit]
                    self:DisplayUlatekInterruptAssignment()
                end
                self:UpdateUlatekInterruptDisplay()
            elseif event == "UNIT_SPELLCAST_START" and unit == "focus" then
                if self.UlatekInterruptFocusedBossUnit and UnitLevel(unit) == 92 then
                    self.UlatekInterruptCastStarts[self.UlatekInterruptFocusedBossUnit] = GetTime()
                    self:UpdateUlatekInterruptDisplay()
                end
            elseif event == "UNIT_SPELLCAST_STOP" and unit == "focus" and self.UlatekInterruptFocusedBossUnit then
                self.UlatekInterruptCastStarts[self.UlatekInterruptFocusedBossUnit] = nil
            elseif event == "UNIT_SPELLCAST_INTERRUPTED" and unit == "focus" and self.UlatekInterruptFocusedBossUnit
                and ConsumeUlatekInterruptCastStart(self, self.UlatekInterruptFocusedBossUnit) then
                self.Interrupts.castCount = self.Interrupts.castCount + 1
                if self.Interrupts.castCount > self.Interrupts.max then
                    self.Interrupts.castCount = 1
                end
                self:HideInterruptBar()
                self.UlatekInterruptBossCounts[self.UlatekInterruptFocusedBossUnit] = self.Interrupts.castCount
                self:DisplayUlatekInterruptAssignment()
                self:UpdateUlatekInterruptDisplay()
            end
        end)
        self:EncounterFunction("UlatekInterruptBossCounts", function(_, event, unit)
            if not self.UlatekInterruptTrackingEnabled or unit == self.UlatekInterruptFocusedBossUnit then return end
            if event == "UNIT_SPELLCAST_START" then
                if UnitLevel(unit) == 92 then
                    self.UlatekInterruptCastStarts[unit] = GetTime()
                end
                return
            end
            if event == "UNIT_SPELLCAST_STOP" then
                self.UlatekInterruptCastStarts[unit] = nil
                return
            end
            if not ConsumeUlatekInterruptCastStart(self, unit) then return end
            local castCount = self.UlatekInterruptBossCounts[unit] + 1
            if castCount > self.Interrupts.max then
                castCount = 1
            end
            self.UlatekInterruptBossCounts[unit] = castCount
        end)
        self.UlatekInterruptResetTimer = ScheduleUlatekTimer(self, 240, function()
            if self.EncounterID ~= encID then return end
            self.UlatekInterruptBossCounts = {boss2 = 1, boss3 = 1, boss4 = 1, boss5 = 1}
            self.UlatekInterruptCastStarts = {}
            self.UlatekInterruptTrackingEnabled = true
            self:ResetInterrupts()
            self.UlatekInterruptFocusedBossUnit = GetUlatekInterruptFocusedBossUnit()
            HideUlatekInterruptDisplay(self)
            if self.UlatekInterruptFocusedBossUnit then
                self.Interrupts.castCount = self.UlatekInterruptBossCounts[self.UlatekInterruptFocusedBossUnit]
                self:DisplayUlatekInterruptAssignment()
            end
        end)
        self:UpdateUlatekInterruptDisplay()
    else
        self:EncounterRegister("UlatekInterruptFocus", "PLAYER_FOCUS_CHANGED", false)
        self:EncounterRegister("UlatekInterruptFocus", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, false)
        self:EncounterRegister("UlatekInterruptBossCounts", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, false)
        HideUlatekInterruptDisplay(self)
    end

    if not wrongTargetAlert or not wrongTargetAlert.enabled or not self:EvaluateLoad(wrongTargetAlert) then return end

    if self.UlatekWrongTargetTimers then
        for _, timer in ipairs(self.UlatekWrongTargetTimers) do timer:Cancel() end
        self.UlatekWrongTargetTimers = nil
    end
    self.UlatekWrongTargetEndTime = nil
    self:EncounterRegister("UlatekWrongTarget", "PLAYER_TARGET_CHANGED", false)

    local UpdateWrongTarget = function()
        if not self.UlatekWrongTargetEndTime or GetTime() >= self.UlatekWrongTargetEndTime then
            HideUlatekWrongTarget(self)
            return
        end

        local targetExists = UnitExists("target")
        if issecretvalue(targetExists) or not targetExists then
            HideUlatekWrongTarget(self)
            return
        end

        local isBossTarget = UnitIsUnit("target", "boss2")
        if issecretvalue(isBossTarget) then return end
        if isBossTarget then
            HideUlatekWrongTarget(self)
            return
        end

        if self.UlatekWrongTargetInfo then return end
        local remainingDuration = self.UlatekWrongTargetEndTime - GetTime()
        local info = self:CreateReminder({
            internalID = "WrongTarget",
            text = wrongTargetAlert.text,
            DisplayType = wrongTargetAlert.DisplayType,
            textColors = wrongTargetAlert.textColors,
            dur = remainingDuration,
            time = remainingDuration,
            encID = encID,
            phase = self.Phase,
            HideTimer = true,
            sticky = wrongTargetAlert.sticky,
            TTS = false,
            IsAlert = true,
            ReloeReminder = true,
        })
        self.UlatekWrongTargetInfo = info
        self.UlatekWrongTargetFrame = self:DisplayReminder(info)
    end

    self:EncounterFunction("UlatekWrongTarget", UpdateWrongTarget)
    self:EncounterRegister("UlatekWrongTarget", "PLAYER_TARGET_CHANGED", true)
    self.UlatekWrongTargetTimers = {}
    for _, ampTime in ipairs(wrongTargetAlert.timers or {}) do
        self.UlatekWrongTargetTimers[#self.UlatekWrongTargetTimers + 1] = ScheduleUlatekTimer(self, ampTime, function()
            if self.EncounterID ~= encID then return end
            self.UlatekWrongTargetEndTime = GetTime() + (wrongTargetAlert.dur or 20)
            HideUlatekWrongTarget(self)
            UpdateWrongTarget()
        end)
        self.UlatekWrongTargetTimers[#self.UlatekWrongTargetTimers + 1] = ScheduleUlatekTimer(self, ampTime + (wrongTargetAlert.dur or 20), function()
            if self.EncounterID ~= encID then return end
            self.UlatekWrongTargetEndTime = nil
            UpdateWrongTarget()
        end)
    end
end

NSI.EncounterAlertStop[encID] = function(self)
    if self.UlatekP3GlowTimer then
        self.UlatekP3GlowTimer:Cancel()
        self.UlatekP3GlowTimer = nil
    end
    self:DeactivateBuiltinAuraGlow(p3WavesSoakGlowKey)
    StopUlatekTimerTracking(self)
    local difficulty = self:DifficultyCheck({15, 16})
    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficulty)
    local autoReleaseAlert = alerts and alerts.AutoRelease
    if autoReleaseAlert and autoReleaseAlert.enabled and self:EvaluateLoad(autoReleaseAlert) then
        C_Timer.After(0.5, function()
            RepopMe()
        end)
    end
    StopUlatekWaveDirection(self)
    StopUlatekTransition(self)
    self.UlatekInterruptAlert = nil
    self.UlatekInterruptTrackingEnabled = false
    self.UlatekInterruptFocusedBossUnit = nil
    self.UlatekInterruptBossCounts = nil
    self.UlatekInterruptCastStarts = nil
    if self.UlatekInterruptResetTimer then
        self.UlatekInterruptResetTimer:Cancel()
        self.UlatekInterruptResetTimer = nil
    end
    self:EncounterRegister("UlatekInterruptFocus", "PLAYER_FOCUS_CHANGED", false)
    self:EncounterRegister("UlatekInterruptFocus", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, false)
    self:EncounterRegister("UlatekInterruptBossCounts", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP"}, false)
    if self.Interrupts then
        self:ResetInterrupts()
    end
    HideUlatekInterruptDisplay(self)
    if self.UlatekGraspingFangsTimers then
        for _, timer in ipairs(self.UlatekGraspingFangsTimers) do timer:Cancel() end
        self.UlatekGraspingFangsTimers = nil
    end
    self:SetUlatekGraspingFangsOverviewsShown(false)
    if self.UlatekWrongTargetTimers then
        for _, timer in ipairs(self.UlatekWrongTargetTimers) do timer:Cancel() end
        self.UlatekWrongTargetTimers = nil
    end
    self:EncounterRegister("UlatekWrongTarget", "PLAYER_TARGET_CHANGED", false)
    self.UlatekWrongTargetEndTime = nil
    HideUlatekWrongTarget(self)
end
