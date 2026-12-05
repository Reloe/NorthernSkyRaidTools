local addonName, NSI = ...

-- Echo of Archaedas
local encID = 3546

NSI:RegisterBuiltinAuraGlow("ArchaedasTitanicBarrage", {
    name = NSI:Loc("Archaedas: Titanic Barrage"),
    triggerDescription = NSI:Loc("Glows on Magic debuffs with a maximum total duration of 20 seconds. Only active in Phase 1."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1319739,
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 20, DispelTypes = {Magic = "Enabled"}},
})

NSI:RegisterBuiltinAuraGlow("ArchaedasDirectiveEradicate", {
    name = NSI:Loc("Archaedas: Directive: Eradicate"),
    triggerDescription = NSI:Loc("Glows on crowd control debuffs with a maximum total duration of 6 seconds. Only active in Phase 2."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1333721,
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local data = {group = "Echo of Archaedas", internalID = "Lockdown", name = "Lockdown", text = "Puzzle", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321568,
        phaseTimers = {
            [15] = {[1] = {6.0, 69.0, 132.0}},
            [16] = {[1] = {6.0, 69.0, 132.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "ForgingStrike", name = "Forging Strike", text = "Hit+Knock", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1317329,
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {33.7, 59.4, 90.7, 122.4, 153.7, 185.4, 200.8}},
            [16] = {[1] = {33.7, 59.4, 90.7, 122.4, 153.7, 185.4, 200.8}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 8,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {29.7, 55.4, 86.7, 118.4, 149.7, 181.4, 196.8}, [2] = {19.0, 49.0, 79.0, 109.0, 139.0, 169.0}},
            [16] = {[1] = {29.7, 55.4, 86.7, 118.4, 149.7, 181.4, 196.8}, [2] = {19.0, 49.0, 79.0, 109.0, 139.0, 169.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "DeployConstructs", name = "Deploy Constructs", text = "Adds", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1321060,
        phaseTimers = {
            [15] = {[1] = {41.1, 103.7, 167.3}},
            [16] = {[1] = {41.1, 103.7, 167.3}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "CorruptedCustodian", name = "Corrupted Custodian", text = "Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 4, spellID = 1326117,
        phaseTimers = {
            [15] = {[1] = {213.3, 221.3, 229.3, 237.3}},
            [16] = {[1] = {213.3, 221.3, 229.3, 237.3}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "DarkLightning", name = "Dark Lightning", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325258,
        phaseTimers = {
            [15] = {[1] = {216.0, 226.0, 236.0}},
            [16] = {[1] = {216.0, 226.0, 236.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "EclipsedVerdict", name = "Eclipsed Verdict", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318047,
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[2] = {23.0, 53.0, 83.0, 113.0, 143.0, 173.0}},
            [16] = {[2] = {23.0, 53.0, 83.0, 113.0, 143.0, 173.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "CorruptedMass", name = "Corrupted Mass", text = "Soaks", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1323561,
        phaseTimers = {
            [15] = {[2] = {24.5, 54.5, 84.5, 114.5, 144.5, 174.5}},
            [16] = {[2] = {24.5, 54.5, 84.5, 114.5, 144.5, 174.5}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "DarkenedCosmos", name = "Darkened Cosmos", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1330345,
        phaseTimers = {
            [15] = {[2] = {32.7, 62.5, 93.8, 122.5, 153.0, 182.5}},
            [16] = {[2] = {32.7, 62.5, 93.8, 122.5, 153.0, 182.5}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Echo of Archaedas", internalID = "DirectiveEradicate", name = "Directive: Eradicate", text = "Beams", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1333721,
        phaseTimers = {
            [15] = {[2] = {29.9, 59.5, 79.5, 106.0, 134.5, 153.9, 178.6}},
            [16] = {[2] = {29.9, 59.5, 79.5, 106.0, 134.5, 153.9, 178.6}},
        },
    }
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self)
    self.ArchaedasPhaseEvents = nil
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", false)
end

NSI.EncounterAlertStop[encID] = function(self)
    self.ArchaedasPhaseEvents = nil
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", false)
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or self.Phase ~= 1 then return end

    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then return end
    if not self.ArchaedasPhaseEvents or now - self.ArchaedasPhaseEvents.startTime > 0.3 then
        self.ArchaedasPhaseEvents = {startTime = now, count = 0, durationMatched = false}
    end
    local events = self.ArchaedasPhaseEvents
    events.count = events.count + 1
    if info.duration == 32.5 then events.durationMatched = true end
    if events.count < 3 or not events.durationMatched then return end

    self.Phase = 2
    self.PhaseSwapTime = events.startTime
    self.ArchaedasPhaseEvents = nil
    self:SetBuiltinAuraGlowActive("ArchaedasTitanicBarrage", false)
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", true)
    self:StartReminders(self.Phase)
end

