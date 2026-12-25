-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3420

NSI.PaceComparisonDefaults[encID] = {
    maxHealth = { boss1 = 1059658500 },
    thresholds = {
        {phase = 1, time = 0, unit = "boss1", expected = 100},
        {phase = 1, time = 10, unit = "boss1", expected = 97},
        {phase = 1, time = 20, unit = "boss1", expected = 91},
        {phase = 1, time = 30, unit = "boss1", expected = 88},
        {phase = 1, time = 40, unit = "boss1", expected = 85},
        {phase = 1, time = 50, unit = "boss1", expected = 83},
        {phase = 1, time = 60, unit = "boss1", expected = 80},
        {phase = 1, time = 70, unit = "boss1", expected = 78},
        {phase = 1, time = 80, unit = "boss1", expected = 76},
        {phase = 1, time = 90, unit = "boss1", expected = 74},
        {phase = 1, time = 100, unit = "boss1", expected = 73},
        {phase = 1, time = 110, unit = "boss1", expected = 69},
        {phase = 1, time = 120, unit = "boss1", expected = 65},
        {phase = 1, time = 130, unit = "boss1", expected = 62},
        {phase = 1, time = 140, unit = "boss1", expected = 60},
        {phase = 1, time = 150, unit = "boss1", expected = 58},
        {phase = 1, time = 160, unit = "boss1", expected = 56},
        {phase = 1, time = 170, unit = "boss1", expected = 54},
        {phase = 1, time = 180, unit = "boss1", expected = 53.2},
        {phase = 1, time = 190, unit = "boss1", expected = 51.4},
        {phase = 1, time = 200, unit = "boss1", expected = 48.9},
        {phase = 1, time = 210, unit = "boss1", expected = 47},
        {phase = 1, time = 220, unit = "boss1", expected = 45.5},
        {phase = 1, time = 230, unit = "boss1", expected = 43.6},
        {phase = 1, time = 240, unit = "boss1", expected = 39.9},
        {phase = 1, time = 250, unit = "boss1", expected = 36.2},
        {phase = 1, time = 260, unit = "boss1", expected = 34.1},
        {phase = 1, time = 270, unit = "boss1", expected = 32},
        {phase = 1, time = 280, unit = "boss1", expected = 30.1},
        {phase = 1, time = 290, unit = "boss1", expected = 27.8},
        {phase = 1, time = 300, unit = "boss1", expected = 25},
        {phase = 1, time = 310, unit = "boss1", expected = 24},
        {phase = 1, time = 320, unit = "boss1", expected = 22},
        {phase = 1, time = 330, unit = "boss1", expected = 20},
        {phase = 1, time = 340, unit = "boss1", expected = 18},
        {phase = 1, time = 350, unit = "boss1", expected = 16},
        {phase = 1, time = 360, unit = "boss1", expected = 13.6},
        {phase = 1, time = 370, unit = "boss1", expected = 8.4},
        {phase = 1, time = 380, unit = "boss1", expected = 4.2},
        {phase = 1, time = 390, unit = "boss1", expected = 1.1},
        {phase = 1, time = 395, unit = "boss1", expected = 0},
    },
}

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1305963, sound = "Debuff"}, -- Venomous Surge
    {spellID = 1285453, sound = "North"}, -- Raging Crosswinds South Debuff (so we tell player to go North)
    {spellID = 1285425, sound = "South"}, -- Raging Crosswinds North Debuff (so we tell player to go South)
    {spellID = 1297096, sound = "West"}, -- Raging Crosswinds East Debuff (so we tell player to go West)
    {spellID = 1297111, sound = "East"}, -- Raging Crosswinds West Debuff (so we tell player to go East)
    {spellID = 1305621, sound = "Targeted"}, -- Serpent's Fury
    {spellID = 1297707, sound = "Left"}, -- Virulence
    {spellID = 1299899, sound = "Right"}, -- Virulence - both debuffs are real, similar to Starsplinters
}})

-- /run NSAPI:DebugEncounter(3420)

NSI:RegisterBuiltinAuraGlow("SszorakVenomousSurge", {
    name = NSI:Loc("Venomous Surge"),
    triggerDescription = NSI:Loc("Glows on boss debuffs with a maximum total duration of 12 seconds. Excludes role auras."),
    encounterID = encID,
    group = "Season 2",
    menuIcon = 1305963,
    roles = {HEALER = true},
    color = {1, 0, 0, 1},
    candidateFilters = {isBossAura = true, isRoleAura = false, MaxDuration = 12},
})

local tankComboTimers = {
    [14] = {5.5, 57.7, 143.7, 196, 282, 334},
    [15] = {5.5, 57.7, 143.7, 196, 282, 334},
    [16] = {4.9, 52, 132, 179, 259, 306.1},
}

local damageAmpTimers = {
    [14] = {125, 277.1, 429.2},
    [15] = {111.1, 249.3, 387.5},
    [16] = {100, 227.1, 354.2},
}

local venomousSurgeCastTimers = {
    [14] = {36.25, 95, 188.3, 247, 340.3},
    [15] = {32.2, 84.4, 170.3, 222.6, 308.5, 360.8},
    [16] = {29, 76, 156, 203, 283, 330},
}

-- boss1target briefly changes to each bomb target during the bomb cast.
-- cast start -> target cleared -> bomb 1 (~+1.6s, held 0.4-1.2s) -> cleared -> bomb 2 (~+3.6s, held ~0.4s) -> cleared -> back to active tank.
-- We use boss1 UNIT_TARGET events to determine the bomb targets.
local venomousSurgeBombsPerCast = 2
local bombDuration = 10


NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
    for difficultyID = 14, 16 do
        self:RemoveEncounterAlert(encID, difficultyID, "VenomousSurgeAssignment")
    end

    local tankConditions = self:DefaultLoadConditions()
    tankConditions.Roles.TANK = true
    local nontankConditions = self:DefaultLoadConditions()
    nontankConditions.Roles.HEALER = true
    nontankConditions.Roles.DAMAGER = true

    local data = {group = "Sszorak", internalID = "TankCombo", name = "Tank Combo", text = "Tank Combo", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 6, spellID = 1277002,
        loadConditions = tankConditions,
        textColors = {1, 0, 0, 1},
        timers = {
            [15] = tankComboTimers[15],
            [16] = tankComboTimers[16],
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Sszorak", internalID = "DamageAmp", name = "Damage Amp", text = "Damage Amp", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 6, spellID = 1286033,
        timers = {
            [15] = damageAmpTimers[15],
            [16] = damageAmpTimers[16],
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Sszorak", internalID = "SetMarkers", name = "Mark Reminder", text = "Set Markers", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 5,
        difficulties = {16}, enabled = false,
        timers = {
            [16] = {9.9, 137, 264},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Sszorak", internalID = "Bait", text = "Bait", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 8, spellID = 1305959,
        loadConditions = tankConditions,
        timers = {
            [15] = venomousSurgeCastTimers[15],
            [16] = venomousSurgeCastTimers[16],
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Sszorak", internalID = "WindDebuffs", text = "Wind-Debuffs", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 6, spellID = 1285419,
        timers = {
            [15] = {44, 96, 182, 234, 320, 372},
            [16] = {39.7, 86.7, 166.8, 213.8, 293.9, 340.9},
        },
    }
    self:AddEncounterAlert(data)
    local data = {group = "Sszorak", internalID = "Debuffs", text = "Debuffs", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 6, spellID = 1305963,
        loadConditions = nontankConditions,
        timers = {
            [15] = {37.2, 89.5, 175.4, 227.6, 313.5, 365.8},
            [16] = {32, 79.8, 159, 206.8, 286, 333.8},
        },
    }
    self:AddEncounterAlert(data)

    local data = {Version = {versionNumber = 2, [1] = {loadConditions = {}}, [2] = {customIcon = 1297367}}, group = "Sszorak", internalID = "SerpentsFury", name = "Serpent's Fury", text = "Stack Up", customIcon = 1297367, DisplayType = "Text", encID = encID, phase = 1, TTS = "Stack", dur = 6,
        loadConditions = {},
        timers = {
            [16] = {25.5, 72.5, 152.5, 199.5, 279.5, 326.6},
        },
    }
    self:AddEncounterAlert(data)

    local WindsPreview = [[
        return function(self, update)
            if self.IsSszorakWindsPreview then
                self.EncounterAlertStop[3420](self, true)
                self.IsSszorakWindsPreview = false
            else
                self.EncounterAlertStart[3420](self, 16, "Winds Helper")
                self.IsSszorakWindsPreview = true
            end
        end
    ]]

    local data = {group = "Sszorak", internalID = "WindsHelper", name = "Winds Helper", text = nil, DisplayType = "Text", encID = encID, phase = nil, TTS = false, dur = 5,
        spellID = nil, id = 0, difficulties = {14, 15, 16}, enabled = true, BlockCopy = true, Preview = WindsPreview,
        Scale = 1, Anchor = "CENTER", relativeTo = "CENTER", xOffset = -500, yOffset = 400, BackgroundColor = {0.2, 0.2, 0.2, 1}, ShowSenderNames = false, RaidLeaderOnly = false,
        customIcon = 1285732,
        extraOptions = {
            { Type = "Label", text = "Winds Helper" },
            { Type = "Slider", label = "Scale", min = 0.5, max = 2,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3420][16].WindsHelper.Scale or 1 end]],
                set = [[return function(NSI, v) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.Scale    = v end NSI.EncounterAlertStop[3420](NSI, true) NSI.EncounterAlertStart[3420](NSI, 16, "Winds Helper") end]]},
            { Type = "Slider",   label = "xOffset",        min = -2000, max = 2000,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3420][16].WindsHelper.xOffset  or 200 end]],
                set = [[return function(NSI, v) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.xOffset  = v end NSI.EncounterAlertStop[3420](NSI, true) NSI.EncounterAlertStart[3420](NSI, 16, "Winds Helper") end]]},
            { Type = "Slider",   label = "yOffset",        min = -2000, max = 2000,
                get = [[return function(NSI) return NSRT.EncounterAlerts[3420][16].WindsHelper.yOffset  or -300 end]],
                set = [[return function(NSI, v) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.yOffset  = v end NSI.EncounterAlertStop[3420](NSI, true) NSI.EncounterAlertStart[3420](NSI, 16, "Winds Helper") end]]},
            { Type = "Color",    label = "BackgroundColor",
                get = [[return function(NSI) local c = NSRT.EncounterAlerts[3420][16].WindsHelper.BackgroundColor or {0.2,0.2,0.2,1} return c[1],c[2],c[3],c[4] end]],
                set = [[return function(NSI, r,g,b,a) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.BackgroundColor = {r,g,b,a} end NSI.EncounterAlertStop[3420](NSI, true) NSI.EncounterAlertStart[3420](NSI, 16, "Winds Helper") end]]},
            { Type = "Checkbox", label = "ShowSenderNames",
                get = [[return function(NSI) return NSRT.EncounterAlerts[3420][16].WindsHelper.ShowSenderNames  or false  end]],
                set = [[return function(NSI, v) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.ShowSenderNames  = v end NSI.EncounterAlertStop[3420](NSI, true) NSI.EncounterAlertStart[3420](NSI, 16, "Winds Helper") end]],
                tooltip = {title = "ShowSenderNames", desc = "Shows the sender next to each entered number."}},
            { Type = "Checkbox", label = "RaidLeaderOnly",
                get = [[return function(NSI) return NSRT.EncounterAlerts[3420][16].WindsHelper.RaidLeaderOnly  or false  end]],
                set = [[return function(NSI, v) for i=14, 16 do NSRT.EncounterAlerts[3420][i].WindsHelper.RaidLeaderOnly  = v end end]],
                tooltip = {title = "RaidLeaderOnly", desc = "Only raid chat messages from the raid leader fill the display, so other people talking in raid chat can't mess up the order. The person pressing the macros has to be raid leader."}},
            { Type = "Button", label = "Create Macros", width = 150,
                func = [[return function()
                    local iconIDs = {"137001", "137002", "137003", "137004", "137005", "137006", "137007", "137008"}
                    for i=1, 8 do
                        local macroName = "NSRT_SSZORAK_" .. i
                        if not GetMacroInfo(macroName) then
                            CreateMacro(macroName, iconIDs[i], "/raid " .. i)
                        else
                            EditMacro(macroName, macroName, iconIDs[i], "/raid " .. i)
                        end
                    end
                end]],
                tooltip = {title = "Create Macros", desc = "Creates macros that post numbers 1 through 8 with the matching raid-marker icons and will trigger the display mid-fight. All you have to do is press the macro's in the order you want the Knocks to be triggered during the Dmg-Amp. If new messages come in after 3 have already filled it will simply start from the beginning, that way you can fix mistakes."}},
        },
    }
    self:AddEncounterAlert(data)

    local BombPreview = [[
        return function(self, update)
            if self.IsSszorakBombPreview then
                self.EncounterAlertStop[3420](self, true)
                self.IsSszorakBombPreview = false
            else
                self.EncounterAlertStart[3420](self, 16, "Debuff Targets")
                self.IsSszorakBombPreview = true
            end
        end
    ]]

    local data = {group = "Sszorak", internalID = "VenomousSurgeTargets", name = "Debuff Targets", text = nil, DisplayType = "Bar", encID = encID, phase = nil, TTS = false, dur = bombDuration,
        spellID = 1305959, id = 0.1, difficulties = {14, 15, 16}, enabled = false, BlockCopy = true, Preview = BombPreview,
        customIcon = 1305959,
    }
    self:AddEncounterAlert(data)

    for difficultyID = 14, 16 do
        self:RemoveEncounterAlert(encID, difficultyID, "MarkerMap")
    end
end

NSI.EncounterAlertStart[encID] = function(self, id, preview)
    local realpull = not id
    id = id or self:DifficultyCheck({14, 15, 16})
    local diffData = self:GetEncounterAlertsForDifficulty(encID, id)
    if not diffData then return end

    local winds = diffData.WindsHelper
    if winds and ((winds.enabled and self:EvaluateLoad(winds) and realpull) or (preview and preview == "Winds Helper")) then
        local s = winds
        if not self.WindsFrame then
            self.WindsFrame = CreateFrame("Frame", nil, self.NSRTFrame, "BackdropTemplate")
            self.WindsFrame:SetSize(240, 80)
            self.WindsFrame:SetFrameStrata("MEDIUM")
            self.WindsDisplay = {}
            self.WindsNumbers = {}
            self.WindsSenderNames = {}
            for index = 1, 4 do
                local icon = self.WindsFrame:CreateFontString(nil, "ARTWORK")
                icon:SetFont(self:GetGlobalFontPath(), 15)
                icon:SetPoint("BOTTOMLEFT", self.WindsFrame, "BOTTOMLEFT", (index - 1) * 60, 0)
                self.WindsDisplay[index] = icon

                local number = self.WindsFrame:CreateFontString(nil, "OVERLAY")
                number:SetFont(self:GetGlobalFontPath(), 22, "OUTLINE")
                number:SetPoint("BOTTOM", icon, "TOP", 0, 2)
                number:SetTextColor(1, 1, 1, 1)
                self.WindsNumbers[index] = number

                local senderName = self.WindsFrame:CreateFontString(nil, "OVERLAY")
                senderName:SetFont(self:GetGlobalFontPath(), 16, "OUTLINE")
                senderName:SetPoint("TOP", icon, "BOTTOM", 0, -2)
                senderName:SetTextColor(1, 1, 1, 1)
                self.WindsSenderNames[index] = senderName
            end
        end

        local function HideAllWinds()
            self.WindsFrame:Hide()
            for index = 1, 4 do
                self.WindsDisplay[index]:Hide()
                self.WindsNumbers[index]:Hide()
                self.WindsSenderNames[index]:Hide()
            end
            self.WindsCount = 0
            self.WindsOrder = {}
            self.WindsOrderCount = 0
            self.BombCount = 0
        end

        local function DisplayWind(pos, text, sender, senderGUID, senderDisplayName)
            if not pos then
                self.WindsCount = (self.WindsCount or 0) + 1
                if self.WindsCount > 4 then
                    HideAllWinds()
                    self.WindsCount = 1
                end
                pos = self.WindsCount
            end

            self.WindsOrder = self.WindsOrder or {}
            self.WindsOrder[pos] = text
            self.WindsOrderCount = math.max(self.WindsOrderCount or 0, pos)

            self.WindsFrame:Show()
            self.WindsDisplay[pos]:SetFormattedText("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%s:48:48|t", text)
            self.WindsDisplay[pos]:Show()
            self.WindsNumbers[pos]:SetText(pos)
            self.WindsNumbers[pos]:Show()
            if s.ShowSenderNames then
                local classFilename = senderGUID and select(2, UnitClassFromGUID(senderGUID))
                local classColor = classFilename and C_ClassColor.GetClassColor(classFilename)
                local senderNameClassColored = senderDisplayName or (classColor and C_ColorUtil.WrapTextInColor(sender, classColor) or sender)
                self.WindsSenderNames[pos]:SetFormattedText("%s", senderNameClassColored)
                self.WindsSenderNames[pos]:Show()
            else
                self.WindsSenderNames[pos]:Hide()
            end
        end
        self.WindsFrame:ClearAllPoints()
        self.WindsFrame:SetScale(s.Scale)
        self.WindsFrame:SetPoint(s.Anchor, self.NSRTFrame, s.relativeTo, s.xOffset, s.yOffset)
        self.WindsFrame:SetBackdrop({
            bgFile = [[Interface\Buttons\WHITE8X8]],
            edgeFile = [[Interface\Buttons\WHITE8X8]],
            edgeSize = 1,
        })
        self.WindsFrame:SetBackdropColor(unpack(s.BackgroundColor))
        self.WindsFrame:SetBackdropBorderColor(unpack(s.BackgroundColor))
        HideAllWinds()

        if preview then
            self.IsSszorakWindsPreview = true
            self:MakeDraggable(self.WindsFrame, s, true, false, function(_, settings)
                for difficultyID = 14, 16 do
                    local alerts = self:GetEncounterAlertsForDifficulty(encID, difficultyID)
                    local difficultySettings = alerts and alerts.WindsHelper
                    if difficultySettings then
                        difficultySettings.xOffset = settings.xOffset
                        difficultySettings.yOffset = settings.yOffset
                        difficultySettings.Anchor = settings.Anchor
                        difficultySettings.relativeTo = settings.relativeTo
                    end
                end
            end)
            local previewNumbers = {1, 2, 3, 4, 5, 6, 7, 8}
            for index = 8, 2, -1 do
                local swapIndex = math.random(index)
                previewNumbers[index], previewNumbers[swapIndex] = previewNumbers[swapIndex], previewNumbers[index]
            end
            for index = 1, 4 do
                DisplayWind(index, secretwrap(previewNumbers[index]), secretwrap(UnitName("player")), secretwrap(UnitGUID("player")))
            end
            return
        end

        self:EncounterRegister("SszorakWinds", {"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER"}, true)
        self:EncounterFunction("SszorakWinds", function(_, event, message, sender, ...)
            if s.RaidLeaderOnly and event ~= "CHAT_MSG_RAID_LEADER" then return end
            local senderGUID = select(10, ...)
            local senderDisplayName = event == "CHAT_MSG_RAID_LEADER" and UnitExists("raid1") and NSAPI:Shorten("raid1", 12, false, "GlobalNickNames") or nil
            DisplayWind(nil, message, sender, senderGUID, senderDisplayName)
        end)

        local damageAmp = diffData.DamageAmp
        local resetTimes = damageAmp and damageAmp.timers or damageAmpTimers[id]
        self.WindsResetTimers = {}
        for _, time in ipairs(resetTimes or {}) do
            self.WindsResetTimers[#self.WindsResetTimers + 1] = C_Timer.NewTimer(time + 20, function()
                HideAllWinds()
            end)
        end
    end

    local bombs = diffData.VenomousSurgeTargets
    local bombsActive = bombs and ((bombs.enabled and self:EvaluateLoad(bombs) and realpull) or (preview and preview == "Debuff Targets"))
    if bombsActive then
        local windsActive = (winds and winds.enabled and self:EvaluateLoad(winds)) and true or false
        local function DisplayBomb(unit)
            if not UnitExists(unit) then return end
            self.BombCount = (self.BombCount or 0) + 1
            local pos = self.BombCount
            local unitName = preview and secretwrap(UnitName(unit)) or UnitName(unit)
            local classFilename = select(2, UnitClass(unit))
            local classColor = C_ClassColor.GetClassColor(classFilename)
            unitName = C_ColorUtil.WrapTextInColor(unitName, classColor)
            local info = self:CreateReminder({
                internalID = bombs.internalID,
                text = "",
                DisplayType = "Bar",
                spellID = 1305959,
                dur = bombDuration,
                encID = encID,
                phase = self.Phase,
                TTS = false,
                sticky = 0,
                IsAlert = true,
            })
            if not info then return end
            info.text = unitName
            local F = self:DisplayReminder(info)
            if not F then return end
            if preview then
                self.SszorakBombPreviewFrames = self.SszorakBombPreviewFrames or {}
                self.SszorakBombPreviewFrames[#self.SszorakBombPreviewFrames + 1] = F
            end

            if not windsActive then -- Just show names (no markers) if winds helper is disabled.
                if F.SszorakBombMarker then F.SszorakBombMarker:Hide() end
                return
            end
            if not F.SszorakBombMarker then
                F.SszorakBombMarker = F:CreateFontString(nil, "OVERLAY")
                F.SszorakBombMarker:SetFont(self:GetGlobalFontPath(), NSRT.ReminderSettings.BarSettings.FontSize, "OUTLINE")
                F.SszorakBombMarker:SetPoint("RIGHT", F.Icon, "LEFT", -4, 0)
                F:HookScript("OnHide", function() F.SszorakBombMarker:Hide() end)
            end

            if pos <= (self.WindsOrderCount or 0) then
                local iconSize = NSRT.ReminderSettings.BarSettings.FontSize
                F.SszorakBombMarker:SetFormattedText("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%s:%d:%d|t", self.WindsOrder[pos], iconSize, iconSize)
            else
                F.SszorakBombMarker:SetText(NSI:EncounterAlertLoc("Backup"))
            end
            F.SszorakBombMarker:Show()
        end
        self.BombCount = 0

        if preview then
            self.IsSszorakBombPreview = true
            self.SszorakBombPreviewFrames = {}
            if windsActive and (self.WindsOrderCount or 0) < 4 then
                self.WindsOrder = {}
                for index = 1, 4 do
                    self.WindsOrder[index] = secretwrap(index)
                end
                self.WindsOrderCount = 4
            end
            for _ = 1, 4 do -- 2 sets of bombs so we can see the "backup" text.
                DisplayBomb("player")
            end
            return
        end

        self:EncounterFunction("SszorakBombTargets", function()
            local exists = UnitExists("boss1target")
            if issecretvalue(exists) or not exists then return end -- the boss drops its target between each bomb
            self.BombWindowCaptures = (self.BombWindowCaptures or 0) + 1
            if bombsActive then
                DisplayBomb("boss1target")
            end
            if self.BombWindowCaptures >= venomousSurgeBombsPerCast then
                self:EncounterRegister("SszorakBombTargets", "UNIT_TARGET", false, "boss1")
            end
        end)

        self.BombWindowCaptures = 0
        self.BombWindowTimers = {}
        for _, castTime in ipairs(venomousSurgeCastTimers[id] or {}) do
            self.BombWindowTimers[#self.BombWindowTimers + 1] = C_Timer.NewTimer(castTime, function()
                self.BombWindowCaptures = 0
                self:EncounterRegister("SszorakBombTargets", "UNIT_TARGET", true, "boss1")
            end)
        end
    end
end

NSI.EncounterAlertStop[encID] = function(self)
    self:EncounterRegister("SszorakWinds", {"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER"}, false)
    if self.IsSszorakWindsPreview and self.WindsFrame then
        self:MakeDraggable(self.WindsFrame, nil, false)
    end
    self.IsSszorakWindsPreview = false
    if self.WindsResetTimers then
        for _, timer in ipairs(self.WindsResetTimers) do
            timer:Cancel()
        end
        self.WindsResetTimers = nil
    end
    if self.WindsFrame then
        self.WindsFrame:Hide()
        for index = 1, 4 do
            self.WindsDisplay[index]:Hide()
            self.WindsNumbers[index]:Hide()
            self.WindsSenderNames[index]:Hide()
        end
        self.WindsCount = 0
    end
    self.WindsOrder = {}
    self.WindsOrderCount = 0

    self.IsSszorakBombPreview = false
    if self.SszorakBombPreviewFrames then
        for _, frame in ipairs(self.SszorakBombPreviewFrames) do
            frame:Hide()
        end
        self.SszorakBombPreviewFrames = nil
    end
    self:EncounterRegister("SszorakBombTargets", "UNIT_TARGET", false, "boss1")
    self.BombWindowCaptures = 0
    if self.BombWindowTimers then
        for _, timer in ipairs(self.BombWindowTimers) do
            timer:Cancel()
        end
        self.BombWindowTimers = nil
    end
    self.BombCount = 0
end

NSI.AddAssignments[encID] = function(self, id) -- on ENCOUNTER_START
    local settings = self.Assignments and self.Assignments[encID]
    if not settings then return end

    local diff = id or self:DifficultyCheck({14, 15, 16})
    if not diff or not tankComboTimers[diff] then return end
    if UnitGroupRolesAssigned("player") == "TANK" then return end

    local group
    if diff == 16 then
        if not settings.Mythic then return end
        group = self:GetSubGroup("player") <= 2 and 1 or 2
    else
        if not settings.NormalHeroic then return end
        local _, first = self:GetSortedGroup(true, false, false)
        group = 2
        for _, member in ipairs(first) do
            if UnitIsUnit(member.unitid, "player") then
                group = 1
                break
            end
        end
    end

    local alert = self:CreateDefaultAlert("", "Text", nil, nil, 1, encID, true)
    alert.dur = 6
    alert.TTSTimer = 0
    for _, timer in ipairs(tankComboTimers[diff]) do
        alert.time = timer
        alert.text = group == 1 and NSI:EncounterAlertLoc("|cFF00FF00Soak Left") or NSI:EncounterAlertLoc("|cFF00FF00Soak Right")
        alert.TTS = group == 1 and NSI:EncounterAlertLoc("Soak Left") or NSI:EncounterAlertLoc("Soak Right")
        self:AddToReminder(alert)
    end

    if NSRT.AssignmentSettings.OnPull then
        local side = group == 1 and "Left" or "Right"
        self:DisplayText(string.format(NSI:EncounterAlertLoc("You are assigned to soak |cFF00FF00%s|r"), NSI:EncounterAlertLoc(side)), 5)
    end
end
