local _, NSI = ... -- Internal namespace
_G.NorthernSkyRaidTools = NSI
_G["NSAPI"] = {}
NSI.UIAddonName = "NorthernSkyRaidTools_UI"
NSI.KitAddonName = "NorthernSkyRaidTools_Kit"
NSI.specs = {}
NSI.LCG = LibStub("LibCustomGlow-1.0")
NSI.LGF = LibStub("LibGetFrame-1.0")
NSI.NSRTFrame = CreateFrame("Frame", nil, UIParent)
NSI.NSRTFrame:SetAllPoints(UIParent)
NSI.NSRTFrame:SetFrameStrata("BACKGROUND")

local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LibStub("LibDBIcon-1.0")
local DF = _G["DetailsFramework"]

local supportedLanguages = {
    enUS = true,
    deDE = true,
    koKR = true,
    ruRU = true,
    zhCN = true,
    zhTW = true,
}

function NSI:GetSelectedLanguage()
    local languageId = NSRT and NSRT.Settings and NSRT.Settings.Language
    if not languageId or languageId == "Auto" then
        languageId = GetLocale()
    end
    if languageId == "enGB" then
        languageId = "enUS"
    end
    if not supportedLanguages[languageId] then
        languageId = "enUS"
    end
    return languageId
end

function NSI:GetFallbackUIFontPath()
    local gameFont = GameFontNormal and select(1, GameFontNormal:GetFont())
    return gameFont or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

function NSI:ValidateFontPath(path)
    local fallback = self:GetFallbackUIFontPath()
    if not path or path == "" then return fallback end

    self.fontTestString = self.fontTestString or UIParent:CreateFontString(nil, "ARTWORK")
    local ok, success = pcall(self.fontTestString.SetFont, self.fontTestString, path, 12, "")
    self.fontTestString:Hide()
    if ok and success then return path end
    return fallback
end

function NSI:GetUIFontPath()
    local languageId = self:GetSelectedLanguage()
    local fontPath
    if languageId == "enUS" then
        fontPath = NSRT.Settings.GlobalFont
    elseif languageId and DF.Language.GetFontForLanguageID then
        fontPath = DF.Language.GetFontForLanguageID(languageId, "NorthernSkyRaidTools")
    else
        fontPath = DF:GetBestFontForLanguage()
    end

    if self.LSM then
        local lsmFont = self.LSM:Fetch("font", fontPath, true)
        if lsmFont then
            return self:ValidateFontPath(lsmFont)
        end
    end
    return self:ValidateFontPath(fontPath)
end

function NSI:GetUIFontFlags()
    return NSRT.Settings.GlobalFontFlags or ""
end

function NSI:GetSavedAccent()
    local color = NSRT and NSRT.Settings and NSRT.Settings.AccentColor
    if type(color) == "table" and tonumber(color[1]) and tonumber(color[2]) and tonumber(color[3]) then
        return color
    end
end

function NSI:GetGlobalFontPath()
    return self:GetUIFontPath()
end

function NSI:Loc(key)
    local languageId = self:GetSelectedLanguage()
    local ok, languageTable = pcall(DF.Language.GetLanguageTable, "NorthernSkyRaidTools", languageId)
    local text = ok and languageTable and languageTable[key]
    if text == true then return key end
    if text then return text end
    return DF.Language.GetText("NorthernSkyRaidTools", key, true) or key
end

-- The one way to print a system message to chat. level: "info" (default, cyan), "warn" (yellow), "error" (red), "debug" (grey, developer output).
-- The "NSRT:" prefix takes the level's colour. A prefix already on the message (older localised strings carry
-- one) is stripped so it never shows twice.
local PRINT_LEVEL_COLORS = { info = "|cFF00FFFF", warn = "|cFFFFFF00", error = "|cFFFF0000", debug = "|cFF9D9D9D" }
function NSI:Print(msg, level)
    msg = tostring(msg)
    msg = msg:gsub("^|c%x%x%x%x%x%x%x%x[Nn][Ss][Rr][Tt][^|]*|r%s*", "")
    print((PRINT_LEVEL_COLORS[level] or PRINT_LEVEL_COLORS.info) .. "NSRT:|r " .. msg)
end

function NSI:LoadUI(showOptions, pendingTabName)
    if self.UILoading then
        return false
    end

    if not self.NSUI then
        self.UILoading = true
        local loaded, reason = C_AddOns.LoadAddOn(self.UIAddonName)
        self.UILoading = nil
        if not self.NSUI and self.UIBootstrap then
            self.NSUI = self.UIBootstrap.NSUI
        end
        if not loaded and not self.NSUI then
            if showOptions then self:ShowUIDisabledMessage(reason) end
            return false, reason
        end
    end

    if self.NSUI and self.NSUI.Initializing then
        if showOptions then
            self.NSUI.PendingShow = true
            self.NSUI.PendingTabName = pendingTabName or self.NSUI.PendingTabName
        end
        return false
    end

    if self.NSUI and not self.NSUI.Initialized then
        self.NSUI:Init()
        if showOptions and self.NSUI.Initializing then
            self.NSUI.PendingShow = true
            self.NSUI.PendingTabName = pendingTabName
        end
    end
    return self.NSUI and self.NSUI.Initialized == true
end

function NSI:RunWhenUIReady(action)
    local ready, reason = self:LoadUI()
    if ready then
        action()
    elseif self.NSUI and self.NSUI.Initializing then
        self.NSUI.PendingActions = self.NSUI.PendingActions or {}
        table.insert(self.NSUI.PendingActions, action)
    elseif not self.UILoading and not self.NSUI then
        self:ShowUIDisabledMessage(reason)
    end
end

local addonPrompts = {}

local function CreateRecoveryDialog(name, confirm, withCancel)
    local frameName = "NSRTDialog_" .. name
    local f = CreateFrame("Frame", frameName, UIParent, "BackdropTemplate")
    f:Hide()
    f:SetSize(380, 190)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    f:SetScript("OnShow", function(self)
        local height = select(2, GetPhysicalScreenSize())
        local scale = NSRT.NSUI and tonumber(NSRT.NSUI.scale) or 1
        if height > 0 then self:SetScale(768 / height / UIParent:GetEffectiveScale() * scale) end
    end)
    local accent = NSI:GetSavedAccent() or {0, 1, 1}
    local r, g, b = unpack(accent)
    local solid = [[Interface\Buttons\WHITE8x8]]
    f:SetBackdrop({bgFile=solid, edgeFile=solid, edgeSize=1})
    f:SetBackdropColor(0.05, 0.05, 0.08, 0.97)
    f:SetBackdropBorderColor(r, g, b, 0.7)
    local separator = f:CreateTexture(nil, "ARTWORK")
    separator:SetColorTexture(r, g, b, 0.2)
    separator:SetHeight(1)
    separator:SetPoint("TOPLEFT", 1, -31)
    separator:SetPoint("TOPRIGHT", -1, -31)

    local font = NSI:GetUIFontPath()
    f.titleFS = f:CreateFontString(nil, "OVERLAY")
    f.titleFS:SetFont(font, 14, "")
    f.titleFS:SetPoint("TOPLEFT", 12, -9)
    f.bodyFS = f:CreateFontString(nil, "OVERLAY")
    f.bodyFS:SetFont(font, 13, "")
    f.bodyFS:SetJustifyH("LEFT")
    f.bodyFS:SetJustifyV("TOP")
    f.bodyFS:SetWordWrap(true)
    f.bodyFS:SetPoint("TOPLEFT", 12, -42)
    f.bodyFS:SetPoint("BOTTOMRIGHT", -12, 50)

    local close = CreateFrame("Button", nil, f)
    close:SetSize(14, 14)
    close:SetPoint("TOPRIGHT", -8, -8)
    close:SetNormalTexture([[Interface\AddOns\NorthernSkyRaidTools\Media\Icons\x.png]])
    close:GetNormalTexture():SetVertexColor(0.6, 0.6, 0.6)
    close:SetScript("OnEnter", function() close:GetNormalTexture():SetVertexColor(r, g, b) end)
    close:SetScript("OnLeave", function() close:GetNormalTexture():SetVertexColor(0.6, 0.6, 0.6) end)
    close:SetScript("OnClick", function() f:Hide() end)

    local function Button(callback)
        local button = CreateFrame("Button", nil, f, "BackdropTemplate")
        button:SetBackdrop({bgFile=solid})
        button:SetBackdropColor(0.3, 0.3, 0.3, 0.8)
        local label = button:CreateFontString(nil, "OVERLAY")
        label:SetFont(font, 14, "")
        label:SetPoint("CENTER")
        button:SetFontString(label)
        button:SetHighlightTexture(solid)
        button:GetHighlightTexture():SetColorTexture(r, g, b, 0.13)
        button:SetScript("OnClick", function()
            if callback then callback() end
            f:Hide()
        end)
        return button
    end
    f.button1 = Button(confirm)
    if withCancel then
        f.button1:SetPoint("BOTTOMRIGHT", f, "BOTTOM", -6, 12)
        f.button2 = Button()
        f.button2:SetPoint("BOTTOMLEFT", f, "BOTTOM", 6, 12)
    else
        f.button1:SetPoint("BOTTOM", 0, 12)
    end
    tinsert(UISpecialFrames, frameName)
    return f
end

function NSI:ShowAddonPrompt(name, title, message, action, accept)
    local dialog = addonPrompts[name]
    if dialog and dialog:IsShown() then return end
    title = "NSRT - " .. self:Loc(title)
    local primary = self:Loc(action or "OK")
    local cancel = accept and self:Loc("Cancel")
    if not dialog then
        -- Kit caches the original click handler, but each offer belongs to the current leader.
        local function Confirm()
            if dialog.onAccept then dialog.onAccept() end
        end
        local kit = self.KitAddonName
        if C_AddOns.DoesAddOnExist(kit) and C_AddOns.GetAddOnEnableState(kit, UnitGUID("player")) ~= 0 and self:LoadKit() then
            dialog = self.UI.Components.CreateDialog(name, title, message, primary, Confirm, cancel)
        else
            -- Kit itself may be the addon the player needs to enable.
            dialog = CreateRecoveryDialog(name, Confirm, cancel)
        end
        dialog:SetFrameStrata("FULLSCREEN_DIALOG")
        dialog:SetToplevel(true)
        dialog.button1:SetSize(cancel and 166 or 110, 26)
        if cancel then dialog.button2:SetSize(166, 26) end
        dialog:HookScript("OnHide", function(self)
            -- Alt+Z hides UIParent without dismissing this dialog.
            if not self:IsShown() then self.onAccept = nil end
        end)
        addonPrompts[name] = dialog
    end

    dialog.onAccept = accept
    dialog.titleFS:SetText(title)
    dialog.bodyFS:SetText(message)
    dialog.button1:SetText(primary)
    if cancel then dialog.button2:SetText(cancel) end
    local offset = 0
    for _, other in pairs(addonPrompts) do
        if other ~= dialog and other:IsShown() then
            other:ClearAllPoints()
            other:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
            offset = -100
        end
    end
    dialog:ClearAllPoints()
    dialog:SetPoint("CENTER", UIParent, "CENTER", 0, offset)
    dialog:Show()
    dialog:Raise()
    return dialog
end

function NSI:CheckAddOnsInstalled(addons)
    for _, name in ipairs(addons) do
        if not C_AddOns.DoesAddOnExist(name) then
            self:Print(format(self:Loc("%s is missing. Reinstall Northern Sky Raid Tools to restore it."), name), "warn")
            return false
        end
    end
    return true
end

function NSI:EnableAddOnsForCharacter(addons, failedAddon)
    if not self:CheckAddOnsInstalled(addons) then return false end
    local guid = UnitGUID("player")
    for _, name in ipairs(addons) do
        if name == failedAddon or C_AddOns.GetAddOnEnableState(name, guid) == 0 then
            C_AddOns.EnableAddOn(name, guid)
        end
    end
    C_AddOns.SaveAddOns()
    return true
end

function NSI:ShowUIDisabledMessage(reason)
    local disabled, missing = addonPrompts.NSRT_UI_DISABLED, addonPrompts.NSRT_UI_MISSING
    if (disabled and disabled:IsShown()) or (missing and missing:IsShown()) then return end
    local message
    if reason == "MISSING" or reason == "DEP_MISSING" or not C_AddOns.DoesAddOnExist(self.UIAddonName) or not C_AddOns.DoesAddOnExist(self.KitAddonName) then
        message = self:Loc("NSRT options could not load. Check that Northern Sky Raid Tools - UI and Northern Sky Raid Tools - Kit are installed and enabled, then reload the interface.")
        self:Print(message, "warn")
        self:ShowAddonPrompt("NSRT_UI_MISSING", "Options", message)
        return
    end
    local guid = UnitGUID("player")
    local uiDisabled = reason == "DISABLED" or C_AddOns.GetAddOnEnableState(self.UIAddonName, guid) == 0
    local kitDisabled = reason == "DEP_DISABLED" or C_AddOns.GetAddOnEnableState(self.KitAddonName, guid) == 0
    if uiDisabled and kitDisabled then
        message = self:Loc("Northern Sky Raid Tools - UI and Northern Sky Raid Tools - Kit are disabled. Enable both for this character and reload the interface now?")
    elseif uiDisabled then
        message = self:Loc("|cFF00FFFFNSRT|r Northern Sky Raid Tools UI is disabled. Enable the Northern Sky Raid Tools - UI addon in the AddOns list and reload the interface.")
    elseif kitDisabled then
        message = self:Loc("Northern Sky Raid Tools - Kit is disabled. Enable it for this character and reload the interface now?")
    else
        return
    end
    self:Print(message, "warn")
    self:ShowAddonPrompt("NSRT_UI_DISABLED", "Options", message, "Enable and Reload", function()
        local failed = reason == "DISABLED" and self.UIAddonName or reason == "DEP_DISABLED" and self.KitAddonName
        if self:EnableAddOnsForCharacter({self.UIAddonName, self.KitAddonName}, failed) then ReloadUI() end
    end)
end

function NSI:InitLDB()
    if LDB then
        local databroker = LDB:NewDataObject("NSRT", {
            type = "launcher",
            label = "Northern Sky Raid Tools",
            icon = [[Interface\AddOns\NorthernSkyRaidTools\Media\NSLogo]],
            showInCompartment = true,
            OnClick = function(self, button)
                if button == "LeftButton" and NSI:LoadUI(true) then
                    NSI.NSUI:ToggleOptions()
                end
            end,
            OnTooltipShow = function(tooltip)
                tooltip:AddLine("Northern Sky Raid Tools", 0, 1, 1)
                tooltip:AddLine(NSI:Loc("|cFFCFCFCFLeft click|r: Show/Hide Options Window"))
            end
        })

        if (databroker and not LDBIcon:IsRegistered("NSRT")) then
            LDBIcon:Register("NSRT", databroker, NSRT.Settings["Minimap"])
            LDBIcon:AddButtonToCompartment("NSRT")
        end

        self.databroker = databroker
    end
    self:RegisterSettingsStub()
end

-- Esc > Options > AddOns entry: a small page with a button that opens our own window.
-- (The real settings are far too large for a canvas panel; this only makes the addon
-- findable where players look for addon options.)
function NSI:RegisterSettingsStub()
    if self.SettingsStubRegistered then return end
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    self.SettingsStubRegistered = true

    local panel = CreateFrame("Frame")
    panel.name = "Northern Sky Raid Tools"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Northern Sky Raid Tools")

    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
    desc:SetJustifyH("LEFT")
    desc:SetText(self:Loc("The settings have their own window."))

    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetSize(200, 26)
    button:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
    button:SetText(self:Loc("Open Options"))
    button:SetScript("OnClick", function()
        if not NSI:LoadUI(true) then return end
        if SettingsPanel and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
        if not NSI.NSUI:IsShown() then NSI.NSUI:ToggleOptions() end
    end)

    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
end


NSI.EncounterAlertStart = {}
NSI.EncounterAlertStop = {}
NSI.EncounterAlertSpecialDisplay = {}
NSI.ShowWarningAlert = {}
NSI.ShowBossWhisperAlert = {}
NSI.AddAssignments = {}
NSI.DetectPhaseChange = {}
NSI.InitializeAlerts = {}
