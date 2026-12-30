-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3544

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1529477000 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1326654, sound = "Fixate"}, -- Ravenous Shade
    {spellID = 1326658, sound = "Fixate", throttleSeconds = 3}, -- Fixate
    {spellID = 1317908, sound = "Targeted"}, -- Devour Soul
    {spellID = 1317910, sound = "Targeted"}, -- Devour Soul
    {spellID = 1317648, sound = "Targeted"}, -- Devour Soul
    {spellID = 1317861, sound = "Targeted"}, -- Devour Soul
    {spellID = 1317594, sound = "DropPool"}, -- Light's Hammer
    {spellID = 1335119, sound = "empty"}, -- Umbral Collapse
}})

local ConsumeShatteredMindGlowKey = "TheOracleConsumeShatteredMind"
local DevourSoulGlowKey = "TheOracleDevourSoul"
local DevourSoulPhaseTwoTimes = {50.0, 120.0, 190.0}
local UmbralCollapseFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Magic = "Enabled"}}
local PhaseTransitions = {
    [1] = {nextPhase = 1.5, durations = {64, 18, 5, 13}},
    [1.5] = {nextPhase = 1.6, durations = {64, 10, 4}},
}

NSI:RegisterBuiltinAuraGlow(ConsumeShatteredMindGlowKey, {
    name = NSI:Loc("The Oracle: Consume & Shattered Mind"),
    triggerDescription = NSI:Loc("Glows on crowd control debuffs with a maximum total duration of 10 seconds. Only active in Phases 1 and 2."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1326672,
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 10},
})

NSI:RegisterBuiltinAuraGlow(DevourSoulGlowKey, {
    name = NSI:Loc("The Oracle: Devour Soul"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 20 seconds. Active in Phase 1 and during Devour Soul in Phase 2."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1317648,
    color = {1, 1, 1, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, isBossAura = true, MaxDuration = 20},
})

NSI:RegisterBuiltinAuraGlow("TheOracleArdentLeap", {
    name = NSI:Loc("The Oracle: Ardent Leap"),
    triggerDescription = NSI:Loc("Glows on Bleed debuffs with a maximum total duration of 10 seconds."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1317555,
    color = {1, 0.5, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Bleed = "Enabled"}, MaxDuration = 10},
})

NSI:RegisterBuiltinAuraGlow("TheOracleMindshatterAssault", {
    name = NSI:Loc("The Oracle: Mindshatter Assault"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 6 seconds. Only active in Phase 2."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1319370,
    color = {0, 1, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, isBossAura = true, MaxDuration = 6},
})

NSI:RegisterBuiltinAuraGlow("TheOracleUmbralCollapse", {
    name = NSI:Loc("The Oracle: Umbral Collapse"),
    triggerDescription = NSI:Loc("Glows on Magic debuffs."),
    encounterID = encID,
    difficulties = {[16] = true},
    group = "Season 3",
    menuIcon = 1335119,
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = UmbralCollapseFilters,
})

NSI:RegisterBuiltinAuraTracking("TheOracleUmbralCollapse", {
    name = NSI:Loc("The Oracle: Umbral Collapse"),
    encounterID = encID,
    group = "Season 3",
    defaults = {
        DisplayType = "Text", AuraNameEnabled = false, HideTooltip = true,
        Unit = "player", TrackingMode = "Filters", PreviewSpellID = 1335119,
        Anchor = "CENTER", relativeTo = "CENTER", CustomAnchorFrame = "UIParent", xOffset = 0, yOffset = 0,
        AuraFilters = {Harmful = "Enabled"}, CandidateFilters = UmbralCollapseFilters,
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Dispel Debuff"), FontSize = 32, Color = {1, 1, 1, 1}, Anchor = "CENTER", relativeTo = "CENTER"},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[16] = true}},
    },
})

NSI.EncounterPreviewTimings[encID] = function(difficultyID)
    if difficultyID == 15 then
        return {phases = {[1.5] = 125.99, [1.6] = 179.06, [2] = 234.65}, alerts = {}}
    elseif difficultyID == 16 then
        return {
            phases = {[1.5] = 126, [1.6] = 190, [2] = 248},
            alerts = {UmbralCollapseTargeted = {27.26, 77.28}},
        }
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true
    local healerConditions = self:DefaultLoadConditions()
    healerConditions.Roles.HEALER = true

    self:AddEncounterAlert({group = "The Oracle", internalID = "Riftshred", name = "Riftshred", text = "Soaks", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1318075,
        phaseTimers = {
            [15] = {[1] = {8.0, 38.0, 68.0, 98.0}, [2] = {28.0, 63.0, 98.0, 133.0, 168.0, 203.0}},
            [16] = {[1] = {7.0, 32.0, 57.0, 82.0}, [2] = {28.0, 63.0, 98.0, 133.0, 168.0, 203.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "DevourSoul", name = "Devour Soul", text = "Interrupt Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1317648,
        phaseTimers = {
            [15] = {[1] = {28.0, 88.0}, [2] = CopyTable(DevourSoulPhaseTwoTimes)},
            [16] = {[1] = {16.0, 66.0}, [2] = CopyTable(DevourSoulPhaseTwoTimes)},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "RavenousShade", name = "Ravenous Shade", text = "Fixate Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1326654,
        phaseTimers = {
            [15] = {[1] = {48.0, 108.0}, [2] = {68.0, 138.0, 208.0}},
            [16] = {[1] = {36.0, 86.0}, [2] = {68.0, 138.0, 208.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "DarkDischarge", name = "Dark Discharge", text = "Tank-Debuff", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1322173,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {15.0, 45.0, 75.0, 105.0}},
            [16] = {[1] = {11.0, 36.0, 61.0, 86.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {12.5, 42.5, 72.5, 102.5}, [2] = {35.5, 105.5, 175.5, 245.5}},
            [16] = {[1] = {8.5, 33.5, 58.5, 83.5}, [2] = {35.5, 105.5, 175.5, 245.5}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "CalamityForetold", name = "Calamity Foretold", text = "Transition", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1322333,
        phaseTimers = {
            [15] = {[1] = {126.1}},
            [16] = {[1] = {126.1}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "CosmicThreads", name = "Cosmic Threads", text = "Beams", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1316609,
        phaseTimers = {
            [15] = {[1] = {19.0, 79.0}},
            [16] = {[1] = {21.0, 46.0, 71.0, 96.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "UmbralCollapse", name = "Umbral Collapse", text = "Dispel Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1335118,
        loadConditions = healerConditions,
        phaseTimers = {
            [16] = {[1] = {26.0, 76.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "UmbralCollapseTargeted", name = "Umbral Collapse (Targeted)", text = "Dispel debuff", DisplayType = "Text", encID = encID, TTS = false, dur = 3, spellID = 1335118,
        difficulties = {16}, phase = 1, isSpecialDisplay = true, HideTimer = true, sound = "|cFF4BAAC8RunOut|r", countdown = false,
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "AtonementStrike", name = "Atonement Strike", text = "Frontal", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319530,
        phaseTimers = {
            [15] = {[1.5] = {22.0, 42.0, 62.0}},
            [16] = {[1.5] = {22.0, 42.0, 62.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "LightsHammer", name = "Light's Hammer", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1317592,
        phaseTimers = {
            [15] = {[1.5] = {14.0, 34.0, 54.0}},
            [16] = {[1.5] = {14.0, 34.0, 54.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "RallyTheLight", name = "Rally the Light", text = "Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1322753,
        phaseTimers = {
            [15] = {[1.5] = {6.5, 26.5, 46.5}},
            [16] = {[1.5] = {6.5, 26.5, 46.5}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "FutureMaterialized", name = "Future Materialized", text = "Time to Kill", DisplayType = "Text", encID = encID, TTS = false, dur = 64, spellID = 1322765,
        phaseTimers = {
            [15] = {[1.5] = {64.0}, [1.6] = {64.0}},
            [16] = {[1.5] = {64.0}, [1.6] = {64.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "WavesOfAgony", name = "Waves of Agony", text = "Dodge", DisplayType = "Bar", encID = encID, TTS = false, dur = 8, spellID = 1320608,
        phaseTimers = {
            [15] = {[1.6] = {12.0, 16.0, 20.0, 24.0, 28.0, 32.0, 36.0, 40.0, 44.0, 48.0, 52.0, 56.0, 60.0, 64.0}},
            [16] = {[1.6] = {12.0, 16.0, 20.0, 24.0, 28.0, 32.0, 36.0, 40.0, 44.0, 48.0, 52.0, 56.0, 60.0, 64.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "LonelinessManifest", name = "Loneliness Manifest", text = "Healer Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321231,
        loadConditions = healerConditions,
        phaseTimers = {
            [15] = {[1.6] = {10.0, 30.0, 50.0}},
            [16] = {[1.6] = {10.0, 30.0, 50.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "DesolationBeam", name = "Desolation Beam", text = "Beam", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1319578,
        phaseTimers = {
            [15] = {[2] = {15.6, 85.6, 155.6, 225.6}},
            [16] = {[2] = {15.6, 85.6, 155.6, 225.6}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "MindCrush", name = "Mind Crush", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1326343,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[2] = {35.0, 105.0, 175.0, 245.0}},
            [16] = {[2] = {35.0, 105.0, 175.0, 245.0}},
        },
    })

    self:AddEncounterAlert({group = "The Oracle", internalID = "MindshatterAssault", name = "Mindshatter Assault", text = "Soak", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1319370,
        phaseTimers = {
            [15] = {[2] = {41.8, 111.8, 181.8, 251.8}},
            [16] = {[2] = {41.8, 111.8, 181.8, 251.8}},
        },
    })
end

NSI.EncounterAlertStart[encID] = function(self)
    self.OraclePhaseEvents = nil
    self:SetBuiltinAuraGlowActive("TheOracleMindshatterAssault", false)
    self.RegisterCallback("NSRT_TheOracle", "NSRT_PHASE", function(event, phase, encounterID, testrun)
        if encounterID ~= encID or testrun then return end
        self:SetBuiltinAuraGlowActive(ConsumeShatteredMindGlowKey, phase == 1 or phase == 2)
        self:SetBuiltinAuraGlowActive(DevourSoulGlowKey, phase == 1)
        self:SetBuiltinAuraGlowActive("TheOracleMindshatterAssault", phase == 2)
    end)

    local difficultyID = self:DifficultyCheck({16})
    if not difficultyID then return end
    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
    local alert = alerts and alerts.UmbralCollapseTargeted
    if not alert or not alert.enabled then return end

    local umbralCollapseCast
    self:EncounterFunction("OracleUmbralCollapseTargeted", function(frame, event, info)
        if self.Phase ~= 1 then return end
        if event == "ENCOUNTER_TIMELINE_EVENT_ADDED" then
            if info.source ~= Enum.EncounterTimelineEventSource.Encounter or math.abs(info.duration - 50) > 0.01 then return end
            local now = GetTime()
            local elapsed = now - self.PhaseSwapTime
            -- Phantasmal Invocation also queues a 50-second timer and uses the same warning at 12 and 62 seconds.
            if math.abs(elapsed - 24) <= 0.75 or math.abs(elapsed - 74) <= 0.75 then
                umbralCollapseCast = now
            end
            return
        end

        if not umbralCollapseCast or info.severity ~= Enum.EncounterEventSeverity.Medium or info.duration ~= 3.5
            or GetTime() - umbralCollapseCast > 0.6 then return end

        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
        local alert = alerts and alerts.UmbralCollapseTargeted
        if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end

        umbralCollapseCast = nil
        self:DisplayReminder(self:CreateReminder(alert))
    end)
    self:EncounterRegister("OracleUmbralCollapseTargeted", {"ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_WARNING"}, true)
end

local function StopUmbralCollapseTargeted(self)
    local frame = self.EncounterFrames and self.EncounterFrames.OracleUmbralCollapseTargeted
    if frame then frame:UnregisterAllEvents() end
end

NSI.EncounterAlertStop[encID] = function(self)
    if self.EncounterFrames and self.EncounterFrames.OracleCosmicRelease then
        self:EncounterRegister("OracleCosmicRelease", "UNIT_SPELLCAST_START", false)
    end
    StopUmbralCollapseTargeted(self)
    self.OraclePhaseEvents = nil
    self.UnregisterCallback("NSRT_TheOracle", "NSRT_PHASE")
    self:SetBuiltinAuraGlowActive(ConsumeShatteredMindGlowKey, false)
    self:SetBuiltinAuraGlowActive(DevourSoulGlowKey, false)
    self:SetBuiltinAuraGlowActive("TheOracleMindshatterAssault", false)
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" then return end
    local transition = PhaseTransitions[self.Phase]
    if not transition then return end

    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then return end
    local events = self.OraclePhaseEvents
    if not events then
        events = {startTime = now, durations = {}}
        self.OraclePhaseEvents = events
    elseif now - events.startTime > 0.3 then
        events.startTime = now
        wipe(events.durations)
    end
    local duration = info.duration
    if events.durations[duration] then return end
    events.durations[duration] = true
    for _, requiredDuration in ipairs(transition.durations) do
        if not events.durations[requiredDuration] then return end
    end

    self.Phase = transition.nextPhase
    self.PhaseSwapTime = events.startTime
    self.OraclePhaseEvents = nil
    if self.Phase == 1.5 then
        StopUmbralCollapseTargeted(self)
    elseif self.Phase == 1.6 then
        self:EncounterFunction("OracleCosmicRelease", function(frame)
            frame:UnregisterEvent("UNIT_SPELLCAST_START")
            self.Phase = 2
            self.PhaseSwapTime = GetTime()
            self:StartReminders(self.Phase)
            if not self:DifficultyCheck({15, 16}) then return end

            -- StartReminders replaces the phase timer list, including on a pull with no alerts.
            for index, impact in ipairs(DevourSoulPhaseTwoTimes) do
                local start = impact - 5
                table.insert(self.ReminderTimer, C_Timer.NewTimer(start, function()
                    self:SetBuiltinAuraGlowActive(DevourSoulGlowKey, true)
                end))
                table.insert(self.ReminderTimer, C_Timer.NewTimer(start + 30, function()
                    self:SetBuiltinAuraGlowActive(DevourSoulGlowKey, false)
                end))
            end
        end)
        self:EncounterRegister("OracleCosmicRelease", "UNIT_SPELLCAST_START", true, "boss1")
    end
    self:StartReminders(self.Phase)
end

