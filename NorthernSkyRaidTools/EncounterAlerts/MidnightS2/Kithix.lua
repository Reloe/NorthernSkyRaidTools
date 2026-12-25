-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3513

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 0 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1304045, sound = "RunOut"}, -- Unspeakable Horrors
    {spellID = 1304526, sound = "Safe"}, -- Light's Embrace
}})

-- /run NSAPI:DebugEncounter(3513)

NSI:RegisterBuiltinAuraGlow("KithixDispels", {
    name = NSI:Loc("Overwhelming Fear"),
    triggerDescription = NSI:Loc("Glows on debuffs dispellable by the player through the raid dispel filter."),
    enabled = false,
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1304046,
    roles = {HEALER = true},
    color = {64 / 255, 1, 1, 1},
    auraFilters = {RaidPlayerDispellable = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false},
})

NSI:RegisterBuiltinAuraGlow("KithixMindsting", {
    name = NSI:Loc("Mindsting"),
    triggerDescription = NSI:Loc("Glows on crowd control debuffs with a maximum total duration of 5 seconds."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1304040,
    roles = {HEALER = true},
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {MaxDuration = 5},
})

NSI:RegisterBuiltinAuraGlow("KithixNullGate", {
    name = NSI:Loc("Null Gate"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 5 seconds."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1308873,
    roles = {HEALER = true},
    color = {0, 1, 0, 1},
    candidateFilters = {isBossAura = true, MaxDuration = 5},
})

NSI:RegisterBuiltinAuraGlow("KithixUnspeakableHorrors", {
    name = NSI:Loc("Unspeakable Horrors"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 6 seconds."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1304045,
    roles = {HEALER = true},
    color = {0, 1, 0, 1},
    candidateFilters = {isBossAura = true, MaxDuration = 6},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local darkDevastationTimers = {23, 43, 66, 132, 152, 175, 241, 261, 284, 350}
    local data = {group = "Kith'ix", internalID = "DarkDevastation", name = "Dark Devastation", text = "Tank-Hit", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1304930,
        textColors = {1, 0, 0, 1}, loadConditions = tankConditions,
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        timers = {
            [16] = darkDevastationTimers,
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Kith'ix", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, phase = 1, TTS = true, TTSTimer = 0, dur = 8, sticky = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        timers = {
            [16] = {23.5, 43.5, 66.5, 132.5, 152.5, 175.5, 241.5, 261.5, 284.5, 350.5},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Kith'ix", internalID = "AoE", name = "AoE", text = "Get Orb", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 10, spellID = 1304424,
        timers = {
            [16] = {36, 78, 145, 187, 254, 296},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Kith'ix", internalID = "Darkness", name = "Darkness", text = "Darkness", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1302951,
        timers = {
            [16] = {57, 166, 275},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Kith'ix", internalID = "Adds", name = "Adds", text = "Adds", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 8, spellID = 1301511,
        timers = {
            [16] = {8, 117, 226, 335},
        },
    }
    self:AddEncounterAlert(data)
end

NSI.DetectPhaseChange[encID] = function(self, e, info, state)
    local now = GetTime()
    if e ~= "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" or state ~= Enum.EncounterTimelineEventState.Canceled or self.Phase ~= 1 or (not self.PhaseSwapTime) or (not (now > self.PhaseSwapTime + 5)) then return end

    table.insert(self.Timelines, now)

    local canceledCount = 0
    for index, timestamp in ipairs(self.Timelines) do
        if now < timestamp + 0.3 then canceledCount = canceledCount + 1 end
    end
    if canceledCount >= 3 then
        self.Phase = 2
        self:StartReminders(self.Phase)
        self.Timelines = {}
        self.PhaseSwapTime = now
    end
end
