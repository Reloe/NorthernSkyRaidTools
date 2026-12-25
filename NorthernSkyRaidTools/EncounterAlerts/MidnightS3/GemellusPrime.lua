-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3545

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1682424700 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1315808, sound = "Taunt", unit = "cotank"}, -- Galactic Blast
    {spellID = 1315863, sound = "Spread"}, -- Psychic Sear
    {spellID = 1327119, sound = "Large"}, -- Hunger: Star (Large)
    {spellID = 1327159, sound = "No Star"}, -- Hunger: Entropy
    {spellID = 1327136, sound = "Small"}, -- Hunger: Mote (Small)
}})

local GravityPulseCastTime = 1
local GemellusTimelineEvents = {"ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", "ENCOUNTER_TIMELINE_EVENT_REMOVED"}
local GemellusTimelineAlerts = {
    [6] = "GravityPulseTransition", [21] = "GravityPulseTransition",
    [22] = "GravityPulse", [46] = "GravityPulse",
    [18] = "GalacticBlast", [17] = "GalacticBlast",
}
local GemellusRepeatTimers = {[21] = true, [46] = true}
local GemellusProliferateStarts = {
    [15] = {90, 192.3, 294.5},
    [16] = {90, 191.3, 292.5},
}

local function MainPhaseTimers(opening, between, final)
    return {[1] = opening, [2] = between, [3] = between, [4] = final}
end

local function AddGemellusTimelineAlert(self, data, mythicCondition)
    self:AddEncounterAlert(data)
    data.phaseTimers = nil
    data.isConditional = mythicCondition
    data.isSpecialDisplay = true
    data.difficulties = {16}
    self:AddEncounterAlert(data)
end

NSI:RegisterBuiltinAuraGlow("GemellusAstralCinders", {
    name = NSI:Loc("Gemellus Prime: Astral Cinders"),
    triggerDescription = NSI:Loc("Glows on Magic debuffs without the crowd control flag."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1315895,
    color = {0.10, 0.74, 0.61, 1},
    auraFilters = {CrowdControl = "Inverted"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Magic = "Enabled"}},
})

NSI:RegisterBuiltinAuraGlow("GemellusPsychicSear", {
    name = NSI:Loc("Gemellus Prime: Psychic Sear"),
    triggerDescription = NSI:Loc("Glows on debuffs with a maximum total duration of 6 seconds and no crowd control flag."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1315869,
    color = {1, 1, 1, 1},
    auraFilters = {CrowdControl = "Inverted"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI:RegisterBuiltinAuraTracking("GemellusPsychicSear", {
    name = NSI:Loc("Gemellus Prime: Psychic Sear"),
    encounterID = encID,
    group = "Season 3",
    defaults = {
        DisplayType = "Circle",
        CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]],
        ShowBackgroundRing = true,
        Width = 200,
        Height = 200,
        Anchor = "CENTER",
        relativeTo = "CENTER",
        CustomAnchorFrame = "UIParent",
        xOffset = 0,
        yOffset = 0,
        HideStackText = true,
        RingColor = {1, 1, 1, 1},
        DurationFontSize = 24,
        DurationColor = {1, 1, 1, 1},
        TrackingMode = "Filters",
        PreviewSpellID = 1315869,
        AuraFilters = {Harmful = "Enabled", CrowdControl = "Inverted"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Spread"), FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "TOP", relativeTo = "BOTTOM", XOffset = 0, YOffset = -4},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

NSI:RegisterBuiltinAuraTracking("GemellusHunger", {
    name = NSI:Loc("Gemellus Prime: Hunger"),
    encounterID = encID,
    group = "Season 3",
    defaultAttachTo = "Player",
    attachToEnabledOnly = true,
    previewSpellIDs = {1327159, 1327136, 1327119},
    defaults = {
        DisplayType = "Icon", Unit = "player", Limit = 3, GrowDirection = "DOWN",
        AuraNameEnabled = true, AuraNameFontSize = 18,
        DurationFontSize = 22, xOffset = 0, yOffset = -150,
        TrackingMode = "Filters", PreviewSpellID = 1327119,
        AuraFilters = {Harmful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = true, isBossAura = true, MaxDuration = 8},
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[16] = true}},
    },
})

NSI.EncounterPreviewTimings[encID] = function(difficultyID)
    if difficultyID == 15 then
        return {
            phases = {[2] = 118.29, [3] = 224.49, [4] = 326.72},
            alerts = {
                Proliferate = {99.04, 201.26, 303.49},
                GravityPulseTransition = {210.95, 313.95},
                GravityPulseChannelTransition = {212.95, 315.95},
                CosmicRipTransition = {218.07, 321.04},
            },
        }
    elseif difficultyID == 16 then
        return {
            phases = {[2] = 116.24, [3] = 218.49, [4] = 323.74},
            alerts = {
                Proliferate = {98.02, 199.27, 300.52},
                GravityPulse = {24.22, 70.47, 139.83, 186.07, 242.44, 288.72, 347.5, 393.67, 440.26},
                GravityPulseChannel = {26.22, 72.47, 141.83, 188.07, 244.44, 290.72, 349.5, 395.67, 442.26},
                GravityPulseTransition = {209.59, 310.62},
                GravityPulseChannelTransition = {211.59, 312.62},
                CosmicRipTransition = {216.69, 317.68},
                GalacticBlast = {
                    18.02, 36.58, 53.62, 70.62, 134.24, 153.39, 178.92, 236.49, 256.04,
                    273.05, 290.12, 341.74, 367.16, 385.38, 403.63, 420.64, 438.05,
                },
            },
        }
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local healerConditions = self:DefaultLoadConditions()
    healerConditions.Roles.HEALER = true

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "CosmicRip", name = "Cosmic Rip", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318359,
        phaseTimers = {
            [15] = MainPhaseTimers({16.4, 63.9}, {16.5, 64.2}, {17.2, 64.7, 112.1, 159.5}),
            [16] = MainPhaseTimers({16.4, 63.8}, {16.5, 64.5}, {17.1, 66.1, 115.1}),
        },
    })

    local transitionCondition = {
        text = "This alert only shows while boss2 exists.",
        func = [[return function() return UnitExists("boss2") end]],
    }

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "CosmicRipTransition", name = "Cosmic Rip (Transition)", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318359,
        isConditional = transitionCondition, isSpecialDisplay = true, difficulties = {15, 16}, phases = {1, 2, 3},
    })

    local gravityPulses = {
        {suffix = "", nameSuffix = "", leadTime = 8,
            times = {
                [1] = {23.9, 33.9, 70.2, 92.4},
                [2] = {23.9, 27.8, 70.2, 78.6},
                [3] = {7.7, 23.9, 70.5},
                [4] = {23.6, 69.8, 120.8, 167.0},
            },
        },
        -- boss2 can appear less than eight seconds before the transition push.
        {suffix = "Transition", nameSuffix = " (Transition)", leadTime = 6, condition = transitionCondition},
    }
    local channelDuration = 2
    for _, pulse in ipairs(gravityPulses) do
        local isTransition = not pulse.times
        local channelTimers
        if pulse.times then
            local channelEnds = {}
            for phase, times in pairs(pulse.times) do
                channelEnds[phase] = {}
                for index, time in ipairs(times) do
                    channelEnds[phase][index] = time + channelDuration
                end
            end
            channelTimers = {[15] = channelEnds}
        end
        AddGemellusTimelineAlert(self, {
            group = "Gemellus Prime", internalID = "GravityPulse"..pulse.suffix, name = "Gravity Pulse"..pulse.nameSuffix,
            text = "Push in: %p", DisplayType = "Text", encID = encID, TTS = self:EncounterAlertLoc("Pushback"), dur = pulse.leadTime,
            spellID = 1318160, HideTimer = true, isConditional = pulse.condition,
            phaseTimers = pulse.times and {[15] = pulse.times},
            isSpecialDisplay = isTransition, difficulties = isTransition and {15} or nil, phases = isTransition and {1, 2, 3} or nil,
        })
        AddGemellusTimelineAlert(self, {
            group = "Gemellus Prime", internalID = "GravityPulseChannel"..pulse.suffix, name = "Gravity Pulse Channel"..pulse.nameSuffix,
            text = "Push", DisplayType = "Text", encID = encID, TTS = false, dur = channelDuration,
            spellID = 1318160, isConditional = pulse.condition,
            phaseTimers = channelTimers,
            isSpecialDisplay = isTransition, difficulties = isTransition and {15} or nil, phases = isTransition and {1, 2, 3} or nil,
        })
    end

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "AstralCinders", name = "Astral Cinders", text = "Dispels", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315895,
        loadConditions = healerConditions,
        phaseTimers = {
            [15] = MainPhaseTimers({12.0, 33.8, 54.6, 81.3}, {12.4, 34.0, 54.7}, {12.9, 34.0, 54.7, 82.6, 103.3, 124.0, 144.6, 165.3}),
            [16] = MainPhaseTimers({11.9, 33.8, 55.1, 80.6}, {12.2, 34.2, 55.1}, {11.9, 34.2, 54.9, 81.6, 102.7, 123.3}),
        },
    })

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "PsychicSear", name = "Psychic Sear", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315869,
        phaseTimers = {
            [15] = MainPhaseTimers({5.7, 40.9, 75.1}, {5.7, 40.4}, {6.1, 40.6, 75.9, 113.5, 147.6}),
            [16] = MainPhaseTimers({5.6, 39.5, 73.6}, {5.5, 39.7}, {5.1, 38.4, 73.6, 106.8}),
        },
    })

    local data = {group = "Gemellus Prime", internalID = "GalacticBlast", name = "Galactic Blast", text = "Hit+Knock", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315808,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = MainPhaseTimers({20.2, 39.7, 56.8, 73.8, 81.3}, {21.5, 38.9, 56.7}, {21.1, 39.4, 56.4, 74.6, 91.7, 109.9, 136.6, 156.1}),
        },
    }
    AddGemellusTimelineAlert(self, data, data.isConditional)

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "MercurialGemellus", name = "Mercurial Gemellus", text = "Interrupt Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325658,
        phaseTimers = {
            [15] = MainPhaseTimers({32.8}, {32.7}, {32.7, 93.0, 154.1}),
            [16] = MainPhaseTimers({32.6}, {32.5}, {32.8, 93.5}),
        },
    })

    self:AddEncounterAlert({group = "Gemellus Prime", internalID = "Proliferate", name = "Proliferate", text = "Star Formation", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318509,
        isSpecialDisplay = true, difficulties = {15, 16}, phases = {1, 2, 3},
    })
end

NSI.EncounterAlertStart[encID] = function(self)
    local difficulty = self:DifficultyCheck({15, 16})
    if not difficulty then return end

    local timers = {events = {}}
    local pullStart = self.PhaseSwapTime
    local transitionStarts = GemellusProliferateStarts[difficulty]
    local lastCast = {}
    local pulseWarningEnds = {}
    self.GemellusTimelineTimers = timers

    local function AdvancePhase(elapsed)
        elapsed = elapsed or 0
        for _, timer in pairs(timers.events) do
            if timer.warning then timer.warning:Cancel() end
        end
        wipe(timers.events)
        wipe(pulseWarningEnds)
        timers.proliferateEventID = nil
        timers.transitionStart = nil
        self.Phase = self.Phase + 1
        self.PhaseSwapTime = GetTime() - elapsed
        self:StartReminders(self.Phase, nil, elapsed)
    end

    local function ShowAlert(alertID, maxDuration, visualOnly)
        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficulty)
        local alert = alerts and alerts[alertID]
        if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end

        local reminder = self:CreateReminder(alert)
        reminder.phase = self.Phase
        if visualOnly then
            reminder.TTS = false
            reminder.countdown = false
            reminder.sound = nil
        end
        if maxDuration then reminder.dur = math.min(reminder.dur, maxDuration) end
        self:DisplayReminder(reminder)
        return GetTime() + reminder.dur
    end

    local function QueueTransitionAlert(alertID, impact)
        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficulty)
        local alert = alerts and alerts[alertID]
        local now = GetTime()
        if not alert or not alert.enabled or impact <= now then return end

        local transitionStart = timers.transitionStart
        table.insert(self.ReminderTimer, C_Timer.NewTimer(math.max(impact - now - alert.dur, 0), function()
            local remaining = impact - GetTime()
            if self.GemellusTimelineTimers == timers and timers.transitionStart == transitionStart and remaining > 0 then
                ShowAlert(alertID, remaining)
            end
        end))
    end

    local function StartTransition(elapsed)
        local transitionStart = GetTime() - (elapsed or 0)
        timers.proliferateEventID = nil
        timers.transitionStart = transitionStart
        timers.cosmicRipScheduled = false
        self:HideAllReminders()
        self.ReminderTimer = {}

        QueueTransitionAlert("Proliferate", transitionStart + (difficulty == 15 and 9 or 8))
        if difficulty == 15 then
            local push = transitionStart + (self.Phase == 2 and 18.7 or 19.3)
            QueueTransitionAlert("GravityPulseTransition", push)
            QueueTransitionAlert("GravityPulseChannelTransition", push + 2)
        end
    end

    local function WarnPulse(alertID, remaining, visualOnly)
        if (pulseWarningEnds[alertID] or 0) <= GetTime() then
            pulseWarningEnds[alertID] = ShowAlert(alertID, remaining, visualOnly)
        end
    end

    local function OnPulseCast(alertID)
        local now = GetTime()
        -- The cooldown can be queued in the same frame that the previous event finishes.
        if lastCast[alertID] and now - lastCast[alertID] < 0.4 then return end
        lastCast[alertID] = now

        -- A late cast can outlast the spoken pre-alert. Only refresh the visual countdown.
        WarnPulse(alertID, GravityPulseCastTime, true)
        local followupID = alertID == "GravityPulse" and "GravityPulseChannel" or "GravityPulseChannelTransition"
        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficulty)
        local followup = alerts and alerts[followupID]
        if not followup or not followup.enabled then return end
        local phase = self.Phase
        local transitionStart = timers.transitionStart
        C_Timer.After(GravityPulseCastTime, function()
            if self.GemellusTimelineTimers == timers and self.Phase == phase and timers.transitionStart == transitionStart then
                ShowAlert(followupID)
            end
        end)
    end

    self:EncounterFunction("GemellusTimeline", function(frame, event, info)
        if event == "ENCOUNTER_TIMELINE_EVENT_ADDED" then
            if info.source ~= Enum.EncounterTimelineEventSource.Encounter then return end
            local duration = info.duration
            local expectedStart = transitionStarts[self.Phase]
            if expectedStart then
                local now = GetTime()
                local transitionStart = timers.transitionStart
                local pullElapsed = now - pullStart
                -- Proliferate's 20s timer is queued about 19s before its cast. Cinders also has a 20s timer.
                if duration == 20 and not transitionStart and math.abs(pullElapsed - (expectedStart - 19)) < 2.5 then
                    timers.proliferateEventID = info.id
                elseif duration == 18 and (transitionStart or pullElapsed >= expectedStart) then
                    -- Prime queues its opening Blast again when Shatter ends the transition.
                    AdvancePhase()
                elseif duration == 33 and transitionStart and now - transitionStart > 9 then
                    -- A failed constellation skips the reset. The first Sear anchors the approximate restart.
                    AdvancePhase(4.8)
                elseif duration == 6 and not transitionStart and pullElapsed >= expectedStart then
                    -- A clone timer can recover a transition start if the Proliferate timer was missed.
                    StartTransition(difficulty == 16 and 10.5 or 11.5)
                end
            end

            local isClonePush = duration == 6 and timers.transitionStart ~= nil
            local alertID = difficulty == 16 and GemellusTimelineAlerts[duration]
            if not alertID and not isClonePush then return end

            -- A cast can queue its next timer even when Blizzard canceled the previous event.
            if alertID and GemellusRepeatTimers[duration] then OnPulseCast(alertID) end

            local eventID = info.id
            local timer = {alertID = alertID, isClonePush = isClonePush}
            timers.events[eventID] = timer
            if alertID then
                local alerts = self:GetEncounterAlertsForDifficulty(encID, difficulty)
                local alert = alerts and alerts[alertID]
                if alert and alert.enabled then
                    -- Blast can start as soon as the cooldown expires, before Blizzard's Finished event.
                    local isBlast = alertID == "GalacticBlast"
                    local castTime = isBlast and 0 or GravityPulseCastTime
                    timer.warning = C_Timer.NewTimer(math.max(duration + castTime - alert.dur, 0), function()
                        timer.warning = nil
                        local remaining = C_EncounterTimeline.GetEventTimeRemaining(eventID)
                        if isBlast then
                            if remaining > 0 then timer.warned = ShowAlert(alertID, remaining) end
                        else
                            WarnPulse(alertID, remaining + castTime)
                        end
                    end)
                end
            end
            return
        end

        local timer = timers.events[info]
        if not timer and info ~= timers.proliferateEventID then return end

        local state
        local states = Enum.EncounterTimelineEventState
        if event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
            state = C_EncounterTimeline.GetEventState(info)
            if state ~= states.Finished and state ~= states.Canceled then return end
            if info == timers.proliferateEventID and state == states.Canceled
                and GetTime() - pullStart >= transitionStarts[self.Phase] - 3 then
                StartTransition()
            end
        end
        if info == timers.proliferateEventID then timers.proliferateEventID = nil end
        if not timer then return end
        if state == states.Finished then
            if timer.alertID == "GalacticBlast" then
                if not timer.warned then ShowAlert(timer.alertID, 2) end
            elseif timer.alertID then
                OnPulseCast(timer.alertID)
            end
            if timer.isClonePush and not timers.cosmicRipScheduled then
                timers.cosmicRipScheduled = true
                QueueTransitionAlert("CosmicRipTransition", GetTime() + 8)
            end
        end
        if timer.warning then timer.warning:Cancel() end
        timers.events[info] = nil
    end)
    self:EncounterRegister("GemellusTimeline", GemellusTimelineEvents, true)
end

NSI.EncounterAlertStop[encID] = function(self)
    local timers = self.GemellusTimelineTimers
    if not timers then return end

    self.GemellusTimelineTimers = nil
    self:EncounterRegister("GemellusTimeline", GemellusTimelineEvents, false)
    for _, timer in pairs(timers.events) do
        if timer.warning then timer.warning:Cancel() end
    end
end

