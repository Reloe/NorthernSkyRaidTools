-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...
if IsPublicTestClient() then return end

local stats, pull, lastEndTime, breakStart, breakEnd, breakTimer
local currentRaids = {[3051] = true, [3086] = true}
local mythic = {16}
local counters = {
    CAULDRON = "cauldrons", FEAST = "feasts", HEARTY_FEAST = "heartyFeasts",
    CANCEL_PLAYER_COUNTDOWN = "cancelledPulls",
}

function NSI:InitWrapped()
    if not NSRTWrapped or NSRTWrapped.season == 2 then
        NSRTWrapped = {
            season = self.CurrentMidnightSeason, bosses = {}, anyBoss = {}, sameBoss = {},
            cauldrons = 0, feasts = 0, heartyFeasts = 0, cancelledPulls = 0, breakSeconds = 0,
            raidNights = 0, raidSeconds = 0, fightSeconds = 0,
        }
    end
    stats = NSRTWrapped
end

local function InMythicRaid()
    if not stats then return false end
    local name, instanceType, difficulty, difficultyName, maxPlayers, dynamicDifficulty, isDynamic, instanceID = GetInstanceInfo()
    return instanceType == "raid" and currentRaids[instanceID] and NSI:DifficultyCheck(mythic, difficulty, true)
end

function NSI:CountWrappedEvent(kind)
    local key = counters[kind]
    if key and InMythicRaid() then stats[key] = stats[key] + 1 end
end

function NSI:UpdateWrappedBreak(endTime)
    if not breakStart and not endTime then return end
    local now = GetServerTime()
    if breakStart then
        if breakTimer then breakTimer:Cancel(); breakTimer = nil end
        stats.breakSeconds = stats.breakSeconds + math.max(0, math.min(now, breakEnd) - breakStart)
        breakStart, breakEnd = nil, nil
    end
    if endTime and endTime > now and not pull and InMythicRaid() then
        breakStart, breakEnd = now, endTime
        -- With the display hidden, the usual break-expiration callback never runs.
        if not NSRT.BreakTimer.enabled then
            breakTimer = C_Timer.NewTimer(endTime - now, function() NSI:UpdateWrappedBreak() end)
        end
    end
end

local function DayKey(date)
    return date.year * 10000 + date.month * 100 + date.monthDay
end

local function UpdateRecords(records, previous, current, seconds)
    local shortest = not records.shortest or seconds < records.shortest.seconds
    local longest = previous.day == current.day and (not records.longest or seconds > records.longest.seconds)
    if not shortest and not longest then return end
    local record = {seconds = seconds, fromBoss = previous.boss, boss = current.boss, wipeAt = previous.endedAt, pullAt = current.startedAt}
    if shortest then records.shortest = record end
    if longest then records.longest = record end
end

function NSI:WrappedEnteringWorld()
    self:UpdateWrappedBreak()
    if pull and (not InMythicRaid() or not C_InstanceEncounter.IsEncounterInProgress()) then pull = nil end
    self:UpdateWrappedBreak(self.ActiveBreak and self.ActiveBreak.endServerTime)
end

function NSI:StartWrappedPull(encounterID, difficulty)
    pull = nil
    if not InMythicRaid() or not self.CurrentEncounterIDs[encounterID] or not self:DifficultyCheck(mythic, difficulty, true) then return end
    self:UpdateWrappedBreak()
    local date = C_DateAndTime.GetCurrentCalendarTime()
    local night = date.hour < 6 and C_DateAndTime.AdjustTimeByDays(date, -1) or date
    pull = {boss = encounterID, start = GetTime(), startedAt = GetServerTime(), day = DayKey(date), night = DayKey(night)}
end

function NSI:EndWrappedPull(encounterID, difficulty, success)
    if not pull or encounterID ~= pull.boss or not self:DifficultyCheck(mythic, difficulty, true) then return end
    local now = GetTime()
    local duration = now - pull.start
    if success == 0 and duration < 15 then
        pull = nil
        return
    end
    local boss = stats.bosses[pull.boss]
    if not boss then
        boss = {pulls = 0, kills = 0, fightSeconds = 0, raidSeconds = 0}
        stats.bosses[pull.boss] = boss
    end
    boss.pulls = boss.pulls + 1
    boss.fightSeconds = boss.fightSeconds + duration
    boss.raidSeconds = boss.raidSeconds + duration
    stats.fightSeconds = stats.fightSeconds + duration
    stats.raidSeconds = stats.raidSeconds + duration
    if success == 1 then boss.kills = boss.kills + 1 end

    local previous = stats.lastPull
    if previous and previous.night == pull.night then
        -- Use precise client time between pulls and server timestamps across reloads or character swaps.
        local gap = lastEndTime and pull.start - lastEndTime or pull.startedAt - previous.endedAt
        gap = math.max(0, gap)
        stats.raidSeconds = stats.raidSeconds + gap
        if previous.boss == pull.boss then boss.raidSeconds = boss.raidSeconds + gap end
        if previous.wipe then
            UpdateRecords(stats.anyBoss, previous, pull, gap)
            if previous.boss == pull.boss then UpdateRecords(stats.sameBoss, previous, pull, gap) end
        end
    else
        stats.raidNights = stats.raidNights + 1
    end
    lastEndTime = now
    stats.lastPull = {boss = pull.boss, night = pull.night, day = DayKey(C_DateAndTime.GetCurrentCalendarTime()),
        endedAt = GetServerTime(), wipe = success == 0}
    pull = nil
end
