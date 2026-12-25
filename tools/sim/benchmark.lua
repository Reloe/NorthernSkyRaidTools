-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local new = dofile("tools/sim/engine.lua")
local path = "tools/sim/local.baseline"
local header = "NSRT-sim-v1 ".._VERSION
local workloads = {
    {"Mythic-Azhemoth", 100, function()
        local sim = new{encounter=3540,role="TANK",threat=3,benchmark=true}
        return function()
            local at = sim.now
            sim:start()
            sim:advance(at+100)
            sim:unit("boss2",{exists=true})
            sim:timeline(1,15)
            sim:advance(at+130)
            sim:unit("boss2",{exists=false})
            sim:emit("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
            sim:advance(at+149)
            sim:emit("ENCOUNTER_WARNING",{duration=3.5,severity=1})
            sim:advance(at+150)
            sim:emit("UNIT_SPELLCAST_START","boss1")
            sim:advance(at+170)
            for i=1,5 do sim:timeline(i+1,i==5 and 120 or i*3) end
            sim:advance(at+280)
            assert(sim.nsi.Phase==2 and sim.nsi.AzhemothTimerOffset==1)
            sim:stop(false)
            sim:advance(sim.now)
            assert(#sim.timers==0)
            local counts=("%d/%d/%d/%d"):format(sim.dispatched,sim.scheduled,sim.fired,#sim.alerts)
            sim.dispatched,sim.scheduled,sim.fired=0,0,0
            sim.alerts,sim.phases,sim.glows={}, {}, {}
            return counts
        end
    end},
    {"Parse-100-reminders", 16, function()
        local note = {"EncounterID:3540;"}
        for i=1,100 do note[i+1]="time:"..i..";dur:5;text:Test "..i..";tag:everyone;" end
        local n = new{encounter=3540,note=table.concat(note,"\n").."\n",benchmark=true}.nsi
        return function()
            n:ProcessReminder()
            assert(#n.ProcessedReminder[3540][1]==100)
            return "100"
        end
    end},
    {"Aura-load-5000", 10, function()
        local sim = new{encounter=3546,benchmark=true}
        local n = sim.nsi
        sim:start()
        local cfg = {builtin="ArchaedasStellarMight",
            loadConditions={EncounterIDs={[3546]=true},Difficulties={[16]=true},Roles={DAMAGER=true}}}
        assert(n.AuraTrackingBossBuiltins[cfg.builtin].isActive, "expected a phase-gated tracker")
        return function()
            local accepted=0
            for i=1,5000 do
                if n:EvaluateAuraTrackingLoad(cfg) then accepted=accepted+1 end
            end
            assert(accepted==5000)
            return "5000"
        end
    end},
}

local function measure(work)
    local times, allocations = {}, {}
    local name,batch,prepare=table.unpack(work)
    local run=prepare()
    local expected=run()
    for sample=1,11 do
        collectgarbage("collect")
        collectgarbage("stop")
        local before=collectgarbage("count")
        local start=os.clock()
        for i=1,batch do assert(run()==expected, "workload changed: "..name) end
        local seconds=os.clock()-start
        local delta=collectgarbage("count")-before
        collectgarbage("restart")
        times[sample]=seconds*1000000/batch
        allocations[sample]=delta/batch
    end
    table.sort(times)
    table.sort(allocations)
    assert(times[6]>0, "timer resolution too low, increase batch size")
    return {name=name,median=times[6],p90=times[10],kib=allocations[6],counts=expected}
end

return function(mode,limit)
    local baseline={}
    local file=io.open(path,"r")
    if mode=="compare" then assert(file, "run bench --save to establish a local baseline first") end
    if file then
        if mode~="save" then
            assert(file:read("*l")==header, "incompatible benchmark or Lua version")
            for line in file:lines() do
                local name,time,memory,counts=line:match("^(%S+) (%S+) (%S+) (%S+)$")
                baseline[name]={median=assert(tonumber(time)),kib=assert(tonumber(memory)),counts=counts}
            end
        end
        file:close()
    end
    local output,passed={header},true
    print("11 batches, microseconds per workload (os.clock), Lua allocation with GC paused")
    for index,work in ipairs(workloads) do
        local r=measure(work)
        local ref=baseline[r.name]
        local delta=""
        if ref then
            local time=(r.median/ref.median-1)*100
            local memory=(r.kib-ref.kib)/math.max(1,ref.kib)*100
            delta=("  vs baseline %+.1f%% time, %+.2f KiB"):format(time,r.kib-ref.kib)
            if ref.counts~=r.counts then
                delta=delta.."  WORK CHANGED"
                passed=false
            elseif limit and (time>limit or memory>limit) then
                delta=delta.."  OVER LIMIT"
                passed=false
            end
        elseif mode=="compare" or next(baseline) then
            error("missing baseline for "..r.name)
        end
        print(("%-22s median %7.1f  p90 %7.1f  %7.1f KiB  %s%s"):format(
            r.name,r.median,r.p90,r.kib,r.counts,delta))
        output[#output+1]=("%s %.6f %.6f %s"):format(r.name,r.median,r.kib,r.counts)
    end
    print("Encounter counts = events / scheduled timers / callbacks / display requests")
    if mode=="save" then
        local out=assert(io.open(path,"w"))
        assert(out:write(table.concat(output,"\n"),"\n"))
        assert(out:close())
        print("Saved "..path)
    end
    return passed
end
