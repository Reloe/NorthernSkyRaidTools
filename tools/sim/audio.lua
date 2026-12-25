-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

return function(sim,layout)
    local env,n=sim.env,sim.nsi
    for key,value in pairs(layout.Settings) do env.NSRT.Settings[key]=value end
    for key,value in pairs(layout.ReminderSettings) do env.NSRT.ReminderSettings[key]=value end

    local media={}
    function n.LSM:Register(kind,name,path)
        media[kind]=media[kind] or {}
        media[kind][name]=path
    end
    function n.LSM:Fetch(kind,name) return media[kind] and media[kind][name] end
    function n.LSM:List(kind)
        local result={}
        for name in pairs(media[kind]) do result[#result+1]=name end
        return result
    end
    env.LibStub=function(key)
        assert(key=="LibSharedMedia-3.0")
        return n.LSM
    end
    assert(loadfile("NorthernSkyRaidTools/Media.lua","t",env))("NorthernSkyRaidTools",n)

    local sounds=sim.sounds
    env.PlaySoundFile=function(path)
        if type(path)~="string" then return false end
        local file=path:lower():match("^interface\\addons\\northernskyraidtools\\media\\sounds\\([^/\\:]+)$")
        if not file or not (file:match("%.ogg$") or file:match("%.mp3$")) then return false end
        local original=path:match("([^\\]+)$")
        local handle=io.open("NorthernSkyRaidTools/Media/Sounds/"..original,"rb")
        if not handle then return false end
        handle:close()
        sounds[#sounds+1]={time=sim.now,file=original}
        return true,#sounds
    end
    env.C_TTSSettings={GetSpeechRate=function() return 0 end}
    env.C_VoiceChat={
        GetTtsVoices=function() return {{voiceID=0},{voiceID=1}} end,
        SpeakText=function(voice,text,rate,volume,overlap)
            if env.issecretvalue(text) or text=="" then return end
            sounds[#sounds+1]={time=sim.now,text=text,voice=voice,volume=volume,overlap=overlap}
        end,
    }
    -- The host cannot turn an opaque client string into speech.
    local speak=env.NSAPI.TTS
    function env.NSAPI:TTS(sound,voice)
        if not env.issecretvalue(sound) then return speak(self,sound,voice) end
    end
end
