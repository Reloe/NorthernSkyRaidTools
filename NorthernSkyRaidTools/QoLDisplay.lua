-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

function NSI:UpdateQoLTextDisplay()
    if self.IsBuilding then
        self.PendingQoLTextUpdate = true
        return
    end
    if self.IsQoLTextPreview then
        self:ToggleQoLTextPreview()
        return
    end
    local text = ""
    for _, v in pairs(self.QoLTextDisplays) do
        if NSRT.QoL[v.SettingsName] then
            text = text..v.text.."\n"
        end
    end
    if text == "" then
        local frame = self.NSRTFrame.QoLText
        if frame then frame:Hide() end
        return
    end
    self:CreateQoLTextDisplay()
    local F = self.NSRTFrame.QoLText
    local settings = NSRT.QoL.TextDisplay
    F:ClearAllPoints()
    F:SetPoint(settings.Anchor, self.NSRTFrame, settings.relativeTo, settings.xOffset, settings.yOffset)
    F.text:SetFont(self:GetGlobalFontPath(), settings.FontSize, settings.FontFlags)
    F.text:SetText(text)
    F:Show()
    F:SetSize(F.text:GetStringWidth(), F.text:GetStringHeight())
end

function NSI:CreateQoLTextDisplay()
    if self.NSRTFrame.QoLText then return end
    self.NSRTFrame.QoLText = CreateFrame("Frame", nil, self.NSRTFrame, "BackdropTemplate")
    self.NSRTFrame.QoLText.text = self.NSRTFrame.QoLText:CreateFontString(nil, "OVERLAY")
    local F = self.NSRTFrame.QoLText
    F:SetPoint(NSRT.QoL.TextDisplay.Anchor, self.NSRTFrame, NSRT.QoL.TextDisplay.relativeTo, NSRT.QoL.TextDisplay.xOffset, NSRT.QoL.TextDisplay.yOffset)
    F:SetFrameStrata("DIALOG")
    F.text:SetFont(self:GetGlobalFontPath(), NSRT.QoL.TextDisplay.FontSize, NSRT.QoL.TextDisplay.FontFlags)
    F.text:SetPoint("TOP", F, "TOP", 0, 0)
    F.text:SetTextColor(1, 1, 1, 1)
    F.Border = CreateFrame("Frame", nil, F, "BackdropTemplate")
    F.Border:SetPoint("TOPLEFT", F, "TOPLEFT", -6, 6)
    F.Border:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", 6, -6)
    F.Border:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            tileSize = 0,
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 2,
        })
    F.Border:SetBackdropBorderColor(1, 1, 1, 1)
    F.Border:SetBackdropColor(0, 0, 0, 0)
    F.Border:Hide()
    F.Border:SetFrameStrata("DIALOG")
    F:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    F:SetScript("OnDragStop", function(Frame)
        self:StopFrameMove(Frame, NSRT.QoL.TextDisplay)
    end)
end

function NSI:ToggleQoLTextPreview()
    if self.IsQoLTextPreview then
        self:CreateQoLTextDisplay()
        local lines = {self:Loc("This is a preview of the QoL Text Display.")}
        for _, key in ipairs({"Gateway", "ResetBoss", "LootBoss"}) do
            local display = self.QoLStaticDisplays[key]
            if NSRT.QoL[display.SettingsName] then lines[#lines+1] = display.text end
        end
        lines[#lines+1] = self:Loc("All enabled Text Displays will show here.")
        local text = table.concat(lines, "\n").."\n"
        local F = self.NSRTFrame.QoLText
        F.text:SetText(text)
        F.text:SetFont(self:GetGlobalFontPath(), NSRT.QoL.TextDisplay.FontSize, NSRT.QoL.TextDisplay.FontFlags)
        F:SetSize(F.text:GetStringWidth(), F.text:GetStringHeight())
        F:Show()
        self:MakeDraggable(F, NSRT.QoL.TextDisplay, true)
    else
        self:MakeDraggable(self.NSRTFrame.QoLText, NSRT.QoL.TextDisplay, false)
        self:UpdateQoLTextDisplay()
    end
end
