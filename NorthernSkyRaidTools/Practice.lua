-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...
local comm = LibStub("AceComm-3.0")
local prefix = "NSRT_Practice"
local countdown = 5
local nextRaidStart = 0
local events

local function ValidSettings(encID, difficulty, first, last, speed)
    if not NSI.BossNames[encID] or encID <= 0 then return false end
    if NSI.ForeverEncounterAlertDifficulty then
        if difficulty ~= NSI.ForeverEncounterAlertDifficulty then return false end
    elseif difficulty ~= 14 and difficulty ~= 15 and difficulty ~= 16 then
        return false
    end
    return first >= -60 and last <= 1800 and last > first and first % 1 == 0 and last % 1 == 0
        and (speed == 1 or speed == 2 or speed == 4 or speed == 8)
end

local function Busy()
    return InCombatLockdown() or NSI.EncounterID or C_InstanceEncounter.IsEncounterInProgress()
        or NSI.EncounterPreview or NSI.IsInPreview or NSI.LayoutEditorActive
        or (NSI.TimelineWindow and NSI.TimelineWindow.previewActive)
        or (NSI.PullCountdownEnd and NSI.PullCountdownEnd > GetTime())
        or (NSI.PrePullTimerEndTime and NSI.PrePullTimerEndTime > GetTime())
end

local function CanLead(unit)
    if not IsInRaid() then return false end
    local leader, assistant = UnitIsGroupLeader(unit), UnitIsGroupAssistant(unit)
    return not issecretvalue(leader) and not issecretvalue(assistant) and (leader or assistant)
end

local function SenderGUID(sender)
    local policy = NSRT.Settings.RaidPractice
    if not IsInRaid() or policy == "Off" then return end
    -- AceComm normalizes the transport sender with Ambiguate. Never trust a unit or name from the payload.
    local match
    for i = 1, GetNumGroupMembers() do
        local unit = "raid"..i
        local name = NSI:GetNickNameKey(NSI:GetRealName(unit))
        if name and Ambiguate(name, "none") == sender then
            if match or (NSI.ForeverEncounterAlertDifficulty and not name:find(" ", 1, true)) then return end
            match = unit
        end
    end
    if not match or not CanLead(match) then return end
    local player = UnitIsUnit(match, "player")
    if issecretvalue(player) or player then return end
    if policy ~= "All" then
        local sameGuild = IsInGuild() and UnitIsInMyGuild(match)
        if issecretvalue(sameGuild) or not sameGuild then return end
    end
    local guid = UnitGUID(match)
    if not issecretvalue(guid) then return guid end
end

local function Authorized(session)
    if not session.raid then return true end
    if InCombatLockdown() or C_ChatInfo.InChatMessagingLockdown() then return false end
    if session.host then return CanLead("player") end
    return SenderGUID(session.sender) == session.guid
end

function NSI:StopPractice(localOnly)
    local session = self.Practice
    if not session then return end
    self.Practice = nil
    events:UnregisterAllEvents()
    if session.timer then session.timer:Cancel() end
    if session.controlTimer then session.controlTimer:Cancel() end
    if self.EncounterPreview and self.EncounterPreview.practice == session then self:StopEncounterPreview() end
    self:HidePracticeStatus()
    if session.raid then
        nextRaidStart = math.max(nextRaidStart, GetTime() + 10)
        if session.host and not localOnly and Authorized(session) then
            comm:SendCommMessage(prefix, "X "..session.stamp, "RAID")
        end
    end
end

function NSI:SetRaidPracticePolicy(value)
    NSRT.Settings.RaidPractice = value
    if self.Practice and not self.Practice.host and not Authorized(self.Practice) then self:StopPractice() end
end

function NSI:PracticeDisplayEnabled(key)
    local settings = self.Practice and self.Practice.display or NSRT.Settings
    return settings[key] ~= false
end

local function FlushControl(session)
    session.controlTimer = nil
    local preview = NSI.EncounterPreview
    if NSI.Practice ~= session or not preview or preview.practice ~= session then return end
    if not Authorized(session) then NSI:StopPractice(true) return end
    local now = GetTime()
    session.nextControl = now + 0.25
    if session.host then
        local position = preview.pausedAt or (now - preview.startTime) * preview.speed
        if position >= session.last then NSI:StopPractice() return end
        session.sequence = session.sequence + 1
        local kind = preview.pausedAt and "P" or session.jumped and "J" or "V"
        comm:SendCommMessage(prefix, table.concat({kind, session.stamp,
            session.sequence, math.floor((now - session.startsAt) * 1000 + 0.5),
            math.min(session.last * 1000 - 1, math.floor(position * 1000 + 0.5)), preview.speed}, " "), "RAID")
        session.jumped = nil
    else
        local update = session.pending
        session.pending = nil
        -- Both clients use the same countdown origin. Account for time spent in transit or waiting to apply.
        local position = update.position
        if not update.paused then position = position + math.max(0, now - session.startsAt - update.offset) * update.speed end
        NSI:SyncPracticePreview(position, update.speed, update.jump, update.paused)
    end
end

local function QueueControl(session)
    -- Coalesce rapid changes on both ends so the final position wins without flooding the raid.
    if session.controlTimer then return end
    local delay = (session.nextControl or 0) - GetTime()
    if delay > 0 then
        session.controlTimer = C_Timer.NewTimer(delay, function() FlushControl(session) end)
    else
        FlushControl(session)
    end
end

function NSI:BroadcastPracticeControl(jump)
    local session = self.Practice
    if not session or not session.host or not session.raid then return end
    if jump then session.jumped = true end
    local preview = self.EncounterPreview
    if preview.pausedAt and session.last - preview.pausedAt <= preview.speed * 0.25 then
        if session.controlTimer then session.controlTimer:Cancel() end
        FlushControl(session)
        return
    end
    QueueControl(session)
end

local function ReceiveControl(session, message)
    local kind, stamp, sequence, offset, position, speed = message:match("^([JVP]) (%d+) (%d+) (%d+) (%-?%d+) ([1248])$")
    if not kind or tonumber(stamp) ~= session.stamp then return end
    sequence, offset, position = tonumber(sequence), tonumber(offset) / 1000, tonumber(position) / 1000
    local age = GetTime() - session.startsAt - offset
    if sequence <= session.sequence or sequence > 1000000 or age < -0.25 or age > 5
        or position < session.first or position >= session.last then return end
    -- A missed update could have been a jump. Restore the complete state from the newest packet.
    local jump = kind == "J" or sequence ~= session.sequence + 1 or (session.pending and session.pending.jump)
    session.sequence = sequence
    session.pending = {position = position, speed = tonumber(speed), offset = offset, jump = jump, paused = kind == "P"}
    if not session.timer then QueueControl(session) end
end

local function Begin(session)
    -- Only load the UI files for accepted sessions. The options window does not need to be initialized.
    if not NSI.ShowPracticeStatus and not C_AddOns.LoadAddOn(NSI.UIAddonName) then return false end
    if session.raid and session.startsAt <= GetTime() then return false end
    NSI.Practice = session
    session.sequence = 0
    if not events then
        events = CreateFrame("Frame")
        events:SetScript("OnEvent", function(frame, event)
            if event == "GROUP_ROSTER_UPDATE" and Authorized(NSI.Practice) then return end
            NSI:StopPractice(event ~= "PLAYER_ENTERING_WORLD")
        end)
    end
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterEvent("ENCOUNTER_START")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    if session.raid then
        events:RegisterEvent("GROUP_ROSTER_UPDATE")
        nextRaidStart = GetTime() + 30
    end
    local function Play()
        if NSI.Practice ~= session then return end
        session.timer = nil
        if Busy() or not Authorized(session) then
            NSI:StopPractice()
            return false
        end
        local started, reason = NSI:StartEncounterPreview(session)
        if not started then
            NSI:StopPractice()
        elseif NSI.Practice == session then
            if session.pending then FlushControl(session) end
            NSI:ShowPracticeStatus(session)
        end
        return started, reason
    end
    if not session.raid then return Play() end
    NSI:ShowPracticeStatus(session)
    -- Align to a server second boundary so network delay across a tick isn't magnified at 8x.
    local received = GetServerTime()
    session.timer = C_Timer.NewTicker(0.01, function(ticker)
        local now = GetServerTime()
        if now == received and GetTime() < session.startsAt then return end
        ticker:Cancel()
        if NSI.Practice ~= session then return end
        local remaining = session.stamp - now
        if remaining <= 0 or remaining >= countdown then NSI:StopPractice() return end
        session.startsAt = GetTime() + remaining
        session.timer = C_Timer.NewTimer(remaining, Play)
    end)
    return true
end

function NSI:StartPractice(encID, difficultyID, first, last, speed, raid)
    if not ValidSettings(encID, difficultyID, first, last, speed) then
        return false, self:Loc("Choose a boss and a time range between -1:00 and 30:00.")
    end
    if self.Practice or Busy() or (raid and C_ChatInfo.InChatMessagingLockdown()) then
        return false, self:Loc("Finish combat, countdowns and other previews before starting practice.")
    end
    if raid then
        if not CanLead("player") then return false, self:Loc("Only raid leader and assists can start practice sessions") end
        if GetTime() < nextRaidStart then
            return false, string.format(self:Loc("Wait %ds before starting another raid practice."), math.ceil(nextRaidStart - GetTime()))
        end
    end
    local session = {encID = encID, difficultyID = difficultyID, first = first, last = last, speed = speed,
        raid = raid, host = true,
        display = {PracticeReminders = self:PracticeDisplayEnabled("PracticeReminders"), PracticeAlerts = self:PracticeDisplayEnabled("PracticeAlerts")},
        startsAt = GetTime() + (raid and countdown or 0), stamp = GetServerTime() + countdown}
    local started, reason = Begin(session)
    if started and raid then
        comm:SendCommMessage(prefix, table.concat({"S", session.stamp, encID, difficultyID, first, last, speed,
            session.display.PracticeReminders and 1 or 0, session.display.PracticeAlerts and 1 or 0}, " "), "RAID")
    end
    return started, reason
end

comm:RegisterComm(prefix, function(channelPrefix, message, channel, sender)
    if channel ~= "RAID" or issecretvalue(sender) or issecretvalue(message) or #message > 64 then return end
    local active = NSI.Practice
    if active then
        if active.host or sender ~= active.sender then return end
        if message == "X "..active.stamp then
            NSI:StopPractice(true)
        else
            ReceiveControl(active, message)
        end
        return
    end
    if not NSRT or not NSRT.Settings or NSRT.Settings.RaidPractice == "Off" or GetTime() < nextRaidStart
        or Busy() or C_ChatInfo.InChatMessagingLockdown() then return end
    local stamp, enc, diff, from, to, rate, reminders, alerts = message:match("^S (%d+) (%d+) (%d+) (%-?%d+) (%-?%d+) (%d) ([01]) ([01])$")
    if not stamp then return end
    stamp = tonumber(stamp)
    local delay = stamp - GetServerTime()
    if delay < 2 or delay > countdown then return end
    local encID, difficultyID, first, last, speed = tonumber(enc), tonumber(diff), tonumber(from), tonumber(to), tonumber(rate)
    if not ValidSettings(encID, difficultyID, first, last, speed) then return end
    local guid = SenderGUID(sender)
    if not guid then return end
    Begin({encID = encID, difficultyID = difficultyID, first = first, last = last, speed = speed,
        raid = true, host = false,
        display = {PracticeReminders = reminders == "1", PracticeAlerts = alerts == "1"},
        startsAt = GetTime() + delay, stamp = stamp, sender = sender, guid = guid})
end)
