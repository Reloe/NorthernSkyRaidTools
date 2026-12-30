-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function CastWorld(new, alert, options)
    options = options or {encounter=3445, defaults=false}
    local s = new(options)
    local difficulty = s.nsi.ForeverEncounterAlertDifficulty or 16
    s.env.NSRT.EncounterAlerts[options.encounter] = {[difficulty] = {[alert.internalID] = alert}}
    s:start()
    return s, s.nsi
end

return function(test, new)
    test("Cast correction keeps independent occurrences and respects both variance boundaries", function()
        local s = CastWorld(new, {
            enabled=true, internalID="Slam", spellID=1284458, text="Slam", DisplayType="Text",
            timers={10, 11, 20, 30}, dur=1, castDuration=4, timerVariance=2,
        })
        s:advance(3.9)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        s:advance(4)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        s:advance(18)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        s:advance(28.1)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        s:advance(31)
        assert(#s.alerts == 4)
        for index, expected in ipairs({7, 10, 21, 29}) do
            assert(s.alerts[index].time == expected, "incorrect cast adjustment for occurrence "..index)
        end
        s:stop(false)
    end)

    test("Overlapping windows choose the nearest occurrence per reminder ID", function()
        local s, n = CastWorld(new, {
            enabled=true, internalID="Slam", spellID=1284458, text="Slam", DisplayType="Text",
            phase=2, timers={10, 11, 12}, dur=1, castDuration=4,
        })
        local rows = n.ProcessedReminder[3445][2]
        -- Normal rows have distinct IDs. Exercise the matcher's shared-ID branch separately.
        rows[2].id = rows[1].id
        n.Phase = 2
        n:StartReminders(2)
        s:advance(6.75)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        assert(rows[1].time == 10 and rows[2].time == 10.75 and rows[3].time == 10.75)
        s:advance(7.5)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        assert(rows[1].time == 11.5 and rows[2].time == 10.75 and rows[3].time == 10.75)
        s:advance(13)
        assert(#s.alerts == 3 and s.alerts[1].time == 9.75 and s.alerts[2].time == 9.75 and s.alerts[3].time == 10.5)
        s:stop(false)
    end)

    test("Multi-unit success retimes one active icon, swipe and spoken warning on Retail and Forever", function()
        for index, options in ipairs({{encounter=3445, defaults=false}, {encounter=1084, interface=16001, difficulty=9}}) do
            local s = CastWorld(new, {
                enabled=true, internalID="Hit", spellID=1284487, text="Hit", DisplayType="Icon",
                timers={10}, dur=6, sticky=0, TTS="Test", TTSTimer=0, castDuration=2,
                bossID={"boss1", "boss2", "boss1"}, bossEvent="UNIT_SPELLCAST_SUCCEEDED",
            }, options)
            s.env.NSRT.ReminderSettings.TTSOverSoundfile = true
            s:advance(7)
            s:emit("UNIT_SPELLCAST_START", "boss1")
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "boss3")
            s:advance(9)
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "boss2")
            s:advance(9.5)
            s:emit("UNIT_SPELLCAST_SUCCEEDED", "boss1")
            s:advance(12)
            local icon = s.alerts[1]
            assert(#s.alerts == 1 and icon.time == 4 and icon.hide == 11)
            local swipe = icon.progress[2]
            assert(#icon.progress == 2 and swipe[1] == 9 and swipe[2] == 5 and swipe[3] == 6)
            assert(#s.sounds == 1 and s.sounds[1].time == 10.75 and s.sounds[1].text == "Test")
            s:stop(false)
        end
    end)

    test("Mythic Sentinels carries Blood Drop Pool into the next phase and clears casts on wipe", function()
        local s = new{encounter=3445, role="TANK", threat=3}
        s:unit("boss2", {exists=true, threat=3})
        s:start()
        s:advance(29.5)
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "boss2")
        s:advance(47)
        for id=1,8 do s:timeline(id, id) end
        assert(s.nsi.Phase == 2)
        s:unit("boss2", {threat=1})
        s:advance(70)
        local pool = s.alerts[#s.alerts]
        assert(pool.id == "BloodDropPool" and pool.phase == 2 and pool.time == 63.5 and pool.hide == 69.5)
        s:stop(false)
        local count = #s.alerts
        s:start()
        s:advance(75.5)
        s:emit("UNIT_SPELLCAST_START", "boss1")
        s:advance(78)
        local hit = s.alerts[count+1]
        assert(hit.id == "PoisonHits" and hit.phase == 1 and hit.hide == 77)
        s:stop(false)
        s:advance(180)
        assert(#s.alerts == count+1 and #s.timers == 0)
        for index, frame in ipairs(s.frames) do
            assert(not frame:IsEventRegistered("UNIT_SPELLCAST_START") and not frame:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED"))
        end
    end)
end
