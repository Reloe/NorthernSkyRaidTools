local addonName, NSI = ...
if NSI.CurrentMidnightSeason ~= 3 then return end

-- Azhemoth
local encID = 3540
local PhaseChange = {eventCount = 5, duration = 96, delay = 20}
local CrystalSpawnTimers = {[15] = {16.3, 48.2, 80.3}, [16] = {16.3, 48.2, 80.3}}
local CrystalShootTimers = {[15] = {24.2, 56.0, 88.0}, [16] = {24.2, 56.0, 88.0}}

NSI:RegisterBuiltinAuraGlow("AzhemothRupturingSpikes", {
    name = NSI:Loc("Azhemoth: Rupturing Spikes"),
    triggerDescription = NSI:Loc("Glows on debuffs with a maximum total duration of 6 seconds."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1310959,
    color = {1, 1, 1, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI:RegisterBuiltinAuraGlow("AzhemothCrystallineSling", {
    name = NSI:Loc("Azhemoth: Crystalline Sling"),
    triggerDescription = NSI:Loc("Glows on debuffs with a maximum total duration of 12 seconds. Only active during the scheduled crystal windows, from crystal spawn until the crystals shoot."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1308555,
    color = {1, 0, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 12},
})

NSI:RegisterBuiltinAuraTracking("AzhemothRupturingSpikes", {
    name = NSI:Loc("Azhemoth: Rupturing Spikes"),
    previousName = "Azhemoth Rupturing Spikes",
    encounterID = encID,
    group = "Season 3",
    defaults = {
        DisplayType = "Circle",
        CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]],
        Width = 200,
        Height = 200,
        Anchor = "CENTER",
        relativeTo = "CENTER",
        CustomAnchorFrame = "UIParent",
        xOffset = 0,
        yOffset = 0,
        HideStackText = true,
        RingColor = {1, 1, 1, 1},
        DurationColor = {1, 1, 1, 1},
        TrackingMode = "Filters",
        PreviewSpellID = 1310959,
        AuraFilters = {Harmful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Drop Pool"), FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "TOP", relativeTo = "BOTTOM", XOffset = 0, YOffset = -4},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

NSI:RegisterBuiltinAuraTracking("AzhemothCrystallineSling", {
    name = NSI:Loc("Azhemoth: Crystalline Sling"),
    previousName = "Azhemoth Crystalline Sling",
    encounterID = encID,
    group = "Season 3",
    isActive = function(self) return self.AzhemothCrystalsActive == true end,
    defaults = {
        DisplayType = "Circle",
        CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]],
        Width = 200,
        Height = 200,
        Anchor = "CENTER",
        relativeTo = "CENTER",
        CustomAnchorFrame = "UIParent",
        xOffset = 0,
        yOffset = 0,
        HideStackText = true,
        RingColor = {1, 0, 0, 1},
        DurationColor = {1, 1, 1, 1},
        TrackingMode = "Filters",
        PreviewSpellID = 1308555,
        AuraFilters = {Harmful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 12},
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Targeted"), FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "TOP", relativeTo = "BOTTOM", XOffset = 0, YOffset = -4},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

local function SetAzhemothCrystalsActive(self, active)
    self.AzhemothCrystalsActive = active
    self:SetBuiltinAuraGlowActive("AzhemothCrystallineSling", active)
    if active then
        self:InitAuraTracking(true)
    else
        self:UpdateAuraTrackingEncounterVisibility()
    end
end

local function BuildAzhemothPhaseTimers(timers)
    local phaseTimers = {}
    for difficultyID, phaseOneTimers in pairs(timers) do
        local laterPhaseTimers = {}
        for timerIndex, time in ipairs(phaseOneTimers) do laterPhaseTimers[timerIndex] = time + PhaseChange.delay end
        phaseTimers[difficultyID] = {[1] = phaseOneTimers, [2] = laterPhaseTimers, [3] = laterPhaseTimers}
    end
    return phaseTimers
end

local function ScheduleAzhemothCrystalTimers(self)
    for timerIndex, timer in ipairs(self.AzhemothCrystalTimers or {}) do timer:Cancel() end
    local timers = {}
    self.AzhemothCrystalTimers = timers

    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then
        SetAzhemothCrystalsActive(self, false)
        return
    end
    local phase = self.Phase
    local phaseElapsed = GetTime() - self.PhaseSwapTime
    local phaseDelay = (phase > 1 and PhaseChange.delay or 0) + self.AzhemothTimerOffset
    local crystalsActive = false
    for timerIndex, spawnTime in ipairs(CrystalSpawnTimers[difficultyID]) do
        local shootDelay = CrystalShootTimers[difficultyID][timerIndex] + phaseDelay - phaseElapsed
        if shootDelay > 0 then
            -- The cast starts just before the targeting debuffs land.
            local spawnDelay = spawnTime - 0.3 + phaseDelay - phaseElapsed
            if spawnDelay > 0 then
                timers[#timers + 1] = C_Timer.NewTimer(spawnDelay, function()
                    if self.EncounterID == encID and self.Phase == phase then SetAzhemothCrystalsActive(self, true) end
                end)
            else
                crystalsActive = true
            end
            timers[#timers + 1] = C_Timer.NewTimer(shootDelay, function()
                if self.EncounterID == encID and self.Phase == phase then SetAzhemothCrystalsActive(self, false) end
            end)
        end
    end
    SetAzhemothCrystalsActive(self, crystalsActive)
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true
    local nonTankConditions = self:DefaultLoadConditions()
    nonTankConditions.Roles.DAMAGER = true
    nonTankConditions.Roles.HEALER = true

    local tankHitTimers = {[15] = {4.7, 36.7, 68.7}, [16] = {4.7, 36.7, 68.7}}
    local data = {group = "Azhemoth", internalID = "TankHit", name = "Bonecrumble Slam", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1313406,
        textColors = {1, 0, 0, 1}, loadConditions = tankConditions,
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = BuildAzhemothPhaseTimers(tankHitTimers),
    }
    self:AddEncounterAlert(data)

    local tauntTimers = {[15] = {5.2, 37.2, 69.2}, [16] = {5.2, 37.2, 69.2}}
    local data = {group = "Azhemoth", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = BuildAzhemothPhaseTimers(tauntTimers),
    }
    self:AddEncounterAlert(data)

    local poolTimers = {[15] = {9.6, 41.6, 73.6}, [16] = {9.6, 41.6, 73.6}}
    local data = {group = "Azhemoth", internalID = "Pool", name = "Earthfracture Stomp", text = "Bait Pool", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1310265,
        loadConditions = tankConditions,
        phaseTimers = BuildAzhemothPhaseTimers(poolTimers),
    }
    self:AddEncounterAlert(data)

    local debuffTimers = {[15] = {28.4, 60.3, 92.2}, [16] = {28.4, 60.3, 92.2}}
    local data = {group = "Azhemoth", internalID = "Debuffs", name = "Rupturing Spikes", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1310959,
        loadConditions = nonTankConditions,
        phaseTimers = BuildAzhemothPhaseTimers(debuffTimers),
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "CrystalSpawn", name = "Crystalline Sling (Spawn)", text = "Crystals", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308555,
        loadConditions = tankConditions,
        phaseTimers = BuildAzhemothPhaseTimers(CrystalSpawnTimers),
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "CrystalShoot", name = "Crystalline Sling (Shoot)", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308555,
        phaseTimers = BuildAzhemothPhaseTimers(CrystalShootTimers),
    }
    self:AddEncounterAlert(data)

    local dodgeTimers = {[15] = {103.0}, [16] = {103.0}}
    local data = {group = "Azhemoth", internalID = "Dodge", name = "Crystalline Rebound", text = "Dodge", DisplayType = "Bar", encID = encID, TTS = true, dur = 5, spellID = 1308615,
        Ticks = {2.5},
        phaseTimers = BuildAzhemothPhaseTimers(dodgeTimers),
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "GetSafe", name = "Shattering Descent", text = "Get Safe", DisplayType = "Text", encID = encID, TTS = true, dur = 4,
        textColors = {1, 0, 0, 1}, isSpecialDisplay = true, difficulties = {15, 16}, phases = {2, 3},
    }
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self)
    self.AzhemothPhaseEvents = nil
    self.AzhemothTimingConfirmed = false
    self.AzhemothTimerOffset = 0
    ScheduleAzhemothCrystalTimers(self)
    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then return end

    local state = {boss2Seen = UnitExists("boss2")}
    self.AzhemothGetSafe = state
    self:EncounterRegister("AzhemothGetSafe", {"INSTANCE_ENCOUNTER_ENGAGE_UNIT", "ENCOUNTER_WARNING"}, true)
    self:EncounterRegister("AzhemothGetSafe", "UNIT_SPELLCAST_START", true, "boss1")
    self:EncounterFunction("AzhemothGetSafe", function(frame, event, info)
        if event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
            local boss2Exists = UnitExists("boss2")
            state.boss2Seen = state.boss2Seen or boss2Exists
            if boss2Exists or not state.boss2Seen or not UnitExists("boss1") then return end
            state.boss2Seen = false
            state.awaitingDescent = true

            local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
            local alert = alerts and alerts.GetSafe
            if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end
            if state.info then self:HideReminder(state.info, state.frame) end
            local data = CopyTable(alert)
            data.phase = self.Phase
            data.countdown = false
            data.TTSTimer = 0
            data.HideTimer = true
            local info = self:CreateReminder(data)
            info.dur = 0
            info.sticky = math.huge
            state.info = info
            state.frame = self:DisplayReminder(info)
            if state.frame then
                state.frame:SetScript("OnUpdate", nil)
            end
        elseif event == "ENCOUNTER_WARNING" then
            if state.awaitingDescent and info.duration == 3.5 and info.severity == Enum.EncounterEventSeverity.Medium then
                state.warningTime = GetTime()
            end
        elseif event == "UNIT_SPELLCAST_START" then
            local now = GetTime()
            local warningTime = state.warningTime
            state.warningTime = nil
            if not warningTime or now > warningTime + 2 or self.Phase >= 3 then return end

            state.awaitingDescent = false
            self.Phase = self.Phase + 1
            self.PhaseSwapTime = now
            self.AzhemothPhaseEvents = nil
            self.AzhemothTimingConfirmed = false
            self.AzhemothTimerOffset = 0
            self:StartReminders(self.Phase)
            ScheduleAzhemothCrystalTimers(self)
            if self.Phase == 3 then
                self:EncounterRegister("AzhemothGetSafe", {"INSTANCE_ENCOUNTER_ENGAGE_UNIT", "ENCOUNTER_WARNING", "UNIT_SPELLCAST_START"}, false)
            end

            local info = state.info
            if not info or info.dur ~= 0 then return end
            info.phase = self.Phase
            info.dur = 4
            info.totalDuration = 4
            info.startTime = now
            info.expires = info.startTime + 4
            info.sticky = 0
            info.HideTimer = false
            state.frame = self:DisplayReminder(info, false, true)
        end
    end)
end

NSI.EncounterAlertStop[encID] = function(self)
    for timerIndex, timer in ipairs(self.AzhemothCrystalTimers or {}) do timer:Cancel() end
    self.AzhemothCrystalTimers = nil
    SetAzhemothCrystalsActive(self, false)
    self:EncounterRegister("AzhemothGetSafe", {"INSTANCE_ENCOUNTER_ENGAGE_UNIT", "ENCOUNTER_WARNING", "UNIT_SPELLCAST_START"}, false)
    local state = self.AzhemothGetSafe
    if state and state.info then self:HideReminder(state.info, state.frame) end
    self.AzhemothGetSafe = nil
    self.AzhemothPhaseEvents = nil
    self.AzhemothTimingConfirmed = nil
    self.AzhemothTimerOffset = nil
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or self.Phase == 1 or self.AzhemothTimingConfirmed then return end

    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then return end
    if not self.AzhemothPhaseEvents or now - self.AzhemothPhaseEvents.startTime > 0.3 then
        self.AzhemothPhaseEvents = {startTime = now, count = 0, durationMatched = false}
    end
    local events = self.AzhemothPhaseEvents
    events.count = events.count + 1
    if info.duration == PhaseChange.duration then events.durationMatched = true end
    if events.count < PhaseChange.eventCount or not events.durationMatched then return end

    self.AzhemothTimingConfirmed = true
    self.AzhemothPhaseEvents = nil
    local expectedTime = self.PhaseSwapTime + PhaseChange.delay
    local offset = events.startTime - expectedTime
    if events.startTime < expectedTime - 0.1 or events.startTime > expectedTime + 0.1 then
        self:DelayAllReminders(offset)
        self.AzhemothTimerOffset = offset
        ScheduleAzhemothCrystalTimers(self)
    end
end

