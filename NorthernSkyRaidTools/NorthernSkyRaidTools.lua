-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace
_G.NorthernSkyRaidTools = NSI
_G["NSAPI"] = {}
NSI.UIAddonName = "NorthernSkyRaidTools_UI"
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
        local loaded = C_AddOns.LoadAddOn(self.UIAddonName)
        self.UILoading = nil
        if not self.NSUI and self.UIBootstrap then
            self.NSUI = self.UIBootstrap.NSUI
        end
        if not loaded and not self.NSUI then
            return false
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
    if self:LoadUI() then
        action()
    elseif self.NSUI and self.NSUI.Initializing then
        self.NSUI.PendingActions = self.NSUI.PendingActions or {}
        table.insert(self.NSUI.PendingActions, action)
    else
        self:ShowUIDisabledMessage()
    end
end

function NSI:ShowUIDisabledMessage()
    if C_AddOns.GetAddOnEnableState(self.UIAddonName, UnitGUID("player")) ~= 0 then return end
    self:Print(self:Loc("|cFF00FFFFNSRT|r Northern Sky Raid Tools UI is disabled. Enable the Northern Sky Raid Tools - UI addon in the AddOns list and reload the interface."), "warn")
end

function NSI:InitLDB()
    if LDB then
        local databroker = LDB:NewDataObject("NSRT", {
            type = "launcher",
            label = "Northern Sky Raid Tools",
            icon = [[Interface\AddOns\NorthernSkyRaidTools\Media\NSLogo]],
            showInCompartment = true,
            OnClick = function(self, button)
                if button == "LeftButton" then
                    if NSI:LoadUI(true) then
                        NSI.NSUI:ToggleOptions()
                    else
                        NSI:ShowUIDisabledMessage()
                    end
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
        if not NSI:LoadUI(true) then
            NSI:ShowUIDisabledMessage()
            return
        end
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
