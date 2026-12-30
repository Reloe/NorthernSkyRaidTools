-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local world = dofile("tools/sim/world.lua")
local installAuras = dofile("tools/sim/auras.lua")
local root = "NorthernSkyRaidTools/"
local bosses = {}
for line in io.lines(root.."NorthernSkyRaidTools.toc") do
    local path = line:match("^(EncounterAlerts/MidnightS%d+/[%w]+%.lua)")
    if path then table.insert(bosses, path) end
end

local function ignore() end
local function start(sim)
    local n, opts = sim.nsi, sim.options
    assert(not n.EncounterID, "already in an encounter")
    sim.combat = true
    sim:emit("ENCOUNTER_START", opts.encounter, n.BossNames[opts.encounter], opts.difficulty, opts.size or 20)
    assert(n.EncounterID == opts.encounter, "encounter rejected for this client/difficulty")
end

local function stop(sim, success)
    local n, opts = sim.nsi, sim.options
    assert(n.EncounterID, "no encounter to end")
    sim:emit("ENCOUNTER_END", opts.encounter, n.BossNames[opts.encounter], opts.difficulty, opts.size or 20, success and 1 or 0)
    sim.combat = false
    sim.events = {}
    assert(not n.EncounterID and not n.Phase, "encounter state survived cleanup")
end

return function(options)
    options.interface = options.interface or 120200
    options.difficulty = options.difficulty or 16
    local id = assert(options.encounter)
    local sim = world(options)
    local env = sim.env
    installAuras(sim)
    sim.start, sim.stop = start, stop
    sim.alerts, sim.phases, sim.glows, sim.sounds = {}, {}, {}, {}
    local settings = {enabled=true, ReminderFrame={}, PersonalReminderFrame={}, SpellDisplayType="Icon",
        SpellDuration=6, TextDuration=6, SpellTTSTimer=0, TextTTSTimer=0, GlowSettings={}}
    for index,key in ipairs({"IconSettings","BarSettings","TextSettings","CircleSettings"}) do
        settings[key] = {Sticky=0, Decimals=3}
    end
    env.NSRTTimelineData = {}
    env.NSRT = {Settings={DebugLogs=options.record}, EncounterAlerts={}, Alerts={ReloeReminders=true, Groups={}},
        ReminderSettings=settings}
    local n = {Callbacks={}, InitializeAlerts={}, EncounterAlertStart={}, EncounterAlertStop={},
        AddAssignments={}, DetectPhaseChange={}, NSRTFrame=env.CreateFrame(), Reminder=options.note,
        spectable={}, meleetable={}, LS={}, Interrupts={}, ReminderText={}, ReminderIcon={}, ReminderBar={}, ReminderCircle={}}
    n.NSRTFrame.generic_display = env.CreateFrame()
    sim.nsi, env.NorthernSkyRaidTools = n, n
    env.NSAPI = {GetName=function(self,unit) return env.UnitName(unit) end}
    local function addon(path)
        assert(loadfile(root..path, "t", env))("NorthernSkyRaidTools", n)
    end
    addon("Functions.lua")
    function env.NSAPI:GetRange(unit)
        local state=sim.units[unit]
        if state and state.exists then return state.minRange,state.maxRange end
    end
    env.C_ActionBar={HasExtraActionBar=function() return sim.extraAction==true end}
    addon(n:IsForever() and "BossDataForever.lua" or "BossData.lua")
    addon("ReminderParser.lua")
    addon("Reminders.lua")
    addon("EventHandler.lua")
    addon("EncounterAlerts/Alerts.lua")
    env.GetLocale=function() return "enUS" end
    addon("EncounterAlerts/Locales/Core.lua")
    if not n:IsForever() then addon("EncounterAlerts/Locales/enUS.lua") end
    function n:Loc(text) return text end
    addon("AuraTracking.lua")

    -- Replace display and external subsystem boundaries, leaving scheduling and load checks in NSRT.
    if not options.personalNotes then n.LoadPersReminder = ignore end
    for key in ("InitAuraSystem InitAuraTracking InitAuraGlows UpdateAuraGlowVisibility "..
        "UpdateAuraTrackingEncounterVisibility "..
        "CreateAuraContainerCircle HideAuraContainerCircle ReadInterruptNote ResetInterrupts HideInterruptBar HideInterrupt "..
        "RegisterAuraSoundCategory RegisterBuiltinAuraGlow MakeDraggable GetGlobalFontPath DisplaySecretText"):gmatch("%S+") do
        n[key] = ignore
    end
    function n:GetMySpecID() return options.spec or 71 end
    n.LSM = {Fetch=ignore}
    function n.LS.MySpecialization()
        return n:GetMySpecID(), sim.units.player.role, options.position or "MELEE"
    end
    local callbacks = {}
    function n.RegisterCallback(owner, event, fn)
        callbacks[event] = callbacks[event] or {}
        callbacks[event][owner] = fn
    end
    function n.UnregisterCallback(owner, event)
        if callbacks[event] then callbacks[event][owner] = nil end
    end
    function n.Callbacks:Fire(event, ...)
        if not callbacks[event] then return end
        for owner, fn in pairs(callbacks[event]) do fn(event, ...) end
    end
    addon("PaceComparison.lua")
    n.RegisterCallback(sim, "NSRT_PHASE", function(event, phase)
        table.insert(sim.phases, {time=sim.now, phase=phase})
    end)
    n:UpdateDebugLogEvents()
    function n:SetBuiltinAuraGlowActive(key,active)
        table.insert(sim.glows, {time=sim.now, key=key, active=active})
    end
    function n:ActivateBuiltinAuraGlow(key) self:SetBuiltinAuraGlowActive(key,true) end
    function n:DeactivateBuiltinAuraGlow(key) self:SetBuiltinAuraGlowActive(key,false) end
    if not options.benchmark then
        dofile("tools/sim/display.lua")(sim)
    else
        function n:PlayReminderSound(info)
            table.insert(sim.sounds,{time=sim.now,info=info})
        end
        function n:DisplayReminder(info, bypass)
            if not self:CheckReminderLogic(info) and not bypass then return end
            local duration = info.dur or 8
            info.expires = info.totalDuration and info.expires or sim.now + duration
            info.startTime = info.expires - (info.totalDuration or duration)
            table.insert(sim.alerts, {time=sim.now, id=info.internalID or info.text or info.spellID,
                duration=duration, phase=self.Phase, text=info.text, spell=info.spellID,
                builtin=info.ReloeReminder})
            local frame = sim:display(info)
            self:FireCallback("NSRT_REMINDER_SHOW", info, frame)
            return frame
        end
        function n:HideReminder(info, frame) if frame then frame:Hide() end end
    end

    assert(n.BossNames[id], "unknown encounter for this build: "..id)
    if not n:IsForever() then
        local season = assert(n.EncounterSeasons[id], "unknown season")
        for index,path in ipairs(bosses) do
            if path:find("/MidnightS"..season.."/",1,true) then addon(path) end
        end
        assert(n.InitializeAlerts[id], "no encounter script for this build: "..id)
        if options.defaults ~= false then n.InitializeAlerts[id](n) end
    end
    return sim
end
