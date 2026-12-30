-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local NSI = _G.NorthernSkyRaidTools
local timeTolerance = 0.00001
local kethrezarReplacements = {
    Lines = "LinesTargeted",
    FirstTankSoak = "SlamDirection",
    SecondTankSoak = "SlamDirection",
    TankSoak = "SlamDirection",
}

local function MatchesLoad(alert, encID, difficultyID, includeAll)
    if not alert.enabled then return false end
    local difficulties = alert.loadConditions and alert.loadConditions.Difficulties
    if difficulties and next(difficulties) then
        local selected = difficultyID
        if selected == NSI.ForeverEncounterAlertDifficulty then selected = NSI:GetRaidDifficulty() end
        if not selected or not (difficulties[selected] or difficulties[tostring(selected)]) then return false end
    end
    if includeAll then
        local encounters = alert.loadConditions and alert.loadConditions.EncounterIDs
        return not encounters or not next(encounters) or encounters[encID] or encounters[tostring(encID)]
    end
    return NSI:EvaluateLoad(alert, false, true, encID)
end

local function BuildPreview(encID, difficultyID, speed, practice)
    local alerts = NSI:GetEncounterAlertsForDifficulty(encID, difficultyID) or {}
    local rangeOnly = practice.rangeOnly
    local includeAll = rangeOnly and practice.raid
    local loaded = {}
    for key, alert in pairs(alerts) do
        if type(alert) == "table" and MatchesLoad(alert, encID, difficultyID, includeAll) then loaded[key] = alert end
    end
    local getTimings = NSI.EncounterPreviewTimings and NSI.EncounterPreviewTimings[encID]
    local estimates = getTimings and getTimings(difficultyID, loaded)
    local raid = practice.raid
    local difficulty = NSI.DifficultyNames[difficultyID]
    local phaseEstimates = estimates
    if difficultyID == 14 then
        difficulty = "Heroic"
        if not estimates and getTimings then phaseEstimates = getTimings(15, loaded) end
    end
    local timeline
    if raid then
        -- Use shared phase anchors regardless of the player's zone, timeline edits or assigned cues.
        local timelines = NSI.BossTimelines[encID]
        timeline = timelines and (timelines[difficulty] or timelines.Mythic or timelines.Heroic)
    else
        timeline = NSI:GetBossTimeline(encID, difficulty)
    end
    local phases, starts = {[1] = {}}, {[1] = 0}
    for phase, entry in pairs(timeline and timeline.phases or {}) do
        phases[phase] = {}
        starts[phase] = raid and entry.start or NSI:GetPhaseStart(encID, phase, difficulty)
    end
    for phase, start in pairs(phaseEstimates and phaseEstimates.phases or {}) do
        phases[phase] = {}
        starts[phase] = start
    end

    local queue, samples, alertKeys = {}, {}, {}
    local first, finish, count = 0, 0, 0
    local lastSlamRight
    local replacementEvents = encID == 3541 and {LinesTargeted = {}, SlamDirection = {}}
    local function Add(alert, phase, impact, duration, occurrence)
        samples[alert] = nil
        local key = alertKeys[alert]
        local getSafe = estimates and estimates.getSafeStarts and key == "GetSafe"
        local at = impact - duration
        -- Subtracting a duration can put a phase opener just before its own phase change.
        if getSafe or (phase > 1 and starts[phase] and at < starts[phase]) then
            at = starts[phase]
            duration = impact - at
        end
        if rangeOnly then
            local sticky = alert.sticky or NSI:ResolveReminderDisplay(alert).Sticky
            first = math.min(first, at)
            finish = math.max(finish, impact + sticky)
            return
        end

        count = count + 1
        local data = {}
        for key, value in pairs(alert) do data[key] = value end
        data.internalID = key
        data.practiceDisplay = alert.practiceReminder and "PracticeReminders" or "PracticeAlerts"
        if (not data.text or data.text == "") and (data.Preview or data.customPreview or not data.spellID) then
            data.text = data.name or data.internalID
        end
        data.encID, data.phase, data.id = encID, phase, count
        data.isConditional, data.phaseTimers = nil, nil
        data.IsAlert, data.isAnchorPreview, data.previewSpeed = not alert.practiceReminder, true, speed
        local waiting
        if getSafe then
            data.countdown = false
            waiting = estimates.getSafeStarts[occurrence]
        elseif estimates and encID == 3541 and key == "SlamDirection" then
            local secondOfPair = difficultyID == 16 and phase == 1 and occurrence % 2 == 0
            if secondOfPair then
                lastSlamRight = not lastSlamRight
            elseif raid then
                -- Everyone rehearses the same direction before applying their own opposite-side option.
                lastSlamRight = (practice.stamp + math.floor(impact * 10)) % 2 == 0
            else
                lastSlamRight = math.random(2) == 1
            end
            local right = lastSlamRight
            if alert.ShowOppositeDirection then right = not right end
            data.text = NSI:Loc(right and "Right" or "Left")
            data.TTS = alert.DirectionTTS ~= false
            if phase == 2 then data.spellID = 1309589 end
            -- A simulated direction call replaces the generic slam. The second call waits for the first impact.
            duration = phase == 2 and 5.5 or 3.5
            at = impact - duration
            data.TTSTimer = duration
            if secondOfPair then
                data.TTSTimer = impact - estimates.alerts.SlamDirection[occurrence-1] - 0.25
                data.countdown = false
            end
        end
        data.time = duration
        if not data.practiceReminder then data.dur = duration end
        local info = NSI:PrepareReminder(data)
        if waiting then queue[#queue+1] = {at = waiting, ends = at, info = info, waiting = true} end
        local event = {at = at, ends = impact + info.sticky, info = info, resume = waiting ~= nil}
        queue[#queue+1] = event
        if replacementEvents then
            -- Estimated calls are queued before regular timers. Match their impacts despite fractional phase offsets.
            local hit = math.floor(impact * 1000 + 0.5)
            local calls = replacementEvents[kethrezarReplacements[data.internalID]]
            if replacementEvents[data.internalID] then
                replacementEvents[data.internalID][hit] = event
            elseif calls and calls[hit] then
                event.replacement = calls[hit]
                calls[hit].replaces = info
            end
        end
        if info.countdown then
            -- Keep every spoken number in the cancellable preview instead of starting a real-time countdown.
            local seconds = math.floor(math.min(info.countdown, duration, 1860, impact - practice.first))
            local minimum = math.max(1, math.ceil(impact - practice.last - 0.25))
            for number = seconds, minimum, -1 do
                queue[#queue+1] = {at = math.max(at, impact - number - 0.25), number = number, info = info}
            end
            info.countdown = nil
        end
    end

    for key, alert in pairs(alerts) do
        if loaded[key] then
            alertKeys[alert] = key
            local duration = tonumber(alert.dur) or (alert.spellID and NSRT.ReminderSettings.SpellDuration or NSRT.ReminderSettings.TextDuration)
            local impacts = estimates and estimates.alerts[key]
            if impacts then
                for index, impact in ipairs(impacts) do
                    local phase = 1
                    for candidate, start in pairs(starts) do
                        if start <= impact and candidate > phase then phase = candidate end
                    end
                    Add(alert, phase, impact, duration, index)
                end
            else
                -- Untimed built-in widgets use their own single-alert previews.
                if not raid and not alert.ReloeReminder then samples[alert] = duration end
                local function Collect(phase, times)
                    phase = tonumber(phase) or 1
                    phases[phase] = phases[phase] or {}
                    local bucket = phases[phase]
                    for index, time in ipairs(times or {}) do
                        if time > 0 or (phase == 1 and time < 0) then
                            bucket[#bucket+1] = {alert = alert, time = time, duration = duration}
                        end
                    end
                end
                if alert.phaseTimers then
                    for phase, times in pairs(alert.phaseTimers) do Collect(phase, times) end
                elseif type(alert.phase) == "table" then
                    for index, phase in ipairs(alert.phase) do Collect(phase, alert.timers) end
                else
                    Collect(alert.phase, alert.timers)
                end
            end
        end
    end

    for index, note in ipairs(NSI:GetPracticeReminders(encID, includeAll)) do
        local duration = note.dur or (note.spellID and NSRT.ReminderSettings.SpellDuration or NSRT.ReminderSettings.TextDuration)
        phases[note.phase] = phases[note.phase] or {}
        local bucket = phases[note.phase]
        bucket[#bucket+1] = {alert = note, time = note.time, duration = duration}
    end
    local order = NSI:GetSortedPhaseKeys(phases)
    if raid then
        -- Interpolate missing phases between known starts. Without a later anchor estimate two minutes per phase.
        local previous = 1
        for index, phase in ipairs(order) do
            if starts[phase] then
                previous = phase
            else
                local interval = 120
                for later = index + 1, #order do
                    local following = order[later]
                    if starts[following] then
                        interval = (starts[following] - starts[previous]) / (following - previous)
                        break
                    end
                end
                starts[phase] = starts[previous] + (phase - previous) * interval
            end
        end
    else
        -- Estimate missing solo phases from the initial selection. Live toggles keep the same clock.
        local last = 0
        local display = practice.display or NSRT.Settings
        for index, phase in ipairs(order) do
            starts[phase] = starts[phase] or last + 2
            last = starts[phase]
            for row, item in ipairs(phases[phase]) do
                local key = item.alert.practiceReminder and "PracticeReminders" or "PracticeAlerts"
                if display[key] ~= false then last = math.max(last, starts[phase] + item.time) end
            end
        end
    end
    for index, phase in ipairs(order) do
        local start = starts[phase]
        local nextStart = starts[order[index+1]]
        if not rangeOnly and (not nextStart or start < nextStart) then queue[#queue+1] = {at = start, phase = phase} end
        for row, item in ipairs(phases[phase]) do
            local impact = start + item.time
            local duration = item.time > 0 and math.min(item.duration, item.time) or item.duration
            if not nextStart or impact - duration < nextStart then
                Add(item.alert, phase, impact, duration, row)
            end
        end
    end
    -- Solo practice can sample custom alerts that have no usable timer.
    local untimed = {}
    for alert in pairs(samples) do untimed[#untimed+1] = alert end
    table.sort(untimed, function(a, b) return tostring(alertKeys[a]) < tostring(alertKeys[b]) end)
    local sampleStart = 0
    for index, alert in ipairs(untimed) do
        local duration = samples[alert]
        local phase = tonumber(NSI:GetPrimaryPhase(alert.phase)) or 1
        sampleStart = math.max(sampleStart, starts[phase] or 0)
        Add(alert, phase, sampleStart + duration, duration, index)
        sampleStart = sampleStart + duration + 1
    end
    if rangeOnly then
        finish = math.max(finish, timeline and timeline.duration or 0)
        if finish <= 0 and first == 0 then return end
        return math.max(-60, math.floor(first)), math.min(1800, math.ceil(finish))
    end
    if count == 0 and not raid then return end
    table.sort(queue, function(a, b)
        if a.at ~= b.at then return a.at < b.at end
        if a.phase or b.phase then return (a.phase or math.huge) < (b.phase or math.huge) end
        if a.info ~= b.info then return a.info.id < b.info.id end
        return (a.number or math.huge) > (b.number or math.huge)
    end)
    return {queue = queue, encID = encID, difficultyID = difficultyID, speed = speed, phase = 1,
        first = practice.first, duration = practice.last, practice = practice, frames = {}, index = 1}
end

function NSI:GetPracticeRange(encID, difficultyID, raid)
    if not encID or not self.BossNames[encID] then return end
    return BuildPreview(encID, difficultyID, 1, {raid = raid, rangeOnly = true})
end

local function HideDisplays(preview, key)
    for index, frame in ipairs(NSI.UnitIcon or {}) do
        if preview.frames[frame.info] and (not key or frame.info.practiceDisplay == key) then frame:Hide() end
    end
    for info, frame in pairs(preview.frames) do
        if not key or info.practiceDisplay == key then
            if frame.info == info then frame:Hide() end
            NSI.GlowStarted["enc"..info.encID.."ph"..info.phase.."id"..info.id] = nil
            preview.frames[info] = nil
        end
    end
end

function NSI:StopEncounterPreview()
    local preview = self.EncounterPreview
    if not preview then return end
    self.EncounterPreview = nil
    if preview.timer then preview.timer:Cancel() end
    HideDisplays(preview)
end

local function PlayEvent(preview, event, offset)
    local info = event.info
    if not preview.practice.display[info.practiceDisplay] then return end
    local alerts
    if not info.practiceReminder then
        alerts = NSI:GetEncounterAlertsForDifficulty(preview.encID, preview.difficultyID)
        local alert = alerts and alerts[info.internalID]
        if not alert or not MatchesLoad(alert, preview.encID, preview.difficultyID) then return end
    end
    if event.number then
        local frame = preview.frames[info]
        if frame and frame.info == info and frame:IsShown() then NSAPI:TTS(event.number) end
    else
        -- Queue times stay in encounter seconds. Convert to wall time at the current playback speed.
        info.previewSpeed = preview.speed
        info.dur = info.time / preview.speed
        if event.waiting then
            info.dur, info.sticky, info.HideTimer = 0, math.huge, true
            info.phase = preview.phase
        elseif event.resume then
            info.sticky, info.HideTimer = 0, false
            info.phase = preview.phase
        elseif event.replaces then
            local frame = preview.frames[event.replaces]
            if frame and frame.info == event.replaces then frame:Hide() end
        elseif event.replacement and event.replacement.at <= event.at + (offset or 0) + timeTolerance then
            -- A replaced generic alert stays hidden even if its sticky time outlasts the call.
            local replacement = alerts[event.replacement.info.internalID]
            if replacement and MatchesLoad(replacement, preview.encID, preview.difficultyID) then return end
        end
        -- Reuse the original duration for bar ticks and cooldown sweeps, even halfway through an alert.
        info.totalDuration, info.expires = nil, nil
        if offset then
            local remaining = info.time - offset
            if not event.waiting then
                info.totalDuration = info.dur
                info.expires = GetTime() + remaining / preview.speed
            end
            info.SoundPlayed = event.waiting or event.resume or remaining < info.TTSTimer + 0.25 - timeTolerance
        elseif event.resume then
            info.SoundPlayed = true
        end
        local frame = NSI:DisplayReminder(info, true, event.resume or offset ~= nil)
        if frame and event.waiting then frame:SetScript("OnUpdate", nil) end
        if frame and offset and not event.waiting then NSI:UpdateReminderDisplay(info, frame) end
        preview.frames[info] = frame
    end
end

local function PauseFrame(frame)
    if not frame:IsShown() then return end
    local update = frame:GetScript("OnUpdate")
    if not update then return end
    frame.practiceUpdate = update
    frame:SetScript("OnUpdate", nil)
    local info = frame.info
    if frame.Swipe and (info.DisplayType == "Circle" or not info.HideSwipe) then frame.Swipe:Pause() end
    -- Keep cancelled timers in the reminder's table so resume can reschedule only pending audio.
    local timers = NSI.ReminderSoundTimers[info]
    if timers then
        for key, timer in pairs(timers) do timer:Cancel() end
    end
end

local function PauseDisplays(preview, position)
    if preview.timer then preview.timer:Cancel() end
    preview.timer = nil
    preview.pausedAt = position
    for info, frame in pairs(preview.frames) do
        if frame.info == info then PauseFrame(frame) end
    end
    for index, frame in ipairs(NSI.UnitIcon or {}) do
        if preview.frames[frame.info] then PauseFrame(frame) end
    end
end

local function RestoreDisplays(preview, position, key)
    -- Use the queue boundary because a waiting alert can start in the phase before its timed display.
    for index = preview.phaseFirst, preview.index - 1 do
        local event = preview.queue[index]
        if event.ends and event.ends > position and (not key or event.info.practiceDisplay == key) then
            PlayEvent(preview, event, position - event.at)
            if NSI.EncounterPreview ~= preview then return end
            if key and preview.pausedAt then
                local frame = preview.frames[event.info]
                if frame then
                    PauseFrame(frame)
                    -- Resume maps frame starts from the original playback clock, even after a long pause.
                    event.info.startTime = preview.startTime + event.at / preview.speed
                end
            end
        end
    end
    if key and preview.pausedAt then
        for index, frame in ipairs(NSI.UnitIcon or {}) do
            if preview.frames[frame.info] and frame.info.practiceDisplay == key then PauseFrame(frame) end
        end
    end
end

function NSI:SetPracticeDisplayEnabled(key, enabled)
    if enabled == self:PracticeDisplayEnabled(key) then return end
    if not self.Practice then
        NSRT.Settings[key] = enabled
        return
    end
    self.Practice.display[key] = enabled
    local preview = self.EncounterPreview
    if not preview then return end
    if not enabled then
        HideDisplays(preview, key)
        return
    end
    local position = preview.pausedAt or (GetTime() - preview.startTime) * preview.speed
    if position < preview.duration then RestoreDisplays(preview, position, key) end
end

local function ChangeSpeed(preview, speed, position)
    -- Keep visible frames and sound state, mapping their original encounter times to the new clock.
    local oldStart = preview.startTime
    if preview.timer then preview.timer:Cancel() end
    if preview.pausedAt then
        preview.pausedAt = nil
        for index, frame in ipairs(NSI.UnitIcon or {}) do
            if frame.practiceUpdate and preview.frames[frame.info] then
                frame:SetScript("OnUpdate", frame.practiceUpdate)
                frame.practiceUpdate = nil
            end
        end
    end
    preview.startTime = GetTime() - position / speed
    preview.speed = speed
    preview.practice.speed = speed
    for info, frame in pairs(preview.frames) do
        if frame.info == info and frame:IsShown() and (info.dur > 0 or frame.practiceUpdate) then
            if frame.practiceUpdate then
                frame:SetScript("OnUpdate", frame.practiceUpdate)
                frame.practiceUpdate = nil
                if frame.Swipe and frame.Swipe:IsPaused() then frame.Swipe:Resume() end
            end
            local ratio = info.previewSpeed / speed
            info.previewSpeed = speed
            info.startTime = preview.startTime + (info.startTime - oldStart) * ratio
            info.dur = info.time / speed
            info.totalDuration = nil
            info.expires = info.startTime + info.dur
            if frame.Swipe and (info.DisplayType == "Circle" or not info.HideSwipe) then
                frame.Swipe:SetCooldown(info.startTime, info.dur)
            elseif info.DisplayType == "Bar" then
                frame:SetMinMaxValues(0, info.dur)
            end
            if NSI.ReminderSoundTimers[info] then NSI:ScheduleReminderSoundTimers(info) end
            NSI:UpdateReminderDisplay(info, frame)
        end
    end
    preview.advance()
end

local function Seek(preview, seconds, now)
    seconds = math.max(preview.first, math.min(seconds, preview.duration))
    if preview.timer then preview.timer:Cancel() end
    HideDisplays(preview)
    preview.startTime = now - seconds / preview.speed
    preview.phase = 1
    local first, index = 1, 1
    local queue = preview.queue
    while queue[index] and queue[index].at <= seconds + timeTolerance do
        local phase = queue[index].phase
        if not preview.pausedAt and not phase and queue[index].at >= seconds - timeTolerance then break end
        if phase and phase ~= preview.phase then
            preview.phase = phase
            first = index + 1
        end
        index = index + 1
    end
    preview.phaseFirst, preview.index = first, index
    RestoreDisplays(preview, seconds)
    if NSI.EncounterPreview ~= preview then return end
    if preview.pausedAt then
        PauseDisplays(preview, seconds)
    else
        preview.advance()
    end
end

function NSI:SetEncounterPreviewPaused(paused)
    local preview = self.EncounterPreview
    if not preview or not preview.practice.host then return end
    if paused then
        if preview.pausedAt then return end
        local position = (GetTime() - preview.startTime) * preview.speed
        if position >= preview.duration then self:StopPractice() return end
        PauseDisplays(preview, position)
    else
        if not preview.pausedAt then return end
        ChangeSpeed(preview, preview.speed, preview.pausedAt)
    end
    self:BroadcastPracticeControl(false)
end

function NSI:SetEncounterPreviewSpeed(speed)
    local preview = self.EncounterPreview
    if not preview or not preview.practice.host then return end
    if speed ~= 1 and speed ~= 2 and speed ~= 4 and speed ~= 8 then return end
    if speed == preview.speed then return end
    if preview.pausedAt then
        preview.speed = speed
        preview.practice.speed = speed
    else
        ChangeSpeed(preview, speed, (GetTime() - preview.startTime) * preview.speed)
    end
    self:BroadcastPracticeControl(false)
end

function NSI:SeekEncounterPreview(seconds)
    local preview = self.EncounterPreview
    if not preview or not preview.practice.host then return end
    if seconds >= preview.duration then
        self:StopPractice()
        return
    end
    Seek(preview, seconds, GetTime())
    self:BroadcastPracticeControl(true)
end

function NSI:SyncPracticePreview(position, speed, jump, paused)
    local preview = self.EncounterPreview
    if not preview or preview.practice.host then return end
    local current = preview.pausedAt or (GetTime() - preview.startTime) * preview.speed
    if paused then
        preview.speed, preview.practice.speed = speed, speed
        if not preview.pausedAt or math.abs(current - position) > timeTolerance then
            preview.pausedAt = position
            Seek(preview, position, GetTime())
        end
        return
    end
    -- A delayed speed change can cross several cues. Restore the current state without firing skipped cues.
    if jump or current >= preview.duration or math.abs(current - position) > 0.5 then
        preview.pausedAt = nil
        preview.speed, preview.practice.speed = speed, speed
        Seek(preview, position, GetTime())
    else
        ChangeSpeed(preview, speed, position)
    end
end

function NSI:StartEncounterPreview(practice)
    local preview = BuildPreview(practice.encID, practice.difficultyID, practice.speed, practice)
    if not preview then return false, self:Loc("No reminders or alerts match your settings for this boss.") end
    self.EncounterPreview = preview
    self.GlowStarted = self.GlowStarted or {}

    local function Advance()
        local elapsed = (GetTime() - preview.startTime) * preview.speed
        if elapsed >= preview.duration - timeTolerance then
            if practice.host then
                -- A jump near the end can finish playback before the queued update goes out.
                self:StopPractice(not practice.controlTimer)
            else
                -- End cues on time, but allow a last-second host pause or rewind to arrive.
                HideDisplays(preview)
                preview.timer = C_Timer.NewTimer(0.75, function()
                    if self.EncounterPreview == preview then self:StopPractice(true) end
                end)
            end
            return
        end
        local index = preview.index
        local event = preview.queue[index]
        while event and event.at <= elapsed + timeTolerance do
            if event.phase then
                if event.phase ~= preview.phase then
                    HideDisplays(preview)
                    preview.phase, preview.phaseFirst = event.phase, index + 1
                end
            else
                PlayEvent(preview, event)
                if self.EncounterPreview ~= preview then return end
            end
            index = index + 1
            event = preview.queue[index]
        end
        preview.index = index
        local nextTime = math.min(event and event.at or preview.duration, preview.duration)
        preview.timer = C_Timer.NewTimer((nextTime - elapsed) / preview.speed, Advance)
    end
    preview.advance = Advance
    Seek(preview, practice.first, practice.startsAt)
    return true
end
