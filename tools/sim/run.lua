-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function usage()
    error([=[
Run from the repository root with Lua 5.4:
  lua tools/sim/run.lua check
  lua tools/sim/run.lua test
  lua tools/sim/run.lua bench [--save | --compare [percent]]
  lua tools/sim/run.lua list SAVEDVARIABLES
  lua tools/sim/run.lua replay SAVEDVARIABLES INDEX|all [--trace] [--strict] [--alerts]
      [--view] [--addons ADDONS_DIRECTORY]
      [--interface 120200 | --fallback-interface 120200] [--role TANK --threat 3] [--tolerance 0.15] [--no-defaults]
      [--combat COMBATLOG PULL_NUMBER NPC_ID boss1]
]=],0)
end

local function tests()
    local passed,failed=0,0
    local function test(name,fn)
        local ok,reason=xpcall(fn,debug.traceback)
        if ok then
            passed=passed+1
            print("ok  "..name)
        else
            failed=failed+1
            print("FAIL  "..name.."\n"..reason)
        end
    end
    local new=dofile("tools/sim/engine.lua")
    local bosses={}
    assert(loadfile("NorthernSkyRaidTools/BossData.lua"))("NorthernSkyRaidTools",bosses)
    assert(#bosses.CurrentEncounterIDList>0,"empty current encounter list")
    dofile("tools/sim/encounters.lua")(test,new)
    dofile("tools/sim/previewtests.lua")(test,new,bosses)
    dofile("tools/sim/practicetests.lua")(test,new)
    dofile("tools/sim/tests.lua")(test,new,bosses)
    dofile("tools/sim/remindertests.lua")(test,new)
    dofile("tools/sim/casttests.lua")(test,new)
    dofile("tools/sim/secrettests.lua")(test,new)
    dofile("tools/sim/auratests.lua")(test,new)
    dofile("tools/sim/auraperftests.lua")(test,new)
    dofile("tools/sim/wrappedtests.lua")(test)
    print(("%d passed, %d failed"):format(passed,failed))
    return failed==0
end

local function recorded(command)
    local recordings=dofile("tools/sim/recordings.lua")
    local replay=dofile("tools/sim/replay.lua")
    if not arg[2] then usage() end
    local pulls=recordings.read(arg[2])
    assert(#pulls>0,"no recorded encounters")
    if command=="list" then
        for index,p in ipairs(pulls) do
            print(("#%d  encounter %d  difficulty %s  %.2fs  %s  %d events  %d cast events"):format(
                index,p.encounter,tostring(p.difficulty),p.seconds,p.success and "kill" or "wipe",#p.events,p.casts))
        end
        return true
    end
    local selected=tonumber(arg[3])
    if not pulls[selected] and arg[3]~="all" then usage() end
    local opts={tolerance=0.15}
    local i=4
    while i<=#arg do
        local flag=arg[i]
        if flag=="--combat" then
            if not selected or not arg[i+4] or opts.combat then usage() end
            opts.combat={arg[i+1],assert(tonumber(arg[i+2])),assert(tonumber(arg[i+3])),arg[i+4]}
            i=i+4
        elseif flag=="--view" then opts.view=true
        elseif flag=="--addons" then opts.addons=assert(arg[i+1],"expected AddOns directory") i=i+1
        elseif flag=="--fallback-interface" then
            opts.fallbackInterface=assert(tonumber(arg[i+1]),"expected interface number")
            i=i+1
        elseif flag=="--role" then
            opts.role=arg[i+1]
            assert(opts.role=="TANK" or opts.role=="DAMAGER" or opts.role=="HEALER","unsupported role")
            i=i+1
        elseif flag=="--interface" or flag=="--threat" or flag=="--tolerance" then
            opts[flag:sub(3)]=assert(tonumber(arg[i+1]),"expected number for "..flag)
            i=i+1
        elseif flag=="--trace" then opts.trace=true
        elseif flag=="--alerts" then opts.alerts=true
        elseif flag=="--strict" then opts.strict=true
        elseif flag=="--no-defaults" then opts.defaults=false
        else usage() end
        i=i+1
    end
    local matched,different,incomplete,failed=0,0,0,0
    local viewer=opts.view and dofile("tools/sim/viewer.lua")
    opts.layout=dofile("tools/sim/layout.lua").read(arg[2])
    local entries={}
    print(opts.alerts and "Comparing phases and built-in alert timings." or "Comparing phase markers only.")
    print("Display requests use simulated units, settings and timers.")
    local function play(index,p)
        if opts.combat then recordings.merge(p,table.unpack(opts.combat)) end
        local sim=replay.prepare(p,opts)
        local gaps=replay.play(sim,p)
        local issues=replay.compare(sim,p,gaps,opts.tolerance,opts.alerts)
        local status
        if next(gaps) then status="INCOMPLETE" incomplete=incomplete+1
        elseif #issues>0 then status="DIFF" different=different+1
        else status="MATCH" matched=matched+1 end
        print(("%s #%d %d %s (%.2fs, %d events, %d alerts, %d cast events%s, %d unmatched removals)"):format(
            status,index,p.encounter,sim.nsi.BossNames[p.encounter],p.seconds,#p.events,#sim.alerts,
            p.merged or p.casts,p.merged and " inferred" or "",sim.unmatchedRemovals))
        for j,issue in ipairs(issues) do print("  "..issue) end
        if viewer then entries[#entries+1]=viewer.capture(sim,p,index,status,issues,opts.alerts) end
        if opts.trace then
            for j,phase in ipairs(sim.phases) do print(("  %8.3f phase %s"):format(phase.time,phase.phase)) end
            for j,a in ipairs(sim.alerts) do print(("  %8.3f P%s %s (%.3fs)"):format(a.time,a.phase,a.id,a.duration)) end
            for j,cue in ipairs(sim.sounds) do
                if cue.time<p.seconds then print(("  %8.3f %s %s"):format(cue.time,cue.file and "Sound" or "TTS",cue.file or cue.text)) end
            end
        end
    end
    for index,p in ipairs(pulls) do
        if not selected or index==selected then
            local ok,reason=xpcall(play,debug.traceback,index,p)
            if not ok then
                print(("ERROR #%d %s"):format(index,reason))
                failed=failed+1
            end
        end
    end
    print(("%d matched, %d different, %d incomplete, %d errors"):format(matched,different,incomplete,failed))
    if viewer and #entries>0 then
        viewer.write(entries,opts.layout,opts.addons)
        if failed>0 then os.exit(3) end
    end
    return failed==0 and (not opts.strict or different+incomplete==0)
end

local command=arg[1] or "check"
local success
if command=="test" or command=="check" then
    if arg[2] then usage() end
    success=tests()
    if success and command=="check" then success=dofile("tools/sim/benchmark.lua")() end
elseif command=="bench" then
    local mode=arg[2]
    if mode and mode~="--save" and mode~="--compare" then usage() end
    if arg[4] or (arg[3] and (mode~="--compare" or not tonumber(arg[3]) or tonumber(arg[3])<0)) then usage() end
    success=dofile("tools/sim/benchmark.lua")(mode and mode:sub(3),tonumber(arg[3]))
elseif command=="list" or command=="replay" then
    success=recorded(command)
else usage() end
os.exit(success and 0 or 1)
