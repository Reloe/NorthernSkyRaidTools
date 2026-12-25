-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local NSI = _G.NorthernSkyRaidTools
local Parts = NSI.UI.EncounterAlertParts
local Components = NSI.UI.Components
local Style = NSI.UI.Style
local setup, status, hostStatus
local displayChecks = {}
local speeds = {{1}, {2}, {4}, {8}}

local function Clock(t)
    return (t < 0 and "-" or "") .. Components.FormatDuration(math.abs(t))
end

local function ParseTime(text, allowFraction)
    local sign, minutes, seconds = text:match("^%s*([+-]?)(%d+):([0-5]%d)%s*$")
    if minutes then
        return (tonumber(minutes) * 60 + tonumber(seconds)) * (sign == "-" and -1 or 1)
    end
    if text:match(allowFraction and "^%s*[+-]?%d+%.?%d*%s*$" or "^%s*[+-]?%d+%s*$") then return tonumber(text) end
end

local function RefreshDisplayChecks()
    for control, key in pairs(displayChecks) do
        control:SetValue(NSI:PracticeDisplayEnabled(key))
    end
end

local function CreateDisplayChecks(parent, x, y, width, refreshRange)
    local function Check(key, label, left, size)
        local check = Components.CreateCheckButton(parent, label, function(self)
            return self:PracticeDisplayEnabled(key)
        end, function(self, enabled)
            self:SetPracticeDisplayEnabled(key, enabled)
            RefreshDisplayChecks()
            if refreshRange and parent.mode == "Solo" then refreshRange(true) end
        end, size, 22, nil, {
            title = label,
            desc = "The host chooses what everyone sees at the start. During practice, changing this only affects you.",
        })
        check:SetLocaleKey(label)
        check:SetPoint("TOPLEFT", parent, "TOPLEFT", left, -y)
        displayChecks[check] = key
    end
    local split = width / 2 - 20
    Check("PracticeReminders", "Show reminders", x, split - 8)
    Check("PracticeAlerts", "Show encounter alerts", x + split, width - split)
end

local function CreateSetup(parent)
    local frame = Components.CreateFrame(parent, 424, 336, "NSRTPracticeSetup")
    frame.speed = 1
    frame:SetPoint("CENTER", parent, "CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:Hide()
    frame:HookScript("OnHide", function(self) self:Hide() end)
    local title = Components.CreateLabel(frame, "", 380, 20, nil, true)
    title:SetLocaleKey("Practice")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -10)
    local description = Components.CreateLabel(frame, "", 396, 32)
    description:SetLocaleKey("Players will see reminders from the shared and personal note as well as any alerts that would appear at that time")
    description:SetPoint("TOPLEFT", title.frame, "BOTTOMLEFT", 0, -2)

    local timeHint = "Enter times in seconds or m:ss. End must be after start."
    local function TimeEntry(label, x, width)
        local default, edited
        local entry = Components.CreateTextEntry(frame, label, function() return default end, nil, width, 22,
            nil, nil, nil, nil, timeHint, nil, nil, 76)
        entry:SetLocaleKey(label)
        entry:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -128)
        entry.editBox:SetMaxLetters(10)
        entry.editBox:HookScript("OnTextChanged", function(box, userInput)
            edited = userInput
        end)
        function entry:SetDefault(seconds, keepEdits)
            default = Clock(seconds)
            if keepEdits and edited then return end
            edited = false
            self:SetValue(default)
        end
        return entry
    end
    local first = TimeEntry("Start", 14, 194)
    local last = TimeEntry("End", 224, 186)
    local function RefreshRange(keepEdits)
        local from, to = NSI:GetPracticeRange(frame.encID, frame.difficultyID, frame.mode == "Raid")
        first:SetDefault(from or 0, keepEdits)
        last:SetDefault(to or 180, keepEdits)
    end

    local boss = Components.CreateDropdown(frame, "Boss", function()
        return NSI.UI.BossData.BuildBossDropdownOptions(function(value)
            if frame.encID == value then return end
            frame.encID = value
            RefreshRange()
        end, false)
    end, function()
        return NSI:Loc(NSI.BossNames[frame.encID] or "No Boss")
    end, 396, 22, nil, nil, 10, nil, true, 76)
    boss:SetLocaleKey("Boss")
    boss:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -68)

    local feedback = Components.CreateLabel(frame, "", 396, 42, nil, false, Style.text_color)
    feedback:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -248)
    local function RefreshHint()
        feedback:SetText(NSI:Loc(frame.mode == "Raid" and "Only raid leader and assists can start practice sessions" or timeHint))
    end

    local function Choice(label, key, choices, x, y, width, labelWidth)
        local function ChoiceLabel(choice)
            if key == "speed" then return string.format(NSI:Loc("%dx"), choice[1]) end
            return NSI:Loc(choice[2])
        end
        local function Options()
            local options = {}
            for index, choice in ipairs(choices) do
                local value = choice[1]
                options[index] = {
                    label = ChoiceLabel(choice), value = value,
                    onclick = function()
                        if key == "policy" then
                            NSI:SetRaidPracticePolicy(value)
                        elseif frame[key] ~= value then
                            frame[key] = value
                            if key == "difficultyID" or key == "mode" then RefreshRange(key == "mode") end
                            if key == "mode" then RefreshHint() end
                        end
                    end,
                }
            end
            return options
        end
        local function Selected()
            local current = key == "policy" and NSRT.Settings.RaidPractice or frame[key]
            for _, choice in ipairs(choices) do
                if choice[1] == current then return ChoiceLabel(choice) end
            end
        end
        local dropdown = Components.CreateDropdown(frame, label, Options, Selected, width, 22, nil, nil, nil, nil, nil, labelWidth)
        dropdown:SetLocaleKey(label)
        dropdown:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
        return dropdown
    end

    local difficulty
    if not NSI.ForeverEncounterAlertDifficulty then
        difficulty = Choice("Difficulty", "difficultyID", {{16, "Mythic"}, {15, "Heroic"}, {14, "Normal"}}, 14, 98, 194, 76)
    end
    local speed = Choice("Speed", "speed", speeds, difficulty and 224 or 14, 98, difficulty and 186 or 396, 76)
    local audience = Choice("Mode", "mode", {{"Solo", "Solo"}, {"Raid", "Raid"}}, 14, 158, 396, 76)
    CreateDisplayChecks(frame, 14, 188, 396, RefreshRange)
    frame.policy = Choice("Accept raid practice from", "policy",
        {{"Guild", "Guild"}, {"All", "Everyone"}, {"Off", "Off"}}, 14, 218, 396, 200)

    local start = Components.CreateLocalizedButton(frame, "Start Practice", function()
        if not frame.encID or frame.encID == 0 then
            feedback:SetText(NSI:Loc("Select a boss first."))
            return
        end
        local from, to = ParseTime(first:GetValue()), ParseTime(last:GetValue())
        if not from or not to or to <= from then
            feedback:SetText(NSI:Loc(timeHint))
            return
        end
        local success, reason = NSI:StartPractice(frame.encID, frame.difficultyID, from, to, frame.speed, frame.mode == "Raid")
        if success then
            frame:Hide()
        else
            feedback:SetText(reason or NSI:Loc("Finish combat, countdowns and other previews before starting practice."))
        end
    end, 192, 26)
    start:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 14)
    local cancel = Components.CreateLocalizedButton(frame, "Cancel", function() frame:Hide() end, 192, 26)
    cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 14)
    frame:SetScript("OnShow", function()
        frame.mode = "Solo"
        RefreshDisplayChecks()
        RefreshRange()
        boss:Refresh()
        if difficulty then difficulty:Refresh() end
        speed:Refresh()
        audience:Refresh()
        frame.policy:Refresh()
        RefreshHint()
    end)
    return frame
end

function Parts.OpenPractice(parent, encID, difficultyID)
    setup = setup or CreateSetup(parent)
    if setup:IsShown() then setup:Hide() return end
    if setup:GetParent() ~= parent then
        setup:ClearAllPoints()
        setup:SetParent(parent)
        setup:SetPoint("CENTER", parent, "CENTER")
    end
    setup.encID = encID
    setup.difficultyID = NSI.ForeverEncounterAlertDifficulty or difficultyID
    setup:Show()
end

local statusContentWidth = 506
local function CreateStatusFrame(checkY)
    local status = NSI.UI.Pixel.CreateBoxFrame("Frame", nil, UIParent)
    NSI.UI.Pixel.PixelSpace(status, 1)
    status:SetSize(statusContentWidth + 20, 100)
    status:SetPoint("TOP", UIParent, "TOP", 0, -18)
    status:SetFrameStrata("DIALOG")
    Components.StyleRow(status, Style.surface_panel)
    CreateDisplayChecks(status, 10, checkY, statusContentWidth)
    return status
end

local function CreateHostStatus()
    local status = CreateStatusFrame(47)
    local boss = Components.CreateLabel(status, "", 326, 18, nil, true)
    boss:SetPoint("TOPLEFT", status, "TOPLEFT", 10, -6)
    boss.label:SetWordWrap(false)
    local clock = Components.CreateLabel(status, "", 256, 18, nil, false, Style.text_color)
    clock:SetPoint("TOPLEFT", boss.frame, "BOTTOMLEFT", 0, -2)
    clock.label:SetWordWrap(false)
    local active
    local generation = 0
    local function CanControl(preview)
        return preview and preview == active and preview == NSI.EncounterPreview
            and preview.practice == NSI.Practice and NSI.Practice and NSI.Practice.host
    end
    local speedDD = Components.CreateDropdown(status, nil, function()
        -- Kit caches dropdown rows. Keep only the generation in stale callbacks.
        local opened = generation
        local options = {}
        for index, choice in ipairs(speeds) do
            local value = choice[1]
            options[index] = {
                label = string.format(NSI:Loc("%dx"), value), value = value,
                onclick = function()
                    if opened ~= generation or not CanControl(active) or value == active.speed then return end
                    NSI:SetEncounterPreviewSpeed(value)
                end,
            }
        end
        return options
    end, function()
        return string.format(NSI:Loc("%dx"), active and active.speed or 1)
    end, 60, 18, nil, "Speed")
    speedDD:SetPoint("LEFT", clock.frame, "RIGHT", 8, 0)
    local stop = Components.CreateLocalizedButton(status, "Stop", function()
        if CanControl(active) then NSI:StopPractice() end
    end, 80, 22, nil, nil, "small")
    stop:SetPoint("TOPRIGHT", status, "TOPRIGHT", -8, -14)
    local pause = Components.CreateLocalizedButton(status, "Pause", function()
        if CanControl(active) then NSI:SetEncounterPreviewPaused(not active.pausedAt) end
    end, 88, 22, nil, nil, "small")
    pause:SetPoint("RIGHT", stop.frame, "LEFT", -6, 0)

    local dragging, editing
    local hint = "Enter m:ss or seconds and press Enter to jump."
    local entry = Components.CreateTextEntry(status, nil, nil, nil, 74, 22, nil, nil, nil, nil, hint)
    entry:SetPoint("BOTTOMRIGHT", status, "BOTTOMRIGHT", -8, 6)
    local edit = entry.editBox
    edit:SetJustifyH("CENTER")
    edit:SetMaxLetters(16)
    edit:HookScript("OnEditFocusGained", function()
        editing = active
        edit:SetText("")
    end)
    edit:HookScript("OnEditFocusLost", function()
        editing = nil
        edit:SetText(NSI:Loc("Jump to"))
    end)
    edit:SetScript("OnEnterPressed", function()
        if not CanControl(editing) then return end
        local target = ParseTime(edit:GetText(), true)
        if not target then
            NSI:Print(NSI:Loc(hint), "warn")
            edit:HighlightText()
            return
        end
        edit:ClearFocus()
        NSI:SeekEncounterPreview(target)
    end)

    local width = statusContentWidth - 80
    local bar = Components.CreateProgressBar(status, width, 14)
    bar:SetPoint("RIGHT", entry.frame, "LEFT", -8, 0)
    local track = bar.frame
    local thumb = track:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(4, 18)
    thumb:SetColorTexture(unpack(Style.text_color))
    local function CursorTime(preview)
        local x = GetCursorPosition() / track:GetEffectiveScale() - track:GetLeft()
        return preview.first + (preview.duration - preview.first) * math.max(0, math.min(1, x / width))
    end
    local function CommitDrag()
        local preview = dragging
        dragging = nil
        if not CanControl(preview) then return end
        edit:SetText(NSI:Loc("Jump to"))
        NSI:SeekEncounterPreview(CursorTime(preview))
    end
    track:EnableMouse(true)
    track:SetScript("OnMouseDown", function(frame, button)
        if button ~= "LeftButton" then return end
        edit:ClearFocus()
        dragging = active
    end)
    track:SetScript("OnMouseUp", function(frame, button)
        if button == "LeftButton" then CommitDrag() end
    end)
    status:HookScript("OnHide", function()
        generation = generation + 1
        dragging, editing = nil, nil
        edit:ClearFocus()
        edit:SetText(NSI:Loc("Jump to"))
    end)

    function status:SetPreview(preview)
        if active then self:Hide() end
        active = preview
        if not preview then
            self:SetScript("OnUpdate", nil)
            return
        end
        local duration = Clock(math.ceil(preview.duration))
        local pixelsPerSecond = width / (preview.duration - preview.first)
        local lastSecond, lastPhase, lastPixel, lastTarget, lastPaused
        local function UpdateClock()
            local paused = preview.pausedAt ~= nil
            if paused ~= lastPaused then
                lastPaused = paused
                pause:SetLocaleKey(paused and "Resume" or "Pause")
            end
            local elapsed = preview.pausedAt or (GetTime() - preview.startTime) * preview.speed
            local position = elapsed
            if dragging == preview then
                if not IsMouseButtonDown("LeftButton") then CommitDrag() return end
                position = CursorTime(preview)
                local target = math.floor(position)
                if target ~= lastTarget then
                    edit:SetText(Clock(target))
                    lastTarget = target
                end
            else
                lastTarget = nil
            end
            local pixel = math.floor((position - preview.first) * pixelsPerSecond + 0.5)
            if pixel ~= lastPixel then
                bar:SetFraction(pixel / width, true)
                thumb:SetPoint("CENTER", track, "LEFT", pixel, 0)
                lastPixel = pixel
            end
            local second = math.floor(elapsed)
            if second == lastSecond and preview.phase == lastPhase then return end
            lastSecond, lastPhase = second, preview.phase
            clock:SetText(string.format(NSI:Loc("Phase %s    %s / %s"),
                Parts.Helpers.FormatPhaseValue(preview.phase), Clock(second), duration))
        end
        local mode = NSI:Loc(preview.practice.raid and "Raid" or "Solo")
        local name = NSI:Loc(NSI.BossNames[preview.encID] or tostring(preview.encID))
        boss:SetText(NSI:Loc("Practice") .. "  ·  " .. mode .. "  ·  " .. name)
        speedDD:Refresh()
        edit:SetText(NSI:Loc("Jump to"))
        UpdateClock()
        self:SetScript("OnUpdate", UpdateClock)
        self:Show()
    end
    return status
end

function NSI:ShowPracticeStatus(session)
    if self.Practice ~= session then return end
    local preview = self.EncounterPreview
    if preview and preview.practice ~= session then return end
    RefreshDisplayChecks()
    if Parts.SetPracticeActive then Parts.SetPracticeActive(true) end
    if preview and session.host then
        if status then
            status:SetScript("OnUpdate", nil)
            status:Hide()
        end
        hostStatus = hostStatus or CreateHostStatus()
        hostStatus:SetPreview(preview)
        return
    end
    if not status then
        status = CreateStatusFrame(67)
        status.boss = Components.CreateLabel(status, "", 326, 20, nil, true)
        status.boss:SetPoint("TOPLEFT", status, "TOPLEFT", 10, -6)
        status.boss.label:SetWordWrap(false)
        status.source = Components.CreateLabel(status, "", 326, 18)
        status.source:SetPoint("TOPLEFT", status.boss.frame, "BOTTOMLEFT", 0, -2)
        status.source.label:SetWordWrap(false)
        status.clock = Components.CreateLabel(status, "", 326, 20, nil, false, Style.text_color)
        status.clock:SetPoint("TOPLEFT", status.source.frame, "BOTTOMLEFT", 0, 0)
        status.bar = Components.CreateProgressBar(status, statusContentWidth, 5)
        status.bar:SetPoint("BOTTOMLEFT", status, "BOTTOMLEFT", 10, 5)
        status.stop = Components.CreateLocalizedButton(status, "Leave", function()
            NSI:StopPractice()
        end, 172, 26)
        status.disable = Components.CreateLocalizedButton(status, "Disable raid practice", function()
            NSI:SetRaidPracticePolicy("Off")
            if setup then setup.policy:Refresh() end
        end, 172, 26, nil, nil, "small")
        status.disable:SetPoint("TOP", status.stop.frame, "BOTTOM", 0, -6)
    end
    if setup and not session.host then setup:Hide() end
    local boss = self:Loc(self.BossNames[session.encID] or tostring(session.encID))
    local difficulty = session.difficultyID == 14 and "Normal" or self.DifficultyNames[session.difficultyID]
    status.boss:SetText(boss .. (difficulty and "  ·  " .. self:Loc(difficulty) or ""))
    local source = session.raid and (self:Loc("Raid") .. "  ·  " .. (session.sender or UnitName("player"))) or self:Loc("Solo")
    status.stop:SetLocaleKey(session.host and "Stop" or "Leave")
    status.disable.frame:SetShown(not session.host)
    status.stop:SetPoint("TOPRIGHT", status, "TOPRIGHT", -10, session.host and -23 or -6)
    local finish = Clock(session.last)
    local previous, pixel, lastSpeed, lastPaused
    local function Update()
        local speed = preview and preview.speed or session.speed
        if speed ~= lastSpeed then
            lastSpeed = speed
            status.source:SetText(self:Loc("Practice") .. "  ·  " .. string.format(self:Loc("%dx"), speed) .. "  ·  " .. source)
        end
        if not preview then
            local remaining = math.max(0, math.ceil(session.startsAt - GetTime()))
            if previous == remaining then return end
            previous = remaining
            status.clock:SetText(string.format(self:Loc("Starts in %ds"), remaining))
            return
        end
        local now = preview.pausedAt or math.max(preview.first, math.min(preview.duration, (GetTime() - preview.startTime) * speed))
        local progress = math.floor(statusContentWidth * (now - preview.first) / (preview.duration - preview.first))
        if progress ~= pixel then
            pixel = progress
            status.bar:SetFraction(progress / statusContentWidth, true)
        end
        local second = math.floor(now)
        local paused = preview.pausedAt ~= nil
        if previous == second and lastPaused == paused then return end
        previous, lastPaused = second, paused
        status.clock:SetText((paused and self:Loc("Paused") .. "  " or "") .. Clock(second) .. " / " .. finish)
    end
    if not preview then status.bar:SetFraction(0, true) end
    Update()
    status:SetScript("OnUpdate", Update)
    status:Show()
end

function NSI:HidePracticeStatus()
    RefreshDisplayChecks()
    if hostStatus then hostStatus:SetPreview(nil) end
    if status then
        status:SetScript("OnUpdate", nil)
        status:Hide()
    end
    if Parts.SetPracticeActive then Parts.SetPracticeActive(false) end
end
