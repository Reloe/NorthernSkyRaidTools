-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function ignore() end
local layout={}
local settingNames={TextSettings="Text",BarSettings="Bar",IconSettings="Icon",CircleSettings="Circle"}

function layout.read(path)
    local env={NSAPI={},pairs=pairs,type=type}
    local profile={}
    assert(loadfile("NorthernSkyRaidTools/Profiles.lua","t",env))("NorthernSkyRaidTools",profile)
    profile.GetDefaultAuraTrackingSettings,profile.RunProfileMigrations=ignore,ignore
    profile.ApplyDefaultPaceComparisonData,profile.UpdateGameSoundMute=ignore,ignore
    profile:AddMissingDefaults()
    local styles={Settings={},ReminderSettings={}}
    for key in ("TTS TTSVolume TTSVoice TTSOverlap"):gmatch("%S+") do
        styles.Settings[key]=env.NSRT.Settings[key]
    end
    for key in ("TTSOverSoundfile SpellTTS TextTTS SpellTTSTimer TextTTSTimer SpellCountdown TextCountdown"):gmatch("%S+") do
        styles.ReminderSettings[key]=env.NSRT.ReminderSettings[key]
    end
    for key,kind in pairs(settingNames) do styles[kind]=env.NSRT.ReminderSettings[key] end
    if not path then return styles end

    -- Read only active display and audio settings. Profile copies can have different anchors.
    local depth,style,section,color,channel=0
    for line in io.lines(path) do
        line=line:match("^%s*(.-)%s*$")
        if depth==0 then
            if line:match("^NSRT%s*=%s*{$") then depth=1 end
            if line:match("^NSRTTimelineData%s*=") then break end
        elseif line:match("{$") then
            local key=line:match('^%["(%w+)"%]')
            if depth==1 then
                section=key
                if key=="ReminderSettings" then styles.saved=true end
            elseif section=="ReminderSettings" and depth==2 then style=styles[settingNames[key]]
            elseif style and depth==3 and type(style[key])=="table" then color,channel=style[key],1 end
            depth=depth+1
        elseif line:match("^},?$") then
            depth=depth-1
            if depth==3 then color=nil end
            if depth==2 then style=nil end
            if depth==1 and section=="Settings" then styles.audioSaved=true end
            if depth==1 and styles.audioSaved and styles.saved then break end
            if depth==0 then break end
        elseif depth==2 and (section=="Settings" or section=="ReminderSettings") then
            local key,value=line:match('^%["(%w+)"%]%s*=%s*(.-),$')
            local options=styles[section]
            if type(options[key])=="boolean" then options[key]=value=="true"
            elseif type(options[key])=="number" then options[key]=tonumber(value) or options[key] end
        elseif color and depth==4 then
            local value=tonumber(line:match("^([%d%.]+),"))
            if value and channel<=4 then
                color[channel]=value
                channel=channel+1
            end
        elseif style and depth==3 then
            local key,value=line:match('^%["(%w+)"%]%s*=%s*(.-),$')
            local kind=type(style[key])
            if kind=="number" then style[key]=tonumber(value) or style[key]
            elseif kind=="string" then
                local text=value:match('^"(.*)"$')
                if text then style[key]=text:gsub('\\"','"'):gsub("\\\\","\\") end
            elseif kind=="boolean" or key=="CenterAligned" or key=="RightAlignedText" then
                style[key]=value=="true"
            end
        end
    end
    return styles
end

return layout
