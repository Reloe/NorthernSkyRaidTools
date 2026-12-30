-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local settingsRef = {
    Icon = "IconSettings",
    Bar = "BarSettings",
    Text = "TextSettings",
    Circle = "CircleSettings",
}

local ClassToTauntID = {
    [1] = 355, -- Warrior
    [2] = 62124, -- Paladin
    [6] = 56222, -- Death Knight
    [10] = 115546, -- Monk
    [11] = 6795, -- Druid
    [12] = 185245, -- Demon Hunter
}

local Taunts = {}
for _, spellID in pairs(ClassToTauntID) do Taunts[spellID] = true end

local function CopyReminderInfo(info)
    local copy = {}
    for key, value in pairs(info) do
        copy[key] = value
    end
    return copy
end

function NSI:ResolveReminderDisplay(info)
    local spellID = info.spellID
    if info.isTaunt then
        local class = select(3, UnitClass("player"))
        spellID = ClassToTauntID[class] or spellID
    end
    spellID = spellID and tonumber(spellID)
    local kind = info.DisplayType
    if not settingsRef[kind] then
        kind = spellID and NSRT.ReminderSettings.SpellDisplayType or "Text"
    end
    return NSRT.ReminderSettings[settingsRef[kind]], kind, spellID
end

function NSI:PrepareReminder(info)
    if not (info.IsAlert or info.IsAssignment or info.IsPrePull or info.isAnchorPreview) and self:IsUsingTLReminders() then return end
    local settings = NSRT.ReminderSettings
    info.time = info.time or info.dur or 60
    info.encID = info.encID or 0
    local display
    display, info.DisplayType, info.spellID = self:ResolveReminderDisplay(info)
    if type(info.textColors) == "string" then
        local colors = {}
        for color in info.textColors:gmatch("([^%s:]+)") do
            table.insert(colors, tonumber(color))
        end
        if info.DisplayType == "Bar" then
            info.barColors = colors
            info.textColors = nil
        elseif info.DisplayType == "Circle" then
            info.ringColors = colors
            info.textColors = nil
        else
            info.textColors = colors
        end
    end
    if info.TTS == "true" then info.TTS = true end
    if info.TTS == "false" then info.TTS = false end
    if info.TTS == nil then
        info.TTS = (info.spellID and settings.SpellTTS) or ((not info.spellID) and settings.TextTTS)
    end
    if info.TTSTimer == nil then
        -- set TTS timer to the specified duration or if no duration was specified, set it to the default value
        info.TTSTimer = info.dur or ((info.spellID and settings.SpellTTSTimer) or settings.TextTTSTimer)
    end
    if info.dur == nil then
        info.dur = info.spellID and settings.SpellDuration or settings.TextDuration
    end
    if info.countdown == nil then
        info.countdown = info.spellID and settings.SpellCountdown or settings.TextCountdown
        if info.countdown == 0 then info.countdown = false end
    end
    info.dur = tonumber(info.dur)
    info.time = tonumber(info.time)
    info.TTSTimer = tonumber(info.TTSTimer)
    info.countdown = tonumber(info.countdown)
    info.castDuration = tonumber(info.castDuration)
    if info.castDuration then
        info.bossID = info.bossID or "boss1"
        info.timerVariance = tonumber(info.timerVariance) or 2
        info.bossEvent = info.bossEvent or "UNIT_SPELLCAST_START"
    end
    if info.dur > info.time then info.dur = info.time end -- force duration to be equal to time if an alert is set very early into the phase
    if info.TTSTimer > info.time then info.TTSTimer = info.time end -- same for TTSTimer
    if info.countdown and info.countdown > info.time then info.countdown = info.time end -- same for countdown
    info.phase = tonumber(info.phase) or 1
    local rawtext
    info.text, rawtext = self:FormatReminderText(info.text)
    if (settings.SpellName or settings.SpellNameTTS) and info.spellID and not info.text then -- display spellname if text is empty, also make TTS that spellname
        local spell = C_Spell.GetSpellInfo(info.spellID)
        if spell then
            info.text = settings.SpellName and spell.name or "" -- set text to SpellName
            info.TTS = info.TTS and type(info.TTS) ~= "string" and spell.name or info.TTS -- Set TTS to SpellName
        end
    end
    if info.TTS and info.text and type(info.TTS) == "boolean" then -- if tts is "true" convert it to the rawtext, which is the text before converting it to display raid-icons
        info.TTS = rawtext
    end
    if info.TTS and type(info.TTS) == "string" and ((settings.AnnounceSpellDuration and info.spellID) or (settings.AnnounceTextDuration and not info.spellID)) and not (info.IsAlert or info.IsAssignment) then
        info.TTS = info.TTS.." in "..info.TTSTimer
    end
    if info.glowunit then
        local glowtable = {}
        for name in info.glowunit:gmatch("([^%s:]+)") do
            if name ~= "glowunit" then
                table.insert(glowtable, name)
            end
        end
        info.glowunit = glowtable
    end
    -- play default sound if enabled and no TTS/Sound was specified
    if settings.PlayDefaultSound and info.spellID and (type(info.TTS) == "boolean" or not info.TTS) and (not info.sound) and (not (info.IsAlert or info.IsAssignment)) then
        info.sound = settings.DefaultSound
    end

    if not info.previewSpeed then
        self.ProcessedReminder = self.ProcessedReminder or {}
        local encounter = self.ProcessedReminder[info.encID]
        if not encounter then
            encounter = {}
            self.ProcessedReminder[info.encID] = encounter
        end
        local phase = encounter[info.phase]
        if not phase then
            phase = {}
            encounter[info.phase] = phase
        end
        info.id = #phase + 1
    end
    info.name = info.name or info.internalID
    info.sticky = info.sticky or display.Sticky
    info.glowColors = info.glowunit and (info.glowColors or settings.GlowSettings.colors)
    if info.Decimals == nil then info.Decimals = display.Decimals end
    if info.DisplayType == "Icon" then
        if info.HideTimer == nil then info.HideTimer = display.HideTimerText end
        if info.HideSwipe == nil then info.HideSwipe = display.HideSwipe end
    end
    return info
end

function NSI:CreateReminder(template, overrides)
    local info = CopyReminderInfo(template)
    if type(overrides) == "table" then
        for key, value in pairs(overrides) do info[key] = value end
    end
    return self:PrepareReminder(info)
end

function NSI:AddToReminder(info, fromNote)
    if not fromNote then info = CopyReminderInfo(info) end
    info = self:PrepareReminder(info)
    if not info then return end
    local phase = self.ProcessedReminder[info.encID][info.phase]
    phase[#phase+1] = info
end

local DefaultCircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_2px.png]]

local function GetCircleTexture(info)
    if info and info.Texture then return info.Texture end
    local s = NSRT.ReminderSettings and NSRT.ReminderSettings.CircleSettings
    return (s and s.Texture) or DefaultCircleTexture
end

function NSI:PositionCircleText(text, F, s)
    text:ClearAllPoints()
    local position = s.TextPosition
    local x, y = s.xTextOffset, s.yTextOffset
    if position == "Bottom" then
        text:SetPoint("TOP", F, "BOTTOM", x, y)
        text:SetJustifyH("CENTER")
    elseif position == "Center" then
        text:SetPoint("CENTER", F, "CENTER", x, y)
        text:SetJustifyH("CENTER")
    elseif position == "Left" then
        text:SetPoint("RIGHT", F, "LEFT", x, y)
        text:SetJustifyH("RIGHT")
    elseif position == "Right" then
        text:SetPoint("LEFT", F, "RIGHT", x, y)
        text:SetJustifyH("LEFT")
    else
        text:SetPoint("BOTTOM", F, "TOP", x, y)
        text:SetJustifyH("CENTER")
    end
end

local function GetReminderFontFlags(settings)
    return (settings and settings.FontFlags) or "OUTLINE"
end

function NSI:UpdateExistingFrames() -- called when user changes settings to not require a reload
    if self._uefPending then return end
    self._uefPending = true
    C_Timer.After(0, function() self._uefPending = false end)
    local parent = self.ReminderText or {}
    for i=1, #parent do
        local F = parent[i]
        if F then
            F.reminderTextParts = nil
            F.reminderTimerParts = nil
            local s = NSRT.ReminderSettings.TextSettings
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            local anchor = s.CenterAligned and "CENTER" or "LEFT"
            F.Text:ClearAllPoints()
            F.Text:SetPoint(anchor, F, anchor, 0, 0)
        end
    end
    self:ArrangeStates("Texts")
    self:MoveFrameSettings(self.TextMover, NSRT.ReminderSettings.TextSettings, true, true)
    parent = self.ReminderIcon or {}
    for i=1, #parent do
        local F = parent[i]
        if F then
            F.reminderTextParts = nil
            F.reminderTimerParts = nil
            local s = NSRT.ReminderSettings.IconSettings
            F:SetSize(s.Width, s.Height)
            F.Icon:SetAllPoints(F)
            local z = ((s.Zoom) * 0.5) / 100
            F.Icon:SetTexCoord(z, 1 - z, z, 1 - z)
            F.Border:SetAllPoints(F)
            F.Border:SetBackdropBorderColor(unpack(s.borderColors))
            local anchor = s.RightAlignedText and "RIGHT" or "LEFT"
            local relativePoint = s.RightAlignedText and "LEFT" or "RIGHT"
            F.Text:ClearAllPoints()
            F.Text:SetPoint(anchor, F, relativePoint, s.xTextOffset, s.yTextOffset)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            if s.HideTimerText or F.info.HideTimer then
                F.TimerText:Hide()
            else
                F.TimerText:Show()
            end
            F.TimerText:SetPoint("CENTER", F, "CENTER", s.xTimer, s.yTimer)
            F.TimerText:SetFont(self.LSM:Fetch("font", s.Font), s.TimerFontSize, GetReminderFontFlags(s))
        end
    end
    self:ArrangeStates("Icons")
    self:MoveFrameSettings(self.IconMover, NSRT.ReminderSettings.IconSettings, nil, true)
    parent = self.UnitIcon or {}
    for i=1, #parent do
        local F = parent[i]
        if F then
            F.reminderTextParts = nil
            F.reminderTimerParts = nil
            local s = NSRT.ReminderSettings.UnitIconSettings
            F:SetSize(s.Width, s.Height) -- not setting points in this one because this is repeated every time the frame is shown as it needs a new frame to anchor to anyway
        end
    end
    parent = self.ReminderBar or {}
    for i=1, #parent do
        local F = parent[i]
        if F then
            F.reminderTextParts = nil
            F.reminderTimerParts = nil
            local s = NSRT.ReminderSettings.BarSettings
            F:SetSize(s.Width, s.Height)
            F:SetStatusBarTexture(self.LSM:Fetch("statusbar", s.Texture))
            F:SetStatusBarColor(unpack(s.barColors))
            F:SetBackdropColor(unpack(s.backgroundColors))
            F.Border:SetBackdropBorderColor(unpack(s.borderColors))
            if F.Text then F.Text:SetTextColor(unpack(s.textColors)) end
            F.Icon:SetPoint("RIGHT", F, "LEFT", s.xIcon, s.yIcon)
            F.Icon:SetSize(s.Height, s.Height)
            F.Text:SetPoint("LEFT", F.Icon, "RIGHT", s.xTextOffset, s.yTextOffset)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            local timerFormat = F.info and F.info.HideTimer and s.HiddenTimerFormat or s.TimerFormat
            F.TimerText:SetShown(timerFormat ~= "")
            F.TimerText:SetPoint("RIGHT", F, "RIGHT", s.xTimer, s.yTimer)
            F.TimerText:SetFont(self.LSM:Fetch("font", s.Font), s.TimerFontSize, GetReminderFontFlags(s))
        end
    end
    self:ArrangeStates("Bars")
    self:MoveFrameSettings(self.BarMover, NSRT.ReminderSettings.BarSettings, false, true)
    parent = self.ReminderCircle or {}
    for i=1, #parent do
        local F = parent[i]
        if F and F:IsShown() then
            F.reminderTextParts = nil
            F.reminderTimerParts = nil
            local s = NSRT.ReminderSettings.CircleSettings
            local info = F.info or {}
            F:SetSize(s.Size, s.Size)
            local texture = GetCircleTexture(info)
            if F.ring then
                F.ring:SetTexture(texture)
                F.ring:SetShown(info.showBackground == nil and s.showBackground or info.showBackground)
            end
            if F.Swipe then
                F.Swipe:SetSwipeTexture(texture)
                F.Swipe:SetSwipeColor(unpack(info.ringColors or s.ringColors))
            end
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            self:PositionCircleText(F.Text, F, s)
            F.Text:SetTextColor(unpack(info.textColors or s.textColors))
        end
    end
    self:ArrangeStates("Circles")
    if self.CircleMover then
        self:MoveFrameSettings(self.CircleMover, NSRT.ReminderSettings.CircleSettings, nil, true)
    end
    local F = self.DebuffOverviewMover
    if F then
        local s = NSRT.ReminderSettings.DebuffOverviewSettings
        local coloredPlayerName = NSAPI:Shorten("player", s.NameLength or 12, false, "GlobalNickNames", true, true) or UnitName("player") or "Player"
        local previewDurations = {8, 7, 6}
        F:SetSize(s.Width, s.Height)
        F.Border:SetBackdropBorderColor(unpack(s.borderColors))
        local iconOnRight = s.IconPosition == "Right"
        local growUp = s.GrowDirection == "Up"
        for index, row in ipairs(F.PreviewRows) do
            row:SetSize(s.Width, s.Height)
            row:ClearAllPoints()
            if growUp then
                row:SetPoint("BOTTOMLEFT", F, "TOPLEFT", 0, 8 + (index - 1) * (s.Height + s.Spacing))
            else
                row:SetPoint("TOPLEFT", F, "BOTTOMLEFT", 0, -8 - (index - 1) * (s.Height + s.Spacing))
            end
            row.Bar:SetStatusBarTexture(self.LSM:Fetch("statusbar", s.Texture))
            row.Bar:SetStatusBarColor(unpack(s.barColors))
            row.Bar:SetBackdropColor(unpack(s.backgroundColors))
            row.Bar:SetMinMaxValues(0, previewDurations[index])
            row.Border:SetBackdropBorderColor(unpack(s.borderColors))
            row.Icon:ClearAllPoints()
            row.Icon:SetPoint(iconOnRight and "LEFT" or "RIGHT", row.Bar, iconOnRight and "RIGHT" or "LEFT", 0, 0)
            row.Icon:SetSize(s.Height, s.Height)
            row.LeftText:ClearAllPoints()
            row.LeftText:SetPoint("LEFT", row.Bar, "LEFT", s.xTextOffset, s.yTextOffset)
            row.LeftText:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            row.LeftText:SetTextColor(unpack(s.textColors))
            row.LeftText:SetText(coloredPlayerName)
            row.RightText:ClearAllPoints()
            row.RightText:SetPoint("RIGHT", row.Bar, "RIGHT", s.xTimer, s.yTimer)
            row.RightText:SetFont(self.LSM:Fetch("font", s.Font), s.TimerFontSize, GetReminderFontFlags(s))
            row.RightText:SetTextColor(unpack(s.textColors))
        end
        if not F.PreviewUpdateInitialized then
            F.PreviewUpdateInitialized = true
            F.PreviewTicker = 0
            F:SetScript("OnUpdate", function(frame, elapsed)
                if not NSI.IsInPreview then return end
                frame.PreviewTicker = frame.PreviewTicker + elapsed
                if frame.PreviewTicker < 0.025 then return end
                frame.PreviewTicker = 0
                local now = GetTime()
                local elapsedTime = now - (frame.PreviewStartedAt or now)
                for index, row in ipairs(frame.PreviewRows) do
                    local remaining = math.max(0, previewDurations[index] - elapsedTime)
                    row.Bar:SetValue(remaining)
                    row.RightText:SetText(string.format("%.0f", remaining))
                end
            end)
        end
        F.Border:ClearAllPoints()
        local borderTop = growUp and 3 * (s.Height + s.Spacing) - s.Spacing + 6 or -6
        local borderBottom = growUp and 6 or -(3 * (s.Height + s.Spacing) - s.Spacing + 6)
        F.Border:SetPoint("TOPLEFT", F, "TOPLEFT", iconOnRight and -6 or -6 - s.Height, borderTop)
        F.Border:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", iconOnRight and 6 + s.Height or 6, borderBottom)
        self:MoveFrameSettings(F, s, false, false)
    end
    self:UpdateDebuffOverviewContainers()
end

local ReminderPools = {"ReminderText", "ReminderIcon", "ReminderBar", "ReminderCircle", "UnitIcon"}
local ReminderLayouts = {}
for kind, settings in pairs(settingsRef) do
    ReminderLayouts[kind.."s"] = {pool = "Reminder"..kind, settings = settings, anchor = "NSUIReminder"..kind.."Mover"}
end

local function SortReminderFrames(a, b)
    if a.info.expires == b.info.expires then return a.info.id < b.info.id end
    return a.info.expires < b.info.expires
end

function NSI:ArrangeStates(displayType)
    local layout = ReminderLayouts[displayType]
    local frames = layout and self[layout.pool]
    if not frames or #frames == 0 then return end
    local visible = {}
    for _, frame in ipairs(frames) do
        if frame:IsShown() then visible[#visible+1] = frame end
    end
    if #visible == 0 then return end
    if #visible > 1 then table.sort(visible, SortReminderFrames) end

    local settings = NSRT.ReminderSettings[layout.settings]
    local spacing = settings.Spacing or 0
    local direction = settings.GrowDirection
    local anchor = layout.anchor
    for i, frame in ipairs(visible) do
        frame:ClearAllPoints()
        if displayType == "Texts" then
            local height = frame.Text:GetStringHeight()
            if issecretvalue(height) or not height then height = settings.FontSize or 14 end
            local offset = 8 + (i-1) * (height + spacing)
            if direction == "Up" then
                frame:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, offset)
                frame:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", 0, offset + height)
            else
                frame:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", 0, -(offset + height))
                frame:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -offset)
            end
        else
            local width, height = settings.Width, settings.Height
            if displayType == "Circles" then
                width = settings.Size or 80
                height = width
            end
            frame:SetSize(width, height)
            if direction == "Up" then
                frame:SetPoint("BOTTOM", anchor, "TOP", 0, 8 + (i-1) * (height + spacing))
            elseif direction == "Down" or displayType == "Bars" then
                frame:SetPoint("TOP", anchor, "BOTTOM", 0, -(8 + (i-1) * (height + spacing)))
            elseif direction == "Right" then
                frame:SetPoint("LEFT", anchor, "RIGHT", 8 + (i-1) * (width + spacing), 0)
            elseif direction == "Left" then
                frame:SetPoint("RIGHT", anchor, "LEFT", -(8 + (i-1) * (width + spacing)), 0)
            end
        end
    end
end

local function GetReminderRemaining(info, now)
    local remaining = (info.totalDuration or info.dur) - (now - info.startTime)
    if info.previewSpeed then return remaining * info.previewSpeed end
    return remaining
end

local function CancelReminderSounds(info)
    local timers = NSI.ReminderSoundTimers and NSI.ReminderSoundTimers[info]
    if not timers then return end
    for _, timer in pairs(timers) do timer:Cancel() end
    NSI.ReminderSoundTimers[info] = nil
end

local function OnReminderUpdate(frame, elapsed)
    frame.elapsed = frame.elapsed + elapsed
    if frame.elapsed < 0.025 then return end
    frame.elapsed = 0
    NSI:UpdateReminderDisplay(frame.info, frame)
end

local function OnReminderHide(frame)
    local info = frame.info
    if frame.practiceUpdate then
        frame.practiceUpdate = nil
        if frame.Swipe and frame.Swipe:IsPaused() then frame.Swipe:Resume() end
    end
    CancelReminderSounds(info)
    frame:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    if frame.IsUnitFrameIcon then return end
    if info.glowunit then NSI:HideGlows(info.glowunit, "p"..info.phase.."id"..info.id) end
    if frame.Swipe and info.DisplayType == "Icon" and NSRT.ReminderSettings.IconSettings.Glow > 0 then
        NSI:HideGlows(nil, nil, frame)
    end
    if frame.Ticks then
        for _, tick in ipairs(frame.Ticks) do
            tick:Hide()
            tick.HideTimer = nil
        end
    end
    if not NSI.HidingReminders then NSI:ArrangeStates(frame.DisplayType) end
end

local function OnReminderSpellcast(frame, event, unit, castID, spellID)
    local info = frame.info
    if info.isTaunt then
        if Taunts[spellID] then frame:Hide() end
    elseif not issecretvalue(info.spellID) and spellID == info.spellID then
        if GetReminderRemaining(info, GetTime()) <= (NSRT.ReminderSettings.HideThreshold or 5) then frame:Hide() end
    end
end

function NSI:SetProperties(F, info, s)
    local totalDuration = info.totalDuration or info.dur
    F.lastReminderText = nil
    F.lastReminderTimerText = nil
    F.lastReminderDisplayBucket = nil
    F.reminderTimerTextIsRed = nil
    F.reminderTextParts = nil
    F.reminderTimerParts = nil
    F.reminderTimerHidden = nil
    F.reminderGlowKey = nil
    F.elapsed = 0
    F.info = info
    F:SetScript("OnHide", OnReminderHide)
    F:SetScript("OnEvent", OnReminderSpellcast)
    F:SetScript("OnUpdate", OnReminderUpdate)
    if not info.previewSpeed and (info.isTaunt or (info.spellID and not info.ReloeReminder)) then
        F:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    else
        F:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    end

    if F.IsUnitFrameIcon then return end
    local spellInfo = info.spellID and C_Spell.GetSpellInfo(info.spellID)
    F.SpellIconText = spellInfo and "|T"..spellInfo.iconID..":0:0:0:0:64:64:4:60:4:60|t " or ""
    if info.DisplayType == "Text" then
        F.Text:SetTextColor(unpack(info.textColors or s.textColors))
    elseif info.DisplayType == "Circle" then
        local s = NSRT.ReminderSettings.CircleSettings
        local r, g, b, a = unpack(info.textColors or s.textColors)
        F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
        self:PositionCircleText(F.Text, F, s)
        F.Text:SetTextColor(r, g, b, a)
        local texture = GetCircleTexture(info)
        if F.ring then
            F.ring:SetTexture(texture)
            local shouldShow = info.showBackground == nil and s.showBackground or info.showBackground
            F.ring:SetShown(shouldShow)
        end
        F.Swipe:SetCooldown(info.startTime, totalDuration)
        F.Swipe:SetSwipeTexture(texture)
        F.Swipe:SetSwipeColor(unpack(info.ringColors or s.ringColors))
    elseif info.DisplayType == "Icon" then
        F.Icon:SetTexture(spellInfo and spellInfo.iconID or 134400)
        if info.HideSwipe then
            if F.Swipe then F.Swipe:SetCooldown(0, 0) end
        else
            if F.Swipe then F.Swipe:SetCooldown(info.startTime, totalDuration) end
        end
        if F.TimerText then
            F.TimerText:SetTextColor(1, 1, 0, 1)
        end
        if F.Border and s.borderColors then F.Border:SetBackdropBorderColor(unpack(s.borderColors)) end
        if F.Text then F.Text:SetTextColor(unpack(info.textColors or s.textColors)) end
    elseif info.DisplayType == "Bar" then
        if spellInfo then
            F.Icon:SetTexture(spellInfo.iconID)
            F.Icon:Show()
        else
            F.Icon:Hide()
        end
        if F.SetStatusBarColor then
            F:SetStatusBarColor(unpack(info.barColors or s.barColors or {1,0,0,1}))
        end
        if F.SetBackdropColor then
            F:SetBackdropColor(unpack(s.backgroundColors))
        end
        if F.Border then F.Border:SetBackdropBorderColor(unpack(s.borderColors)) end
        if F.Text then F.Text:SetTextColor(unpack(info.textColors or s.textColors or {1,1,1,1})) end
        if F.TimerText then
            F.TimerText:SetTextColor(unpack(info.textColors or s.textColors or {1,1,1,1}))
        end
    end
end

function NSI:CreateText(info)
    self.ReminderText = self.ReminderText or {}
    local s = NSRT.ReminderSettings.TextSettings
    for i=1, #self.ReminderText+1 do
        if self.ReminderText[i] and not self.ReminderText[i]:IsShown() then
            self:SetProperties(self.ReminderText[i], info, s)
            return self.ReminderText[i]
        end
        if not self.ReminderText[i] then
            local F = CreateFrame("Frame", 'NSUIReminderText' .. i, UIParent, "BackdropTemplate")
            local offset = s.GrowDirection == "Up" and (i-1) * s.FontSize or -(i-1) * s.FontSize
            F:SetPoint("BOTTOMLEFT", "NSUIReminderTextMover", "BOTTOMLEFT", 0, 0 + offset)
            F:SetPoint("TOPRIGHT", "NSUIReminderTextMover", "TOPRIGHT", 0, 0 + offset)
            F:SetFrameStrata("HIGH")
            F:SetFrameLevel(10)
            F.Text = F:CreateFontString(nil, "OVERLAY")
            local anchor = s.CenterAligned and "CENTER" or "LEFT"
            F.Text:SetPoint(anchor, F, anchor, 0, 0)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            F.Text:SetTextColor(unpack(info.textColors or s.textColors))
            self:SetProperties(F, info, s)
            self.ReminderText[i] = F
            return F
        end
    end
end

function NSI:CreateIcon(info)
    self.ReminderIcon = self.ReminderIcon or {}
    local s = NSRT.ReminderSettings.IconSettings
    for i=1, #self.ReminderIcon+1 do
        if self.ReminderIcon[i] and not self.ReminderIcon[i]:IsShown() then
            self:SetProperties(self.ReminderIcon[i], info, s)
            return self.ReminderIcon[i]
        end
        if not self.ReminderIcon[i] then
            local F = CreateFrame("Frame", 'NSUIReminderIcon' .. i, UIParent, "BackdropTemplate")
            local yoffset = (s.GrowDirection == "Up" and (i-1) * s.Height) or (s.GrowDirection == "Down" and -(i-1) * s.Height) or 0
            local xoffset = (s.GrowDirection == "Right" and (i-1) * s.Width) or (s.GrowDirection == "Left" and -(i-1) * s.Width) or 0
            F:SetPoint("BOTTOMLEFT", "NSUIReminderIconMover", "BOTTOMLEFT", 0 + xoffset, 0 + yoffset)
            F:SetPoint("TOPRIGHT", "NSUIReminderIconMover", "TOPRIGHT", 0 + xoffset, 0 + yoffset)
            F:SetFrameStrata("HIGH")
            F:SetFrameLevel(10)
            F.Icon = F:CreateTexture(nil, "ARTWORK")
            F.Icon:SetAllPoints(F)
            local z = ((s.Zoom) * 0.5) / 100
            F.Icon:SetTexCoord(z, 1 - z, z, 1 - z)
            F.Border = CreateFrame("Frame", nil, F, "BackdropTemplate")
            F.Border:SetAllPoints(F)
            F.Border:SetBackdrop({
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1
            })
            F.Border:SetBackdropBorderColor(unpack(s.borderColors))
            F.Text = F:CreateFontString(nil, "OVERLAY")
            local anchor = NSRT.ReminderSettings.IconSettings.RightAlignedText and "RIGHT" or "LEFT"
            local relativePoint = NSRT.ReminderSettings.IconSettings.RightAlignedText and "LEFT" or "RIGHT"
            F.Text:SetPoint(anchor, F, relativePoint, s.xTextOffset, s.yTextOffset)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            F.Text:SetTextColor(unpack(info.textColors or s.textColors))
            F.Swipe = CreateFrame("Cooldown", nil, F, "CooldownFrameTemplate")
            F.Swipe:SetAllPoints()
            F.Swipe:SetDrawBling(false)
            F.Swipe:SetDrawEdge(false)
            F.Swipe:SetReverse(true)
            F.Swipe:SetHideCountdownNumbers(true)
            F.TimerOverlay = CreateFrame("Frame", nil, F)
            F.TimerOverlay:SetAllPoints(F)
            F.TimerOverlay:SetFrameLevel(F.Swipe:GetFrameLevel() + 1)
            F.TimerText = F.TimerOverlay:CreateFontString(nil, "OVERLAY")
            F.TimerText:SetPoint("CENTER", F, "CENTER", s.xTimer, s.yTimer)
            F.TimerText:SetFont(self.LSM:Fetch("font", s.Font), s.TimerFontSize, GetReminderFontFlags(s))
            self:SetProperties(F, info, s)
            self.ReminderIcon[i] = F
            return F
        end
    end
end



function NSI:CreateUnitFrameIcon(info, name)
    local UnitFrame = self.UnitFrames and self.UnitFrames[name]
    if not UnitFrame then return end
    local spellInfo = info.spellID and C_Spell.GetSpellInfo(info.spellID)
    if not spellInfo then return end
    self.UnitIcon = self.UnitIcon or {}
    local s = NSRT.ReminderSettings.UnitIconSettings
    for i=1, #self.UnitIcon+1 do
        if self.UnitIcon[i] and not self.UnitIcon[i]:IsShown() then
            self.UnitIcon[i]:ClearAllPoints()
            self.UnitIcon[i]:SetPoint(s.Position, UnitFrame, s.Position, s.xOffset, s.yOffset)
            self.UnitIcon[i].Icon:SetTexture(spellInfo.iconID)
            self:SetProperties(self.UnitIcon[i], info, s)
            return self.UnitIcon[i]
        end
        if not self.UnitIcon[i] then
            local F = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
            F:SetSize(s.Width, s.Height)
            F:SetPoint(s.Position, UnitFrame, s.Position, s.xOffset, s.yOffset)
            F.Icon = F:CreateTexture(nil, "ARTWORK")
            F.Icon:SetAllPoints(F)
            F:SetFrameStrata("TOOLTIP")
            F.Icon:SetTexture(spellInfo.iconID)
            F.Border = CreateFrame("Frame", nil, F, "BackdropTemplate")
            F.Border:SetAllPoints(F)
            F.Border:SetBackdrop({
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1
            })
            F.Border:SetBackdropBorderColor(0, 0, 0, 1)
            F.IsUnitFrameIcon = true
            self:SetProperties(F, info, s)
            self.UnitIcon[i] = F
            return F
        end
    end
end

function NSI:CreateBar(info)
    self.ReminderBar = self.ReminderBar or {}
    local s = NSRT.ReminderSettings.BarSettings
    for i=1, #self.ReminderBar+1 do
        if self.ReminderBar[i] and not self.ReminderBar[i]:IsShown() then
            self:SetProperties(self.ReminderBar[i], info, s)
            return self.ReminderBar[i]
        end
        if not self.ReminderBar[i] then
            local F = CreateFrame("StatusBar", 'NSUIReminderBar' .. i, UIParent, "BackdropTemplate")
            F:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            tileSize = 0,
            })
            F:SetStatusBarTexture(self.LSM:Fetch("statusbar", s.Texture))
            F:SetStatusBarColor(unpack(info.barColors or s.barColors))
            F:SetBackdropColor(unpack(s.backgroundColors))
            local offset = s.GrowDirection == "Up" and (i-1) * s.Height or -(i-1) * s.Height
            F:SetPoint("BOTTOMLEFT", "NSUIReminderBarMover", "BOTTOMLEFT", 0, 0 + offset)
            F:SetPoint("TOPRIGHT", "NSUIReminderBarMover", "TOPRIGHT", 0, 0 + offset)
            F:SetFrameStrata("HIGH")
            F:SetFrameLevel(10)
            F.Border = CreateFrame("Frame", nil, F, "BackdropTemplate")
            F.Border:SetAllPoints(F)
            F.Border:SetBackdrop({
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1
            })
            F.Border:SetBackdropBorderColor(unpack(s.borderColors))
            F.Icon = F:CreateTexture(nil, "ARTWORK")
            F.Icon:SetPoint("RIGHT", F, "LEFT", s.xIcon, s.yIcon)
            F.Icon:SetSize(s.Height, s.Height)
            F.Text = F:CreateFontString(nil, "OVERLAY")
            F.Text:SetPoint("LEFT", F.Icon, "RIGHT", s.xTextOffset, s.yTextOffset)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            F.Text:SetTextColor(unpack(info.textColors or s.textColors))
            F.TimerText = F:CreateFontString(nil, "OVERLAY")
            F.TimerText:SetPoint("RIGHT", F, "RIGHT", s.xTimer, s.yTimer)
            F.TimerText:SetFont(self.LSM:Fetch("font", s.Font), s.TimerFontSize, GetReminderFontFlags(s))
            self:SetProperties(F, info, s)
            self.ReminderBar[i] = F
            return F
        end
    end
end

function NSI:CreateCircle(info)
    self.ReminderCircle = self.ReminderCircle or {}
    local s = NSRT.ReminderSettings.CircleSettings
    for i = 1, #self.ReminderCircle + 1 do
        if self.ReminderCircle[i] and not self.ReminderCircle[i]:IsShown() then
            self:SetProperties(self.ReminderCircle[i], info, s)
            return self.ReminderCircle[i]
        end
        if not self.ReminderCircle[i] then
            local F = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
            F.IsCircle = true
            F:SetSize(s.Size, s.Size)
            F:SetFrameStrata("HIGH")
            F:SetFrameLevel(10)

            local circleTexture = GetCircleTexture(info)
            F.ring = F:CreateTexture(nil, "ARTWORK")
            F.ring:SetTexture(circleTexture)
            F.ring:SetAllPoints(F)
            F.ring:SetVertexColor(0, 0, 0, 0.85)
            local shouldShow = info.showBackground == nil and s.showBackground or info.showBackground
            F.ring:SetShown(shouldShow)

            F.Swipe = CreateFrame("Cooldown", nil, F, "CooldownFrameTemplate")
            F.Swipe:SetAllPoints(F)
            F.Swipe:SetDrawBling(false)
            F.Swipe:SetDrawEdge(false)
            F.Swipe:SetReverse(false)
            F.Swipe:SetHideCountdownNumbers(true)
            F.Swipe:SetSwipeTexture(circleTexture)
            F.Swipe:SetSwipeColor(unpack(info.ringColors or s.ringColors))

            F.TextFrame = CreateFrame("Frame", nil, F)
            F.TextFrame:SetAllPoints(F)
            F.TextFrame:SetFrameLevel(F.Swipe:GetFrameLevel() + 1)
            F.Text = F.TextFrame:CreateFontString(nil, "OVERLAY")
            self:PositionCircleText(F.Text, F, s)
            F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
            F.Text:SetTextColor(unpack(info.textColors or s.textColors))
            local xoff = (s.GrowDirection == "Right" and (i-1)*(s.Size+s.Spacing)) or (s.GrowDirection == "Left" and -(i-1)*(s.Size+s.Spacing)) or 0
            local yoff = (s.GrowDirection == "Up"    and (i-1)*(s.Size+s.Spacing)) or (s.GrowDirection == "Down"  and -(i-1)*(s.Size+s.Spacing)) or 0
            F:SetPoint("BOTTOMLEFT", "NSUIReminderCircleMover", "BOTTOMLEFT", xoff, yoff)
            F:SetPoint("TOPRIGHT",   "NSUIReminderCircleMover", "TOPRIGHT",   xoff, yoff)
            self.ReminderCircle[i] = F
            self:SetProperties(F, info, s)
            return F
        end
    end
end

function NSI:AddTickToBar(F, percent, HideTimer)
    if (not F) or F:GetObjectType() ~= "StatusBar" or (not percent) or percent > 1 or percent < 0 then return end
    local s = NSRT.ReminderSettings.BarSettings
    local width = s.Width * percent
    local height = s.Height
    F.Ticks = F.Ticks or {}
    for i=1, #F.Ticks+1 do
        if F.Ticks[i] and not F.Ticks[i]:IsShown() then
            F.Ticks[i]:ClearAllPoints()
            F.Ticks[i]:SetPoint("LEFT", F, "LEFT", width, 0)
            F.Ticks[i]:Show()
            F.Ticks[i].HideTimer = HideTimer
            return
        end
        if not F.Ticks[i] then
            F.Ticks[i] = F:CreateTexture(nil, "OVERLAY")
            F.Ticks[i]:SetColorTexture(1, 1, 1, 1)
            F.Ticks[i]:SetSize(2, height)
            F.Ticks[i]:SetPoint("LEFT", F, "LEFT", width, 0)
            F.Ticks[i]:Show()
            F.Ticks[i].HideTimer = HideTimer
            return
        end
    end
end

local ReminderConditions = {}

function NSI:CheckReminderLogic(info)
    local condition = info and info.isConditional
    if not condition then return true end
    local source = type(condition) == "table" and condition.func or condition
    if type(source) ~= "string" or source == "" then return false end

    local cacheable = self.EncounterID and info.ReloeReminder
    local chunk = cacheable and ReminderConditions[source]
    if not chunk then
        local err
        chunk, err = loadstring(source)
        if not chunk then error(err) end
        if cacheable then ReminderConditions[source] = chunk end
    end
    local result = chunk()
    if type(result) == "function" then result = result() end
    return not not result
end

function NSI:GetRemainingText(rem, info)
    local remString
    if rem <= info.Decimals then
        if rem < 0 then
            remString = ""
        else
            rem = Round(rem * 10 + 0.5) / 10
            remString = string.format("%.1f", rem)
        end
    else
        remString = tostring(math.ceil(rem))
    end
    return remString
end

local DurationOnly = {"", ""}

local function CompileReminderText(format, reminderText, iconText)
    if format == "%p" then return DurationOnly end
    if not format:find("%", 1, true) then return format end
    local parts = {}
    local position = 1
    local segments
    while position <= #format do
        local percent = format:find("%", position, true)
        if not percent then
            parts[#parts+1] = format:sub(position)
            break
        end
        if percent > position then parts[#parts+1] = format:sub(position, percent-1) end
        local token = format:match("^([%a]+)", percent+1)
        if not token then
            parts[#parts+1] = "%"
            position = percent + (format:sub(percent+1, percent+1) == "%" and 2 or 1)
        else
            position = percent + #token + 1
            if token == "icon" then
                parts[#parts+1] = iconText
            elseif token == "text" or token == "p" then
                local text = token == "p" and "%p" or reminderText
                local first = 1
                local duration = text:find("%p", first, true)
                while duration do
                    parts[#parts+1] = text:sub(first, duration-1)
                    segments = segments or {}
                    segments[#segments+1] = table.concat(parts)
                    wipe(parts)
                    first = duration + 2
                    duration = text:find("%p", first, true)
                end
                if first <= #text then parts[#parts+1] = text:sub(first) end
            else
                parts[#parts+1] = "%"..token
            end
        end
    end
    if not segments then return table.concat(parts) end
    segments[#segments+1] = table.concat(parts)
    return segments
end

local function RenderReminderText(compiled, timer)
    if type(compiled) == "string" then return compiled end
    if #compiled == 2 then return compiled[1]..timer..compiled[2] end
    return table.concat(compiled, timer)
end

function NSI:GetDisplayedText(remString, info, F, timerHidden)
    local reminderText = info.text or ""
    if issecretvalue(info.SecretDisplayText) then
        return string.format("%s (%s)", info.SecretDisplayText, remString), ""
    end
    if issecretvalue(reminderText) then return reminderText, "" end
    if timerHidden == nil then timerHidden = info.HideTimer or false end
    if not F.reminderTextParts or F.reminderTimerHidden ~= timerHidden then
        F.reminderTimerHidden = timerHidden
        local displayType = info.DisplayType
        local iconText = F.SpellIconText or ""
        if displayType == "Icon" or not settingsRef[displayType] then
            F.reminderTextParts = CompileReminderText(reminderText, reminderText, iconText)
            F.reminderTimerParts = displayType == "Icon" and timerHidden and reminderText ~= "" and "" or DurationOnly
        else
            local settings = NSRT.ReminderSettings[settingsRef[displayType]]
            local textFormat = timerHidden and settings.HiddenTextFormat or settings.TextFormat
            if not timerHidden and reminderText == "" and iconText == "" then textFormat = "%p" end
            if timerHidden and displayType == "Bar" then iconText = "" end
            if reminderText:find("%icon", 1, true) then reminderText = reminderText:gsub("%%icon", iconText) end
            F.reminderTextParts = CompileReminderText(textFormat, reminderText, iconText)
            if displayType == "Bar" then
                local timerFormat = timerHidden and settings.HiddenTimerFormat or settings.TimerFormat
                F.reminderTimerParts = timerFormat and CompileReminderText(timerFormat, reminderText, iconText)
            end
        end
    end
    local text = RenderReminderText(F.reminderTextParts, remString)
    local timerText = F.reminderTimerParts and RenderReminderText(F.reminderTimerParts, remString)
    return text, timerText
end

function NSI:ScheduleReminderSoundTimers(info)
    self.ReminderSoundTimers = self.ReminderSoundTimers or {}
    if self.ReminderSoundTimers[info] then CancelReminderSounds(info) end
    local playSound = (info.sound or info.TTS) and not info.SoundPlayed
    local countdown = info.countdown and not info.CountdownPlayed
    if not playSound and not countdown then return end

    local timers = {}
    local remainingDuration = GetReminderRemaining(info, GetTime())
    if playSound then
        local soundTimer = info.TTSTimer or (info.spellID and NSRT.ReminderSettings.SpellTTSTimer or NSRT.ReminderSettings.TextTTSTimer)
        timers.sound = C_Timer.NewTimer(math.max(remainingDuration - soundTimer - 0.25, 0) / (info.previewSpeed or 1), function()
            info.SoundPlayed = true
            self:PlayReminderSound(info)
            timers.sound = nil
            if not timers.countdown then
                self.ReminderSoundTimers[info] = nil
            end
        end)
    end
    if countdown then
        timers.countdown = C_Timer.NewTimer(math.max(remainingDuration - info.countdown - 0.25, 0), function()
            info.CountdownPlayed = true
            NSAPI:TTSCountdown(info.countdown)
            timers.countdown = nil
            if not timers.sound then
                self.ReminderSoundTimers[info] = nil
            end
        end)
    end
    self.ReminderSoundTimers[info] = timers
end

local function UsesTimelineDisplay(info)
    if info.isAnchorPreview or issecretvalue(info.text) then return false end
    return (info.IsAssignment and NSI:IsUsingTLAssignments())
        or (info.IsAlert and NSI:IsUsingTLAlerts())
        or (info.IsPrePull and NSI:IsUsingTLReminders())
end

function NSI:DisplayReminder(info, bypass, reschedule)
    local isAllowed = self:CheckReminderLogic(info)
    if not isAllowed and not bypass then return end
    if UsesTimelineDisplay(info) then
        self:FireCallback("NSRT_ALERT_WOULD_SHOW", info)
        return
    end
    local now = GetTime()
    local dur = info.dur or 8
    local totalDuration = info.totalDuration or dur
    if info.dur == nil then info.dur = dur end
    if info.totalDuration then
        info.expires = info.expires or now + dur
        info.startTime = info.expires - totalDuration
    else
        info.startTime = now
        info.expires = now + dur
    end
    local rem = GetReminderRemaining(info, now)
    if rem <= 0 and (info.sticky and rem <= (0-info.sticky)) then
        return
    end
    if not reschedule then
        info.SoundPlayed = nil
        info.CountdownPlayed = nil
    end
    self:ScheduleReminderSoundTimers(info)
    local F
    if info.DisplayType == "Circle" then
        F = self:CreateCircle(info)
    elseif info.DisplayType == "Text" then
        F = self:CreateText(info)
    elseif info.DisplayType == "Bar" then
        F = self:CreateBar(info)
        F:SetMinMaxValues(0, totalDuration)
        F:SetValue(0)
    elseif info.DisplayType == "Icon" then
        F = self:CreateIcon(info)
    end
    if F then
        F.DisplayType = info.DisplayType.."s"
        local text, timerText = self:GetDisplayedText(self:GetRemainingText(rem, info), info, F)
        F.Text:SetText(text)
        F.lastReminderText = text
        if F.TimerText then
            F.TimerText:SetText(timerText)
            F.TimerText:SetShown(timerText ~= "")
            F.lastReminderTimerText = timerText
        end
        F:Show()
        self:ArrangeStates(F.DisplayType)
    end
    if info.Ticks then
        if info.previewSpeed then totalDuration = totalDuration * info.previewSpeed end
        for _, tick in ipairs(info.Ticks) do
            local perc = tick / totalDuration
            self:AddTickToBar(F, perc, totalDuration-tick)
        end
    end
    if info.glowunit then
        for i, name in ipairs(info.glowunit) do
            self:GlowFrame(name, "p"..info.phase.."id"..info.id, nil, info.glowColors)
            if info.spellID then
                local UnitIcon = self:CreateUnitFrameIcon(info, name)
                if UnitIcon then UnitIcon:Show() end
            end
        end
    end
    self:FireCallback("NSRT_REMINDER_SHOW", info, F)
    return F
end

function NSI:HideReminder(info, frame)
    if UsesTimelineDisplay(info) then
        self:FireCallback("NSRT_ALERT_WOULD_HIDE", info)
        return
    end
    if frame and frame.info == info then
        frame:Hide()
    end
end

function NSI:PreviewReminderCircle(previewKey, duration, ringColors, texture)
    local frame = self[previewKey]
    if frame and frame:IsShown() then
        frame:Hide()
        self[previewKey] = nil
        return false
    end

    local info = {
        DisplayType = "Circle",
        text = "",
        dur = duration,
        Decimals = duration,
        sticky = 0,
        ringColors = ringColors,
        Texture = texture,
    }
    self[previewKey] = self:DisplayReminder(info, true)
    return true
end

function NSI:UpdateReminderCirclePreview(previewKey, ringColors, texture)
    local frame = self[previewKey]
    if not frame or not frame:IsShown() then return end

    frame.info.ringColors = ringColors
    frame.info.Texture = texture
    self:UpdateExistingFrames()
end

function NSI:HideReminderCirclePreview(previewKey)
    local frame = self[previewKey]
    if frame then
        frame:Hide()
        self[previewKey] = nil
    end
end

function NSI:UpdateReminderDisplay(info, F)
    local now = GetTime()
    local rem = GetReminderRemaining(info, now)
    if rem <= 0 and info.sticky and rem <= -info.sticky then
        F:Hide()
        return
    end
    if F.IsUnitFrameIcon then return end

    if info.DisplayType == "Bar" then
        F:SetValue(now - info.startTime)
        if F.Ticks then
            for _, tick in ipairs(F.Ticks) do
                if tick.HideTimer and rem <= tick.HideTimer then
                    tick:Hide()
                    tick.HideTimer = nil
                end
            end
        end
    elseif info.DisplayType == "Icon" then
        if rem <= 3 and not F.reminderTimerTextIsRed then
            F.TimerText:SetTextColor(1, 0, 0, 1)
            F.reminderTimerTextIsRed = true
        end
        local glow = NSRT.ReminderSettings.IconSettings.Glow
        if F.Swipe and glow > 0 and rem <= glow then
            local key = F.reminderGlowKey or "enc"..(info.encID or 0).."ph"..(info.phase or 0).."id"..info.id
            F.reminderGlowKey = key
            if not self.GlowStarted[key] then
                self.GlowStarted[key] = true
                self:GlowFrame(nil, nil, F)
            end
        end
    end

    local bucket = rem <= info.Decimals and (rem < 0 and -1 or math.floor(rem * 10 + 0.5)) or math.ceil(rem)
    if F.lastReminderDisplayBucket == bucket then return end
    F.lastReminderDisplayBucket = bucket
    local timerHidden = info.HideTimer or (rem < 0 and info.sticky and rem > -info.sticky)
    local hiddenChanged = F.reminderTimerHidden ~= timerHidden
    local text, timerText = self:GetDisplayedText(self:GetRemainingText(rem, info), info, F, timerHidden)
    if issecretvalue(text) or issecretvalue(F.lastReminderText) or F.lastReminderText ~= text then
        F.Text:SetText(text)
        F.lastReminderText = text
    end
    if F.TimerText then
        if hiddenChanged then
            if info.DisplayType == "Icon" then
                F.TimerText:SetShown(not timerHidden)
            else
                F.TimerText:SetShown(timerText ~= nil and timerText ~= "")
            end
        end
        if F.lastReminderTimerText ~= timerText then
            F.TimerText:SetText(timerText)
            F.lastReminderTimerText = timerText
        end
    end
end

function NSI:CacheSounds()
    self.LSMSoundCache = {}
    for _, lsmKey in ipairs(self.LSM:List("sound")) do
        local clean = lsmKey:gsub("|c%x%x%x%x%x%x%x%x", "")
                        :gsub("|r", "")
                        :match("^[%s|]*(.-)[%s|]*$")
        self.LSMSoundCache[clean] = lsmKey
        self.LSMSoundCache[strlower(clean)] = lsmKey
        local numeric = tonumber(clean)
        if numeric then
            self.LSMSoundCache[tostring(numeric)] = lsmKey
        end
    end
end

function NSI:PlayReminderSound(info, default)
    if info.TTS and issecretvalue(info.TTS) then NSAPI:TTS(info.TTS) return end
    if default then -- so I can use this function outside of reminders basically
        info = {sound = default, TTS = default, rawtext = default}
    end
    -- Try to play info.sound
    if info.sound then
        local sound = info.sound
        local soundPath = self.LSM:Fetch("sound", sound)
        if soundPath and soundPath ~= 1 then
            PlaySoundFile(soundPath, "Master")
            return
        end
        -- If direct fetch failed, search for the sound by name (ignoring color codes)
        if not self.LSMSoundCache then self:CacheSounds() end
        local lsmKey = self.LSMSoundCache[sound]
        if lsmKey then
            soundPath = self.LSM:Fetch("sound", lsmKey)
            if soundPath and soundPath ~= 1 then
                PlaySoundFile(soundPath, "Master")
                return
            end
        end
        -- No LSM match found, try to play it directly as a path
        local success = PlaySoundFile(sound, "Master")
        if success then return end
    end

    -- Fallback to TTS
    if info.TTS then
        local TTS = (type(info.TTS) == "string" and info.TTS) or (info.rawtext and info.rawtext ~= "" and info.rawtext) or ""
        NSAPI:TTS(TTS)
    end
end

local BossCastFrames = {}

local function StopBossCastListener(frame)
    frame:UnregisterEvent(frame.castEvent)
    frame.reminders = nil
    wipe(frame.alerts)
end

local function RetimeBossCastReminder(self, info, reminderIndex, now)
    local targetTime = now + info.castDuration
    info.time = targetTime - self.PhaseSwapTime
    if self.ReminderTimer[reminderIndex] then
        self.ReminderTimer[reminderIndex]:Cancel()
        self.ReminderTimer[reminderIndex] = nil
    end
    local activeFrame
    for _, frame in ipairs(self["Reminder"..info.DisplayType] or {}) do
        if frame:IsShown() and frame.info == info then
            activeFrame = frame
            break
        end
    end
    local displayTime = targetTime - info.dur
    if not activeFrame and displayTime > now then
        self.ReminderTimer[reminderIndex] = C_Timer.NewTimer(displayTime - now, function()
            self:DisplayReminder(info, nil, true)
        end)
        return
    end

    info.totalDuration = info.totalDuration or info.dur
    info.dur = math.max(targetTime - now, 0)
    info.expires = targetTime
    info.startTime = targetTime - info.totalDuration
    if not activeFrame then
        self:DisplayReminder(info, nil, true)
        return
    end
    self:ScheduleReminderSoundTimers(info)
    if info.DisplayType == "Bar" and activeFrame.Ticks and info.totalDuration > 0 then
        local remaining = GetReminderRemaining(info, now)
        for index, tick in ipairs(info.Ticks or {}) do
            local marker = activeFrame.Ticks[index]
            if marker then
                marker.HideTimer = info.totalDuration - tick
                marker:SetShown(remaining > marker.HideTimer)
            end
        end
    elseif activeFrame.Swipe and (info.DisplayType == "Icon" or info.DisplayType == "Circle") then
        activeFrame.Swipe:SetCooldown(info.startTime, info.totalDuration)
    end
    activeFrame.lastReminderDisplayBucket = nil
    activeFrame.lastReminderTimerText = nil
    activeFrame.reminderTimerTextIsRed = nil
    self:UpdateReminderDisplay(info, activeFrame)
    self:ArrangeStates(activeFrame.DisplayType)
end

local function OnBossCast(frame)
    local encounter = NSI.ProcessedReminder and NSI.ProcessedReminder[NSI.EncounterID]
    if not encounter or not frame.reminders or frame.reminders ~= encounter[NSI.Phase] then return end
    local now = GetTime()
    local phaseElapsed = now - NSI.PhaseSwapTime
    local matches
    for info, index in pairs(frame.alerts) do
        local difference = math.abs(phaseElapsed - (info.time - info.castDuration))
        if difference <= (info.timerVariance or 0) then
            matches = matches or {}
            local alertID = info.id or info
            local current = matches[alertID]
            if not current or difference < current.difference or (difference == current.difference and index < current.index) then
                matches[alertID] = {info = info, difference = difference, index = index}
            end
        end
    end
    if not matches then return end
    for _, match in pairs(matches) do
        local info = match.info
        info.BossCastMatched = true
        for _, listener in pairs(BossCastFrames) do
            if listener.alerts[info] then
                listener.alerts[info] = nil
                if not next(listener.alerts) then StopBossCastListener(listener) end
            end
        end
        RetimeBossCastReminder(NSI, info, match.index, now)
    end
end

local function RegisterBossCast(unit, reminders, info, index)
    local key = info.bossEvent..":"..unit
    local frame = BossCastFrames[key]
    if not frame then
        frame = CreateFrame("Frame", nil, NSI.NSRTFrame)
        frame.castEvent = info.bossEvent
        frame.alerts = {}
        frame:SetScript("OnEvent", OnBossCast)
        BossCastFrames[key] = frame
    end
    if not frame.reminders then
        frame:RegisterUnitEvent(frame.castEvent, unit)
        frame.reminders = reminders
    end
    frame.alerts[info] = index
end

function NSI:StartReminders(phase, testrun, elapsed)
    if not testrun then self:LogTimeline("NSRT_PHASE", phase) end
    self:FireCallback("NSRT_PHASE", phase, self.EncounterID, testrun)
    self:HideAllReminders()
    self.AllGlows = {}
    self.ReminderTimer = {}
    if not testrun and self.EncounterAlertHookEncounterID == self.EncounterID and phase ~= self.EncounterAlertHookPhase then
        local oldPhase = self.EncounterAlertHookPhase
        self.EncounterAlertHookPhase = phase
        self:RunEncounterAlertHooks("onPhaseChange", self.EncounterAlertHookEncounterID, self.EncounterAlertHookDifficulty, oldPhase, phase)
    end
    if testrun then
        if self:IsUsingTLReminders() then
            self:Print("You have selected to display Reminders through TimelineReminders, thus the test run of NSRT will not display anything.", "warn")
            return
        end
        if not self.ProcessedReminder then self:ProcessReminder() end
        if not self.ProcessedReminder then return end
        for encID, encData in pairs(self.ProcessedReminder) do
            for i, info in ipairs(encData[phase] or {}) do
                local time = math.max(info.time-info.dur, 0)
                info.encID = encID
                self.ReminderTimer[i] = C_Timer.NewTimer(time, function()
                    self:DisplayReminder(info)
                end)
            end
        end
        return
    end
    local encounter = self.EncounterID and self.ProcessedReminder[self.EncounterID]
    local reminders = encounter and encounter[phase]
    if not reminders then return end
    for i, info in ipairs(reminders) do
        if info.bossID and info.castDuration and not info.BossCastMatched then
            if type(info.bossID) == "table" then
                for _, unit in ipairs(info.bossID) do
                    RegisterBossCast(unit, reminders, info, i)
                end
            else
                RegisterBossCast(info.bossID, reminders, info, i)
            end
        end
        local remaining = info.time - (elapsed or 0)
        if not elapsed or remaining > 0 then
            local reminder = info
            if elapsed and remaining < info.dur then
                reminder = CopyReminderInfo(info)
                reminder.dur = remaining
            end
            self.ReminderTimer[i] = C_Timer.NewTimer(math.max(remaining - info.dur, 0), function()
                self:DisplayReminder(reminder)
            end)
        end
    end
end

function NSI:HandlePrePullReminders(event, timerType, timeRemaining)
    self.PullCountdownEnd = event == "START_PLAYER_COUNTDOWN" and GetTime() + timeRemaining or nil
    if self.Practice then self:StopPractice(true) end
    if self.PrePullReminderTimers then
        for timerIndex, timer in ipairs(self.PrePullReminderTimers) do timer:Cancel() end
    end
    self.PrePullReminderTimers = {}
    self.PrePullTimerEndTime = nil
    self:HideAllReminders()
    self:StopNoteCountdown(event == "CANCEL_PLAYER_COUNTDOWN")
    if event == "CANCEL_PLAYER_COUNTDOWN" then return end

    local pullEncounterID = self:GetEncounterIDFromCurrentZone()
    if pullEncounterID then self:LoadPersReminder(pullEncounterID) end
    self:ProcessReminder()
    self:UpdateReminderFrame(true)
    self.PrePullTimerEndTime = pullEncounterID and GetTime() + timeRemaining or nil
    local function SchedulePrePullReminder(reminder, alertTime, isAlert)
        local reminderDuration = tonumber(reminder.dur) or (reminder.spellID and NSRT.ReminderSettings.SpellDuration or NSRT.ReminderSettings.TextDuration)
        local delay = timeRemaining + alertTime - reminderDuration
        local function ShowPrePullReminder(elapsed)
            local remaining = timeRemaining + alertTime - elapsed
            if remaining <= 0 then return end
            local info = self:CreateReminder(reminder, {
                time = remaining, dur = math.min(reminderDuration, remaining), phase = 1,
                IsAlert = isAlert or reminder.IsAlert, IsPrePull = true,
            })
            if info then
                self:DisplayReminder(info)
            end
        end
        if delay <= 0 then
            ShowPrePullReminder(0)
        else
            local startedAt = GetTime()
            local timer = C_Timer.NewTimer(delay, function()
                ShowPrePullReminder(GetTime() - startedAt)
            end)
            self.PrePullReminderTimers[#self.PrePullReminderTimers + 1] = timer
        end
    end

    if pullEncounterID then
        for reminderIndex, reminder in ipairs(self.PrePullReminders[pullEncounterID] or {}) do
            SchedulePrePullReminder(reminder, reminder.time)
        end
        local difficulty = self:GetEncounterDifficulty(pullEncounterID)
        local diffTable = difficulty and self:GetEncounterAlertsForDifficulty(pullEncounterID, self.ForeverEncounterAlertDifficulty or difficulty)
        for alertKey, alert in pairs(diffTable or {}) do
            if type(alert) == "table" and alert.enabled and self:EvaluateLoad(alert, nil, nil, pullEncounterID) then
                if alert.phaseTimers then
                    for phase, alertTimes in pairs(alert.phaseTimers) do
                        if tonumber(phase) == 1 then
                            for alertTimeIndex, alertTime in ipairs(alertTimes) do
                                if alertTime < 0 then SchedulePrePullReminder(alert, alertTime, true) end
                            end
                        end
                    end
                else
                    local hasPhaseOne = not alert.phase or (type(alert.phase) ~= "table" and tonumber(alert.phase) == 1)
                    if type(alert.phase) == "table" then
                        for phaseIndex, phase in ipairs(alert.phase) do
                            if tonumber(phase) == 1 then hasPhaseOne = true end
                        end
                    end
                    if hasPhaseOne then
                        for alertTimeIndex, alertTime in ipairs(alert.timers or {}) do
                            if alertTime < 0 then SchedulePrePullReminder(alert, alertTime, true) end
                        end
                    end
                end
            end
        end
    end
    if pullEncounterID then self:StartNoteCountdown() end
end

function NSI:DelayAllReminders(delay)
    if not self.ReminderTimer then return end
    for i, v in pairs(self.ReminderTimer) do
        v:Cancel()
    end
    if not self.EncounterID then return end
    local phase = self.Phase or 1
    local timediff = GetTime() - self.PhaseSwapTime -- time since phase change

    for _, parentname in ipairs(ReminderPools) do
        if self[parentname] then
            for i=1, #self[parentname] do
                local F = self[parentname][i]
                if F and F:IsShown() then
                    if F.info and F.info.dur then
                        F.info.expires = F.info.expires + delay
                        F.info.startTime = F.info.startTime + delay
                        self:ScheduleReminderSoundTimers(F.info)
                        self:UpdateReminderDisplay(F.info, F)
                    end
                end
            end
        end
    end

    local reminders = self.ProcessedReminder[self.EncounterID]
    for i, info in ipairs(reminders and reminders[phase] or {}) do
        if info.time-info.dur > timediff then -- if time is 0 then this reminder has already started
            local time = math.max(info.time-info.dur-timediff+delay, 0)
            info.time = info.time + delay
            if info.time > timediff then
                self.ReminderTimer[i] = C_Timer.NewTimer(time, function()
                    -- An early transition can move the display start into the past.
                    info.totalDuration = info.totalDuration or info.dur
                    info.expires = self.PhaseSwapTime + info.time
                    info.startTime = info.expires - info.totalDuration
                    self:DisplayReminder(info)
                end)
            else
                self.ReminderTimer[i] = nil
            end
        end
    end
end

function NSI:StopAllPreviews()
    self.IsInPreview = false
    if self.PreviewTicker then
        self.PreviewTicker:Cancel()
        self.PreviewTicker = nil
    end
    self:FireCallback("NSRT_STOP_PREVIEWS")
    self:HideAllReminders()
    for _, key in ipairs({"IconMover", "BarMover", "TextMover", "CircleMover", "DebuffOverviewMover"}) do
        if self[key] then self[key]:StopMovingOrSizing() end
        self:MakeDraggable(self[key], nil, false)
    end
    if self.PreviewBar then self.PreviewBar:Hide() end

    self:StopAllAuraTrackingPreviews()
    self:HideAuraGlowPreview(false)
    if self.DebuffOverviewContainerPreviewActive then self:PreviewDebuffOverviewContainers() end
    if self.IsPlayerStatsPreview then self:SetPlayerStatsPreview(false) end
    if self.IsBreakTimerPreview then self:SetBreakTimerPreview(false) end
    if self.IsQoLTextPreview then
        self.IsQoLTextPreview = false
        self:ToggleQoLTextPreview()
    end
    if self.PaceComparisonPreview then self:PreviewPaceComparison() end
    self:MakeDraggable(self.InterruptDisplay, nil, false)
    self:HideInterrupt()
    if self.TextHideTimer then
        self.TextHideTimer:Cancel()
        self.TextHideTimer = nil
    end
    self:MakeDraggable(self.NSRTFrame.generic_display, nil, false)
    self.NSUI.PendingShow = false
    self.NSUI:Hide()
end

function NSI:HideAllReminders(FullReset)
    if self.Practice then self:StopPractice() end
    for _, frame in pairs(BossCastFrames) do
        if frame.reminders then StopBossCastListener(frame) end
    end
    self.GlowStarted = {}
    if self.ReminderSoundTimers then
        for info in pairs(self.ReminderSoundTimers) do CancelReminderSounds(info) end
    end
    if self.ReminderTimer then
        for i, v in pairs(self.ReminderTimer) do
            v:Cancel()
        end
    end
    if self.AllGlows then
        for k, v in pairs(self.AllGlows) do
            self.LCG.PixelGlow_Stop(k, v)
        end
        self.AllGlows = {}
    end
    self.HidingReminders = true
    for _, name in ipairs(ReminderPools) do
        local frames = self[name]
        if frames then
            for _, frame in ipairs(frames) do frame:Hide() end
        end
    end
    self.HidingReminders = nil
    if not FullReset then return end
    self:StopNoteCountdown()
    wipe(ReminderConditions)
    self:FireCallback("NSRT_HIDE_REMINDERS")
    self.ReminderTimer = nil
    self.AllGlows = {}
    self.Timelines = {}
    self.RemovedTimelines = {}
    self.CustomEvents = {}
    if self.EncounterAlertStop[self.EncounterID] then self.EncounterAlertStop[self.EncounterID](self) end
    self.EncounterID = nil
    self.Phase = nil
    self.ProcessedReminder = nil
end

function NSI:GetAllReminderNames(personal)
    local list = {}
    local tocheck = personal and NSRT.PersonalReminders or NSRT.Reminders
    for k, v in pairs(tocheck) do
        local encID = v:match("EncounterID:(%d+)")
        local order = encID and self.EncounterOrder[tonumber(encID)] or 1000
        table.insert(list, {name = k, order = order, hasencID = encID})
    end
    table.sort(list, function(a, b)
        if a.order == b.order then
            return a.name < b.name
        else
            return a.order < b.order
        end
    end)
    return list
end

function NSI:EncIDFromReminder(name, personal)
    local reminders = personal and NSRT.PersonalReminders or NSRT.Reminders
    local str = reminders[name]
    if not str then return end
    local encID = str:match("EncounterID:(%d+)")
    return encID and tonumber(encID)
end

function NSI:GetActivePersonalReminders(specID)
    local charKey = self:GetProfileKey()
    if not charKey then return {} end
    if specID then
        NSRT.ActivePersonalReminderSpecs[charKey] = NSRT.ActivePersonalReminderSpecs[charKey] or {}
        local specs = NSRT.ActivePersonalReminderSpecs[charKey]
        specs[specID] = specs[specID] or {}
        return specs[specID]
    end
    NSRT.ActivePersonalReminder[charKey] = NSRT.ActivePersonalReminder[charKey] or {}
    return NSRT.ActivePersonalReminder[charKey]
end

function NSI:GetPersonalReminderForEncounter(encID)
    local specID = self:GetMySpecID()
    local name = self:GetActivePersonalReminders(specID)[encID]
    if name and NSRT.PersonalReminders[name] and NSRT.PersonalReminderSpecs[name] == specID then
        return name
    end
    name = self:GetActivePersonalReminders()[encID]
    if name and NSRT.PersonalReminders[name] and not NSRT.PersonalReminderSpecs[name] then
        return name
    end
end

function NSI:RestorePersonalReminder(skipupdate)
    local charKey = self:GetProfileKey()
    if not charKey then return end
    local name = NSRT.StoredPersonalReminder[charKey]
    local encID = self:EncIDFromReminder(name, true)
    local specID = NSRT.PersonalReminderSpecs[name]
    if specID and specID ~= self:GetMySpecID() then name = nil end
    if encID then name = self:GetPersonalReminderForEncounter(encID) or name end
    self:SetReminder(name, true, skipupdate)
end

function NSI:UpdatePersonalReminderAssignments(name)
    local assignedCharacters = {}
    for charKey, reminders in pairs(NSRT.ActivePersonalReminder) do
        for encID, activeName in pairs(reminders) do
            if activeName == name then
                reminders[encID] = nil
                assignedCharacters[charKey] = true
            end
        end
    end
    for charKey, specs in pairs(NSRT.ActivePersonalReminderSpecs) do
        for specID, reminders in pairs(specs) do
            for encID, activeName in pairs(reminders) do
                if activeName == name then
                    reminders[encID] = nil
                    assignedCharacters[charKey] = true
                end
            end
        end
    end
    local encID = self:EncIDFromReminder(name, true)
    if not encID then return end
    local specID = NSRT.PersonalReminderSpecs[name]
    if specID then
        local replacedNotes = {}
        for otherName, otherSpecID in pairs(NSRT.PersonalReminderSpecs) do
            if otherName ~= name and otherSpecID == specID and self:EncIDFromReminder(otherName, true) == encID then
                NSRT.PersonalReminderSpecs[otherName] = nil
                replacedNotes[otherName] = true
            end
        end
        for charKey, specs in pairs(NSRT.ActivePersonalReminderSpecs) do
            local reminders = specs[specID]
            if reminders and replacedNotes[reminders[encID]] then
                reminders[encID] = nil
            end
        end
    end
    for charKey in pairs(assignedCharacters) do
        local reminders
        if specID then
            NSRT.ActivePersonalReminderSpecs[charKey] = NSRT.ActivePersonalReminderSpecs[charKey] or {}
            local specs = NSRT.ActivePersonalReminderSpecs[charKey]
            specs[specID] = specs[specID] or {}
            reminders = specs[specID]
        else
            NSRT.ActivePersonalReminder[charKey] = NSRT.ActivePersonalReminder[charKey] or {}
            reminders = NSRT.ActivePersonalReminder[charKey]
        end
        if not reminders[encID] then reminders[encID] = name end
    end
end

function NSI:LoadPersReminder(encID)
    if not encID then return end
    local name = self:GetPersonalReminderForEncounter(encID)
    if not name then
        local loadedSpec = NSRT.PersonalReminderSpecs[self.LoadedPersonalReminder]
        if loadedSpec and loadedSpec ~= self:GetMySpecID() and self:EncIDFromReminder(self.LoadedPersonalReminder, true) == encID then
            self:SetReminder(nil, true)
        end
        return
    end
    -- Skip if the note for this encounter is already the active personal reminder
    if self.LoadedPersonalReminder == name and self.PersonalReminder == NSRT.PersonalReminders[name] then return end
    self:SetReminder(name, true)
end

function NSI:GetEncounterIDFromCurrentZone()
    if self.PrePullInstanceEncounters then
        local instanceID = select(8, GetInstanceInfo())
        local encounterID = self.PrePullInstanceEncounters[instanceID]
        if encounterID then return encounterID end
    end
    local currentArea = GetMinimapZoneText()
    for zoneID, encounterID in pairs(self.PrePullEncounterZones) do
        if C_Map.GetAreaInfo(zoneID) == currentArea then return encounterID end
    end
end

function NSI:SetReminder(name, personal, skipupdate, encIDHint, specIDHint)
    if personal then
        local charkey = self:GetProfileKey()
        local encID = self:EncIDFromReminder(name, true) or encIDHint
        local specID = NSRT.PersonalReminderSpecs[name or self.LoadedPersonalReminder]
        if specIDHint ~= nil then specID = specIDHint ~= 0 and specIDHint or nil end
        if name and NSRT.PersonalReminders[name] then
            self.PersonalReminder = NSRT.PersonalReminders[name]
            self.LoadedPersonalReminder = name
            if charkey then
                NSRT.StoredPersonalReminder[charkey] = name
            end
            NSRT.ReminderSettings.PersNote = true
            if encID then self:GetActivePersonalReminders(specID)[encID] = name end
        else
            self.PersonalReminder = ""
            self.LoadedPersonalReminder = nil
            if charkey then
                NSRT.StoredPersonalReminder[charkey] = nil
            end
            if encID then self:GetActivePersonalReminders(specID)[encID] = nil end
        end
    elseif name and NSRT.Reminders[name] then
        self.Reminder = NSRT.Reminders[name]
        NSRT.StoredSharedReminder = NSRT.Reminders[name]
        NSRT.ActiveReminder = name
    else
        self.Reminder = ""
        NSRT.StoredSharedReminder = ""
        NSRT.ActiveReminder = nil
    end
    if not skipupdate then
        self:ProcessReminder()
        self:UpdateReminderFrame(true)
        self:FireCallback("NSRT_REMINDER_CHANGED", self.PersonalReminder, self.Reminder)
    end
end

function NSI:RemoveReminder(name, personal)
    if personal then
        if name and NSRT.PersonalReminders[name] then
            if self.LoadedPersonalReminder == name then
                self:SetReminder(nil, true)
            end
            NSRT.PersonalReminders[name] = nil
            NSRT.PersonalReminderSpecs[name] = nil
            self:UpdatePersonalReminderAssignments(name)
            for charKey, storedName in pairs(NSRT.StoredPersonalReminder) do
                if storedName == name then NSRT.StoredPersonalReminder[charKey] = nil end
            end
        end
    elseif name and NSRT.Reminders[name] then
        NSRT.Reminders[name] = nil
        NSRT.InviteList[name] = nil
        if NSRT.ActiveReminder == name then
            self:SetReminder(nil, false)
        end
        self:CleanUpAutoLoad(name)
    end
end

-- Rename a personal note in place, preserving its EncounterID/Difficulty header
-- fields and updating every stored reference to the old key (per-character active
-- personal reminder slots, the loaded-note pointer, and auto-load mappings).
-- Returns true on success, or false, "empty"|"missing"|"exists" on failure.
function NSI:RenamePersonalNote(oldName, newName)
    newName = newName and strtrim(newName) or ""
    if newName == "" or newName == oldName then return false, "empty" end
    if not NSRT.PersonalReminders[oldName] then return false, "missing" end
    if NSRT.PersonalReminders[newName] then return false, "exists" end

    local oldContent = NSRT.PersonalReminders[oldName]
    local encID = oldContent:match("EncounterID:(%d+)")
    local diff = oldContent:match("Difficulty:([^;\n]+)")
    local firstLine = encID and ("EncounterID:" .. encID .. ";") or ""
    firstLine = firstLine .. "Name:" .. newName
    if diff then firstLine = firstLine .. ";Difficulty:" .. strtrim(diff) end
    local rest = oldContent:match("^[^\n]*\n(.*)") or ""
    local newContent = firstLine .. "\n" .. rest

    NSRT.PersonalReminders[newName] = newContent
    NSRT.PersonalReminders[oldName] = nil
    NSRT.PersonalReminderSpecs[newName] = NSRT.PersonalReminderSpecs[oldName]
    NSRT.PersonalReminderSpecs[oldName] = nil

    for _, charTable in pairs(NSRT.ActivePersonalReminder or {}) do
        for eid, name in pairs(charTable) do
            if name == oldName then charTable[eid] = newName end
        end
    end
    for charkey, name in pairs(NSRT.StoredPersonalReminder or {}) do
        if name == oldName then NSRT.StoredPersonalReminder[charkey] = newName end
    end
    for charKey, specs in pairs(NSRT.ActivePersonalReminderSpecs) do
        for specID, reminders in pairs(specs) do
            for eid, name in pairs(reminders) do
                if name == oldName then reminders[eid] = newName end
            end
        end
    end
    if self.LoadedPersonalReminder == oldName then
        self.LoadedPersonalReminder = newName
        self.PersonalReminder = newContent
    end
    return true, newName
end

function NSI:CleanUpAutoLoad(name)
    for encID, NoteName in pairs(NSRT.AutoLoadNote) do
        if name == NoteName then
            NSRT.AutoLoadNote[encID] = nil
        end
    end
end

function NSI:ResetSeason3EncounterAlerts()
    for encID, difficulties in pairs(NSRT.EncounterAlerts) do
        if self.EncounterSeasons[encID] == 3 then
            for diffID, alerts in pairs(difficulties) do
                for key, alert in pairs(alerts) do
                    if type(alert) == "table" and alert.ReloeReminder == true then
                        alerts[key] = nil
                    end
                end
            end
        end
    end
    NSRT.Season3AlertsReset = true
end

function NSI:DeleteOldEncounterAlertData()
    for encID, _ in pairs(NSRT.EncounterAlerts) do
        if not self.CurrentEncounterIDs[encID] then
            NSRT.EncounterAlerts[encID] = nil
            self:FireCallback("NSRT_ALERT_ENCOUNTER_UPDATE", encID)
        end
    end
    for groupKey in pairs((NSRT.Alerts and NSRT.Alerts.Groups) or {}) do
        local groupencID = tonumber(tostring(groupKey):match("^(%d+)|"))
        if groupencID and not self.CurrentEncounterIDs[groupencID] then
            NSRT.Alerts.Groups[groupKey] = nil
        end
    end
end

function NSI:ImportFullReminderString(str, personal, IsUpdate, name)
    local name = ""
    local values = ""
    local diff = ""
    if not str:match('\n$') then
        str = str..'\n'
    end
    for line in str:gmatch('([^\n]*)\n') do
        if line:find("EncounterID:") or line:match("^Name:[^;]+") then
            if values ~= "" then -- meaning we reached a new boss line as the previous one has values already
                self:ImportReminder(name, values, false, personal, IsUpdate, diff)
                values = ""
                name = ""
                diff = ""
            end
            name = line:match("Name:([^;]+)")
            diff = line:match("Difficulty:([^;]+)")
            values = line.."\n"
        elseif name ~= "" then
            values = values..line.."\n"
        end
    end
    if values ~= "" and name ~= "" then -- importing the last boss
        self:ImportReminder(name, values, false, personal, IsUpdate, diff)
    end
end

function NSI:ImportReminder(name, values, activate, personal, IsUpdate, diff)
    if not name then name = "Default Reminder" end
    local newname = diff and name.." - "..diff or name
    local encID = values and values:match("EncounterID:(%d+)")
    local overwriteSameBoss = personal and NSRT.ReminderSettings.OverwritePersonalNoteOnImport or NSRT.ReminderSettings.OverwriteSharedNoteOnImport
    if encID and overwriteSameBoss and not IsUpdate then
        local reminders = personal and NSRT.PersonalReminders or NSRT.Reminders
        local toRemove = {}
        encID = tonumber(encID)
        for reminderName, reminderString in pairs(reminders) do
            local reminderEncID = reminderString and reminderString:match("EncounterID:(%d+)")
            if reminderEncID and tonumber(reminderEncID) == encID then
                toRemove[#toRemove + 1] = reminderName
            end
        end
        for _, reminderName in ipairs(toRemove) do
            self:RemoveReminder(reminderName, personal)
        end
    end
    if personal then
        if NSRT.PersonalReminders[newname] and not IsUpdate then -- if name already exists we add a 2 at the end
            self:ImportReminder(name.." 2", values, activate, personal, IsUpdate, diff)
            return
        end
        local oldEncID = self:EncIDFromReminder(newname, true)
        NSRT.PersonalReminders[newname] = values
        if oldEncID ~= self:EncIDFromReminder(newname, true) then
            self:UpdatePersonalReminderAssignments(newname)
        end
        if activate then
            self:SetReminder(newname, true)
        end
        return
    end
    if NSRT.Reminders[newname] and not IsUpdate then -- if name already exists we add a 2 at the end
        self:ImportReminder(name.." 2", values, activate, personal, IsUpdate, diff)
        return
    end
    NSRT.Reminders[newname] = values
    NSRT.InviteList[newname] = self:InviteListFromReminder(values)
    if activate then
        self:SetReminder(newname)
    end
end

function NSI:InviteListFromReminder(str)
    local list = {}
    local found = false
    for line in str:gmatch('[^\r\n]+') do
        local inviteString = line:match("invitelist:%s*(.*)")
        if inviteString then
            found = true
            -- Comma/semicolon-separated lists are positional. Empty fields
            -- therefore preserve deliberately unused raid slots. The old
            -- whitespace-separated form remains a compact invite list.
            if inviteString:find(",", 1, true) or inviteString:find(";", 1, true) then
                inviteString = inviteString:gsub(";", ",")
                for name in (inviteString .. ","):gmatch("(.-),") do
                    name = name:match("^%s*(.-)%s*$")
                    table.insert(list, name)
                end
            else
                for name in inviteString:gmatch("([^%s]+)") do
                    table.insert(list, name)
                end
            end
        end
    end
    return found and list or false
end

function NSI:GlowFrame(unit, id, F, colors)
    if F then
        local s = NSRT.ReminderSettings.GlowSettings
        self.LCG.ButtonGlow_Start(F, nil, nil, 1000)
        return
    end
    if not unit then return end
    id = unit..id
    local F = self.UnitFrames and self.UnitFrames[unit]
    if not F then return end
    self.LCG.PixelGlow_Stop(F, id) -- hide any preivous glows first
    self.AllGlows = self.AllGlows or {}
    self.AllGlows[F] = id
    local s = NSRT.ReminderSettings.GlowSettings
    self.LCG.PixelGlow_Start(F, colors or s.colors, s.Lines, s.Frequency, s.Length, s.Thickness, s.xOffset, s.yOffset, true, id, 1000)
end

function NSI:HideGlows(units, id, F)
    if F then
        self.LCG.ButtonGlow_Stop(F)
        return
    end
    if not units then return end
    for i, unit in ipairs(units) do
        local newid = unit..id
        local F = self.UnitFrames and self.UnitFrames[unit]
        if F then
            self.AllGlows[F] = nil
            self.LCG.PixelGlow_Stop(F, newid)
        end
    end
end

function NSI:CacheUnitFrames()
    if self:Restricted() then
        self.PendingUnitFramesUpdate = true
        self:InitAuraGlows()
        return
    end
    self.PendingUnitFramesUpdate = false
    self.UnitFrames = {}
    for unit in self:IterateGroupMembers() do
        local frame = self.LGF.GetUnitFrame(unit)
        if frame then
            self.UnitFrames[unit] = frame
            local name, realm = UnitFullName(unit)
            if name then
                self.UnitFrames[name] = frame
                if realm then self.UnitFrames[name.."-"..realm] = frame end
            end
            local nickname = NSAPI:GetName(unit, nil, true)
            if nickname then self.UnitFrames[nickname] = frame end
            if UnitIsUnit(unit, "player") then self.UnitFrames.player = frame end
        end
    end
    self:RefreshAuraGlows()
end

function NSI:CreateMoveFrames()
    self:CreateReminderMoverFrame("IconMover",   NSRT.ReminderSettings.IconSettings,   "IconSettings")
    self:CreateReminderMoverFrame("BarMover",    NSRT.ReminderSettings.BarSettings,    "BarSettings")
    self:CreateReminderMoverFrame("TextMover",   NSRT.ReminderSettings.TextSettings,   "TextSettings", true)
    self:CreateReminderMoverFrame("CircleMover", NSRT.ReminderSettings.CircleSettings, "CircleSettings")
    self:CreateReminderMoverFrame("DebuffOverviewMover", NSRT.ReminderSettings.DebuffOverviewSettings, "DebuffOverviewSettings")
    self:CreateNoteMoverFrame("ReminderFrame", NSRT.ReminderSettings.ReminderFrame, true, false, false)
    self:CreateNoteMoverFrame("PersonalReminderFrame", NSRT.ReminderSettings.PersonalReminderFrame, false, true, false)
    self:CreateNoteMoverFrame("ExtraReminderFrame", NSRT.ReminderSettings.ExtraReminderFrame, false, false, true)
end

local ANCHOR_TITLES = {IconMover="Icons", BarMover="Bars", TextMover="Texts", CircleMover="Circles", DebuffOverviewMover="Debuff Overview"}

function NSI:CreateReminderMoverFrame(Name, SettingsTable, SettingsName, IsText)
    if not self[Name] then
        self[Name] = CreateFrame("Frame", 'NSUIReminder'..Name, UIParent, "BackdropTemplate")
        local IsDebuffOverview = SettingsName == "DebuffOverviewSettings"
        self[Name].IsDebuffOverview = IsDebuffOverview
        if IsDebuffOverview then
            local F = self[Name]
            F.PreviewRows = {}
            local previewSpellIDs = {1311611, 1311611, 1311611}
            local coloredPlayerName = NSAPI:Shorten("player", SettingsTable.NameLength or 12, false, "GlobalNickNames", true, true) or UnitName("player") or "Player"
            for index, spellID in ipairs(previewSpellIDs) do
                local row = CreateFrame("Frame", nil, F)
                row:SetFrameLevel(F:GetFrameLevel() + 10)
                row:SetSize(SettingsTable.Width, SettingsTable.Height)
                row.Bar = CreateFrame("StatusBar", nil, row, "BackdropTemplate")
                row.Bar:SetAllPoints(row)
                row.Bar:SetFrameLevel(row:GetFrameLevel())
                row.Bar:SetStatusBarTexture(self.LSM:Fetch("statusbar", SettingsTable.Texture))
                row.Bar:SetStatusBarColor(unpack(SettingsTable.barColors))
                row.Bar:SetMinMaxValues(0, 8)
                row.Bar:SetValue(8 - index)
                row.Bar:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8", tileSize = 0})
                row.Bar:SetBackdropColor(unpack(SettingsTable.backgroundColors))
                row.Border = CreateFrame("Frame", nil, row, "BackdropTemplate")
                row.Border:SetAllPoints(row)
                row.Border:SetFrameLevel(row:GetFrameLevel() + 1)
                row.Border:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1})
                row.Border:SetBackdropBorderColor(unpack(SettingsTable.borderColors))
                row.TextLayer = CreateFrame("Frame", nil, row)
                row.TextLayer:SetAllPoints(row)
                row.TextLayer:SetFrameLevel(row:GetFrameLevel() + 2)
                row.Icon = row:CreateTexture(nil, "ARTWORK")
                local spellInfo = C_Spell.GetSpellInfo(spellID)
                row.Icon:SetTexture(spellInfo and spellInfo.iconID)
                row.LeftText = row.TextLayer:CreateFontString(nil, "OVERLAY")
                row.LeftText:SetFont(self.LSM:Fetch("font", SettingsTable.Font), SettingsTable.FontSize, GetReminderFontFlags(SettingsTable))
                row.LeftText:SetTextColor(unpack(SettingsTable.textColors))
                row.LeftText:SetText(coloredPlayerName)
                row.RightText = row.TextLayer:CreateFontString(nil, "OVERLAY")
                row.RightText:SetFont(self.LSM:Fetch("font", SettingsTable.Font), SettingsTable.TimerFontSize, GetReminderFontFlags(SettingsTable))
                row.RightText:SetTextColor(unpack(SettingsTable.textColors))
                row.RightText:SetText(tostring(8 - index))
                row:Hide()
                F.PreviewRows[index] = row
            end
        end
        if IsText then
            self[Name].Text = self[Name]:CreateFontString(Name..'Text', "OVERLAY")
            self[Name].Text:SetFont(self.LSM:Fetch("font", SettingsTable.Font), SettingsTable.FontSize, GetReminderFontFlags(SettingsTable))
            self[Name].Text:SetText("Personals - (10)")
            self[Name].Text:SetPoint("LEFT", self[Name], "LEFT", 0, 0)
            self[Name].Text:SetTextColor(1, 1, 1, 0)
        end
        self:MoveFrameInit(self[Name], SettingsName)
        self:MoveFrameSettings(self[Name], SettingsTable, IsText, not IsDebuffOverview)

        -- Title label (shown when unlocked)
        local title = ANCHOR_TITLES[Name] or Name
        local titleFrame = CreateFrame("Frame", 'NSUIReminderMoverTitle'..Name, self[Name])
        titleFrame:SetAllPoints(self[Name])
        titleFrame:SetFrameLevel(self[Name]:GetFrameLevel() + 1)
        local titleLabel = titleFrame:CreateFontString(nil, "OVERLAY")
        titleLabel:SetFont(self:GetUIFontPath(), 12, self:GetUIFontFlags())
        titleLabel:SetText(NSI:Loc(title))
        titleLabel:SetPoint("CENTER", titleFrame, "CENTER", 0, 0)
        titleLabel:SetTextColor(0, 1, 1, 1)
        titleLabel:Hide()
        self[Name].TitleLabel = titleLabel

        -- Gear button
        local gear = CreateFrame("Button", nil, self[Name])
        gear:SetSize(18, 18)
        gear:SetPoint("RIGHT", self[Name], "RIGHT", -2, 0)
        local gearTexture = titleFrame:CreateTexture(nil, "OVERLAY")
        gearTexture:SetTexture([[Interface\AddOns\NorthernSkyRaidTools\Media\Icons\settings.png]])
        gearTexture:SetSize(20, 20)
        gearTexture:SetAllPoints(gear)
        gearTexture:SetParent(gear)
        gear:Hide()
        gear:SetScript("OnEnter", function(self) gearTexture:SetVertexColor(0, 0.8, 0.8, 1) end)
        gear:SetScript("OnLeave", function(self) gearTexture:SetVertexColor(0.8, 0.8, 0.8, 1) end)
        gear:SetScript("OnClick", function()
            -- Close any other open windows first
            for _, n in ipairs({"IconMover","BarMover","TextMover","CircleMover","DebuffOverviewMover"}) do
                if NSI[n] and NSI[n].SettingsWindow and NSI[n] ~= self[Name] then
                    NSI[n].SettingsWindow:Hide()
                end
            end
            if NSI.CreateAnchorSettingsWindow then
                NSI:CreateAnchorSettingsWindow(self[Name], SettingsName)
            end
        end)
        self[Name].GearButton = gear
    else
        self:MoveFrameSettings(self[Name], SettingsTable, IsText, not self[Name].IsDebuffOverview)
    end
    if self[Name].IsDebuffOverview then
        self[Name]:Hide()
    else
        self[Name]:Show()
    end
end

function NSI:CreateNoteMoverFrame(Name, SettingsTable, Shared, Personal, Extra)
    local mover = self[Name.."Mover"]
    if not mover then
        mover = CreateFrame("Frame", "NSUI"..Name.."Mover", UIParent, "BackdropTemplate")
        self[Name.."Mover"] = mover
        self:MoveFrameInit(mover, Name, SettingsTable.BGcolor)
    end

    self:MoveFrameSettings(mover, SettingsTable)
    if not SettingsTable.enabled then
        self:MakeDraggable(mover, SettingsTable, false, true)
        if mover.Resizer then mover.Resizer:Hide() end
        mover:SetResizable(false)
        mover:StopMovingOrSizing()
        mover:Hide()
        return
    end

    if not self[Name] then
        self:UpdateReminderFrame(false, Shared, Personal, Extra)
    end
    -- Notes are moved and resized in the layout editor (UI/EditMode.lua), never in place.
    if not self.LayoutEditorActive then
        self:MakeDraggable(mover, SettingsTable, false, true)
    end
    mover.Resizer:Hide()
    mover:SetResizable(false)
    mover:StopMovingOrSizing()
    mover:Show()
end

function NSI:MoveFrameSettings(F, s, IsText, isAnchor)
    if not F or not s then return end
    if F._nsrtLiveSaveDrag then return end
    local Width  = isAnchor and 300 or ((IsText and F.Text:GetStringWidth()) or s.Width or s.Size or 80)
    local Height = isAnchor and 20  or ((IsText and F.Text:GetStringHeight()) or s.Height or s.Size or 80)
    if IsText then
        F.Text:SetFont(self.LSM:Fetch("font", s.Font), s.FontSize, GetReminderFontFlags(s))
        F.Text:SetText("Personals - (10)")
    end
    F:SetSize(Width, Height)
    F:ClearAllPoints()
    F:SetPoint(s.Anchor, UIParent, s.relativeTo, s.xOffset, s.yOffset)
end

function NSI:MoveFrameInit(F, s, ReminderColor)
    if F then
        F.Border = CreateFrame("Frame", nil, F, "BackdropTemplate")
        local isDebuffOverview = s == "DebuffOverviewSettings"
        local iconOnRight = isDebuffOverview and NSRT.ReminderSettings[s].IconPosition == "Right"
        local leftOffset = -6
        local rightOffset = 6
        if s == "BarSettings" or (isDebuffOverview and not iconOnRight) then
            leftOffset = -6 - NSRT.ReminderSettings[s].Height
        elseif isDebuffOverview then
            rightOffset = 6 + NSRT.ReminderSettings[s].Height
        end
        F.Border:SetPoint("TOPLEFT", F, "TOPLEFT", leftOffset, 6)
        F.Border:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", rightOffset, -6)
        F.Border:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                tileSize = 0,
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 2,
            })
        if ReminderColor then F.Border:SetBackdropBorderColor(1, 1, 1, 0) else F.Border:SetBackdropBorderColor(0, 0.8, 0.8, 1) end
        if ReminderColor then F.Border:SetBackdropColor(unpack(ReminderColor)) else F.Border:SetBackdropColor(0.05, 0.05, 0.1, 0.85) end
        F.Border:Hide()
        F:SetFrameStrata("BACKGROUND")
        F.Border:SetFrameStrata("BACKGROUND")
    end
end

function NSAPI:DebugNextPhase(num)
    if not NSRT.Settings["Debug"] then return end
    for i=1, num do
        NSI:EventHandler("ENCOUNTER_TIMELINE_EVENT_ADDED")
    end
end

-- /run NSAPI:DebugEncounter(3306)
function NSAPI:DebugEncounter(EncounterID, Stop)
    local current = NSRT.Settings.Debug
    NSRT.Settings.Debug = true
    if Stop then
        NSI:EventHandler("ENCOUNTER_END", true, true, EncounterID)
        NSRT.Settings.Debug = current
        return
    end
    NSI.ProcessedReminder = nil
    NSI.Assignments = NSRT.AssignmentSettings
    NSI:EventHandler("ENCOUNTER_START", true, true, EncounterID)
    NSRT.Settings.Debug = current
end

-- /run NSAPI:DebugTimeline("ENCOUNTER_TIMELINE_EVENT_ADDED", 120.9)
function NSAPI:DebugTimeline(e, dur)
    local current = NSRT.Settings.Debug
    NSRT.Settings.Debug = true
    NSI:EventHandler(e, true, true, {duration = dur})
    NSRT.Settings.Debug = current
end

function NSI:CreateDefaultAlert(text, DisplayType, spellID, dur, phase, encID, isAssignment) -- only used for Assignments now
    local id = self.DefaultAlertID or 10000
    self.DefaultAlertID = self.DefaultAlertID and self.DefaultAlertID + 1 or 10001
    local info =
    {
        dur = dur,
        spellID = spellID,
        encID = encID,
        TTSTimer = dur, -- tts on show
        text = text,
        TTS = (DisplayType == "Text" and NSRT.ReminderSettings.TextTTS and text) or (DisplayType ~= "Text" and NSRT.ReminderSettings.SpellTTS and text), -- use the user's settings
        sticky = 0,
        phase = phase or self.Phase,
        id = id,
        startTime = GetTime(),
        IsAssignment = isAssignment,
        countdown = false,
        DisplayType = DisplayType,
    }
    return info
end

-- Iterates NSRT.EncounterAlerts[encID][id] and fires all enabled ReloeReminder alerts.
-- loadConditions role filtering is handled at display time, not here.
function NSI:AddRemindersFromTable(alert, timers)
    if not alert or not timers then return end
    for _, time in ipairs(timers) do
        if time >= 0 then
            alert.time = time
            self:AddToReminder(alert)
        end
    end
end

function NSI:FireEncounterAlerts(encID, id)
    local alerts = self:GetEncounterAlertsForDifficulty(encID, id)
    if not alerts then return end
    for _, entry in pairs(alerts) do
        if type(entry) == "table" and entry.enabled and not entry.isSpecialDisplay and self:EvaluateLoad(entry) then
            local alert = CopyReminderInfo(entry)
            alert.IsAlert = true
            alert.encID = encID
            alert.phaseTimers = nil
            if entry.phaseTimers then
                for _, phase in ipairs(self:GetSortedPhaseKeys(entry.phaseTimers)) do
                    alert.phase = tonumber(phase) or phase
                    self:AddRemindersFromTable(alert, entry.phaseTimers[phase])
                end
            elseif type(entry.phase) == "table" then
                for _, phase in ipairs(entry.phase) do
                    alert.phase = phase
                    self:AddRemindersFromTable(alert, entry.timers)
                end
            else
                alert.phase = entry.phase or 1
                self:AddRemindersFromTable(alert, entry.timers)
            end
        end
    end
end

local function RefreshNoteFrame(self, name, text, includeExtra)
    local settings = NSRT.ReminderSettings[name]
    self:MoveFrameSettings(self[name.."Mover"], settings)
    if not self[name] then self:CreateNoteFrame(name, settings) end
    if includeExtra then text = self.DisplayedExtraReminder..text end
    self:UpdateNoteFrame(name, settings, text)
end

function NSI:UpdateReminderFrame(all, shared, personal, extra)
    local settings = NSRT.ReminderSettings
    if all or shared then
        RefreshNoteFrame(self, "ReminderFrame", self.DisplayedReminder, settings.TextInSharedNote)
    end
    if all or personal then
        RefreshNoteFrame(self, "PersonalReminderFrame", self.DisplayedPersonalReminder, settings.TextInPersonalNote)
    end
    if all or extra then
        RefreshNoteFrame(self, "ExtraReminderFrame", self.DisplayedExtraReminder)
    end
end

function NSAPI:GetReminderString(encID)
    local personal = NSI.PersonalReminder
    if encID then
        local name = NSI:GetPersonalReminderForEncounter(encID)
        if name and NSRT.PersonalReminders[name] then
            personal = NSRT.PersonalReminders[name]
        end
    end
    return personal, NSI.Reminder
end

function NSI:CreateNoteFrame(Name, SettingsTable)
    local mover = self[Name.."Mover"]
    if not mover then return end
    self[Name] = CreateFrame("Frame", 'NSUI'..Name, mover, "BackdropTemplate")
    self[Name]:SetClipsChildren(true)
    self[Name]:SetFrameStrata("MEDIUM")
    self[Name].Text = self[Name]:CreateFontString(nil, "OVERLAY")
    self[Name].Text:SetPoint("TOPLEFT", self[Name], "TOPLEFT", 0, 0)
    self[Name].Text:SetWidth(SettingsTable.Width)
    self[Name].Text:SetTextColor(1, 1, 1, 1)
    self[Name].Text:SetJustifyH("LEFT")
    self[Name].Text:SetJustifyV("TOP")
    self[Name].Text:SetWordWrap(true)
    self[Name].Text:SetNonSpaceWrap(true)
    self[Name].Text:SetDrawLayer("OVERLAY", 7)
    mover.Resizer = CreateFrame("Button", nil, mover)
    mover.Resizer:SetSize(20, 20)
    mover.Resizer:SetPoint("BOTTOMRIGHT", mover, "BOTTOMRIGHT", -2, 2)
    mover.Resizer:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    mover.Resizer:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    mover.Resizer:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    mover.Resizer:EnableMouse(true)
    mover.Resizer:RegisterForDrag("LeftButton")
    mover.Resizer:SetScript("OnMouseDown", function()
        mover:StartSizing("BOTTOMRIGHT")
        mover:SetScript("OnSizeChanged", function()
            local newWidth = mover:GetWidth()
            self[Name].Text:SetWidth(newWidth)
        end)
    end)
    mover.Resizer:SetScript("OnMouseUp", function()
        mover:SetScript("OnSizeChanged", nil)
        mover:StopMovingOrSizing()
        SettingsTable.Width = mover:GetWidth()
        SettingsTable.Height = mover:GetHeight()
        local anchor, _, relativeTo, xOffset, yOffset = mover:GetPoint(nil, UIParent)
        SettingsTable.Anchor = anchor
        SettingsTable.relativeTo = relativeTo
        SettingsTable.xOffset = Round(xOffset)
        SettingsTable.yOffset = Round(yOffset)
    end)
    mover.Resizer:Hide()
end

function NSI:UpdateNoteFrame(Name, SettingsTable, text)
    if not self[Name] then return end
    local mover = self[Name.."Mover"]
    if SettingsTable.enabled then
        self[Name]:SetAllPoints(mover)
        -- Notes are moved and resized in the layout editor (UI/EditMode.lua), never in place.
        if not self.LayoutEditorActive then
            self:MakeDraggable(mover, SettingsTable, false, true)
        end
        mover.Resizer:Hide()
        mover:SetResizable(false)
        mover:StopMovingOrSizing()
        mover:Show()
        self[Name].Text:SetFont(self.LSM:Fetch("font", SettingsTable.Font), SettingsTable.FontSize, GetReminderFontFlags(SettingsTable))
        self[Name].Text:SetWidth(SettingsTable.Width)
        if text ~= "skip" then
            self[Name].Text:SetText(text)
            self[Name].OriginalText = text
            self[Name].CountdownSourceText = nil
            self[Name].CountdownDisplayedText = nil
        end
        if not self[Name.."Mover"].IsActiveFlash then self[Name.."Mover"].Border:SetBackdropColor(unpack(SettingsTable.BGcolor)) end
        if self:GetRaidDifficulty() or NSRT.ReminderSettings.ShowOutsideOfRaid then
            self[Name]:Show()
        else
            self[Name]:Hide()
        end
    elseif self[Name] then
        self[Name]:Hide()
        self:MakeDraggable(mover, SettingsTable, false, true)
        mover.Resizer:Hide()
        mover:SetResizable(false)
        mover:StopMovingOrSizing()
        mover:Hide()
    end
end

function NSI:FlashFrameBackground(F, SettingsTable)
    if not F or not F.Border then return end
    if not SettingsTable.enabled then return end
    if F.IsActiveFlash then return end
    local wasshown = F.Border:IsShown()
    F.Border:Show()
    local holdDuration = 1
    local fadeDuration = 2

    F.Border:SetBackdropColor(1, 0, 0, 0.4)

    local elapsed = 0
    F.IsActiveFlash = true
    C_Timer.NewTicker(0.1, function(ticker)
        elapsed = elapsed + 0.1

        if elapsed < holdDuration then
            return
        end

        local fadeElapsed = elapsed - holdDuration
        local progress = math.min(fadeElapsed / fadeDuration, 1)

        local r = 1
        local g = 0
        local b = 0
        local a = 0.4 + (0 - 0.4) * progress

        F.Border:SetBackdropColor(r, g, b, a)

        if progress >= 1 then
            if not wasshown then F.Border:Hide() end
            if wasshown then F.Border:SetBackdropColor(unpack(SettingsTable.BGcolor)) end
            ticker:Cancel()
            F.IsActiveFlash = false
        end
    end)
end

function NSI:FlashNoteBackgrounds()
    self:FlashFrameBackground(NSI.ReminderFrameMover, NSRT.ReminderSettings.ReminderFrame)
    self:FlashFrameBackground(NSI.PersonalReminderFrameMover, NSRT.ReminderSettings.PersonalReminderFrame)
    self:FlashFrameBackground(NSI.ExtraReminderFrameMover, NSRT.ReminderSettings.ExtraReminderFrame)
end

function NSAPI:ToggleTLReminders()
    if not NSRT then return end
    NSRT.ReminderSettings.UseTLReminders = LiquidRemindersSaved.settings.timeline.nsrtNote
    NSRT.ReminderSettings.UseTLAssignments = LiquidRemindersSaved.settings.timeline.nsrtAssignments
    NSRT.ReminderSettings.UseTLAlerts = LiquidRemindersSaved.settings.timeline.nsrtAlerts
    if self.LoadedProfile then
        NSI:ProcessReminder()
        NSI:UpdateReminderFrame(true)
        NSI:FireCallback("NSRT_REMINDER_CHANGED", NSI.PersonalReminder, NSI.Reminder)
    end
end


function NSI:IsUsingTLReminders()
    return NSRT.ReminderSettings.UseTLReminders and C_AddOns.IsAddOnLoaded("TimelineReminders")
end

function NSI:IsUsingTLAlerts()
    return NSRT.ReminderSettings.UseTLAlerts and C_AddOns.IsAddOnLoaded("TimelineReminders")
end

function NSI:IsUsingTLAssignments()
    return NSRT.ReminderSettings.UseTLAssignments and C_AddOns.IsAddOnLoaded("TimelineReminders")
end

function NSI:ImportReloeReminders(id, applyAutoEnable)
    local previousAutoEnable = self._ApplyReloeAutoEnable
    self._ApplyReloeAutoEnable = applyAutoEnable == true
    if id then
        if self.InitializeAlerts[id] then
            self.InitializeAlerts[id](self)
        end
        self:UpdateEncounterAlertTranslations()
        self:FireCallback("NSRT_ALERT_ENCOUNTER_UPDATE", id)
    else
        for encID, _ in pairs(NSI.CurrentEncounterIDs) do
            if self.InitializeAlerts[encID] then
                self.InitializeAlerts[encID](self)
            end
        end
        self:UpdateEncounterAlertTranslations()
        self:FireCallback("NSRT_ALERT_FULL_UPDATE")
    end
    self._ApplyReloeAutoEnable = previousAutoEnable
end

function NSAPI:GetAlerts()
    return {}
end
