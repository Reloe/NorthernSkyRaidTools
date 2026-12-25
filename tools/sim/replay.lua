-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local new = dofile("tools/sim/engine.lua")
local replay = {}

function replay.prepare(pull, options)
    local opts = {encounter=pull.encounter, size=pull.size, difficulty=assert(pull.difficulty,"unknown difficulty"),
        interface=options.interface or pull.interface or options.fallbackInterface,
        role=options.role, threat=options.threat, defaults=options.defaults, layout=options.layout}
    return new(opts)
end

local function snapshot(sim, units)
    for index=1,8 do
        local token = "boss"..index
        local state = units:match(token.."([^, ]*)")
        local unit = sim:unit(token,{exists=state~=nil})
        unit.reaction = state and tonumber(state:match(":r(%d+)"))
        unit.attack = state and state:find(":attack",1,true)~=nil
        unit.friend = state and state:find(":friend",1,true)~=nil
    end
end

function replay.play(sim,pull)
    local gaps = {}
    local function gap(kind)
        gaps[kind] = (gaps[kind] or 0)+1
    end
    sim.unmatchedRemovals = 0
    if pull.additions==0 and not sim.nsi:IsForever() then gap("no timeline additions") end
    if #pull.phases==0 then gap("no reference phases") end
    sim:start()
    for index,e in ipairs(pull.events) do
        sim:advance(e.time)
        if e.units then snapshot(sim,e.units) end
        if e.name=="ENCOUNTER_TIMELINE_EVENT_ADDED" then
            if sim.events[e.id] then gap("duplicate addition") end
            sim:timeline(e.id,e.duration,e.queue)
        elseif e.name=="ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
            if sim.events[e.id] then sim:state(e.id,e.state) else gap("unknown state ID") end
        elseif e.name=="ENCOUNTER_TIMELINE_EVENT_REMOVED" then
            -- Removals can arrive for timers queued before the pull. Keep them visible in the report.
            if not sim.events[e.id] then sim.unmatchedRemovals = sim.unmatchedRemovals + 1 end
            sim:remove(e.id)
        elseif e.name=="ENCOUNTER_WARNING" then
            sim:emit(e.name,{duration=e.duration,severity=e.severity})
        elseif e.name=="UNIT_SPELLCAST_START" or e.name=="UNIT_SPELLCAST_CHANNEL_START" or e.name=="UNIT_SPELLCAST_SUCCEEDED" then
            sim:emit(e.name,e.id)
        elseif e.name=="INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
            sim:emit(e.name)
        elseif e.name=="UNIT_TARGETABLE_CHANGED" or e.name=="UNIT_FLAGS" or e.name=="UNIT_FACTION" then
            sim:emit(e.name,e.id)
        else
            gap("unsupported event")
        end
    end
    sim:advance(pull.seconds)
    sim:stop(pull.success)
    local count=#sim.alerts
    sim:advance(pull.seconds+10)
    assert(#sim.alerts==count, "alert fired after encounter end")
    return gaps
end

function replay.compare(sim,pull,gaps,tolerance,checkAlerts)
    local errors = {}
    if checkAlerts and not pull.recordsAlerts then gaps["alert capture unavailable"]=1 end
    for kind,count in pairs(gaps) do table.insert(errors,kind.." x"..count) end
    table.sort(errors)
    for i=1,math.max(#pull.phases,#sim.phases) do
        local want,got=pull.phases[i],sim.phases[i]
        if not want or not got or want.phase~=got.phase or math.abs(want.time-got.time)>tolerance then
            table.insert(errors,("phase #%d recorded %s, observed %s"):format(i,
                want and ("P%s@%.2f"):format(want.phase,want.time) or "-",
                got and ("P%s@%.2f"):format(got.phase,got.time) or "-"))
        end
    end
    if checkAlerts and pull.recordsAlerts then
        -- Alerts due on the same tick can arrive in a different order.
        local expected,observed={},{}
        for i,event in ipairs(pull.alerts) do
            local times=expected[event.id] or {}
            times[#times+1]=event.time
            expected[event.id]=times
        end
        for i,a in ipairs(sim.alerts) do
            if a.builtin then
                local index=(observed[a.id] or 0)+1
                observed[a.id]=index
                local want=expected[a.id] and expected[a.id][index]
                if not want or math.abs(want-a.time)>tolerance then
                    table.insert(errors,("%s #%d recorded %s, observed %.3f"):format(a.id,index,want or "-",a.time))
                end
            end
        end
        for id,times in pairs(expected) do
            local missing=#times-(observed[id] or 0)
            if missing>0 then table.insert(errors,("%s missing %d display(s)"):format(id,missing)) end
        end
    end
    return errors
end

return replay
