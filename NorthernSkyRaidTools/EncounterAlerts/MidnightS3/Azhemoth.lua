local addonName, NSI = ...

-- Azhemoth
local encID = 3540
local PhaseChange = {eventCount = 5, duration = 96}
local CrystalSpawnTimers = {[15] = {16.3, 48.2, 80.3}, [16] = {16.3, 48.2, 80.3}}
local CrystalShootTimers = {[15] = {24.2, 56.0, 88.0}, [16] = {24.2, 56.0, 88.0}}

NSI:RegisterBuiltinAuraGlow("AzhemothRupturingSpikes", {
    name = NSI:Loc("Azhemoth: Rupturing Spikes"),
    encounterID = encID,
    group = "Season 3",
    menuIcon = 1310959,
    color = {1, 1, 1, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI:RegisterBuiltinAuraGlow("AzhemothCrystallineSling", {
    name = NSI:Loc("Azhemoth: Crystalline Sling"),
    encounterID = encID,
    group = "Season 3",
    menuIcon = 1308555,
    color = {1, 0, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 12, isBossOrRoleAura = true},
})

NSI:RegisterBuiltinAuraTracking("AzhemothRupturingSpikes", {
    name = NSI:Loc("Azhemoth Rupturing Spikes"),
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
    name = NSI:Loc("Azhemoth Crystalline Sling"),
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
        TrackingMode = "Filters",
        PreviewSpellID = 1308555,
        AuraFilters = {Harmful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 12, isBossOrRoleAura = true},
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Targeted"), FontSize = 24, Color = {1, 0, 0, 1}, Anchor = "TOP", relativeTo = "BOTTOM", XOffset = 0, YOffset = -4},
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

local function ScheduleAzhemothCrystalTimers(self)
    for timerIndex, timer in ipairs(self.AzhemothCrystalTimers or {}) do timer:Cancel() end
    self.AzhemothCrystalTimers = {}
    SetAzhemothCrystalsActive(self, false)

    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then return end
    local phase = self.Phase
    local phaseElapsed = GetTime() - self.PhaseSwapTime
    for timerIndex, spawnTime in ipairs(CrystalSpawnTimers[difficultyID]) do
        self.AzhemothCrystalTimers[#self.AzhemothCrystalTimers + 1] = C_Timer.NewTimer(math.max(spawnTime - phaseElapsed, 0), function()
            if self.EncounterID == encID and self.Phase == phase then SetAzhemothCrystalsActive(self, true) end
        end)
        self.AzhemothCrystalTimers[#self.AzhemothCrystalTimers + 1] = C_Timer.NewTimer(math.max(CrystalShootTimers[difficultyID][timerIndex] - phaseElapsed, 0), function()
            if self.EncounterID == encID and self.Phase == phase then SetAzhemothCrystalsActive(self, false) end
        end)
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true
    local nonTankConditions = self:DefaultLoadConditions()
    nonTankConditions.Roles.DAMAGER = true
    nonTankConditions.Roles.HEALER = true

    local tankHitTimers = {[15] = {4.7, 36.7, 68.7}, [16] = {4.7, 36.7, 68.7}}
    local data = {group = "Azhemoth", internalID = "TankHit", name = "Tank-Hit", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1313406,
        textColors = {1, 0, 0, 1}, loadConditions = tankConditions,
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = tankHitTimers[15], [2] = tankHitTimers[15], [3] = tankHitTimers[15]},
            [16] = {[1] = tankHitTimers[16], [2] = tankHitTimers[16], [3] = tankHitTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local tauntTimers = {[15] = {5.2, 37.2, 69.2}, [16] = {5.2, 37.2, 69.2}}
    local data = {group = "Azhemoth", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = tauntTimers[15], [2] = tauntTimers[15], [3] = tauntTimers[15]},
            [16] = {[1] = tauntTimers[16], [2] = tauntTimers[16], [3] = tauntTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local poolTimers = {[15] = {9.6, 41.6, 73.6}, [16] = {9.6, 41.6, 73.6}}
    local data = {group = "Azhemoth", internalID = "Pool", name = "Bait Pool", text = "Bait Pool", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1310265,
        loadConditions = tankConditions,
        phaseTimers = {
            [15] = {[1] = poolTimers[15], [2] = poolTimers[15], [3] = poolTimers[15]},
            [16] = {[1] = poolTimers[16], [2] = poolTimers[16], [3] = poolTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local debuffTimers = {[15] = {28.4, 60.3}, [16] = {28.4, 60.3}}
    local data = {group = "Azhemoth", internalID = "Debuffs", name = "Debuffs", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1310959,
        loadConditions = nonTankConditions,
        phaseTimers = {
            [15] = {[1] = debuffTimers[15], [2] = debuffTimers[15], [3] = debuffTimers[15]},
            [16] = {[1] = debuffTimers[16], [2] = debuffTimers[16], [3] = debuffTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "CrystalSpawn", name = "Crystal-Spawn", text = "Crystals", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308555,
        loadConditions = tankConditions,
        phaseTimers = {
            [15] = {[1] = CrystalSpawnTimers[15], [2] = CrystalSpawnTimers[15], [3] = CrystalSpawnTimers[15]},
            [16] = {[1] = CrystalSpawnTimers[16], [2] = CrystalSpawnTimers[16], [3] = CrystalSpawnTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "CrystalShoot", name = "Crystal-Shoot", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308555,
        phaseTimers = {
            [15] = {[1] = CrystalShootTimers[15], [2] = CrystalShootTimers[15], [3] = CrystalShootTimers[15]},
            [16] = {[1] = CrystalShootTimers[16], [2] = CrystalShootTimers[16], [3] = CrystalShootTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local dodgeTimers = {[15] = {103.0}, [16] = {103.0}}
    local data = {group = "Azhemoth", internalID = "Dodge", name = "Dodge", text = "Dodge", DisplayType = "Bar", encID = encID, TTS = false, dur = 5, spellID = 1327559,
        Ticks = {2.5},
        phaseTimers = {
            [15] = {[1] = dodgeTimers[15], [2] = dodgeTimers[15], [3] = dodgeTimers[15]},
            [16] = {[1] = dodgeTimers[16], [2] = dodgeTimers[16], [3] = dodgeTimers[16]},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Azhemoth", internalID = "GetSafe", name = "Get Safe", text = "Get Safe", DisplayType = "Text", encID = encID, TTS = true, dur = 4,
        textColors = {1, 0, 0, 1}, isSpecialDisplay = true, difficulties = {15, 16}, phases = {2, 3},
    }
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self)
    self.AzhemothPhaseEvents = nil
    ScheduleAzhemothCrystalTimers(self)
    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then return end

    local state = {boss2Seen = UnitExists("boss2"), boss3Seen = UnitExists("boss3")}
    self.AzhemothGetSafe = state
    self:EncounterRegister("AzhemothGetSafe", "INSTANCE_ENCOUNTER_ENGAGE_UNIT", true)
    self:EncounterFunction("AzhemothGetSafe", function(frame, event)
        if event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
            local boss2Exists = UnitExists("boss2")
            local boss3Exists = UnitExists("boss3")
            state.boss2Seen = state.boss2Seen or boss2Exists
            state.boss3Seen = state.boss3Seen or boss3Exists
            if boss2Exists or boss3Exists or not state.boss2Seen or not state.boss3Seen then return end
            state.boss2Seen = false
            state.boss3Seen = false

            local alert = NSRT.EncounterAlerts[encID][difficultyID].GetSafe
            if not alert.enabled or not self:EvaluateLoad(alert) then return end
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
                state.onUpdate = state.frame:GetScript("OnUpdate")
                state.frame:SetScript("OnUpdate", nil)
            end
            self:EncounterRegister("AzhemothGetSafe", "UNIT_SPELLCAST_START", true, "boss1")
        elseif event == "UNIT_SPELLCAST_START" then
            self:EncounterRegister("AzhemothGetSafe", "UNIT_SPELLCAST_START", false)
            local info = state.info
            if not info then return end
            info.dur = 4
            info.totalDuration = 4
            info.startTime = GetTime()
            info.expires = info.startTime + 4
            info.sticky = 0
            info.HideTimer = false
            if state.frame and state.frame.info == info and state.frame:IsShown() then
                state.frame:SetScript("OnUpdate", state.onUpdate)
                state.frame.lastReminderDisplayBucket = nil
                self:ScheduleReminderSoundTimers(info)
                self:UpdateReminderDisplay(info, state.frame)
            else
                self:HideReminder(info, state.frame)
                state.frame = self:DisplayReminder(info, false, true)
            end
        end
    end)
end

NSI.EncounterAlertStop[encID] = function(self)
    for timerIndex, timer in ipairs(self.AzhemothCrystalTimers or {}) do timer:Cancel() end
    self.AzhemothCrystalTimers = nil
    SetAzhemothCrystalsActive(self, false)
    self:EncounterRegister("AzhemothGetSafe", {"INSTANCE_ENCOUNTER_ENGAGE_UNIT", "UNIT_SPELLCAST_START"}, false)
    local state = self.AzhemothGetSafe
    if state and state.info then self:HideReminder(state.info, state.frame) end
    self.AzhemothGetSafe = nil
    self.AzhemothPhaseEvents = nil
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or self.Phase >= 3 then return end

    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then return end
    if not self.AzhemothPhaseEvents or now - self.AzhemothPhaseEvents.startTime > 0.3 then
        self.AzhemothPhaseEvents = {startTime = now, count = 0, durationMatched = false}
    end
    local events = self.AzhemothPhaseEvents
    events.count = events.count + 1
    if info.duration == PhaseChange.duration then events.durationMatched = true end
    if events.count < PhaseChange.eventCount or not events.durationMatched then return end

    self.Phase = self.Phase + 1
    self.PhaseSwapTime = now
    self.AzhemothPhaseEvents = nil
    self:StartReminders(self.Phase)
    ScheduleAzhemothCrystalTimers(self)
    local state = self.AzhemothGetSafe
    if state and state.info and (state.info.dur == 0 or state.info.expires > now) then
        state.info.phase = self.Phase
        state.frame = self:DisplayReminder(state.info, false, true)
        if state.frame and state.info.dur == 0 then
            state.onUpdate = state.frame:GetScript("OnUpdate")
            state.frame:SetScript("OnUpdate", nil)
        end
    end
end

