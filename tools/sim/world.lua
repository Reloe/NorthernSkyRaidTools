-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local World = {}
World.__index = World

local secrets = dofile("tools/sim/secrets.lua")
World.secret = secrets.wrap

local function copy(t)
    if type(t) ~= "table" or secrets.isSecret(t) then return t end
    local result = {}
    for key, value in pairs(t) do result[key] = copy(value) end
    return result
end

local function cancel(timer) timer.cancelled = true end
local function isCancelled(timer) return timer.cancelled end

function World:advance(target)
    assert(target >= self.now and target < math.huge, "invalid or non-monotonic time")
    local count = 0
    while true do
        local first
        for index = #self.timers, 1, -1 do
            local timer = self.timers[index]
            if timer.cancelled then
                table.remove(self.timers, index)
            elseif timer.at <= target and (not first or timer.at <= first.at) then
                first = timer
            end
        end
        if not first then break end
        count = count + 1
        assert(count < 100000, "runaway timer loop")
        self.now = first.at
        self.fired = self.fired + 1
        if first.interval and first.remaining > 1 then
            first.at = first.at + first.interval
            first.remaining = first.remaining - 1
        else
            first.cancelled = true
        end
        first.fn(first)
    end
    self.now = target
end

local timelineSecrets = {"spellName","spellID","iconFileID","icons","severity","isApproximate"}
local warningSecrets = {"text","casterGUID","casterName","targetGUID","targetName","iconFileID",
    "tooltipSpellID","isDeadly","color"}
local warningCaps = {iconFileID=secrets.caps.Asset, isDeadly=secrets.caps.Toggle, color=secrets.caps.Color}

function World:emit(event, ...)
    if event:match("^UNIT_SPELLCAST_") and self.env.C_Secrets.ShouldUnitSpellCastingBeSecret(...) then
        local unit = ...
        return self:dispatch(event,unit,self:secret(),self:secret(),self:secret())
    end
    if self.combat and self.options.restricted~=false then
        if event=="ENCOUNTER_WARNING" then
            local info=copy(...)
            if self.env.issecretvalue(info) then return self:dispatch(event,info) end
            for i,key in ipairs(warningSecrets) do info[key]=self:secret(info[key],warningCaps[key]) end
            return self:dispatch(event,info)
        elseif event=="ENCOUNTER_TIMELINE_EVENT_ADDED" then
            local info=...
            if not self.env.issecretvalue(info) and info.source==self.env.Enum.EncounterTimelineEventSource.Encounter then
                info=copy(info)
                for i,key in ipairs(timelineSecrets) do info[key]=self:secret() end
                local entry=self.events[info.id]
                if entry then entry.info=info end
                return self:dispatch(event,info)
            end
        end
    end
    return self:dispatch(event,...)
end

function World:dispatch(event, ...)
    self.dispatched = self.dispatched + 1
    local unit = ...
    for index = 1, #self.frames do
        local frame = self.frames[index]
        local filter = frame.events[event]
        if frame.OnEvent and (filter == true or (filter and filter[unit])) then
            frame:OnEvent(event, ...)
        end
    end
end

function World:unit(token, fields)
    local unit = self.units[token] or {}
    for key, value in pairs(fields) do unit[key] = value end
    self.units[token] = unit
    return unit
end

function World:timeline(id, duration, queue)
    local info = {id=id, duration=duration, maxQueueDuration=queue or 0,
        source=self.env.Enum.EncounterTimelineEventSource.Encounter}
    self.events[id] = {info=info, state=0, finish=self.now + duration}
    self:emit("ENCOUNTER_TIMELINE_EVENT_ADDED", info)
end

function World:state(id, state)
    local entry = assert(self.events[id], "unknown timeline ID "..id)
    if state == 1 and entry.state == 0 then entry.left = entry.finish - self.now end
    if state == 0 and entry.state == 1 then entry.finish = self.now + entry.left end
    entry.state = state
    self:emit("ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", id)
end

function World:remove(id)
    self.events[id] = nil
    self:emit("ENCOUNTER_TIMELINE_EVENT_REMOVED", id)
end

local Frame = {}
Frame.__index = Frame
function Frame:RegisterEvent(event) self.events[event] = true end
function Frame:RegisterUnitEvent(event, ...)
    local units = {}
    for index = 1, select("#", ...) do
        local unit = select(index, ...)
        if unit then units[unit] = true end
    end
    self.events[event] = units
end
function Frame:UnregisterEvent(event) self.events[event] = nil end
function Frame:UnregisterAllEvents() self.events = {} end
function Frame:IsEventRegistered(event) return self.events[event] ~= nil end
function Frame:SetScript(key, fn) self[key] = fn end
function Frame:Show() self.shown = true end
function Frame:Hide() self.shown = false end
function Frame:IsShown() return self.shown end
function Frame:SetEnabled(enabled) self.enabled=enabled end
function Frame:SetUnit(unit) self.unit=unit end
function Frame:AddAuraSlot(key,filter) return setmetatable({key=key,filter=filter},Frame) end
function World:display(info)
    return setmetatable({shown=true, info=info, events={}}, Frame)
end
function Frame:CreateFontString() return setmetatable({}, Frame) end
Frame.CreateTexture = Frame.CreateFontString
function Frame:SetFormattedText(format, ...)
    self.text=secrets.formatText(format,...)
end
function Frame:SetTextColor(...)
    secrets.check("SetTextColor","Color",...)
    self.color={...}
end
function Frame:SetStatusBarColor(...)
    secrets.check("SetStatusBarColor","Color",...)
    self.fill={...}
end
function Frame:SetSwipeColor(...)
    secrets.check("SetSwipeColor","Color",...)
    self.fill={...}
end
function Frame:SetColorTexture(...)
    secrets.check("SetColorTexture","Color",...)
    self.rgba={...}
end
function Frame:SetMinMaxValues(low,high)
    secrets.check("SetMinMaxValues","Scalar",low,high)
    self.low,self.high=low,high
end
function Frame:SetValue(value)
    secrets.check("SetValue","Scalar",value)
    self.value=value
end
function Frame:SetAlphaFromBoolean(value,yes,no)
    secrets.check("SetAlphaFromBoolean","Toggle",value)
    secrets.check("SetAlphaFromBoolean","Color",yes,no)
end
function Frame:SetSpriteSheetCell(cell,...)
    secrets.check("SetSpriteSheetCell","Index",cell)
    for i=1,select("#",...) do
        assert(not secrets.isSecret(select(i,...)), "SetSpriteSheetCell requires public dimensions")
    end
end
for method,cap in pairs({SetAlpha="Color",SetVertexColor="Color",SetTexCoord="Scalar",
        SetTexture="Asset",SetAtlas="Asset",SetDrawSwipe="Toggle",SetDrawEdge="Toggle",SetDrawBling="Toggle"}) do
    Frame[method] = function(self,...) secrets.check(method,cap,...) end
end
for method in ("SetFrameStrata SetSize SetScale SetPoint SetFont ClearAllPoints SetBackdrop "..
    "SetBackdropColor SetBackdropBorderColor SetAllPoints SetWidth SetHeight"):gmatch("%S+") do
    Frame[method] = function() end
end

return function(options)
    local sim = setmetatable({now=0, timers={}, frames={}, units={}, events={}, options=options}, World)
    sim.isForever = options.interface > 16000 and options.interface < 20000
    sim.dispatched, sim.fired, sim.scheduled = 0, 0, 0
    local env = {
        assert=assert, error=error, ipairs=ipairs, next=next, pairs=pairs, pcall=pcall,
        select=select, tonumber=tonumber, tostring=tostring, type=type, unpack=table.unpack,
        math=math, string=string, table=table, setmetatable=setmetatable, getmetatable=getmetatable,
        tinsert=table.insert, tremove=table.remove, format=string.format, strlower=string.lower,
        strtrim=function(s) return s:match("^%s*(.-)%s*$") end,
        CopyTable=copy, wipe=function(t) for k in pairs(t) do t[k]=nil end return t end,
        tContains=function(t,v) for i,x in ipairs(t) do if x == v then return true end end return false end,
        geterrorhandler=function() return error end,
    }
    sim.env, env._G = env, env
    env.loadstring = function(code) return load(code, "addon condition", "t", env) end
    env.GetTime = function() return sim.now end
    env.C_AddOns = {IsAddOnLoaded=function(name) return name=="Blizzard_AuraContainer" end}
    env.AuraContainerSortMethod = {ExpirationOnly="ExpirationOnly"}
    env.AuraContainerSortDirection = {Reverse="Reverse"}
    env.ApproximatelyEqual = function(a,b,epsilon) return math.abs(a-b)<epsilon end
    env.RepopMe = function() sim.releaseRequestedAt = sim.now end
    env.CreateFrame = function()
        local frame = setmetatable({events={}, shown=true}, Frame)
        table.insert(sim.frames, frame)
        return frame
    end
    local function timer(delay, fn, iterations)
        assert(delay >= 0 and delay < math.huge and (not iterations or delay > 0), "invalid timer")
        local t = {at=sim.now+delay, fn=fn, Cancel=cancel, IsCancelled=isCancelled,
            interval=iterations and delay, remaining=iterations}
        table.insert(sim.timers, t)
        sim.scheduled = sim.scheduled + 1
        return t
    end
    env.C_Timer = {
        NewTimer=timer, NewTicker=function(d,f,n) return timer(d,f,n or math.huge) end,
        After=function(d,f) timer(d,function() f() end) end,
    }
    env.hasanysecretvalues = function(...)
        for i=1,select("#",...) do if env.issecretvalue(select(i,...)) then return true end end
        return false
    end
    env.InCombatLockdown = function() return sim.combat == true end
    local function restricted() return sim.combat==true and options.restricted~=false end
    env.C_Secrets = {ShouldAurasBeSecret=restricted}
    function env.C_Secrets.ShouldUnitSpellCastingBeSecret(token)
        return token:match("^boss%d+$")~=nil or (restricted() and token~="player" and token~="pet")
    end
    env.C_Secrets.ShouldUnitSpellCastBeSecret=env.C_Secrets.ShouldUnitSpellCastingBeSecret
    env.C_DateAndTime = {GetCurrentCalendarTime=function() return {hour=0,minute=0} end}
    env.GetDifficultyInfo = tostring
    env.GetBuildInfo = function() return nil, nil, nil, options.interface end
    env.GetInstanceInfo = function() return "Simulation", "raid", options.difficulty, nil, nil, nil, nil,
        options.encounter==1084 and 249 or options.instance end
    env.GetMinimapZoneText = function() return options.minimapZone or "" end
    env.GetSubZoneText = function() return options.subZone or "" end
    env.C_Map = {
        GetBestMapForUnit = function() return options.uiMapID end,
        GetAreaInfo = function(id) return options.areas and options.areas[id] end,
    }
    local player = sim:unit("player", {exists=true, name=sim.isForever and "Alex Storm" or "Alex",
        role=options.role or "DAMAGER", class=options.class or "WARRIOR", classID=options.classID or 1})
    sim.units.raid1 = player
    sim:unit("boss1", {exists=true, attack=true, reaction=2, threat=options.threat})
    local missing = {}
    local function unit(token) return sim.units[token] or missing end
    env.UnitExists = function(token) return unit(token).exists == true end
    env.UnitName = function(token)
        local u=unit(token)
        if restricted() and u.exists and (u.secretName or (token:match("^boss%d+$") and u.secretName~=false)) then
            return sim:secret()
        end
        return u.name
    end
    env.UnitClass = function(token) local u=unit(token) return u.class,u.class,u.classID end
    env.UnitGroupRolesAssigned = function(token) return unit(token).role or "NONE" end
    env.UnitIsUnit = function(a,b) return sim.units[a] ~= nil and sim.units[a]==sim.units[b] end
    function env.C_Secrets.ShouldUnitThreatStateBeSecret(who,boss)
        return restricted() and unit(boss).secretThreat==true
    end
    env.UnitThreatSituation = function(who,boss)
        if env.C_Secrets.ShouldUnitThreatStateBeSecret(who,boss) then return sim:secret() end
        return unit(boss).threat
    end
    env.UnitReaction = function(who,boss) return unit(boss).reaction end
    env.UnitCanAttack = function(who,boss) return unit(boss).attack end
    env.UnitIsFriend = function(who,boss) return unit(boss).friend end
    env.UnitIsGroupLeader = function() return false end
    env.UnitIsGroupAssistant = env.UnitIsGroupLeader
    env.GetNumGroupMembers = function() return options.size or 20 end
    env.UnitInRaid = function(token) return token=="player" and 1 or tonumber(token:match("^raid(%d+)$")) end
    env.GetRaidRosterInfo = function(index)
        if index == 1 then return player.name, 0, options.group or 1 end
    end
    env.IsInRaid = function() return true end
    env.Enum = {EncounterTimelineEventSource={Encounter=0,Script=1,EditMode=2},
        EncounterEventSeverity={Low=0,Medium=1,High=2}, PowerType={Energy=3}, LuaCurveType={Linear=0,Step=1},
        EncounterTimelineEventState={Active=0,Paused=1,Finished=2,Canceled=3}}
    secrets.install(sim)
    local function hiddenPower(token)
        local u=unit(token)
        return restricted() and u.exists==true and (u.secretPower==true or (token:match("^boss%d+$")~=nil and u.secretPower~=false))
    end
    env.C_Secrets.ShouldUnitPowerBeSecret=hiddenPower
    env.UnitPower = function(token)
        local value = unit(token).power or 0
        if hiddenPower(token) then return sim:secret(value,secrets.numeric) end
        return value
    end
    env.UnitPowerPercent = function(token, kind, unmodified, curve)
        local u = unit(token)
        local percent = (u.power or 0) / (u.maxPower or 100)
        if hiddenPower(token) then percent=sim:secret(percent,secrets.numeric) end
        if curve then return curve:Evaluate(percent) end
        return percent
    end
    local function secretAmount(value)
        if options.restricted ~= false then return sim:secret(value,secrets.numeric) end
        return value
    end
    env.UnitGetTotalAbsorbs = function(token) return secretAmount(unit(token).absorbs or 0) end
    env.UnitHealth = function(token) return secretAmount(unit(token).health or 0) end
    env.UnitHealthPercent = function(token, predicted, curve)
        local u = unit(token)
        local percent = secretAmount((u.health or 0) / (u.maxHealth or 100))
        if curve then return curve:Evaluate(percent) end
        return percent
    end
    env.C_EncounterTimeline = {
        GetEventList=function()
            local ids={}
            for id in pairs(sim.events) do table.insert(ids,id) end
            table.sort(ids)
            return ids
        end,
        GetEventInfo=function(id) local entry=sim.events[id] return entry and entry.info end,
        GetEventState=function(id) local entry=sim.events[id] return entry and entry.state end,
        GetEventTimeRemaining=function(id)
            local entry=sim.events[id]
            if not entry then return end
            if entry.state==1 then return math.max(0, entry.left) end
            return entry.state==0 and math.max(0, entry.finish-sim.now) or 0
        end,
    }
    return sim
end
