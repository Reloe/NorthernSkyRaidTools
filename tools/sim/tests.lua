local recordings = dofile("tools/sim/recordings.lua")
local replay = dofile("tools/sim/replay.lua")

local function moduleWorld(new, options)
    local s = new(options or {encounter=3445, interface=120107, defaults=false})
    local env, n = s.env, s.nsi
    local locale = {}
    local function english() return locale end
    env.DetailsFramework = {Language={RegisterLanguage=english, GetLanguageTable=english}}
    env.SlashCmdList = {}
    local broker = {NewDataObject=function(self, name, data) return data end, IsRegistered=function() return true end}
    function broker:RegisterComm(prefix, receive) s.receivers[prefix] = receive end
    env.LibStub = function() return broker end
    env.UnitGUID = function() return "Player-Test" end
    env.InCombatLockdown = function() return s.combat end
    env.C_InstanceEncounter = {IsEncounterInProgress=function() return s.encounterActive == true end}
    s.messages, s.receivers = {}, {}
    env.print = function(msg) s.messages[#s.messages+1] = msg end
    env.UISpecialFrames = {}
    env.GetPhysicalScreenSize = function() return 2560, s.screenHeight or 1440 end
    env.NSRT.NSUI = {scale=1.5}
    env.NSRT.Settings.AccentColor = {0.7, 0.3, 1}

    local create = env.CreateFrame
    local Frame = setmetatable({}, getmetatable(create()))
    Frame.__index = Frame
    function env.CreateFrame(kind, name, parent)
        local f = setmetatable(create(), Frame)
        if name then env[name] = f end
        f.parent = parent
        return f
    end
    function Frame:CreateFontString() return setmetatable({}, Frame) end
    function Frame:SetText(text) self.text = text end
    function Frame:GetText() return self.text end
    function Frame:GetStringWidth() return #self.text * 7 end
    function Frame:GetNormalTexture() return self end
    function Frame:GetHighlightTexture() return self end
    function Frame:GetParent() return self.parent end
    function Frame:GetFrameLevel() return 1 end
    function Frame:GetEffectiveScale() return self.scale or 1 end
    Frame.GetScale = Frame.GetEffectiveScale
    function Frame:SetScale(scale) self.scale = scale end
    function Frame:SetPoint(point, parent, relative, x, y) self.offset = y end
    function Frame:SetFrameStrata(strata) self.strata = strata end
    function Frame:SetFont() return true end
    function Frame:HookScript(key, fn) assert(not self[key]); self[key] = fn end
    function Frame:Show()
        if self.shown then return end
        self.shown = true
        if self.OnShow then self:OnShow() end
    end
    function Frame:Hide()
        if not self.shown then return end
        self.shown = false
        if self.OnHide then self:OnHide() end
    end
    for method in ("SetFrameLevel SetMovable SetClampedToScreen EnableMouse SetJustifyH SetJustifyV SetWordWrap "..
        "SetNormalTexture SetToplevel Raise RegisterForDrag SetFontString SetHighlightTexture"):gmatch("%S+") do
        Frame[method] = function() end
    end
    env.UIParent = env.CreateFrame("Frame")
    env.C_AddOns.LoadAddOn = function(name)
        if name == n.UIAddonName then return nil, s.reason end
        assert(name == n.KitAddonName and not s.missing[name] and not s.disabled[name] and not s.loaded[name])
        for _, file in ipairs({"Pixel", "Fonts", "Components"}) do
            assert(loadfile(name.."/"..file..".lua", "t", env))(name)
        end
        s.loaded[name] = true
        return true
    end
    s.enabled, s.disabled, s.missing, s.loaded = {}, {}, {}, {}
    s.saves, s.reloads = 0, 0
    env.C_AddOns.DoesAddOnExist = function(name) return not s.missing[name] end
    env.C_AddOns.IsAddOnLoaded = function(name) return s.loaded[name] end
    env.C_AddOns.EnableAddOn = function(name, guid)
        assert(guid == "Player-Test")
        s.enabled[#s.enabled+1] = name
        s.disabled[name] = nil
    end
    env.C_AddOns.SaveAddOns = function() s.saves = s.saves + 1 end
    env.ReloadUI = function() s.reloads = s.reloads + 1; assert(s.saves == s.reloads) end
    env.C_AddOns.GetAddOnEnableState = function(name, guid)
        assert(guid == "Player-Test")
        return s.disabled[name] and 0 or 2
    end
    for _, file in ipairs({"Locales/enUS", "NorthernSkyRaidTools", "Modules", "SlashCommands"}) do
        assert(loadfile("NorthernSkyRaidTools/"..file..".lua", "t", env))("NorthernSkyRaidTools", n)
    end
    return s
end

local function councilWorld(new)
    local s = moduleWorld(new)
    local env = s.env
    s.lead = "raid2"
    env.LE_PARTY_CATEGORY_INSTANCE = 2
    env.IsInRaid = function(category) return not category end
    env.UnitInRaid = function(unit) return unit == "Other-Home" and 3 or 2 end
    env.UnitIsUnit = function() return false end
    env.UnitIsGroupLeader = function(unit) return unit == s.lead end
    env.UnitFullName = function(unit)
        if unit == "raid2" then return "Lead", "Away" end
        return "Other", "Home"
    end
    env.GetNormalizedRealmName = function() return "Home" end
    local function notice(sender, value, channel)
        s.receivers.NSLC_USE("NSLC_USE", value or "1", channel or "RAID", sender or "Lead-Away")
    end
    return s, notice
end

return function(test,new)
    test("Slash and minimap opens identify disabled UI components and stay quiet during initialization", function()
        local s = moduleWorld(new)
        local env, n = s.env, s.nsi
        s.reason = "DISABLED"
        n:InitLDB()
        local slash, click = env.SlashCmdList.NSUI, n.databroker.OnClick
        assert(not n:LoadUI() and not s.loaded[n.KitAddonName] and #env.UISpecialFrames == 0)
        slash("")
        click(nil, "LeftButton")
        local popup = env.NSRTDialog_NSRT_UI_DISABLED
        assert(popup == n.UI.Components.Dialogs.NSRT_UI_DISABLED and popup:IsShown())
        assert(popup.titleFS:GetText() == "NSRT - Options" and popup.strata == "FULLSCREEN_DIALOG")
        assert(n.UI.Style.accent[1] == 0.7 and math.abs(popup:GetScale() - 0.8) < 0.001)
        assert(#s.messages == 1 and popup.bodyFS:GetText():find("Northern Sky Raid Tools - UI", 1, true))
        assert(popup.button1:GetText() == "Enable and Reload" and popup.button2:GetText() == "Cancel")
        assert(#env.UISpecialFrames == 1 and env[env.UISpecialFrames[1]] == popup)
        popup.button2.frame:OnClick()
        assert(not popup:IsShown() and not popup.onAccept and #s.enabled == 0 and s.reloads == 0)
        s.reason, s.disabled[n.UIAddonName] = nil, true
        click(nil, "LeftButton")
        assert(popup:IsShown() and #env.UISpecialFrames == 1)
        s.combat = true
        popup:OnHide()
        popup:OnShow()
        popup.button1.frame:OnClick()
        assert(#s.enabled == 1 and s.enabled[1] == n.UIAddonName and s.reloads == 1)
        s.reason = "DEP_MISSING"
        slash("")
        local missing = env.NSRTDialog_NSRT_UI_MISSING
        assert(missing.bodyFS:GetText():find("installed") and missing.button1:GetText() == "OK" and not missing.button2)
        missing.button1.frame:OnClick()
        assert(not missing:IsShown() and s.reloads == 1)
        s.reason = "IN_COMBAT"
        slash("")
        local toggles = 0
        env.C_AddOns.LoadAddOn = function()
            n.UIBootstrap = {NSUI={
                Init=function(self) self.Initializing = true end,
                ToggleOptions=function() toggles = toggles + 1 end,
            }}
            return true
        end
        slash("reminders")
        click(nil, "LeftButton")
        assert(n.NSUI.PendingShow and n.NSUI.PendingTabName == "SharedNotes")
        n.NSUI.Initializing, n.NSUI.Initialized = false, true
        slash("")
        click(nil, "LeftButton")
        assert(toggles == 2 and not popup:IsShown() and #s.messages == 3)
    end)

    test("Slash and minimap prompts still work without Kit in combat", function()
        local s = moduleWorld(new)
        local env, n = s.env, s.nsi
        s.combat, s.encounterActive = true, true
        s.reason, s.disabled[n.KitAddonName] = "DEP_DISABLED", true
        n:InitLDB()
        n.databroker.OnClick(nil, "LeftButton")
        local popup = env.NSRTDialog_NSRT_UI_DISABLED
        assert(popup:IsShown() and not s.loaded[n.KitAddonName] and #s.enabled == 0)
        assert(popup.bodyFS:GetText():find("Northern Sky Raid Tools - Kit", 1, true))
        assert(math.abs(popup:GetScale() - 0.8) < 0.001 and popup.button2:GetText() == "Cancel")
        popup:OnHide()
        s.screenHeight = 0
        popup:OnShow()
        assert(math.abs(popup:GetScale() - 0.8) < 0.001)
        s.screenHeight = 1440
        popup.button1:OnClick()
        assert(#s.enabled == 1 and s.enabled[1] == n.KitAddonName and s.reloads == 1)
        s.reason, s.disabled[n.UIAddonName], s.disabled[n.KitAddonName] = nil, true, true
        env.SlashCmdList.NSUI("cd")
        assert(popup.bodyFS:GetText():find(" - UI", 1, true) and popup.bodyFS:GetText():find(" - Kit", 1, true))
        env[env.UISpecialFrames[1]]:Hide()
        assert(not popup.onAccept and s.reloads == 1)
        env.SlashCmdList.NSUI("")
        popup.button1:OnClick()
        assert(#s.enabled == 3 and s.enabled[2] == n.UIAddonName and s.enabled[3] == n.KitAddonName and s.reloads == 2)
        s.missing[n.KitAddonName] = true
        env.SlashCmdList.NSUI("")
        local missing = env.NSRTDialog_NSRT_UI_MISSING
        assert(missing:IsShown() and not missing.button2 and missing.button1:GetText() == "OK")
        missing.button1:OnClick()
        assert(not missing:IsShown() and s.reloads == 2 and not s.loaded[n.KitAddonName])
    end)

    test("Loot Council invites can restore both Kit and Loot Council without loading either first", function()
        local s, notice = councilWorld(new)
        local env, n = s.env, s.nsi
        local addon = "NorthernSkyRaidTools_LootCouncil"
        s.disabled[addon], s.disabled[n.KitAddonName], s.combat = true, true, true
        notice()
        local offer = env.NSRTDialog_NSRT_LOOT_COUNCIL_ENABLE
        assert(offer:IsShown() and offer.button1:GetText() == "Enable and Reload")
        offer.button2:OnClick()
        assert(not offer:IsShown() and #s.enabled == 0 and s.reloads == 0)
        s:emit("GROUP_LEFT")
        notice()
        assert(offer:IsShown() and not s.loaded[n.KitAddonName] and not s.loaded[addon])
        offer.button1:OnClick()
        assert(s.reloads == 1 and #s.enabled == 2 and not s.disabled[n.KitAddonName] and not s.disabled[addon])
    end)

    test("Loot Council invites work in combat, require the current leader and respect declines", function()
        local s, notice = councilWorld(new)
        local env, n = s.env, s.nsi
        local addon = "NorthernSkyRaidTools_LootCouncil"
        local char = {paused=true}
        local mod = {dead=true, DB={sv={}, Char=function() return char end}}
        function mod.Restart() mod.dead = false end
        function mod.Shutdown() mod.dead = true end
        s.disabled[addon] = true
        notice("Other-Home")
        notice("Lead-Home")
        notice(nil, "1", "GUILD")
        notice(nil, s:secret())
        assert(not env.NSRTDialog_NSRT_LOOT_COUNCIL_ENABLE)
        s.combat, s.encounterActive = true, true
        notice()
        local offer = env.NSRTDialog_NSRT_LOOT_COUNCIL_ENABLE
        assert(offer:IsShown() and s.reloads == 0 and offer.titleFS:GetText() == "NSRT - Loot Council")
        assert(offer.button1:GetText() == "Enable and Reload" and offer.bodyFS:GetText():find("reload"))
        local firstAccept = offer.onAccept
        offer.button2.frame:OnClick()
        notice()
        notice(nil, "0")
        notice()
        assert(not offer:IsShown() and not offer.onAccept and #s.enabled == 0)
        s.lead = "raid3"
        s:emit("PARTY_LEADER_CHANGED")
        notice("Other-Home")
        assert(offer:IsShown())
        firstAccept()
        assert(s.reloads == 0)
        offer.button1.frame:OnClick()
        assert(s.reloads == 1 and not s.disabled[addon] and env.NSRT.ResumeLootCouncil == "Player-Test")
        n.LootCouncil, s.loaded[addon] = mod, true
        n.Modules:OnEnteringWorld(false, true)
        assert(not char.paused and not mod.dead and not env.NSRT.ResumeLootCouncil)
        s:emit("GROUP_LEFT")
        notice("Other-Home")
        assert(not offer:IsShown())
        n.Modules:SetActive("LootCouncil", false)
        n.Modules:OnEnteringWorld(false, true)
        assert(mod.dead and char.paused)
        s:emit("GROUP_LEFT")
        notice("Other-Home")
        assert(offer:IsShown() and offer.button1:GetText() == "Enable" and offer.bodyFS:GetText():find("No reload"))
        offer.button1.frame:OnClick()
        assert(not mod.dead and not char.paused and s.reloads == 1)
        s:emit("GROUP_LEFT")
        s.loaded[addon], s.disabled[addon], n.LootCouncil = nil, true, nil
        notice("Other-Home")
        assert(offer:IsShown() and offer.button1:GetText() == "Enable and Reload")
        local withdrawn = offer.onAccept
        s.reason = "DISABLED"
        env.SlashCmdList.NSUI("")
        local options = env.NSRTDialog_NSRT_UI_DISABLED
        assert(options:IsShown() and offer:IsShown() and options.offset ~= offer.offset)
        notice("Other-Home", "0")
        withdrawn()
        assert(not offer:IsShown() and not offer.onAccept and s.reloads == 1 and options:IsShown())
        options.button2.frame:OnClick()
        s:emit("GROUP_LEFT")
        notice("Other-Home")
        assert(offer:IsShown())
        s.lead = "raid2"
        s:emit("PARTY_LEADER_CHANGED")
        assert(not offer:IsShown() and not offer.onAccept)
        notice()
        assert(offer:IsShown())
        s.missing[addon] = true
        s:emit("GROUP_LEFT")
        assert(not offer:IsShown() and not offer.onAccept)
        notice()
        assert(not offer:IsShown() and s.messages[#s.messages]:find("missing"))
        local forever = moduleWorld(new, {encounter=1084, interface=16001, difficulty=9})
        assert(not forever.receivers.NSLC_USE)
    end)

    test("A blank realm defers profile selection until login without using the incomplete key",function()
        local s=new{encounter=3445,interface=120107}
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
        local n=new{encounter=3445,interface=120107}.nsi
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

    test("Forever uses one custom alert across difficulties, rejecting retail difficulty",function()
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
        assert(not pcall(new,{encounter=3540,interface=120107}))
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

    test("Combat masking preserves timing fields and player threat, with only boss cast units public",function()
        for i,options in ipairs({
            {encounter=3176,interface=120107},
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
        local s=new{encounter=3470,interface=120107,defaults=false,record=true,instance=3004,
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
        local s=new{encounter=3470,interface=120107,record=true}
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
        local seasons=new{encounter=3379,interface=120107}.nsi.EncounterIDsBySeason
        for season,ids in ipairs(seasons) do
            for index,id in ipairs(ids) do
                local s=new{encounter=id,interface=season==3 and 120200 or 120107,record=true}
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

    test("All seven 12.2 scripted bosses start and clean up for Heroic and Mythic",function()
        for id=3540,3546 do
            for difficulty=15,16 do
                for index,role in ipairs({"DAMAGER","TANK","HEALER"}) do
                    local s=new{encounter=id,difficulty=difficulty,role=role,threat=3}
                    s:start()
                    s:advance(180)
                    s:stop(false)
                    local before=#s.alerts
                    s:advance(600)
                    assert(#s.alerts==before,"stale alerts for "..id)
                end
            end
        end
    end)
end
