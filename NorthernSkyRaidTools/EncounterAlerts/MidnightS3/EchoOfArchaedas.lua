-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local encID = 3546

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1300055450 },
    thresholds = {},
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1321541, sound = "Spread"}, -- Lockdown
    {spellID = 1335603, sound = "Spread"}, -- Umbral Grasp
    {spellID = 1325254, sound = "Spread"}, -- Dark Lightning
    {spellID = 1330866, sound = "DropStar"}, -- Darkened Cosmos
    {spellID = 1321860, sound = "Targeted"}, -- Forging Strike
    {spellID = 1323435, sound = "Targeted"}, -- Eclipsed Verdict
    {spellID = 1326106, sound = "Go Light", eventType = "removed"}, -- Unauthorized Access
    {spellID = 1326854, sound = "Fixate"}, -- Containment
    {spellID = 1324619, sound = "Done", eventType = "removed"}, -- Mainframe Component
    {spellID = 1324619, sound = "Collect"}, -- Mainframe Component
}})

local TransitionPuzzleTime = 211
local WarderPreviewEnergy = {0, 19, 20, 50, 80, 81, 100}
local MythicPhaseTwoDurations = {[30.5] = true, [16] = true, [22] = true}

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

local StellarMightSpellID = 1331627
NSI:RegisterBuiltinAuraTracking("ArchaedasStellarMight", {
    name = NSI:Loc("Archaedas: Stellar Might"),
    encounterID = encID,
    group = "Season 3",
    defaultAttachTo = "Player",
    attachToEnabledOnly = true,
    previewSpellIDs = {StellarMightSpellID},
    isActive = function(self) return self.Phase == 1 end,
    defaults = {
        DisplayType = "Icon", Unit = "boss1", UnitType = "Enemy", Limit = 1,
        DurationFontSize = 22, xOffset = 0, yOffset = -150,
        TrackingMode = "Filters", PreviewSpellID = StellarMightSpellID,
        AuraFilters = {Helpful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, isRoleAura = true, MaxDuration = 30},
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Boss-Stacks"), FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "BOTTOM", relativeTo = "TOP", XOffset = 0, YOffset = 4},
        },
        loadConditions = {Roles = {TANK = true}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
    },
})

local function IsArchaedasTransitionActive(self)
    return self.ArchaedasTransitionActive == true
end

local circles = {
    {
        key = "ArchaedasDarkenedCosmos", name = NSI:Loc("Archaedas: Darkened Cosmos"),
        spellID = 1330866, text = NSI:Loc("Drop Star"), ringColor = {1, 0, 0, 1},
        filters = {isFromPlayerOrPlayerPet = false, isBossAura = true, MaxDuration = 6},
        isActive = function(self) return self.Phase == 2 end,
    },
    {
        key = "ArchaedasDarkLightning", name = NSI:Loc("Archaedas: Dark Lightning"),
        spellID = 1325254, text = NSI:Loc("Spread"),
        filters = {isFromPlayerOrPlayerPet = false, isBossAura = false, MaxDuration = 5, DispelTypes = {Magic = "Inverted"}},
        isActive = IsArchaedasTransitionActive,
    },
}
for index, circle in ipairs(circles) do
    NSI:RegisterBuiltinAuraTracking(circle.key, {
        name = circle.name, encounterID = encID, group = "Season 3",
        isActive = circle.isActive, previewSpellIDs = {circle.spellID},
        defaults = {
            DisplayType = "Circle", Unit = "player", Limit = 1,
            TrackingMode = "Filters", PreviewSpellID = circle.spellID,
            AuraFilters = {Harmful = "Enabled"}, CandidateFilters = circle.filters,
            CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_5px.png]],
            ShowBackgroundRing = true, RingColor = circle.ringColor, Width = 200, Height = 200, xOffset = 0, yOffset = 0,
            HideStackText = true, HideTooltip = true, DurationFontSize = 24, DurationColor = {1, 1, 1, 1},
            CustomTexts = {
                {Enabled = true, Text = circle.text, FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "CENTER", relativeTo = "CENTER", XOffset = 0, YOffset = 18},
            },
            loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[15] = true, [16] = true}},
        },
    })
end

NSI:RegisterBuiltinAuraTracking("ArchaedasMainframeComponent", {
    name = NSI:Loc("Archaedas: Mainframe Component"),
    encounterID = encID, group = "Season 3",
    isActive = IsArchaedasTransitionActive, previewSpellIDs = {1324619},
    defaults = {
        DisplayType = "Text", Unit = "player", Limit = 1,
        TrackingMode = "Filters", PreviewSpellID = 1324619,
        AuraFilters = {Harmful = "Enabled"},
        CandidateFilters = {isFromPlayerOrPlayerPet = false, isBossAura = true},
        AuraNameEnabled = false, HideTooltip = true,
        Width = 400, Height = 70, xOffset = 0, yOffset = 350,
        CustomTexts = {
            {Enabled = true, Text = NSI:Loc("Carrying Orb"), FontSize = 44, Color = {0, 1, 0, 1}, Anchor = "CENTER", relativeTo = "CENTER", XOffset = 0, YOffset = 0},
        },
        loadConditions = {Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, Difficulties = {[16] = true}},
    },
})

NSI.EncounterPreviewTimings[encID] = function(difficultyID)
    if difficultyID == 15 then
        return {
            phases = {[2] = 241.45},
            alerts = {},
        }
    elseif difficultyID == 16 then
        return {
            phases = {[2] = 293.09},
            alerts = {CorruptedCustodian = {228.32, 236.32}},
        }
    end
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true
    local phaseOneGroup = "Echo of Archaedas (P1)"
    local phaseTwoGroup = "Echo of Archaedas (P2)"

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "WarderEnergy", name = "Warder Energy", text = "Warder Energy", DisplayType = "Text", encID = encID, phase = 1, TTS = false,
        difficulties = {15, 16}, enabled = true, isSpecialDisplay = true, BlockCopy = true, NoEdit = true, loadConditions = tankConditions,
        Font = "Expressway", FontSize = 32, Anchor = "CENTER", relativeTo = "CENTER", xOffset = 0, yOffset = 500,
        Preview = [[return function(NSI)
            if NSI.ArchaedasWarderEnergyPreview then
                NSI:StopArchaedasWarderEnergy()
            else
                local alerts = NSI:GetEncounterAlertsForDifficulty(3546, 16)
                NSI:StartArchaedasWarderEnergy(alerts and alerts.WarderEnergy, true)
            end
        end]],
        extraOptions = {
            {Type = "Dropdown", label = "Font",
                get = [[return function() return NSRT.EncounterAlerts[3546][16].WarderEnergy.Font end]],
                set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3546][difficultyID].WarderEnergy.Font = value end NSI:UpdateArchaedasWarderEnergyStyle() end]],
                values = [[return function(NSI) local fonts = {} for _, font in ipairs(NSI.LSM:List("font")) do fonts[#fonts + 1] = {label = font, value = font} end return fonts end]],
            },
            {Type = "Slider", label = "FontSize", min = 10, max = 100, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3546][16].WarderEnergy.FontSize end]],
                set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3546][difficultyID].WarderEnergy.FontSize = value end NSI:UpdateArchaedasWarderEnergyStyle() end]],
            },
            {Type = "Slider", label = "xOffset", min = -2000, max = 2000, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3546][16].WarderEnergy.xOffset end]],
                set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3546][difficultyID].WarderEnergy.xOffset = value end NSI:UpdateArchaedasWarderEnergyStyle() end]],
            },
            {Type = "Slider", label = "yOffset", min = -2000, max = 2000, step = 1,
                get = [[return function() return NSRT.EncounterAlerts[3546][16].WarderEnergy.yOffset end]],
                set = [[return function(NSI, value) for difficultyID = 15, 16 do NSRT.EncounterAlerts[3546][difficultyID].WarderEnergy.yOffset = value end NSI:UpdateArchaedasWarderEnergyStyle() end]],
            },
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "ReverberatingSlams", name = "Reverberating Slams", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1331541,
        phaseTimers = {
            [15] = {[1] = {51.7, 67.5, 114.2, 130.4, 178.2, 193.3}},
            [16] = {[1] = {51.9, 67.3, 114.8, 130.4, 146.2, 178.1, 194.0, 209.9}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "Lockdown", name = "Lockdown", text = "Puzzle", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1321568,
        phaseTimers = {
            [15] = {[1] = {6.0, 69.0, 132.0}},
            [16] = {[1] = {6.0, 69.0, 132.0}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "TransitionPuzzle", name = "Eclipsed Lattice", text = "Transition Puzzle", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1336589,
        Version = {versionNumber = 1, [1] = {spellID = 1336589}},
        phaseTimers = {
            [16] = {[1] = {TransitionPuzzleTime}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "ForgingStrike", name = "Forging Strike", text = "Hit+Knock", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1317329,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[1] = {27.7, 59.4, 90.7, 122.4, 153.7, 185.4, 200.8}},
            [16] = {[1] = {27.7, 59.4, 90.7, 122.4, 153.7, 185.4, 200.8}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "DeployConstructs", name = "Deploy Constructs", text = "Adds", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1321060,
        phaseTimers = {
            [15] = {[1] = {41.1, 103.7, 167.3}},
            [16] = {[1] = {41.1, 104.1, 167.3}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "DirectiveWhirlwindStart", name = "Directive: Whirlwind", text = "Bait", DisplayType = "Text", encID = encID, TTS = self:EncounterAlertLoc("Bait"), dur = 6, spellID = 1322317,
        phaseTimers = {
            [15] = {[1] = {49.3, 97.6, 144.8, 193.2}},
            [16] = {[1] = {49.3, 97.3, 144.8, 192.8}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "CorruptedCustodian", name = "Corrupted Custodian", text = "Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 4, spellID = 1326117,
        phaseTimers = {
            [15] = {[1] = {213.3, 221.3, 229.3, 237.3}},
        },
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "CorruptedCustodian", name = "Corrupted Custodian", text = "Adds", DisplayType = "Text", encID = encID, TTS = false, dur = 4, spellID = 1326117,
        difficulties = {16}, isSpecialDisplay = true,
    })

    self:AddEncounterAlert({group = phaseOneGroup, internalID = "DarkLightning", name = "Dark Lightning", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1325258,
        phaseTimers = {
            [15] = {[1] = {216.0, 226.0, 236.0, 246.0}},
            [16] = {[1] = {216, 226, 236, 246, 256, 266, 276, 286, 296, 306, 316, 326, 336}},
        },
    })

    self:AddEncounterAlert({group = phaseTwoGroup, internalID = "EclipsedVerdict", name = "Eclipsed Verdict", text = "Tank-Hit", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1318047,
        loadConditions = tankConditions, Version = {versionNumber = 1, [1] = {loadConditions = tankConditions}},
        textColors = {1, 0, 0, 1},
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        phaseTimers = {
            [15] = {[2] = {23.0, 53.0, 83.0, 113.0, 143.0, 173.0}},
            [16] = {[2] = {21.0, 51.0, 81.0, 111.0, 141.0, 171.0}},
        },
    })

    self:AddEncounterAlert({group = phaseTwoGroup, internalID = "TauntP2", name = "Taunt", text = "Taunt", customIcon = 355, DisplayType = "Text", encID = encID, TTS = true, TTSTimer = 0, dur = 3,
        textColors = {0, 1, 0, 1}, loadConditions = tankConditions, isTaunt = true,
        isConditional = {
            text = "This Alert only shows if you do not have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat < 2 end]],
        },
        phaseTimers = {
            [15] = {[2] = {19.0, 49.0, 79.0, 109.0, 139.0, 169.0}},
            [16] = {[2] = {17.0, 47.0, 77.0, 107.0, 137.0, 167.0}},
        },
    })

    self:AddEncounterAlert({group = phaseTwoGroup, internalID = "CorruptedMass", name = "Corrupted Mass", text = "Soaks", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1323561,
        phaseTimers = {
            [15] = {[2] = {24.5, 54.5, 84.5, 114.5, 144.5, 174.5}},
            [16] = {[2] = {21.0, 51.0, 81.0, 111.0, 141.0, 171.0}},
        },
    })

    self:AddEncounterAlert({group = phaseTwoGroup, internalID = "DarkenedCosmos", name = "Darkened Cosmos", text = "Debuffs", DisplayType = "Text", encID = encID, TTS = false, dur = 8, spellID = 1330345,
        phaseTimers = {
            [15] = {[2] = {32.7, 62.5, 93.8, 122.5, 153.0, 182.5}},
            [16] = {[2] = {30.5, 60.5, 90.5, 120.5, 150.5, 180.5}},
        },
    })

    self:AddEncounterAlert({group = phaseTwoGroup, internalID = "DirectiveEradicate", name = "Directive: Eradicate", text = "Beams", DisplayType = "Text", encID = encID, TTS = true, dur = 8, spellID = 1333721,
        phaseTimers = {
            [15] = {[2] = {29.9, 59.5, 79.5, 106.0, 134.5, 153.9, 178.6}},
            [16] = {[2] = {29.9, 59.5, 79.5, 106.0, 134.5, 153.9, 178.6}},
        },
    })
end

function NSI:UpdateArchaedasWarderEnergyStyle()
    local frame = self.ArchaedasWarderEnergyFrame
    local alert = self.ArchaedasWarderEnergyAlert
    if not frame or not alert then return end

    frame:SetSize(400, alert.FontSize + 8)
    frame:ClearAllPoints()
    frame:SetPoint(alert.Anchor, self.NSRTFrame, alert.relativeTo, alert.xOffset, alert.yOffset)
    local font = self.LSM:Fetch("font", alert.Font)
    frame.Label:SetFont(font, alert.FontSize, "OUTLINE")
end

function NSI:UpdateArchaedasWarderEnergy()
    local frame = self.ArchaedasWarderEnergyFrame
    local alert = self.ArchaedasWarderEnergyAlert
    if not alert then return end
    local preview = self.ArchaedasWarderEnergyPreview
    if not preview and (self.Phase ~= 1 or not UnitExists("boss2")) then
        frame:Hide()
        return
    end

    local energy, percent
    if preview then
        frame.previewIndex = frame.previewIndex % #WarderPreviewEnergy + 1
        local previewEnergy = WarderPreviewEnergy[frame.previewIndex]
        local caps = bit.bor(Enum.SecretCapability.Scalar, Enum.SecretCapability.Format)
        energy, percent = secretwrapwithcaps(caps, previewEnergy, previewEnergy / 100)
    else
        energy = UnitPower("boss2", Enum.PowerType.Energy)
        percent = UnitPowerPercent("boss2", Enum.PowerType.Energy, false, CurveConstants.ZeroToOne)
    end
    frame.Label:SetFormattedText("%s: %d", alert.text, energy)
    frame.Label:SetTextColor(frame.ColorCurve:Evaluate(percent):GetRGBA())
    frame:Show()
end

function NSI:StopArchaedasWarderEnergy()
    if self.ArchaedasWarderEnergyPreviewTicker then
        self.ArchaedasWarderEnergyPreviewTicker:Cancel()
        self.ArchaedasWarderEnergyPreviewTicker = nil
    end
    if self.EncounterFrames and self.EncounterFrames.ArchaedasWarderEnergy then
        self.EncounterFrames.ArchaedasWarderEnergy:UnregisterAllEvents()
    end
    if self.ArchaedasWarderEnergyFrame then
        self:MakeDraggable(self.ArchaedasWarderEnergyFrame, nil, false)
        self.ArchaedasWarderEnergyFrame:Hide()
    end
    self.ArchaedasWarderEnergyPreview = false
    self.ArchaedasWarderEnergyAlert = nil
end

function NSI:StartArchaedasWarderEnergy(alert, preview)
    self:StopArchaedasWarderEnergy()
    if not alert or (not preview and (not alert.enabled or not self:EvaluateLoad(alert) or self.Phase ~= 1)) then return end

    local frame = self.ArchaedasWarderEnergyFrame
    if not frame then
        frame = CreateFrame("Frame", "NSRTArchaedasWarderEnergy", self.NSRTFrame)
        frame.Label = frame:CreateFontString(nil, "OVERLAY")
        frame.Label:SetPoint("CENTER")
        local red = CreateColor(1, 0, 0, 1)
        frame.ColorCurve = C_CurveUtil.CreateColorCurve()
        frame.ColorCurve:SetType(Enum.LuaCurveType.Step)
        frame.ColorCurve:AddPoint(0, red)
        frame.ColorCurve:AddPoint(0.2, CreateColor(1, 1, 1, 1))
        -- Energy is integral. Keep 80 white and switch to red above it.
        frame.ColorCurve:AddPoint(0.80001, red)
        frame.ColorCurve:AddPoint(1, red)
        self.ArchaedasWarderEnergyFrame = frame
    end
    frame:SetFrameStrata("HIGH")
    self.ArchaedasWarderEnergyAlert = alert
    self.ArchaedasWarderEnergyPreview = preview == true
    self:UpdateArchaedasWarderEnergyStyle()
    if preview then
        frame.previewIndex = 0
        self:MakeDraggable(frame, alert, true, false, function(display, settings)
            for difficultyID = 15, 16 do
                local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
                local difficultySettings = alerts and alerts.WarderEnergy
                if difficultySettings then
                    difficultySettings.Anchor = settings.Anchor
                    difficultySettings.relativeTo = settings.relativeTo
                    difficultySettings.xOffset = settings.xOffset
                    difficultySettings.yOffset = settings.yOffset
                end
            end
        end)
        self.ArchaedasWarderEnergyPreviewTicker = C_Timer.NewTicker(1, function() self:UpdateArchaedasWarderEnergy() end)
    else
        self:EncounterFunction("ArchaedasWarderEnergy", function(eventFrame, event, unit, powerType)
            if event == "UNIT_POWER_UPDATE" and powerType ~= "ENERGY" then return end
            self:UpdateArchaedasWarderEnergy()
        end)
        self:EncounterRegister("ArchaedasWarderEnergy", "UNIT_POWER_UPDATE", true, "boss2")
        self:EncounterRegister("ArchaedasWarderEnergy", "INSTANCE_ENCOUNTER_ENGAGE_UNIT", true)
    end
    self:UpdateArchaedasWarderEnergy()
end

NSI.EncounterAlertStart[encID] = function(self, id)
    self.ArchaedasPhaseEvents = nil
    self.ArchaedasTransitionEventID = nil
    self.ArchaedasTransitionActive = nil
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", false)
    id = id or self:DifficultyCheck({15, 16})
    self.ArchaedasMythic = id == 16
    local alerts = self:GetEncounterAlertsForDifficulty(encID, id)
    self:StartArchaedasWarderEnergy(alerts and alerts.WarderEnergy)
end

NSI.EncounterAlertStop[encID] = function(self)
    self.ArchaedasPhaseEvents = nil
    self.ArchaedasTransitionEventID = nil
    self.ArchaedasTransitionActive = nil
    self.ArchaedasMythic = nil
    local waveFrame = self.EncounterFrames and self.EncounterFrames.ArchaedasCustodianWaves
    if waveFrame then waveFrame:UnregisterEvent("NAME_PLATE_UNIT_ADDED") end
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", false)
    self:StopArchaedasWarderEnergy()
end

NSI.DetectPhaseChange[encID] = function(self, event, info, state, eventID)
    if self.Phase ~= 1 then return end
    if event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
        if not self.ArchaedasTransitionEventID or eventID ~= self.ArchaedasTransitionEventID or state ~= Enum.EncounterTimelineEventState.Canceled then return end
        self.ArchaedasTransitionEventID = nil
        -- Let the last short Bulwark debuffs expire before the first Lightning wave at 216s.
        table.insert(self.ReminderTimer, C_Timer.NewTimer(4, function()
            self.ArchaedasTransitionActive = true
            self:UpdateAuraTrackingEncounterVisibility()
        end))
        if not self.ArchaedasMythic then return end
        local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
        if not alerts or not alerts.CorruptedCustodian or not alerts.CorruptedCustodian.enabled then return end

        self:EncounterFunction("ArchaedasCustodianWaves", function(frame, event, unit)
            local now = GetTime()
            -- The Warder can remain active after Eclipsed Lattice lands.
            if now - self.PhaseSwapTime < TransitionPuzzleTime or UnitExists("boss2") or not UnitCanAttack("player", unit) then return end
            frame:UnregisterEvent(event)

            local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
            local alert = alerts and alerts.CorruptedCustodian
            if not alert or not alert.enabled then return end
            for waveOffset = 8, 16, 8 do
                local spawnTime = now + waveOffset
                table.insert(self.ReminderTimer, C_Timer.NewTimer(math.max(waveOffset - alert.dur, 0), function()
                    local alerts = self:GetEncounterAlertsForDifficulty(encID, 16)
                    local alert = alerts and alerts.CorruptedCustodian
                    if not alert or not alert.enabled or not self:EvaluateLoad(alert) then return end
                    local remaining = spawnTime - GetTime()
                    if remaining <= 0 then return end

                    local data = CopyTable(alert)
                    data.dur = math.min(data.dur, remaining)
                    self:DisplayReminder(self:CreateReminder(data))
                end))
            end
        end)
        self:EncounterRegister("ArchaedasCustodianWaves", "NAME_PLATE_UNIT_ADDED", true)
        return
    end
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" then return end

    local isMythic = self.ArchaedasMythic
    local duration = info.duration
    local now = GetTime()
    if now < self.PhaseSwapTime + 10 then
        if duration == 210 then
            self.ArchaedasTransitionEventID = info.id
        end
        return
    end
    if isMythic and not MythicPhaseTwoDurations[duration] then return end
    if not self.ArchaedasPhaseEvents or now - self.ArchaedasPhaseEvents.startTime > 0.3 then
        self.ArchaedasPhaseEvents = {startTime = now, count = 0, durations = isMythic and {} or nil}
    end
    local events = self.ArchaedasPhaseEvents
    if isMythic then
        if events.durations[duration] then return end
        events.durations[duration] = true
    elseif duration == 32.5 then
        events.durationMatched = true
    end
    events.count = events.count + 1
    if events.count < 3 or (not isMythic and not events.durationMatched) then return end

    self.Phase = 2
    self.ArchaedasTransitionActive = nil
    local waveFrame = self.EncounterFrames and self.EncounterFrames.ArchaedasCustodianWaves
    if waveFrame then waveFrame:UnregisterEvent("NAME_PLATE_UNIT_ADDED") end
    self:StopArchaedasWarderEnergy()
    self.PhaseSwapTime = events.startTime
    self.ArchaedasPhaseEvents = nil
    self:SetBuiltinAuraGlowActive("ArchaedasDirectiveEradicate", true)
    self:UpdateAuraTrackingEncounterVisibility()
    self:StartReminders(self.Phase)
end

