-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

local RaidMarkers = {
    star = 1, circle = 2, diamond = 3, triangle = 4,
    moon = 5, square = 6, cross = 7, skull = 8,
}

local function RaidMarkerIcon(token)
    local id = RaidMarkers[token] or token:match("^rt(%d)$")
    if id then return "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_"..id..":0|t" end
end

local function ReplaceRaidMarkers(text)
    if not text:find("{", 1, true) then return text end
    return (text:gsub("{(%a*%d*)}", RaidMarkerIcon))
end

function NSI:FormatReminderText(text)
    if issecretvalue(text) or not text then return text, text end
    if text:find("||", 1, true) then
        text = text:gsub("||c(%x%x%x%x%x%x%x%x)", "|c%1"):gsub("||r", "|r"):gsub("||T", "|T"):gsub("||t", "|t")
    end
    return ReplaceRaidMarkers(text), text
end

local function GetReminderInput(self, practiceEncounter)
    local str = ""
    local useTimeline = self:IsUsingTLReminders()
    -- self:IsUsingTLReminders() makes it process the note but then stops the display at a later point. This allows still displaying the note.
    if (NSRT.ReminderSettings.enabled or useTimeline) and self.Reminder then str = self.Reminder end
    if NSRT.ReminderSettings.MRTNote or (useTimeline and LiquidRemindersSaved.settings.timeline.mrtNote) then
        local note = VMRT and VMRT.Note and VMRT.Note.Text1 or ""
        note = strtrim(note)
        str = (note == "" and str) or (str ~= "" and note.."\n"..str) or note
        local persnote = VMRT and VMRT.Note and VMRT.Note.SelfText or ""
        persnote = strtrim(persnote)
        str = (persnote == "" and str) or (str ~= "" and persnote.."\n"..str) or persnote
    end
    if NSRT.ReminderSettings.PersNote or useTimeline then
        local note = self.PersonalReminder or ""
        if practiceEncounter then
            local spec = NSRT.PersonalReminderSpecs[self.LoadedPersonalReminder]
            if tonumber(note:match("EncounterID:(%d+)")) ~= practiceEncounter or (spec and spec ~= self:GetMySpecID()) then
                -- Resolve the pull assignment without switching the live note or its saved selection.
                local name = self:GetPersonalReminderForEncounter(practiceEncounter)
                note = NSRT.PersonalReminders[name] or ""
            end
        end
        str = (note == "" and str) or (str ~= "" and note.."\n"..str) or note
    end
    if str == "" then return end

    local spec = self:GetMySpecID()
    local role = strlower(UnitGroupRolesAssigned("player"))
    local classID = select(3, UnitClass("player"))
    local position = (self.meleetable[spec] or role == "tank") and "melee" or "ranged"
    local playerTags = {
        [strlower(NSAPI:GetName("player", "GlobalNickNames"))] = true,
        [strlower(UnitName("player"))] = true,
        [role] = true,
        [position] = true,
        ["group"..(self:GetSubGroup("player") or 1)] = true,
    }
    if spec then playerTags[tostring(spec)] = true end
    if classID then playerTags[tostring(classID)] = true end

    local function TagMatchesPlayer(tag, requireTag)
        if not tag or tag == "" then return not requireTag end
        tag = strlower(tag)
        if tag == "everyone" and not NSRT.ReminderSettings.IgnoreEveryone then return true end
        if not tag:find("%s") then return playerTags[tag] end
        for name in tag:gmatch("%S+") do
            if playerTags[name] then return true end
        end
        return false
    end

    if str:sub(-1) ~= "\n" then str = str.."\n" end
    return str, TagMatchesPlayer
end

local function ReminderLine(line, encID)
    if line:find("EncounterID:", 1, true) then
        local id = line:match("EncounterID:(%d+)")
        return tonumber(id), id ~= nil
    elseif line:match("^Name:[^;]+") then
        return 0, true
    end
    return encID, false, line:match("tag:([^;]+)"), line:match("time:(%-?%d*%.?%d+)"), line:match("spellid:(%d+)")
end

function NSI:GetAssignedReminderSpells()
    local str, TagMatchesPlayer = GetReminderInput(self)
    if not str or not str:find("spellid:", 1, true) then return end
    local encID, firstline, tag, time, spellID = 0
    local spells = {}
    for line in str:gmatch('([^\n]*)\n') do
        encID, firstline, tag, time, spellID = ReminderLine(line, encID)
        if encID and encID ~= 0 and not firstline and spellID and time and tag
            and not line:match("assign:([^;]+)") and TagMatchesPlayer(tag) then
            spells[tonumber(spellID)] = true
        end
    end
    return spells
end

local function ReminderFields(self, line, time, text, spellID)
    local seconds = tonumber(time)
    local phase = line:match("ph:(%d*%.?%d+)")
    local duration = line:match("dur:(%d*%.?%d+)")
    local sound = line:match("sound:([^;]+)")
    local rawSound = sound
    if sound then
        local soundPath = self.LSM:Fetch("sound", rawSound)
        if ((not soundPath) or soundPath == 1) then
            local cleanSound = sound:gsub("|c%x%x%x%x%x%x%x%x", "")
                                    :gsub("|r", "")
                                    :match("^[%s|]*(.-)[%s|]*$")
            sound = cleanSound
        end
    end
    return {
        time = seconds, phase = seconds < 0 and 1 or tonumber(phase) or 1,
        text = text, spellID = spellID, dur = tonumber(duration),
        DisplayType = line:match("DisplayType:([^;]+)"),
        TTS = line:match("TTS:([^;]+)"),
        TTSTimer = line:match("TTSTimer:(%d*%.?%d+)"),
        countdown = line:match("countdown:(%d+)"),
        glowunit = line:match("glowunit:([^;]+)"),
        textColors = line:match("colors:([^;]+)"),
        sound = sound,
    }, phase, rawSound
end

function NSI:GetPracticeReminders(target, includeAll)
    local reminders = {}
    local str, TagMatchesPlayer = GetReminderInput(self, target)
    if not str then return reminders end
    local encID, firstline, tag, time, spellID = 0
    local added = {}
    for line in str:gmatch('([^\n]*)\n') do
        encID, firstline, tag, time, spellID = ReminderLine(line, encID)
        if encID == target and not firstline and time and tag and not line:match("assign:([^;]+)")
            and (includeAll or NSRT.ReminderSettings.ShowAllReminders or TagMatchesPlayer(tag)) then
            local text = line:match("text:([^;]+)")
            if text or spellID then
                local info = ReminderFields(self, line, time, text, spellID)
                local key = info.phase..time..tag..(text or spellID)
                if not added[key] then
                    added[key] = true
                    info.practiceReminder = true
                    reminders[#reminders+1] = info
                end
            end
        end
    end
    return reminders
end

local function NoteTime(seconds)
    return string.format("%d:%02d ", math.floor(seconds / 60), math.floor(seconds % 60))
end

local function InsertSpellIcon(line, pattern, spellID)
    local icon = C_Spell.GetSpellTexture(tonumber(spellID))
    if not icon then return line end
    return (line:gsub(pattern, "|T"..icon..":12:12:0:0:64:64:4:60:4:60|t "))
end

local function NoteName(names, name)
    if not names[name] then names[name] = NSAPI:Shorten(NSAPI:GetChar(name, true), 12, false, "GlobalNickNames") end
    return names[name]
end

local function FormatTimedLine(line, info, time, tag, phase, rawSound, names)
    local bossSpellID = line:match("bossSpell:(%d+)")
    if phase then
        local phasePattern = phase:gsub("(%W)", "%%%1")
        line = line:gsub("ph:"..phasePattern, "")
    end
    local timePattern = info.time < 0 and ("time:%-"..time:sub(2)) or ("time:"..time)
    line = line:gsub(timePattern, (info.time < 0 and "-" or "")..NoteTime(math.abs(info.time)))
    if info.text then
        local first, last = line:find("text:"..info.text, 1, true)
        if first then line = line:sub(1, first-1).."- "..ReplaceRaidMarkers(info.text).." "..line:sub(last+1) end
    end
    if info.spellID then line = InsertSpellIcon(line, "spellid:%d+", info.spellID) end
    if bossSpellID then line = InsertSpellIcon(line, "bossSpell:%d+", bossSpellID) end
    if info.glowunit then line = line:gsub("glowunit:"..info.glowunit, "") end
    if info.countdown then line = line:gsub("countdown:"..info.countdown, "") end
    if info.TTS then line = line:gsub("TTS:"..info.TTS, "") end
    if info.TTSTimer then line = line:gsub("TTSTimer:%d*%.?%d+", "") end
    if info.sound then line = line:gsub("sound:"..rawSound, "") end
    if info.dur then line = line:gsub("dur:%d*%.?%d+", "") end
    if info.textColors then line = line:gsub("colors:"..info.textColors, "") end
    if info.DisplayType then line = line:gsub("DisplayType:"..info.DisplayType, "") end
    local tagNames = ""
    if not NSRT.ReminderSettings.HidePlayerNames then
        for name in tag:gmatch("%S+") do
            tagNames = tagNames..NoteName(names, name).." "
        end
        tagNames = strtrim(tagNames).." "
    end
    line = line:gsub("tag:([^;]+)", tagNames)
    return (line:gsub(";", ""))
end

local function SortNoteLines(a, b)
    if a.phase == b.phase then return a.time < b.time end
    return a.phase < b.phase
end

local function FormatNote(rows)
    if #rows == 0 then return "" end
    table.sort(rows, SortNoteLines)
    local phase
    for index, row in ipairs(rows) do
        if phase ~= row.phase then
            phase = row.phase
            rows[index] = NSI:Loc("Phase").." "..phase.."\n"..row.str
        else
            rows[index] = row.str
        end
    end
    rows[#rows+1] = ""
    return table.concat(rows, "\n")
end

local function FormatExtraLine(line, names)
    local words = {}
    line = NSI:FormatReminderText(line)
    for word in line:gmatch("%S+") do
        local prefix, core, suffix = word:match("^([%p]*)(.-)([%p]*)$")
        if core and #core >= 2 and #core <= 36 then
            word = prefix..NoteName(names, core)..suffix
        end
        words[#words+1] = word
    end
    return table.concat(words, " ")
end

function NSI:ProcessReminder()
    self.ProcessedReminder = {}
    self.PrePullReminders = {}
    self.DisplayedReminder = ""
    self.DisplayedPersonalReminder = ""
    self.DisplayedExtraReminder = ""
    self.ReadyCheckAssignments = {}
    self.ReadyCheckAssignmentMap = {}
    local str, TagMatchesPlayer = GetReminderInput(self)
    if str then
        local settings = NSRT.ReminderSettings
        local shared = settings.ReminderFrame.enabled
        local personal = settings.PersonalReminderFrame.enabled
        local sharedRows, personalRows, extraRows = {}, {}, {}
        local sharedKeys, personalKeys, names = {}, {}, {}

        local function AddTimedLine(encID, line, tag, time, spellID, text)
            local matches = TagMatchesPlayer(tag)
            local play = matches or settings.ShowAllReminders
            local show = spellID or not settings.OnlySpellReminders
            if not play and not (shared and show) then return end

            local info, phaseText, rawSound = ReminderFields(self, line, time, text, spellID)
            local key = encID..info.phase..time..tag..(text or spellID)
            local addPersonal = play and not personalKeys[key]
            local showShared = shared and show and not sharedKeys[key]
            local showPersonal = personal and show and matches and addPersonal
            if showShared or showPersonal then
                local display = FormatTimedLine(line, info, time, tag, phaseText, rawSound, names)
                local row = {str = display, time = info.time, phase = info.phase}
                if showShared then
                    sharedRows[#sharedRows+1] = row
                    sharedKeys[key] = true
                end
                if showPersonal then personalRows[#personalRows+1] = row end
            end
            if not addPersonal then return end
            personalKeys[key] = true
            info.encID = encID
            if info.time >= 0 then
                self:AddToReminder(info, true)
            else
                local prePull = self.PrePullReminders[encID] or {}
                self.PrePullReminders[encID] = prePull
                prePull[#prePull+1] = {
                    time = info.time, dur = info.dur, text = text, spellID = spellID,
                    DisplayType = info.DisplayType, textColors = info.textColors,
                    TTS = info.TTS, TTSTimer = info.TTSTimer, tag = tag, encID = encID,
                }
            end
        end

        local encID, firstline, tag, time, spellID = 0
        for line in str:gmatch('([^\n]*)\n') do
            encID, firstline, tag, time, spellID = ReminderLine(line, encID)
            local assignment = line:match("assign:([^;]+)")
            local text = time and tag and line:match("text:([^;]+)")
            if assignment then
                if TagMatchesPlayer(tag or line:match("tag:([^;]+)"), true) then
                    assignment = self:FormatReminderText(assignment)
                    assignment = strtrim(assignment)
                    if assignment ~= "" and not self.ReadyCheckAssignmentMap[assignment] then
                        self.ReadyCheckAssignments[#self.ReadyCheckAssignments+1] = assignment
                        self.ReadyCheckAssignmentMap[assignment] = true
                    end
                end
            elseif time and tag and (text or spellID) then
                if encID and encID ~= 0 and not firstline then
                    AddTimedLine(encID, line, tag, time, spellID, text)
                end
            elseif not firstline and not line:find("invitelist:", 1, true) then
                extraRows[#extraRows+1] = FormatExtraLine(line, names)
            end
        end
        if shared then self.DisplayedReminder = FormatNote(sharedRows) end
        if personal then self.DisplayedPersonalReminder = FormatNote(personalRows) end
        extraRows[#extraRows+1] = ""
        self.DisplayedExtraReminder = table.concat(extraRows, "\n"):gsub("^%s*\n+", "")
    end
    if self.TimelineWindow and self.TimelineWindow:IsShown() then
        self:RefreshTimelineForMode()
    end
end

function NSI:CountdownNoteFrame(frame)
    if not frame or not frame:IsShown() then return end
    local originalText = frame.OriginalText or frame.Text:GetText()
    if not originalText then return end
    local lines = frame.CountdownLines
    if frame.CountdownSourceText ~= originalText then
        local phasePattern = frame.CountdownPhasePattern
        if not phasePattern then
            phasePattern = NSI:Loc("Phase").." (%d*%.?%d+)"
            frame.CountdownPhasePattern = phasePattern
        end

        lines = {}
        local currentPhase = 100
        local sourceText = originalText:match('\n$') and originalText or originalText..'\n'
        for line in sourceText:gmatch('([^\n]*)\n') do
            local phaseText = line:match(phasePattern)
            local phase = phaseText and tonumber(phaseText) or currentPhase
            currentPhase = phase
            local sign, minutes, seconds = line:match("(%-?)(%d+):(%d%d)")
            local negativeTime = sign == "-"
            lines[#lines + 1] = {
                text = line,
                phase = phase,
                hasPhase = phaseText ~= nil,
                originalTime = minutes and seconds and (minutes * 60) + seconds,
                timePrefix = minutes and seconds and ((negativeTime and "%-" or "")..minutes..":"..seconds.." "),
                isPrePull = negativeTime,
            }
        end
        frame.CountdownLines = lines
        frame.CountdownSourceText = originalText
    end

    local now = GetTime()
    local passedTime = self.EncounterID and self.PhaseSwapTime and now - self.PhaseSwapTime or 0
    local pullRemaining = self.PrePullTimerEndTime and self.PrePullTimerEndTime - now
    local currentPhase = self.EncounterID and self.Phase or 1
    local visibleLines = {}
    for _, entry in ipairs(lines) do
        if entry.phase >= currentPhase then
            local remaining
            if entry.isPrePull then
                if pullRemaining then remaining = pullRemaining - entry.originalTime end
            elseif entry.phase == currentPhase and not entry.hasPhase and entry.originalTime then
                remaining = entry.originalTime - passedTime
            end
            if not remaining or remaining > 0 then
                local line = entry.text
                if remaining then line = line:gsub(entry.timePrefix, NoteTime(remaining)) end
                visibleLines[#visibleLines+1] = line
            end
        end
    end
    visibleLines[#visibleLines+1] = ""
    local newText = table.concat(visibleLines, "\n")
    if frame.CountdownDisplayedText ~= newText then
        frame.Text:SetText(newText)
        frame.CountdownDisplayedText = newText
    end
end

local function UpdateNoteCountdown()
    NSI:CountdownNoteFrame(NSI.ReminderFrame)
    NSI:CountdownNoteFrame(NSI.PersonalReminderFrame)
end

function NSI:StopNoteCountdown(restore)
    if not self.NoteCountdownTimer then return end
    self.NoteCountdownTimer:Cancel()
    self.NoteCountdownTimer = nil
    if restore then UpdateNoteCountdown() end
end

function NSI:StartNoteCountdown()
    self:StopNoteCountdown()
    if not NSRT.ReminderSettings.NoteCountdown then return end
    if (self.ReminderFrame and self.ReminderFrame:IsShown()) or (self.PersonalReminderFrame and self.PersonalReminderFrame:IsShown()) then
        self.NoteCountdownTimer = C_Timer.NewTicker(1, UpdateNoteCountdown)
    end
end
