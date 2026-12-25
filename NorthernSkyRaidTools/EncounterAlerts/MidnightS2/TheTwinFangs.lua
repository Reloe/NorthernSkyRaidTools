-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3421

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 734324750, boss2 = 734324750 },
    thresholds = {
        {phase = 1, time = 0, unit = "boss1", expected = 100},
        {phase = 1, time = 0, unit = "boss2", expected = 100},
        {phase = 1, time = 10, unit = "boss1", expected = 94},
        {phase = 1, time = 10, unit = "boss2", expected = 96.2},
        {phase = 1, time = 20, unit = "boss1", expected = 86.2},
        {phase = 1, time = 20, unit = "boss2", expected = 91.9},
        {phase = 1, time = 30, unit = "boss1", expected = 80.7},
        {phase = 1, time = 30, unit = "boss2", expected = 88.5},
        {phase = 1, time = 40, unit = "boss1", expected = 77.9},
        {phase = 1, time = 40, unit = "boss2", expected = 86.5},
        {phase = 1, time = 50, unit = "boss1", expected = 76.5},
        {phase = 1, time = 50, unit = "boss2", expected = 85.5},
        {phase = 1, time = 60, unit = "boss1", expected = 73.9},
        {phase = 1, time = 60, unit = "boss2", expected = 83.5},
        {phase = 1, time = 70, unit = "boss1", expected = 71.1},
        {phase = 1, time = 70, unit = "boss2", expected = 81.7},
        {phase = 1, time = 80, unit = "boss1", expected = 67.9},
        {phase = 1, time = 80, unit = "boss2", expected = 79.9},
        {phase = 1, time = 90, unit = "boss1", expected = 65.5},
        {phase = 1, time = 90, unit = "boss2", expected = 78.2},
        {phase = 1, time = 100, unit = "boss1", expected = 63.9},
        {phase = 1, time = 100, unit = "boss2", expected = 76.9},
        {phase = 1, time = 110, unit = "boss1", expected = 62.3},
        {phase = 1, time = 110, unit = "boss2", expected = 75.6},
        {phase = 1, time = 120, unit = "boss1", expected = 59.8},
        {phase = 1, time = 120, unit = "boss2", expected = 73.8},
        {phase = 1, time = 130, unit = "boss1", expected = 57.2},
        {phase = 1, time = 130, unit = "boss2", expected = 71.5},
        {phase = 1, time = 140, unit = "boss1", expected = 53.8},
        {phase = 1, time = 140, unit = "boss2", expected = 70.4},
        {phase = 1, time = 150, unit = "boss1", expected = 50.4},
        {phase = 1, time = 150, unit = "boss2", expected = 70.3},
        {phase = 1, time = 160, unit = "boss1", expected = 48.6},
        {phase = 1, time = 160, unit = "boss2", expected = 69},
        {phase = 1, time = 170, unit = "boss1", expected = 46.5},
        {phase = 1, time = 170, unit = "boss2", expected = 66},
        {phase = 1, time = 180, unit = "boss1", expected = 45},
        {phase = 1, time = 180, unit = "boss2", expected = 53.5},
        {phase = 1, time = 190, unit = "boss1", expected = 43.4},
        {phase = 1, time = 190, unit = "boss2", expected = 61.2},
        {phase = 1, time = 200, unit = "boss1", expected = 42.1},
        {phase = 1, time = 200, unit = "boss2", expected = 59.5},
        {phase = 1, time = 210, unit = "boss1", expected = 40.6},
        {phase = 1, time = 210, unit = "boss2", expected = 57.2},
        {phase = 1, time = 220, unit = "boss1", expected = 38.8},
        {phase = 1, time = 220, unit = "boss2", expected = 54.8},
        {phase = 1, time = 230, unit = "boss1", expected = 36.9},
        {phase = 1, time = 230, unit = "boss2", expected = 52.3},
        {phase = 1, time = 240, unit = "boss1", expected = 35.7},
        {phase = 1, time = 240, unit = "boss2", expected = 50.6},
        {phase = 1, time = 250, unit = "boss1", expected = 34.4},
        {phase = 1, time = 250, unit = "boss2", expected = 48.8},
        {phase = 1, time = 260, unit = "boss1", expected = 33.5},
        {phase = 1, time = 260, unit = "boss2", expected = 47.3},
        {phase = 1, time = 270, unit = "boss1", expected = 31.77},
        {phase = 1, time = 270, unit = "boss2", expected = 45.3},
        {phase = 1, time = 280, unit = "boss1", expected = 29.8},
        {phase = 1, time = 280, unit = "boss2", expected = 43},
        {phase = 1, time = 290, unit = "boss1", expected = 27.9},
        {phase = 1, time = 290, unit = "boss2", expected = 40.8},
        {phase = 1, time = 300, unit = "boss1", expected = 25.6},
        {phase = 1, time = 300, unit = "boss2", expected = 40.7},
        {phase = 1, time = 310, unit = "boss1", expected = 23.7},
        {phase = 1, time = 310, unit = "boss2", expected = 40.2},
        {phase = 1, time = 320, unit = "boss1", expected = 21.5},
        {phase = 1, time = 320, unit = "boss2", expected = 37.3},
        {phase = 1, time = 330, unit = "boss1", expected = 19.1},
        {phase = 1, time = 330, unit = "boss2", expected = 34},
        {phase = 1, time = 340, unit = "boss1", expected = 17},
        {phase = 1, time = 340, unit = "boss2", expected = 30.5},
        {phase = 1, time = 350, unit = "boss1", expected = 15.6},
        {phase = 1, time = 350, unit = "boss2", expected = 27.9},
        {phase = 1, time = 360, unit = "boss1", expected = 14.4},
        {phase = 1, time = 360, unit = "boss2", expected = 26.4},
        {phase = 1, time = 370, unit = "boss1", expected = 12.5},
        {phase = 1, time = 370, unit = "boss2", expected = 23.9},
        {phase = 1, time = 380, unit = "boss1", expected = 9.8},
        {phase = 1, time = 380, unit = "boss2", expected = 20.5},
        {phase = 1, time = 390, unit = "boss1", expected = 7.8},
        {phase = 1, time = 390, unit = "boss2", expected = 16.6},
        {phase = 1, time = 400, unit = "boss1", expected = 5.9},
        {phase = 1, time = 400, unit = "boss2", expected = 12.9},
        {phase = 1, time = 410, unit = "boss1", expected = 4.2},
        {phase = 1, time = 410, unit = "boss2", expected = 10.3},
        {phase = 1, time = 420, unit = "boss1", expected = 3.2},
        {phase = 1, time = 420, unit = "boss2", expected = 8.9},
        {phase = 1, time = 430, unit = "boss1", expected = 1.1},
        {phase = 1, time = 430, unit = "boss2", expected = 5.4},
        {phase = 1, time = 440, unit = "boss1", expected = 0},
        {phase = 1, time = 440, unit = "boss2", expected = 1.7},
        {phase = 1, time = 446, unit = "boss1", expected = 0},
        {phase = 1, time = 446, unit = "boss2", expected = 0},
    },
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1293979, sound = "Targeted"}, -- Corrosive Spit
    {spellID = 1290814, sound = "Spread"}, -- Coiling Ichor
}})

-- /run NSAPI:DebugEncounter(3421)

local soakTimers = {
    [15] = {71.4, 139.1, 240.8, 308.6, 410.3, 478.1},
    [16] = {64.7, 125.7, 219.8, 280.8, 374.9, 435.9},
}

local spitIchorGlowKey = "TwinFangsSpitIchor"

NSI:RegisterBuiltinAuraGlow(spitIchorGlowKey, {
    name = NSI:Loc("Spit & Ichor"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 14 seconds. Excludes role auras. Disabled from 10 seconds before until 10 seconds after each scheduled soak."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1290809,
    roles = {HEALER = true},
    color = {1, 0, 0, 1},
    candidateFilters = {isBossAura = true, isRoleAura = false, MaxDuration = 14},
})

local function CancelSpitIchorGlowTimers(self)
    local timers = self.SpitIchorGlowTimers or {}
    for timerIndex = 1, #timers do
        timers[timerIndex]:Cancel()
    end
    self.SpitIchorGlowTimers = {}
end

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local nonTankConditions = self:DefaultLoadConditions()
    nonTankConditions.Roles.DAMAGER = true
    nonTankConditions.Roles.HEALER = true

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true

    local meleeConditions = self:DefaultLoadConditions()
    meleeConditions.Roles.MELEE = true

    local DebuffOverviewPreview = [[
        return function(self)
            local alert = NSRT.EncounterAlerts[3421][16].DebuffOverview
            local overviewSettings = NSRT.ReminderSettings.DebuffOverviewSettings
            self:PreviewDebuffOverviewContainers("HARMFUL", {isFromPlayerOrPlayerPet = false, isBossOrRoleAura = false}, 1, 1, "TwinFangsDebuffOverview", false, false, true, 10, 20, {
                barColors = alert.BarColor or overviewSettings.barColors,
                backgroundColors = overviewSettings.backgroundColors,
                height = alert.BarHeight or overviewSettings.Height,
                previewIcon = alert.customIcon,
            }, true)
        end
    ]]

    local debuffOverviewOptions = {
        {Type = "Color", label = "Bar Color",
            get = [[return function() local a = NSRT.EncounterAlerts[3421][16].DebuffOverview local c = a.BarColor or NSRT.ReminderSettings.DebuffOverviewSettings.barColors return c[1], c[2], c[3], c[4] end]],
            set = [[return function(NSI, r, g, b, a) for i = 14, 16 do NSRT.EncounterAlerts[3421][i].DebuffOverview.BarColor = {r, g, b, a} end NSI:CreateDebuffOverviewContainers("HARMFUL", {isFromPlayerOrPlayerPet = false, isBossOrRoleAura = false}, 1, 1, "TwinFangsDebuffOverview", false, false, true, 10, {barColors = {r, g, b, a}}, true) end]],},
        {Type = "Slider", label = "Bar Height", min = 10, max = 100, step = 1,
            get = [[return function() local a = NSRT.EncounterAlerts[3421][16].DebuffOverview return a.BarHeight or NSRT.ReminderSettings.DebuffOverviewSettings.Height end]],
            set = [[return function(NSI, value) for i = 14, 16 do NSRT.EncounterAlerts[3421][i].DebuffOverview.BarHeight = value end NSI:CreateDebuffOverviewContainers("HARMFUL", {isFromPlayerOrPlayerPet = false, isBossOrRoleAura = false}, 1, 1, "TwinFangsDebuffOverview", false, false, true, 10, {height = value}, true) end]],},
    }

    local data = {Version = {versionNumber = 1, [1] = {customIcon = 1290336}}, group = "Twin Fangs", internalID = "DebuffOverview", name = "Eternal Venom Overview", text = "Eternal Venom Overview", customIcon = 1290336, DisplayType = "Bar", encID = encID,
        phase = 1, TTS = false, dur = 5, spellID = nil, difficulties = {14, 15, 16}, enabled = false, BlockCopy = true, NoEdit = true,
        Preview = DebuffOverviewPreview, id = 0.3, BarHeight = 25, extraOptions = debuffOverviewOptions,
    }
    self:AddEncounterAlert(data)

    local InterruptWhisperAlertPreview = [[
        return function(self)
            local alert = NSRT.EncounterAlerts[3421][16].InterruptWhisperAlert
            local info = self:CreateReminder(alert)
            if alert.ShowWhisperSender then
                local sender = secretwrap(UnitName("player"))
                local senderGUID = secretwrap(UnitGUID("player"))
                local classFilename = senderGUID and select(2, UnitClassFromGUID(senderGUID))
                local classColor = classFilename and C_ClassColor.GetClassColor(classFilename)
                local senderNameClassColored = classColor and C_ColorUtil.WrapTextInColor(sender, classColor) or sender
                info.text = string.format("%s - %s", alert.text, senderNameClassColored)
            end
            self:DisplayReminder(info)
        end
    ]]

    local data = {group = "Twin Fangs", internalID = "InterruptWhisperAlert", name = "Interrupt Whisper Alert", text = "Your Interrupt", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 3,
        sound = "|cFF4BAAC8Interrupt|r", difficulties = {16}, enabled = false, BlockCopy = true, id = 0.4, ShowWhisperSender = false, pinned = true,
        Preview = InterruptWhisperAlertPreview,
        extraOptions = {
            {Type = "Label", text = "This Alert shows up whenever you receive any whisper at all during the encounter. It cannot filter out wrong whispers."},
            {Type = "Checkbox", label = "Show Whisper Sender",
                get = [[return function() return NSRT.EncounterAlerts[3421][16].InterruptWhisperAlert.ShowWhisperSender or false end]],
                set = [[return function(NSI, value) NSRT.EncounterAlerts[3421][16].InterruptWhisperAlert.ShowWhisperSender = value end]],
            },
        },
    }
    self:AddEncounterAlert(data)

    local soak1Timers = {}
    local soak2Timers = {}
    local soak3Timers = {}
    -- Align each new eight-second alert's expiration with the existing soak bar's ticks.
    for difficulty, timers in pairs(soakTimers) do
        soak1Timers[difficulty] = {}
        soak2Timers[difficulty] = {}
        soak3Timers[difficulty] = {}
        for index, time in ipairs(timers) do
            soak1Timers[difficulty][index] = time - 3.5
            soak2Timers[difficulty][index] = time - 1.5
            soak3Timers[difficulty][index] = time
        end
    end

    local data = {group = "Twin Fangs", internalID = "Defensives", text = "Defensives", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 5,
        loadConditions = nonTankConditions, spellID = 1290956,
        timers = {
            [15] = {52.3, 120, 221.7, 289.5, 391.2, 458.9},
            [16] = {46.9, 107.9, 202, 263.1, 357.1, 418},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Soak", text = "Soak", DisplayType = "Bar", encID = encID, phase = 1, TTS = true, dur = 8, spellID = 1290516,
    Ticks = {4.5, 6.5}, barColors = {1, 0, 0, 1},
        timers = soakTimers,
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Soak1", name = "Soak 1", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1290516,
        enabled = false, timers = {[16] = soak1Timers[16]},
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Soak2", name = "Soak 2", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1290516,
        enabled = false, timers = {[16] = soak2Timers[16]},
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Soak3", name = "Soak 3", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 8, spellID = 1290516,
        enabled = false, timers = {[16] = soak3Timers[16]},
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "PreSpread", name = "Pre-Spread", text = "Pre-Spread", DisplayType = "Circle", encID = encID, phase = 1, TTS = "Spread", dur = 6,
        loadConditions = nonTankConditions, spellID = 1290809,
        timers = {
            [15] = {48.5, 116.2, 218, 285.7, 387.4, 455.1},
            [16] = {43.8, 104.8, 198.7, 259.6, 353.7, 414.6},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "WatchSide", name = "Watch Side", text = "Watch Side", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 6, spellID = 1294293,
        timers = {
            [15] = {150.5, 319.9},
            [16] = {136, 290.9},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Adds", text = "Adds", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = 1291404,
        timers = {
            [15] = {39.7, 107.5, 209.2, 276.9, 378.6, 446.4},
            [16] = {35, 96, 190, 251, 345, 406},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Orbs", text = "Orbs", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = 1289994,
        timers = {
            [15] = {12.9, 80.7, 182.4, 250.2, 351.8, 419.6},
            [16] = {11.9, 72.9, 166.7, 227.7, 321.6, 382.6},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "TankSoak", name = "Tank Soak", text = "Soak", DisplayType = "Bar", encID = encID, phase = 1, TTS = true, TTSTimer = 12, dur = 12, spellID = 1288538,
        loadConditions = tankConditions,
        Ticks = {6, 9},
        isConditional = {
            text = "This Alert only shows if you have threat on boss2.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss2") return threat and threat >= 2 end]],
        },
        timers = {
            [15] = {32.5, 100.3, 202, 269.8, 371.4, 439.2},
            [16] = {30.4, 91.4, 185.4, 246.4, 342.4, 403.4},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 1, [1] = {name = "Push", text = "Push", loadConditions = meleeConditions}}, group = "Twin Fangs", internalID = "WatchSpawns", name = "Push", text = "Push", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 6, spellID = 1288538,
        loadConditions = meleeConditions,
        timers = {
            [15] = {20.5, 88.3, 190, 257.8, 359.4, 427.2},
            [16] = {18.3, 79.3, 172.3, 233.3, 327.3, 388.3},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Twin Fangs", internalID = "Knock", text = "Knock", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 6, spellID = 1289192,
        textColors = {1, 0, 0, 1},
        loadConditions = tankConditions,
        isConditional = {
            text = "This Alert only shows if you have threat on boss1.",
            func = [[return function() local threat = UnitThreatSituation("player", "boss1") return threat and threat >= 2 end]],
        },
        timers = {
            [15] = {9.9, 77.7, 179.4, 247.2, 348.8, 416.6},
            [16] = {9, 70, 164, 225, 318.9, 379.9},
        },
    }
    self:AddEncounterAlert(data)
end

NSI.EncounterAlertStart[encID] = function(self, id)
    CancelSpitIchorGlowTimers(self)
    self:ActivateBuiltinAuraGlow(spitIchorGlowKey)
    local difficultyID = id or self:DifficultyCheck({14, 15, 16})
    local soakTimes = soakTimers[difficultyID] or {}
    for soakTimeIndex = 1, #soakTimes do
        local soakTime = soakTimes[soakTimeIndex]
        self.SpitIchorGlowTimers[#self.SpitIchorGlowTimers + 1] = C_Timer.NewTimer(soakTime - 10, function()
            self:DeactivateBuiltinAuraGlow(spitIchorGlowKey)
        end)
        self.SpitIchorGlowTimers[#self.SpitIchorGlowTimers + 1] = C_Timer.NewTimer(soakTime + 10, function()
            self:ActivateBuiltinAuraGlow(spitIchorGlowKey)
        end)
    end

    local diffData = NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][id or self:DifficultyCheck({14, 15, 16})]
    local alert = diffData and diffData.DebuffOverview
    if alert and alert.enabled and self:EvaluateLoad(alert) then
        local overviewSettings = NSRT.ReminderSettings.DebuffOverviewSettings
        self:CreateDebuffOverviewContainers("HARMFUL", {isFromPlayerOrPlayerPet = false, isBossOrRoleAura = false}, 1, 1, "TwinFangsDebuffOverview", false, false, true, 10, {
            height = alert.BarHeight or overviewSettings.Height,
            barColors = alert.BarColor or overviewSettings.barColors,
        }, true)
        self:SetDebuffOverviewContainersShown(true, "TwinFangsDebuffOverview")
    else
        self:SetDebuffOverviewContainersShown(false, "TwinFangsDebuffOverview")
    end

    local interruptWhisperAlert = NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][16] and NSRT.EncounterAlerts[encID][16].InterruptWhisperAlert
    if interruptWhisperAlert and interruptWhisperAlert.enabled and self:EvaluateLoad(interruptWhisperAlert) then
        local info = self:CreateReminder(interruptWhisperAlert)
        self:EncounterFunction("TwinFangsInterruptWhisper", function(_, _, _, sender, ...)
            if interruptWhisperAlert.ShowWhisperSender then
                local senderGUID = select(10, ...)
                local classFilename = senderGUID and select(2, UnitClassFromGUID(senderGUID))
                local classColor = classFilename and C_ClassColor.GetClassColor(classFilename)
                local senderNameClassColored = classColor and C_ColorUtil.WrapTextInColor(sender, classColor) or sender
                info.text = string.format("%s - %s", interruptWhisperAlert.text, senderNameClassColored)
            else
                info.text = interruptWhisperAlert.text
            end
            self:DisplayReminder(info)
        end)
        self:EncounterRegister("TwinFangsInterruptWhisper", "CHAT_MSG_WHISPER", true)
    end
end

NSI.EncounterAlertStop[encID] = function(self)
    CancelSpitIchorGlowTimers(self)
    self:SetBuiltinAuraGlowActive(spitIchorGlowKey, nil)
    self:SetDebuffOverviewContainersShown(false, "TwinFangsDebuffOverview")
end
