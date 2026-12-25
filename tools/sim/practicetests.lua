-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function PracticeWorld(new, forever)
    local s = new{encounter=forever and 1084 or 3540, interface=forever and 16002 or nil, defaults=false, size=4, role="HEALER"}
    local env, n = s.env, s.nsi
    local function addon(path)
        assert(loadfile(path, "t", env))("NorthernSkyRaidTools", n)
    end
    local comm = {}
    s.sent = {}
    function comm:RegisterComm(prefix, callback)
        function s:receive(text, sender, channel)
            callback(prefix, text, channel or "RAID", sender or "Lead-Realm")
        end
    end
    function comm:SendCommMessage(prefix, message, channel)
        assert(prefix == "NSRT_Practice" and channel == "RAID")
        table.insert(s.sent, message)
    end
    env.LibStub = function() return comm end
    env.GetServerTime = function() return 1000 + math.floor(s.now) end
    env.C_InstanceEncounter = {IsEncounterInProgress=function() return false end}
    env.C_ChatInfo = {InChatMessagingLockdown=function() return false end}
    env.IsInGuild = function() return true end
    env.UnitIsInMyGuild = function(unit) return unit ~= "raid3" end
    env.UnitIsGroupLeader = function(unit) return unit == "raid2" and not s.demoted end
    env.UnitIsGroupAssistant = function(unit) return unit == "raid3" or (unit == "player" and s.assist) end
    env.UnitFullName = function(unit)
        if unit == "raid2" then return "Lead", "Realm" end
        if unit == "raid3" then return "Assist", "Home" end
        if unit == "raid4" then return "Lead", "Home" end
        return "Alex", "Home"
    end
    env.Ambiguate = function(name) return (name:gsub("%-Home$", "")) end
    env.UnitGUID = function(unit) return "guid-"..unit end
    addon("NorthernSkyRaidTools/NickNames.lua")
    addon("NorthernSkyRaidTools/BossTimelines/BossTimelines.lua")
    addon("NorthernSkyRaidTools/Practice.lua")
    env.C_AddOns.LoadAddOn = function()
        if s.disabled then return false end
        addon("NorthernSkyRaidTools_UI/UI/EncounterAlerts/Preview.lua")
        function n:ShowPracticeStatus(session) s.status = session end
        function n:HidePracticeStatus() s.status = nil end
        return true
    end
    function n:GetProfileKey() return "Alex" end
    local db = env.NSRT
    db.ActivePersonalReminderSpecs, db.ActivePersonalReminder, db.PersonalReminderSpecs, db.PersonalReminders = {}, {}, {}, {}
    db.ReminderSettings.PersNote, db.ReminderSettings.TTSOverSoundfile = true, true
    db.Settings.RaidPractice = "Guild"
    return s, n, db
end

local function Position(s)
    local preview = assert(s.nsi.EncounterPreview)
    return preview.pausedAt or (s.now - preview.startTime) * preview.speed
end

return function(test, new)
    test("Reminders opens practice for the current received or personal note, ignoring stale selections", function()
        local s, n, db = PracticeWorld(new)
        local menu, tab = {}, {}
        function menu:GetTabFrameByName(name)
            assert(name == "Reminders")
            return tab
        end
        n.UI = {Core={NSUI={MenuFrame=menu}}, EncounterAlertParts={}}
        s.env.DetailsFramework = {GetTemplate=function() end}
        assert(loadfile("NorthernSkyRaidTools_UI/UI/Options/Reminders.lua", "t", s.env))()
        local click, boss, difficulty
        function n.UI.EncounterAlertParts.OpenPractice(parent, encID, difficultyID)
            assert(parent == tab)
            boss, difficulty = encID, difficultyID
        end
        for index, option in ipairs(n.UI.Options.Reminders.BuildOptions()) do
            if option.name == "Practice" then click = option.func end
        end
        db.ActiveReminder, db.Reminders = "Old", {Old="EncounterID:3542;"}
        n.Reminder = "EncounterID:3540;Name:Received;Difficulty:Heroic"
        n.PersonalReminder = "EncounterID:3541;Name:Personal;Difficulty:Normal"
        click()
        assert(boss == 3540 and difficulty == 15)
        n.Reminder = "EncounterID:999999;"
        click()
        assert(boss == 3541 and difficulty == 14)
        n.Reminder, n.PersonalReminder = "", ""
        click()
        assert(not boss and difficulty == 16)
    end)

    test("Practice prioritizes a matching active personal note, then spec and character assignments without switching notes", function()
        local s, n, db = PracticeWorld(new)
        local function Note(text)
            return "EncounterID:3540;\ntime:5;dur:5;tag:Alex;text:"..text..";"
        end
        local spec = n:GetMySpecID()
        db.PersonalReminders = {Active=Note("Active"), Spec=Note("Spec"), General=Note("General")}
        db.PersonalReminderSpecs.Spec = spec
        db.ActivePersonalReminderSpecs.Alex = {[spec]={[3540]="Spec"}}
        db.ActivePersonalReminder.Alex = {[3540]="General"}
        n.PersonalReminder, n.LoadedPersonalReminder = db.PersonalReminders.Active, "Active"
        assert(n:StartPractice(3540,16,0,10,1,false))
        assert(#s.alerts == 1 and s.alerts[1].text == "Active")
        n:StopPractice()
        db.PersonalReminderSpecs.Active = spec + 1
        assert(n:GetPracticeReminders(3540)[1].text == "Spec")
        n.PersonalReminder, n.LoadedPersonalReminder = "EncounterID:3541;\ntime:5;tag:Alex;text:Other;", "Other"
        s:receive("S 1005 3540 16 0 10 1 1 0")
        s:advance(6)
        assert(#s.alerts == 2 and s.alerts[2].text == "Spec")
        n:StopPractice()
        db.ActivePersonalReminderSpecs.Alex[spec][3540] = nil
        assert(n:GetPracticeReminders(3540)[1].text == "General")
        db.ActivePersonalReminder.Alex[3540] = nil
        assert(#n:GetPracticeReminders(3540) == 0)
        assert(n.LoadedPersonalReminder == "Other" and n.PersonalReminder:find("text:Other;", 1, true))
    end)

    test("Hidden notes do not move solo phase estimates or delay alert-only playback", function()
        local s, n, db = PracticeWorld(new, true)
        db.EncounterAlerts[1084] = {[0]={test={enabled=true,phaseTimers={[1]={10},[2]={6}},dur=1,text="Go"}}}
        n.Reminder = "EncounterID:1084;\ntime:300;tag:everyone;text:Late;"
        db.Settings.PracticeReminders = false
        assert(n:StartPractice(1084,0,0,30,1,false))
        s:advance(17.5)
        assert(n.EncounterPreview.phase == 2 and #s.alerts == 2 and s.alerts[2].time == 17)
        n:SetPracticeDisplayEnabled("PracticeReminders", true)
        assert(#s.alerts == 2 and n.EncounterPreview.phase == 2)
        n:StopPractice()
    end)

    test("Hidden alert phases cannot cut off a later solo reminder without a known phase time", function()
        local s, n, db = PracticeWorld(new, true)
        s.env.C_AddOns.LoadAddOn()
        db.EncounterAlerts[1084] = {[0]={test={enabled=true,phaseTimers={[1]={10},[2]={6}},dur=1,text="Go"}}}
        n.Reminder = "EncounterID:1084;\ntime:30;dur:4;tag:everyone;text:Late;"
        n:SetPracticeDisplayEnabled("PracticeAlerts", false)
        local first, last = n:GetPracticeRange(1084,0,false)
        assert(first == 0 and last >= 30)
        assert(n:StartPractice(1084,0,first,last,8,false))
        s:advance(27 / 8)
        assert(n.EncounterPreview.phase == 1 and #s.alerts == 1 and s.alerts[1].text == "Late")
        n:SetPracticeDisplayEnabled("PracticeAlerts", true)
        s:advance(37.5 / 8)
        assert(#s.alerts == 2 and s.alerts[2].text == "Go" and s.alerts[2].time == 37 / 8)
        n:StopPractice()
    end)

    test("Host chooses the starting reminder setting; live overrides stay local across pause, speed and seek", function()
        local a, host, hostDB = PracticeWorld(new)
        local b, guest, db = PracticeWorld(new)
        a.assist = true
        a.env.C_AddOns.LoadAddOn()
        host:SetPracticeDisplayEnabled("PracticeReminders", false)
        db.EncounterAlerts[3540] = {[16]={danger={enabled=true,timers={20},dur=20,text="Danger",TTS=false}}}
        guest.Reminder = "EncounterID:3540;\ntime:15;dur:14;tag:Alex;text:Mine;TTS:Move;TTSTimer:4;countdown:2;"
        assert(host:StartPractice(3540,16,0,60,1,true))
        assert(a.sent[1] == "S 1005 3540 16 0 60 1 0 1")
        b:receive(a.sent[1])
        assert(not guest:PracticeDisplayEnabled("PracticeReminders"))
        a:advance(10)
        b:advance(10)
        assert(#b.alerts == 1 and b.alerts[1].text == "Danger")
        guest:SetPracticeDisplayEnabled("PracticeReminders", true)
        assert(#b.alerts == 2 and b.alerts[2].text == "Mine" and not b.alerts[1].hide)
        assert(not host:PracticeDisplayEnabled("PracticeReminders") and #b.sent == 0)
        guest:SetPracticeDisplayEnabled("PracticeReminders", false)
        assert(b.alerts[2].hide and not b.alerts[1].hide)
        host:SetEncounterPreviewPaused(true)
        b:receive(a.sent[2])
        a:advance(15)
        b:advance(15)
        host:SetEncounterPreviewSpeed(2)
        b:receive(a.sent[3])
        local danger = b.alerts[#b.alerts]
        assert(danger.text == "Danger")
        guest:SetPracticeDisplayEnabled("PracticeReminders", true)
        local mine = b.alerts[#b.alerts]
        assert(mine.text == "Mine" and guest.EncounterPreview.pausedAt == 5)
        a:advance(35)
        b:advance(35)
        assert(#b.sounds == 0 and not mine.hide and not danger.hide)
        host:SetEncounterPreviewPaused(false)
        b:receive(a.sent[4])
        b:advance(38)
        assert(#b.sounds == 1 and b.sounds[1].text == "Move")
        guest:SetPracticeDisplayEnabled("PracticeReminders", false)
        b:advance(40)
        assert(#b.sounds == 1 and not danger.hide and mine.hide)
        a:advance(40)
        host:SetPracticeDisplayEnabled("PracticeReminders", true)
        assert(#a.sent == 4 and not guest:PracticeDisplayEnabled("PracticeReminders"))
        host:SeekEncounterPreview(4)
        b:receive(a.sent[5])
        assert(not guest:PracticeDisplayEnabled("PracticeReminders") and b.alerts[#b.alerts].text == "Danger")
        host:StopPractice()
        b:receive(a.sent[6])
        assert(guest:PracticeDisplayEnabled("PracticeReminders") and not host:PracticeDisplayEnabled("PracticeReminders"))
        assert(hostDB.Settings.PracticeReminders == false and #b.sent == 0)
    end)

    test("Raid practice can start with just reminders and players can independently restore or mute alerts", function()
        local a, host = PracticeWorld(new)
        local b, guest, db = PracticeWorld(new)
        a.assist = true
        a.env.C_AddOns.LoadAddOn()
        assert(host:PracticeDisplayEnabled("PracticeAlerts"))
        host:SetPracticeDisplayEnabled("PracticeAlerts", false)
        db.EncounterAlerts[3540] = {[16]={danger={enabled=true,timers={20},dur=20,text="Danger",TTS="Danger",TTSTimer=4,countdown=2}}}
        guest.Reminder = "EncounterID:3540;\ntime:20;dur:20;tag:Alex;text:Mine;TTS:Move;TTSTimer:4;"
        assert(host:StartPractice(3540,16,0,60,1,true))
        assert(a.sent[1] == "S 1005 3540 16 0 60 1 1 0")
        b:receive(a.sent[1])
        assert(not guest:PracticeDisplayEnabled("PracticeAlerts"))
        host:SetPracticeDisplayEnabled("PracticeAlerts", true)
        a:advance(10)
        b:advance(10)
        local note = b.alerts[1]
        assert(#b.alerts == 1 and note.text == "Mine")
        host:SetEncounterPreviewPaused(true)
        b:receive(a.sent[2])
        b:advance(40)
        note = b.alerts[#b.alerts]
        local count = #b.alerts
        guest:SetPracticeDisplayEnabled("PracticeAlerts", true)
        local alert = b.alerts[count + 1]
        assert(alert.text == "Danger" and alert.duration == 15 and not note.hide)
        b:advance(60)
        a:advance(60)
        assert(not alert.hide and not note.hide and #b.sounds == 0)
        host:SetEncounterPreviewPaused(false)
        b:receive(a.sent[3])
        b:advance(66)
        guest:SetPracticeDisplayEnabled("PracticeAlerts", false)
        assert(alert.hide and not note.hide and #b.alerts == count + 1)
        b:advance(74.5)
        assert(#b.sounds == 1 and b.sounds[1].text == "Move")
        guest:SetPracticeDisplayEnabled("PracticeAlerts", true)
        assert(#b.alerts == count + 2 and b.alerts[count + 2].duration == 0.5 and not note.hide)
        b:advance(76)
        assert(#b.sounds == 1 and note.hide and b.alerts[count + 2].hide)
        guest:SetPracticeDisplayEnabled("PracticeAlerts", false)
        a:advance(76)
        host:SeekEncounterPreview(4)
        b:receive(a.sent[4])
        assert(not guest:PracticeDisplayEnabled("PracticeAlerts") and #b.alerts == count + 3 and b.alerts[count + 3].text == "Mine")
        host:StopPractice()
        b:receive(a.sent[5])
        assert(guest:PracticeDisplayEnabled("PracticeAlerts") and not host:PracticeDisplayEnabled("PracticeAlerts"))
        assert(#a.sent == 5 and #b.sent == 0)
    end)

    test("Solo samples untimed custom alerts, restores ongoing reminders silently and keeps live notes intact", function()
        local s, n, db = PracticeWorld(new, true)
        s.env.C_AddOns.LoadAddOn()
        db.EncounterAlerts[1084] = {[0]={untimed={enabled=true,text="Sample",dur=8,TTS=false}}}
        n.Reminder = "EncounterID:1084;\ntime:6;dur:6;tag:everyone;text:Note;TTS:Old;TTSTimer:5;"
        local first, last = n:GetPracticeRange(1084,0,false)
        assert(first == 0 and last >= 8)
        n:SetPracticeDisplayEnabled("PracticeReminders", false)
        assert(n:StartPractice(1084,0,first,last,8,false))
        s:advance(0.5)
        assert(#s.alerts == 1 and s.alerts[1].text == "Sample")
        n:SetPracticeDisplayEnabled("PracticeReminders", true)
        assert(#s.alerts == 2 and s.alerts[2].text == "Note" and s.alerts[2].duration == 0.25)
        s:advance(2)
        assert(#s.sounds == 0 and #s.alerts == 2 and not n.Practice)
        assert(n.Reminder:find("text:Note;",1,true) and not n.ProcessedReminder)
        s.assist = true
        assert(n:StartPractice(1084,0,0,10,1,true))
        s:advance(9)
        assert(#s.alerts == 2)
        n:StopPractice()
    end)

    test("Practice range covers the full selected difficulty, pre-pull, sticky durations and other groups", function()
        local s, n, db = PracticeWorld(new)
        s.env.C_AddOns.LoadAddOn()
        db.EncounterAlerts[3540] = {
            [16]={early={enabled=true,timers={-4},dur=3.25}, late={enabled=true,timers={45.4},sticky=1},
                other={enabled=true,phase=2,timers={60},sticky=0,loadConditions={Groups={[3]=true}}},
                off={enabled=false,timers={2000}}, heroic={enabled=true,timers={350},loadConditions={Difficulties={[15]=true}}}},
            [15]={late={enabled=true,timers={34.2},sticky=0}},
        }
        local first, last = n:GetPracticeRange(3540,16,false)
        assert(first == -8 and last == 47)
        first, last = n:GetPracticeRange(3540,16,true)
        assert(first == -8 and last == 241)
        first, last = n:GetPracticeRange(3540,15,true)
        assert(first == 0 and last == 35)
        n.Reminder = "EncounterID:3540;\nph:3;time:31;tag:tank;text:Other;\nph:2;time:135;tag:Alex;text:Mine;"
        first, last = n:GetPracticeRange(3540,16,true)
        assert(last >= 410 and last < 420)
        first, last = n:GetPracticeRange(3540,16,false)
        assert(last >= 315 and last < 320 and not n.EncounterPreview and not n.Practice)
        assert(#s.alerts == 0 and #s.sounds == 0 and #s.sent == 0)
        assert(not n:GetPracticeRange(0,16,true))
        n.BossTimelines[3540] = {Mythic={duration=550,phases={[1]={start=0}}}}
        n.Reminder = "EncounterID:3540;\ntime:20;tag:Alex;text:Mine;"
        db.EncounterAlerts[3540] = nil
        first, last = n:GetPracticeRange(3540,16,true)
        assert(first == 0 and last == 550)
    end)

    test("Practice paused just before the end synchronizes even when the last control arrives late", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        a.assist = true
        assert(host:StartPractice(3540,16,0,180,1,true))
        b:receive(a.sent[1])
        a:advance(6)
        b:advance(6)
        host:SeekEncounterPreview(179.8)
        b:receive(a.sent[2])
        a:advance(6.05)
        host:SetEncounterPreviewPaused(true)
        assert(a.sent[3]:match("^P "))
        b:advance(6.3)
        b:receive(a.sent[3])
        b:advance(15)
        assert(math.abs(guest.EncounterPreview.pausedAt - 179.85) < 0.001)
        a:advance(15)
        host:SetEncounterPreviewPaused(false)
        b:receive(a.sent[4])
        a:advance(17)
        b:advance(17)
        assert(not host.Practice and not guest.Practice)
    end)

    test("Practice resumes zero-duration sticky bars and respects pauses at zero", function()
        local s, n, db = PracticeWorld(new)
        db.ReminderSettings.BarSettings.Sticky = 5
        n.Reminder = "EncounterID:3540;\nph:2;time:0;tag:Alex;text:Start;DisplayType:Bar;"
        assert(n:StartPractice(3540,16,0,240,1,false))
        n:SetEncounterPreviewPaused(true)
        s:advance(1)
        assert(Position(s) == 0)
        n:SeekEncounterPreview(182)
        s:advance(10)
        assert(s.alerts[1] and not s.alerts[1].hide)
        n:SetEncounterPreviewPaused(false)
        s:advance(14)
        assert(s.alerts[1].hide and math.abs(s.alerts[1].hide - 13.4) < 0.03)
        n:StopPractice()
    end)

    test("Solo practice holds bars, icons, circles and TTS, resumes once and releases pooled frames", function()
        local s, n, db = PracticeWorld(new)
        db.EncounterAlerts[3540] = {[16]={
            bar={enabled=true,timers={10},dur=8,text="Move",TTS="Move",TTSTimer=4,countdown=2,DisplayType="Bar",sticky=0},
            circle={enabled=true,timers={10},dur=8,text="Circle",DisplayType="Circle",sticky=0,TTS=false},
            icon={enabled=true,timers={10},dur=8,spellID=123,DisplayType="Icon",sticky=0,TTS=false,HideSwipe=false},
        }}
        assert(n:StartPractice(3540,16,0,20,1,false))
        s:advance(4)
        n:SetEncounterPreviewPaused(true)
        local swipes = {}
        for info, frame in pairs(n.EncounterPreview.frames) do
            assert(frame.practiceUpdate and not frame.OnUpdate)
            if frame.Swipe then
                assert(frame.Swipe:IsPaused())
                swipes[#swipes+1] = frame.Swipe
            end
        end
        assert(#swipes == 2 and #s.alerts == 3)
        s:advance(24)
        n:SetEncounterPreviewSpeed(2)
        s:advance(34)
        assert(Position(s) == 4 and #s.sounds == 0 and not s.alerts[1].hide)
        n:SetEncounterPreviewPaused(false)
        for i, swipe in ipairs(swipes) do
            assert(not swipe:IsPaused() and swipe.start == 33 and swipe.duration == 4)
        end
        s:advance(35)
        assert(#s.sounds == 1 and s.sounds[1].time == 34.875)
        n:SetEncounterPreviewPaused(true)
        s:advance(45)
        assert(#s.sounds == 1)
        n:SetEncounterPreviewPaused(false)
        s:advance(48)
        assert(#s.sounds == 3 and s.sounds[2].text == "2" and s.sounds[3].text == "1")
        for i, alert in ipairs(s.alerts) do assert(math.abs(alert.hide - 47) < 0.026) end
        n:SeekEncounterPreview(4)
        n:SetEncounterPreviewPaused(true)
        n:StopPractice()
        for i, swipe in ipairs(swipes) do assert(not swipe:IsPaused()) end
        s:advance(70)
        assert(#s.sounds == 3 and not n.Practice and #s.sent == 0)
    end)

    test("Only the host can pause raid practice, seek across phases and resume at the selected speed", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        a.assist = true
        guest.Reminder = "EncounterID:3540;\ntime:12;dur:8;tag:Alex;text:Move;TTS:Move;TTSTimer:3;"
        assert(host:StartPractice(3540,16,-2,240,1,true))
        b:receive(a.sent[1])
        a:advance(7.5)
        b:advance(7.5)
        guest:SetEncounterPreviewPaused(true)
        assert(not guest.EncounterPreview.pausedAt)
        host:SetEncounterPreviewPaused(true)
        b:advance(7.75)
        b:receive(a.sent[2], "Assist")
        assert(not guest.EncounterPreview.pausedAt)
        b:receive(a.sent[2])
        a:advance(22)
        b:advance(22)
        assert(math.abs(Position(a) - 0.5) < 0.001 and Position(b) == 0.5)
        host:SeekEncounterPreview(185)
        b:receive(a.sent[3])
        assert(guest.EncounterPreview.phase == 2 and guest.EncounterPreview.pausedAt == 185)
        host:SeekEncounterPreview(6)
        host:SetEncounterPreviewSpeed(8)
        a:advance(23)
        b:advance(23)
        b:receive(a.sent[4])
        b:receive(a.sent[3])
        guest:SetEncounterPreviewPaused(false)
        b:advance(65)
        assert(guest.EncounterPreview.phase == 1 and Position(b) == 6 and guest.Practice.speed == 8)
        assert(#b.alerts == 1 and not b.alerts[1].hide and #b.sounds == 0)
        a:advance(65)
        host:SetEncounterPreviewPaused(false)
        b:advance(65.05)
        b:receive(a.sent[5])
        a:advance(66)
        b:advance(66)
        assert(math.abs(Position(a) - Position(b)) < 0.01 and math.abs(Position(b) - 14) < 0.01)
        assert(#b.sounds == 1 and b.alerts[1].hide)
        host:SetEncounterPreviewPaused(true)
        b:receive(a.sent[6])
        guest:SetRaidPracticePolicy("Off")
        assert(not guest.Practice and not b.status)
        host:StopPractice()
    end)

    test("Practice host controls synchronize delayed jumps, speed, phase, active cues and final stop", function()
        local a, host = PracticeWorld(new)
        local b, guest, db = PracticeWorld(new)
        db.ReminderSettings.TTSOverSoundfile = true
        guest.Reminder = "EncounterID:3540;\ntime:10;dur:8;tag:Alex;text:Move;DisplayType:Bar;TTS:Move;TTSTimer:4;"
        a.assist = true
        assert(host:StartPractice(3540,16,-10,250,1,true))
        b:receive(a.sent[1])
        a:advance(6)
        b:advance(6)
        guest:SeekEncounterPreview(30)
        guest:SetEncounterPreviewSpeed(4)
        assert(math.abs(Position(b) + 9) < 0.02 and #b.sent == 0)
        host:SeekEncounterPreview(3)
        b:advance(6.1)
        b:receive(a.sent[2])
        assert(math.abs(Position(b) - 3.1) < 0.02 and b.alerts[1].text == "Move")
        a:advance(7)
        host:SetEncounterPreviewSpeed(4)
        b:advance(7.05)
        b:receive(a.sent[3])
        a:advance(7.6)
        b:advance(7.6)
        assert(math.abs(Position(a) - Position(b)) < 0.02 and guest.Practice.speed == 4)
        assert(#b.alerts == 1 and #b.sounds == 1 and b.sounds[1].text == "Move")
        host:SeekEncounterPreview(190)
        b:receive(a.sent[4])
        assert(guest.EncounterPreview.phase == 2 and b.alerts[1].hide)
        a:advance(8)
        b:advance(8)
        host:SeekEncounterPreview(-30)
        b:receive(a.sent[5])
        assert(Position(b) == -10 and guest.EncounterPreview.phase == 1)
        b:receive(a.sent[4])
        assert(Position(b) == -10)
        host:SeekEncounterPreview(250)
        b:receive(a.sent[6])
        assert(not host.Practice and not guest.Practice and not b.status)
    end)

    test("Practice rejects forged and stale controls, coalesces rapid changes and cancels pending work on leave", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        a.assist = true
        assert(host:StartPractice(3540,16,0,180,1,true))
        b:receive(a.sent[1])
        b:receive("J 1005 1 0 20000 8")
        a:advance(11)
        b:advance(11)
        for index, text in ipairs({"J 1005 1 0 20000 8", "J 1005 1 6000 20000 3", "V 1005 1 6000 200000 1",
            "J 1005 1 6000 -5000 1", "J 1005 1 9000 20000 8", "J 1004 1 6000 20000 8"}) do b:receive(text) end
        host:SeekEncounterPreview(18)
        b:receive(a.sent[2], "Assist")
        b:receive(a.sent[2], "Lead-Realm", "WHISPER")
        assert(guest.Practice.sequence == 0)
        b:receive(a.sent[2])
        host:SeekEncounterPreview(60)
        host:SetEncounterPreviewSpeed(8)
        host:SeekEncounterPreview(32)
        assert(#a.sent == 2 and Position(a) == 32)
        a:advance(11.3)
        b:advance(11.3)
        b:receive(a.sent[3])
        assert(#a.sent == 3 and math.abs(Position(b) - Position(a)) < 0.02 and guest.Practice.speed == 8)
        b:receive("J 1005 3 6300 90000 1")
        assert(guest.Practice.controlTimer)
        guest:StopPractice()
        b:advance(12)
        assert(not guest.Practice and not guest.EncounterPreview and #b.sent == 0)
        host:StopPractice()
    end)

    test("Practice accepts a first-frame update and stops the raid even if the last jump is still queued", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        a.assist = true
        assert(host:StartPractice(3540,16,0,180,1,true))
        b:receive(a.sent[1])
        a:advance(5.01)
        host:SetEncounterPreviewSpeed(8)
        b:advance(4.99)
        b:receive(a.sent[2])
        assert(not guest.EncounterPreview)
        b:advance(5.02)
        assert(guest.Practice.speed == 8)
        a:advance(5.06)
        host:SeekEncounterPreview(179)
        a:advance(5.3)
        assert(not host.Practice and a.sent[3] == "X 1005")
        b:receive(a.sent[3])
        assert(not guest.Practice)
    end)

    test("Solo practice controls never send and keep the selected start and end", function()
        local s, n = PracticeWorld(new)
        n.Reminder = "EncounterID:3540;\ntime:30;tag:Alex;text:Move;"
        assert(n:StartPractice(3540,16,10,40,1,false))
        n:SetEncounterPreviewSpeed(8)
        n:SeekEncounterPreview(28)
        assert(Position(s) == 28 and s.alerts[1].text == "Move")
        n:SeekEncounterPreview(0)
        assert(Position(s) == 10 and s.alerts[1].hide)
        s:advance(4)
        assert(#s.sent == 0 and not n.Practice)
    end)

    test("Practice supports pre-pull notes, real pull countdowns and phase-relative reminders", function()
        local s, n = PracticeWorld(new)
        n.Reminder = "EncounterID:3540;\ntime:-3;dur:4;tag:Alex;text:Pre;\ntime:10;ph:2;dur:6;tag:everyone;text:Second;"
        assert(n:StartPractice(3540,16,-10,5,1,false))
        s:advance(4)
        assert(s.alerts[1].text == "Pre" and s.alerts[1].time == 3)
        function n:UpdateReminderFrame() end
        function n:GetEncounterIDFromCurrentZone() end
        n:HandlePrePullReminders("START_PLAYER_COUNTDOWN", 1, 10)
        assert(not n.Practice and not n:StartPractice(3540,16,180,200,2,false))
        n:HandlePrePullReminders("CANCEL_PLAYER_COUNTDOWN")
        assert(n:StartPractice(3540,16,180,200,2,false))
        s:advance(7)
        assert(n.EncounterPreview.phase == 2 and s.alerts[2].text == "Second")
        assert(math.abs(s.alerts[2].time - 6.2) < 0.001)
        s:advance(15)
        assert(not n.Practice and not n.EncounterPreview)
    end)

    test("Forever practice requires the sender's full name and uses shared difficulty zero", function()
        local s, n, db = PracticeWorld(new, true)
        db.EncounterAlerts[1084] = {[0]={test={enabled=true,timers={5},dur=3,text="Shared"}}}
        s:receive("S 1005 1084 16 0 10 1 1 1", "Lead Realm")
        s:receive("S 1005 1084 0 0 10 1 1 1", "Lead")
        assert(not n.Practice)
        s:receive("S 1005 1084 0 0 10 1 1 1", "Lead Realm")
        s:advance(8)
        assert(n.Practice and s.alerts[1].text == "Shared")
        s:receive("J 1005 1 3000 1000 8", "Lead Realm")
        assert(n.Practice.speed == 8 and Position(s) == 1)
        s:advance(8.3)
        s.demoted = true
        s:receive("J 1005 2 3300 0 8", "Lead Realm")
        assert(not n.Practice)
        n:StopPractice()
    end)

    test("Solo practice uses active assignments, restores bars and ends before later sounds at 8x", function()
        local s, n, db = PracticeWorld(new)
        n.Reminder = "EncounterID:3540;\ntime:15;dur:8;tag:everyone;text:Active;DisplayType:Bar;TTS:Old;\n"..
            "time:15;tag:tank;text:Wrong;\ntime:15;tag:Alex;assign:Left;text:Assignment;\n"..
            "EncounterID:3541;\ntime:15;tag:everyone;text:Other;"
        db.ActivePersonalReminder.Alex = {[3540]="Mine"}
        db.PersonalReminders.Mine = "EncounterID:3540;\ntime:17;dur:4;tag:healer;text:Personal;TTS:Move;countdown:2;"
        db.EncounterAlerts[3540] = {[16]={
            danger={enabled=true,timers={20},dur=6,text="Danger",TTS="Later",TTSTimer=1},
            tank={enabled=true,timers={16},dur=4,text="Tank",loadConditions={Roles={TANK=true}}},
        }}
        local live = {}
        n.ProcessedReminder, n.PersonalReminder = live, "unchanged"
        assert(n:StartPractice(3540,16,10,16,8,false))
        assert(#s.alerts == 1 and s.alerts[1].text == "Active")
        s:advance(0.7)
        assert(#s.alerts == 3 and s.alerts[2].text == "Personal" and s.alerts[3].text == "Danger")
        assert(s.sounds[1].text == "Move" and s.sounds[2].text == "2")
        s:advance(3)
        assert(#s.sounds == 3 and s.sounds[3].text == "1" and s.sounds[3].time < 0.75)
        assert(#s.sent == 0 and not s.status and not n.Practice and not n.EncounterPreview)
        assert(n.ProcessedReminder == live and n.PersonalReminder == "unchanged")
    end)

    test("Raid practice validates sender, policy, channel, time bounds and cooldown across assistants", function()
        local s, n = PracticeWorld(new)
        local start = "S 1005 3540 16 0 20 2 1 1"
        s:receive(start, "Lead")
        s:receive(start, "Assist")
        s:receive(start, "Lead-Realm", "WHISPER")
        for index, text in ipairs({"S 1000 3540 16 0 20 2 1 1", "S 1010 3540 16 0 20 2 1 1", "S 1005 0 16 0 20 2 1 1",
            "S 1005 3540 1 0 20 2 1 1", "S 1005 3540 16 -61 20 2 1 1", "S 1005 3540 16 20 20 2 1 1",
            "S 1005 3540 16 0 1801 2 1 1", "S 1005 3540 16 0 20 9 1 1", "S 1005 3540 16 0 20 2 3 1",
            "S 1005 3540 16 0 20 2 1", "S 1005 3540 16 0 20 2 1 3", start.." extra"}) do s:receive(text) end
        assert(not n.Practice and not n.ShowPracticeStatus)
        s:receive(start)
        local original = assert(s.status)
        assert(original.startsAt == 5 and not n.EncounterPreview)
        s:receive("X 1005", "Assist")
        s:receive("X 1004")
        s:receive(start)
        assert(n.Practice == original)
        n:StopPractice()
        n:SetRaidPracticePolicy("All")
        s:receive(start, "Assist")
        s:advance(30)
        assert(not n.Practice and not n.EncounterPreview and #s.sent == 0)
        s:receive("S 1035 3540 16 0 20 2 1 1", "Assist")
        s:advance(36)
        assert(n.EncounterPreview and s.status.sender == "Assist")
        n:SetRaidPracticePolicy("Off")
        assert(not n.Practice and not s.status and not n.EncounterPreview)
        s:advance(70)
        s:receive("S 1075 3540 16 0 20 2 1 1")
        assert(not n.Practice)
    end)

    test("Practice host and receiver share countdown, phase clock and cancellation with different local cues", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        guest.Reminder = "EncounterID:3540;\ntime:104;dur:3;tag:Alex;text:Mine;"
        assert(not host:StartPractice(3540,16,100,130,4,true))
        a.assist = true
        assert(host:StartPractice(3540,16,100,130,4,true))
        assert(a.sent[1] == "S 1005 3540 16 100 130 4 1 1")
        b:advance(1)
        b:receive(a.sent[1])
        a:advance(5.5)
        b:advance(5.5)
        assert(#a.alerts == 0 and #b.alerts == 1 and math.abs(b.alerts[1].time - 5.25) < 0.011)
        assert(math.abs(host.EncounterPreview.startTime - guest.EncounterPreview.startTime) < 0.011)
        host:StopPractice()
        b:receive(a.sent[2])
        assert(not guest.Practice and not guest.EncounterPreview and not a.status and not b.status)
        assert(not host:StartPractice(3540,16,100,130,4,true))
    end)

    test("Raid practice synchronizes across a server tick, ignores local phase drift and stops when the host zones", function()
        local a, host = PracticeWorld(new)
        local b, guest = PracticeWorld(new)
        host.Reminder = "EncounterID:3540;\ntime:100;tag:Alex;text:Mine;\ntime:10;ph:2;dur:4;tag:Alex;text:Both;"
        guest.Reminder = "EncounterID:3540;\ntime:10;ph:2;dur:4;tag:Alex;text:Both;"
        a.assist = true
        a:advance(0.95)
        assert(host:StartPractice(3540,14,130,160,8,true))
        b:advance(1.05)
        b:receive(a.sent[1])
        a:advance(7)
        b:advance(7)
        assert(a.alerts[1].text == "Both" and b.alerts[1].text == "Both")
        assert(math.abs(a.alerts[1].time - b.alerts[1].time) < 0.011)
        a:dispatch("PLAYER_ENTERING_WORLD", false, false)
        assert(not host.Practice and a.sent[2] == "X 1005")
        b:receive(a.sent[2])
        assert(not guest.Practice)
    end)

    test("Practice bounds spoken countdowns to the requested range even for very long notes", function()
        local s, n = PracticeWorld(new)
        n.Reminder = "EncounterID:3540;\ntime:10000;dur:10000;countdown:10000;tag:Alex;text:Long;"
        assert(n:StartPractice(3540,16,0,10,1,false))
        assert(#n.EncounterPreview.queue < 20)
        n:StopPractice()
    end)

    test("Raid practice yields to live activity, demotion, busy previews and disabled UI", function()
        local client, player = PracticeWorld(new)
        client.env.Enum.AddOnRestrictionType = {Combat=1, Encounter=2}
        client.env.Enum.AddOnRestrictionState = {Inactive=0, Activating=1}
        client:receive("S 1005 3540 16 0 20 1 1 1")
        assert(player.Practice)
        client:dispatch("ADDON_RESTRICTION_STATE_CHANGED", 2, 1)
        assert(not player.Practice and not client.status)
        for index, event in ipairs({"PLAYER_REGEN_DISABLED", "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "ENCOUNTER_START"}) do
            local s, n = PracticeWorld(new)
            local start = "S 1005 3540 16 0 20 1 1 1"
            s.combat = true
            s:receive(start)
            s.combat, n.TimelineWindow = false, {previewActive=true}
            s:receive(start)
            n.TimelineWindow.previewActive, s.disabled = false, true
            s:receive(start)
            assert(not n.Practice)
            s.disabled = false
            s:receive(start)
            assert(n.Practice)
            if index % 2 == 0 then s:advance(6) end
            s.demoted = true
            for i, frame in ipairs(s.frames) do
                if frame.events.PLAYER_REGEN_DISABLED and frame.events[event] then frame:OnEvent(event) end
            end
            s:advance(8)
            assert(not n.Practice and not s.status and not n.EncounterPreview)
        end
    end)
end
