-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

local DEFAULT_FONT_PATH = [[Interface\Addons\NorthernSkyRaidTools\Media\Fonts\Expressway.TTF]]

-- Order also drives the checkbox list in the Aura Tracking options panel
-- (Display > Player Stats > Stats to Display).
local STAT_DEFS = {
    { key = "Crit",      abbrev = "C", label = "Critical Strike", rating = CR_CRIT_MELEE,             sample = 1234 },
    { key = "Haste",     abbrev = "H", label = "Haste",           rating = CR_HASTE_MELEE,             sample = 987 },
    { key = "Mastery",   abbrev = "M", label = "Mastery",         rating = CR_MASTERY,                 sample = 2500 },
    { key = "Vers",      abbrev = "V", label = "Versatility",     rating = CR_VERSATILITY_DAMAGE_DONE, sample = 800 },
    { key = "Avoidance", abbrev = "A", label = "Avoidance",       rating = CR_AVOIDANCE,                sample = 450 },
    { key = "Leech",     abbrev = "L", label = "Leech",           rating = CR_LIFESTEAL,                sample = 300 },
    { key = "Speed",     abbrev = "S", label = "Speed",           rating = CR_SPEED,                    sample = 650 },
}
NSI.PlayerStatsDisplayStatDefs = STAT_DEFS

local DEFAULT_ENABLED_STATS = { Crit = true, Haste = true, Mastery = true }

-- Old saved variables (and the profile default) may predate the Stats/
-- TextColor fields, so fill them in on first access rather than requiring a
-- profile reset.
function NSI:EnsurePlayerStatsDisplaySettings()
    local settings = NSRT and NSRT.PlayerStatsDisplay
    if not settings then return nil end
    settings.Stats = settings.Stats or {}
    for _, def in ipairs(STAT_DEFS) do
        if settings.Stats[def.key] == nil then
            settings.Stats[def.key] = DEFAULT_ENABLED_STATS[def.key] or false
        end
    end
    settings.TextColor = settings.TextColor or { 1, 1, 1, 1 }
    return settings
end

local function ResolvePlayerStatsAnchorFrame(self, settings)
    local frameName = settings and settings.CustomAnchorFrame
    local frame = frameName and frameName ~= "" and _G[frameName]
    if type(frame) == "table" and frame.GetCenter and frame.IsShown then
        return frame
    end
    return self.NSRTFrame
end

function NSI:CreatePlayerStatsDisplay()
    if self.NSRTFrame.PlayerStatsDisplay then return self.NSRTFrame.PlayerStatsDisplay end
    local F = CreateFrame("Frame", "NSRTPlayerStatsDisplay", self.NSRTFrame)
    F.text = F:CreateFontString(nil, "OVERLAY")
    F.text:SetPoint("CENTER")
    F.text:SetJustifyH("CENTER")
    F:SetScript("OnDragStart", function(f) f:StartMoving() end)
    F:SetScript("OnDragStop", function(f) self:StopFrameMove(f, NSRT.PlayerStatsDisplay) end)
    self.NSRTFrame.PlayerStatsDisplay = F
    return F
end

local ratingValues = {}

local function UpdateRatings(frame, preview)
    for index, stat in ipairs(frame.stats) do
        local value = preview and stat.sample or GetCombatRating(stat.rating)
        if not issecretvalue(value) and value == nil then value = 0 end
        ratingValues[index] = value
    end
    frame.text:SetFormattedText(frame.ratingFormat, unpack(ratingValues))
    wipe(ratingValues)
end

function NSI:RefreshPlayerStatsDisplayLive()
    local settings = self:EnsurePlayerStatsDisplaySettings()
    local preview = self.IsPlayerStatsPreview
    if not settings or not (settings.enabled or preview) then
        local frame = self.NSRTFrame.PlayerStatsDisplay
        if frame then frame:Hide() end
        return
    end

    local frame = self:CreatePlayerStatsDisplay()
    local stats, formats = {}, {}
    for _, stat in ipairs(STAT_DEFS) do
        if settings.Stats[stat.key] then
            stats[#stats+1] = stat
            formats[#formats+1] = stat.abbrev..": %d"
        end
    end
    frame.stats = stats
    frame.ratingFormat = table.concat(formats, "\n")
    frame.statSettings = settings
    frame.statAnchor = ResolvePlayerStatsAnchorFrame(self, settings)

    frame:ClearAllPoints()
    frame:SetPoint(settings.Anchor or "CENTER", frame.statAnchor, settings.relativeTo or "CENTER", settings.xOffset or 0, settings.yOffset or 0)
    frame:SetFrameStrata(settings.FrameStrata or "MEDIUM")
    local fontSize = settings.FontSize or 14
    -- Text dimensions can be secret in combat. Size the frame from the selected rows.
    frame:SetSize(50, fontSize * math.max(#stats, 1))
    local fontPath = self.LSM:Fetch("font", settings.TextFont, true) or DEFAULT_FONT_PATH
    frame.text:SetFont(fontPath, fontSize, settings.TextFontFlags or "OUTLINE")
    frame.text:SetJustifyH(settings.TextAlign or "CENTER")
    frame.text:SetTextColor(unpack(settings.TextColor))
    UpdateRatings(frame, preview)
    if not preview then frame:Show() end
end

local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function()
    if NSI.IsPlayerStatsPreview then return end
    local frame = NSI.NSRTFrame.PlayerStatsDisplay
    local settings = NSRT.PlayerStatsDisplay
    if not frame or not settings or not settings.enabled or frame.statSettings ~= settings
        or frame.statAnchor ~= ResolvePlayerStatsAnchorFrame(NSI, settings) then
        NSI:RefreshPlayerStatsDisplayLive()
        return
    end
    if #frame.stats > 0 then UpdateRatings(frame) end
end)

function NSI:InitPlayerStatsDisplay()
    self.PlayerStatsDisplayInitialized = true
    if NSRT.PlayerStatsDisplay and NSRT.PlayerStatsDisplay.enabled then
        eventFrame:RegisterEvent("COMBAT_RATING_UPDATE")
    else
        eventFrame:UnregisterAllEvents()
    end
    self:RefreshPlayerStatsDisplayLive()
end

function NSI:SetPlayerStatsPreview(active)
    active = not not active
    if self.IsPlayerStatsPreview == active then return end
    self.IsPlayerStatsPreview = active
    local frame = self:CreatePlayerStatsDisplay()
    if not active then self:MakeDraggable(frame, NSRT.PlayerStatsDisplay, false) end
    self:RefreshPlayerStatsDisplayLive()
    if active then self:MakeDraggable(frame, NSRT.PlayerStatsDisplay, true) end
end

function NSI:TogglePlayerStatsPreview()
    self:SetPlayerStatsPreview(not self.IsPlayerStatsPreview)
end

function NSI:ResetPlayerStatsDisplayPosition()
    local settings = NSRT.PlayerStatsDisplay
    settings.Anchor = "CENTER"
    settings.relativeTo = "CENTER"
    settings.CustomAnchorFrame = "UIParent"
    settings.xOffset = 0
    settings.yOffset = 250
    settings.FrameStrata = "MEDIUM"
    self:RefreshPlayerStatsDisplayLive()
end
