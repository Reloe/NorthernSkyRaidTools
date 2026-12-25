-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3542

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 2018909640 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1321121, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
    {spellID = 1326794, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
    {spellID = 1326795, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
    {spellID = 1326797, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
    {spellID = 1323845, sound = "Beam"}, -- Energy Beam
}})

local MatrixTime = 13.0
local ForgeOrderWarningTime = 111
local ForgeOrderDuration = 45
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
        DisplayType = "Text", AuraNameEnabled = false, HideDurationText = false, HideTooltip = true,
        DurationColor = {1, 1, 1, 1}, DurationFontSize = 24, DurationYOffset = -28,
        Unit = "player", TrackingMode = "Filters", PreviewSpellID = 1321121,
        Anchor = "CENTER", relativeTo = "CENTER", CustomAnchorFrame = "UIParent", xOffset = 0, yOffset = 0,
        AuraFilters = {Harmful = "Enabled"}, CandidateFilters = AlignmentBladeFilters,
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Get Dispelled"), FontSize = 32, Anchor = "CENTER", relativeTo = "CENTER"},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

NSI.EncounterPreviewTimings[encID] = function(difficultyID)
    if difficultyID == 15 then
        return {
            phases = {[1.5] = 112.81, [2] = 157.83, [2.5] = 270.34, [3] = 315.35, [3.5] = 428},
            alerts = {
                MatrixTargeted = {17.8, 175.63, 333.15},
                ArrowsTargeted = {187.83, 217.83, 245.83},
                StaffTargeted = {347.15, 377.15, 405.15},
            },
        }
    elseif difficultyID == 16 then
        return {
            phases = {[1.5] = 122.76, [2] = 167.78, [2.5] = 290.54, [3] = 335.56, [3.5] = 458.22},
            alerts = {
                MatrixTargeted = {17.8, 147.56, 185.58, 315.34, 353.36, 483.02},
                ArrowsTargeted = {197.78, 227.78, 255.78},
                StaffTargeted = {367.36, 397.36, 425.36},
            },
        }
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Frontal", name = "Hammer of Conviction", text = "Frontal", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319247,
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you are not a tank or have threat on boss1.",
            func = [[return function() if UnitGroupRolesAssigned("player") ~= "TANK" then return true end local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {44.0, 74.0}, [2] = {44.0, 74.0}, [3] = {44.0, 74.0}},
            [16] = {[1] = {44.0, 74.0}, [2] = {44.0, 74.0}, [3] = {44.0, 74.0}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {44.5, 74.5}, [2] = {44.5, 74.5}, [3] = {44.5, 74.5}},
            [16] = {[1] = {44.5, 74.5}, [2] = {44.5, 74.5}, [3] = {44.5, 74.5}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Debuffs", name = "Titanic Matrices", text = "Matrices", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1323408,
        -- The player debuff applies during the cast and is absent from the combat log.
        phaseTimers = {
            [15] = {[1] = {MatrixTime}, [2] = {MatrixTime}, [3] = {MatrixTime}},
            [16] = {[1] = {MatrixTime}, [2] = {MatrixTime}, [3] = {MatrixTime}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "MatrixTargeted", name = "Titanic Matrices (Targeted)", text = "Drop Matrix", DisplayType = "Text", encID = encID, TTS = true, dur = 4.8, Decimals = 5, spellID = 1323778,
        difficulties = {15, 16}, phases = {1, 1.5, 2, 2.5, 3, 3.5}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Blades", name = "Alignment Blade", text = "Blades", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1334330,
        phaseTimers = {
            [15] = {[1] = {20.0, 50.0, 78.0}},
            [16] = {[1] = {20.0, 50.0, 78.0}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Arrows", name = "Constellating Arrow", text = "Arrows", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321081,
        phaseTimers = {
            [15] = {[2] = CopyTable(WeaponTimes)},
            [16] = {[2] = CopyTable(WeaponTimes)},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "ArrowsTargeted", name = "Constellating Arrow (Targeted)", text = "Targeted", DisplayType = "Text", encID = encID, phase = 2, TTS = true, dur = 10, spellID = 1321081,
        difficulties = {15, 16}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Staff", name = "Cynosure Staff", text = "Staff", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325999,
        phaseTimers = {
            [15] = {[3] = CopyTable(WeaponTimes)},
            [16] = {[3] = CopyTable(WeaponTimes)},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "StaffTargeted", name = "Cynosure Staff (Targeted)", text = "Targeted", DisplayType = "Text", encID = encID, phase = 3, TTS = true, dur = 11.8, spellID = 1325999,
        difficulties = {15, 16}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Soak", name = "Stellar Reordering", text = "Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 6.1, spellID = 1331867,
        phaseTimers = {
            [16] = {
                [1] = {36.7, 50.1, 66.7, 80.1, 94.7},
                [2] = {36.1, 50.1, 66.1, 80.1, 94.1},
                [3] = {38.1, 50.1, 68.1, 80.1, 96.1},
            },
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "LensFlare", name = "Lens Flare", text = "Lens Flare", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319070,
        phaseTimers = {
            [15] = {[1] = {98}, [2] = {98}, [3] = {98}},
            [16] = {[1] = {98}, [2] = {98}, [3] = {98}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "DmgAmp", name = "Protocol: Forge Order", text = "Dmg amp inc", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321646,
        phaseTimers = {
            [15] = {[1] = {ForgeOrderWarningTime}, [2] = {ForgeOrderWarningTime}, [3] = {ForgeOrderWarningTime}},
            [16] = {[1] = {ForgeOrderWarningTime}, [2] = {ForgeOrderWarningTime}, [3] = {ForgeOrderWarningTime}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "DmgAmpTimer", name = "Protocol: Forge Order duration", text = "Dmg amp", DisplayType = "Bar", encID = encID, TTS = false, dur = ForgeOrderDuration, spellID = 1321646,
        Version = {versionNumber = 1, [1] = {dur = ForgeOrderDuration}},
        phaseTimers = {
            [15] = {[1.5] = {ForgeOrderDuration}, [2.5] = {ForgeOrderDuration}, [3.5] = {27}},
            [16] = {[1.5] = {ForgeOrderDuration}, [2.5] = {ForgeOrderDuration}, [3.5] = {ForgeOrderDuration}},
        },
    })

    self:AddEncounterAlert({group = "Forgewatcher Eccutus", internalID = "Lines", name = "Containment Field", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1319227,
        phaseTimers = {
            [15] = {[1] = {48}, [2] = {48}, [3] = {48}},
            [16] = {[1] = {37}, [1.5] = {15}, [2] = {37}, [2.5] = {15}, [3] = {37}, [3.5] = {15}},
        },
    })
end

NSI.EncounterAlertStart[encID] = function(self)
    self.ForgewatcherPhaseEvents = nil
    self.ForgewatcherAwaitingEnrage = nil
    local difficultyID = self:DifficultyCheck({15, 16})
    if not difficultyID then return end

    local warnedPhase
    self:EncounterFunction("ForgewatcherForgeOrder", function(frame, event, unit, castGUID, spellID)
        if self.Phase % 1 ~= 0 then return end
        if issecretvalue(spellID) then
            -- The warning precedes Forge Order even when the channel is delayed past the last timeline event.
            if warnedPhase ~= self.Phase or self:GetActiveEncounterTimelineEventCount() ~= 0 then return end
        elseif spellID ~= 1321646 then
            return
        end

        self.Phase = self.Phase + 0.5
        self.PhaseSwapTime = GetTime()
        self.ForgewatcherPhaseEvents = nil
        self.ForgewatcherAwaitingEnrage = self.Phase == 3.5 and difficultyID == 16
        self:StartReminders(self.Phase)
    end)
    self:EncounterRegister("ForgewatcherForgeOrder", "UNIT_SPELLCAST_CHANNEL_START", true, "boss1")

    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
    local hasTargetedAlerts = alerts and (alerts.MatrixTargeted or alerts.ArrowsTargeted or alerts.StaffTargeted)

    local lastTargetedCast
    self:EncounterFunction("ForgewatcherTargeted", function(frame, event, warning)
        local phase = self.Phase
        local intermission = phase % 1 ~= 0
        local isMediumWarning = warning.severity == Enum.EncounterEventSeverity.Medium
        local isForgeOrderWarning = not intermission and isMediumWarning and warning.duration == 3.5
        if not isForgeOrderWarning and not hasTargetedAlerts then return end

        local now = GetTime()
        local elapsed = now - self.PhaseSwapTime
        if isForgeOrderWarning and elapsed >= ForgeOrderWarningTime - 0.5 then
            warnedPhase = phase
            return
        end
        if not hasTargetedAlerts then return end

        local isMediumFiveSecondWarning = warning.duration == 5 and isMediumWarning
        local alertID, castTime
        if intermission then
            -- Mythic Matrices land 25–27 seconds into Forge Order, five seconds after targeting.
            if difficultyID ~= 16 or not isMediumFiveSecondWarning or elapsed < 20 or elapsed > 23 then return end
            alertID, castTime = "MatrixTargeted", 20
        elseif isMediumFiveSecondWarning and elapsed >= MatrixTime - 0.5 and elapsed <= MatrixTime + 1.5 then
            alertID, castTime = "MatrixTargeted", MatrixTime
        elseif phase == 2 or (phase == 3 and isMediumFiveSecondWarning) then
            for _, weaponTime in ipairs(WeaponTimes) do
                if elapsed >= weaponTime - 0.5 and elapsed <= weaponTime + 1.5 then
                    alertID = phase == 2 and "ArrowsTargeted" or "StaffTargeted"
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
        local info = self:CreateReminder(alert)
        info.phase = self.Phase
        if alertID == "ArrowsTargeted" then
            -- The personal warning arrives after the ten-second Arrow debuff has started.
            info.dur = castStart + info.dur - now
            if info.dur <= 0 then return end
        end
        self:DisplayReminder(info)
    end)
    self:EncounterRegister("ForgewatcherTargeted", "ENCOUNTER_WARNING", true)
end

NSI.EncounterAlertStop[encID] = function(self)
    self.ForgewatcherPhaseEvents = nil
    self.ForgewatcherAwaitingEnrage = nil
    if self.EncounterFrames and self.EncounterFrames.ForgewatcherForgeOrder then
        self:EncounterRegister("ForgewatcherForgeOrder", "UNIT_SPELLCAST_CHANNEL_START", false)
        self:EncounterRegister("ForgewatcherTargeted", "ENCOUNTER_WARNING", false)
    end
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or not info then return end

    if self.Phase >= 3 then
        if not self.ForgewatcherAwaitingEnrage or math.abs(info.duration - 1) > 0.01 then return end

        -- Forge Order ends when the one-second Val'denar Perfected cast is queued.
        self.ForgewatcherAwaitingEnrage = nil
        local reminders = self.ProcessedReminder and self.ProcessedReminder[encID]
        for index, reminder in ipairs(reminders and reminders[self.Phase] or {}) do
            if reminder.ReloeReminder and reminder.internalID == "DmgAmpTimer" then
                local timer = self.ReminderTimer and self.ReminderTimer[index]
                if timer then
                    timer:Cancel()
                    self.ReminderTimer[index] = nil
                end

                local activeFrame
                for _, frame in ipairs(self["Reminder" .. reminder.DisplayType] or {}) do
                    if frame.info == reminder and frame:IsShown() then
                        activeFrame = frame
                        break
                    end
                end
                self:HideReminder(reminder, activeFrame)
            end
        end
        return
    end

    local now = GetTime()
    if self.Phase % 1 == 0 and now < self.PhaseSwapTime + 10 then return end
    if not self.ForgewatcherPhaseEvents or now - self.ForgewatcherPhaseEvents.startTime > 0.3 then
        self.ForgewatcherPhaseEvents = {startTime = now, count = 0, durationMatched = false}
    end
    local events = self.ForgewatcherPhaseEvents
    events.count = events.count + 1
    if math.abs(info.duration - 98) <= 0.01 then events.durationMatched = true end
    if events.count < 5 or not events.durationMatched then return end

    self.Phase = math.floor(self.Phase) + 1
    self.PhaseSwapTime = events.startTime
    self.ForgewatcherPhaseEvents = nil
    self:StartReminders(self.Phase)
end

