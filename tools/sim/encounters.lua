-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function checkAlerts(sim, id, expected)
    local count = 0
    for index, alert in ipairs(sim.alerts) do
        if alert.id == id then
            count = count + 1
            local entry = expected[count]
            assert(entry, ("unexpected %s at %.3fs"):format(id, alert.time))
            assert(math.abs(alert.time - entry[1]) < 0.001 and math.abs(alert.duration - entry[2]) < 0.001,
                ("%s #%d expected %.3fs for %.3fs, got %.3fs for %.3fs"):format(
                    id, count, entry[1], entry[2], alert.time, alert.duration))
        end
    end
    assert(count == #expected, ("%s expected %d displays, got %d"):format(id, #expected, count))
end

return function(test, new)
    test("Oracle starts P2 on the first boss1 cast in P1.6 and keeps the original alert impacts", function()
        for index, difficulty in ipairs({15, 16}) do
            local sim = new{encounter = 3544, difficulty = difficulty, defaults = difficulty == 15}
            local n = sim.nsi
            for attempt = 1, 2 do
                local start = sim.now
                sim:start()
                sim:advance(start + 126)
                for id, duration in ipairs({64, 18, 5, 13}) do sim:timeline(id, duration) end
                sim:emit("UNIT_SPELLCAST_START", "boss1")
                assert(n.Phase == 1.5)
                sim:advance(start + 179.28)
                for id, duration in ipairs({64, 10, 4}) do sim:timeline(4 + id, duration) end
                sim:emit("UNIT_SPELLCAST_START", "boss2")
                sim:emit("UNIT_SPELLCAST_SUCCEEDED", "boss1")
                assert(n.Phase == 1.6)
                if attempt == 1 then
                    sim:advance(start + 240.65)
                    for id, duration in ipairs({60, 28, 40, 20}) do sim:timeline(7 + id, duration) end
                    assert(n.Phase == 1.6)
                else
                    local release = start + 234.658
                    sim:advance(release)
                    sim:emit("UNIT_SPELLCAST_START", "boss1")
                    assert(n.Phase == 2 and n.PhaseSwapTime == release)
                    sim:advance(release + 6)
                    for id, duration in ipairs({60, 28, 40, 20}) do sim:timeline(7 + id, duration) end
                    sim:emit("UNIT_SPELLCAST_START", "boss1")
                    assert(n.PhaseSwapTime == release)
                    sim:advance(release + 21)
                    checkAlerts(sim, "DesolationBeam", difficulty == 15 and {{release + 7.6, 8}} or {})
                    local lastGlow = #sim.glows
                    sim:advance(release + 216)
                    local offsets = {45, 75, 115, 145, 185, 215}
                    local changes = 0
                    for row = lastGlow + 1, #sim.glows do
                        local glow = sim.glows[row]
                        if glow.key == "TheOracleDevourSoul" then
                            changes = changes + 1
                            assert(glow.active == (changes % 2 == 1))
                            assert(math.abs(glow.time - release - offsets[changes]) < 0.001)
                        end
                    end
                    assert(changes == #offsets)
                end
                sim:stop(false)
                assert(not n.EncounterFrames.OracleCosmicRelease:IsEventRegistered("UNIT_SPELLCAST_START"))
            end
        end
    end)

    local cases = {
        {name = "Heroic", difficulty = 15, descent = 120, duration = 96, burst = 141.25, offset = 1.25,
            spawn = 157.25, shoot = 165.45, lines = {{16.4, 7.8}, {48.2, 7.8}, {80.2, 7.8}, {157.65, 7.8}}},
        {name = "Mythic", difficulty = 16, descent = 150, duration = 120, burst = 167.5, offset = -1.5,
            spawn = 186.4, shoot = 194.5, lines = {{19.2, 7.8}, {53.2, 7.8}, {87.2, 7.8}, {186.7, 7.8}}},
    }
    for index, case in ipairs(cases) do
        test(case.name .. " Azhemoth corrects crystal windows and reminders after descent", function()
            local sim = new{encounter = 3540, difficulty = case.difficulty, defaults = true}
            local n = sim.nsi
            sim:start()
            sim:unit("boss1", {exists = true})
            sim:advance(case.descent - 10)
            sim:unit("boss2", {exists = true})
            sim:timeline(1, 15)
            sim:advance(case.descent - 2)
            sim:unit("boss2", {exists = false})
            sim:emit("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
            sim:advance(case.descent - 1)
            sim:emit("ENCOUNTER_WARNING", {duration = 3.5, severity = sim.env.Enum.EncounterEventSeverity.Medium})
            assert(n.Phase == 1, "warning alone advanced Azhemoth")
            sim:advance(case.descent)
            sim:emit("UNIT_SPELLCAST_START", "boss1")
            assert(n.Phase == 2 and n.PhaseSwapTime == case.descent, "descent did not anchor phase 2")
            checkAlerts(sim, "GetSafe", {{case.descent - 2, 0}, {case.descent, 4.6}})

            -- The first event anchors the correction, even when the matching duration arrives last.
            sim:advance(case.burst)
            for id = 2, 5 do sim:timeline(id, id + 20) end
            assert(not n.AzhemothTimingConfirmed, "confirmed without the difficulty-specific duration")
            sim:advance(case.burst + 0.2)
            sim:timeline(6, case.duration)
            assert(n.AzhemothTimingConfirmed and n.AzhemothTimerOffset == case.offset,
                ("expected offset %s, got %s"):format(case.offset, tostring(n.AzhemothTimerOffset)))
            sim:advance(case.spawn - 0.01)
            assert(not n.AzhemothCrystalsActive, "crystals opened early")
            sim:advance(case.spawn + 0.01)
            assert(n.AzhemothCrystalsActive, "corrected crystal window did not open")
            sim:advance(case.shoot - 0.01)
            assert(n.AzhemothCrystalsActive, "crystals closed early")
            sim:advance(case.shoot + 0.01)
            assert(not n.AzhemothCrystalsActive, "corrected crystal window did not close")
            checkAlerts(sim, "CrystalShoot", case.lines)
            sim:stop(false)
            assert(not n.AzhemothGetSafe and not n.AzhemothTimerOffset, "descent state survived wipe")
        end)

        test(case.name .. " Azhemoth cancels pending crystals on wipe and immediate repull", function()
            local sim = new{encounter = 3540, difficulty = case.difficulty, defaults = true}
            local n = sim.nsi
            sim:start()
            sim:advance(10)
            sim:stop(false)
            sim:start()
            sim:advance(20)
            assert(n.Phase == 1 and not n.AzhemothCrystalsActive, "old crystal timer fired on repull")
            checkAlerts(sim, "CrystalShoot", {})
            sim:advance(30)
            assert(n.AzhemothCrystalsActive, "repull crystal window did not open")
            checkAlerts(sim, "CrystalShoot", {{10 + case.lines[1][1], 7.8}})
            sim:stop(false)
            assert(not n.AzhemothCrystalsActive and not n.AzhemothCrystalTimers, "wipe left crystals active")
        end)
    end

    test("Azhemoth Sling listens for one personal warning per crystal window without timeline events", function()
        local sim = new{encounter = 3540, difficulty = 16}
        local settings = sim.env.NSRT.ReminderSettings.CircleSettings
        settings.Size, settings.FontSize, settings.TextFormat = 135, 21, "%text [%p]"
        local medium = {duration = 3.5, severity = sim.env.Enum.EncounterEventSeverity.Medium}
        sim:start()
        sim:advance(10.5)
        sim:emit("ENCOUNTER_WARNING", medium)
        sim:advance(19.46)
        local events = sim.nsi.EncounterFrames.AzhemothCrystalTargeted.events
        assert(events.ENCOUNTER_WARNING and not events.ENCOUNTER_TIMELINE_EVENT_ADDED)
        sim:emit("ENCOUNTER_WARNING", {duration = 3.5, severity = 2})
        sim:emit("ENCOUNTER_WARNING", {duration = 10, severity = medium.severity})
        checkAlerts(sim, "CrystalTargeted", {})
        sim:emit("ENCOUNTER_WARNING", medium)
        local circle = sim.alerts[#sim.alerts]
        assert(circle.kind == "Circle" and circle.text == "Targeted" and circle.spell == 1308553)
        local frame = sim.nsi.ReminderCircle[1]
        assert(frame.width == settings.Size and frame.height == settings.Size and frame.Text.size == settings.FontSize)
        assert(circle.lines[1][2] == "Targeted [8]" and not circle.tts)
        sim:emit("ENCOUNTER_WARNING", medium)
        sim:advance(34)
        assert(math.abs(circle.hide - 26.96) < 0.026)
        sim:emit("ENCOUNTER_WARNING", medium)
        sim:advance(53.5)
        sim:emit("ENCOUNTER_WARNING", medium)
        sim.env.NSRT.EncounterAlerts[3540] = nil
        sim:advance(87.5)
        sim:emit("ENCOUNTER_WARNING", medium)
        sim:stop(false)
        checkAlerts(sim, "CrystalTargeted", {{19.46, 7.5}, {53.5, 7.5}})
        assert(not next(sim.nsi.EncounterFrames.AzhemothCrystalTargeted.events))
    end)

    test("Mythic Gemellus speaks only the Gravity Pulse pre-alert when the cast is late", function()
        local sim = new{encounter = 3545, difficulty = 16}
        sim:start()
        sim:advance(0.02)
        sim:timeline(422, 22)
        sim:advance(23.22)
        sim:timeline(432, 46)
        sim:state(422, 2)
        sim:advance(63)
        checkAlerts(sim, "GravityPulse", {{15.02, 8}, {23.22, 1}, {62.22, 8}})
        checkAlerts(sim, "GravityPulseChannel", {{24.22, 2}})
        local cues = {}
        for index, cue in ipairs(sim.sounds) do
            if cue.text == "Pushback" or cue.file == "Pushback.ogg" then
                cues[#cues+1] = cue.time
            end
        end
        assert(#cues == 2 and math.abs(cues[1]-15.02) < 0.001 and math.abs(cues[2]-62.22) < 0.001,
            "unexpected Pushback audio at " .. table.concat(cues, ", "))
        sim:stop(false)
    end)

    test("Raid group loads also require matching player filters on Retail and Forever", function()
        for index, options in ipairs({{encounter=3540}, {encounter=1084, interface=16002, difficulty=9}}) do
            local s = new(options)
            local alert = {loadConditions={Groups={[1]=true, [6]=true}, Roles={DAMAGER=true}}}
            for group = 1, 7 do
                options.group = group
                assert(s.nsi:EvaluateLoad(alert) == (group == 1 or group == 6))
            end
            options.group = 6
            alert.loadConditions.Roles = {TANK=true}
            assert(not s.nsi:EvaluateLoad(alert))
            alert.loadConditions.Roles = nil
            alert.loadConditions.Groups = {}
            options.group = 7
            assert(s.nsi:EvaluateLoad(alert))
        end
    end)

    test("Keth'rezar soaks use only the Load tab for groups and keep Heroic unrestricted", function()
        local s = new{encounter=3541}
        local n = s.nsi
        local mythic = n:GetEncounterAlertsForDifficulty(3541, 16)
        local heroic = n:GetEncounterAlertsForDifficulty(3541, 15)
        for index, key in ipairs({"FirstSoak", "SecondSoak", "FirstTankSoak", "SecondTankSoak"}) do
            local alert, other = mythic[key], heroic[key]
            assert(not alert.extraOptions and not other.extraOptions)
            local first = index % 2 == 1
            for group = 1, 6 do
                s.options.group = group
                assert(n:EvaluateLoad(alert) == (group <= 4 and (group <= 2) == first))
                assert(n:EvaluateLoad(other))
            end
            if index <= 2 then
                n:TranslateEncounterAlert(3541, key, alert, "enUS")
                assert(alert.text == "Soak" and alert.textColors[1] == 0 and alert.textColors[2] == 1)
                assert(other.text == (index == 1 and "First Soak" or "Second Soak"))
                assert(other.textColors[index == 1 and 2 or 1] == 1)
            end
            other.loadConditions = {Roles={DAMAGER=true}}
            n:SaveAlertData(alert, "loadConditions", {Groups={[2]=true, [5]=true, [6]=true}}, 3541, 16, key, true)
            assert(other.loadConditions.Roles.DAMAGER and not other.loadConditions.Groups)
            n:SaveAlertData(other, "loadConditions", {Roles={DAMAGER=true}})
            assert(s.env.NSAPI:SaveAlertData(3541, 15, key, "loadConditions", nil))
            assert(not other.loadConditions and not alert.loadConditions.Roles)
            for group = 1, 6 do
                s.options.group = group
                assert(n:EvaluateLoad(alert) == (group == 2 or group >= 5))
            end
            n:SaveAlertData(alert, "loadConditions", {Groups={}}, 3541, 16, key, true)
            s.options.group = 1
            assert(n:EvaluateLoad(alert))
        end
    end)

    test("Mythic Keth'rezar filters both soak batches including paired directions and voice", function()
        for group = 1, 6 do
            local sim = new{encounter=3541, group=group}
            sim:start()
            sim:advance(18)
            sim:emit("CHAT_MSG_RAID")
            sim:advance(59)
            sim:emit("CHAT_MSG_YELL")
            sim:advance(65)
            local first, second = group <= 2, group == 3 or group == 4
            checkAlerts(sim, "FirstSoak", first and {{7,10}} or {})
            checkAlerts(sim, "SecondSoak", second and {{47,10}} or {})
            checkAlerts(sim, "SlamDirection", first and {{18,3.5},{20.5,4}} or second and {{59,2.9},{60.9,4}} or {})
            for index, alert in ipairs(sim.alerts) do
                if alert.id == "FirstTankSoak" then assert(first) end
                if alert.id == "SecondTankSoak" then assert(second) end
            end
            local calls = group <= 4 and 2 or 0
            assert(#sim.sounds == calls)
            if calls > 0 then
                assert(sim.sounds[1].time == (first and 18 or 59))
                assert(sim.sounds[2].time == (first and 21.5 or 61.9))
            end
            sim:stop(false)
            sim:advance(180)
            assert(#sim.sounds == calls and not sim.nsi.KethrezarSlamDirectionDisplays)
        end
    end)

    test("Keth'rezar targeting suppresses only the corresponding Lines before or after it appears", function()
        for index, case in ipairs({{time = 85.6}, {time = 88}, {time = 88, disabled = true}}) do
            local sim = new{encounter = 3541, difficulty = 16}
            local n = sim.nsi
            sim:start()
            sim:advance(case.time)
            if case.disabled then n:GetEncounterAlertsForDifficulty(3541, 16).LinesTargeted.enabled = false end
            local warning = {duration = 10, severity = sim.env.Enum.EncounterEventSeverity.Medium}
            sim:emit("ENCOUNTER_WARNING", warning)
            sim:emit("ENCOUNTER_WARNING", warning)
            sim:advance(100)
            local expected = {}
            if case.time > 86.6 then
                expected[1] = {86.6, 10}
                for row, alert in ipairs(sim.alerts) do
                    if alert.id == "Lines" then
                        assert(case.disabled and alert.hide >= 96.6 or not case.disabled and alert.hide == case.time)
                    end
                end
            end
            checkAlerts(sim, "LinesTargeted", case.disabled and {} or {{case.time, math.min(10, 96.6 - case.time)}})
            sim:timeline(1, 8)
            sim:advance(122)
            expected[#expected+1] = {110.7, 10}
            checkAlerts(sim, "Lines", expected)
            sim:stop(false)
        end
    end)

    for index, defaults in ipairs({true, false}) do
        test("Mythic Keth'rezar phase and warnings " .. (defaults and "with defaults" or "without defaults"), function()
            local sim = new{encounter = 3541, difficulty = 16, defaults = defaults}
            local n = sim.nsi
            local warning = {duration = 10, severity = sim.env.Enum.EncounterEventSeverity.Medium}
            sim:start()
            sim:advance(12)
            sim:timeline(1, 9)
            assert(n.Phase == 1, "unrelated timeline advanced Keth'rezar")
            sim:timeline(2, 8)
            sim:advance(13)
            sim:timeline(3, 8)
            assert(n.Phase == 2 and n.PhaseSwapTime == 12, "phase 2 anchor missing or reset")
            sim:emit("ENCOUNTER_WARNING", warning)
            sim:advance(24)
            sim:emit("ENCOUNTER_WARNING", warning)
            sim:emit("ENCOUNTER_WARNING", warning)
            if defaults then
                checkAlerts(sim, "FirstSoak", {{7, 10}})
                checkAlerts(sim, "FirstTankSoak", {})
                checkAlerts(sim, "AddSpawns", {{14, 6}})
                checkAlerts(sim, "LinesTargeted", {{24, 8.7}})
            else
                assert(#sim.alerts == 0, "missing defaults produced alerts")
            end
            sim:stop(false)
            assert(not n.Phase and not n.EncounterID and not n.KethrezarSlamDirectionDisplays,
                "Keth'rezar encounter state survived wipe")
            local count = #sim.alerts
            sim:advance(60)
            assert(#sim.alerts == count, "Keth'rezar timer fired after wipe")
        end)
    end
end
