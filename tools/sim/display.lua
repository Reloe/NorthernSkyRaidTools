-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function ignore() end

return function(sim)
    local n,env=sim.nsi,sim.env
    local layout=sim.options.layout or dofile("tools/sim/layout.lua").read()
    for i,kind in ipairs({"Text","Icon","Bar","Circle"}) do
        env.NSRT.ReminderSettings[kind.."Settings"]=layout[kind]
    end
    dofile("tools/sim/audio.lua")(sim,layout)
    n.CreateUnitFrameIcon=ignore
    n.LCG={
        ButtonGlow_Start=function(f) if f.entry then f.entry.glow=sim.now end end,
        ButtonGlow_Stop=ignore,
    }
    env.Round=function(x) return math.floor(x+0.5) end
    env.C_Spell.GetSpellInfo=function(id)
        if type(id)=="number" then return {iconID=id} end
    end
    local getText=n.GetDisplayedText
    function n:GetDisplayedText(timer,info,frame,hidden)
        if env.hasanysecretvalues(info.SecretDisplayText,info.text) then return "Restricted","" end
        return getText(self,timer,info,frame,hidden)
    end

    local create=env.CreateFrame
    local base=getmetatable(n.NSRTFrame)
    local frame=setmetatable({},base)
    frame.__index=frame
    function env.CreateFrame(kind,name,parent)
        local f=setmetatable(create(),frame)
        f.kind,f.parent=kind,parent
        return f
    end
    function frame:GetObjectType() return self.kind end
    function frame:SetParent(parent) self.parent=parent end
    local function StartUpdates(f)
        local origin, step = sim.now, 1
        f.updateTimer=env.C_Timer.NewTicker(0.025,function(timer)
            step=step+1
            timer.at=origin+step/40
            f:OnUpdate(0.025)
        end)
    end
    function frame:GetScript(key) return self[key] end
    function frame:SetScript(key,fn)
        self[key]=fn
        if key=="OnUpdate" and self.entry then
            self.updateTimer:Cancel()
            if fn then StartUpdates(self) end
        end
    end
    function frame:CreateTexture() return setmetatable({kind="Texture",parent=self},frame) end
    function frame:CreateFontString() return setmetatable({kind="FontString",parent=self,shown=true},frame) end
    function frame:SetFont(font,size) self.size=size end
    function frame:GetStringHeight() return self.size end
    function frame:SetFrameLevel(level) self.level=level end
    function frame:GetFrameLevel() return self.level or 0 end
    function frame:SetSize(width,height) self.width,self.height=width,height end
    function frame:GetWidth() return self.width end
    function frame:GetHeight() return self.height end
    function frame:Pause() self.pausedAt = sim.now end
    function frame:IsPaused() return self.pausedAt ~= nil end
    function frame:Resume()
        if self.pausedAt then self.start = self.start + sim.now - self.pausedAt end
        self.pausedAt = nil
    end
    function frame:SetCooldown(start,duration)
        self.start,self.duration=start,duration
        if self.parent.entry then
            local progress=self.parent.entry.progress
            progress[#progress+1]={sim.now,start,duration}
        end
    end
    function frame:SetValue(value)
        base.SetValue(self,value)
        if not self.entry or env.issecretvalue(value) then return end
        -- Store changes to the bar's time origin instead of exporting every linear sample.
        local progress=self.entry.progress
        local origin=sim.now-value
        if #progress==0 or math.abs(progress[#progress][2]-origin)>0.00001 then
            progress[#progress+1]={sim.now,origin,self.high}
        end
    end
    for method in ("SetStatusBarTexture SetJustifyH SetReverse SetHideCountdownNumbers SetSwipeTexture"):gmatch("%S+") do
        frame[method]=ignore
    end

    function frame:SetPoint(anchor,parent,relative,x,y)
        if self.kind=="Texture" then self.x=x return end
        if not self.entry or anchor=="TOPRIGHT" then return end
        local moves=self.entry.moves
        local last=moves[#moves]
        if last and last.x==x and last.y==y and last.anchor==anchor and last.relative==relative then return end
        moves[#moves+1]={time=sim.now,anchor=anchor,relative=relative,x=x,y=y}
    end

    local function recordText(entry,f)
        local timer=f.TimerText
        local text=f.Text.text or ""
        local number=timer and timer.shown and timer.text or ""
        local red=timer and timer.color and timer.color[2]==0 or false
        local rows=entry.lines
        local last=rows[#rows]
        if last and last[2]==text and last[3]==number and last[4]==red then return end
        local index=last and last[1]==sim.now and #rows or #rows+1
        rows[index]={sim.now,text,number,red}
    end
    local function labelChanged(label)
        local f=label.parent
        if f and not f.entry then f=f.parent end
        if f and f.entry then recordText(f.entry,f) end
    end
    function frame:SetText(value)
        self.text=env.issecretvalue(value) and "Restricted" or value
        labelChanged(self)
    end
    function frame:SetTextColor(...)
        base.SetTextColor(self,...)
        labelChanged(self)
    end
    function frame:SetShown(show)
        if show then self:Show() else self:Hide() end
    end

    function frame:Show()
        self.shown=true
        local f=self.parent
        if self.kind=="FontString" then labelChanged(self) return end
        if self.kind=="Texture" and f.entry and self.rgba and not self.segment then
            self.segment={time=sim.now,x=self.x,width=self.width,height=self.height,color=self.rgba}
            local ticks=f.entry.ticks
            ticks[#ticks+1]=self.segment
        end
        if not self.info or not self.OnUpdate or not self.Text or self.entry then return end
        local info=self.info
        local text=info.text
        if env.hasanysecretvalues(info.SecretDisplayText,text) then text="Restricted" end
        local spell=info.spellID
        if env.issecretvalue(spell) then spell=nil end
        local entry={
            time=sim.now,id=info.internalID or text or spell,phase=n.Phase,kind=info.DisplayType,
            duration=math.max(0,info.expires-sim.now),sticky=info.sticky or 0,
            text=text,name=info.name,spell=spell,builtin=info.ReloeReminder,tts=not not info.TTS,
            color=self.Text.color,fill=self.fill or (self.Swipe and self.Swipe.fill),
            background=self.ring and self.ring:IsShown(),moves={},lines={},ticks={},progress={},
        }
        self.entry=entry
        sim.alerts[#sim.alerts+1]=entry
        recordText(entry,self)
        if self.Swipe then entry.progress[1]={sim.now,self.Swipe.start,self.Swipe.duration} end
        if self.value then self:SetValue(self.value) end
        -- Dispatch the addon's own throttled OnUpdate only while the reminder is visible.
        StartUpdates(self)
    end

    function frame:Hide()
        if not self.shown then return end
        self.shown=false
        if self.segment then self.segment.hide=sim.now self.segment=nil end
        if self.kind=="FontString" then labelChanged(self) return end
        if self.entry then
            self.updateTimer:Cancel()
            self.entry.hide=sim.now
            self.entry.duration=math.max(0,self.info.expires-self.entry.time)
            if self.entry.sticky==math.huge then self.entry.sticky=math.max(0,sim.now-self.info.expires) end
        end
        if self.OnHide then self:OnHide() end
        self.entry=nil
    end
end
