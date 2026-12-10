local addonName, NSI = ...
if NSI.CurrentMidnightSeason ~= 3 then return end

-- Forgewatcher Eccutus
local encID = 3542
local MatrixTime = 13.0
local WeaponTimes = {20.0, 50.0, 78.0}
local AlignmentBladeFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 11, DispelTypes = {Magic = "Enabled"}}

NSI:RegisterBuiltinAuraGlow("ForgewatcherDispel", {
    name = NSI:Loc("Forgewatcher Eccutus: Alignment Blade"),
    triggerDescription = NSI:Loc("Glows on Magic debuffs with a maximum total duration of 11 seconds."),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1321121,
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = AlignmentBladeFilters,
})

NSI:RegisterBuiltinAuraTracking("ForgewatcherDispel", {
    name = NSI:Loc("Forgewatcher Eccutus: Alignment Blade"),
    encounterID = encID,
    group = "Season 3",
    defaults = {
        DisplayType = "Text", AuraNameEnabled = false, HideTooltip = true,
        Unit = "player", TrackingMode = "Filters", PreviewSpellID = 1321121,
        Anchor = "CENTER", relativeTo = "CENTER", CustomAnchorFrame = "UIParent", xOffset = 0, yOffset = 0,
        AuraFilters = {Harmful = "Enabled"}, CandidateFilters = AlignmentBladeFilters,
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Get Dispelled"), FontSize = 32, Anchor = "CENTER", relativeTo = "CENTER"},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local healerConditions = self:DefaultLoadConditions()
    healerConditions.Roles.HEALER = true

    local data = {group = "Forgewatcher Eccutus", internalID = "Frontal", name = "Hammer of Conviction", text = "Frontal", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319247,
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you are not a tank or have threat on boss1.",
            func = [[return function() if UnitGroupRolesAssigned("player") ~= "TANK" then return true end local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {44.0, 74.0}, [2] = {44.0, 74.0}, [3] = {44.0, 74.0}},
            [16] = {[1] = {44.0, 74.0}, [2] = {44.0, 74.0}, [3] = {44.0, 74.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {44.5, 74.5}, [2] = {44.5, 74.5}, [3] = {44.5, 74.5}},
            [16] = {[1] = {44.5, 74.5}, [2] = {44.5, 74.5}, [3] = {44.5, 74.5}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Debuffs", name = "Titanic Matrices", text = "Matrices", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1323408,
        -- The player debuff applies during the cast and is absent from the combat log.
        phaseTimers = {
            [15] = {[1] = {MatrixTime}, [2] = {MatrixTime}, [3] = {MatrixTime}},
            [16] = {[1] = {MatrixTime}, [2] = {MatrixTime}, [3] = {MatrixTime}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "MatrixTargeted", name = "Titanic Matrices (Targeted)", text = "Drop Matrix", DisplayType = "Text", encID = encID, TTS = true, dur = 4.8, Decimals = 5,
        difficulties = {15, 16}, phases = {1, 2, 3}, isSpecialDisplay = true,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Blades", name = "Alignment Blade", text = "Blades", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1334330,
        phaseTimers = {
            [15] = {[1] = {20.0, 50.0, 78.0}},
            [16] = {[1] = {20.0, 50.0, 78.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Arrows", name = "Constellating Arrow", text = "Arrows", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321081,
        phaseTimers = {
            [15] = {[2] = CopyTable(WeaponTimes)},
            [16] = {[2] = CopyTable(WeaponTimes)},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "ArrowsTargeted", name = "Constellating Arrow (Targeted)", text = "Targeted", DisplayType = "Text", encID = encID, phase = 2, TTS = true, dur = 10, spellID = 1321081,
        difficulties = {15, 16}, isSpecialDisplay = true,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Staff", name = "Cynosure Staff", text = "Staff", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325999,
        phaseTimers = {
            [15] = {[3] = CopyTable(WeaponTimes)},
            [16] = {[3] = CopyTable(WeaponTimes)},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "StaffTargeted", name = "Cynosure Staff (Targeted)", text = "Targeted", DisplayType = "Text", encID = encID, phase = 3, TTS = true, dur = 11.8, spellID = 1325999,
        difficulties = {15, 16}, isSpecialDisplay = true,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "CelestialStatic", name = "Celestial Static", text = "Celestial Static", DisplayType = "Text", encID = encID, TTS = false, dur = 3, spellID = 1318610,
        loadConditions = healerConditions,
        phaseTimers = {
            [15] = {[1] = {3}, [2] = {3}, [3] = {3}},
            [16] = {[1] = {3}, [2] = {3}, [3] = {3}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "LensFlare", name = "Lens Flare", text = "Lens Flare", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319070,
        phaseTimers = {
            [15] = {[1] = {98}, [2] = {98}, [3] = {98}},
            [16] = {[1] = {98}, [2] = {98}, [3] = {98}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "DmgAmp", name = "Protocol: Forge Order", text = "Dmg amp inc", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321646,
        phaseTimers = {
            [15] = {[1] = {112.8}, [2] = {112.8}, [3] = {114.1}},
            [16] = {[1] = {112.3}, [2] = {112.9}, [3] = {112.1}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "DmgAmpTimer", name = "Protocol: Forge Order duration", text = "Dmg amp", DisplayType = "Bar", encID = encID, TTS = false, dur = 35, spellID = 1321646,
        phaseTimers = {
            [15] = {[1] = {147.8}, [2] = {147.8}},
            [16] = {[1] = {147.3}, [2] = {147.9}},
        },
    }
    self:AddEncounterAlert(data)

    for difficultyID, duration in pairs({[15] = 27, [16] = 29}) do
        local data = {group = "Forgewatcher Eccutus", internalID = "DmgAmpTimerFinal", name = "Protocol: Forge Order duration (Phase 3)", text = "Dmg amp", DisplayType = "Bar", encID = encID, TTS = false, dur = duration, spellID = 1321646,
            phaseTimers = {[difficultyID] = {[3] = {141.1}}},
        }
        self:AddEncounterAlert(data)
    end

    local data = {group = "Forgewatcher Eccutus", internalID = "ValdenarPerfected", name = "Val'denar Perfected", text = "Enrage", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325070,
        phaseTimers = {
            [15] = {[3] = {142.1}},
            [16] = {[3] = {142.1}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Forgewatcher Eccutus", internalID = "Lines", name = "Containment Field", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319227,
        phaseTimers = {
            [15] = {[1] = {48}, [2] = {48}, [3] = {48}},
            [16] = {[1] = {37}, [2] = {37}, [3] = {37}},
        },
    }
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self)
    self.ForgewatcherPhaseEvents = nil
    local difficultyID = self:DifficultyCheck({15, 16})
    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
    if not alerts or not (alerts.MatrixTargeted or alerts.ArrowsTargeted or alerts.StaffTargeted) then return end

    local lastTargetedCast
    self:EncounterFunction("ForgewatcherTargeted", function(frame, event, warning)
        local elapsed = GetTime() - self.PhaseSwapTime
        local isMediumFiveSecondWarning = warning.duration == 5 and warning.severity == Enum.EncounterEventSeverity.Medium
        local alertID, castTime
        -- Matrices and Staff share a warning signature, so match their separate timing windows.
        if isMediumFiveSecondWarning and elapsed >= MatrixTime - 0.5 and elapsed <= MatrixTime + 1.5 then
            alertID, castTime = "MatrixTargeted", MatrixTime
        elseif self.Phase == 2 or (self.Phase == 3 and isMediumFiveSecondWarning) then
            for _, weaponTime in ipairs(WeaponTimes) do
                if elapsed >= weaponTime - 0.5 and elapsed <= weaponTime + 1.5 then
                    alertID = self.Phase == 2 and "ArrowsTargeted" or "StaffTargeted"
                    castTime = weaponTime
                    break
                end
            end
        end
        if not castTime then return end

        local castStart = self.PhaseSwapTime + castTime
        if lastTargetedCast == castStart then return end

        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
        local alert = alerts and alerts[alertID]
        if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end

        lastTargetedCast = castStart
        self:DisplayReminder(self:CreateReminder(alert))
    end)
    self:EncounterRegister("ForgewatcherTargeted", "ENCOUNTER_WARNING", true)
end

NSI.EncounterAlertStop[encID] = function(self)
    self.ForgewatcherPhaseEvents = nil
    if self.EncounterFrames and self.EncounterFrames.ForgewatcherTargeted then
        self:EncounterRegister("ForgewatcherTargeted", "ENCOUNTER_WARNING", false)
    end
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or not info or self.Phase >= 3 then return end

    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then return end
    if not self.ForgewatcherPhaseEvents or now - self.ForgewatcherPhaseEvents.startTime > 0.3 then
        self.ForgewatcherPhaseEvents = {startTime = now, count = 0, durationMatched = false}
    end
    local events = self.ForgewatcherPhaseEvents
    events.count = events.count + 1
    if math.abs(info.duration - 98) <= 0.01 then events.durationMatched = true end
    if events.count < 5 or not events.durationMatched then return end

    self.Phase = self.Phase + 1
    self.PhaseSwapTime = events.startTime
    self.ForgewatcherPhaseEvents = nil
    self:StartReminders(self.Phase)
end

