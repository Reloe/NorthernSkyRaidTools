-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

function NSI:CreateInterruptAssignmentDisplay(parent, name)
    local display = CreateFrame("Frame", name, parent)
    display.Box = display:CreateTexture(nil, "ARTWORK")
    display.Box:SetColorTexture(0, 0, 0, 1)
    display.Box:SetAllPoints()
    display.Background = display.Box
    display.Border = display:CreateTexture(nil, "BACKGROUND")
    display.Border:SetColorTexture(0, 0, 0, 1)
    display.Border:SetPoint("TOPLEFT", display, "TOPLEFT", -1, 1)
    display.Border:SetPoint("BOTTOMRIGHT", display, "BOTTOMRIGHT", 1, -1)
    display.Number = display:CreateFontString(nil, "OVERLAY")
    display.Number:SetTextColor(1, 0, 0, 1)
    display.Name = display:CreateFontString(nil, "OVERLAY")
    display.Name:SetTextColor(1, 1, 1, 1)
    return display
end

function NSI:CreateInterruptDisplay()
    if not self.InterruptDisplay then
        self.InterruptDisplay = self:CreateInterruptAssignmentDisplay(NSI.NSRTFrame, "NSIInterruptDisplay")
    end
    self.InterruptDisplay:ClearAllPoints()
    self.InterruptDisplay:SetSize(NSRT.InterruptSettings.Width, NSRT.InterruptSettings.Height)
    self.InterruptDisplay:SetPoint(NSRT.InterruptSettings.Anchor, NSI.NSRTFrame, NSRT.InterruptSettings.relativeTo, NSRT.InterruptSettings.xOffset, NSRT.InterruptSettings.yOffset)
    self.InterruptDisplay.Number:ClearAllPoints()
    self.InterruptDisplay.Number:SetPoint(NSRT.InterruptSettings.NumberAnchor, self.InterruptDisplay, NSRT.InterruptSettings.NumberRelativeTo, NSRT.InterruptSettings.NumberxOffset, NSRT.InterruptSettings.NumberyOffset)
    self.InterruptDisplay.Number:SetFont(self.LSM:Fetch("font", NSRT.InterruptSettings.NumberFont), NSRT.InterruptSettings.NumberFontSize, NSRT.InterruptSettings.NumberFontFlags)
    self.InterruptDisplay.Name:ClearAllPoints()
    self.InterruptDisplay.Name:SetPoint(NSRT.InterruptSettings.NameAnchor, self.InterruptDisplay, NSRT.InterruptSettings.NameRelativeTo, NSRT.InterruptSettings.NamexOffset, NSRT.InterruptSettings.NameyOffset)
    self.InterruptDisplay.Name:SetFont(self.LSM:Fetch("font", NSRT.InterruptSettings.NameFont), NSRT.InterruptSettings.NameFontSize, NSRT.InterruptSettings.NameFontFlags)
end

function NSI:DisplayInterruptAssignment(castCount, name, boxColor, textColor)
    self:CreateInterruptDisplay()
    self.InterruptDisplay.Background:SetColorTexture(unpack(boxColor))
    self.InterruptDisplay.Number:SetTextColor(unpack(textColor))
    self.InterruptDisplay.Number:SetText(castCount or "")
    self.InterruptDisplay.Name:SetText(name or "")
    self.InterruptDisplay:Show()
end

function NSI:PreviewInterruptDisplay(castCount, name, boxColor, textColor)
    if self.InterruptDisplay and self.InterruptDisplay:IsShown() then
        self:MakeDraggable(self.InterruptDisplay, NSRT.InterruptSettings, false)
        self:HideInterrupt()
        return false
    end

    self:DisplayInterruptAssignment(castCount or 3, name or NSAPI:Shorten("player", 12, false, "GlobalNickNames", false, false), boxColor or NSRT.InterruptSettings.InterruptNowColor, textColor or NSRT.InterruptSettings.InterruptNowTextColor)
    self:MakeDraggable(self.InterruptDisplay, NSRT.InterruptSettings, true)
    return true
end

function NSI:GetInterruptNameplateScale(plate)
    return plate and plate:GetEffectiveScale() / UIParent:GetEffectiveScale() or 1
end

function NSI:IsMyInterrupt(castCount)
    local myKicks = self.Interrupts.myKicks
    return (myKicks and myKicks[castCount]) or castCount == self.Interrupts.myKick
end

function NSI:DisplayInterrupt(isCastStart)
    local s = NSRT.InterruptSettings
    local castCount = self.Interrupts.castCount
    local unit = self.Interrupts.myTable[castCount]
    local name = unit and UnitExists(unit) and NSAPI:Shorten(unit, 12, false, "GlobalNickNames", false, false) or ""
    local boxColor = s.InterruptDefaultColor
    local textColor = s.InterruptDefaultTextColor
    if self:IsMyInterrupt(castCount) then
        if isCastStart then -- player interrupts now
            boxColor = s.InterruptNowColor
            textColor = s.InterruptNowTextColor
        else -- player interrupts next
            boxColor = s.InterruptNextColor
            textColor = s.InterruptNextTextColor
        end
    elseif self:IsMyInterrupt(castCount == self.Interrupts.max and 1 or castCount + 1) then
        boxColor = s.InterruptNextColor
        textColor = s.InterruptNextTextColor
    end
    self:DisplayInterruptAssignment(castCount, name, boxColor, textColor)
end

function NSI:PlayInterruptSound()
    local sound = NSRT.InterruptSettings.InterruptSound
    if sound then
        PlaySoundFile(NSI.LSM:Fetch("sound", sound), "Master")
    end
end

function NSI:HideInterrupt()
    if self.InterruptDisplay then
        self.InterruptDisplay:Hide()
    end
end

function NSI:ResetInterrupts()
    self.Interrupts.castCount = 1
    self.Interrupts.myTrackedID = self.Interrupts.myID
    self:HideInterrupt()
    self:HideInterruptBar()
end

function NSI:InterruptOnCastStart(info, unit)
    if not self.Interrupts or self.Interrupts.disabled then return end
    if self.Interrupts.myTrackedID == 0 then return end
    if not UnitCastingInfo(unit) then return end
    self:DisplayInterrupt(true)
    if self:IsMyInterrupt(self.Interrupts.castCount) then
        self:PlayInterruptSound()
        if NSRT.InterruptSettings.ShowBar and info then
            self:ShowInterruptBar(info)
        end
    end
end

function NSI:ShowInterruptBar(info)
    info.DisplayType = "Bar"
    info.TTS = false
    info.text = "Interrupt"
    local alert = self:CreateReminder(info)
    self.InterruptBar = self:DisplayReminder(alert)
end

function NSI:HideInterruptBar()
    if self.InterruptBar then
        self.InterruptBar:Hide()
        self.InterruptBar = nil
        self:ArrangeStates("Bars")
    end
end

function NSI:OnInterrupt(shouldCount)
    if not self.Interrupts or self.Interrupts.disabled then return end
    if self.Interrupts.myTrackedID == 0 then return end
    if shouldCount then
        self.Interrupts.castCount = self.Interrupts.castCount + 1
        if self.Interrupts.castCount > self.Interrupts.max then
            self.Interrupts.castCount = 1
        end
    end
    self:DisplayInterrupt()
    self:HideInterruptBar()
end

function NSI:OnCastStop(shouldCount)
    if not self.Interrupts or self.Interrupts.disabled then return end
    if self.Interrupts.myTrackedID == 0 then return end
    if shouldCount then
        self.Interrupts.castCount = self.Interrupts.castCount + 1
        if self.Interrupts.castCount > self.Interrupts.max then
            self.Interrupts.castCount = 1
        end
    end
    self:DisplayInterrupt()
end

function NSI:ReadInterruptNote(StartNumber)
    local pers, shared = NSAPI:GetReminderString()
    if not pers then pers = "" end
    if not shared then shared = "" end
    local MRT = C_AddOns.IsAddOnLoaded("MRT") and _G.VMRT.Note.Text1 or ""
    local str = shared.."\n"..pers.."\n"..MRT
    local count = StartNumber or 0
    self.Interrupts = self.Interrupts or {}
    self.Interrupts.assignTable = {}
    self.Interrupts.myID = 0
    self.Interrupts.myKick = 0
    self.Interrupts.myKicks = {}
    self.Interrupts.myTrackedID = 0
    self.Interrupts.castCount = 1
    self.Interrupts.disabled = false
    self.Interrupts.max = 0
    self.Interrupts.myTable = {}
    self.Interrupts.disabled = true
    local assign = false
    str = str:gsub("||r", "")
    str = str:gsub("||c%x%x%x%x%x%x%x%x", "")
    str = strtrim(str)
    for rawLine in string.gmatch(str,'[^\r\n]+') do
        local line = strtrim(rawLine)
        if strlower(line) == "intend" then
            assign = false
            self.Interrupts.myTrackedID = self.Interrupts.myID
            self.Interrupts.myTable = self.Interrupts.assignTable[self.Interrupts.myID] or {}
            break
        elseif strlower(line) == "intstart" then
            assign = true
        elseif assign then
            local num = 0
            count = count+1
            self.Interrupts.assignTable[count] = self.Interrupts.assignTable[count] or {}
            for rawName in line:gmatch("%S+") do
                local name = NSAPI:GetChar(rawName, true, "GlobalNickNames")
                if UnitInRaid(name) then
                    num = num+1
                    table.insert(self.Interrupts.assignTable[count], name)
                    if UnitIsUnit(name, "player") then
                        self.Interrupts.disabled = false
                        if self.Interrupts.myID ~= count then
                            self.Interrupts.myKicks = {}
                        end
                        self.Interrupts.myID = count
                        self.Interrupts.myKick = num
                        self.Interrupts.myKicks[num] = true
                    end
                    if count == self.Interrupts.myID then
                        self.Interrupts.max = #self.Interrupts.assignTable[count]
                    end
                end
            end
        end
    end
end
