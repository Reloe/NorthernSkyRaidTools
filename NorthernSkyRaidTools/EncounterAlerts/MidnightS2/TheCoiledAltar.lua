-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

-- The Coiled Altar (3429)

local encID = 3429

local finalMaxHealth = { boss1 = 1154098214, boss2 = 376085795 }
NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 450819625, boss2 = 316038500 },
    maxHealthByPhase = { [2.5] = finalMaxHealth, [3] = finalMaxHealth },
    thresholds = {
        {phase = 1, time = 0, unit = "boss1", expected = 100},
        {phase = 1, time = 10, unit = "boss1", expected = 92.5},
        {phase = 1, time = 20, unit = "boss1", expected = 79.5},
        {phase = 1, time = 30, unit = "boss1", expected = 72.1},
        {phase = 1, time = 40, unit = "boss1", expected = 66.6},
        {phase = 1, time = 50, unit = "boss1", expected = 63.4},
        {phase = 1, time = 60, unit = "boss1", expected = 59},
        {phase = 1, time = 70, unit = "boss1", expected = 54.5},
        {phase = 1, time = 80, unit = "boss1", expected = 49.5},
        {phase = 1, time = 90, unit = "boss1", expected = 45.4},
        {phase = 1, time = 100, unit = "boss1", expected = 41.3},
        {phase = 1, time = 110, unit = "boss1", expected = 34.8},
        {phase = 1, time = 120, unit = "boss1", expected = 30.8},
        {phase = 1, time = 130, unit = "boss1", expected = 24.6},
        {phase = 1, time = 140, unit = "boss1", expected = 17.7},
        {phase = 1, time = 150, unit = "boss1", expected = 10.6},
        {phase = 1, time = 160, unit = "boss1", expected = 5},
        {phase = 1, time = 170, unit = "boss1", expected = 0},
        {phase = 2, time = 0, unit = "boss2", expected = 100},
        {phase = 2, time = 10, unit = "boss2", expected = 96},
        {phase = 2, time = 20, unit = "boss2", expected = 89},
        {phase = 2, time = 30, unit = "boss2", expected = 82.2},
        {phase = 2, time = 40, unit = "boss2", expected = 75.8},
        {phase = 2, time = 50, unit = "boss2", expected = 70.3},
        {phase = 2, time = 60, unit = "boss2", expected = 64.4},
        {phase = 2, time = 70, unit = "boss2", expected = 59.2},
        {phase = 2, time = 80, unit = "boss2", expected = 59.2},
        {phase = 2, time = 90, unit = "boss2", expected = 49.5},
        {phase = 2, time = 100, unit = "boss2", expected = 43.8},
        {phase = 2, time = 110, unit = "boss2", expected = 39.9},
        {phase = 2, time = 120, unit = "boss2", expected = 34.5},
        {phase = 2, time = 130, unit = "boss2", expected = 30},
        {phase = 2, time = 140, unit = "boss2", expected = 25.1},
        {phase = 2, time = 150, unit = "boss2", expected = 20.3},
        {phase = 2, time = 155, unit = "boss2", expected = 18},
        {phase = 2, time = 165, unit = "boss2", expected = 18},
        {phase = 2, time = 170, unit = "boss2", expected = 15.7},
        {phase = 2, time = 180, unit = "boss2", expected = 10.3},
        {phase = 2, time = 190, unit = "boss2", expected = 5.9},
        {phase = 2, time = 200, unit = "boss2", expected = 3.3},
        {phase = 2, time = 210, unit = "boss2", expected = 1.6},
        {phase = 2, time = 214, unit = "boss2", expected = 0},
        {phase = 2.5, time = 0, unit = "boss1", expected = 0},
        {phase = 2.5, time = 5, unit = "boss1", expected = 8},
        {phase = 2.5, time = 10, unit = "boss1", expected = 11.6},
        {phase = 2.5, time = 15, unit = "boss1", expected = 13.1},
        {phase = 2.5, time = 20, unit = "boss1", expected = 16.1},
        {phase = 2.5, time = 25, unit = "boss1", expected = 20},
        {phase = 2.5, time = 30, unit = "boss1", expected = 24.7},
        {phase = 2.5, time = 35, unit = "boss1", expected = 30.7},
        {phase = 3, time = 0, unit = "boss1", expected = 30.7},
        {phase = 3, time = 0, unit = "boss2", expected = 69.7},
        {phase = 3, time = 10, unit = "boss1", expected = 28.3},
        {phase = 3, time = 10, unit = "boss2", expected = 67.5},
        {phase = 3, time = 20, unit = "boss1", expected = 26.5},
        {phase = 3, time = 20, unit = "boss2", expected = 64.7},
        {phase = 3, time = 30, unit = "boss1", expected = 25.1},
        {phase = 3, time = 30, unit = "boss2", expected = 62.2},
        {phase = 3, time = 40, unit = "boss1", expected = 23.8},
        {phase = 3, time = 40, unit = "boss2", expected = 59.1},
        {phase = 3, time = 50, unit = "boss1", expected = 22.5},
        {phase = 3, time = 50, unit = "boss2", expected = 59},
        {phase = 3, time = 60, unit = "boss1", expected = 21.5},
        {phase = 3, time = 60, unit = "boss2", expected = 56.1},
        {phase = 3, time = 70, unit = "boss1", expected = 20.6},
        {phase = 3, time = 70, unit = "boss2", expected = 52.9},
        {phase = 3, time = 80, unit = "boss1", expected = 19},
        {phase = 3, time = 80, unit = "boss2", expected = 49.9},
        {phase = 3, time = 90, unit = "boss1", expected = 17.1},
        {phase = 3, time = 90, unit = "boss2", expected = 46.3},
        {phase = 3, time = 100, unit = "boss1", expected = 14.9},
        {phase = 3, time = 100, unit = "boss2", expected = 42.4},
        {phase = 3, time = 110, unit = "boss1", expected = 12.8},
        {phase = 3, time = 110, unit = "boss2", expected = 39.2},
        {phase = 3, time = 120, unit = "boss1", expected = 11.2},
        {phase = 3, time = 120, unit = "boss2", expected = 36.8},
        {phase = 3, time = 130, unit = "boss1", expected = 9.7},
        {phase = 3, time = 130, unit = "boss2", expected = 34.4},
        {phase = 3, time = 140, unit = "boss1", expected = 8.2},
        {phase = 3, time = 140, unit = "boss2", expected = 31.6},
        {phase = 3, time = 150, unit = "boss1", expected = 6.3},
        {phase = 3, time = 150, unit = "boss2", expected = 28.6},
        {phase = 3, time = 160, unit = "boss1", expected = 5.3},
        {phase = 3, time = 160, unit = "boss2", expected = 23.5},
        {phase = 3, time = 170, unit = "boss1", expected = 4.1},
        {phase = 3, time = 170, unit = "boss2", expected = 18.5},
        {phase = 3, time = 180, unit = "boss1", expected = 2.7},
        {phase = 3, time = 180, unit = "boss2", expected = 12.2},
        {phase = 3, time = 190, unit = "boss1", expected = 1.6},
        {phase = 3, time = 190, unit = "boss2", expected = 8.1},
        {phase = 3, time = 200, unit = "boss1", expected = 0.2},
        {phase = 3, time = 200, unit = "boss2", expected = 4.4},
        {phase = 3, time = 205, unit = "boss1", expected = 0},
        {phase = 3, time = 205, unit = "boss2", expected = 1.6},
        {phase = 3, time = 208, unit = "boss1", expected = 0},
        {phase = 3, time = 208, unit = "boss2", expected = 0},
    },
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1283485, sound = "Targeted"}, -- Guillotine
    {spellID = 1299266, sound = "Targeted"}, -- Grim Guillotine
    {spellID = 1297435, sound = "Targeted"}, -- Dreadmarch
    {spellID = 1282419, sound = "5seconds321"}, -- Volatile Venom
    {spellID = 1310498, sound = "5seconds321"}, -- Mutagenic Venom
    {spellID = 1282419, sound = "Move", eventType = "removed"}, -- Volatile Venom
    {spellID = 1310498, sound = "Move", eventType = "removed"}, -- Mutagenic Venom
    {spellID = 1286901, sound = "Bomb"}, -- Gloombomb
    {spellID = 1310881, sound = "Bomb"}, -- Gloombomb
    {spellID = 1286837, sound = "Collect"}, -- Gravebound
    {spellID = 1286837, sound = "Done", eventType = "removed"}, -- Gravebound
    {spellID = 1285911, sound = "Fixate"}, -- Unnerving Fixation
}})

-- /run NSAPI:DebugEncounter(3429)

local eternalNightfallDuration = 17
local eternalNightfallPreviewAbsorb = 5200000
local eternalNightfallPreviewCaps = bit.bor(Enum.SecretCapability.Scalar, Enum.SecretCapability.Format)
local function WrapEternalNightfallPreviewAbsorb(value)
    return secretwrapwithcaps(eternalNightfallPreviewCaps, value)
end
local p1SoakTimers = {
    [15] = {48, 133},
    [16] = {48, 133},
}

local p3SoakTimers = {
    [15] = {22.3, 191.3},
}

local gloombombOrbCandidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 5.5, isBossAura = false}
local gloombombOrbGlowKey = "CoiledAltarGloombombOrb"
local guillotineGlowKey = "CoiledAltarGuillotine"

NSI:RegisterBuiltinAuraGlow(gloombombOrbGlowKey, {
    name = NSI:Loc("Gloombomb/Orb"),
    triggerDescription = NSI:Loc("Glows on debuffs with a maximum total duration of 5.5 seconds. Excludes boss auras. Disabled during the transition from Phase 2 to Phase 3, then reactivated 6 seconds into Phase 3."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1286895,
    roles = {HEALER = true},
    color = {1, 1, 1, 1},
    candidateFilters = gloombombOrbCandidateFilters,
})

NSI:RegisterBuiltinAuraGlow(guillotineGlowKey, {
    name = NSI:Loc("Guillotine"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 5.5 seconds. Only active in Phases 1 and 3, from 7 seconds before until 2 seconds after each scheduled Guillotine."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1283485,
    roles = {HEALER = true},
    color = {0, 1, 0, 1},
    candidateFilters = {isBossAura = true, MaxDuration = 5.5},
})

NSI:RegisterBuiltinAuraGlow("CoiledAltarGraveboundGlow", {
    name = NSI:Loc("Gravebound"),
    triggerDescription = NSI:Loc("Glows on debuffs marked Important with a maximum total duration of 20 seconds."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1286840,
    roles = {HEALER = true},
    color = {1, 0, 0, 1},
    auraFilters = {Important = "Enabled"},
    candidateFilters = {MaxDuration = 20},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local nonTankConditions = self:DefaultLoadConditions()
    nonTankConditions.Roles.DAMAGER = true
    nonTankConditions.Roles.HEALER = true

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P1Frontal", name = "P1 Frontal", text = "Frontal", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 8,
        textColors = {1, 0, 0, 1}, spellID = 1299684,
        isConditional = {
            text = "This Alert only shows if you are not a tank or have threat on boss1.",
            func = [[return function() if UnitGroupRolesAssigned("player") ~= "TANK" then return true end local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        timers = {
            [15] = {23, 40, 60, 77.1, 108.1, 125, 145, 162.1},
            [16] = {23, 40, 60, 77.1, 108.1, 125, 145, 162.1},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 2, [1] = {group = "Coiled Altar"}, [2] = {customIcon = 1299838}}, group = "Coiled Altar", internalID = "P1OrbDeadline", name = "Orb deadline", text = "Orb deadline", customIcon = 1299838, DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 5,
        timers = {
            [15] = {17, 34, 54, 71.1, 102.1, 119, 139, 156.1},
            [16] = {17, 34, 54, 71.1, 102.1, 119, 139, 156.1},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P1Taunt", name = "P1 Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, phase = 1, TTS = true, TTSTimer = 0, dur = 6, sticky = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        timers = {
            [15] = {23.5, 40.5, 60.5, 77.6, 108.6, 125.5, 145.5, 162.6},
            [16] = {23.5, 40.5, 60.5, 77.6, 108.6, 125.5, 145.5, 162.6},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P1Soak", name = "P1 Soak", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 8, spellID = 1283489,
        loadConditions = tankConditions,
        timers = {
            [15] = p1SoakTimers[15],
            [16] = p1SoakTimers[16],
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar", name = "P2 Mind Controls"}}, group = "Coiled Altar", internalID = "MindControls", name = "P2 Mind Controls", text = "Mind Controls", DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 6, spellID = 1285643,
        timers = {
            [15] = {8.1, 44.7, 93.1, 129},
            [16] = {8.1, 44.7, 93.1, 129, 177.4, 214.7},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P2Frontal", name = "P2 Frontal", text = "Frontal", DisplayType = "Text", encID = encID, phase = 2, TTS = true, dur = 6,
        textColors = {1, 0, 0, 1}, spellID = 1286620,
        isConditional = {
            text = "This Alert only shows if you are not a tank or have threat on boss2.",
            func = [[return function() if UnitGroupRolesAssigned("player") ~= "TANK" then return true end local threat = UnitThreatSituation("player", "boss2") return threat and threat >= 2 end]],
        },
        timers = {
            [15] = {38, 69, 123, 154},
            [16] = {38, 69, 123, 154, 208},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P2Taunt", name = "P2 Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, phase = 2, TTS = true, TTSTimer = 0, dur = 6, sticky = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss2.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss2") return threat and threat < 2 end]],
        },
        timers = {
            [15] = {38.6, 69.5, 123.6, 154.5},
            [16] = {38.6, 69.5, 123.6, 154.5, 208.6},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P2Debuffs", name = "P2 Debuffs", text = "Debuffs", DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 6,
        loadConditions = nonTankConditions, spellID = 1286895,
        timers = {
            [15] = {24.1, 62.1, 109, 147},
            [16] = {20, 57, 105, 142, 190},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P2Shield", name = "P2 Shield", text = "Shield", DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 6,
        spellID = 1286918,
        timers = {
            [15] = {70, 155},
            [16] = {70, 155},
        },
    }
    self:AddEncounterAlert(data)

local debuffCirclePreview = [[return function(NSI)
        local alert = NSRT.EncounterAlerts[3429][16].DebuffCircle
        NSI:PreviewReminderCircle("CoiledAltarDebuffCirclePreview", 5, alert.CircleColor, alert.CircleTexture)
    end]]
    local debuffCircleOptions = {
        {Type = "Color", label = NSI:Loc("Ring Color"),
            get = [[return function() local alert = NSRT.EncounterAlerts[3429][16].DebuffCircle local c = alert.CircleColor or {1, 0, 0, 1} return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for difficultyID = 14, 16 do NSRT.EncounterAlerts[3429][difficultyID].DebuffCircle.CircleColor = {r, g, b, a} end NSI:UpdateCoiledAltarDebuffCircle() NSI:UpdateReminderCirclePreview("CoiledAltarDebuffCirclePreview", NSRT.EncounterAlerts[3429][16].DebuffCircle.CircleColor, NSRT.EncounterAlerts[3429][16].DebuffCircle.CircleTexture) end]],
        },
        {Type = "Dropdown", label = NSI:Loc("Ring Size"),
            get = [[return function() local alert = NSRT.EncounterAlerts[3429][16].DebuffCircle return alert.CircleTexture or "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_8px.png" end]],
            set = [[return function(NSI, value) for difficultyID = 14, 16 do NSRT.EncounterAlerts[3429][difficultyID].DebuffCircle.CircleTexture = value end NSI:UpdateCoiledAltarDebuffCircle() NSI:UpdateReminderCirclePreview("CoiledAltarDebuffCirclePreview", NSRT.EncounterAlerts[3429][16].DebuffCircle.CircleColor, value) end]],
            values = [[return function() return {
                {label = "2 px", value = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_2px.png"},
                {label = "5 px", value = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_5px.png"},
                {label = "8 px", value = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_8px.png"},
                {label = "10 px", value = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_10px.png"},
                {label = "15 px", value = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_15px.png"},
            } end]],
        },
    }
    local data = {group = "Coiled Altar", internalID = "DebuffCircle", name = "Orb/Bomb Circle", text = "", DisplayType = "Circle", encID = encID,
        phase = nil, TTS = false, difficulties = {14, 15, 16}, BlockCopy = true, NoEdit = true,
        CircleColor = {1, 0, 0, 1}, CircleTexture = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Textures\\circle_8px.png",
        Preview = debuffCirclePreview, extraOptions = debuffCircleOptions,
    }
    self:AddEncounterAlert(data)

    local eternalNightfallPreview = [[return function(NSI)
        NSI:PreviewCoiledAltarEternalNightfall()
    end]]
    local eternalNightfallOptions = {
        {Type = "Color", label = "Bar Color",
            get = [[return function() local alert = NSRT.EncounterAlerts[3429][16].EternalNightfallAbsorb local c = alert.BarColor or NSRT.ReminderSettings.BarSettings.barColors return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3429][difficultyID].EternalNightfallAbsorb.BarColor = {r, g, b, a} end NSI:UpdateCoiledAltarEternalNightfall() end]],
        },
        {Type = "Slider", label = "Bar Width", min = 50, max = 600, step = 1,
            get = [[return function() local alert = NSRT.EncounterAlerts[3429][16].EternalNightfallAbsorb return alert.BarWidth or NSRT.ReminderSettings.BarSettings.Width end]],
            set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3429][difficultyID].EternalNightfallAbsorb.BarWidth = value end NSI:UpdateCoiledAltarEternalNightfall() end]],
        },
        {Type = "Slider", label = "Bar Height", min = 10, max = 100, step = 1,
            get = [[return function() local alert = NSRT.EncounterAlerts[3429][16].EternalNightfallAbsorb return alert.BarHeight or NSRT.ReminderSettings.BarSettings.Height end]],
            set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3429][difficultyID].EternalNightfallAbsorb.BarHeight = value end NSI:UpdateCoiledAltarEternalNightfall() end]],
        },
    }
    local data = {Version = {versionNumber = 3, [1] = {group = "Coiled Altar"}, [2] = {customIcon = 1286918}, [3] = {dur = eternalNightfallDuration}}, group = "Coiled Altar", internalID = "EternalNightfallAbsorb", name = "Eternal Nightfall Absorb", text = "", customIcon = 1286918, DisplayType = "Bar", encID = encID,
        phase = nil, TTS = false, dur = eternalNightfallDuration, enabled = true, BlockCopy = true,
        BarColor = {0.6235, 0.2510, 1, 1}, BarWidth = 300, BarHeight = 40, Anchor = "TOP", relativeTo = "TOP", xOffset = 0, yOffset = -300,
        Preview = eternalNightfallPreview, extraOptions = eternalNightfallOptions, difficulties = {15, 16}, NoEdit = true,
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "InterruptAdds", name = "P2 Interrupt Adds", text = "Ghosts", DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 6,
        spellID = 1286399,
        timers = {
            [15] = {13, 46.1, 98},
            [16] = {13, 46, 98, 131, 183},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3Frontal", name = "P3 Frontal", text = "Frontal", DisplayType = "Text", encID = encID, phase = 3, TTS = true, dur = 6,
        textColors = {1, 0, 0, 1}, spellID = 1307292,
        isConditional = {
            text = "This Alert only shows if you are not a tank or have threat on boss1.",
            func = [[return function() if UnitGroupRolesAssigned("player") ~= "TANK" then return true end local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        timers = {
            [15] = {36.3, 68.5, 103, 140.9, 173.1},
            [16] = {35.5, 66.5, 99.9, 136.5, 167.6, 199.8},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 2, [1] = {group = "Coiled Altar"}, [2] = {customIcon = 1299838}}, group = "Coiled Altar", internalID = "P3OrbDeadline", name = "P3 Orb deadline", text = "Orb deadline", customIcon = 1299838, DisplayType = "Text", encID = encID, phase = 3, TTS = false, dur = 5,
        timers = {
            [16] = {29.5, 60.5, 93.9, 130.5, 161.6, 193.8},
        },
        difficulties = {16},
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3Soak", name = "P3 Soak", text = "Soak", DisplayType = "Text", encID = encID, phase = 3, TTS = true, dur = 8, spellID = 1299266,
        loadConditions = tankConditions,
        timers = {
            [15] = {22.3, 191.3},
            [16] = {21.8, 86.3, 186.3},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3Shield", name = "P3 Shield", text = "Shield", DisplayType = "Text", encID = encID, phase = 3, TTS = false, dur = 6,
        spellID = 1310752,
        timers = {
            [15] = {39, 139},
            [16] = {38, 134.8},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3Debuffs", name = "P3 Debuffs", text = "Debuffs", DisplayType = "Text", encID = encID, phase = 3, TTS = false, dur = 6,
        loadConditions = nonTankConditions, spellID = 1310881,
        timers = {
            [15] = {31.2, 81.8, 115.1, 181.8},
            [16] = {26.8, 71.1, 109, 172.2},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3InterruptAdds", name = "P3 Interrupt Adds", text = "Ghosts", DisplayType = "Text", encID = encID, phase = 3, TTS = false, dur = 6,
        spellID = 1286399,
        timers = {
            [16] = {62.2, 159.2},
        },
        difficulties = {16},
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3MindControls", name = "P3 Mind Controls", text = "Mind Controls", DisplayType = "Text", encID = encID, phase = 3, TTS = false, dur = 6, spellID = 1297445,
        timers = {
            [15] = {66.3, 167.5},
            [16] = {57.8, 154.1, 201.9},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P3Taunt", name = "P3 Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, phase = 3, TTS = true, TTSTimer = 0, dur = 6, sticky = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        timers = {
            [15] = {39.6, 71.8, 106.3, 144.2, 176.4},
            [16] = {36, 67, 100.4, 137, 168.1, 200.3},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {group = "Coiled Altar"}}, group = "Coiled Altar", internalID = "P2_5WrongTarget", name = "Wrong Target", text = "WRONG TARGET", DisplayType = "Text", encID = encID, phase = 2.5, TTS = false, dur = 50, sticky = 50,
        timers = {
            [14] = {0},
            [15] = {0},
            [16] = {0},
        },
        enabled = true, textColors = {1, 0, 0, 1}, HideTimer = true, isSpecialDisplay = true, BlockCopy = true,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Coiled Altar", internalID = "InterruptAssignments", name = "Interrupt Assignments", text = "Interrupts", customIcon = 6552, DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 35,
        difficulties = {16}, enabled = true, pinned = true, BlockCopy = true, NoEdit = true, NumberFontSize = 12, NameFontSize = 12, BoxSize = 30,
        NameplateAnchor = "TOP", NameplateXOffset = 0, NameplateYOffset = 0, DisplayStaticBox = false, HideNameplateBox = false,
        Version = {versionNumber = 4, [1] = {BoxSize = 30}, [2] = {NumberFontSize = 12, NameFontSize = 12}, [3] = {group = "Coiled Altar"}, [4] = {customIcon = 6552}},
        extraOptions = {
            { Type = "Label", text = NSI:Loc("Nameplate counts follow each ghost. If overlapping ghosts cannot be matched, focus an add to show its box."), height = 45 },
            { Type = "Label", text = NSI:Loc("All interrupt lines apply to every ghost, regardless of raidmarker or phase. Your own line is displayed if you are assigned; otherwise, the first line is displayed."), height = 60 },
            { Type = "Slider", label = "Number Font Size", min = 8, max = 40, step = 1,
                get = [[return function(NSI) local alert = NSRT.EncounterAlerts[3429][16].InterruptAssignments return alert.NumberFontSize or alert.FontSize or 12 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.NumberFontSize = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
            },
            { Type = "Slider", label = "Name Font Size", min = 8, max = 40, step = 1,
                get = [[return function(NSI) local alert = NSRT.EncounterAlerts[3429][16].InterruptAssignments return alert.NameFontSize or alert.FontSize or 12 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameFontSize = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
            },
            { Type = "Slider", label = "Box Size", min = 30, max = 150, step = 1,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.BoxSize or 30 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.BoxSize = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
            },
            { Type = "Dropdown", label = "Nameplate Anchor",
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateAnchor or "TOP" end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateAnchor = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
                values = [[return function()
                    return {
                        {label = "Top", value = "TOP"},
                        {label = "Center", value = "CENTER"},
                        {label = "Left", value = "LEFT"},
                        {label = "Right", value = "RIGHT"},
                        {label = "Bottom", value = "BOTTOM"},
                    }
                end]],
            },
            { Type = "Slider", label = "Nameplate X Offset", min = -200, max = 200, step = 1,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateXOffset or 0 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateXOffset = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
            },
            { Type = "Slider", label = "Nameplate Y Offset", min = -200, max = 200, step = 1,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateYOffset or 0 end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.NameplateYOffset = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
            },
            { Type = "Checkbox", label = NSI:Loc("Display static box"),
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.DisplayStaticBox or false end]],
                set = [[return function(NSI, value) local alert = NSRT.EncounterAlerts[3429][16].InterruptAssignments alert.DisplayStaticBox = value NSI:UpdateCoiledAltarInterruptDisplay() NSI:UpdateCoiledAltarInterruptPreview() end]],
                tooltip = {title = "Display static box", desc = NSI:Loc("Use the global Interrupt Display settings for the static box. Shows your focused ghost, or the oldest active ghost if none is focused.")},
            },
            { Type = "Checkbox", label = NSI:Loc("Hide nameplate box"),
                get = [[return function(NSI) return NSRT.EncounterAlerts[3429][16].InterruptAssignments.HideNameplateBox or false end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3429][16].InterruptAssignments.HideNameplateBox = value NSI:UpdateCoiledAltarInterruptDisplay() end]],
                tooltip = {title = NSI:Loc("Hide nameplate box"), desc = NSI:Loc("Hide the nameplate box while keeping the static box visible.")},
            },
        },
        Preview = [[return function(NSI)
            if NSI:PreviewCoiledAltarInterruptDisplay() then
                local alert = NSRT.EncounterAlerts[3429][16].InterruptAssignments
                local message = alert.DisplayStaticBox and "|cFF00FFFFNSRT:|r the live display uses the global Interrupt Display settings during phases 2 and 3." or "|cFF00FFFFNSRT:|r the live display is shown on add nameplates during phases 2 and 3. Its size may also change with the nameplate frame scale."
                NSI:Print(NSI:Loc(message))
            end
        end]],
    }
    self:AddEncounterAlert(data)
end

function NSI:UpdateCoiledAltarDebuffCircle()
    local alert = self.CoiledAltarDebuffCircleAlert
    if not alert then return end

    local shown = alert.enabled and self:EvaluateLoad(alert) and self.Phase ~= 2.5 and not self.CoiledAltarPhase3DelayPending
    self:UpdateAuraContainerCircle("CoiledAltarDebuffCircleContainer", "CoiledAltarDebuffCircleAuraSlot", alert, shown)
end

local function CancelCoiledAltarPhase3Delay(self)
    if self.CoiledAltarPhase3DelayTimer then
        self.CoiledAltarPhase3DelayTimer:Cancel()
        self.CoiledAltarPhase3DelayTimer = nil
    end
    self.CoiledAltarPhase3DelayPending = nil
end

local function CancelCoiledAltarGuillotineGlowTimers(self)
    for timerIndex = 1, #(self.CoiledAltarGuillotineGlowTimers or {}) do
        self.CoiledAltarGuillotineGlowTimers[timerIndex]:Cancel()
    end
    self.CoiledAltarGuillotineGlowTimers = {}
end

local function ScheduleCoiledAltarGuillotineGlowTimers(self, phase, timers)
    self.CoiledAltarGuillotineGlowTimers = self.CoiledAltarGuillotineGlowTimers or {}
    for timerIndex = 1, #timers do
        local guillotineTime = timers[timerIndex]
        self.CoiledAltarGuillotineGlowTimers[#self.CoiledAltarGuillotineGlowTimers + 1] = C_Timer.NewTimer(math.max(guillotineTime - 7, 0), function()
            if self.EncounterID == encID and self.Phase == phase then
                self:ActivateBuiltinAuraGlow(guillotineGlowKey)
            end
        end)
        self.CoiledAltarGuillotineGlowTimers[#self.CoiledAltarGuillotineGlowTimers + 1] = C_Timer.NewTimer(guillotineTime + 2, function()
            if self.EncounterID == encID and self.Phase == phase then
                self:DeactivateBuiltinAuraGlow(guillotineGlowKey)
            end
        end)
    end
end
local function HideCoiledAltarWrongTargetReminder(self)
    local info = self.CoiledAltarWrongTargetInfo
    if not info then return end
    self:HideReminder(info, self.CoiledAltarWrongTargetFrame)
    self.CoiledAltarWrongTargetInfo = nil
    self.CoiledAltarWrongTargetFrame = nil
end

local function HideCoiledAltarWrongTarget(self)
    self:EncounterRegister("CoiledAltarWrongTarget", "PLAYER_TARGET_CHANGED", false)
    self.CoiledAltarWrongTargetEndTime = nil
    if self.CoiledAltarWrongTargetTimer then
        self.CoiledAltarWrongTargetTimer:Cancel()
        self.CoiledAltarWrongTargetTimer = nil
    end
    HideCoiledAltarWrongTargetReminder(self)
end

local function UpdateCoiledAltarWrongTarget(self)
    if self.Phase ~= 2.5 or not self.CoiledAltarWrongTargetEndTime or GetTime() >= self.CoiledAltarWrongTargetEndTime then
        HideCoiledAltarWrongTarget(self)
        return
    end

    local targetExists = UnitExists("target")
    if issecretvalue(targetExists) or not targetExists then
        HideCoiledAltarWrongTargetReminder(self)
        return
    end

    local isBossTarget = UnitIsUnit("target", "boss1")
    if issecretvalue(isBossTarget) then return end
    if isBossTarget then
        HideCoiledAltarWrongTargetReminder(self)
        return
    end

    if self.CoiledAltarWrongTargetInfo then return end
    local remainingDuration = self.CoiledAltarWrongTargetEndTime - GetTime()
    local alert = self.CoiledAltarWrongTargetAlert
    local info = self:CreateReminder({
        internalID = "P2_5WrongTarget",
        text = alert.text,
        DisplayType = alert.DisplayType,
        textColors = alert.textColors,
        dur = remainingDuration,
        time = remainingDuration,
        encID = encID,
        phase = self.Phase,
        HideTimer = true,
        sticky = alert.sticky,
        TTS = false,
        IsAlert = true,
        ReloeReminder = true,
    })
    self.CoiledAltarWrongTargetInfo = info
    self.CoiledAltarWrongTargetFrame = self:DisplayReminder(info)
end

NSI.AddAssignments[encID] = function(self, id) -- on ENCOUNTER_START
    local settings = self.Assignments and self.Assignments[encID]
    if not settings or UnitGroupRolesAssigned("player") == "TANK" then return end

    local diff = id or self:DifficultyCheck({15})
    if diff ~= 15 then return end

    local group
    if not settings.Heroic then return end
    local _, first = self:GetSortedGroup(true, false, false)
    group = 2
    for _, member in ipairs(first) do
        if UnitIsUnit(member.unitid, "player") then
            group = 1
            break
        end
    end
    for phase, timers in pairs({[1] = p1SoakTimers[diff], [3] = p3SoakTimers[diff]}) do
        if #timers > 0 then
            local alert = self:CreateDefaultAlert("", "Text", nil, nil, phase, encID, true)
            alert.dur = 8
            for index, timer in ipairs(timers) do
                local shouldSoak = (index == 1 and group == 1) or (index == 2 and group == 2)
                alert.time = timer
                alert.text = shouldSoak and NSI:EncounterAlertLoc("|cFF00FF00SOAK") or NSI:EncounterAlertLoc("|cFFFF0000DON'T SOAK")
                alert.TTS = shouldSoak and NSI:EncounterAlertLoc("Soak") or NSI:EncounterAlertLoc("Don't soak")
                self:AddToReminder(alert)
            end
        end
    end

    if NSRT.AssignmentSettings.OnPull then
        local side = group == 1 and "First" or "Second"
        self:DisplayText(string.format(NSI:EncounterAlertLoc("You are assigned to the |cFF00FF00%s|r Guillotine Soak"), NSI:EncounterAlertLoc(side)), 5)
    end
end

local function ResetCoiledAltarInterruptDisplay(self)
    if self.CoiledAltarInterruptFrame then
        self.CoiledAltarInterruptFrame:Hide()
    end
    if self.CoiledAltarInterruptStaticShown then
        self:HideInterrupt()
        self.CoiledAltarInterruptStaticShown = false
    end
    self.CoiledAltarInterruptActive = false
    self.CoiledAltarInterruptBoss3Available = false
    self.CoiledAltarInterruptBosses = {}
    self.CoiledAltarInterruptUnits = {}
    for displayKey, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
        for boxIndex, box in ipairs(display.boxes) do
            box:Hide()
        end
        for lineIndex, line in ipairs(display.lines) do
            for fontIndex, fontString in ipairs(line) do
                fontString:SetAlpha(0)
            end
        end
    end
end

function NSI:UpdateCoiledAltarInterruptPreview()
    local preview = self.CoiledAltarInterruptPreviewFrame
    if not preview then return end

    local alert = self.CoiledAltarInterruptAlert or (NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][16] and NSRT.EncounterAlerts[encID][16].InterruptAssignments)
    local interruptSettings = NSRT.InterruptSettings
    local assignmentTable = self.Interrupts and self.Interrupts.assignTable or {}
    local boxSize = alert and alert.BoxSize or 30
    local fontScale = boxSize / 30
    local numberFontSize = alert and (alert.NumberFontSize or alert.FontSize) or 12
    local nameFontSize = alert and (alert.NameFontSize or alert.FontSize) or 12
    local nameFontPath = self.LSM:Fetch("font", interruptSettings.NameFont)
    local numberFontPath = self.LSM:Fetch("font", interruptSettings.NumberFont)

    self:MakeDraggable(preview, nil, false, false)
    preview:SetScale(self:GetInterruptNameplateScale(C_NamePlate.GetNamePlateForUnit("focus")))
    preview:SetSize(boxSize + 20, boxSize + 20)
    preview:ClearAllPoints()
    preview:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    for boxIndex, box in ipairs(preview.boxes) do
        box:Hide()
        local displayLine = self.Interrupts and self.Interrupts.myID > 0 and self.Interrupts.myID or 2
        local lineNames = assignmentTable[displayLine] or {}
        local currentName = lineNames[1]
        local nextName = lineNames[2]
        local boxColor = interruptSettings.InterruptDefaultColor
        local textColor = interruptSettings.InterruptDefaultTextColor
        if currentName and UnitIsUnit(currentName, "player") then
            boxColor = interruptSettings.InterruptNowColor
            textColor = interruptSettings.InterruptNowTextColor
        elseif nextName and UnitIsUnit(nextName, "player") then
            boxColor = interruptSettings.InterruptNextColor
            textColor = interruptSettings.InterruptNextTextColor
        end

        box:ClearAllPoints()
        box:SetPoint("CENTER", preview, "CENTER", 0, 0)
        box:SetSize(boxSize, boxSize)
        box.Background:SetColorTexture(unpack(boxColor))

        local number = preview.numbers[boxIndex]
        number:ClearAllPoints()
        number:SetPoint(interruptSettings.NumberAnchor, box, interruptSettings.NumberRelativeTo, interruptSettings.NumberxOffset, interruptSettings.NumberyOffset)
        number:SetFont(numberFontPath, numberFontSize * fontScale, interruptSettings.NumberFontFlags)
        number:SetTextColor(unpack(textColor))
        number:SetText(1)

        local name = preview.names[boxIndex]
        name:ClearAllPoints()
        name:SetPoint(interruptSettings.NameAnchor, box, interruptSettings.NameRelativeTo, interruptSettings.NamexOffset, interruptSettings.NameyOffset)
        name:SetFont(nameFontPath, nameFontSize * fontScale, interruptSettings.NameFontFlags)
        name:SetText(currentName and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or NSAPI:Shorten("player", 12, false, "GlobalNickNames", true, false))
        box:Show()
    end
end

function NSI:PreviewCoiledAltarInterruptDisplay()
    local alert = self.CoiledAltarInterruptAlert or (NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][16] and NSRT.EncounterAlerts[encID][16].InterruptAssignments)
    if alert and alert.DisplayStaticBox then
        if self.CoiledAltarInterruptPreviewFrame then
            self.CoiledAltarInterruptPreviewFrame:Hide()
        end
        self:ReadInterruptNote(1)
        local displayLine = self.Interrupts.myID > 0 and self.Interrupts.myID or 2
        local lineNames = self.Interrupts.assignTable[displayLine] or {}
        local currentName = lineNames[1]
        local nextName = lineNames[2]
        local interruptSettings = NSRT.InterruptSettings
        local boxColor = interruptSettings.InterruptDefaultColor
        local textColor = interruptSettings.InterruptDefaultTextColor
        if currentName and UnitIsUnit(currentName, "player") then
            boxColor = interruptSettings.InterruptNowColor
            textColor = interruptSettings.InterruptNowTextColor
        elseif nextName and UnitIsUnit(nextName, "player") then
            boxColor = interruptSettings.InterruptNextColor
            textColor = interruptSettings.InterruptNextTextColor
        end
        local displayName = currentName and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or NSAPI:Shorten("player", 12, false, "GlobalNickNames", true, false)
        return self:PreviewInterruptDisplay(1, displayName, boxColor, textColor)
    end
    if self.CoiledAltarInterruptPreviewFrame and self.CoiledAltarInterruptPreviewFrame:IsShown() then
        self.CoiledAltarInterruptPreviewFrame:Hide()
        return false
    end
    if not self.CoiledAltarInterruptPreviewFrame then
        local preview = CreateFrame("Frame", "NSRTCoiledAltarInterruptPreview", UIParent)
        preview:SetFrameStrata("DIALOG")
        preview:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        preview:SetFrameLevel(10)
        local box = NSI:CreateInterruptAssignmentDisplay(preview)
        box:SetFrameLevel(1)
        preview.boxes = {box}
        preview.numbers = {box.Number}
        preview.names = {box.Name}
        self.CoiledAltarInterruptPreviewFrame = preview
    end
    self:ReadInterruptNote(1)
    self:UpdateCoiledAltarInterruptPreview()
    self.CoiledAltarInterruptPreviewFrame:Show()
    return true
end

local function GetCoiledAltarInterruptStaticGhost(self)
    local focusedGhost = self.CoiledAltarInterruptUnits["focus"]
    if focusedGhost and UnitExists("focus") and UnitLevel("focus") == 92 then
        return focusedGhost
    end
    local bosses = self.CoiledAltarInterruptBosses
    if #bosses == 0 or not UnitExists(bosses[#bosses].unit) then return end
    return bosses[1]
end

function NSI:UpdateCoiledAltarInterruptDisplay()
    local alert = self.CoiledAltarInterruptAlert
    local interrupts = self.Interrupts
    local assignmentTable = interrupts and interrupts.assignTable
    local phaseAllowed = self.Phase == 2 or self.Phase == 2.5 or self.Phase == 3
    local alertLoad = alert and self:EvaluateLoad(alert)
    local active = self.CoiledAltarInterruptActive and self.CoiledAltarInterruptBoss3Available ~= false and phaseAllowed and alert and alert.enabled and alertLoad
    if not active or not assignmentTable then
        for displayKey, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
            for boxIndex, box in ipairs(display.boxes) do
                box:Hide()
            end
            for lineIndex, line in ipairs(display.lines) do
                for fontIndex, fontString in ipairs(line) do
                    fontString:SetAlpha(0)
                end
            end
        end
        if self.CoiledAltarInterruptStaticShown then
            self:HideInterrupt()
            self.CoiledAltarInterruptStaticShown = false
        end
        return
    end

    local boxSize = alert.BoxSize or 100
    local numberFontSize = alert.NumberFontSize or alert.FontSize or 12
    local nameFontSize = alert.NameFontSize or alert.FontSize or 12
    local nameplateAnchor = alert.NameplateAnchor or "TOP"
    local boxAnchor, plateAnchor = "BOTTOM", "TOP"
    if nameplateAnchor == "CENTER" then
        boxAnchor, plateAnchor = "CENTER", "CENTER"
    elseif nameplateAnchor == "LEFT" then
        boxAnchor, plateAnchor = "RIGHT", "LEFT"
    elseif nameplateAnchor == "RIGHT" then
        boxAnchor, plateAnchor = "LEFT", "RIGHT"
    elseif nameplateAnchor == "BOTTOM" then
        boxAnchor, plateAnchor = "TOP", "BOTTOM"
    end
    local nameplateXOffset = alert.NameplateXOffset or 0
    local nameplateYOffset = alert.NameplateYOffset or 0
    local displayLine = interrupts.myID > 0 and interrupts.myID or 2
    local lineNames = assignmentTable[displayLine] or {}
    local interruptSettings = NSRT.InterruptSettings
    local nameFontPath = self.LSM:Fetch("font", interruptSettings.NameFont)
    local numberFontPath = self.LSM:Fetch("font", interruptSettings.NumberFont)
    local fontScale = boxSize / 30

    if alert.DisplayStaticBox then
        local ghost = GetCoiledAltarInterruptStaticGhost(self)
        local castCount = ghost and ghost.castCount
        local boxVisible = castCount and #lineNames > 0
        if boxVisible then
            local currentName = lineNames[((castCount - 1) % #lineNames) + 1]
            local nextName = lineNames[(castCount % #lineNames) + 1]
            local boxColor = interruptSettings.InterruptDefaultColor
            local textColor = interruptSettings.InterruptDefaultTextColor
            if currentName and UnitIsUnit(currentName, "player") then
                boxColor = interruptSettings.InterruptNowColor
                textColor = interruptSettings.InterruptNowTextColor
            elseif nextName and UnitIsUnit(nextName, "player") then
                boxColor = interruptSettings.InterruptNextColor
                textColor = interruptSettings.InterruptNextTextColor
            end
            local displayName = currentName and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or ""
            self:DisplayInterruptAssignment(castCount, displayName, boxColor, textColor)
            self.CoiledAltarInterruptStaticShown = true
        elseif self.CoiledAltarInterruptStaticShown then
            self:HideInterrupt()
            self.CoiledAltarInterruptStaticShown = false
        end
    elseif self.CoiledAltarInterruptStaticShown then
        self:HideInterrupt()
        self.CoiledAltarInterruptStaticShown = false
    end

    if alert.HideNameplateBox then
        for displayKey, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
            for boxIndex, box in ipairs(display.boxes) do
                box:Hide()
            end
        end
        return
    end

    for unit, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
        local ghost = self.CoiledAltarInterruptUnits[unit]
        if display.plate and ghost and ghost.castCount then
            for boxIndex, box in ipairs(display.boxes) do
                box:SetAlpha(0)
                box:Hide()
            end
            for bossIndex, box in ipairs(display.boxes) do
                local castCount = ghost.castCount
                local currentName = #lineNames > 0 and lineNames[((castCount - 1) % #lineNames) + 1]
                local nextName = #lineNames > 0 and lineNames[(castCount % #lineNames) + 1]
                local boxColor = interruptSettings.InterruptDefaultColor
                local textColor = interruptSettings.InterruptDefaultTextColor
                if currentName and UnitIsUnit(currentName, "player") then
                    boxColor = interruptSettings.InterruptNowColor
                    textColor = interruptSettings.InterruptNowTextColor
                elseif nextName and UnitIsUnit(nextName, "player") then
                    boxColor = interruptSettings.InterruptNextColor
                    textColor = interruptSettings.InterruptNextTextColor
                end
                box:ClearAllPoints()
                box:SetPoint(boxAnchor, display.plate, plateAnchor, nameplateXOffset, nameplateYOffset)
                box:SetSize(boxSize, boxSize)
                box.Background:SetColorTexture(unpack(boxColor))
                local boxVisible = #lineNames > 0
                if boxVisible then
                    box:SetAlpha(1)
                    box:Show()
                end
                local number = display.numbers[bossIndex]
                local name = display.names[bossIndex]
                local displayName = currentName and UnitExists(currentName) and NSAPI:Shorten(currentName, 12, false, "GlobalNickNames", true, false) or ""
                number:ClearAllPoints()
                number:SetPoint(interruptSettings.NumberAnchor, box, interruptSettings.NumberRelativeTo, interruptSettings.NumberxOffset, interruptSettings.NumberyOffset)
                number:SetFont(numberFontPath, numberFontSize * fontScale, interruptSettings.NumberFontFlags)
                number:SetTextColor(unpack(textColor))
                number:SetText(castCount)
                number:SetAlpha(1)
                name:ClearAllPoints()
                name:SetPoint(interruptSettings.NameAnchor, box, interruptSettings.NameRelativeTo, interruptSettings.NamexOffset, interruptSettings.NameyOffset)
                name:SetFont(nameFontPath, nameFontSize * fontScale, interruptSettings.NameFontFlags)
                name:SetText(displayName)
                name:SetAlpha(1)
            end
            for lineIndex, line in ipairs(display.lines) do
                for bossIndex, fontString in ipairs(line) do
                    fontString:SetAlpha(0)
                end
            end
        else
            for boxIndex, box in ipairs(display.boxes) do
                box:Hide()
            end
        end
    end
end

local function SyncCoiledAltarInterruptUnit(self, unit)
    local units = self.CoiledAltarInterruptUnits
    if unit == "focus" then
        units[unit] = nil
        for bossIndex, ghost in ipairs(self.CoiledAltarInterruptBosses) do
            local isFocused = UnitIsUnit("focus", ghost.unit)
            if not issecretvalue(isFocused) and isFocused then
                units[unit] = ghost
                break
            end
        end
    elseif self.CoiledAltarInterruptNameplates and self.CoiledAltarInterruptNameplates[unit] then
        local previousGhost = units[unit]
        units[unit] = nil
        local isFocused = UnitIsUnit(unit, "focus")
        if not issecretvalue(isFocused) and isFocused and units["focus"] then
            units[unit] = units["focus"]
            return
        end
        local bosses = self.CoiledAltarInterruptBosses
        if #bosses == 0 or not UnitExists(bosses[#bosses].unit) then return end
        if #bosses == 1 then
            units[unit] = bosses[1]
            return
        end
        if previousGhost then
            units[unit] = previousGhost
            return
        end
        -- A new ghost cannot take the nameplate already associated with the older ghost.
        for plateUnit, display in pairs(self.CoiledAltarInterruptNameplates) do
            local otherGhost = units[plateUnit]
            if plateUnit ~= unit and display.plate and otherGhost then
                units[unit] = otherGhost == bosses[1] and bosses[2] or bosses[1]
                return
            end
        end
        local hasRaidMarker = issecretvalue(GetRaidTargetIndex(unit))
        local matchingGhost
        for bossIndex, ghost in ipairs(bosses) do
            if issecretvalue(GetRaidTargetIndex(ghost.unit)) == hasRaidMarker then
                -- A marker state must identify exactly one boss before it can supply the plate's count.
                if matchingGhost then return end
                matchingGhost = ghost
            end
        end
        units[unit] = matchingGhost
    end
end

local function RefreshCoiledAltarInterruptBosses(self)
    local bosses = self.CoiledAltarInterruptBosses
    local units = self.CoiledAltarInterruptUnits
    local bossCount = 0
    while UnitExists("boss"..(bossCount + 3)) do
        bossCount = bossCount + 1
    end
    for bossIndex = 1, #bosses do
        units["boss"..(bossIndex + 2)] = nil
    end
    -- Ghosts die in spawn order, so the surviving boss4 moves to boss3 with its count intact.
    for removedIndex = 1, #bosses - bossCount do
        local removedGhost = table.remove(bosses, 1)
        for unit, ghost in pairs(units) do
            if ghost == removedGhost then units[unit] = nil end
        end
    end
    for bossIndex = 1, bossCount do
        local ghost = bosses[bossIndex] or {castCount = 1}
        bosses[bossIndex] = ghost
        ghost.unit = "boss"..(bossIndex + 2)
        units[ghost.unit] = ghost
    end
    self.CoiledAltarInterruptBoss3Available = bossCount > 0
    SyncCoiledAltarInterruptUnit(self, "focus")
    for unit, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
        if display.plate then SyncCoiledAltarInterruptUnit(self, unit) end
    end
end

local function AddCoiledAltarInterruptNameplate(self, unit)
    self.CoiledAltarInterruptUnits[unit] = nil
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    local interruptSettings = NSRT.InterruptSettings
    self.CoiledAltarInterruptNameplates = self.CoiledAltarInterruptNameplates or {}
    if not plate or UnitLevel(unit) ~= 92 then
        local oldDisplay = self.CoiledAltarInterruptNameplates[unit]
        if oldDisplay then
            for boxIndex, box in ipairs(oldDisplay.boxes) do
                box:Hide()
            end
            oldDisplay.plate = nil
        end
        return
    end
    local display = self.CoiledAltarInterruptNameplates[unit]
    if not display then
        display = {plate = plate, lines = {}, numbers = {}, names = {}, boxes = {}}
        self.CoiledAltarInterruptNameplates[unit] = display
        local box = NSI:CreateInterruptAssignmentDisplay(self.CoiledAltarInterruptFrame)
        display.boxes[1] = box
        box:SetFrameLevel(1)
        box:SetSize(self.CoiledAltarInterruptAlert.BoxSize or 100, self.CoiledAltarInterruptAlert.BoxSize or 100)
        box:SetPoint("BOTTOM", plate, "TOP", 0, 0)
        display.numbers[1] = box.Number
        box.Number:SetPoint(interruptSettings.NumberAnchor, box, interruptSettings.NumberRelativeTo, interruptSettings.NumberxOffset, interruptSettings.NumberyOffset)
        display.names[1] = box.Name
        box.Name:SetPoint(interruptSettings.NameAnchor, box, interruptSettings.NameRelativeTo, interruptSettings.NamexOffset, interruptSettings.NameyOffset)
    elseif not display.numbers then
        display.numbers = {}
        display.names = {}
        for bossIndex, box in ipairs(display.boxes) do
            display.numbers[bossIndex] = box.Number
            display.numbers[bossIndex]:SetPoint(interruptSettings.NumberAnchor, box, interruptSettings.NumberRelativeTo, interruptSettings.NumberxOffset, interruptSettings.NumberyOffset)
            display.names[bossIndex] = box.Name
            display.names[bossIndex]:SetPoint(interruptSettings.NameAnchor, box, interruptSettings.NameRelativeTo, interruptSettings.NamexOffset, interruptSettings.NameyOffset)
        end
        for lineIndex = 1, 2 do
            display.lines[lineIndex] = {}
            for bossIndex, box in ipairs(display.boxes) do
                local fontString = box:CreateFontString(nil, "OVERLAY")
                fontString:SetJustifyH("CENTER")
                fontString:SetPoint("CENTER", box, "CENTER", 0, (2 - lineIndex) * 12)
                display.lines[lineIndex][bossIndex] = fontString
            end
        end
    elseif display.plate ~= plate then
        for boxIndex, box in ipairs(display.boxes) do
            box:ClearAllPoints()
            box:SetPoint("BOTTOM", plate, "TOP", 0, 0)
        end
        display.plate = plate
    end
    if self.CoiledAltarInterruptActive then
        RefreshCoiledAltarInterruptBosses(self)
    else
        SyncCoiledAltarInterruptUnit(self, unit)
    end
    NSI:UpdateCoiledAltarInterruptDisplay()
end

local function RefreshCoiledAltarInterruptNameplates(self)
    local activeUnits = {}
    for plateIndex, plate in ipairs(C_NamePlate.GetNamePlates()) do
        local unit = plate.namePlateUnitToken
        if unit then
            activeUnits[unit] = true
            AddCoiledAltarInterruptNameplate(self, unit)
        end
    end
    for unit, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
        if not activeUnits[unit] then
            for boxIndex, box in ipairs(display.boxes) do
                box:Hide()
            end
            display.plate = nil
        end
    end
end

local function RemoveCoiledAltarInterruptNameplate(self, unit)
    self.CoiledAltarInterruptUnits[unit] = nil
    local display = self.CoiledAltarInterruptNameplates and self.CoiledAltarInterruptNameplates[unit]
    if not display then return end
    for boxIndex, box in ipairs(display.boxes) do
        box:Hide()
    end
    display.plate = nil
end

local function PlayCoiledAltarInterruptSound(self, ghost)
    local interrupts = self.Interrupts
    if interrupts.myID == 0 then return end
    local castCount = ghost.castCount
    if ghost.lastSoundCastCount == castCount then return end
    ghost.lastSoundCastCount = castCount
    local lineNames = interrupts.assignTable[interrupts.myID]
    local currentName = #lineNames > 0 and lineNames[((castCount - 1) % #lineNames) + 1]
    if currentName and UnitIsUnit(currentName, "player") then
        self:PlayInterruptSound()
    end
end

local function SetCoiledAltarInterruptPhase(self, active)
    local alert = self.CoiledAltarInterruptAlert
    local alertLoad = alert and self:EvaluateLoad(alert)
    if active and (not alert or not alert.enabled or not alertLoad) then
        active = false
    end
    self.CoiledAltarInterruptActive = active
    self.CoiledAltarInterruptBoss3Available = false
    self.CoiledAltarInterruptBosses = {}
    self.CoiledAltarInterruptUnits = {}
    if active then
        self.CoiledAltarInterruptFrame:Show()
        self:ReadInterruptNote(1)
        RefreshCoiledAltarInterruptNameplates(self)
    end
    NSI:UpdateCoiledAltarInterruptDisplay()
end

local function ApplyCoiledAltarEternalNightfallSettings(self, frame, alert)
    local barSettings = NSRT.ReminderSettings.BarSettings
    frame:SetSize(alert.BarWidth or barSettings.Width, alert.BarHeight or barSettings.Height)
    frame:SetScale(1)
    frame:ClearAllPoints()
    frame:SetPoint(alert.Anchor or barSettings.Anchor, self.NSRTFrame, alert.relativeTo or barSettings.relativeTo, alert.xOffset or barSettings.xOffset, alert.yOffset or barSettings.yOffset)
    frame:SetStatusBarTexture(self.LSM:Fetch("statusbar", barSettings.Texture))
    frame:SetStatusBarColor(unpack(alert.BarColor or barSettings.barColors))
    frame:SetBackdropColor(unpack(barSettings.backgroundColors))
    frame.Border:SetBackdropBorderColor(unpack(barSettings.borderColors))
    frame.AbsorbText:SetFont(self.LSM:Fetch("font", barSettings.Font), barSettings.TimerFontSize, "OUTLINE")
    frame.AbsorbText:SetTextColor(unpack(barSettings.textColors))
    frame.TimerText:SetFont(self.LSM:Fetch("font", barSettings.Font), barSettings.TimerFontSize, "OUTLINE")
    frame.TimerText:SetTextColor(unpack(barSettings.textColors))
    frame.Tick:SetSize(2, frame:GetHeight())
end

local function HideCoiledAltarEternalNightfall(self)
    local frame = self.CoiledAltarEternalNightfallFrame
    self.CoiledAltarEternalNightfallListening = false
    if frame then
        frame:Hide()
        frame.EternalNightfallStart = nil
        frame.EternalNightfallEnd = nil
        frame.EternalNightfallMaxAbsorb = nil
    end
end

local function ShowCoiledAltarEternalNightfall(self, preview, maxAbsorb)
    local frame = self.CoiledAltarEternalNightfallFrame
    local alert = self.CoiledAltarEternalNightfallAlert
    if not frame or not alert then return end
    ApplyCoiledAltarEternalNightfallSettings(self, frame, alert)
    maxAbsorb = maxAbsorb or (preview and WrapEternalNightfallPreviewAbsorb(eternalNightfallPreviewAbsorb) or UnitGetTotalAbsorbs("boss2"))
    frame:SetMinMaxValues(0, maxAbsorb)
    frame:SetValue(maxAbsorb)
    frame.EternalNightfallStart = frame.EternalNightfallStart or GetTime()
    frame.EternalNightfallEnd = frame.EternalNightfallStart + eternalNightfallDuration
    frame.EternalNightfallMaxAbsorb = maxAbsorb
    frame.AbsorbText:SetText(AbbreviateNumbers(maxAbsorb))
    frame.TimerText:SetText(string.format("%.1f", eternalNightfallDuration))
    frame:Show()
end

function NSI:UpdateCoiledAltarEternalNightfall()
    local frame = self.CoiledAltarEternalNightfallFrame
    local alert = self.CoiledAltarEternalNightfallAlert
    if not frame or not alert then return end
    ApplyCoiledAltarEternalNightfallSettings(self, frame, alert)
    if frame:IsShown() then
        frame:SetMinMaxValues(0, frame.EternalNightfallMaxAbsorb or WrapEternalNightfallPreviewAbsorb(eternalNightfallPreviewAbsorb))
    end
end

local function GetCoiledAltarEternalNightfallFrame(self)
    local frame = self.CoiledAltarEternalNightfallFrame
    if not frame then
        frame = CreateFrame("StatusBar", "NSRTCoiledAltarEternalNightfall", self.NSRTFrame, "BackdropTemplate")
        frame:SetFrameStrata("HIGH")
        frame:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8", tileSize = 0})
        frame.Border = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        frame.Border:SetAllPoints(frame)
        frame.Border:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1})
        frame.AbsorbText = frame:CreateFontString(nil, "OVERLAY")
        frame.AbsorbText:SetPoint("LEFT", frame, "LEFT", 4, 0)
        frame.TimerText = frame:CreateFontString(nil, "OVERLAY")
        frame.TimerText:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
        frame.Tick = frame:CreateTexture(nil, "OVERLAY")
        frame.Tick:SetColorTexture(1, 1, 1, 1)
        frame:SetScript("OnUpdate", function(display)
            if not display.EternalNightfallStart then return end
            local elapsed = GetTime() - display.EternalNightfallStart
            if elapsed >= eternalNightfallDuration then
                HideCoiledAltarEternalNightfall(self)
                return
            end
            local previewProgress = math.min(1, elapsed / eternalNightfallDuration * 1.05)
            local absorb = self.CoiledAltarEternalNightfallPreview and WrapEternalNightfallPreviewAbsorb(eternalNightfallPreviewAbsorb * (1 - previewProgress)) or UnitGetTotalAbsorbs("boss2")
            display:SetValue(absorb)
            display.AbsorbText:SetText(AbbreviateNumbers(absorb))
            display.Tick:ClearAllPoints()
            display.Tick:SetPoint("CENTER", display, "LEFT", display:GetWidth() * (1 - elapsed / eternalNightfallDuration), 0)
            display.TimerText:SetText(string.format("%.1f", eternalNightfallDuration - elapsed))
        end)
        frame:Hide()
        self.CoiledAltarEternalNightfallFrame = frame
    end
    return frame
end

function NSI:PreviewCoiledAltarEternalNightfall()
    if self.CoiledAltarEternalNightfallPreview then
        self.CoiledAltarEternalNightfallPreview = false
        HideCoiledAltarEternalNightfall(self)
        self:MakeDraggable(self.CoiledAltarEternalNightfallFrame, nil, false)
        return false
    end

    local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
    local alert = alerts and alerts.EternalNightfallAbsorb
    if not alert then return false end

    self.CoiledAltarEternalNightfallPreview = true
    self.CoiledAltarEternalNightfallAlert = alert
    local frame = GetCoiledAltarEternalNightfallFrame(self)
    ApplyCoiledAltarEternalNightfallSettings(self, frame, alert)
    self:MakeDraggable(frame, alert, true, false, function(_, settings)
        for difficultyID = 15, 16 do
            local difficultyAlerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
            local difficultySettings = difficultyAlerts and difficultyAlerts.EternalNightfallAbsorb
            if difficultySettings then
                difficultySettings.xOffset = settings.xOffset
                difficultySettings.yOffset = settings.yOffset
                difficultySettings.Anchor = settings.Anchor
                difficultySettings.relativeTo = settings.relativeTo
            end
        end
    end)
    ShowCoiledAltarEternalNightfall(self, true)
    return true
end

local function StopCoiledAltarEternalNightfallListening(self, cancelActivationTimers)
    self.CoiledAltarEternalNightfallListening = false
    if cancelActivationTimers then
        for timerIndex, timer in ipairs(self.CoiledAltarEternalNightfallListenTimers or {}) do
            timer:Cancel()
        end
        self.CoiledAltarEternalNightfallListenTimers = nil
    end
    if self.CoiledAltarEternalNightfallListenStopTimer then
        self.CoiledAltarEternalNightfallListenStopTimer:Cancel()
        self.CoiledAltarEternalNightfallListenStopTimer = nil
    end
    self:EncounterRegister("CoiledAltarEternalNightfall", {"UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP"}, false, "boss2")
end

local function ArmCoiledAltarEternalNightfall(self, phase)
    StopCoiledAltarEternalNightfallListening(self, true)
    local alert = self.CoiledAltarEternalNightfallAlert
    local difficultyID = self:DifficultyCheck({15, 16})
    local diffData = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
    local shieldAlert = diffData and diffData[phase == 3 and "P3Shield" or "P2Shield"]
    local shieldTimers = shieldAlert and shieldAlert.timers
    if not alert or not alert.enabled or not self:EvaluateLoad(alert) or not shieldTimers then return end

    self.CoiledAltarEternalNightfallListenTimers = {}
    for shieldIndex, shieldTime in ipairs(shieldTimers) do
        local listenDelay = shieldTime - 2
        if listenDelay >= 0 then
            self.CoiledAltarEternalNightfallListenTimers[#self.CoiledAltarEternalNightfallListenTimers + 1] = C_Timer.NewTimer(listenDelay, function()
                if self.EncounterID ~= encID or self.Phase ~= phase then return end
                HideCoiledAltarEternalNightfall(self)
                self:EncounterRegister("CoiledAltarEternalNightfall", {"UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP"}, true, "boss2")
                self.CoiledAltarEternalNightfallListenStopTimer = C_Timer.NewTimer(eternalNightfallDuration + 2, function()
                    self.CoiledAltarEternalNightfallListenStopTimer = nil
                    StopCoiledAltarEternalNightfallListening(self, false)
                    HideCoiledAltarEternalNightfall(self)
                end)
            end)
        end
    end
end

NSI.EncounterAlertStart[encID] = function(self, id) -- on ENCOUNTER_START
    CancelCoiledAltarPhase3Delay(self)
    CancelCoiledAltarGuillotineGlowTimers(self)
    self:DeactivateBuiltinAuraGlow(guillotineGlowKey)
    id = id or self:DifficultyCheck({15, 16})
    local diffData = self:GetEncounterAlertsForDifficulty(encID, id)
    local p1SoakAlert = diffData and diffData.P1Soak
    if p1SoakAlert then
        ScheduleCoiledAltarGuillotineGlowTimers(self, 1, p1SoakAlert.timers)
    end
    self.CoiledAltarInterruptAlert = id == 16 and diffData and diffData.InterruptAssignments
    self.CoiledAltarEternalNightfallAlert = diffData and diffData.EternalNightfallAbsorb
    self.CoiledAltarDebuffCircleAlert = diffData and diffData.DebuffCircle
    self.CoiledAltarEternalNightfallPreview = false
    local debuffCircleLoad = self.CoiledAltarDebuffCircleAlert and self:EvaluateLoad(self.CoiledAltarDebuffCircleAlert)
    StopCoiledAltarEternalNightfallListening(self, true)
    if self.CoiledAltarDebuffCircleAlert and self.CoiledAltarDebuffCircleAlert.enabled and debuffCircleLoad then
        local candidateFilters = CopyTable(gloombombOrbCandidateFilters)
        candidateFilters.maxDuration = candidateFilters.MaxDuration
        candidateFilters.MaxDuration = nil
        self:CreateAuraContainerCircle("CoiledAltarDebuffCircleContainer", "CoiledAltarDebuffCircleAuraSlot", self.CoiledAltarDebuffCircleAlert, "HARMFUL", candidateFilters)
        self:UpdateCoiledAltarDebuffCircle()
    else
        self:HideAuraContainerCircle("CoiledAltarDebuffCircleContainer")
    end
    local eternalNightfallActive = self.CoiledAltarEternalNightfallAlert and self.CoiledAltarEternalNightfallAlert.enabled and self:EvaluateLoad(self.CoiledAltarEternalNightfallAlert)
    if eternalNightfallActive then
        GetCoiledAltarEternalNightfallFrame(self)
        self:EncounterFunction("CoiledAltarEternalNightfall", function(eventFrame, event)
            local frame = self.CoiledAltarEternalNightfallFrame
            -- Ignore incidental absorb changes while waiting for Eternal Nightfall's cast.
            if event == "UNIT_SPELLCAST_START" then
                self.CoiledAltarEternalNightfallListening = true
            elseif event == "UNIT_ABSORB_AMOUNT_CHANGED" and frame and self.CoiledAltarEternalNightfallListening then
                local absorb = UnitGetTotalAbsorbs("boss2")
                if frame.EternalNightfallMaxAbsorb == nil then
                    ShowCoiledAltarEternalNightfall(self, false, absorb)
                else
                    frame:SetValue(absorb)
                    frame.AbsorbText:SetText(AbbreviateNumbers(absorb))
                end
            elseif event == "UNIT_SPELLCAST_STOP" and frame and frame.EternalNightfallMaxAbsorb ~= nil then
                HideCoiledAltarEternalNightfall(self)
            end
        end)
        if self.Phase == 2 then ArmCoiledAltarEternalNightfall(self, 2) end
    end
    local interruptAlertActive = self.CoiledAltarInterruptAlert and self.CoiledAltarInterruptAlert.enabled and self:EvaluateLoad(self.CoiledAltarInterruptAlert)
    if interruptAlertActive then
        self.CoiledAltarInterruptFrame = self.CoiledAltarInterruptFrame or CreateFrame("Frame")
        self:EncounterRegister("CoiledAltarInterruptAssignments", {"NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "RAID_TARGET_UPDATE", "PLAYER_FOCUS_CHANGED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}, true)
        self:EncounterRegister("CoiledAltarInterruptAssignments", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED"}, true)
        self:EncounterFunction("CoiledAltarInterruptAssignments", function(eventFrame, event, unit)
            if event == "NAME_PLATE_UNIT_ADDED" then
                AddCoiledAltarInterruptNameplate(self, unit)
            elseif event == "NAME_PLATE_UNIT_REMOVED" then
                RemoveCoiledAltarInterruptNameplate(self, unit)
            elseif event == "RAID_TARGET_UPDATE" then
                local bosses = self.CoiledAltarInterruptBosses
                if #bosses > 0 and UnitExists(bosses[#bosses].unit) then
                    for plateUnit, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
                        if display.plate then SyncCoiledAltarInterruptUnit(self, plateUnit) end
                    end
                end
                NSI:UpdateCoiledAltarInterruptDisplay()
            elseif event == "PLAYER_FOCUS_CHANGED" then
                SyncCoiledAltarInterruptUnit(self, "focus")
                for plateUnit, display in pairs(self.CoiledAltarInterruptNameplates or {}) do
                    if display.plate then SyncCoiledAltarInterruptUnit(self, plateUnit) end
                end
                NSI:UpdateCoiledAltarInterruptDisplay()
            elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
                if not self.CoiledAltarInterruptActive then return end
                RefreshCoiledAltarInterruptBosses(self)
                NSI:UpdateCoiledAltarInterruptDisplay()
            elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_INTERRUPTED" then
                local bossIndex = tonumber(unit:match("^boss(%d+)$"))
                if not self.CoiledAltarInterruptActive or not bossIndex or bossIndex < 3 or bossIndex > 4 then return end
                local interruptUnits = self.CoiledAltarInterruptUnits
                local bosses = self.CoiledAltarInterruptBosses
                if not interruptUnits[unit] or not UnitExists(bosses[#bosses].unit) then
                    -- Cast events can precede the engage event for a spawn or boss4 moving to boss3.
                    RefreshCoiledAltarInterruptBosses(self)
                end
                local ghost = interruptUnits[unit]
                if not ghost then return end
                if event == "UNIT_SPELLCAST_START" then
                    local soundGhost = interruptUnits["focus"]
                    if self.CoiledAltarInterruptAlert.DisplayStaticBox then
                        soundGhost = GetCoiledAltarInterruptStaticGhost(self)
                    end
                    if soundGhost == ghost then
                        PlayCoiledAltarInterruptSound(self, ghost)
                    end
                else
                    ghost.castCount = ghost.castCount + 1
                end
                NSI:UpdateCoiledAltarInterruptDisplay()
            end
        end)
        SetCoiledAltarInterruptPhase(self, false)
    else
        self:EncounterRegister("CoiledAltarInterruptAssignments", {"NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "RAID_TARGET_UPDATE", "PLAYER_FOCUS_CHANGED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}, false)
        self:EncounterRegister("CoiledAltarInterruptAssignments", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED"}, false)
        ResetCoiledAltarInterruptDisplay(self)
    end
    self.CoiledAltarWrongTargetAlert = diffData and diffData.P2_5WrongTarget
    HideCoiledAltarWrongTarget(self)
    local wrongTargetLoad = self.CoiledAltarWrongTargetAlert and self:EvaluateLoad(self.CoiledAltarWrongTargetAlert)
    self:EncounterFunction("CoiledAltarWrongTarget", function()
        UpdateCoiledAltarWrongTarget(self)
    end)
    self:EncounterRegister("CoiledAltarPhaseDetect", "UNIT_SPELLCAST_CHANNEL_START", true, "boss2")
    self:EncounterFunction("CoiledAltarPhaseDetect", function(_, e, unit)
        local activeTimelineCount = self:GetActiveEncounterTimelineEventCount()
        if e ~= "UNIT_SPELLCAST_CHANNEL_START" or self.Phase ~= 2 or activeTimelineCount ~= 0 then
            return
        end
        self.Phase = 2.5
        self:StartReminders(self.Phase)
        self.PhaseSwapTime = GetTime()
        self:DeactivateBuiltinAuraGlow(gloombombOrbGlowKey)
        self:UpdateCoiledAltarDebuffCircle()
        local alert = self.CoiledAltarWrongTargetAlert
        if alert and alert.enabled and self:EvaluateLoad(alert) then
            self.CoiledAltarWrongTargetEndTime = GetTime() + (alert.dur or 50)
            self:EncounterRegister("CoiledAltarWrongTarget", "PLAYER_TARGET_CHANGED", true)
            self.CoiledAltarWrongTargetTimer = C_Timer.NewTimer(alert.dur or 50, function()
                HideCoiledAltarWrongTarget(self)
            end)
            UpdateCoiledAltarWrongTarget(self)
        end
    end)
end

NSI.EncounterAlertStop[encID] = function(self)
    CancelCoiledAltarPhase3Delay(self)
    CancelCoiledAltarGuillotineGlowTimers(self)
    self:DeactivateBuiltinAuraGlow(guillotineGlowKey)
    HideCoiledAltarWrongTarget(self)
    self:HideAuraContainerCircle("CoiledAltarDebuffCircleContainer")
    self:HideReminderCirclePreview("CoiledAltarDebuffCirclePreview")
    StopCoiledAltarEternalNightfallListening(self, true)
    self.CoiledAltarEternalNightfallPreview = false
    HideCoiledAltarEternalNightfall(self)
    self:EncounterRegister("CoiledAltarInterruptAssignments", {"NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "RAID_TARGET_UPDATE", "PLAYER_FOCUS_CHANGED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}, false)
    self:EncounterRegister("CoiledAltarInterruptAssignments", {"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_INTERRUPTED"}, false)
    ResetCoiledAltarInterruptDisplay(self)
end

local detectedDurations = {
    [14] = {
        [1] = { time = 70, phase = function() return 2 end },
    },
    [15] = {
        [1] = { time = 70, phase = function() return 2 end },
    },
    [16] = {
        [1] = { time = 70, phase = function() return 2 end },
    },
}

NSI.DetectPhaseChange[encID] = function(self, e, info)
    local now = GetTime()
    if e ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or (not info) or (not self.PhaseSwapTime) or (not (now > self.PhaseSwapTime + 5)) or (not self.EncounterID) or (not self.Phase) then return end

    local difficultyID = self:DifficultyCheck({14, 15, 16})
    if (not difficultyID) or (not detectedDurations[difficultyID]) then return end

    if self.Phase == 2.5 then
        table.insert(self.Timelines, now)

        local addedcount = 0
        for _, timestamp in ipairs(self.Timelines) do
            if now < timestamp + 0.3 then addedcount = addedcount + 1 end
        end
        if addedcount < 4 then return end

        self.Phase = 3
        self:StartReminders(self.Phase)
        self.PhaseSwapTime = now
        StopCoiledAltarEternalNightfallListening(self, true)
        SetCoiledAltarInterruptPhase(self, true)
        HideCoiledAltarWrongTarget(self)
        ArmCoiledAltarEternalNightfall(self, 3)
        self.CoiledAltarPhase3DelayPending = true
        self:UpdateCoiledAltarDebuffCircle()
        self.CoiledAltarPhase3DelayTimer = C_Timer.NewTimer(6, function()
            self.CoiledAltarPhase3DelayTimer = nil
            self.CoiledAltarPhase3DelayPending = nil
            if self.EncounterID ~= encID or self.Phase ~= 3 then return end
            self:ActivateBuiltinAuraGlow(gloombombOrbGlowKey)
            self:UpdateCoiledAltarDebuffCircle()
        end)
        CancelCoiledAltarGuillotineGlowTimers(self)
        self:DeactivateBuiltinAuraGlow(guillotineGlowKey)
        local difficultyID = self:DifficultyCheck({15, 16})
        local diffData = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
        local p3SoakAlert = diffData and diffData.P3Soak
        if p3SoakAlert then
            ScheduleCoiledAltarGuillotineGlowTimers(self, 3, p3SoakAlert.timers)
        end
        return
    end

    local phaseinfo = detectedDurations[difficultyID][self.Phase]
    if not phaseinfo then return end

    if ApproximatelyEqual(info.duration, phaseinfo.time, 0.2) then
        local newphase = phaseinfo.phase(self.Phase)
        if newphase <= self.Phase then return end
        if self.Phase == 1 then
            CancelCoiledAltarGuillotineGlowTimers(self)
            self:DeactivateBuiltinAuraGlow(guillotineGlowKey)
        end
        self.Phase = newphase
        self:StartReminders(self.Phase)
        self.PhaseSwapTime = now
        ArmCoiledAltarEternalNightfall(self, newphase)
        SetCoiledAltarInterruptPhase(self, newphase == 2 or newphase == 3)
        self:UpdateCoiledAltarDebuffCircle()
    end
end
