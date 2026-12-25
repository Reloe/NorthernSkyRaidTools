-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local viewer = {}
local spells={}
local clips,phrases,phraseIDs={},{},{}

local function escape(ch) return ("\\u%04x"):format(ch:byte()) end
local function json(value)
    local kind = type(value)
    if kind=="string" then
        return '"'..value:gsub('[%z\1-\31"\\<>&]',escape)..'"'
    elseif kind=="boolean" or kind=="number" then
        if kind=="number" and not (math.abs(value)<math.huge) then return "null" end
        return tostring(value)
    end
    assert(kind=="table" and not getmetatable(value), "unsupported viewer data")
    local parts={}
    if #value>0 or not next(value) then
        for i,v in ipairs(value) do parts[i]=json(v) end
        return "["..table.concat(parts,",").."]"
    end
    for key,v in pairs(value) do parts[#parts+1]=json(key)..":"..json(v) end
    return "{"..table.concat(parts,",").."}"
end

local function fields(sim,src,keys)
    local result={}
    for key in keys:gmatch("%S+") do
        local value=src[key]
        if sim.env.issecretvalue(value) then
            if key=="text" then result[key]="Restricted" end
        elseif type(value)=="string" or type(value)=="boolean" or type(value)=="number" then
            result[key]=value
        end
    end
    return result
end

function viewer.capture(sim,pull,index,status,issues,checkAlerts)
    local data={index=index, boss=sim.nsi.BossNames[pull.encounter], id=pull.encounter,
        role=sim.units.player.role, difficulty=pull.difficulty, seconds=pull.seconds,
        interface=sim.options.interface, success=pull.success, merged=pull.merged, status=status,
        phases=sim.phases, expected=pull.phases, recorded=pull.alerts, issues=issues,
        threat=sim.options.threat, checkAlerts=checkAlerts, recordsAlerts=pull.recordsAlerts,
        casts=pull.casts, alerts={}, events={}, sounds={}}
    for i,a in ipairs(sim.alerts) do
        local row=fields(sim,a,"time id phase spell name text kind duration hide sticky tts background glow")
        if type(row.spell)=="number" then spells[row.spell]=true end
        row.moves,row.lines,row.progress,row.ticks=a.moves,a.lines,a.progress,a.ticks
        for i,key in ipairs({"color","fill"}) do
            if type(a[key])=="table" and not sim.env.issecretvalue(a[key]) then
                row[key]={}
                for channel=1,4 do
                    local c=a[key][channel]
                    row[key][channel]=type(c)=="number" and c or 1
                end
            end
        end
        data.alerts[i]=row
    end
    for i,cue in ipairs(sim.sounds) do
        if cue.time<pull.seconds then
            local row=fields(sim,cue,"time text file voice volume overlap")
            if row.file then
                clips[row.file]=true
            elseif row.text then
                if not phraseIDs[row.text] then
                    phrases[#phrases+1]=row.text
                    phraseIDs[row.text]=#phrases
                end
                row.clip=phraseIDs[row.text]
            end
            data.sounds[#data.sounds+1]=row
        end
    end
    for i,e in ipairs(pull.events) do
        if e.name:match("^ENCOUNTER_") or e.name:match("^UNIT_SPELLCAST_") then
            data.events[#data.events+1]=fields(sim,e,"time name id duration state severity queue")
        end
    end
    return json(data)
end

local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function asset(path,kind)
    local file=io.open(path,"rb")
    if not file then return end
    local raw=file:read("a")
    file:close()
    if not kind then kind=raw:byte()==137 and "image/png" or "image/tga" end
    local pad=(-#raw)%3
    local encoded=(raw..string.rep("\0",pad)):gsub("...",function(chunk)
        local bits=string.unpack(">I3",chunk)
        local a,b,c,d=(bits>>18)+1,((bits>>12)&63)+1,((bits>>6)&63)+1,(bits&63)+1
        return alphabet:sub(a,a)..alphabet:sub(b,b)..alphabet:sub(c,c)..alphabet:sub(d,d)
    end)
    return "data:"..kind..";base64,"..encoded:sub(1,#encoded-pad)..string.rep("=",pad)
end

function viewer.write(entries,layout,addons)
    assert(#entries>0,"no playable pulls")
    local media={layout=layout,fonts={},icons={},sounds={},missing=0}
    for file in pairs(clips) do
        local mime=file:lower():match("%.ogg$") and "audio/ogg" or "audio/mpeg"
        media.sounds[file]=asset("NorthernSkyRaidTools/Media/Sounds/"..file,mime)
    end
    media.fonts.Expressway=asset("NorthernSkyRaidTools/Media/Fonts/Expressway.TTF","font/ttf")
    local fontFiles={
        ["PT Sans Narrow Bold"]="M33kAuras/Media/Fonts/PTSansNarrow-Bold.ttf",
        ["PT Sans Narrow Regular"]="M33kAuras/Media/Fonts/PTSansNarrow-Regular.ttf",
        ["PT Sans Narrow"]="TimelineReminders/LiquidUI/Media/Fonts/PTSansNarrow.ttf",
    }
    for i,kind in ipairs({"Text","Bar","Icon","Circle"}) do
        local name=layout[kind].Font
        if addons and fontFiles[name] and not media.fonts[name] then
            media.fonts[name]=asset(addons.."/"..fontFiles[name],"font/ttf")
        end
    end
    media.bar=asset("NorthernSkyRaidTools/Media/StatusBars/Atrocity.tga","image/tga")
    for id in pairs(spells) do
        local icon=asset("tools/sim/local/icons/"..id..".icon")
        if icon then media.icons[tostring(id)]=icon else media.missing=media.missing+1 end
    end
    local template=assert(io.open("tools/sim/viewer.html","rb"))
    local source=template:read("*a")
    template:close()
    local script=assert(io.open("tools/sim/render.js","rb"))
    local render=script:read("a")
    script:close()
    source=source:gsub("/%*RENDER%*/",function() return render end)
    source=source:gsub("<!%-%-PHRASES%-%->",function() return json(phrases) end)
    local before,after=source:match("^(.-)<!%-%-PULLS%-%->(.*)$")
    assert(before and after,"missing replay data slot")
    local path="tools/sim/preview.html"
    local out=assert(io.open(path,"wb"))
    assert(out:write(before,'{"media":',json(media),',"pulls":[',table.concat(entries,","),"]}",after))
    assert(out:close())
    print(("Open %s in a browser (%d pulls)"):format(path,#entries))
end

return viewer
