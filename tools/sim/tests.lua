-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local recordings = dofile("tools/sim/recordings.lua")
local replay = dofile("tools/sim/replay.lua")

return function(test,new,bosses)
    test("A blank realm defers profile selection until login without using the incomplete key",function()
        local s=new{encounter=3445}
        local n,env=s.nsi,s.env
        assert(loadfile("NorthernSkyRaidTools/Profiles.lua","t",env))("NorthernSkyRaidTools",n)
        n.AddMissingDefaults=function() end
        n.InitNickNames=function() end
        n.CreateMoveFrames=function() end
        local db=env.NSRT
        db.MainProfile="default"
        db.Profiles={default={},Custom={}}
        db.ProfileKeys={["Tester-"]="default",["Tester-RealRealm"]="Custom"}
        local realm=""
        env.UnitFullName=function() return "Tester",realm end
        env.GetNormalizedRealmName=function() return nil end
        s:emit("ADDON_LOADED","NorthernSkyRaidTools")
        assert(not n.LoadedProfile and not db.CurrentProfile)

        realm="RealRealm"
        -- Stop after the real profile loader, before unrelated display initialization.
        n.CreateGenericDisplays=coroutine.yield
        coroutine.wrap(function() s:emit("PLAYER_LOGIN") end)()
        assert(n.LoadedProfile and db.CurrentProfile=="Custom")
        assert(db.ProfileKeys["Tester-"]=="default" and db.ProfileKeys["Tester-RealRealm"]=="Custom")
    end)

    test("Clock preserves insertion order, nested timers, cancellation and bounded tickers", function()
        local s=new{encounter=3540}
        local timer=s.env.C_Timer
        local order=""
        timer.NewTimer(1,function() error("canceled") end):Cancel()
        timer.After(1,function()
            order=order.."A"
            timer.After(0,function() order=order.."C" end)
        end)
        timer.NewTicker(1,function() order=order.."B" end,2)
        s:advance(3)
        assert(order=="ABCB" and #s.timers==0)
        assert(not pcall(s.advance,s,2))
    end)

    test("Tank load updates are independent and preserve edits after the first import",function()
        local n=new{encounter=3445}.nsi
        local alerts=n:GetEncounterAlertsForDifficulty(3445,16)
        for index,key in ipairs({"BloodHits","PoisonHits"}) do
            alerts[key].Version=nil
            alerts[key].loadConditions=nil
        end
        n.InitializeAlerts[3445](n)
        assert(alerts.BloodHits.loadConditions.Roles.TANK)
        alerts.BloodHits.loadConditions.Roles.TANK=nil
        n.InitializeAlerts[3445](n)
        assert(not alerts.BloodHits.loadConditions.Roles.TANK and alerts.PoisonHits.loadConditions.Roles.TANK)
    end)

    test("Tank threat is evaluated at display time",function()
        local s=new{encounter=3540,role="TANK",threat=3}
        s:start()
        s:advance(3.1)
        assert(#s.alerts==1 and s.alerts[1].id=="TankHit")
        s:unit("boss1",{threat=1})
        s:advance(37.1)
        assert(s.alerts[#s.alerts].id=="Taunt")
        for i,a in ipairs(s.alerts) do assert(a.id~="TankHit" or a.time==2.5) end
        s:stop(false)
    end)

    test("Player notes filter roles and preserve fractional durations",function()
        local s=new{encounter=3540,defaults=false,note="EncounterID:3540;\ntime:5;text:Wrong;tag:tank;\ntime:10;dur:1.5;text:Move;tag:everyone;\n"}
        s:start()
        s:advance(10)
        assert(#s.alerts==1 and s.alerts[1].time==8.5 and s.alerts[1].text=="Move")
        s:stop(true)
    end)

    test("Reminder test playback ignores rows outside an encounter section", function()
        local s = new{encounter=3540, defaults=false, note=[[
time:10;text:Headerless;tag:everyone;
time:-4;text:Early;tag:everyone;
EncounterID:3540;
time:10;text:Valid;tag:everyone;
Name:Next;
time:10;text:No encounter;tag:everyone;
]]}
        s.nsi:ProcessReminder()
        assert(not s.nsi.PrePullReminders[0])
        assert(s.nsi.DisplayedExtraReminder == "")
        s.nsi:StartReminders(1, true)
        s:advance(11)
        assert(#s.alerts == 1 and s.alerts[1].text == "Valid")
    end)

    test("Ready check warns locally for missing assigned spells using current tags and spellbooks", function()
        local s = new{encounter=3470, defaults=false, personalNotes=true, instance=3004,
            minimapZone="Arena", areas={[17680]="Arena"}}
        local shared = [[
EncounterID:3470;
time:12;tag:Alex;spellid:1;
time:14;tag:group1;spellid:1;
time:14;tag:everyone;spellid:2;
time:14;tag:71;spellid:3;
time:14;tag:Alex;spellid:4;
time:14;tag:Alex;spellid:5;
time:14;tag:Alex;spellid:6;
time:14;tag:SomeoneElse;spellid:9;
time:14;tag:Alex;bossSpell:9;text:Move;
tag:Alex;assign:Left;
]]
        local n, env = s.nsi, s.env
        assert(loadfile("NorthernSkyRaidTools/ReadyCheck.lua", "t", env))("NorthernSkyRaidTools", n)
        local function ignore() end
        n.RebuildAuraSounds, n.CacheUnitFrames, n.RefreshDebuffOverviewContainers = ignore, ignore, ignore
        n.HideReadyCheckConsumables, n.CheckRaidBuff = ignore, ignore
        function n:GearCheck(text) return text end
        function n:DisplayText(text) s.ready = text end
        env.C_ChatInfo = {InChatMessagingLockdown=function() return false end}
        env.UnitLevel = function() return 90 end
        env.NSRT.ReadyCheckSettings = {AssignedSpellCheck=true}
        env.NSRT.ReminderSettings.ShowAllReminders = true
        env.Enum.SpellBookSpellBank = {Player=0, Pet=1}
        local names = {[1]="Wall", [2]="Known", [3]="Pet", [4]="Potion", [5]="Passive", [7]="Barrier"}
        local learned, calls = false, 0
        function env.C_Spell.GetSpellName(id)
            assert(id ~= 9)
            calls = calls + 1
            return names[id]
        end
        function env.C_Spell.IsConsumableSpell(id) return id == 4 end
        function env.C_Spell.IsSpellPassive(id) return id == 5 end
        env.C_SpellBook = {IsSpellKnownOrInSpellBook=function(id, bank, overrides)
            assert(overrides)
            return learned or (bank == 0 and id == 2) or (bank == 1 and id == 3)
        end}
        local db = env.NSRT
        function n:GetProfileKey() return "Alex" end
        n.UpdateReminderFrame = ignore
        db.ActivePersonalReminderSpecs, db.PersonalReminderSpecs, db.StoredPersonalReminder = {}, {}, {}
        db.ActivePersonalReminder = {Alex={[3470]="Personal"}}
        db.PersonalReminders = {Personal="EncounterID:3470;\ntime:-3;tag:healer;spellid:7;"}
        env.UnitIsGroupLeader = function(unit) return unit == "raid2" end
        s:emit("READY_CHECK", "Leader")
        assert(n.LoadedPersonalReminder == "Personal" and calls == 0)
        s:advance(0.5)
        n:EventHandler("NSI_REM_SHARE", false, true, "raid2", shared)
        assert(n.Reminder == shared and calls == 0)
        s.units.player.role = "HEALER"
        s:advance(1.1)
        assert(calls == 7 and s.ready == "|cFFFF0000Assigned but not learned|r  Barrier, Wall\nLeft", s.ready)
        learned = true
        n:EventHandler("NSI_READY_CHECK", false, true)
        assert(s.ready == "Left" and calls == 14)
        env.NSRT.ReadyCheckSettings.AssignedSpellCheck = false
        learned = false
        n:EventHandler("NSI_READY_CHECK", false, true)
        assert(s.ready == "Left" and calls == 14)
        env.NSRT.ReadyCheckSettings.AssignedSpellCheck = true
        s.combat = true
        n:EventHandler("NSI_READY_CHECK", false, true)
        assert(s.ready == "Left" and calls == 14)
        s.combat = false
        s.options.difficulty = 23
        n:EventHandler("NSI_READY_CHECK", false, true)
        assert(s.ready == "Left" and calls == 14)
    end)

    test("Assigned spells use the active notes without validating their boss against the instance", function()
        local s = new{encounter=3540, defaults=false, note="EncounterID:3540;\ntime:5;tag:everyone;spellid:1;"}
        local n, settings = s.nsi, s.env.NSRT.ReminderSettings
        s.env.VMRT = {Note={Text1="EncounterID:3541;\ntime:5;tag:Alex;spellid:2;"}}
        assert(n:GetAssignedReminderSpells()[1])
        settings.MRTNote = true
        s.options.instance = 3086
        local spells = n:GetAssignedReminderSpells()
        assert(spells[1] and spells[2])
        settings.MRTNote, settings.IgnoreEveryone = false, true
        assert(not n:GetAssignedReminderSpells()[1])
        settings.enabled = false
        assert(not n:GetAssignedReminderSpells())
    end)

    test("Personal reminders still auto-load on pull after a missed ready check", function()
        local s = new{encounter=3470, defaults=false, personalNotes=true}
        local n, db = s.nsi, s.env.NSRT
        function n:GetProfileKey() return "Alex" end
        function n:UpdateReminderFrame() end
        db.ActivePersonalReminderSpecs, db.PersonalReminderSpecs, db.StoredPersonalReminder = {}, {}, {}
        db.ActivePersonalReminder = {Alex={[3470]="Personal"}}
        db.PersonalReminders = {Personal="EncounterID:3470;\ntime:10;tag:Alex;text:Move;"}
        s:start()
        s:advance(10)
        assert(n.LoadedPersonalReminder == "Personal" and s.alerts[1].text == "Move")
        s:stop(false)
    end)

    test("Forever uses one custom alert across difficulties, rejecting retail difficulty",function()
        local replay = new{encounter=1084,interface=16002,difficulty=9}
        assert(replay.nsi:IsForever() and not replay.env.Enum.SecretCapability)
        assert(replay.env.UnitName("player") == "Alex Storm")
        for i,difficulty in ipairs({9,186,16}) do
            local s=new{encounter=1084,interface=16001,difficulty=difficulty}
            assert(s.nsi:IsForever() and s.nsi.ForeverEncounterAlertDifficulty==0)
            s.env.NSRT.EncounterAlerts[1084]={[0]={probe={
                enabled=true,internalID="probe",encID=1084,DisplayType="Text",
                text="Probe",dur=6,TTS=false,phaseTimers={[1]={10}},
            }}}
            if difficulty==16 then
                s:emit("ENCOUNTER_START",1084,"Onyxia",16,40)
                assert(not s.nsi.EncounterID)
            else
                s:start()
                s:advance(10)
                assert(#s.alerts==1 and s.alerts[1].id=="probe" and s.alerts[1].time==4)
                s:stop(true)
            end
        end
    end)

    test("Aura updates preserve identity, refresh expiry and fire incremental events",function()
        local s=new{encounter=3540}
        local api=s.env.C_UnitAuras
        local frame=s.env.CreateFrame()
        local events={}
        frame:RegisterUnitEvent("UNIT_AURA","player")
        frame:SetScript("OnEvent",function(self,event,unit,data) table.insert(events,data) end)
        s:aura("boss1",{spellId=3})
        local id=s:aura("player",{spellId=12,isHarmful=true,duration=4,canDispel=true})
        s:advance(2)
        s:aura("player",{auraInstanceID=id,applications=3,duration=5})
        s:advance(4)
        assert(api.GetAuraDataByIndex("player",1,"HARMFUL|RAID").applications==3)
        assert(not api.GetAuraDataByIndex("player",1,"HELPFUL"))
        s:advance(7)
        assert(not api.GetPlayerAuraBySpellID(12) and #events==3)
        assert(events[1].addedAuras[1].applications==0 and events[2].updatedAuraInstanceIDs[1]==id)
        assert(events[3].removedAuraInstanceIDs[1]==id)
    end)

    test("Timeline queries pause, resume, finish and remove a timer",function()
        local s=new{encounter=3540}
        local api=s.env.C_EncounterTimeline
        s:timeline(8,12)
        s:advance(5)
        s:state(8,1)
        s:advance(10)
        assert(api.GetEventTimeRemaining(8)==7 and s.nsi:GetActiveEncounterTimelineEventCount()==0)
        s:state(8,0)
        s:advance(16)
        assert(api.GetEventTimeRemaining(8)==1)
        s:state(8,2)
        s:remove(8)
        assert(not api.GetEventInfo(8) and #api.GetEventList()==0)
    end)

    test("Vixilath cancels overlapping Oracle warnings on wipe and restarts on the right",function()
        for index,wipeAt in ipairs({11,15}) do
            local s=new{encounter=3543}
            local function QueueSpawns()
                local start=s.now
                s:start()
                for id,at in ipairs({1,5,6,10}) do
                    s:advance(start+at)
                    s:timeline(id,15)
                end
            end
            QueueSpawns()
            s:advance(wipeAt)
            s:stop(false)
            QueueSpawns()
            s:advance(wipeAt+26)
            local spawns={}
            for i,alert in ipairs(s.alerts) do
                if alert.id=="OracleSpawnRight" or alert.id=="OracleSpawnLeft" then spawns[#spawns+1]=alert end
            end
            if wipeAt==15 then
                local first=table.remove(spawns,1)
                assert(first.id=="OracleSpawnRight" and first.time==14 and first.hide==wipeAt)
            end
            assert(#spawns==2,"an Oracle warning survived the wipe at "..wipeAt)
            assert(spawns[1].id=="OracleSpawnRight" and spawns[1].time==wipeAt+14)
            assert(spawns[2].id=="OracleSpawnLeft" and spawns[2].time==wipeAt+19)
            s:stop(false)
        end
    end)

    test("Oracle releases both Umbral Collapse events after phase one and rearms on repull",function()
        local s=new{encounter=3544}
        for pull=1,2 do
            local start=s.now
            s:start()
            local frame=s.nsi.EncounterFrames.OracleUmbralCollapseTargeted
            s:advance(start+24)
            s:timeline(1,50)
            s:emit("ENCOUNTER_WARNING",{duration=3.5,severity=s.env.Enum.EncounterEventSeverity.Medium})
            local warning=s.alerts[#s.alerts]
            assert(warning.id=="UmbralCollapseTargeted" and warning.time==start+24 and warning.duration==3)
            if pull==1 then
                s:advance(start+126)
                for i,duration in ipairs({64,18,5,13}) do s:timeline(i+1,duration) end
                assert(s.nsi.Phase==1.5)
                assert(not frame:IsEventRegistered("ENCOUNTER_TIMELINE_EVENT_ADDED") and not frame:IsEventRegistered("ENCOUNTER_WARNING"))
            end
            s:stop(false)
            assert(not frame:IsEventRegistered("ENCOUNTER_TIMELINE_EVENT_ADDED") and not frame:IsEventRegistered("ENCOUNTER_WARNING"))
        end
    end)

    test("Combat masking preserves timing fields and player threat, with only boss cast units public",function()
        for i,options in ipairs({
            {encounter=3176},
            {encounter=3540,interface=120200},
            {encounter=1084,interface=16001,difficulty=9},
        }) do
            local s=new(options)
            s:unit("boss1",{name="Boss",power=78,threat=3})
            local env=s.env
            local frame=env.CreateFrame()
            local seen={}
            frame:RegisterEvent("ENCOUNTER_WARNING")
            frame:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_ADDED")
            frame:RegisterEvent("UNIT_SPELLCAST_START")
            frame:SetScript("OnEvent",function(self,event,...) seen[event]={...} end)
            s:start()
            s:timeline(45,12,5)
            local info=env.C_EncounterTimeline.GetEventInfo(45)
            assert(info.id==45 and info.source==0 and info.duration==12 and info.maxQueueDuration==5)
            for key in ("spellID spellName icons iconFileID severity isApproximate"):gmatch("%S+") do
                assert(env.issecretvalue(seen.ENCOUNTER_TIMELINE_EVENT_ADDED[1][key]) and env.issecretvalue(info[key]),key)
            end
            s:emit("ENCOUNTER_WARNING",{text="Hidden",severity=1,duration=3.5})
            local warning=env.CopyTable(seen.ENCOUNTER_WARNING[1])
            assert(warning.severity==1 and warning.duration==3.5 and env.issecretvalue(warning.text))
            assert(not pcall(tostring,warning.text) and not pcall(pairs,warning.text))
            s:emit("UNIT_SPELLCAST_START","boss1","guid",22,123)
            local cast=seen.UNIT_SPELLCAST_START
            assert(cast[1]=="boss1" and env.issecretvalue(cast[2]) and env.issecretvalue(cast[3]) and env.issecretvalue(cast[4]))
            s:emit("UNIT_SPELLCAST_START","player","guid",22,321)
            assert(seen.UNIT_SPELLCAST_START[3]==22)
            assert(env.issecretvalue(env.UnitName("boss1")) and env.C_Secrets.ShouldUnitPowerBeSecret("boss1"))
            assert(not pcall(function() return env.UnitPower("boss1")+1 end))
            local label=frame:CreateFontString()
            label:SetFormattedText("%d",env.UnitPower("boss1"))
            assert(env.issecretvalue(label.text) and env.UnitThreatSituation("player","boss1")==3)
            s:unit("boss1",{secretThreat=true})
            assert(env.issecretvalue(env.UnitThreatSituation("player","boss1")))
            s:stop(false)
            assert(env.UnitPower("boss1")==78 and env.UnitName("boss1")=="Boss")
        end
    end)

    test("Mapped pre-pull alerts respect countdown timing and cancellation",function()
        local s=new{encounter=3470,defaults=false,record=true,instance=3004,
            areas={[17680]="The Soulcoil Well"},minimapZone="The Soulcoil Well"}
        function s.nsi:UpdateReminderFrame() end
        s.env.NSRT.EncounterAlerts[3470]={[16]={probe={internalID="probe",name="Probe",enabled=true,
            DisplayType="Text",spellID=1234,text="Probe",dur=3,phase=1,timers={-2},encID=3470,TTS=false}}}
        s:emit("START_PLAYER_COUNTDOWN","initiator",10)
        s:advance(4)
        assert(#s.alerts==0)
        s:advance(5.1)
        assert(#s.alerts==1 and s.alerts[1].time==5)
        s:advance(11)
        s:emit("START_PLAYER_COUNTDOWN","initiator",10)
        s:emit("CANCEL_PLAYER_COUNTDOWN")
        s:advance(22)
        assert(#s.alerts==1 and not s.nsi.DebugPrePullLocation and not s.nsi.PrePullTimerEndTime)
    end)

    test("Debug recordings distinguish the countdown room from the pull and leave shared area names ambiguous",function()
        local opts={encounter=3542,record=true,instance=3051,uiMapID=2706,minimapZone="Gate",
            areas={[17857]="Gate",[17858]="Forge",[17860]="Seat",[17861]="Seat"}}
        local s=new(opts)
        function s.nsi:UpdateReminderFrame() end
        s:emit("START_PLAYER_COUNTDOWN","initiator",10)
        s:advance(10)
        opts.minimapZone,opts.uiMapID,opts.subZone="Forge",2708,"Subzone"
        s:start()
        s:advance(42)
        s:stop(false)
        local record=s.env.NSRTTimelineData[1]
        assert(record.instanceID==3051 and record.locale=="enUS" and record.encID==3542)
        assert(record.prePullMinimapZone=="Gate" and record.prePullUiMapID==2706 and record.prePullMatchedAreaID==17857)
        assert(record.minimapZone=="Forge" and record.uiMapID==2708 and record.subZone=="Subzone" and record.matchedAreaID==17858)
        s:emit("START_PLAYER_COUNTDOWN","initiator",10)
        s:emit("CANCEL_PLAYER_COUNTDOWN")
        opts.minimapZone,opts.uiMapID,opts.subZone="Seat",2709,""
        s:start()
        s:advance(74)
        s:stop(false)
        record=s.env.NSRTTimelineData[2]
        assert(not record.prePullMinimapZone and not record.prePullMatchedAreaID)
        assert(record.minimapZone=="Seat" and not record.matchedAreaID)
        s:emit("START_PLAYER_COUNTDOWN","initiator",5)
        s:advance(90)
        opts.minimapZone,opts.uiMapID,opts.subZone=s:secret(),s:secret(),s:secret()
        s:start()
        s:advance(122)
        s:stop(false)
        record=s.env.NSRTTimelineData[3]
        assert(not record.prePullMinimapZone and not record.minimapZone and not record.subZone and not record.uiMapID)
    end)

    test("Debug recording round-trips a secret channel without recording GUIDs",function()
        local s=new{encounter=3542,record=true}
        s:start()
        s:timeline(1,111)
        s:advance(111)
        s:state(1,3)
        s:emit("ENCOUNTER_WARNING",{duration=3.5,severity=1})
        s:emit("UNIT_SPELLCAST_CHANNEL_START","raid1","private",1321646)
        assert(s.nsi.Phase==1)
        s:emit("UNIT_SPELLCAST_CHANNEL_START","boss1","private",1321646)
        assert(s.nsi.Phase==1.5)
        s:advance(114)
        s:emit("UNIT_SPELLCAST_START","boss1","private",123)
        s:stop(false)
        local record=s.env.NSRTTimelineData[1]
        local lines=table.concat(record.events)
        assert(not lines:find("private",1,true) and not lines:find("spell:",1,true))
        record.events[#record.events]=record.events[#record.events].."  spell: 123"
        local p=recordings.decode(record)
        assert(p.casts==2 and p.interface==120200 and p.difficulty==16 and p.seconds==114)
        assert(p.events[#p.events].spell==nil and p.syntheticRemovals==1)
        local other=replay.prepare(p,{})
        assert(other.env.C_Secrets.ShouldUnitSpellCastBeSecret("boss1",123))
        assert(other.env.C_Secrets.ShouldUnitSpellCastBeSecret("boss1",1321646))
        local issues=replay.compare(other,p,replay.play(other,p),0.01,true)
        assert(#issues==0,table.concat(issues,", "))
        assert(#p.alerts>0)
        p.alerts[1].time=p.alerts[1].time+1
        assert(#replay.compare(other,p,{},0.01,true)==1, "missed timing regression")
        s.env.NSRT.Settings.DebugLogs=false
        s.nsi:UpdateDebugLogEvents()
        s:start()
        s:advance(230)
        s:stop(false)
        assert(#s.env.NSRTTimelineData==1)
    end)

    test("Disabling debug logs or leaving a supported instance drops the unfinished recording", function()
        local s = new{encounter=3540, record=true, defaults=false}
        local n, env = s.nsi, s.env
        s:start()
        assert(n.CurrentEncounterData)
        env.NSRT.Settings.DebugLogs = false
        n:UpdateDebugLogEvents()
        s:stop(false)
        env.NSRT.Settings.DebugLogs = true
        n:UpdateDebugLogEvents()
        s:emit("UNIT_TARGETABLE_CHANGED", "boss1")
        assert(not n.CurrentEncounterData)
        s:start()
        s:advance(35)
        s.options.difficulty = 1
        n:LogTimeline("ENCOUNTER_END", 3540, "Azhemoth", 16, 20, 0)
        assert(not n.CurrentEncounterData and #env.NSRTTimelineData == 0)
        s.options.difficulty = 16
        s:stop(false)
    end)

    test("Only live timeline events dispatch, with one state read for phases and recording together", function()
        local s = new{encounter=3540, record=true, defaults=false}
        local n, env = s.nsi, s.env
        local reads, detections = 0, 0
        local event = "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
        function env.C_EncounterTimeline.GetEventState(id)
            reads = reads + 1
            return env.Enum.EncounterTimelineEventState.Active
        end
        s:emit(event, 1)
        assert(reads == 0)
        s:start()
        n.DetectPhaseChange[3540] = function(self, e, info, state, id)
            assert(e == event and id == 1 and state == env.Enum.EncounterTimelineEventState.Active)
            detections = detections + 1
        end
        n:EventHandler(event, false, true, 1)
        assert(reads == 0)
        local before = #n.CurrentEncounterData.events
        s:emit(event, 1)
        assert(reads == 1 and detections == 1 and #n.CurrentEncounterData.events == before + 1)
        s:stop(false)
    end)

    test("A role change refreshes sounds and preserves an already pending roster rebuild", function()
        local s = new{encounter=3540, defaults=false}
        local n, calls = s.nsi, {}
        for i, method in ipairs({"InitAuraSystem", "RefreshRaidAuraSounds", "RefreshDebuffOverviewContainers", "CacheUnitFrames", "UpdateRaidBuffFrame"}) do
            n[method] = function() calls[#calls+1] = method end
        end
        s:emit("PLAYER_ROLES_ASSIGNED")
        s:advance(2)
        assert(table.concat(calls) == "RefreshRaidAuraSounds")
        calls = {}
        s:emit("GROUP_ROSTER_UPDATE")
        s:advance(3)
        s:emit("PLAYER_ROLES_ASSIGNED")
        s:advance(4)
        assert(#calls == 0)
        s:advance(5)
        assert(table.concat(calls, ",") == "InitAuraSystem,RefreshRaidAuraSounds,RefreshDebuffOverviewContainers,CacheUnitFrames,UpdateRaidBuffFrame")
        assert(not n.GroupUpdateTimer)
    end)

    test("Azhemoth replays recorded Get Safe from sticky text through countdown and hide",function()
        local s=new{encounter=3540,record=true}
        s:start()
        s:unit("boss1",{exists=true})
        s:unit("boss2",{exists=true})
        s:emit("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
        s:timeline(1,15)
        s:advance(30)
        s:unit("boss2",{exists=false})
        s:emit("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
        s:advance(34)
        s:emit("ENCOUNTER_WARNING",{duration=3.5,severity=s.env.Enum.EncounterEventSeverity.Medium})
        s:advance(34.55)
        s:emit("UNIT_SPELLCAST_START","boss1","private",1311563)
        s:advance(45)
        s:stop(false)

        local p=recordings.decode(s.env.NSRTTimelineData[1])
        assert(p.casts==1)
        local other=replay.prepare(p,{})
        local issues=replay.compare(other,p,replay.play(other,p),0.01,true)
        assert(#issues==0,table.concat(issues,", "))
        local sticky,timed=other.alerts[#other.alerts-1],other.alerts[#other.alerts]
        assert(sticky.id=="GetSafe" and sticky.time==30 and sticky.duration==0 and sticky.hide==34.55)
        assert(timed.id==sticky.id and timed.time==sticky.hide and math.abs(timed.duration-4.6)<0.001)
        assert(#timed.lines>1 and timed.lines[1][2]~=sticky.lines[1][2])
        assert(timed.hide>=timed.time+4.6 and timed.hide<=timed.time+4.626)
    end)

    test("Nekzali replays a boss cast success between start and channel with only the unit readable",function()
        local s=new{encounter=3470,record=true}
        s:start()
        s:timeline(1,60)
        s:advance(2)
        s:emit("UNIT_SPELLCAST_START","boss1","private",1234567,42)
        s:advance(3.5)
        s:emit("UNIT_SPELLCAST_SUCCEEDED","player","private",1234567,42)
        s:emit("UNIT_SPELLCAST_SUCCEEDED","raid1","private",1234567,42)
        assert(not s.nsi.NekzaliBoss1ValidCastSequence)
        s:emit("UNIT_SPELLCAST_SUCCEEDED","boss1","private",1234567,42)
        assert(s.nsi.NekzaliBoss1ValidCastSequence)
        s:advance(5)
        s:emit("UNIT_SPELLCAST_CHANNEL_START","boss1","private",1234567,42)
        assert(s.nsi.Phase==1.5)
        s:advance(35)
        s:stop(false)
        local record=s.env.NSRTTimelineData[1]
        local line=table.concat(record.events,"\n"):match("UNIT_SPELLCAST_SUCCEEDED[^\n]*")
        assert(line:match("^UNIT_SPELLCAST_SUCCEEDED%s+id:%s+boss1%s*$"))
        local p=recordings.decode(record)
        assert(p.casts==3)
        local other=replay.prepare(p,{})
        local frame=other.env.CreateFrame()
        frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
        frame:SetScript("OnEvent",function(self,event,unit,guid,spell,bar)
            assert(unit=="boss1" and other.now==3.5)
            local secret=other.env.issecretvalue
            assert(secret(guid) and secret(spell) and secret(bar))
            self.seen=true
        end)
        local issues=replay.compare(other,p,replay.play(other,p),0.01,true)
        assert(frame.seen and #issues==0,table.concat(issues,", "))
        s.env.NSRT.Settings.DebugLogs=false
        s.nsi:UpdateDebugLogEvents()
        for i,f in ipairs(s.frames) do
            assert(not f:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED"))
        end
    end)

    test("Recorded phases are expectations, combat merge recovers missing cast across midnight",function()
        local p=recordings.read("tools/sim/fixtures/pull.fixture")[1]
        local s=replay.prepare(p,{})
        local gaps=replay.play(s,p)
        assert(#s.phases==1 and #replay.compare(s,p,gaps,0.15)==1)
        assert(p.syntheticRemovals==1 and s.unmatchedRemovals==0)
        local log="tools/sim/fixtures/combat.fixture"
        assert(not pcall(recordings.merge,p,log,1,345,"boss1"))
        assert(not pcall(recordings.merge,p,log,2,123,"boss1"))
        recordings.merge(p,log,1,123,"boss1")
        s=replay.prepare(p,{})
        assert(#replay.compare(s,p,replay.play(s,p),0.01)==0 and p.merged==3)
        assert(p.events[1].name=="UNIT_SPELLCAST_SUCCEEDED" and p.events[1].time==2 and not p.events[1].spell)
        local last=p.events[#p.events]
        assert(last.name=="UNIT_SPELLCAST_SUCCEEDED" and last.time==36.5 and last.id=="boss1" and not last.spell)
    end)

    test("Saved display layout uses NSRT formatting, icon crop, frame sorting and reflow",function()
        local layout=dofile("tools/sim/layout.lua").read("tools/sim/fixtures/pull.fixture")
        assert(layout.saved and layout.Text.CenterAligned and layout.Text.FontSize==40 and layout.Text.yOffset==26)
        local s=new{encounter=3540,defaults=false,layout=layout}
        s:start()
        local n=s.nsi
        local first=n:DisplayReminder({id=1,DisplayType="Text",spellID=1310265,text="AoE",
            dur=6,Decimals=3,sticky=0},true).entry
        assert(first.lines[1][2]=="|T1310265:0:0:0:0:64:64:4:60:4:60|t AoE (6)")
        assert(first.moves[1].relative=="TOPLEFT" and first.moves[1].y==8)
        s:advance(1)
        for i,kind in ipairs({"Text","Icon","Bar","Circle"}) do
            local f=n:DisplayReminder({id=i+1,DisplayType=kind,spellID=1318160,text="Push in: %p",
                dur=2,Decimals=3,sticky=0,HideTimer=true},true)
            assert(f.entry.lines[1][2]:find("Push in: "..n:GetRemainingText(2,f.info),1,true))
            assert(math.abs(f.entry.moves[1].y)==8)
        end
        assert(first.moves[2].time==1 and first.moves[2].y==49)
        s:advance(3)
        assert(first.moves[3].time==3 and first.moves[3].y==8)
        s:stop(false)
    end)

    test("Azhemoth Dodge uses a native status bar and hides its tick at 2.5 seconds",function()
        local s=new{encounter=3540,difficulty=15}
        s:start()
        s:advance(98)
        local f=s.nsi.ReminderBar[1]
        local entry=f.entry
        assert(entry.id=="Dodge" and f:GetObjectType()=="StatusBar" and entry.duration==5)
        assert(entry.lines[1][3]=="5" and #entry.ticks==1)
        local tick=entry.ticks[1]
        assert(tick.x==f.width/2 and tick.width==2 and tick.height==f.height)
        assert(s.sounds[1].text=="Dodge" and s.sounds[1].time==98)
        s:advance(100.49)
        assert(f.Ticks[1]:IsShown() and not tick.hide)
        s:advance(100.5)
        assert(not f.Ticks[1]:IsShown() and tick.hide==100.5 and f.value==2.5)
        s:advance(103)
        assert(not f:IsShown() and entry.hide==103)
        local reused=s.nsi:DisplayReminder({id=88,DisplayType="Bar",text="Multi",dur=4,Decimals=3,
            sticky=0,Ticks={1,3,5}},true)
        assert(reused==f and #f.entry.ticks==2 and f.entry.ticks[1].x==f.width/4)
        assert(f.entry.ticks[2].x==3*f.width/4 and tick.hide==100.5)
        local second=f.entry.ticks[2]
        s:advance(104)
        assert(not f.Ticks[1]:IsShown() and f.Ticks[2]:IsShown())
        s:stop(false)
        assert(second.hide==104 and not f.Ticks[2]:IsShown())
    end)

    test("Icon timer overlays follow native color, countdown and glow changes",function()
        local s=new{encounter=3540,defaults=false}
        s.env.NSRT.ReminderSettings.IconSettings.Glow=3
        s:start()
        local f=s.nsi:DisplayReminder({id=1,encID=3540,phase=1,DisplayType="Icon",spellID=1310265,
            text="Move",dur=6,Decimals=3,sticky=0},true)
        local a=f.entry
        assert(a.lines[1][3]=="6" and not a.lines[1][4] and not a.glow)
        s:advance(4)
        local last=a.lines[#a.lines]
        assert(a.glow==3 and last[4] and last[3]==f.TimerText.text and tonumber(last[3])<3)
        s:stop(false)
        assert(a.hide==4)
    end)

    test("Reminder speech follows native lead times, countdowns, cancellation and sound priority",function()
        local s=new{encounter=3540,defaults=false}
        local n,env=s.nsi,s.env
        env.NSRT.ReminderSettings.TTSOverSoundfile=true
        s:start()
        n:DisplayReminder({id=1,DisplayType="Text",text="Move",TTS="Pushback",TTSTimer=3,
            dur=5,countdown=2,Decimals=3,sticky=0},true)
        s:advance(1.74)
        assert(#s.sounds==0)
        s:advance(4)
        assert(#s.sounds==3 and s.sounds[1].text=="Pushback" and s.sounds[1].time==1.75)
        assert(s.sounds[2].text=="2" and s.sounds[2].time==2.75 and s.sounds[3].text=="1" and s.sounds[3].time==3.75)
        local f=n:DisplayReminder({id=2,DisplayType="Text",TTS="Stale",TTSTimer=0,dur=4,Decimals=3,sticky=0},true)
        f:Hide()
        s:advance(8)
        n:PlayReminderSound({TTS=s:secret()})
        assert(#s.sounds==3)
        env.NSRT.ReminderSettings.TTSOverSoundfile=false
        n:PlayReminderSound({TTS="Taunt"})
        assert(#s.sounds==4 and s.sounds[4].file=="Taunt.ogg")
        env.NSRT.Settings.TTS=false
        env.NSAPI:TTS("Silent")
        assert(#s.sounds==4)
        s:stop(false)
    end)

    test("Visual replay replaces a sticky alert on phase change and exports safe text",function()
        local p=recordings.read("tools/sim/fixtures/pull.fixture")[1]
        recordings.merge(p,"tools/sim/fixtures/combat.fixture",1,123,"boss1")
        local s=replay.prepare(p,{})
        local watch=s.env.CreateFrame()
        watch:RegisterEvent("UNIT_SPELLCAST_START")
        watch:SetScript("OnEvent",function(self,event,unit,guid,spell) self.masked=s.env.issecretvalue(spell) end)
        local issues=replay.compare(s,p,replay.play(s,p),0.01)
        assert(#issues==0 and watch.masked)
        local first,last=s.alerts[#s.alerts-1],s.alerts[#s.alerts]
        assert(first.id=="GetSafe" and first.time==30 and first.hide==35 and first.sticky==5)
        assert(last.id==first.id and last.time==35 and math.abs(last.duration-4.6)<0.001)
        assert(last.kind=="Text" and last.tts)
        first.text=s:secret()
        last.text="</script><img>"
        local data=dofile("tools/sim/viewer.lua").capture(s,p,1,"MATCH",issues)
        assert(not data:find("<",1,true) and data:find("\\u003c/script\\u003e",1,true))
        assert(data:find('"text":"Restricted"',1,true))
    end)

    test("Basic Mythic pulls round-trip built-in alert IDs and timings across all three seasons",function()
        local seasons=new{encounter=3379}.nsi.EncounterIDsBySeason
        for season,ids in ipairs(seasons) do
            for index,id in ipairs(ids) do
                local s=new{encounter=id,record=true}
                for difficulty,alerts in pairs(s.env.NSRT.EncounterAlerts[id]) do
                    for key,alert in pairs(alerts) do
                        if alert.isTaunt or alert.text=="Tank-Hit" or alert.text=="Hit+Knock" or alert.text=="Tank-Debuff" then
                            local roles=alert.loadConditions and alert.loadConditions.Roles
                            assert(roles and roles.TANK and not roles.HEALER and not roles.DAMAGER, id.." "..key)
                        end
                    end
                end
                s:start()
                s:timeline(1,151)
                s:advance(280)
                if season==2 then assert(#s.alerts>0,"no alerts for "..id) end
                s:stop(false)
                s:advance(290)
                if id==3492 then assert(s.releaseRequestedAt==280.5) end
                local pull=recordings.decode(s.env.NSRTTimelineData[1])
                local other=replay.prepare(pull,{})
                local issues=replay.compare(other,pull,replay.play(other,pull),0.01,true)
                assert(#issues==0,id.." "..table.concat(issues,", "))
            end
        end
    end)

    for bossIndex,id in ipairs(bosses.CurrentEncounterIDList) do
        test(("Start and cleanup %d %s for all roles on Heroic and Mythic"):format(id,bosses.BossNames[id]),function()
            for difficulty=15,16 do
                for index,role in ipairs({"DAMAGER","TANK","HEALER"}) do
                    local s=new{encounter=id,difficulty=difficulty,role=role,threat=3}
                    s:start()
                    s:advance(180)
                    s:stop(false)
                    local before=#s.alerts
                    s:advance(600)
                    assert(#s.alerts==before,"stale alerts for "..id.." "..difficulty.." "..role)
                end
            end
        end)
    end
end
