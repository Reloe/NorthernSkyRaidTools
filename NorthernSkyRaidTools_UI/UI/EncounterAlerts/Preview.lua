local NSI = _G.NorthernSkyRaidTools
local previewEvents
local timeTolerance = 0.00001
local kethrezarReplacements = {
    Lines = "LinesTargeted",
    FirstTankSoak = "SlamDirection",
    SecondTankSoak = "SlamDirection",
    TankSoak = "SlamDirection",
}

local function MatchesLoad(alert, encID, difficultyID)
    if not alert.enabled then return false end
    local difficulties = alert.loadConditions and alert.loadConditions.Difficulties
    if difficulties and next(difficulties) then
        local selected = difficultyID
        if selected == NSI.ForeverEncounterAlertDifficulty then selected = NSI:GetRaidDifficulty() end
        if not selected or not (difficulties[selected] or difficulties[tostring(selected)]) then return false end
    end
    return NSI:EvaluateLoad(alert, false, true, encID)
end

local function BuildPreview(encID, difficultyID, speed)
    local alerts = NSI:GetEncounterAlertsForDifficulty(encID, difficultyID)
    if not alerts then return end
    local loaded = {}
    for key, alert in pairs(alerts) do
        if type(alert) == "table" and MatchesLoad(alert, encID, difficultyID) then loaded[key] = alert end
    end
    local getTimings = NSI.EncounterPreviewTimings and NSI.EncounterPreviewTimings[encID]
    local estimates = getTimings and getTimings(difficultyID, loaded)
    local timeline = NSI:GetBossTimeline(encID, NSI.DifficultyNames[difficultyID])
    local phases, starts = {[1] = {}}, {[1] = 0}
    for phase in pairs(timeline and timeline.phases or {}) do
        phases[phase] = {}
        starts[phase] = NSI:GetPhaseStart(encID, phase, NSI.DifficultyNames[difficultyID])
    end
    for phase, start in pairs(estimates and estimates.phases or {}) do
        phases[phase] = {}
        starts[phase] = start
    end

    local queue, samples, alertKeys = {}, {}, {}
    local first, finish, count = 0, 0, 0
    local lastSlamRight
    local replacementEvents = encID == 3541 and {LinesTargeted = {}, SlamDirection = {}}
    local function Add(alert, phase, impact, duration, occurrence)
        count = count + 1
        local data = {}
        for key, value in pairs(alert) do data[key] = value end
        data.internalID = alertKeys[alert]
        samples[alert] = nil
        if (not data.text or data.text == "") and (data.Preview or data.customPreview or not data.spellID) then
            data.text = data.name or data.internalID
        end
        data.encID, data.phase, data.id = encID, phase, count
        data.isConditional, data.phaseTimers = nil, nil
        data.IsAlert, data.isAnchorPreview, data.previewSpeed = true, true, speed
        local at = impact - duration
        -- Subtracting a duration can put a phase opener just before its own phase change.
        if phase > 1 and starts[phase] and at < starts[phase] then
            at = starts[phase]
            duration = impact - at
        end
        local waiting
        if estimates and estimates.getSafeStarts and data.internalID == "GetSafe" then
            at = starts[phase]
            duration = impact - at
            data.countdown = false
            waiting = estimates.getSafeStarts[occurrence]
        elseif estimates and encID == 3541 and data.internalID == "SlamDirection" then
            local secondOfPair = difficultyID == 16 and phase == 1 and occurrence % 2 == 0
            if secondOfPair then
                lastSlamRight = not lastSlamRight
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
        data.time, data.dur = duration, duration
        local info = NSI:CreateReminder(data)
        first = math.min(first, at)
        finish = math.max(finish, impact + info.sticky)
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
            local seconds = math.min(math.floor(info.countdown), math.floor(duration))
            for number = seconds, 1, -1 do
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
                if not alert.ReloeReminder then samples[alert] = duration end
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

    local order = NSI:GetSortedPhaseKeys(phases)
    local last = 0
    for index, phase in ipairs(order) do
        local start = starts[phase] or (last + 2)
        starts[phase] = start
        local nextStart = starts[order[index+1]]
        queue[#queue+1] = {at = start, phase = phase}
        last = start
        for row, item in ipairs(phases[phase]) do
            local impact = start + item.time
            local duration = item.time > 0 and math.min(item.duration, item.time) or item.duration
            if not nextStart or impact - duration < nextStart then
                Add(item.alert, phase, impact, duration, row)
                last = math.max(last, impact)
            end
        end
    end
    -- Sample user-created alerts that have no usable timer.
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
    if count == 0 then return end
    table.sort(queue, function(a, b)
        if a.at ~= b.at then return a.at < b.at end
        if a.phase or b.phase then return (a.phase or math.huge) < (b.phase or math.huge) end
        if a.info ~= b.info then return a.info.id < b.info.id end
        return (a.number or math.huge) > (b.number or math.huge)
    end)
    return {queue = queue, encID = encID, difficultyID = difficultyID, speed = speed, phase = 1,
        first = first, startTime = GetTime() - first / speed, duration = finish, frames = {}, index = 1}
end

local function HideDisplays(preview)
    for info, frame in pairs(preview.frames) do
        if frame.info == info then frame:Hide() end
        NSI.GlowStarted["enc"..info.encID.."ph"..info.phase.."id"..info.id] = nil
    end
    for index, frame in ipairs(NSI.UnitIcon or {}) do
        if preview.frames[frame.info] then frame:Hide() end
    end
    wipe(preview.frames)
end

function NSI:StopEncounterPreview()
    local preview = self.EncounterPreview
    if not preview then return end
    self.EncounterPreview = nil
    previewEvents:UnregisterAllEvents()
    if preview.timer then preview.timer:Cancel() end
    HideDisplays(preview)
    if preview.onStop then preview.onStop() end
end

local function PlayEvent(preview, event, offset)
    if event.phase then
        if event.phase ~= preview.phase then HideDisplays(preview) end
        preview.phase = event.phase
        return
    end
    local info = event.info
    local alerts = NSI:GetEncounterAlertsForDifficulty(preview.encID, preview.difficultyID)
    local alert = alerts and alerts[info.internalID]
    if not alert or not MatchesLoad(alert, preview.encID, preview.difficultyID) then return end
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

function NSI:SetEncounterPreviewSpeed(speed)
    local preview = self.EncounterPreview
    if not preview then return end
    speed = math.max(1, math.min(8, speed))
    if speed == preview.speed then return end

    -- Keep the current position and visible frames so a speed change never replays a cue.
    local now = GetTime()
    local ratio = preview.speed / speed
    preview.timer:Cancel()
    preview.startTime = now - (now - preview.startTime) * ratio
    preview.speed = speed
    for info, frame in pairs(preview.frames) do
        if frame.info == info and frame:IsShown() and info.dur > 0 then
            info.previewSpeed = speed
            info.startTime = now - (now - info.startTime) * ratio
            info.dur = info.time / speed
            info.totalDuration = nil
            info.expires = info.startTime + info.dur
            if frame.Swipe and (info.DisplayType == "Circle" or not info.HideSwipe) then
                frame.Swipe:SetCooldown(info.startTime, info.dur)
            elseif info.DisplayType == "Bar" then
                frame:SetMinMaxValues(0, info.dur)
            end
            if self.ReminderSoundTimers[info] then self:ScheduleReminderSoundTimers(info) end
            self:UpdateReminderDisplay(info, frame)
        end
    end
    preview.advance()
end

function NSI:SeekEncounterPreview(seconds)
    local preview = self.EncounterPreview
    if not preview then return end
    seconds = math.max(preview.first, math.min(seconds, preview.duration))
    preview.timer:Cancel()
    HideDisplays(preview)
    preview.startTime = GetTime() - seconds / preview.speed
    preview.phase = 1
    local first, index = 1, 1
    local queue = preview.queue
    while queue[index] and queue[index].at <= seconds + timeTolerance do
        local phase = queue[index].phase
        if not phase and queue[index].at >= seconds - timeTolerance then break end
        if phase and phase ~= preview.phase then
            preview.phase = phase
            first = index + 1
        end
        index = index + 1
    end
    -- Restore only displays still active in this phase. Leave cues at the destination to normal playback.
    for row = first, index - 1 do
        local event = queue[row]
        if event.ends and event.ends > seconds then
            PlayEvent(preview, event, seconds - event.at)
            if self.EncounterPreview ~= preview then return end
        end
    end
    preview.index = index
    preview.advance()
end

function NSI:StartEncounterPreview(encID, difficultyID, speed, onStop)
    if InCombatLockdown() or self.EncounterID or (self.PrePullTimerEndTime and self.PrePullTimerEndTime > GetTime()) then
        return false, self:Loc("Wait until combat or the pull countdown ends to preview an encounter.")
    end
    local preview = BuildPreview(encID, difficultyID, math.max(1, math.min(8, speed or 1)))
    if not preview then return false, self:Loc("No enabled alerts match your load settings for this encounter.") end
    self:StopEncounterPreview()
    self.EncounterPreview = preview
    preview.onStop = onStop
    self.GlowStarted = self.GlowStarted or {}
    if not previewEvents then
        previewEvents = CreateFrame("Frame")
        previewEvents:SetScript("OnEvent", function() NSI:StopEncounterPreview() end)
    end
    previewEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
    previewEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
    previewEvents:RegisterEvent("ENCOUNTER_START")

    local function Advance()
        local elapsed = (GetTime() - preview.startTime) * preview.speed
        local index = preview.index
        local event = preview.queue[index]
        while event and event.at <= elapsed + timeTolerance do
            PlayEvent(preview, event)
            if self.EncounterPreview ~= preview then return end
            index = index + 1
            event = preview.queue[index]
        end
        preview.index = index
        local nextTime = math.min(event and event.at or preview.duration, preview.duration)
        if elapsed >= preview.duration - timeTolerance then
            self:StopEncounterPreview()
        else
            preview.timer = C_Timer.NewTimer((nextTime - elapsed) / preview.speed, Advance)
        end
    end
    preview.advance = Advance
    Advance()
    return true
end
