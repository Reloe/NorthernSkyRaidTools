-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

return function(test, new)
    test("Load filters skip instance lookups for other encounters and preserve group and player rules", function()
        local s = new{encounter=3540, difficulty=233, defaults=false}
        local n, env = s.nsi, s.env
        local queries, instance = 0, env.GetInstanceInfo
        function env.GetInstanceInfo()
            queries = queries + 1
            return instance()
        end
        local cond = {EncounterIDs={["3540"]=true}, Difficulties={["16"]=true}, Groups={["1"]=true},
            Roles={TANK=true}, Classes={WARRIOR=true}}
        local alert = {loadConditions=cond}
        assert(not n:EvaluateLoad(alert, false, false, 3541) and queries == 0)
        assert(n:EvaluateLoad(alert, false, false, 3540) and queries == 1)
        cond.Groups = {[2]=true}
        assert(not n:EvaluateLoad(alert, true, true))
        cond.Groups, cond.Classes = {}, {}
        assert(not n:EvaluateLoad(alert, true, true))
        cond.SpecIDs = {[71]=true}
        assert(n:EvaluateLoad(alert, true, true))
    end)

    test("Notes keep personal assignments, raid markers, pre-pull times and decimal phases distinct", function()
        local s = new{encounter=3540, role="TANK", defaults=false}
        local n, env = s.nsi, s.env
        function env.NSAPI:GetChar(name) return name end
        function env.NSAPI:Shorten(name) return name end
        local settings = env.NSRT.ReminderSettings
        settings.ReminderFrame.enabled, settings.PersonalReminderFrame.enabled, settings.PersNote = true, true, true
        n.Reminder = [[EncounterID:3540;
tag:Alex;assign:{star} Soak;
tag:everyone;assign:{rt1} Soak;
time:10;tag:healer;text:Dispel;
time:-3;tag:Alex;text:Stance;
time:20;ph:1.5;tag:Other tank;text:{star} ||cff123456Soak||r;TTS:true;]]
        n.PersonalReminder = "EncounterID:3540;\ntime:-3;tag:Alex;text:Stance;\ntime:5;tag:Alex;text:Move;"
        n:ProcessReminder()
        assert(#n.ReadyCheckAssignments == 1 and n.ReadyCheckAssignments[1]:find("RaidTargetingIcon_1",1,true))
        assert(#n.PrePullReminders[3540] == 1 and n.PrePullReminders[3540][1].time == -3)
        local phases = n.ProcessedReminder[3540]
        assert(#phases[1] == 1 and phases[1][1].text == "Move")
        local soak = phases[1.5][1]
        assert(soak.text:find("RaidTargetingIcon_1",1,true) and soak.TTS == "{star} |cff123456Soak|r")
        assert(n.DisplayedReminder:find("Dispel") and not n.DisplayedPersonalReminder:find("Dispel"))
        assert(n.DisplayedPersonalReminder:find("Stance.-Move.-Phase 1%.5.-Soak"))
    end)

    test("Both note countdowns reset on cancel and stop at encounter end", function()
        local s = new{encounter=3540, defaults=false}
        local n = s.nsi
        s.env.NSRT.ReminderSettings.NoteCountdown = true
        function n:UpdateReminderFrame() end
        function n:GetEncounterIDFromCurrentZone() return 3540 end
        for i, key in ipairs({"ReminderFrame", "PersonalReminderFrame"}) do
            n[key] = {OriginalText="Phase 1\n-0:03 Stance\n0:04 Move\n", IsShown=function() return true end,
                Text={SetText=function(self, value) self.value=value end}}
        end
        n:HandlePrePullReminders("START_PLAYER_COUNTDOWN", 0, 10)
        local ticker = n.NoteCountdownTimer
        s:advance(1)
        assert(n.ReminderFrame.Text.value:find("0:06 Stance") and n.ReminderFrame.Text.value == n.PersonalReminderFrame.Text.value)
        n:HandlePrePullReminders("CANCEL_PLAYER_COUNTDOWN")
        assert(ticker:IsCancelled() and n.PersonalReminderFrame.Text.value == n.PersonalReminderFrame.OriginalText)
        s:start()
        ticker = n.NoteCountdownTimer
        s:advance(2)
        assert(n.ReminderFrame.Text.value:find("0:03 Move") and not n.PersonalReminderFrame.Text.value:find("Stance"))
        s:advance(6)
        assert(not n.ReminderFrame.Text.value:find("Move"))
        s:stop(false)
        assert(ticker:IsCancelled() and not n.NoteCountdownTimer)
    end)

    test("Repeated built-in conditions compile once per pull and re-evaluate live threat", function()
        local s = new{encounter=3540, defaults=false}
        local n, load, count = s.nsi, s.env.loadstring, 0
        local source = 'return function() return UnitThreatSituation("player","boss1") >= 2 end'
        s.env.loadstring = function(code)
            if code == source then count = count + 1 end
            return load(code)
        end
        local info = {ReloeReminder=true, isConditional={func=source}}
        s:start()
        s:unit("boss1", {threat=1})
        assert(not n:CheckReminderLogic(info))
        s:unit("boss1", {threat=3})
        assert(n:CheckReminderLogic(info) and count == 1)
        info.isConditional.func = "return false"
        assert(not n:CheckReminderLogic(info))
        s:stop(false)
        s:start()
        info.isConditional = source
        assert(n:CheckReminderLogic(info) and count == 2)
        s:stop(false)
    end)

    test("A reused reminder frame restores cast and hide handlers after an external callback", function()
        local s = new{encounter=3540, defaults=false}
        local n = s.nsi
        n.RegisterCallback("consumer", "NSRT_REMINDER_SHOW", function(event, info, frame)
            if info.spellID == 123 then
                frame:SetScript("OnEvent", nil)
                frame:SetScript("OnHide", nil)
            end
        end)
        local first = n:DisplayReminder(n:CreateReminder{spellID=123, dur=4})
        first:Hide()
        local second = n:DisplayReminder(n:CreateReminder{spellID=456, dur=4})
        assert(first == second and second:IsShown())
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 123)
        assert(second:IsShown())
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 456)
        assert(not second:IsShown() and not second:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED"))
        n:DisplayReminder(n:CreateReminder{spellID=123, dur=4})
        n:HideAllReminders()
        local preview = n:DisplayReminder(n:CreateReminder{spellID=456, dur=4, previewSpeed=2})
        s:emit("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 456)
        assert(preview == first and preview:IsShown() and not preview:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED"))
    end)

    test("Bar ticks and icon glows change between whole-second text updates", function()
        local s = new{encounter=3540, defaults=false}
        local n, settings = s.nsi, s.env.NSRT.ReminderSettings
        settings.IconSettings.Glow, settings.IconSettings.Decimals, settings.BarSettings.Decimals = 4.5, 0, 0
        s:start()
        local bar = n:DisplayReminder(n:CreateReminder{DisplayType="Bar", text="Move", dur=5, Ticks={0.25}})
        local icon = n:DisplayReminder(n:CreateReminder{DisplayType="Icon", spellID=123, dur=5})
        s:advance(0.2)
        assert(bar.Ticks[1]:IsShown() and not icon.entry.glow)
        s:advance(0.55)
        assert(not bar.Ticks[1]:IsShown() and icon.entry.glow == 0.5)
        assert(bar.value == 0.55)
        s:stop(false)
    end)
end
