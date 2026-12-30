-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function PreviewWorld(new, options)
    local sim = new(options)
    local function addon(path)
        assert(loadfile(path, "t", sim.env))("NorthernSkyRaidTools", sim.nsi)
    end
    addon("NorthernSkyRaidTools/BossTimelines/BossTimelines.lua")
    if options.encounter == 3177 then addon("NorthernSkyRaidTools/BossTimelines/MidnightS1/Vorasius.lua") end
    if options.encounter == 3470 then addon("NorthernSkyRaidTools/BossTimelines/MidnightS2/NekzaliTheSoulcoiler.lua") end
    local env, n = sim.env, sim.nsi
    local lib = env.LibStub
    env.LibStub = function(name)
        if name == "AceComm-3.0" then return {RegisterComm=function() end} end
        return lib(name)
    end
    env.C_InstanceEncounter = {IsEncounterInProgress=function() return false end}
    env.GetServerTime = function() return math.floor(sim.now) end
    addon("NorthernSkyRaidTools/Practice.lua")
    addon("NorthernSkyRaidTools_UI/UI/EncounterAlerts/Preview.lua")
    function n:GetProfileKey() end
    function n:ShowPracticeStatus() end
    n:SetPracticeDisplayEnabled("PracticeReminders", false)
    return sim, n
end

local function StartPreview(n, encID, difficulty, speed, onStop)
    local first, last = n:GetPracticeRange(encID, difficulty, false)
    n.HidePracticeStatus = onStop or function() end
    return n:StartPractice(encID, difficulty, first or 0, last or 180, speed, false)
end

return function(test, new, bosses)
    test("Solo alerts-only practice pauses displays and audio, seeks and changes speed", function()
        for index, options in ipairs({{encounter=3540, defaults=false}, {encounter=1084, interface=16001, difficulty=9}}) do
            local s, n = PreviewWorld(new, options)
            local difficulty = n.ForeverEncounterAlertDifficulty or 16
            local stops = 0
            local function Stopped() stops = stops + 1 end
            s.env.NSRT.ReminderSettings.TTSOverSoundfile = true
            s.env.NSRT.EncounterAlerts[options.encounter] = {[difficulty]={
                marker={enabled=true, timers={10,20}, dur=8, sticky=0, DisplayType="Circle",
                    text="Move", TTS="Move", TTSTimer=4, countdown=2},
            }}
            assert(StartPreview(n, options.encounter, difficulty, 1, Stopped))
            n:SetEncounterPreviewPaused(true)
            s:advance(10)
            assert(n.EncounterPreview.pausedAt == 0 and not n.Practice.raid and #s.alerts == 0)
            n:SeekEncounterPreview(4)
            local info, frame = next(n.EncounterPreview.frames)
            assert(info and frame.Swipe:IsPaused())
            n:SetEncounterPreviewSpeed(4)
            s:advance(30)
            assert(n.EncounterPreview.pausedAt == 4 and not s.alerts[1].hide and #s.sounds == 0)
            n:SetEncounterPreviewPaused(false)
            s:advance(30.5)
            assert(not frame.Swipe:IsPaused() and #s.sounds == 1 and s.sounds[1].text == "Move")
            n:SetEncounterPreviewPaused(true)
            n:SeekEncounterPreview(15)
            n:StopPractice()
            s:advance(50)
            assert(not n.EncounterPreview and stops == 1 and #s.sounds == 1 and not frame.Swipe:IsPaused())
            assert(StartPreview(n, options.encounter, difficulty, 8, Stopped))
            s:advance(50.5)
            assert(not n.EncounterPreview.pausedAt and #s.alerts == 3)
            n:SetEncounterPreviewPaused(true)
            n:SeekEncounterPreview(20)
            assert(not n.EncounterPreview and stops == 2)
        end
    end)

    test("Oracle preview anchors the first beam and all three Interrupt Adds warnings to Cosmic Release", function()
        for difficulty, release in pairs({[15] = 234.65, [16] = 248}) do
            for index, speed in ipairs({1, 8}) do
                local s, n = PreviewWorld(new, {encounter = 3544, difficulty = difficulty})
                assert(StartPreview(n, 3544, difficulty, speed))
                s:advance((release - 0.1) / speed)
                assert(n.EncounterPreview.phase == 1.6)
                s:advance((release + 0.1) / speed)
                assert(n.EncounterPreview.phase == 2)
                s:advance((release + 8) / speed)
                local beam = s.alerts[#s.alerts]
                assert(beam.id == "DesolationBeam" and math.abs(beam.time * speed - release - 7.6) < 0.001)
                s:advance((release + 191) / speed)
                local waves = 0
                for row, alert in ipairs(s.alerts) do
                    if alert.id == "DevourSoul" and alert.time * speed > release then
                        local impact = release + 50 + waves * 70
                        assert(alert.text == "Interrupt Adds" and not alert.tts)
                        assert(math.abs(alert.time * speed - impact + 8) < 0.001)
                        assert(math.abs(alert.hide * speed - impact) < 0.001)
                        waves = waves + 1
                    end
                end
                assert(waves == 3)
                n:StopPractice()
            end
        end
    end)

    test("Boss preview bypasses conditions without executing them, respects load and leaves live state alone", function()
        local s, n = PreviewWorld(new, {encounter = 3540, difficulty = 15, role = "TANK", defaults = false})
        local alerts = {
            pass = {enabled = true, timers = {6}, dur = 4, text = "Tank", internalID = "pass",
                loadConditions = {Roles = {TANK = true}, Difficulties = {["16"] = true}, EncounterIDs = {[3540] = true}},
                isConditional = {func = [[error("condition executed")]]}},
            wrongRole = {enabled = true, timers = {6}, loadConditions = {Roles = {HEALER = true}}},
            wrongBoss = {enabled = true, timers = {6}, loadConditions = {EncounterIDs = {[3545] = true}}},
            wrongDifficulty = {enabled = true, timers = {6}, loadConditions = {Difficulties = {[15] = true}}},
            disabled = {enabled = false, timers = {6}},
        }
        s.env.NSRT.EncounterAlerts[3540] = {[16] = alerts}
        s.env.NSRT.ReminderSettings.UseTLAlerts = true
        s.env.C_AddOns.IsAddOnLoaded = function() return true end
        local stops = 0
        assert(StartPreview(n, 3540, 16, 1, function() stops = stops + 1 end))
        s:advance(7)
        assert(#s.alerts == 1 and s.alerts[1].id == "pass" and s.alerts[1].time == 2)
        assert(stops == 1 and not n.EncounterPreview and not n.EncounterID and not n.Phase and not n.ProcessedReminder)
        assert(alerts.pass.isConditional and not alerts.pass.previewSpeed and not alerts.pass.time)
        alerts.pass.enabled = false
        assert(not StartPreview(n, 3540, 16, 1))
        assert(not StartPreview(n, 3540, 15, 1))
    end)

    test("Boss preview scales frame clocks, bar ticks, TTS and spoken countdown at all four speeds", function()
        for index, speed in ipairs({1, 2, 4, 8}) do
            local s, n = PreviewWorld(new, {encounter = 3540, defaults = false})
            s.env.NSRT.ReminderSettings.TTSOverSoundfile = true
            local bar = {enabled = true, internalID = "bar", text = "Dodge", timers = {10}, dur = 8,
                DisplayType = "Bar", Ticks = {4}, TTS = "Move", TTSTimer = 6, countdown = 2, sticky = 0}
            s.env.NSRT.EncounterAlerts[3540] = {[16] = {bar = bar}}
            assert(StartPreview(n, 3540, 16, speed))
            s:advance(6.3 / speed)
            local a = s.alerts[1]
            assert(a.time == 2 / speed and a.duration == 8 / speed and a.lines[1][3] == "8")
            assert(math.abs(a.ticks[1].hide - 6 / speed) < 0.026 and bar.Ticks[1] == 4)
            assert(s.sounds[1].text == "Move" and s.sounds[1].time == 3.75 / speed)
            s:advance(11 / speed)
            assert(s.sounds[2].text == "2" and s.sounds[2].time == 7.75 / speed)
            assert(s.sounds[3].text == "1" and s.sounds[3].time == 8.75 / speed)
            assert(a.hide == 10 / speed and not n.EncounterPreview)
        end
    end)

    test("Live speed changes preserve the bar and reschedule only pending speech and ticks", function()
        local s, n = PreviewWorld(new, {encounter = 3540, defaults = false})
        s.env.NSRT.ReminderSettings.TTSOverSoundfile = true
        local bar = {enabled = true, text = "Dodge", timers = {10, 18}, dur = 8, DisplayType = "Bar",
            Ticks = {4}, TTS = "Move", TTSTimer = 6, countdown = 2, sticky = 0}
        s.env.NSRT.EncounterAlerts[3540] = {[16] = {bar = bar}}
        local stops = 0
        assert(StartPreview(n, 3540, 16, 1, function() stops = stops + 1 end))
        local preview = n.EncounterPreview
        s:advance(3)
        n:SetEncounterPreviewSpeed(4)
        local first = s.alerts[1]
        assert((s.now - preview.startTime) * preview.speed == 3 and not first.hide)
        assert(first.progress[#first.progress][2] == 2.75 and first.progress[#first.progress][3] == 2)
        s:advance(4)
        assert(#s.sounds == 1 and s.sounds[1].time == 3.1875 and s.sounds[1].text == "Move")
        assert(first.ticks[1].hide == 3.75)
        n:SetEncounterPreviewSpeed(2)
        s:advance(4.5)
        assert(#s.sounds == 2 and s.sounds[2].time == 4.375 and s.sounds[2].text == "2")
        n:SetEncounterPreviewSpeed(1)
        s:advance(6.5)
        assert(#s.sounds == 3 and s.sounds[3].time == 5.25 and s.sounds[3].text == "1")
        assert(first.hide == 6.5 and #s.alerts == 2 and s.alerts[2].time == 6.5)
        n:SetEncounterPreviewSpeed(8)
        s:advance(8)
        assert(s.alerts[2].hide == 7.5 and #s.sounds == 6 and s.sounds[4].time == 6.71875)
        assert(not n.EncounterPreview and stops == 1 and not next(s.timers))
        n:SetEncounterPreviewSpeed(2)
        assert(not n.EncounterPreview and not bar.previewSpeed and bar.dur == 8)
    end)

    test("Speed changes after seeking preserve cooldowns and future Forever phases", function()
        for index, kind in ipairs({"Icon", "Circle"}) do
            local s, n = PreviewWorld(new, {encounter = 1084, interface = 16001, difficulty = 9})
            local alert = {enabled = true, text = "Go", dur = 4, sticky = 0, DisplayType = kind, spellID = 123,
                HideSwipe = false, phaseTimers = {[1] = {-2, 6}, [2] = {6}}, loadConditions = {Difficulties = {[9] = true}}}
            s.env.NSRT.EncounterAlerts[1084] = {[0] = {test = alert}}
            assert(StartPreview(n, 1084, 0, 1))
            s:advance(1)
            n:SetEncounterPreviewSpeed(8)
            assert((s.now - n.EncounterPreview.startTime) * 8 == -5)
            s:advance(2)
            assert(s.alerts[1].hide == 1.375 and s.alerts[2].duration == 0.5)
            n:SeekEncounterPreview(12)
            n:SetEncounterPreviewSpeed(2)
            local active = s.alerts[3]
            local swipe = active.progress[#active.progress]
            assert(n.EncounterPreview.phase == 2 and swipe[2] == 1 and swipe[3] == 2)
            n:SeekEncounterPreview(9)
            s:advance(3)
            assert(s.alerts[4].time == 2.5 and s.alerts[4].duration == 2)
            s:emit("PLAYER_REGEN_DISABLED")
            s:advance(10)
            assert(not n.EncounterPreview and not next(s.timers))
        end
    end)

    test("Changing speed during Get Safe keeps its waiting display until descent", function()
        local s, n = PreviewWorld(new, {encounter = 3540})
        for key, alert in pairs(n:GetEncounterAlertsForDifficulty(3540, 16)) do alert.enabled = key == "GetSafe" end
        assert(StartPreview(n, 3540, 16, 1))
        n:SeekEncounterPreview(164)
        s:advance(1)
        n:SetEncounterPreviewSpeed(8)
        s:advance(3)
        assert(n.EncounterPreview.phase == 2 and #s.alerts == 2)
        assert(s.alerts[1].hide == s.alerts[2].time and math.abs(s.alerts[2].time - 2.925) < 0.001)
        n:SetEncounterPreviewSpeed(1)
        s:advance(7.1)
        assert(math.abs(s.alerts[2].hide - 7) < 0.026 and #s.sounds == 1)
        n:StopPractice()
    end)

    test("Seeking restores bar progress and replays only future cues at every speed", function()
        for index, speed in ipairs({1, 2, 4, 8}) do
            local note = "EncounterID:3540;\ntime:9;dur:6;text:Note;tag:everyone;\n"
            local s, n = PreviewWorld(new, {encounter = 3540, defaults = false, note = note})
            s.env.NSRT.ReminderSettings.TTSOverSoundfile = true
            local bar = {enabled = true, text = "Dodge", timers = {10, 30}, dur = 8, DisplayType = "Bar",
                Ticks = {4}, TTS = "Move", TTSTimer = 6, countdown = 2, sticky = 0}
            s.env.NSRT.EncounterAlerts[3540] = {[16] = {bar = bar}}
            local stops = 0
            assert(StartPreview(n, 3540, 16, speed, function() stops = stops + 1 end))
            s:advance(3 / speed)
            n:SeekEncounterPreview(28)
            local a = s.alerts[2]
            assert(a.id == "bar" and a.duration == 2 / speed and a.ticks[1].hide == s.now)
            assert(a.progress[#a.progress][2] == s.now - 6 / speed and a.progress[#a.progress][3] == 8 / speed)
            s:advance(4 / speed)
            assert(#s.sounds == 1 and s.sounds[1].text == "1" and s.sounds[1].time == 3.75 / speed)
            n:SeekEncounterPreview(3)
            assert(a.hide == s.now and s.alerts[3].duration == 7 / speed)
            s:advance(11 / speed)
            assert(#s.sounds == 4 and s.sounds[2].text == "Move" and s.sounds[2].time == 4.75 / speed)
            assert(s.sounds[3].text == "2" and s.sounds[4].text == "1")
            n:SeekEncounterPreview(0)
            s:advance(13 / speed)
            assert(#s.alerts == 4 and s.alerts[4].duration == 8 / speed)
            n:SeekEncounterPreview(99)
            s:advance(50)
            assert(stops == 1 and not n.EncounterPreview and #s.sounds == 4 and not next(n.ReminderSoundTimers))
            assert(n.Reminder == note and not n.ProcessedReminder)
        end
    end)

    test("Seeking exactly to a fractional speech cue still plays it", function()
        local s, n = PreviewWorld(new, {encounter = 3540, difficulty = 15, role = "TANK"})
        for key, alert in pairs(n:GetEncounterAlertsForDifficulty(3540, 15)) do alert.enabled = key == "Taunt" end
        assert(StartPreview(n, 3540, 15, 8))
        n:SeekEncounterPreview(335.22)
        s:advance(0.01)
        assert(#s.sounds == 1)
        n:SeekEncounterPreview(335.23)
        s:advance(0.02)
        assert(#s.sounds == 1)
        n:StopPractice()
    end)

    test("Enabling alerts mid-descent restores the waiting Get Safe and its timed phase without replaying speech", function()
        local s, n = PreviewWorld(new, {encounter = 3540})
        for key, alert in pairs(n:GetEncounterAlertsForDifficulty(3540, 16)) do alert.enabled = key == "GetSafe" end
        n:SetPracticeDisplayEnabled("PracticeAlerts", false)
        assert(StartPreview(n, 3540, 16, 8))
        n:SeekEncounterPreview(170)
        assert(#s.alerts == 0)
        n:SetPracticeDisplayEnabled("PracticeAlerts", true)
        assert(#s.alerts == 1 and s.alerts[1].duration == 0)
        n:SetPracticeDisplayEnabled("PracticeAlerts", false)
        s:advance(12 / 8)
        assert(s.alerts[1].hide and #s.alerts == 1 and n.EncounterPreview.phase == 2)
        n:SetPracticeDisplayEnabled("PracticeAlerts", true)
        assert(#s.alerts == 2 and s.alerts[2].duration == 3 / 8)
        s:advance(16 / 8)
        assert(s.alerts[2].hide and #s.sounds == 0)
        n:StopPractice()
    end)

    test("Seeking through Azhemoth descent restores waiting and timed Get Safe without stale speech", function()
        local s, n = PreviewWorld(new, {encounter = 3540})
        local alerts = n:GetEncounterAlertsForDifficulty(3540, 16)
        for key, alert in pairs(alerts) do alert.enabled = key == "GetSafe" end
        assert(StartPreview(n, 3540, 16, 8))
        n:SeekEncounterPreview(182)
        assert(n.EncounterPreview.phase == 2 and s.alerts[1].duration == 3 / 8)
        n:SeekEncounterPreview(170)
        assert(n.EncounterPreview.phase == 1 and s.alerts[2].duration == 0)
        s:advance(12 / 8)
        assert(s.alerts[2].hide == s.alerts[3].time and #s.sounds == 0)
        n:SeekEncounterPreview(180.4)
        assert(n.EncounterPreview.phase == 2 and #s.alerts == 4)
        n:SeekEncounterPreview(164)
        s:advance(34 / 8)
        assert(#s.sounds == 1 and s.sounds[1].text == "Get Safe" and s.alerts[6].hide)
        n:StopPractice()
    end)

    test("Forever seeking respects pre-pull, sticky phase boundaries and current load", function()
        local s, n = PreviewWorld(new, {encounter = 1084, interface = 16001, difficulty = 9})
        local alert = {enabled = true, text = "Go", dur = 4, sticky = 5, phaseTimers = {[1] = {-2, 6}, [2] = {6}},
            loadConditions = {Difficulties = {[9] = true}}}
        s.env.NSRT.EncounterAlerts[1084] = {[0] = {test = alert}}
        assert(StartPreview(n, 1084, 0, 8))
        n:SeekEncounterPreview(12)
        assert(n.EncounterPreview.phase == 2 and s.alerts[2].duration == 2 / 8)
        n:SeekEncounterPreview(7)
        assert(n.EncounterPreview.phase == 1 and not s.alerts[3].hide)
        n:SeekEncounterPreview(8)
        assert(n.EncounterPreview.phase == 2 and s.alerts[3].hide and #s.alerts == 3)
        n:SeekEncounterPreview(-99)
        assert(n.EncounterPreview.startTime == 6 / 8 and s.alerts[4].duration == 4 / 8)
        n:SeekEncounterPreview(-4)
        assert(s.alerts[5].duration == 2 / 8)
        alert.loadConditions.Difficulties = {[186] = true}
        n:SeekEncounterPreview(3)
        assert(#s.alerts == 5 and s.alerts[5].hide)
        s:emit("PLAYER_REGEN_DISABLED")
        n:SeekEncounterPreview(4)
        assert(not n.EncounterPreview)
    end)

    test("Boss preview stops cleanly on request, pull, combat, zone change and real encounter", function()
        for index, event in ipairs({"stop", "pull", "PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD", "ENCOUNTER_START"}) do
            local s, n = PreviewWorld(new, {encounter = 3540, defaults = false})
            function n:CacheUnitFrames() end
            s.env.NSRT.EncounterAlerts[3540] = {[16] = {test = {enabled = true, internalID = "test", text = "Go",
                timers = {6, 32}, dur = 6, TTS = "Stale", TTSTimer = 0, countdown = 3}}}
            local stops = 0
            assert(StartPreview(n, 3540, 16, 1, function() stops = stops + 1 end))
            s:advance(3)
            assert(#s.sounds == 1)
            if event == "stop" then n:StopPractice()
            elseif event == "pull" then n:HideAllReminders()
            elseif event == "ENCOUNTER_START" then
                s.env.NSRT.EncounterAlerts[3540] = nil
                s:start()
                assert(not StartPreview(n, 3540, 16, 1))
                s:stop(false)
            else s:emit(event) end
            n:StopPractice()
            s:advance(40)
            assert(stops == 1 and not n.EncounterPreview and s.alerts[1].hide == 3)
            assert(#s.sounds == 1 and #s.alerts == 1)
            n.PrePullTimerEndTime = 45
            assert(not StartPreview(n, 3540, 16, 8))
        end
    end)

    test("Boss preview uses fractional phases and adjusted boss timelines", function()
        local s, n = PreviewWorld(new, {encounter = 3470, defaults = false})
        s.env.NSRT.EncounterAlerts[3470] = {[16] = {test = {enabled = true, internalID = "test", dur = 6, text = "Go",
            phaseTimers = {[1] = {-2, 10}, [1.5] = {8}, [2] = {10}}}}}
        s.env.NSRT.PhaseTimings = {[3470] = {[1.5] = 100, [2] = 200}}
        assert(StartPreview(n, 3470, 16, 8))
        assert(n.EncounterPreview.startTime == 1)
        s:advance(15)
        assert(n.EncounterPreview.phase == 1.5)
        s:advance(28)
        assert(#s.alerts == 4 and s.alerts[1].time == 0 and s.alerts[2].time == 1.5)
        assert(s.alerts[3].time == 13.75 and s.alerts[4].time == 26.5)
    end)

    test("Previous seasons preview ordinary imported timers without special estimates", function()
        for index, case in ipairs({{id = 3177, key = "Knock", start = 7}, {id = 3470, key = "Debuffs", start = 6.5}}) do
            local s, n = PreviewWorld(new, {encounter = case.id, difficulty = 16})
            assert(StartPreview(n, case.id, 16, 8))
            s:advance(1)
            assert(s.alerts[1].id == case.key and s.alerts[1].time == case.start / 8)
            n:StopPractice()
        end
    end)

    local unfinished = {[3549] = true, [3547] = true}
    for bossIndex, id in ipairs(bosses.CurrentEncounterIDList) do
        test(("8x preview %d %s"):format(id, bosses.BossNames[id]), function()
            local report = {}
            for difficulty = 15, 16 do
                local name = difficulty == 15 and "Heroic" or "Mythic"
                local count, previews, displayed = 0, 0, {}
                for index, role in ipairs({"TANK", "HEALER", "DAMAGER"}) do
                    local s, n = PreviewWorld(new, {encounter = id, difficulty = difficulty, role = role, group = index})
                    local alerts = n:GetEncounterAlertsForDifficulty(id, difficulty) or {}
                    local seen, expected = {}, {}
                    for key, alert in pairs(alerts) do
                        if index == 1 then count = count + 1 end
                        local excluded = (id == 3546 and key == "WarderEnergy") or (id == 3541 and key == "Lines")
                        if not excluded and alert.enabled and n:EvaluateLoad(alert, false, false, id) then
                            expected[key] = true
                        end
                    end
                    function n:StartArchaedasWarderEnergy() error("positioning widget opened during playback") end
                    local loaded = next(expected) ~= nil
                    assert(StartPreview(n, id, difficulty, 8) == loaded, name .. " " .. role)
                    if loaded then
                        previews = previews + 1
                        s:advance(n.EncounterPreview.duration / 8 + 1)
                    end
                    assert(not n.EncounterPreview and not n.Phase and not n.EncounterID)
                    for row, a in ipairs(s.alerts) do
                        assert(a.hide and a.hide > a.time, id .. " left an invalid " .. a.id)
                        seen[a.id] = true
                        displayed[a.id] = true
                    end
                    for key in pairs(alerts) do
                        assert(seen[key] == expected[key], name .. " " .. role .. " " .. key)
                    end
                end
                if count == 0 then
                    assert(unfinished[id], name .. " missing all alert definitions")
                    report[#report + 1] = name .. " EMPTY (not yet implemented)"
                else
                    assert(previews > 0, name .. " no role could preview any alerts")
                    local played = 0
                    for key in pairs(displayed) do played = played + 1 end
                    report[#report + 1] = ("%s %d/%d alerts shown, %d/3 roles"):format(name, played, count, previews)
                end
            end
            print("    " .. id .. "  " .. table.concat(report, " | "))
        end)
    end

    test("Azhemoth previews Sling circles at shot times and respects load filters", function()
        for index, speed in ipairs({1, 8}) do
            local s, n = PreviewWorld(new, {encounter = 3540, difficulty = 15, role = "DAMAGER"})
            local alert = n:GetEncounterAlertsForDifficulty(3540, 15).CrystalTargeted
            assert(StartPreview(n, 3540, 15, speed))
            s:advance(420 / speed)
            local count = 0
            local impacts = {24.2, 56, 88, 179.28, 211.08, 243.08, 354.47, 386.27, 418.27}
            for i, entry in ipairs(s.alerts) do
                if entry.id == "CrystalTargeted" then
                    count = count + 1
                    assert(entry.kind == "Circle" and entry.duration == 7.5 / speed)
                    assert(math.abs(entry.time - (impacts[count] - 7.5) / speed) < 0.001)
                    assert(math.abs(entry.hide - impacts[count] / speed) < 0.026)
                end
            end
            assert(count == #impacts)
            n:StopPractice()
            alert.loadConditions = {Roles = {TANK = true}}
            local previous = #s.alerts
            assert(StartPreview(n, 3540, 15, speed))
            s:advance(s.now + 25 / speed)
            for i = previous + 1, #s.alerts do assert(s.alerts[i].id ~= "CrystalTargeted") end
            n:StopPractice()
        end
    end)

    test("Azhemoth holds Get Safe until the estimated descent, then resumes without speaking twice", function()
        local s, n = PreviewWorld(new, {encounter = 3540})
        assert(StartPreview(n, 3540, 16, 8))
        s:advance(170 / 8)
        assert(n.EncounterPreview.phase == 1)
        s:advance(186 / 8)
        assert(n.EncounterPreview.phase == 2)
        local seen, spoken = {}, 0
        for index, alert in ipairs(s.alerts) do
            if alert.id == "GetSafe" then seen[#seen+1] = alert end
        end
        for index, cue in ipairs(s.sounds) do
            if cue.text == "Get Safe" then spoken = spoken + 1 end
        end
        assert(#seen == 2 and spoken == 1)
        assert(seen[1].time == 164.56 / 8 and seen[1].hide == seen[2].time and seen[2].time == 180.4 / 8)
        assert(math.abs(seen[2].hide - 185 / 8) < 0.026)
        n:StopPractice()
    end)

    test("Keth'rezar previews only the assigned slams and their directions, including at 8x", function()
        for index, speed in ipairs({1, 8}) do
            for group = 1, 6 do
                local s, n = PreviewWorld(new, {encounter = 3541, group = group})
                assert(StartPreview(n, 3541, 16, speed))
                s:advance(82 / speed)
                local first, second = group <= 2, group == 3 or group == 4
                local directions, soaks = 0, 0
                for row, alert in ipairs(s.alerts) do
                    if alert.id == "SlamDirection" then
                        directions = directions + 1
                        assert((alert.time * speed < 45) == first)
                    elseif alert.id == "FirstSoak" or alert.id == "SecondSoak" then
                        soaks = soaks + 1
                        assert(alert.text == "Soak" and (alert.id == "FirstSoak") == first)
                    elseif alert.id == "FirstTankSoak" then
                        assert(first)
                    elseif alert.id == "SecondTankSoak" then
                        assert(second)
                    end
                end
                assert(soaks == (group <= 4 and 1 or 0))
                assert(directions == (group <= 4 and 6 or 0) and #s.sounds == directions)
                n:StopPractice()
                s:advance(300)
                assert(#s.sounds == directions and not n.EncounterPreview)
            end
        end
    end)

    test("Mythic Keth'rezar rolls each pair independently and delays the opposite call", function()
        local s, n = PreviewWorld(new, {encounter = 3541})
        local rolls = 0
        s.env.math = setmetatable({random = function(limit)
            assert(limit == 2)
            rolls = rolls + 1
            return rolls == 1 and 2 or 1
        end}, {__index = math})
        assert(StartPreview(n, 3541, 16, 8))
        s:advance(31 / 8)
        assert(s.alerts[2].id == "FirstTankSoak" and s.alerts[2].hide == s.alerts[3].time)
        assert(s.alerts[3].text == "Left" and s.alerts[5].text == "Right")
        assert(s.alerts[7].text == "Right" and s.alerts[9].text == "Left")
        assert(s.sounds[2].time == 21.5 / 8)
        local originalRolls = rolls
        n:SeekEncounterPreview(19)
        assert(rolls == originalRolls and s.alerts[#s.alerts].text == "Left")
        n:StopPractice()
    end)

    test("Keth'rezar preview inverts direction and suppresses a shorter generic slam", function()
        local s, n = PreviewWorld(new, {encounter = 3541})
        local alerts = n:GetEncounterAlertsForDifficulty(3541, 16)
        alerts.FirstTankSoak.dur = 2
        alerts.SlamDirection.ShowOppositeDirection = true
        s.env.math = setmetatable({random = function() return 1 end}, {__index = math})
        assert(StartPreview(n, 3541, 16, 1))
        s:advance(20)
        assert(#s.alerts == 2 and s.alerts[2].id == "SlamDirection" and s.alerts[2].text == "Left")
        n:StopPractice()
    end)

    test("Keth'rezar preview keeps Lines if Targeted is disabled and replaces longer Lines on targeting", function()
        for index, enabled in ipairs({true, false}) do
            local s, n = PreviewWorld(new, {encounter = 3541})
            local alerts = n:GetEncounterAlertsForDifficulty(3541, 16)
            alerts.Lines.dur = 12
            alerts.Lines.sticky = 3
            alerts.LinesTargeted.enabled = enabled
            assert(StartPreview(n, 3541, 16, 8))
            s:advance(100 / 8)
            local lines, targeted
            for row, alert in ipairs(s.alerts) do
                if alert.id == "Lines" then lines = alert end
                if alert.id == "LinesTargeted" then targeted = alert end
            end
            if enabled then assert(targeted and lines.hide == targeted.time)
            else assert(not targeted and lines.hide >= 96.6 / 8) end
            n:SeekEncounterPreview(97)
            local visible = false
            for info, frame in pairs(n.EncounterPreview.frames) do
                if info.internalID == "Lines" and frame.info == info and frame:IsShown() then visible = true end
            end
            assert(visible == not enabled)
            n:StopPractice()
        end
    end)

    test("Forge Order preview keeps the full damage window except for the final Heroic bar", function()
        for difficulty = 15, 16 do
            local s, n = PreviewWorld(new, {encounter = 3542, difficulty = difficulty})
            local starts = difficulty == 15 and {112.81, 270.34, 428} or {122.76, 290.54, 458.22}
            assert(StartPreview(n, 3542, difficulty, 8))
            s:advance(510 / 8)
            local count = 0
            for row, alert in ipairs(s.alerts) do
                if alert.id == "DmgAmpTimer" then
                    count = count + 1
                    local duration = difficulty == 15 and count == 3 and 27 or 45
                    assert(alert.kind == "Bar" and math.abs(alert.time * 8 - starts[count]) < 0.001)
                    assert(math.abs((alert.hide - alert.time) * 8 - duration) < 0.001)
                end
            end
            assert(count == 3)
            n:StopPractice()
        end
    end)

    test("Archaedas 8x preview checks Bait, Mythic-only Eclipsed Lattice and P2 Soak-Spawn timings", function()
        for difficulty = 15, 16 do
            local s, n = PreviewWorld(new, {encounter = 3546, difficulty = difficulty})
            local alerts = n:GetEncounterAlertsForDifficulty(3546, difficulty)
            assert(not alerts.DirectiveWhirlwindEnd)
            if difficulty == 16 then assert(alerts.TransitionPuzzle.name == "Eclipsed Lattice") end
            assert(StartPreview(n, 3546, difficulty, 8))
            local phaseTwo = n.EncounterPreviewTimings[3546](difficulty).phases[2]
            s:advance((phaseTwo + 180) / 8)
            local impacts = difficulty == 15 and {49.3, 97.6, 144.8, 193.2} or {49.3, 97.3, 144.8, 192.8}
            local count, soaks = 0, 0
            local puzzle = false
            for row, alert in ipairs(s.alerts) do
                if alert.id == "DirectiveWhirlwindStart" then
                    count = count + 1
                    assert(alert.text == "Bait" and math.abs(alert.time * 8 + 6 - impacts[count]) < 0.001)
                elseif alert.id == "TransitionPuzzle" then
                    assert(not puzzle and alert.spell == 1336589 and alert.text == "Transition Puzzle" and not alert.tts)
                    assert(alert.time * 8 == 205 and alert.hide * 8 == 211)
                    puzzle = true
                elseif alert.id == "CorruptedMass" then
                    local impact = phaseTwo + (difficulty == 15 and 25.5 or 22) + soaks * 30
                    assert(alert.text == "Soak-Spawn" and alert.spell == 1323561)
                    assert(math.abs(alert.time * 8 + 8 - impact) < 0.001)
                    assert(math.abs(alert.hide * 8 - impact) < 0.001)
                    soaks = soaks + 1
                end
            end
            assert(count == 4 and puzzle == (difficulty == 16) and soaks == 6)
            n:StopPractice()
        end
    end)

    test("Gemellus preview rechecks disabled and deleted alerts before displaying them", function()
        local s, n = PreviewWorld(new, {encounter = 3545})
        local alerts = n:GetEncounterAlertsForDifficulty(3545, 16)
        assert(StartPreview(n, 3545, 16, 8))
        alerts.GravityPulse.enabled = false
        alerts.GravityPulseChannel = nil
        s:advance(30 / 8)
        for index, alert in ipairs(s.alerts) do assert(not alert.id:find("GravityPulse")) end
        assert(#s.sounds == 0)
        n:StopPractice()
    end)

    test("Forever boss preview uses shared custom alerts and separates unknown phases", function()
        local s, n = PreviewWorld(new, {encounter = 1084, interface = 16001, difficulty = 9})
        s.env.NSRT.EncounterAlerts[1084] = {[0] = {test = {enabled = true, internalID = "test", dur = 4, text = "Go",
            phase = {1, 2}, timers = {6}, loadConditions = {Difficulties = {[9] = true}}}}}
        assert(StartPreview(n, 1084, 0, 8))
        s:advance(3)
        assert(#s.alerts == 2 and s.alerts[1].time == 0.25 and s.alerts[2].time > s.alerts[1].hide)
    end)
end
