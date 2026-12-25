-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local recordings = {}
local difficulties = {Normal=14, Heroic=15, Mythic=16}
local states = {Active=0, Paused=1, Finished=2, Canceled=3}
local prefix = "ENCOUNTER_TIMELINE_EVENT_"
local castEvents={START="UNIT_SPELLCAST_START",SUCCESS="UNIT_SPELLCAST_SUCCEEDED"}

local function parseEvent(line)
    local time, text = line:match("^%[%s*([%d%.]+)%]%s+(.+)$")
    assert(time, "invalid timestamp")
    local phase = text:match("^Phase Detected: ([%d%.]+)")
    if phase then return {time=tonumber(time), phase=assert(tonumber(phase))} end
    local name, rest = text:match("^([A-Z_]+)%s+id:%s+(.+)$")
    assert(name, "invalid event row")
    if name=="NSRT_REMINDER_SHOW" then
        return {name=name,time=assert(tonumber(time)),id=rest:match("^(.-)%s*$")}
    end
    local id = rest:match("^(%S+)")
    local event = {time=assert(tonumber(time)), name=name, id=tonumber(id) or id}
    local state = rest:match("state:%s+(.+)")
    if name == prefix.."ADDED" or name == "ENCOUNTER_WARNING" then
        event.duration = assert(tonumber(rest:match("dur:%s+([%d%.]+)")), "missing duration")
        event.queue = tonumber(rest:match("queue:%s+([%d%.]+)"))
        event.severity = tonumber(rest:match("severity:%s+(%d+)"))
        if name == "ENCOUNTER_WARNING" then assert(event.severity, "missing severity") end
    elseif name == prefix.."STATE_CHANGED" then
        event.state = assert(states[state], "unknown timeline state")
    elseif name == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        event.units = rest
    elseif name == "UNIT_TARGETABLE_CHANGED" or name == "UNIT_FACTION" or name == "UNIT_FLAGS" then
        event.units = state
    end
    if name:sub(1,#prefix)==prefix then assert(type(event.id)=="number", "invalid timeline ID") end
    return event
end

function recordings.decode(record)
    local m,s = (record.length or ""):match("^(%d+):(%d+)$")
    local pull = {encounter=assert(record.encID,"missing encounter ID"), difficulty=record.difficultyID
        or difficulties[record.difficulty] or tonumber(record.difficulty), interface=record.interface,
        size=record.groupSize, success=record.success, events={}, phases={}, alerts={}, additions=0, casts=0,
        recordsAlerts=record.recordsAlerts, rows=#record.events,
        seconds=record.seconds or (m and m*60+s), approximate=not record.seconds}
    assert(pull.seconds and type(pull.success)=="boolean", "incomplete encounter metadata")
    local last, canceled = 0, nil
    for index,line in ipairs(record.events) do
        local e = parseEvent(line)
        assert(e.time>=last, "non-monotonic timeline at row "..index)
        last = e.time
        if e.phase then
            table.insert(pull.phases,e)
        elseif e.name=="NSRT_REMINDER_SHOW" then
            table.insert(pull.alerts,e)
        elseif canceled and e.name==prefix.."REMOVED" and e.id==canceled.id and e.time==canceled.time then
            -- EventHandler emits this removal itself while handling Canceled.
            pull.syntheticRemovals = (pull.syntheticRemovals or 0)+1
        else
            e.order = index
            table.insert(pull.events,e)
            if e.name==prefix.."ADDED" then pull.additions=pull.additions+1 end
            if e.name:match("^UNIT_SPELLCAST_") then pull.casts=pull.casts+1 end
        end
        if not e.phase and e.name~="NSRT_REMINDER_SHOW" then canceled = e.state==3 and e or nil end
    end
    assert(last < pull.seconds+1.01, "events exceed pull length")
    pull.seconds = math.max(last,pull.seconds)
    return pull
end

-- Read only WoW's line-oriented serialization. Never evaluate SavedVariables or imports as Lua.
function recordings.read(path)
    local records, section, record = {}, false, nil
    for line in io.lines(path) do
        line = line:match("^%s*(.-)%s*$")
        if not section then
            if line:match("^NSRTTimelineData%s*=%s*{$") then section = true end
        elseif line=="{" then
            assert(not record, "unexpected nested record")
            record = {events={}}
        elseif line=="}" and not record then
            return records
        elseif line:match("^},") then
            if section=="events" then
                section=true
            else
                table.insert(records,recordings.decode(assert(record)))
                record=nil
            end
        elseif section=="events" then
            record.events[#record.events+1] = assert(line:match('^"(.-)",'),"invalid event string")
        elseif line:match('^%["events"%]%s*=%s*{') then
            section="events"
        elseif record then
            local field,value=line:match('^%["(%w+)"%]%s*=%s*(.-),')
            if field and field~="events" then
                if value=="true" or value=="false" then
                    record[field]=value=="true"
                else
                    record[field]=tonumber(value) or value:match('^"(.*)"$')
                end
            end
        end
    end
    error("missing or truncated NSRTTimelineData")
end

local function clock(line)
    -- WoW writes the UTC offset directly after the three millisecond digits.
    local h,m,s,ms = line:match("%s(%d+):(%d+):(%d+)%.(%d%d%d)")
    return assert(tonumber(h),"unsupported combat timestamp")*3600+m*60+s+ms/1000
end

-- Require an explicit NPC to boss-unit mapping. Combat logs do not identify unit tokens.
function recordings.merge(pull,path,number,npc,unit)
    assert(pull.casts==0 and not pull.merged, "recording already contains cast events")
    assert(number and npc and unit:match("^boss[1-8]$"), "expected combat pull number, NPC ID and boss unit")
    local start, count, casts = nil, 0, {}
    local function elapsed(line) return (clock(line)-start)%86400 end
    for line in io.lines(path) do
        if line:find("  ENCOUNTER_START,",1,true) then
            assert(not start, "combat pull has no end")
            count=count+1
            if count==number then
                local id,diff,size=line:match('ENCOUNTER_START,(%d+),".-",(%d+),(%d+)')
                assert(tonumber(id)==pull.encounter and tonumber(diff)==pull.difficulty, "encounter/difficulty mismatch")
                start=clock(line)
                pull.size=tonumber(size)
            end
        elseif start and line:find("  SPELL_CAST_",1,true) then
            local kind,source=line:match('  SPELL_CAST_(%u+),Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-')
            if castEvents[kind] and tonumber(source)==npc then
                table.insert(casts,{name=castEvents[kind],time=elapsed(line),id=unit,order=pull.rows+#casts+1})
            end
        elseif start and line:find("  ENCOUNTER_END,",1,true) then
            local id,diff,result=line:match('ENCOUNTER_END,(%d+),".-",(%d+),%d+,([01])')
            local seconds=elapsed(line)
            assert(tonumber(id)==pull.encounter and tonumber(diff)==pull.difficulty and
                (result=="1")==pull.success and math.abs(pull.seconds-seconds)<1.5, "pull outcome/duration mismatch")
            assert(#casts>0,"no boss casts matched the NPC")
            for index,e in ipairs(casts) do assert(e.time<=seconds, "cast outside combat pull") end
            for index,e in ipairs(casts) do table.insert(pull.events,e) end
            table.sort(pull.events,function(a,b)
                if a.time==b.time then return a.order<b.order end
                return a.time<b.time
            end)
            pull.seconds=math.max(seconds,pull.events[#pull.events].time)
            pull.merged=#casts
            return
        end
    end
    error("combat pull missing or truncated")
end

return recordings
