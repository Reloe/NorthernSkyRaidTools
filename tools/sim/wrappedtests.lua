-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local new = dofile("tools/sim/engine.lua")

local function raid(saved, options)
    options = options or {}
    options.instance = options.instance or 3051
    options.difficulty = options.difficulty or 16
    options.size = 3
    options.encounter = options.encounter or 3540
    options.defaults = false
    local s = new(options)
    local env, n = s.env, s.nsi
    local epoch = options.epoch or 1797793200
    env.NSRTWrapped = saved
    env.NSRT.BreakTimer = {enabled = false}
    env.NSRT.Settings.Debug = true
    env.NSRT.QoL = {}
    env.NSRT.Season3AlertsReset = true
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
    if n.InitWrapped then n:InitWrapped() end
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
        local function login(ptr, saved)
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
        local ptr = login(true)
        assert(not ptr.Season3AlertsReset and ptr.EncounterAlerts[3544][15].Retired)
        local db, s = login(false)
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
        login(false, db)
        assert(db.EncounterAlerts[3544][15].DesolationBeam.dur == 12 and db.EncounterAlerts[3544][15].Custom)
        assert(db.Alerts.Groups["3544|new"])
    end)

    test("Wrapped resets Season 2 stats on first Retail login and preserves subsequent progress", function()
        local db = {season = 2, fightSeconds = 70, bosses = {[3470] = {kills = 1}}}
        local ptr = raid(db, {ptr = true})
        ptr:fight(3544, 0, 30, 1)
        assert(ptr.env.NSRTWrapped == db and db.season == 2 and db.fightSeconds == 70)
        local fresh, season = raid(db)
        assert(season ~= db and season.season == 3 and not next(season.bosses) and not season.lastPull)
        fresh:fight(3544, 0, 10, 1)
        fresh:emit("PLAYER_ENTERING_WORLD", true, false)
        local reload = raid(season)
        assert(reload.env.NSRTWrapped == season and season.bosses[3544].kills == 1)
        assert(not reload.env.NSRT.Wrapped)
    end)

    test("Wrapped uses the main event handler for both Mythic difficulties and ignores simulated pulls", function()
        for index, difficulty in ipairs({16, 233}) do
            local s, db, n = raid(nil, {difficulty = difficulty})
            s.env.NSRT.Settings.Debug = false
            n:EventHandler("ENCOUNTER_START", true, true, 3540, "Boss", difficulty, 3)
            s:advance(20)
            n:EventHandler("ENCOUNTER_END", true, true, 3540, "Boss", difficulty, 3, 0)
            n:EventHandler("CANCEL_PLAYER_COUNTDOWN", true, true)
            assert(not next(db.bosses) and db.cancelledPulls == 0)
            s:emit("CANCEL_PLAYER_COUNTDOWN")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259658)
            n:StartBreakTimer(10)
            s:fight(3540, 30, 30, 0)
            s:fight(3540, 70, 20, 1)
            assert(db.bosses[3540].pulls == 2 and db.fightSeconds == 50)
            assert(db.feasts == 1 and db.breakSeconds == 10 and db.cancelledPulls == 1)
        end
    end)

    test("Wrapped counts only the active season's raid instances and bosses", function()
        for instance, boss in pairs({[3051]=3540, [3086]=3549}) do
            local s, db = raid(nil, {instance = instance})
            s:fight(3470, 0, 30, 0)
            assert(not next(db.bosses))
            s:fight(boss, 60, 30, 1)
            assert(db.bosses[boss].kills == 1 and db.fightSeconds == 30)
        end
        for instance, boss in pairs({[2987]=3379, [3004]=3470, [3095]=3513}) do
            local other, offSeason = raid(nil, {instance = instance})
            other:emit("CANCEL_PLAYER_COUNTDOWN")
            other:fight(boss, 0, 30, 1)
            assert(offSeason.cancelledPulls == 0 and not next(offSeason.bosses))
        end
    end)

    test("Wrapped excludes non-Mythic, off-season and debug-forced runs", function()
        for index, options in ipairs({{difficulty = 15}, {difficulty = 17}, {instance = 2912}, {instance = 3004}}) do
            local s, db, n = raid(nil, options)
            s:fight(3540, 0, 60, 1)
            s:emit("CANCEL_PLAYER_COUNTDOWN")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259657)
            n:StartBreakTimer(10)
            s:advance(70)
            n:StopBreakTimer()
            assert(not db or (db.fightSeconds == 0 and db.cancelledPulls == 0 and db.feasts == 0 and db.breakSeconds == 0))
        end
    end)

    test("Gateway only refreshes when usability changes and unrelated casts skip instance checks", function()
        local s, db, n = raid()
        local env = s.env
        env.NSRT.QoL.GatewayUseableDisplay = true
        n:QoLOnZoneSwap()
        local updates, queries, checks = 0, 0, 0
        local getInstanceInfo = env.GetInstanceInfo
        function env.GetInstanceInfo()
            checks = checks + 1
            return getInstanceInfo()
        end
        env.C_Item = {IsUsableItem=function(item)
            assert(item == 188152)
            queries = queries + 1
            return queries > 5 and queries <= 15, false
        end}
        function n:UpdateQoLTextDisplay() updates = updates + 1 end
        for i = 1, 20 do
            s:emit("ACTIONBAR_UPDATE_USABLE")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1234567)
            assert((n.QoLTextDisplays.Gateway ~= nil) == (i > 5 and i <= 15))
        end
        assert(updates == 2 and queries == 20 and checks == 0 and #s.broadcasts == 0)
    end)

    test("Live and preview use the same Gateway text and clear expired notifications after UI setup", function()
        local s, db, n = raid()
        local env = s.env
        env.NSRT.QoL = {GatewayUseableDisplay=true, TextDisplay={Anchor="CENTER", relativeTo="CENTER", xOffset=0, yOffset=0, FontSize=14}}
        env.C_Item = {IsUsableItem=function() return true end}
        assert(loadfile("NorthernSkyRaidTools/QoLDisplay.lua","t",env))("NorthernSkyRaidTools", n)
        n:UpdateQoLTextDisplay()
        assert(not n.NSRTFrame.QoLText)
        local frame = env.CreateFrame("Frame")
        n.NSRTFrame.QoLText = frame
        frame.text = frame:CreateFontString()
        function frame.text:GetStringWidth() return 100 end
        n:QoLEvents("ACTIONBAR_UPDATE_USABLE")
        assert(frame:IsShown() and frame.text.text:find("Gateway Useable"))
        local text = frame.text.text
        n.IsQoLTextPreview = true
        n:ToggleQoLTextPreview()
        assert(frame.text.text:find(text,1,true))
        n.IsQoLTextPreview = false
        n:ToggleQoLTextPreview()
        assert(frame.text.text == text)
        n.IsBuilding = true
        n.QoLTextDisplays.Gateway = nil
        n:UpdateQoLTextDisplay()
        assert(n.PendingQoLTextUpdate and frame:IsShown())
        n.IsBuilding = false
        n:UpdateQoLTextDisplay()
        assert(not frame:IsShown())
    end)

    test("Restriction bursts toggle only player events once and restore the boss reset display", function()
        local s, db, n = raid()
        local queries = 0
        s.env.NSRT.QoL.ResetBossDisplay = true
        s.env.C_ChatInfo = {InChatMessagingLockdown=function()
            queries = queries + 1
            return s.combat
        end}
        function n:UnitAura(unit, spellID) return spellID == 57724 end
        n:QoLOnZoneSwap()
        for index = 1, 2 do
            s.combat = index == 1
            for event = 1, 5 do n:QoLEvents("ADDON_RESTRICTION_STATE_CHANGED") end
            s:advance(index)
            assert(queries == index and (n.QoLTextDisplays.ResetBoss ~= nil) == (not s.combat))
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1259657)
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "raid2", "cast", 1259657)
            assert(#s.broadcasts == index - 1)
        end
    end)

    test("An older notification cannot hide a replacement feast or a new loot reminder", function()
        local s, db, n = raid()
        s.env.NSRT.QoL = {FeastDropped=true, LootBossReminder=true}
        s.env.UnitIsVisible = function() return true end
        s.env.UnitIsUnit = function(a,b) return a == b end
        function s.env.NSAPI:Shorten(unit) return unit end
        function n:UnitAura() end
        function n:UpdateQoLTextDisplay() end
        n:HandleQoLComm("raid2", "FEAST")
        n:QoLEvents("ENCOUNTER_END", 3540, "Boss", 16, 20, 1)
        s:advance(3)
        n:HandleQoLComm("raid3", "HEARTY_FEAST")
        n:QoLEvents("LOOT_OPENED")
        n:QoLEvents("ENCOUNTER_END", 3541, "Boss", 16, 20, 1)
        s:advance(6)
        assert(n.QoLTextDisplays.FeastDropped.text:find("raid3") and n.QoLTextDisplays.FeastDropped.text:find("Hearty"))
        s:advance(41)
        assert(not n.QoLTextDisplays.FeastDropped and n.QoLTextDisplays.LootBoss)
        s:advance(44)
        assert(not n.QoLTextDisplays.LootBoss)
    end)

    test("Boss reset handles hidden spell IDs and mixed aura additions and removals", function()
        local s, stats, n = raid()
        s.env.NSRT.QoL.ResetBossDisplay = true
        local secret = s.env.secretwrap(57724)
        n:QoLEvents("UNIT_AURA", "player", {addedAuras={{spellId=secret}}})
        assert(not n.QoLTextDisplays.ResetBoss)
        n:QoLEvents("UNIT_AURA", "player", {addedAuras={{spellId=57724}}})
        assert(n.QoLTextDisplays.ResetBoss)
        n:QoLEvents("UNIT_AURA", "player", {addedAuras={{spellId=42}},removedAuraInstanceIDs={1}})
        assert(not n.QoLTextDisplays.ResetBoss)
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
        s:fight(3540, 90, 50, 1)
        n:StopBreakTimer()
        assert(db.breakSeconds == 70)
    end)

    test("Wrapped discards interrupted encounters", function()
        local s, db = raid()
        s:emit("ENCOUNTER_START", 3540, "Boss", 16, 3)
        s:emit("CANCEL_PLAYER_COUNTDOWN")
        assert(db.cancelledPulls == 1)
        s:emit("PLAYER_ENTERING_WORLD", false, false)
        s:advance(15)
        s:emit("ENCOUNTER_END", 3540, "Boss", 16, 3, 0)
        assert(not next(db.bosses))
        s:emit("ENCOUNTER_START", 3540, "Boss", 16, 3)
        s:fight(3540, 15, 20, 0)
        assert(db.bosses[3540].pulls == 1)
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
        s:fight(3540, 0, 14.99, 0)
        assert(not next(db.bosses))
        s:fight(3540, 30, 15, 0)
        s:fight(3541, 50, 1, 0)
        s:fight(3540, 75.5, 20, 0)
        s:fight(3541, 105, 25, 0)
        s:fight(3541, 250, 30, 0)
        s:fight(3541, 300, 10, 1)
        assert(db.bosses[3540].pulls == 2 and db.bosses[3541].kills == 1)
        assert(db.fightSeconds == 100 and db.raidSeconds == 280 and db.raidNights == 1)
        assert(db.bosses[3540].raidSeconds == 65.5 and db.bosses[3541].raidSeconds == 205)
        assert(db.anyBoss.shortest.seconds == 9.5 and db.sameBoss.shortest.seconds == 20)
        assert(db.anyBoss.shortest.fromBoss == 3540 and db.anyBoss.shortest.boss == 3541)
        assert(db.anyBoss.shortest.pullAt == s.env.GetServerTime() - 205)
        assert(db.sameBoss.longest.seconds == 120 and db.anyBoss.longest.seconds == 120)
    end)

    test("Wrapped keeps alt swaps and midnight in one raid night, with same-date longest gaps", function()
        local start = 1797811200 - 60 -- 23:59 UTC
        local s, db = raid(nil, {epoch = start})
        s:fight(3540, 0, 30, 0)
        local alt = raid(db, {epoch = start + 75})
        alt:fight(3540, 0, 30, 0)
        assert(db.raidNights == 1 and db.raidSeconds == 105)
        assert(db.sameBoss.shortest.seconds == 45 and not db.anyBoss.longest)
        alt:fight(3540, 50, 30, 0)
        alt:fight(3540, 21600, 30, 1)
        assert(db.raidNights == 2 and db.raidSeconds == 185 and db.sameBoss.longest.seconds == 20)
    end)
end
