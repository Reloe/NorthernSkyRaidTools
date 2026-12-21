local new = dofile("tools/sim/engine.lua")

local function raid(saved, options)
    options = options or {}
    options.interface = options.interface or 120107
    options.instance = options.instance or 3004
    options.difficulty = options.difficulty or 16
    options.size = 3
    options.encounter = options.encounter or 3470
    options.defaults = false
    local s = new(options)
    local env, n = s.env, s.nsi
    local epoch = options.epoch or 1797793200
    env.NSRTWrapped = saved
    env.NSRT.BreakTimer = {enabled = false}
    env.NSRT.Settings.Debug = true
    env.NSRT.QoL = {}
    env.NSRT.Season3AlertsReset = true
    env.C_SeasonInfo = {GetCurrentDisplaySeasonID = function() return options.season or 37 end}
    env.C_InstanceEncounter = {IsEncounterInProgress = function() return s.combat end}
    env.IsPublicTestClient = function() return options.ptr end
    env.GetServerTime = function() return epoch + math.floor(s.now) end
    local function calendar(seconds)
        local t = os.date("!*t", seconds)
        return {year = t.year, month = t.month, monthDay = t.day, hour = t.hour, minute = t.min}
    end
    env.C_DateAndTime.GetCurrentCalendarTime = function() return calendar(env.GetServerTime()) end
    env.C_DateAndTime.AdjustTimeByDays = function(date, days) return calendar(env.GetServerTime() + days * 86400) end
    env.IsInGroup = env.IsInRaid
    env.C_Spell = {GetSpellTexture = function() return 1 end}
    env.C_CurrencyInfo = {GetCurrencyInfo = function() return {iconFileID = 1} end}
    function n:Print() end
    s.broadcasts = {}
    function n:Broadcast(event, channel, kind)
        if event == "QoL_Comms" and channel == "RAID" then table.insert(s.broadcasts, kind) end
    end
    function n:UpdateQoLTextDisplay() end
    function n:SaveProfile() end
    function n:CacheUnitFrames() end
    n.EncounterAlertStart, n.EncounterAlertStop, n.AddAssignments = {}, {}, {}
    for index, file in ipairs({"Wrapped", "BreakTimer", "QoL"}) do
        local frames = #s.frames
        assert(loadfile("NorthernSkyRaidTools/" .. file .. ".lua", "t", env))("NorthernSkyRaidTools", n)
        if file == "Wrapped" then assert(#s.frames == frames) end
    end
    n:InitQoL()
    n:QoLOnZoneSwap()
    if n.LoadLiveRaidSeason then n:LoadLiveRaidSeason(true) end
    function s:fight(id, at, duration, result)
        self:advance(at)
        self:emit("ENCOUNTER_START", id, "Boss", options.difficulty, 3)
        self.combat = true
        self:advance(at + duration)
        self.combat = false
        self:emit("ENCOUNTER_END", id, "Boss", options.difficulty, 3, result)
    end
    return s, env.NSRTWrapped, n
end

return function(test)
    test("Live S3 login replaces only built-in PTR alerts once, preserving custom alerts and groups", function()
        local function ignore() end
        local function login(season, ptr, saved)
            local s = new{encounter = 3544, instance = 3051, defaults = false}
            local env, n = s.env, s.nsi
            if saved then env.NSRT = saved end
            local db = env.NSRT
            if not saved then
                db.Profiles = {default = {}, other = {Alerts = {Groups = {["3544|Mine"] = {collapsed = true}}}}}
                db.CurrentProfile = "default"
                db.Alerts.Groups["3544|Mine"] = {collapsed = false}
                db.Alerts.ReloeReminders = false
                db.EncounterAlerts[3177] = {[16] = {Old = {ReloeReminder = true}}}
                db.EncounterAlerts[3470] = {[16] = {Old = {ReloeReminder = true}}}
                for index, id in ipairs(n.EncounterIDsBySeason[3]) do
                    db.EncounterAlerts[id] = {
                        [15] = {Manual = {group = "Mine", dur = 12}, Retired = {ReloeReminder = true}},
                        [16] = {Copy = {ReloeReminder = false, enabled = true}, Stale = {ReloeReminder = true}},
                    }
                end
                db.EncounterAlerts[3544][15].DesolationBeam = {ReloeReminder = true, dur = 99, enabled = true, UserModifiedEnabled = true}
            end
            env.IsPublicTestClient = function() return ptr end
            env.C_SeasonInfo = {GetCurrentDisplaySeasonID = function() return season end}
            env.C_ChatInfo = {RegisterAddonMessagePrefix = ignore}
            n.LGF = {RegisterCallback = ignore, GetUnitFrame = ignore}
            n.LoadedProfile = true
            for name in ("CreateGenericDisplays InitLDB InitRaidManager InitPlayerStatsDisplay RestoreBreakTimer " ..
                "CacheSounds UpdateLibSpecRegistration RebuildAuraSounds SetReminder RestorePersonalReminder " ..
                "ProcessReminder UpdateReminderFrame CacheUnitFrames"):gmatch("%S+") do n[name] = ignore end
            assert(loadfile("NorthernSkyRaidTools/Profiles.lua", "t", env))("NorthernSkyRaidTools", n)
            assert(loadfile("NorthernSkyRaidTools/Wrapped.lua", "t", env))("NorthernSkyRaidTools", n)
            s:emit("PLAYER_LOGIN")
            return db, s
        end
        for index, season in ipairs({37, 40, 0}) do
            local db, s = login(season, season == 40)
            assert(not db.Season3AlertsReset and db.EncounterAlerts[3544][15].Retired)
            if season == 0 then
                s.env.C_SeasonInfo.GetCurrentDisplaySeasonID = function() return 40 end
                s:emit("PLAYER_ENTERING_WORLD", true, false)
                assert(db.Season3AlertsReset and db.EncounterAlerts[3544][15].DesolationBeam.dur == 8)
                assert(db.EncounterAlerts[3544][15].Manual and not db.EncounterAlerts[3544][15].Retired)
            end
        end
        local db, s = login(40, false)
        assert(db.Season3AlertsReset and db.EncounterAlerts[3177][16].Old and db.EncounterAlerts[3470][16].Old)
        for index, id in ipairs(s.nsi.EncounterIDsBySeason[3]) do
            local boss = db.EncounterAlerts[id]
            assert(not boss[15].Retired and not boss[16].Stale)
            assert(boss[15].Manual.group == "Mine" and boss[15].Manual.dur == 12 and boss[16].Copy.enabled)
        end
        local groups = db.Profiles.other.Alerts.Groups
        assert(db.Alerts.Groups["3544|Mine"].collapsed == false and groups["3544|Mine"].collapsed == true)
        local beam = db.EncounterAlerts[3544][15].DesolationBeam
        assert(beam.dur == 8 and not beam.enabled)
        beam.dur = 12
        db.EncounterAlerts[3544][15].Custom = {}
        db.Alerts.Groups["3544|new"] = {}
        s.nsi:SaveProfile()
        assert(not db.Profiles.default.Season3AlertsReset)
        login(40, false, db)
        assert(db.EncounterAlerts[3544][15].DesolationBeam.dur == 12 and db.EncounterAlerts[3544][15].Custom)
        assert(db.Alerts.Groups["3544|new"])
    end)

    test("Wrapped resets on the first live S3 login only, independent of the patch and profiles", function()
        local s, db = raid()
        s:fight(3470, 0, 30, 1)
        local patchOptions = {interface = 120200}
        local patch = raid(db, patchOptions)
        patch:fight(3470, 0, 40, 0)
        assert(db.fightSeconds == 70)
        patchOptions.season = 40
        patch:emit("PLAYER_ENTERING_WORLD", false, false)
        patch:fight(3470, 50, 30, 0)
        assert(patch.env.NSRTWrapped == db and db.fightSeconds == 70)
        local ptr = raid(db, {interface = 120200, season = 40, ptr = true, instance = 3051})
        ptr:fight(3544, 0, 30, 1)
        assert(ptr.env.NSRTWrapped == db and db.season == 2 and db.fightSeconds == 70)
        local live = {interface = 120200, season = 40, instance = 3051}
        local fresh, season = raid(db, live)
        assert(season ~= db and season.season == 3 and not next(season.bosses) and not season.lastPull)
        fresh:fight(3544, 0, 10, 1)
        local reload = raid(season, live)
        assert(reload.env.NSRTWrapped == season and season.bosses[3544].kills == 1)
        assert(not reload.env.NSRT.Wrapped)
        local late = {season = 0, interface = 120200, instance = 3051}
        local login = raid(db, late)
        late.season = 40
        login:emit("PLAYER_ENTERING_WORLD", true, false)
        assert(login.env.NSRTWrapped.season == 3 and not next(login.env.NSRTWrapped.bosses))
    end)

    test("Wrapped uses the main event handler for both Mythic difficulties and ignores simulated pulls", function()
        for index, difficulty in ipairs({16, 233}) do
            local s, db, n = raid(nil, {difficulty = difficulty})
            s.env.NSRT.Settings.Debug = false
            n:EventHandler("ENCOUNTER_START", true, true, 3470, "Boss", difficulty, 3)
            s:advance(20)
            n:EventHandler("ENCOUNTER_END", true, true, 3470, "Boss", difficulty, 3, 0)
            n:EventHandler("CANCEL_PLAYER_COUNTDOWN", true, true)
            assert(not next(db.bosses) and db.cancelledPulls == 0)
            s:emit("CANCEL_PLAYER_COUNTDOWN")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259658)
            n:StartBreakTimer(10)
            s:fight(3470, 30, 30, 0)
            s:fight(3470, 70, 20, 1)
            assert(db.bosses[3470].pulls == 2 and db.fightSeconds == 50)
            assert(db.feasts == 1 and db.breakSeconds == 10 and db.cancelledPulls == 1)
        end
    end)

    test("Wrapped counts only the active season's raid instances and bosses", function()
        for instance, boss in pairs({[2987]=3379, [3004]=3470, [3095]=3513, [3051]=3540, [3086]=3549}) do
            local season3 = instance == 3051 or instance == 3086
            local options = {interface = 120200, instance = instance, season = season3 and 40 or 37}
            local s, db = raid(nil, options)
            s:fight(season3 and 3470 or 3540, 0, 30, 0)
            assert(not next(db.bosses))
            s:fight(boss, 60, 30, 1)
            assert(db.bosses[boss].kills == 1 and db.fightSeconds == 30)
            options.season = season3 and 37 or 40
            local other, offSeason = raid(nil, options)
            other:emit("CANCEL_PLAYER_COUNTDOWN")
            other:fight(boss, 0, 30, 1)
            assert(offSeason.cancelledPulls == 0 and not next(offSeason.bosses))
        end
    end)

    test("Wrapped excludes non-Mythic, off-season and debug-forced runs", function()
        for index, options in ipairs({{difficulty = 15}, {difficulty = 17}, {instance = 2912}, {season = 0}}) do
            local s, db, n = raid(nil, options)
            s:fight(3470, 0, 60, 1)
            s:emit("CANCEL_PLAYER_COUNTDOWN")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259657)
            n:StartBreakTimer(10)
            s:advance(70)
            n:StopBreakTimer()
            assert(not db or (db.fightSeconds == 0 and db.cancelledPulls == 0 and db.feasts == 0 and db.breakSeconds == 0))
        end
    end)

    test("QoL announces each placement once and Wrapped counts only personal Mythic placements", function()
        local s, db, n = raid()
        n:QoLOnZoneSwap()
        for index, spell in ipairs({1240225, 1240019}) do
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell)
        end
        assert(db.cauldrons == 0 and #s.broadcasts == 0, "Rank 1 cauldrons should be ignored")
        for index, spell in ipairs({1259657, 1278929, 29893}) do
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell)
        end
        assert(db.feasts == 1 and db.heartyFeasts == 1 and #s.broadcasts == 3)
        local other, received, receiver = raid()
        other.env.UnitIsVisible = function() return true end
        other.env.UnitIsUnit = function(a, b) return a == b end
        other.env.NSAPI.Shorten = function() return "Alex" end
        other.env.NSRT.QoL = {FeastDropped = true, CauldronDropped = true, ConsumableNotificationTTS = true}
        other.env.NSRT.Settings.TTS = true
        function receiver:UnitAura() end
        function other.env.NSAPI:TTS(text) other.speech = text end
        other:emit("UNIT_SPELLCAST_SUCCEEDED", "raid2", "cast", 1259656)
        assert(not receiver.QoLTextDisplays.FeastDropped and not other.speech and #other.broadcasts == 0)
        for kind, spells in pairs({
            FEAST = {1259656, 1296432, 1296433, 1296434},
            HEARTY_FEAST = {1303407, 1303408, 1303409},
            CAULDRON = {1240267, 1240195},
        }) do
            local key = kind == "CAULDRON" and "CauldronDropped" or "FeastDropped"
            local speech = ({FEAST = "Feast", HEARTY_FEAST = "Hearty Feast", CAULDRON = "Cauldron"})[kind]
            for index, spell in ipairs(spells) do
                s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell)
                assert(s.broadcasts[#s.broadcasts] == kind)
                other.speech = nil
                receiver:EventHandler("QoL_Comms", false, true, "raid2", s.broadcasts[#s.broadcasts])
                assert(receiver.QoLTextDisplays[key] and other.speech == speech)
                other:advance(other.now + 11)
                assert(not receiver.QoLTextDisplays[key])
            end
        end
        assert(received.feasts == 0 and received.heartyFeasts == 0 and received.cauldrons == 0 and #other.broadcasts == 0)
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "raid2", "cast", 1259657)
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 12345)
        assert(db.feasts == 5 and db.heartyFeasts == 4 and db.cauldrons == 2 and #s.broadcasts == 12)
        local heroic, heroicStats = raid(nil, {difficulty = 15})
        heroic:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259656)
        assert(heroic.broadcasts[1] == "FEAST" and heroicStats.feasts == 0)
    end)

    test("Wrapped tracks raid countdowns and non-overlapping break time", function()
        local s, db, n = raid()
        s:emit("CANCEL_PLAYER_COUNTDOWN", "raid2")
        s:emit("CANCEL_PLAYER_COUNTDOWN", "raid1")
        assert(db.cancelledPulls == 2)
        n:StartBreakTimer(120)
        s:advance(30)
        n:StartBreakTimer(60)
        s:advance(40)
        n:StopBreakTimer()
        assert(db.breakSeconds == 40)
        n:StartBreakTimer(20)
        s:advance(80)
        assert(db.breakSeconds == 60)
        n:FinishBreakTimer()
        assert(db.breakSeconds == 60)
        n:StartBreakTimer(120)
        s:fight(3470, 90, 50, 1)
        n:StopBreakTimer()
        assert(db.breakSeconds == 70)
    end)

    test("Wrapped discards interrupted encounters", function()
        local s, db = raid()
        s:emit("ENCOUNTER_START", 3470, "Boss", 16, 3)
        s:emit("CANCEL_PLAYER_COUNTDOWN")
        assert(db.cancelledPulls == 1)
        s:emit("PLAYER_ENTERING_WORLD", false, false)
        s:advance(15)
        s:emit("ENCOUNTER_END", 3470, "Boss", 16, 3, 0)
        assert(not next(db.bosses))
        s:emit("ENCOUNTER_START", 3470, "Boss", 16, 3)
        s:fight(3470, 15, 20, 0)
        assert(db.bosses[3470].pulls == 1)
    end)

    test("Wrapped resumes only the remaining break after login and stops on raid exit", function()
        local s, db, n = raid()
        n:StartBreakTimer(100)
        s:advance(20)
        s:emit("PLAYER_LOGOUT")
        local options = {epoch = s.env.GetServerTime()}
        local alt, saved, other = raid(db, options)
        alt.env.NSRT.BreakTimerState = s.env.NSRT.BreakTimerState
        other:RestoreBreakTimer()
        alt:emit("PLAYER_ENTERING_WORLD", false, true)
        alt:advance(25)
        options.instance = 2912
        alt:emit("PLAYER_ENTERING_WORLD", false, false)
        alt:advance(130)
        assert(saved.breakSeconds == 45)
    end)

    test("Wrapped excludes sub-15s wipes and separates retry records", function()
        local s, db = raid()
        s:fight(3470, 0, 14.99, 0)
        assert(not next(db.bosses))
        s:fight(3470, 30, 15, 0)
        s:fight(3429, 50, 1, 0)
        s:fight(3470, 75.5, 20, 0)
        s:fight(3429, 105, 25, 0)
        s:fight(3429, 250, 30, 0)
        s:fight(3429, 300, 10, 1)
        assert(db.bosses[3470].pulls == 2 and db.bosses[3429].kills == 1)
        assert(db.fightSeconds == 100 and db.raidSeconds == 280 and db.raidNights == 1)
        assert(db.bosses[3470].raidSeconds == 65.5 and db.bosses[3429].raidSeconds == 205)
        assert(db.anyBoss.shortest.seconds == 9.5 and db.sameBoss.shortest.seconds == 20)
        assert(db.anyBoss.shortest.fromBoss == 3470 and db.anyBoss.shortest.boss == 3429)
        assert(db.anyBoss.shortest.pullAt == s.env.GetServerTime() - 205)
        assert(db.sameBoss.longest.seconds == 120 and db.anyBoss.longest.seconds == 120)
    end)

    test("Wrapped keeps alt swaps and midnight in one raid night, with same-date longest gaps", function()
        local start = 1797811200 - 60 -- 23:59 UTC
        local s, db = raid(nil, {epoch = start})
        s:fight(3470, 0, 30, 0)
        local alt = raid(db, {epoch = start + 75})
        alt:fight(3470, 0, 30, 0)
        assert(db.raidNights == 1 and db.raidSeconds == 105)
        assert(db.sameBoss.shortest.seconds == 45 and not db.anyBoss.longest)
        alt:fight(3470, 50, 30, 0)
        alt:fight(3470, 21600, 30, 1)
        assert(db.raidNights == 2 and db.raidSeconds == 185 and db.sameBoss.longest.seconds == 20)
    end)
end
