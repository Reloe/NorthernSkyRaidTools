-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3541

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 963570510 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1305273, sound = "Orb"}, -- Writhing Madness
    {spellID = 1305273, sound = "Orb", eventType = "stackGain"}, -- Writhing Madness
}})

local LineTimes = {
    [15] = {[1] = {101.0, 201.0}},
    [16] = {[1] = {96.6, 196.8}, [2] = {20.7, 54.7, 83.9}},
}
local FirstCrushTimes = {
    [15] = {[1] = {21.5, 26.2, 31.0, 35.7, 121.5, 126.2, 131.0, 135.7}},
    [16] = {[1] = {21.5, 24.5, 29.2, 32.2, 37.0, 40.0, 121.8, 124.8, 129.5, 132.5, 137.3, 140.3}},
}
local SecondCrushTimes = {
    [15] = {[1] = {61.5, 66.2, 71.0, 75.7, 161.5, 166.2, 171.0, 175.7}},
    [16] = {[1] = {61.9, 64.9, 69.6, 72.6, 77.4, 80.4, 162.1, 165.1, 169.9, 172.9, 177.6, 180.7}},
}
local SlamDirectionEvents = {"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_YELL"}
local SlamTimerAlerts = {FirstTankSoak = true, SecondTankSoak = true, TankSoak = true}
local SlamDuration = 4
local P2SlamDuration = 6
local FirstAssaultImpact = 14.5
local AssaultInterval = 7

NSI.EncounterPreviewTimings[encID] = function(difficultyID, loaded)
    if not LineTimes[difficultyID] then return end
    local phaseTwo = difficultyID == 16 and 182.26 or 160.96
    local targeted = {LineTimes[difficultyID][1][1]}
    for index, time in ipairs(LineTimes[difficultyID][2] or {}) do targeted[#targeted+1] = phaseTwo + time end
    local directions = {}
    for key in pairs(SlamTimerAlerts) do
        local alert = loaded[key]
        if alert and alert.phaseTimers then
            for phase, times in pairs(alert.phaseTimers) do
                for index, time in ipairs(times) do
                    if phase == 2 or time < phaseTwo then
                        directions[#directions+1] = phase == 2 and phaseTwo + time or time
                    end
                end
            end
        end
    end
    table.sort(directions)
    return {
        phases = {[2] = phaseTwo},
        alerts = {LinesTargeted = targeted, SlamDirection = directions},
    }
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local function AddSoak(data, groups)
        local timers = data.phaseTimers
        data.phaseTimers = {[15] = timers[15]}
        self:AddEncounterAlert(data)

        data.phaseTimers = {[16] = timers[16]}
        data.loadConditions = {Groups = groups}
        if not SlamTimerAlerts[data.internalID] then
            data.text = "Soak"
            data.textKey = "Soak"
            data.textColors = {0, 1, 0, 1}
        end
        self:AddEncounterAlert(data)
    end

    AddSoak({group = "Keth'rezar", internalID = "FirstSoak", name = "Abyssal Domain (First Soak)", text = "First Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 10, spellID = 1306631,
        textColors = {0, 1, 0, 1},
        phaseTimers = {
            [15] = {[1] = {17.0, 117.0}},
            [16] = {[1] = {17.0, 117.0}},
        },
    }, {[1] = true, [2] = true})

    AddSoak({group = "Keth'rezar", internalID = "SecondSoak", name = "Abyssal Domain (Second Soak)", text = "Second Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 10, spellID = 1306631,
        textColors = {1, 0, 0, 1},
        phaseTimers = {
            [15] = {[1] = {57.0, 157.0}},
            [16] = {[1] = {57.0, 157.0}},
        },
    }, {[3] = true, [4] = true})

    AddSoak({group = "Keth'rezar", internalID = "FirstTankSoak", name = "Abyssal Domain (First Tank-Soak)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = SlamDuration, spellID = 1325041,
        phaseTimers = FirstCrushTimes,
    }, {[1] = true, [2] = true})

    AddSoak({group = "Keth'rezar", internalID = "SecondTankSoak", name = "Abyssal Domain (Second Tank-Soak)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = SlamDuration, spellID = 1325041,
        phaseTimers = SecondCrushTimes,
    }, {[3] = true, [4] = true})

    self:AddEncounterAlert({group = "Keth'rezar", internalID = "AddSpawns", name = "Phantasmal Echoes", text = "Add Spawns", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308191,
        phaseTimers = {
            [15] = {[1] = {85.0, 185.0}},
            [16] = {[1] = {85.0, 185.0}, [2] = {8.0, 42.5, 70.5}},
        },
    })

    self:AddEncounterAlert({group = "Keth'rezar", internalID = "Lines", name = "Phantasmal Oblivion", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 10, spellID = 1308484,
        phaseTimers = LineTimes,
    })

    self:AddEncounterAlert({group = "Keth'rezar", internalID = "LinesTargeted", name = "Phantasmal Oblivion (Targeted)", text = "Targeted", DisplayType = "Text", encID = encID, TTS = true, dur = 10, spellID = 1308484,
        difficulties = {15, 16}, phases = {1, 2}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = "Keth'rezar", internalID = "TankSoak", name = "Abyssal Assault (P2)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = P2SlamDuration, spellID = 1309589,
        phaseTimers = {
            [15] = {[2] = {14.5, 28.6, 35.5, 49.7, 56.5, 70.7, 77.5, 91.7, 98.5, 112.7, 119.5}},
            [16] = {[2] = {14.5, 21.5, 28.5, 35.5, 42.5, 49.5, 56.5, 63.5, 70.5, 77.5, 84.5, 91.5, 98.5}},
        },
    })

    self:AddEncounterAlert({group = "Keth'rezar", internalID = "SlamDirection", name = "Slam Direction", text = "Left", DisplayType = "Text", encID = encID, TTS = true, dur = SlamDuration, spellID = 1325041,
        difficulties = {15, 16}, phases = {1, 2}, isSpecialDisplay = true, BlockCopy = true, NoEdit = true,
        loadConditions = {Roles = {HEALER = true, DAMAGER = true}}, ShowOppositeDirection = false, DirectionTTS = true,
        extraOptions = {
            {Type = "Label", text = self:Loc("Use Create Macros, then call /raid for Left or /yell for Right within 4 seconds of a slam. Direction only shows for enabled slam timers. Show Opposite Direction flips the call for you."), height = 65},
            {Type = "Label", text = self:Loc("On Mythic in Phase 1, call only the first slam of each pair. The alert shows the opposite direction for the second slam automatically."), height = 45},
            {Type = "Checkbox", label = self:Loc("Enable TTS"),
                get = [[return function(NSI)
                    for difficultyID = 16, 15, -1 do
                        local alerts = NSI:GetEncounterAlertsForDifficulty(3541, difficultyID)
                        local alert = alerts and alerts.SlamDirection
                        if alert then return alert.DirectionTTS ~= false end
                    end
                    return true
                end]],
                set = [[return function(NSI, value)
                    for difficultyID = 15, 16 do
                        local alerts = NSI:GetEncounterAlertsForDifficulty(3541, difficultyID)
                        local alert = alerts and alerts.SlamDirection
                        if alert then alert.DirectionTTS = value == true end
                    end
                end]],
            },
            {Type = "Checkbox", label = self:Loc("Show Opposite Direction"),
                get = [[return function(NSI)
                    for difficultyID = 16, 15, -1 do
                        local alerts = NSI:GetEncounterAlertsForDifficulty(3541, difficultyID)
                        local alert = alerts and alerts.SlamDirection
                        if alert then return alert.ShowOppositeDirection == true end
                    end
                    return false
                end]],
                set = [[return function(NSI, value)
                    for difficultyID = 15, 16 do
                        local alerts = NSI:GetEncounterAlertsForDifficulty(3541, difficultyID)
                        local alert = alerts and alerts.SlamDirection
                        if alert then alert.ShowOppositeDirection = value == true end
                    end
                end]],
            },
            {Type = "Button", label = self:Loc("Create Macros"), width = 180, func = [[return function(NSI)
                if InCombatLockdown() then return end
                local macros = {
                    {name = NSI:Loc("Keth'rezar Left"), icon = 450906, body = "/raid "..NSI:Loc("Left")},
                    {name = NSI:Loc("Keth'rezar Right"), icon = 450908, body = "/yell "..NSI:Loc("Right")},
                }
                for macroIndex, macro in ipairs(macros) do
                    if GetMacroInfo(macro.name) then
                        EditMacro(macro.name, macro.name, macro.icon, macro.body)
                    else
                        CreateMacro(macro.name, macro.icon, macro.body)
                    end
                end
            end]]},
        },
    })
end

NSI.EncounterAlertStart[encID] = function(self)
    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then return end
    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
    if not alerts then return end

    local directionAlert = alerts.SlamDirection
    if directionAlert and directionAlert.enabled and self:EvaluateLoad(directionAlert) then
        local crushBatches = {
            {alertID = "FirstTankSoak", times = FirstCrushTimes[difficultyID][1]},
            {alertID = "SecondTankSoak", times = SecondCrushTimes[difficultyID][1]},
        }
        local slamFrames = {}
        local displays = {}
        self.KethrezarSlamDirectionDisplays = displays
        local function HideMatchingSlam(info, frame, display)
            local directionFrame = display and display.frame
            if directionFrame and directionFrame.info == display.info and directionFrame:IsShown()
                and info.phase == display.info.phase and math.abs(info.expires - display.impact) <= 0.4 then
                self:HideReminder(info, frame)
            end
        end
        self.RegisterCallback("KethrezarSlamDirection", "NSRT_REMINDER_SHOW", function(event, info, frame)
            if info.encID ~= encID or not SlamTimerAlerts[info.internalID] then return end
            slamFrames[frame] = info
            for impact, display in pairs(displays) do
                HideMatchingSlam(info, frame, display)
            end
        end)

        local function GetEnabledDirectionAlert(alerts, slamAlertID)
            local slamAlert = alerts and alerts[slamAlertID]
            local alert = slamAlert and slamAlert.enabled and alerts.SlamDirection
            if alert and alert.enabled and self:EvaluateLoad(slamAlert) and self:EvaluateLoad(alert) then return alert end
        end

        local function ShowSlamDirection(alert, slamAlertID, impact, isRight, speakAfter)
            local now = GetTime()
            local remaining = impact - now
            if remaining <= 0 then return end

            local text = self:Loc(isRight and "Right" or "Left")
            local display = displays[impact]
            if display then
                if display.info.text == text then return display end
                if display.pairTimer then display.pairTimer:Cancel() end
                if display.soundTimer then display.soundTimer:Cancel() end
                self:HideReminder(display.info, display.frame)
            end

            local reminder = CopyTable(alert)
            reminder.text = text
            reminder.TTS = not speakAfter and alert.DirectionTTS ~= false
            reminder.TTSTimer = remaining
            reminder.phase = self.Phase
            reminder.spellID = self.Phase == 2 and 1309589 or alert.spellID
            reminder.dur = remaining
            reminder.time = remaining
            if speakAfter then reminder.countdown = false end
            local info = self:CreateReminder(reminder)
            display = {impact = impact, info = info, frame = self:DisplayReminder(info)}
            displays[impact] = display
            for slamFrame, slamInfo in pairs(slamFrames) do
                if slamFrame.info == slamInfo and slamFrame:IsShown() then
                    HideMatchingSlam(slamInfo, slamFrame, display)
                end
            end

            if speakAfter and alert.DirectionTTS ~= false then
                -- Normal reminder audio has a lead time, so use the first slam's deadline directly.
                display.soundTimer = C_Timer.NewTimer(math.max(speakAfter - GetTime(), 0), function()
                    display.soundTimer = nil
                    if self.KethrezarSlamDirectionDisplays ~= displays or self.Phase ~= 1 or displays[impact] ~= display or GetTime() >= impact then return end
                    local alert = GetEnabledDirectionAlert(self:GetEncounterAlertsForDifficulty(encID, difficultyID), slamAlertID)
                    if alert and alert.DirectionTTS ~= false then
                        self:PlayReminderSound({TTS = text})
                    end
                end)
                table.insert(self.ReminderTimer, display.soundTimer)
            end
            return display
        end

        self:EncounterFunction("KethrezarSlamDirection", function(frame, event)
            if self.EncounterID ~= encID then return end
            local now = GetTime()
            local elapsed = now - self.PhaseSwapTime
            local nextSlam, pairedSlam, slamAlertID
            if self.Phase == 1 then
                for batchIndex, batch in ipairs(crushBatches) do
                    for slamIndex, slamTime in ipairs(batch.times) do
                        if slamTime > elapsed then
                            if not nextSlam or slamTime < nextSlam then
                                nextSlam = slamTime
                                slamAlertID = batch.alertID
                                pairedSlam = difficultyID == 16 and slamIndex % 2 == 1 and batch.times[slamIndex + 1] or nil
                            end
                            break
                        end
                    end
                end
            elseif self.Phase == 2 then
                local slamsPassed = math.max(0, math.floor((elapsed - FirstAssaultImpact) / AssaultInterval) + 1)
                nextSlam = FirstAssaultImpact + slamsPassed * AssaultInterval
                slamAlertID = "TankSoak"
            end
            local duration = self.Phase == 2 and P2SlamDuration or SlamDuration
            if not nextSlam or nextSlam - elapsed > duration
                or (difficultyID == 16 and self.Phase == 1 and not pairedSlam) then return end
            local alert = GetEnabledDirectionAlert(self:GetEncounterAlertsForDifficulty(encID, difficultyID), slamAlertID)
            if not alert then return end

            local isRight = event == "CHAT_MSG_YELL"
            if alert.ShowOppositeDirection then isRight = not isRight end
            for impact in pairs(displays) do
                if impact <= now then displays[impact] = nil end
            end
            local impact = self.PhaseSwapTime + nextSlam
            local display = ShowSlamDirection(alert, slamAlertID, impact, isRight)
            if not pairedSlam or not display then return end

            local pairedImpact = self.PhaseSwapTime + pairedSlam
            local speakAfter = display.info.expires or impact
            local delay = pairedImpact - duration - GetTime()
            if delay <= 0 then
                ShowSlamDirection(alert, slamAlertID, pairedImpact, not isRight, speakAfter)
            elseif not display.pairTimer then
                display.pairTimer = C_Timer.NewTimer(delay, function()
                    if self.KethrezarSlamDirectionDisplays ~= displays or self.Phase ~= 1 or displays[impact] ~= display then return end
                    local alert = GetEnabledDirectionAlert(self:GetEncounterAlertsForDifficulty(encID, difficultyID), slamAlertID)
                    if alert then ShowSlamDirection(alert, slamAlertID, pairedImpact, not isRight, speakAfter) end
                end)
                table.insert(self.ReminderTimer, display.pairTimer)
            end
        end)
        self:EncounterRegister("KethrezarSlamDirection", SlamDirectionEvents, true)
    end

    local alert = alerts.LinesTargeted
    if not alert or not alert.enabled then return end

    local lastImpact
    self:EncounterFunction("KethrezarLinesTargeted", function(frame, event, warning)
        if warning.severity ~= Enum.EncounterEventSeverity.Medium or warning.duration ~= 10 then return end
        local times = LineTimes[difficultyID][self.Phase]
        if not times then return end

        -- The ten-second warning outlasts the lines on Mythic.
        local now = GetTime()
        local phaseStart = self.PhaseSwapTime
        local warningWindow = warning.duration + 1.5
        for index = 1, #times do
            local impact = phaseStart + times[index]
            local remaining = impact - now
            if remaining > 0 and remaining <= warningWindow then
                if lastImpact == impact then return end
                local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
                local alert = alerts and alerts.LinesTargeted
                if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end

                local info = self:CreateReminder(alert)
                info.phase = self.Phase
                info.dur = math.min(info.dur, remaining)
                if not self:DisplayReminder(info) and not self:IsUsingTLAlerts() then return end
                lastImpact = impact

                -- The warning can arrive on either side of the generic reminder's start.
                local reminders = self.ProcessedReminder[encID]
                for reminderIndex, reminder in ipairs(reminders and reminders[self.Phase] or {}) do
                    if reminder.ReloeReminder and reminder.internalID == "Lines" and reminder.time == times[index] then
                        local timer = self.ReminderTimer[reminderIndex]
                        if timer then
                            timer:Cancel()
                            self.ReminderTimer[reminderIndex] = nil
                        end
                        local activeFrame
                        for frameIndex, display in ipairs(self["Reminder" .. reminder.DisplayType] or {}) do
                            if display.info == reminder and display:IsShown() then
                                activeFrame = display
                                break
                            end
                        end
                        self:HideReminder(reminder, activeFrame)
                        break
                    end
                end
                return
            end
        end
    end)
    self:EncounterRegister("KethrezarLinesTargeted", "ENCOUNTER_WARNING", true)
end

NSI.EncounterAlertStop[encID] = function(self)
    if self.EncounterFrames and self.EncounterFrames.KethrezarSlamDirection then
        self:EncounterRegister("KethrezarSlamDirection", SlamDirectionEvents, false)
        self.UnregisterCallback("KethrezarSlamDirection", "NSRT_REMINDER_SHOW")
        self.KethrezarSlamDirectionDisplays = nil
    end
    if self.EncounterFrames and self.EncounterFrames.KethrezarLinesTargeted then
        self:EncounterRegister("KethrezarLinesTargeted", "ENCOUNTER_WARNING", false)
    end
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or self.Phase ~= 1 or info.duration ~= 8 then return end

    self.Phase = 2
    self.PhaseSwapTime = GetTime()
    self:StartReminders(self.Phase)
end
