local addonName, NSI = ...
if NSI.CurrentMidnightSeason ~= 3 then return end

-- Gemellus Prime
local encID = 3545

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

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local healerConditions = self:DefaultLoadConditions()
    healerConditions.Roles.HEALER = true
    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local data = {group = "Gemellus Prime", internalID = "CosmicRip", name = "Cosmic Rip", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318359,
        phaseTimers = {
            [15] = {[1] = {16.4, 63.9, 134.8, 182.7, 241.2, 288.6, 342.9}},
            [16] = {[1] = {16.4, 63.9, 134.8, 182.7, 241.2, 288.6, 342.9}},
        },
    }
    self:AddEncounterAlert(data)

    local transitionCondition = {
        text = "This alert only shows while boss2 exists.",
        func = [[return function() return UnitExists("boss2") end]],
    }

    local data = {group = "Gemellus Prime", internalID = "CosmicRipTransition", name = "Cosmic Rip (Transition)", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318359,
        isConditional = transitionCondition,
        phaseTimers = {
            [15] = {[1] = {116.0, 218.1, 321.0}},
            [16] = {[1] = {116.0, 218.1, 321.0}},
        },
    }
    self:AddEncounterAlert(data)

    local gravityPulses = {
        {suffix = "", nameSuffix = "", leadTime = 8,
            times = {
                23.9, 33.9, 70.2, 92.4, 142.3, 146.2, 151.5, 189.0,
                240.9, 246.4, 248.7, 292.9, 304.9, 350.4, 395.5, 446.6, 492.7,
            },
        },
        -- boss2 can appear less than eight seconds before the transition push.
        {suffix = "Transition", nameSuffix = " (Transition)", leadTime = 6, times = {109.3, 141.4, 210.9, 313.9}, condition = transitionCondition},
    }
    local channelDuration = 2
    for _, pulse in ipairs(gravityPulses) do
        local channelEnds = {}
        for index, time in ipairs(pulse.times) do
            channelEnds[index] = time + channelDuration
        end
        self:AddEncounterAlert({
            group = "Gemellus Prime", internalID = "GravityPulse"..pulse.suffix, name = "Gravity Pulse"..pulse.nameSuffix,
            text = "Push in: %p", DisplayType = "Text", encID = encID, TTS = self:EncounterAlertLoc("Pushback"), dur = pulse.leadTime,
            spellID = 1318160, HideTimer = true, isConditional = pulse.condition,
            phaseTimers = {[15] = {[1] = pulse.times}, [16] = {[1] = CopyTable(pulse.times)}},
        })
        self:AddEncounterAlert({
            group = "Gemellus Prime", internalID = "GravityPulseChannel"..pulse.suffix, name = "Gravity Pulse Channel"..pulse.nameSuffix,
            text = "Push", DisplayType = "Text", encID = encID, TTS = false, dur = channelDuration,
            spellID = 1318160, isConditional = pulse.condition,
            phaseTimers = {[15] = {[1] = channelEnds}, [16] = {[1] = CopyTable(channelEnds)}},
        })
    end

    local data = {group = "Gemellus Prime", internalID = "AstralCinders", name = "Astral Cinders", text = "Dispels", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315895,
        loadConditions = healerConditions,
        phaseTimers = {
            [15] = {[1] = {12.0, 33.8, 54.6, 81.3, 130.9, 152.7, 173.8, 237.3, 259.1, 279.9, 339.0, 360.9}},
            [16] = {[1] = {12.0, 33.8, 54.6, 81.3, 130.9, 152.7, 173.8, 237.3, 259.1, 279.9, 339.0, 360.9}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Gemellus Prime", internalID = "PsychicSear", name = "Psychic Sear", text = "Spread", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315869,
        phaseTimers = {
            [15] = {[1] = {5.7, 40.9, 75.1, 124.1, 159.3, 230.4, 264.5, 332.2, 366.3}},
            [16] = {[1] = {5.7, 40.9, 75.1, 124.1, 159.3, 230.4, 264.5, 332.2, 366.3}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Gemellus Prime", internalID = "GalacticBlast", name = "Galactic Blast", text = "Hit+Knock", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1315808,
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {20.2, 39.7, 56.8, 73.8, 139.9, 158.1, 175.5, 245.0, 262.1, 279.1, 346.8, 373.6}},
            [16] = {[1] = {20.2, 39.7, 56.8, 73.8, 139.9, 158.1, 175.5, 245.0, 262.1, 279.1, 346.8, 373.6}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Gemellus Prime", internalID = "Taunt", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {20.7, 40.2, 57.3, 74.3, 140.4, 158.6, 176.0, 245.5, 262.6, 279.6, 347.3, 374.1}},
            [16] = {[1] = {20.7, 40.2, 57.3, 74.3, 140.4, 158.6, 176.0, 245.5, 262.6, 279.6, 347.3, 374.1}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Gemellus Prime", internalID = "MercurialGemellus", name = "Mercurial Gemellus", text = "Interrupt Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325658,
        phaseTimers = {
            [15] = {[1] = {32.8, 151.3, 257.7, 359.4}},
            [16] = {[1] = {32.8, 151.3, 257.7, 359.4}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Gemellus Prime", internalID = "Proliferate", name = "Proliferate", text = "Star Formation", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318509,
        phaseTimers = {
            [15] = {[1] = {99.0, 201.3, 303.5}},
            [16] = {[1] = {99.0, 201.3, 303.5}},
        },
    }
    self:AddEncounterAlert(data)
end

