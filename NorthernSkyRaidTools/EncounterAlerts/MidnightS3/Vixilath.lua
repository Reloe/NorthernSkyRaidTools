-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3543

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1835372400 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1307527, sound = "Taunt", unit = "cotank"}, -- Umbral Formation
    {spellID = 1307527, sound = "Pillar"}, -- Umbral Formation
    {spellID = 1324208, sound = "Pillar"}, -- Unstable Energy
    {spellID = 1324212, sound = "Pillar"}, -- Unstable Energy
    {spellID = 1324214, sound = "Pillar"}, -- Unstable Energy
    {spellID = 1324218, sound = "Pillar"}, -- Unstable Energy
    {spellID = 1308158, sound = "Soak", unit = "raid"}, -- Cosmic Collision
    {spellID = 1308158, sound = "Targeted"}, -- Cosmic Collision
    {spellID = 1308611, sound = "Boss Buffed", unit = "boss1"}, -- Aegisguard Canister
    {spellID = 1308611, sound = "Safe"}, -- Aegisguard Canister
}})

local CollisionFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 8, isBossAura = true}

NSI:RegisterBuiltinAuraGlow("VixilathTargeted", {
    name = NSI:Loc("Vixilath: Cosmic Collision"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 8 seconds."),
    menuIcon = 1308158,
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    color = {0, 1, 0, 1},
    candidateFilters = CollisionFilters,
})

NSI:RegisterBuiltinAuraGlow("VixilathFranticLeap", {
    name = NSI:Loc("Vixilath: Frantic Leap"),
    triggerDescription = NSI:Loc("Glows on crowd control debuffs with a maximum total duration of 2 seconds."),
    menuIcon = 1312506,
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 2},
})

NSI:RegisterBuiltinAuraGlow("VixilathVoidSpit", {
    name = NSI:Loc("Vixilath: Void Spit"),
    triggerDescription = NSI:Loc("Glows on Magic debuffs."),
    menuIcon = 1312261,
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Magic = "Enabled"}},
})

local bossBuffedSettings = NSI:CreateAuraTrackingSettingsDefaults({
    Unit = "boss1", UnitType = "Enemy", SpellIDs = {1308611}, Limit = 1,
    CandidateFilters = {isFromPlayerOrPlayerPet = false},
    Width = 100, Height = 100, Anchor = "CENTER", relativeTo = "CENTER", xOffset = -200, yOffset = 200,
    DurationFontSize = 22,
    loadConditions = {Roles = {TANK = true}, Classes = {}, SpecIDs = {}, Names = {}, EncounterIDs = {}, Difficulties = {}},
})
bossBuffedSettings.CustomTexts[2].Enabled = true
bossBuffedSettings.CustomTexts[2].Text = NSI:Loc("Boss Buffed")
bossBuffedSettings.CustomTexts[2].YOffset = 4
NSI:RegisterBuiltinAuraTracking("VixilathBossBuffed", {
    name = NSI:Loc("Vixilath: Aegisguard Canister"),
    encounterID = encID, group = "Season 3", defaults = bossBuffedSettings,
    defaultAttachTo = "Player",
    attachToEnabledOnly = true,
})

local dmgAmpSettings = NSI:CreateAuraTrackingSettingsDefaults({
    DisplayType = "Icon", HideStackText = true,
    Unit = "boss1", UnitType = "Enemy", SpellIDs = {1308577}, Limit = 1,
    CandidateFilters = {isFromPlayerOrPlayerPet = false},
    Anchor = "CENTER", relativeTo = "CENTER", xOffset = 200, yOffset = 200,
    DurationColor = {1, 1, 1, 1}, DurationFontSize = 22,
})
dmgAmpSettings.CustomTexts[2].Enabled = true
dmgAmpSettings.CustomTexts[2].Text = NSI:Loc("Dmg amp")
dmgAmpSettings.CustomTexts[2].YOffset = 4
NSI:RegisterBuiltinAuraTracking("VixilathDmgAmp", {
    name = NSI:Loc("Vixilath: Colossal Titanshell"),
    encounterID = encID, group = "Season 3", defaults = dmgAmpSettings,
    defaultAttachTo = "Player",
    attachToEnabledOnly = true,
})

local pillarSettings = NSI:CreateAuraTrackingSettingsDefaults({
    CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]],
    ShowBackgroundRing = true,
    DisplayType = "Circle", Unit = "player", TrackingMode = "Filters", PreviewSpellID = 1324208,
    AuraFilters = {Harmful = "Enabled", CrowdControl = "Inverted"}, CandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
    Width = 200, Height = 200, Anchor = "CENTER", relativeTo = "CENTER", xOffset = 0, yOffset = 0,
    RingColor = {1, 0, 0, 1}, HideDurationText = false, HideStackText = true,
    DurationColor = {1, 1, 1, 1}, DurationFontSize = 24,
    DurationAnchorPoint = "CENTER", DurationXOffset = 0, DurationYOffset = 0,
})
pillarSettings.CustomTexts[1].Enabled = true
pillarSettings.CustomTexts[1].Anchor = "TOP"
pillarSettings.CustomTexts[1].relativeTo = "BOTTOM"
pillarSettings.CustomTexts[1].YOffset = -4
pillarSettings.CustomTexts[1].Text = NSI:Loc("Drop Pillar")
NSI:RegisterBuiltinAuraTracking("VixilathDropPillar", {
    name = NSI:Loc("Vixilath: Unstable Energy"),
    encounterID = encID, group = "Season 3", defaults = pillarSettings,
})

local collisionLoadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}}
local targetedSettings = NSI:CreateAuraTrackingSettingsDefaults({
    DisplayType = "Circle", Unit = "player", TrackingMode = "Filters", PreviewSpellID = 1308158,
    AuraFilters = {Harmful = "Enabled"}, CandidateFilters = CollisionFilters,
    CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]], ShowBackgroundRing = true,
    Width = 200, Height = 200, Anchor = "CENTER", relativeTo = "CENTER", xOffset = 0, yOffset = 0,
    RingColor = {0, 1, 0, 1}, HideDurationText = false, HideStackText = true, HideTooltip = true,
    DurationColor = {1, 1, 1, 1}, DurationFontSize = 24,
    loadConditions = collisionLoadConditions,
})
targetedSettings.CustomTexts[1].Enabled = true
targetedSettings.CustomTexts[1].Text = NSI:Loc("Targeted") .. " -"
NSI:RegisterBuiltinAuraTracking("VixilathTargeted", {
    name = NSI:Loc("Vixilath: Cosmic Collision (Targeted)"),
    encounterID = encID, group = "Season 3", defaults = targetedSettings,
})

local soakSettings = NSI:CreateAuraTrackingSettingsDefaults({
    DisplayType = "Icon", Unit = "raid", TrackingMode = "Filters", PreviewSpellID = 1308158, Limit = 1,
    AuraFilters = {Harmful = "Enabled"}, CandidateFilters = CollisionFilters,
    loadConditions = collisionLoadConditions,
})
soakSettings.CustomTexts[2].Enabled = true
soakSettings.CustomTexts[2].Text = NSI:Loc("Soak")
soakSettings.CustomTexts[2].YOffset = 4
NSI:RegisterBuiltinAuraTracking("VixilathRaidSoak", {
    name = NSI:Loc("Vixilath: Cosmic Collision (Raid Soak)"),
    encounterID = encID, group = "Season 3", defaults = soakSettings,
    previewSpellIDs = {1308158}, defaultAttachTo = "Player", attachToEnabledOnly = true,
    sharedUnitAnchor = true, excludePlayerFromRaid = true,
})

local cannonSpellLabels = {
    [1308933] = NSI:Loc("No Break"),
    [1308929] = NSI:Loc("No Shield"),
    [1308931] = NSI:Loc("No Amp"),
}
local cannons = {
    {
        key = "VixilathLeftCannon", name = NSI:Loc("Vixilath: Left Cannon"),
        title = NSI:Loc("Left Cannon:"), unit = "boss3", xOffset = -500,
    },
    {
        key = "VixilathRightCannon", name = NSI:Loc("Vixilath: Right Cannon"),
        title = NSI:Loc("Right Cannon:"), unit = "boss2", xOffset = 500,
    },
}
for index, cannon in ipairs(cannons) do
    NSI:RegisterBuiltinAuraTracking(cannon.key, {
        name = cannon.name, title = cannon.title,
        encounterID = encID, group = "Season 3", spellLabels = cannonSpellLabels, enabled = false,
        defaults = {
            DisplayType = "Bar", Width = 350, Height = 50, GrowDirection = "DOWN", GridGrowDirection = "RIGHT", Spacing = 4,
            BarColor = {0, 0, 0, 0}, BarBackgroundColor = {0, 0, 0, 0}, BorderSize = 0,
            AuraNameEnabled = true, AuraNameFontSize = 38, AuraNameXOffset = 8,
            DurationFormat = "MinutesSeconds", DurationColor = {1, 1, 1, 1},
            DurationFontSize = 38, DurationAnchorPoint = "LEFT", DurationXOffset = 8,
            Unit = cannon.unit, UnitType = "Friendly", SpellIDs = {1308931, 1308929, 1308933}, Limit = 3,
            CandidateFilters = {isFromPlayerOrPlayerPet = false},
            xOffset = cannon.xOffset, yOffset = 400,
        },
    })
end

NSI.EncounterPreviewTimings[encID] = function(difficultyID)
    if difficultyID == 15 then
        return {phases = {}, alerts = {}}
    elseif difficultyID == 16 then
        return {
            phases = {},
            alerts = {OracleSpawnRight = {23.01, 360.51}, OracleSpawnLeft = {191.63}},
        }
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    self:AddEncounterAlert({group = "Vixilath", internalID = "TankHit", name = "Voidclaw Slam", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1307463,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {9.2, 29.1, 67.3, 86.7, 106.6, 126.8, 146.7, 168.7, 188.6, 229.3, 248.8, 275.9, 295.8, 316.0, 336.1, 356.8, 376.9, 417.3, 439.3}},
            [16] = {[1] = {9.2, 28.6, 66.4, 85.8, 105.2, 125.9, 145.3, 164.7, 184.2, 204.5, 242.5, 262.3, 281.7, 301.6, 321.0, 340.5, 360.0, 397.6, 417.0, 436.4}},
        },
    })

    self:AddEncounterAlert({group = "Vixilath", internalID = "Beam", name = "Omega Beam", text = "Beam", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1308392,
        textColors = {1, 0, 0, 1},
        phaseTimers = {
            [15] = {[1] = {47.1, 215.5, 386.4}},
            [16] = {[1] = {46.6, 215.5, 384.0}},
        },
    })

    self:AddEncounterAlert({group = "Vixilath", internalID = "Debuffs", name = "Unstable Energy", text = "Pillars", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1307616,
        phaseTimers = {
            [15] = {[1] = {6.5, 62.2, 100.3, 137.6, 175.8, 231.5, 269.3, 306.5, 344.4, 400.0, 437.9}},
            [16] = {[1] = {6.6, 62.5, 100.1, 137.8, 175.5, 231.4, 271.8, 309.9, 347.6, 403.4}},
        },
    })

    self:AddEncounterAlert({group = "Vixilath", internalID = "CannonReady", name = "Cannon Primed!", text = "Cannon", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308560,
        phaseTimers = {
            [15] = {[1] = {19.8, 96.5, 184.6, 264.3, 355.3, 435.3}},
            [16] = {[1] = {19.1, 95.7, 184.4, 263.7, 352.9, 433.0}},
        },
    })

    self:AddEncounterAlert({group = "Vixilath", internalID = "OracleSpawnRight", name = "Oracle Spawn (Right)", text = "Oracle Right", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1327373,
        difficulties = {16}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = "Vixilath", internalID = "OracleSpawnLeft", name = "Oracle Spawn (Left)", text = "Oracle Left", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1327373,
        difficulties = {16}, isSpecialDisplay = true,
    })
end

NSI.EncounterAlertStart[encID] = function(self)
    local difficultyID = self:DifficultyCheck({16})
    if not difficultyID then return end

    local previousTimerTime
    local nextSpawnRight = true
    self:EncounterFunction("VixilathOracleSpawn", function(frame, event, info)
        if info.source ~= Enum.EncounterTimelineEventSource.Encounter or info.duration ~= 15 then return end

        local now = GetTime()
        local gap = previousTimerTime and now - previousTimerTime
        previousTimerTime = now
        -- The Oracle timer follows the cannon timer by four seconds on pull and seven to eight seconds on later cycles.
        if not gap or (math.abs(gap - 4) > 0.5 and (gap < 6.5 or gap > 8.5)) then return end
        previousTimerTime = nil

        local alertID = nextSpawnRight and "OracleSpawnRight" or "OracleSpawnLeft"
        nextSpawnRight = not nextSpawnRight

        local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
        local alert = alerts and alerts[alertID]
        if not alert or not alert.enabled then return end

        local spawnTime = now + info.duration
        self.VixilathOracleSpawnTimer = C_Timer.NewTimer(math.max(info.duration - alert.dur, 0), function()
            self.VixilathOracleSpawnTimer = nil
            local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
            local alert = alerts and alerts[alertID]
            if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end

            local remaining = spawnTime - GetTime()
            if remaining <= 0 then return end
            local data = CopyTable(alert)
            data.dur = math.min(data.dur, remaining)
            data.phase = self.Phase
            self:DisplayReminder(self:CreateReminder(data))
        end)
    end)
    self:EncounterRegister("VixilathOracleSpawn", "ENCOUNTER_TIMELINE_EVENT_ADDED", true)
end

NSI.EncounterAlertStop[encID] = function(self)
    if self.VixilathOracleSpawnTimer then
        self.VixilathOracleSpawnTimer:Cancel()
        self.VixilathOracleSpawnTimer = nil
    end
    if self.EncounterFrames and self.EncounterFrames.VixilathOracleSpawn then
        self:EncounterRegister("VixilathOracleSpawn", "ENCOUNTER_TIMELINE_EVENT_ADDED", false)
    end
end
