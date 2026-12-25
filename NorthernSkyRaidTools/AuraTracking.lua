-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...
local HasHideOnPartyFramesFilter = not NSI:IsForever()
local AuraTrackingFilters = {
    "HARMFUL",
}

local AuraTrackingExcludedSpellIDs = {
    [57723] = true, -- Exhaustion
    [390435] = true, -- Exhaustion
    [57724] = true, -- Sated
    [71041] = true, -- Dungeon Deserter
    [206151] = true, -- Challenger's Burden
    [264689] = true, -- Fatigued
    [80354] = true, -- Time Warp
    [95809] = true, -- Insanity
    [160455] = true, -- Fatigued
}
NSI.AuraTrackingExcludedSpellIDs = AuraTrackingExcludedSpellIDs
NSI.AuraTrackingFilterDefinitions = {
    { key = "Helpful", value = "HELPFUL" },
    { key = "Harmful", value = "HARMFUL" },
    { key = "Player", value = "PLAYER" },
    { key = "Raid", value = "RAID" },
    { key = "Cancelable", value = "CANCELABLE" },
    { key = "IncludeNameplateOnly", value = "INCLUDE_NAME_PLATE_ONLY" },
    { key = "Maw", value = "MAW" },
    { key = "ExternalDefensive", value = "EXTERNAL_DEFENSIVE" },
    { key = "CrowdControl", value = "CROWD_CONTROL" },
    { key = "RaidInCombat", value = "RAID_IN_COMBAT" },
    { key = "RaidPlayerDispellable", value = "RAID_PLAYER_DISPELLABLE" },
    { key = "BigDefensive", value = "BIG_DEFENSIVE" },
    { key = "Important", value = "IMPORTANT" },
    { key = "Dispellable", value = "DISPELLABLE" },
}

NSI.AuraTrackingCandidateFilterDefinitions = {
    { key = "isFromPlayerOrPlayerPet", label = "From Player or Pet" },
    { key = "isRoleAura", label = "Role Aura" },
    { key = "isPriorityAura", label = "Priority Aura" },
    { key = "isStealable", label = "Stealable" },
    { key = "nameplateShowAll", label = "Nameplate: Show All" },
    { key = "nameplateShowPersonal", label = "Nameplate: Personal" },
    { key = "canApplyAura", label = "Can Apply Aura" },
    { key = "isBossAura", label = "Boss Aura" },
    { key = "isBossOrRoleAura", label = "Boss or Role Aura" },
}
if HasHideOnPartyFramesFilter then
    table.insert(NSI.AuraTrackingCandidateFilterDefinitions, { key = "hideOnPartyFrames", label = "Hidden on Party Frames" })
end

NSI.AuraTrackingCandidateDispelTypes = {
    "Magic",
    "Curse",
    "Disease",
    "Poison",
    "Enrage",
    "Bleed",
}

local AuraTrackingUnitRefreshFrame
local AuraTrackingButtonRefreshFrame
local AuraTrackingBuildFrame
local AuraTrackingVehicleStateTimer
local GetAuraTrackingPreviewOffset
local AuraTrackingUnitRefreshStates = {
    target = {},
    focus = {},
    mouseover = {},
    boss = {},
    roster = {},
}

local function GetAuraTrackingDisplayLimit(settings)
    if settings.DisplayType == "Circle" or settings.DisplayType == "Text" then return 1 end
    return settings.Limit or 1
end

local function GetAuraTrackingFlowDirections(growDirection, gridGrowDirection)
    local horizontal = AnchorUtil.FlowDirection.Right
    local vertical = AnchorUtil.FlowDirection.Down

    if growDirection == "LEFT" then
        horizontal = AnchorUtil.FlowDirection.Left
    elseif growDirection == "UP" then
        vertical = AnchorUtil.FlowDirection.Up
    end

    if gridGrowDirection == "LEFT" then
        horizontal = AnchorUtil.FlowDirection.Left
    elseif gridGrowDirection == "RIGHT" then
        horizontal = AnchorUtil.FlowDirection.Right
    elseif gridGrowDirection == "UP" then
        vertical = AnchorUtil.FlowDirection.Up
    elseif gridGrowDirection == "DOWN" then
        vertical = AnchorUtil.FlowDirection.Down
    end

    return horizontal, vertical
end

local function GetAuraTrackingRowWidth(settings, layoutSettings)
    layoutSettings = layoutSettings or settings
    local width = settings.Width or 1
    if layoutSettings.GrowDirection == "UP" or layoutSettings.GrowDirection == "DOWN" or layoutSettings.GrowDirection == "CENTER_VERTICAL" then
        local height = settings.Height or 1
        local limit = layoutSettings.AurasPerRowColumn or 20
        local spacing = layoutSettings.Spacing or 0
        return math.max(height, (height * limit) + (spacing * math.max(limit - 1, 0)))
    end

    local limit = layoutSettings.AurasPerRowColumn or 20
    local spacing = layoutSettings.Spacing or 0
    return math.max(width, (width * limit) + (spacing * math.max(limit - 1, 0)))
end

local function GetAuraTrackingLayoutAnchorPoint(settings)
    local growDirection = settings and settings.GrowDirection or "RIGHT"
    if growDirection == "LEFT" then
        return "TOPRIGHT"
    elseif growDirection == "UP" then
        return "BOTTOMLEFT"
    elseif growDirection == "CENTER_HORIZONTAL" then
        return "LEFT"
    elseif growDirection == "CENTER_VERTICAL" then
        return "TOP"
    end
    return "TOPLEFT"
end

local function GetAuraTrackingContainerAnchorPoint(settings)
    local growDirection = settings and settings.GrowDirection
    if growDirection == "CENTER_HORIZONTAL" or growDirection == "CENTER_VERTICAL" then
        return "CENTER"
    end
    return GetAuraTrackingLayoutAnchorPoint(settings)
end

local function GetAuraTrackingLayoutAxis(settings)
    local growDirection = settings and settings.GrowDirection or "RIGHT"
    if growDirection == "UP" or growDirection == "DOWN" or growDirection == "CENTER_VERTICAL" then
        return AnchorUtil.FlowLayoutAxis.Vertical
    end
    return AnchorUtil.FlowLayoutAxis.Horizontal
end

local function GetAuraTrackingFrameStrata(settings)
    local strata = settings and settings.FrameStrata
    if strata == "BACKGROUND" or strata == "LOW" or strata == "MEDIUM" or strata == "HIGH" or strata == "DIALOG" or strata == "FULLSCREEN" or strata == "FULLSCREEN_DIALOG" or strata == "TOOLTIP" then
        return strata
    end
    return "MEDIUM"
end

NSI.DefaultExternalAuraTrackingSpellIDs = {
    6940, -- Blessing of Sacrifice
    47788, -- Guardian Spirit 1
    255312, -- Guardian Spirit 2
    102342, -- Ironbark
    116849, -- Life Cocoon
    357170, -- Time Dilation
    53480, -- Roar of Sacrifice
    33206, -- Pain Suppression
}

NSI.DefaultExternalAuraTrackingImmunitySpellIDs = {
    1022, -- Blessing of Protection
    204018, -- Blessing of Spellwarding
    642, -- Divine Shield
    186265, -- Turtle
    196555, -- Netherwalk
    31224, -- Cloak of Shadows
    45438, -- Ice Block
}

NSI.DefaultPlayerAuraTrackingSpellIDs = {}

function NSI:CreateAuraTrackingSettingsDefaults(overrides)
    local settings = {
        DisplayType = "Icon",
        DisplayLayouts = {},
        CircleTexture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_8px.png]],
        RingColor = {1, 1, 1, 1},
        ShowBackgroundRing = false,
        BarTexture = "Atrocity",
        BarColor = {1, 0, 0, 1},
        BarBackgroundColor = {0, 0, 0, 0.8},
        BarShowIcon = true,
        BarIconPosition = "LEFT",
        BarInvertFill = false,
        AuraNameEnabled = false,
        AuraNameFontSize = 24,
        AuraNameColor = {1, 1, 1, 1},
        AuraNameXOffset = 4,
        AuraNameYOffset = 0,
        CustomTexts = {
            {Enabled = false, Text = "", FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "TOP", relativeTo = "BOTTOM", XOffset = 0, YOffset = 0},
            {Enabled = false, Text = "", FontSize = 24, Color = {1, 1, 1, 1}, Anchor = "BOTTOM", relativeTo = "TOP", XOffset = 0, YOffset = 0},
        },
        Spacing = -1,
        Limit = 10,
        AurasPerRowColumn = 20,
        GridGrowDirection = "UP",
        GridSpacing = -1,
        GrowDirection = "RIGHT",
        enabled = false,
        Width = 100,
        Height = 100,
        Zoom = 25,
        Anchor = "CENTER",
        relativeTo = "CENTER",
        CustomAnchorFrame = "UIParent",
        AttachTo = "",
        xOffset = -238,
        yOffset = 314,
        FrameStrata = "MEDIUM",
        BorderSize = 1,
        BorderColor = {0, 0, 0, 1},
        BorderSwipeMode = "Static",
        DispelBorderMode = "ColoredWithIcon",
        DispelBorderSize = 3,
        HideTooltip = false,
        HideDurationText = false,
        ShowWhitelistedPlayerBuffs = false,
        HideStackText = false,
        EnableCooldownSwipe = true,
        InverseCooldownSwipe = true,
        DurationColor = {1, 1, 0.25, 1},
        ShowDecimalSeconds = false,
        DecimalThreshold = 3,
        ColorDurationUnderThreshold = false,
        ColorDurationThreshold = 3,
        DurationThresholdColor = {1, 0, 0, 1},
        StackColor = {1, 1, 1, 1},
        DurationFontSize = 32,
        StackFontSize = 32,
        TextFont = "Expressway",
        TextFontFlags = "OUTLINE",
        DurationAnchorPoint = "CENTER",
        DurationXOffset = 0,
        DurationYOffset = 0,
        StackAnchorPoint = "BOTTOMRIGHT",
        StackXOffset = -1,
        StackYOffset = 1,
        NameEnabled = false,
        UnitNameEnabled = false,
        NamePosition = "TOP",
        NameXOffset = 0,
        NameYOffset = 4,
        NameFontSize = 30,
        NameLength = 12,
        TrackingMode = "SpellIDs",
        SpellIDPlayerFilter = "Disabled",
        SpellIDs = {},
        SpellIDsEdited = false,
        AuraFilters = {},
        CandidateFilters = {},
        PreviewSpellID = nil,
        SortMode = "AuraInstanceID",
        Unit = "player",
        UnitType = "Automatic",
        OnlyShowFirstTank = false,
        MultiTankGrow = "Same",
        loadConditions = { Roles = {}, Classes = {}, SpecIDs = {}, Names = {}, EncounterIDs = {}, Difficulties = {} },
    }
    local displayType = overrides and overrides.DisplayType or settings.DisplayType
    if displayType == "Icon" or displayType == "Circle" then
        settings.AuraNameXOffset = 0
        settings.AuraNameYOffset = 4
    end
    if displayType == "Bar" then
        settings.Width = 300
        settings.Height = 40
        settings.GrowDirection = "UP"
        settings.DurationAnchorPoint = "RIGHT"
        settings.DurationXOffset = -4
        settings.StackAnchorPoint = "LEFT"
        settings.StackXOffset = 4
        settings.StackYOffset = 0
        settings.HideStackText = true
        settings.CustomTexts[1].Anchor = "LEFT"
        settings.CustomTexts[1].relativeTo = "LEFT"
        settings.CustomTexts[1].XOffset = 4
        settings.CustomTexts[2].Anchor = "RIGHT"
        settings.CustomTexts[2].relativeTo = "RIGHT"
        settings.CustomTexts[2].XOffset = -4
    elseif displayType == "Circle" then
        settings.Width = 80
        settings.Height = 80
        settings.InverseCooldownSwipe = false
        settings.CustomTexts[1].Anchor = "CENTER"
        settings.CustomTexts[1].relativeTo = "CENTER"
    elseif displayType == "Text" then
        settings.Width = 300
        settings.Height = 100
        settings.AuraNameEnabled = true
        settings.HideDurationText = true
        settings.HideStackText = true
        settings.StackAnchorPoint = "CENTER"
        settings.StackXOffset = 0
        settings.StackYOffset = 0
        for index, textSettings in ipairs(settings.CustomTexts) do
            textSettings.Anchor = "CENTER"
            textSettings.relativeTo = "CENTER"
        end
        settings.CustomTexts[2].YOffset = -20
    end
    for key, value in pairs(overrides or {}) do
        settings[key] = value
    end
    settings.Limit = GetAuraTrackingDisplayLimit(settings)
    return settings
end

function NSI:EvaluateAuraTrackingLoad(settings, ignoreEncounter, ignoreActivity)
    local definition = settings.builtin and self.AuraTrackingBossBuiltins[settings.builtin]
    if not ignoreEncounter and not ignoreActivity and definition and definition.isActive and not definition.isActive(self) then return false end
    local conditions = settings.loadConditions
    local encounters = conditions and conditions.EncounterIDs
    local ignoreDifficulty = ignoreEncounter or not encounters or not next(encounters)
    return self:EvaluateLoad(settings, ignoreEncounter, ignoreDifficulty)
end

-- Reserved, always-present group that holds the locked built-in displays.
NSI.AuraTrackingBuiltinGroup = "Built-in"
NSI.AuraTrackingMatrixGroup = "Aura Matrix"

-- Metadata for the locked built-in displays. Order drives list display.
NSI.AuraTrackingBuiltins = {
    { key = "Player",   name = "Player Debuffs" },
    { key = "Tank",     name = "Co-Tank Debuffs" },
    { key = "External", name = "External & Immunity" },
    { key = "AuraMatrix", name = "Aura Matrix", group = NSI.AuraTrackingMatrixGroup },
}

NSI.AuraTrackingBossBuiltins = {}
local AuraTrackingTriggerFields = { "TrackingMode", "SpellIDPlayerFilter", "SpellIDs", "SpellIDsEdited", "AuraFilters", "CandidateFilters", "Unit", "UnitType", "PreviewSpellID" }
local AuraTrackingBuiltinTriggerSources = setmetatable({}, {__mode = "k"})

function NSI:RegisterBuiltinAuraTracking(key, definition)
    assert(type(key) == "string" and key ~= "", "built-in aura tracking key must be a non-empty string")
    assert(type(definition) == "table" and type(definition.encounterID) == "number", "built-in aura tracking requires an encounterID")
    assert(not key:match("^Custom:"), "built-in aura tracking key cannot use the Custom: prefix")
    for index, info in ipairs(self.AuraTrackingBuiltins) do
        assert(info.key ~= key, "built-in aura tracking key is reserved: " .. key)
    end
    local defaults = self:CreateAuraTrackingSettingsDefaults(CopyTable(definition.defaults or {}))
    definition.triggerSettings = {}
    for index, field in ipairs(AuraTrackingTriggerFields) do
        definition.triggerSettings[field] = defaults[field]
    end
    self.AuraTrackingBossBuiltins[key] = definition
end

function NSI:ApplyBuiltinAuraTrackingSettings(settings)
    local definition = settings and self.AuraTrackingBossBuiltins[settings.builtin]
    if not definition then return end
    self:ApplyBuiltinAuraSettingsVersion(settings, definition.Version)
    -- Keep registered trigger tables stable across routine getters and refreshes.
    if AuraTrackingBuiltinTriggerSources[settings] ~= definition.triggerSettings then
        for index, field in ipairs(AuraTrackingTriggerFields) do
            local value = definition.triggerSettings[field]
            settings[field] = type(value) == "table" and CopyTable(value) or value
        end
        AuraTrackingBuiltinTriggerSources[settings] = definition.triggerSettings
    end
    settings.loadConditions = settings.loadConditions or {}
    settings.loadConditions.EncounterIDs = {[definition.encounterID] = true}
    if not settings.enabledEdited then
        settings.enabled = definition.enabled ~= false
            and (definition.enabled == true or NSRT.AuraTrackingSettings.UseBuiltinAuraTrackings == true)
    end
end

function NSI:CreateBuiltinAuraTrackingSettings(key)
    local definition = self.AuraTrackingBossBuiltins[key]
    local settings = self:CreateAuraTrackingSettingsDefaults(CopyTable(definition.defaults or {}))
    settings.Name = settings.Name or definition.name or key
    settings.group = settings.group or definition.group
    settings.builtin = key
    if definition.defaultAttachTo then
        local parent = self:GetAuraTrackingSettings(definition.defaultAttachTo)
        if parent and parent.Name then settings.AttachTo = parent.Name end
    end
    self:ApplyBuiltinAuraSettingsVersion(settings, definition.Version, true)
    self:ApplyBuiltinAuraTrackingSettings(settings)
    return settings
end

function NSI:GetAuraTrackingDisplayName(settings)
    local name = settings.Name
    return settings.builtin and name and self:Loc(name) or name
end

function NSI:EnsureBuiltinAuraTrackings()
    local root = NSRT.AuraTrackingSettings
    if not root then return end
    root.Custom = root.Custom or {}
    local existing = {}
    for index, settings in ipairs(root.Custom) do
        if self.AuraTrackingBossBuiltins[settings.builtin] then
            existing[settings.builtin] = true
            self:ApplyBuiltinAuraTrackingSettings(settings)
        end
    end
    local keys = {}
    for key in pairs(self.AuraTrackingBossBuiltins) do keys[#keys + 1] = key end
    table.sort(keys)
    for index, key in ipairs(keys) do
        if not existing[key] then
            root.Custom[#root.Custom + 1] = self:CreateBuiltinAuraTrackingSettings(key)
        end
    end
end

function NSI:SetUseBuiltinAuraTrackings(enabled)
    NSRT.AuraTrackingSettings.UseBuiltinAuraTrackings = enabled == true
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
end

local AuraMatrixFilters = {
    { label = "All Debuffs" },
    { label = "isFromPlayerOrPlayerPet", candidate = "isFromPlayerOrPlayerPet" },
    { label = "isRoleAura", candidate = "isRoleAura" },
    { label = "isBossAura", candidate = "isBossAura" },
    { label = "isPriorityAura", candidate = "isPriorityAura" },
    { label = "isStealable", candidate = "isStealable" },
    { label = "canApplyAura", candidate = "canApplyAura" },
    { label = "DISPELLABLE", filter = "DISPELLABLE" },
    { label = "IMPORTANT", filter = "IMPORTANT" },
    { label = "CROWD_CONTROL", filter = "CROWD_CONTROL" },
}
if HasHideOnPartyFramesFilter then
    table.insert(AuraMatrixFilters, { label = "hideOnPartyFrames", candidate = "hideOnPartyFrames" })
end
local AuraMatrixRows = {}
local AuraMatrixRowsByKey = {}
for column, unit in ipairs({ "player", "target" }) do
    for index, filter in ipairs(AuraMatrixFilters) do
        local row = {
            key = "AuraMatrix" .. unit .. index,
            unit = unit,
            label = filter.label .. " - " .. unit,
            filter = "HARMFUL" .. (filter.filter and "|" .. filter.filter or ""),
            candidate = filter.candidate,
            column = column,
            index = index,
        }
        AuraMatrixRows[#AuraMatrixRows + 1] = row
        AuraMatrixRowsByKey[row.key] = row
    end
end

local function ResolveAuraTrackingCustomUnitType(settings, unit)
    local unitType = settings and settings.UnitType or "Automatic"
    if unitType == "Friendly" or unitType == "Enemy" then
        return unitType
    end

    unit = unit and strtrim(tostring(unit)) or "player"
    if unit == "" then unit = "player" end
    local lower = string.lower(unit)
    if lower == "player" or lower == "pet" or lower == "cotank" or lower:match("^party%d*$") or lower:match("^raid%d*$") then
        return "Friendly"
    end
    return "Enemy"
end

local function GetAuraTrackingUnitCanAssist(unit, requiresAssist)
    if requiresAssist and UnitIsPlayerControlledOrGroupMember(unit) then
        return true
    end
    return UnitCanAssist("player", unit, true, true)
end

local function IsAuraTrackingStaticUnit(unit)
    unit = unit and strtrim(tostring(unit)) or ""
    if unit == "" then return true end
    local lower = string.lower(unit)
    return lower == "player"
        or lower == "pet"
        or lower == "target"
        or lower == "targettarget"
        or lower == "focus"
        or lower == "focustarget"
        or lower == "mouseover"
        or lower == "cotank"
        or lower:match("^raid%d+$")
        or lower:match("^party%d+$")
        or lower:match("^boss%d+$")
end

local function IsAuraTrackingIndexedGroupOrBossUnit(unit)
    return unit:match("^party%d+$")
        or unit:match("^raid%d+$")
        or unit:match("^boss%d+$")
end

local function IsAuraTrackingUnitAvailable(state)
    local unit = state.unit
    if IsAuraTrackingIndexedGroupOrBossUnit(unit) and not UnitExists(unit) then return false end
    if state.definition and state.definition.excludePlayerFromRaid then
        local playerRaidIndex = UnitInRaid("player")
        return not issecretvalue(playerRaidIndex) and playerRaidIndex ~= nil and unit ~= "raid" .. playerRaidIndex
    end
    return true
end

local function ResolveAuraTrackingUnits(self, settings)
    local input = settings and settings.Unit and strtrim(tostring(settings.Unit)) or "player"
    if input == "" then input = "player" end

    local units, seen = {}, {}
    local needsRosterUpdate = false
    local hasRaidGroupUnit = false
    for token in input:gmatch("[^,]+") do
        if string.lower(strtrim(token)) == "raid" then
            hasRaidGroupUnit = true
            break
        end
    end
    local function AddUnit(unit)
        if unit and not seen[unit] then
            seen[unit] = true
            units[#units + 1] = unit
        end
    end

    for token in input:gmatch("[^,]+") do
        token = strtrim(token)
        local lower = string.lower(token)
        if lower == "boss" then
            for index = 1, 10 do AddUnit("boss" .. index) end
        elseif lower == "party" then
            if not (hasRaidGroupUnit and IsInRaid()) then
                for index = 1, 4 do AddUnit("party" .. index) end
            end
        elseif lower == "raid" then
            for index = 1, 40 do AddUnit("raid" .. index) end
        elseif lower == "cotank" then
            needsRosterUpdate = true
            for _, unit in ipairs(self:GetCoTankUnits()) do AddUnit(unit) end
        elseif IsAuraTrackingStaticUnit(lower) then
            AddUnit(lower)
        else
            needsRosterUpdate = true
            AddUnit(self:ResolveGroupMemberUnit(token))
        end
    end

    return units, needsRosterUpdate
end

function NSI:IsAuraTrackingGroupUnitInput(input)
    input = input and strtrim(tostring(input)) or ""
    local hasGroupUnit = false
    for token in input:gmatch("[^,]+") do
        local lower = string.lower(strtrim(token))
        if lower ~= "party" and lower ~= "raid" then
            return false
        end
        hasGroupUnit = true
    end
    return hasGroupUnit
end

local function GetAuraTrackingCustomFrameLimit(settings, unit)
    local limit = GetAuraTrackingDisplayLimit(settings)
    local wantedUnitType = ResolveAuraTrackingCustomUnitType(settings, unit)
    unit = unit and strtrim(tostring(unit)) or ""
    if unit ~= "" and UnitExists(unit) then
        local currentUnitType = GetAuraTrackingUnitCanAssist(unit, wantedUnitType == "Friendly") and "Friendly" or "Enemy"
        if currentUnitType ~= wantedUnitType then
            return 0
        end
    end
    return limit
end

-- Canonical UI refresh hook. The Aura Tracking UI wires _RefreshAuraTrackingUI
-- when it is built; before that (or outside Midnight) this is a safe no-op.
function NSI:RefreshAuraTrackingUI()
    if self._RefreshAuraTrackingUI then
        self._RefreshAuraTrackingUI()
    end
end

-- Ordered list of every tracking entry: built-ins first (in defined order),
-- then custom entries. Each item: { settingsKey, settings, builtin, group }.
function NSI:IterateAuraTrackingEntries()
    self:EnsureBuiltinAuraTrackings()
    local list = {}
    local root = NSRT.AuraTrackingSettings
    if not root then return list end
    for _, info in ipairs(NSI.AuraTrackingBuiltins) do
        local settings = root[info.key]
        if settings then
            list[#list + 1] = {
                settingsKey = info.key,
                settings = settings,
                builtin = info.key,
                group = info.group or NSI.AuraTrackingBuiltinGroup,
            }
        end
    end
    for index, settings in ipairs(root.Custom or {}) do
        list[#list + 1] = {
            settingsKey = "Custom:" .. index,
            settings = settings,
            builtin = self.AuraTrackingBossBuiltins[settings.builtin] and settings.builtin or nil,
            group = settings.group,
        }
    end
    return list
end

function NSI:GetAuraTrackingGroupCollapsed(name)
    local groups = NSRT.AuraTrackingSettings and NSRT.AuraTrackingSettings.Groups
    return (groups and groups[name] and groups[name].collapsed) or false
end

function NSI:SetAuraTrackingGroupCollapsed(name, collapsed)
    local root = NSRT.AuraTrackingSettings
    if not root then return end
    root.Groups = root.Groups or {}
    root.Groups[name] = root.Groups[name] or {}
    root.Groups[name].collapsed = collapsed and true or false
end

-- Sorted user group names (excludes the reserved Built-in group).
function NSI:GetAuraTrackingGroups()
    local names = {}
    local root = NSRT.AuraTrackingSettings
    if not root then return names end
    local seen = {}
    for name in pairs(root.Groups or {}) do
        if name ~= NSI.AuraTrackingBuiltinGroup and name ~= NSI.AuraTrackingMatrixGroup then seen[name] = true end
    end
    for _, settings in ipairs(root.Custom or {}) do
        if settings.group and settings.group ~= "" then seen[settings.group] = true end
    end
    for name in pairs(seen) do names[#names + 1] = name end
    table.sort(names)
    return names
end

function NSI:AddAuraTrackingGroup(name)
    name = strtrim(tostring(name or ""))
    if name == "" or name == NSI.AuraTrackingBuiltinGroup or name == NSI.AuraTrackingMatrixGroup then return end
    local root = NSRT.AuraTrackingSettings
    if not root then return end
    root.Groups = root.Groups or {}
    root.Groups[name] = root.Groups[name] or { collapsed = false }
    self:RefreshAuraTrackingUI()
    return name
end

function NSI:RenameAuraTrackingGroup(oldName, newName)
    if not oldName or oldName == self.AuraTrackingBuiltinGroup or oldName == self.AuraTrackingMatrixGroup then return end
    local root = NSRT.AuraTrackingSettings
    if not root then return end
    newName = strtrim(tostring(newName or ""))
    if newName == "" or newName == self.AuraTrackingBuiltinGroup or newName == self.AuraTrackingMatrixGroup or newName == oldName then return end
    if root.Groups and root.Groups[newName] then return end
    for _, settings in ipairs(root.Custom or {}) do
        if settings.group == newName then return end
    end

    root.Groups = root.Groups or {}
    root.Groups[newName] = root.Groups[oldName] or { collapsed = false }
    root.Groups[oldName] = nil
    for _, settings in ipairs(root.Custom or {}) do
        if settings.group == oldName then
            settings.group = newName
        end
    end
    self:RefreshAuraTrackingUI()
end

function NSI:SetAuraTrackingEntryGroup(settingsKey, groupName)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or (settings.builtin and not self.AuraTrackingBossBuiltins[settings.builtin]) then return end
    groupName = groupName and strtrim(tostring(groupName)) or ""
    settings.group = (groupName ~= "" and groupName ~= NSI.AuraTrackingBuiltinGroup and groupName ~= NSI.AuraTrackingMatrixGroup) and groupName or nil
    settings.GroupOrder = nil
    if settings.group then
        local root = NSRT.AuraTrackingSettings
        root.Groups = root.Groups or {}
        root.Groups[settings.group] = root.Groups[settings.group] or { collapsed = false }
    end
    self:RefreshAuraTrackingUI()
end

function NSI:SortAuraTrackingGroupEntries(entries)
    table.sort(entries, function(a, b)
        local aOrder = a.settings.GroupOrder or math.huge
        local bOrder = b.settings.GroupOrder or math.huge
        if aOrder ~= bOrder then return aOrder < bOrder end

        local aDefinition = self.AuraTrackingBossBuiltins[a.settings.builtin]
        local bDefinition = self.AuraTrackingBossBuiltins[b.settings.builtin]
        local aEncounter = aDefinition and aDefinition.encounterID or math.huge
        local bEncounter = bDefinition and bDefinition.encounterID or math.huge
        local aEncounterOrder = self.EncounterOrder[aEncounter] or math.huge
        local bEncounterOrder = self.EncounterOrder[bEncounter] or math.huge
        if aEncounterOrder ~= bEncounterOrder then return aEncounterOrder < bEncounterOrder end
        if aEncounter ~= bEncounter then return aEncounter < bEncounter end
        return a.index < b.index
    end)
end

local function GetOrderedAuraTrackingGroupEntries(self, groupName)
    local entries = {}
    for index, settings in ipairs((NSRT.AuraTrackingSettings and NSRT.AuraTrackingSettings.Custom) or {}) do
        if settings.group == groupName then
            entries[#entries + 1] = { settings = settings, index = index }
        end
    end
    self:SortAuraTrackingGroupEntries(entries)
    return entries
end

function NSI:MoveAuraTrackingEntry(settingsKey, direction)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or not settings.group or (settings.builtin and not self.AuraTrackingBossBuiltins[settings.builtin]) then return end

    local entries = GetOrderedAuraTrackingGroupEntries(self, settings.group)
    local currentIndex
    for index, entry in ipairs(entries) do
        if entry.settings == settings then
            currentIndex = index
            break
        end
    end
    if not currentIndex then return end

    local targetIndex = currentIndex + (direction == "up" and -1 or 1)
    if targetIndex < 1 or targetIndex > #entries then return end
    entries[currentIndex], entries[targetIndex] = entries[targetIndex], entries[currentIndex]
    for index, entry in ipairs(entries) do
        entry.settings.GroupOrder = index
    end
    self:RefreshAuraTrackingUI()
end

function NSI:DuplicateAuraTrackingGroup(groupName)
    if not groupName or groupName == self.AuraTrackingMatrixGroup then return end
    local entries = GetOrderedAuraTrackingGroupEntries(self, groupName)
    for index = #entries, 1, -1 do
        if self.AuraTrackingBossBuiltins[entries[index].settings.builtin] then
            table.remove(entries, index)
        end
    end
    if #entries == 0 then return end
    local root = NSRT.AuraTrackingSettings
    root.Custom = root.Custom or {}
    root.Groups = root.Groups or {}

    local newName = groupName .. NSI:Loc("DUPLICATE_SUFFIX")
    local suffix = 2
    local function GroupNameExists(name)
        if root.Groups[name] then return true end
        for _, settings in ipairs(root.Custom) do
            if settings.group == name then return true end
        end
        return false
    end
    while GroupNameExists(newName) do
        newName = groupName .. NSI:Loc("DUPLICATE_SUFFIX") .. " " .. suffix
        suffix = suffix + 1
    end

    root.Groups[newName] = { collapsed = false }
    for order, entry in ipairs(entries) do
        local settings = CopyTable(entry.settings)
        settings.builtin = nil
        settings.pinned = nil
        settings.group = newName
        settings.GroupOrder = order
        root.Custom[#root.Custom + 1] = settings
    end
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
    return newName
end

-- Delete a user group. Entries either become ungrouped (keepEntries) or are
-- removed (not keepEntries). The Built-in group cannot be deleted.
function NSI:DeleteAuraTrackingGroup(name, keepEntries)
    if not name or name == NSI.AuraTrackingBuiltinGroup or name == NSI.AuraTrackingMatrixGroup then return end
    local root = NSRT.AuraTrackingSettings
    if not root then return end
    if keepEntries then
        for _, settings in ipairs(root.Custom or {}) do
            if settings.group == name then
                settings.group = nil
                settings.GroupOrder = nil
            end
        end
    else
        for index = #(root.Custom or {}), 1, -1 do
            local settings = root.Custom[index]
            if settings.group == name then
                if self.AuraTrackingBossBuiltins[settings.builtin] then
                    settings.group = nil
                    settings.GroupOrder = nil
                else
                    table.remove(root.Custom, index)
                end
            end
        end
    end
    if root.Groups then root.Groups[name] = nil end
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
end

-- Enable/disable every entry in a group (Built-in group toggles the built-ins).
function NSI:SetAuraTrackingGroupEnabled(name, enabled)
    for _, item in ipairs(self:IterateAuraTrackingEntries()) do
        if item.group == name then
            item.settings.enabled = enabled and true or false
            if self.AuraTrackingBossBuiltins[item.builtin] then
                item.settings.enabledEdited = true
            end
        end
    end
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
end

function NSI:SetAuraTrackingPinned(settingsKey, pinned)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings then return end
    settings.pinned = pinned and true or nil
    self:RefreshAuraTrackingUI()
end

function NSI:DuplicateCustomAuraTracking(settingsKey)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or self.AuraTrackingBossBuiltins[settings.builtin] then return end
    NSRT.AuraTrackingSettings.Custom = NSRT.AuraTrackingSettings.Custom or {}
    local copy = CopyTable(settings)
    copy.builtin = nil
    copy.pinned = nil
    copy.GroupOrder = nil
    copy.Name = (settings.Name or "Aura") .. NSI:Loc("DUPLICATE_SUFFIX")
    local index = #NSRT.AuraTrackingSettings.Custom + 1
    NSRT.AuraTrackingSettings.Custom[index] = copy
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
    return "Custom:" .. index
end

-- ── Section copy / paste ────────────────────────────────────────────────────
-- Trigger/Load and Display use explicit field lists so identity and activation
-- state are never copied accidentally. Display fields are listed below
-- alongside the settings defaults.
local AuraTrackingSectionFields = {
    Trigger = AuraTrackingTriggerFields,
    Load    = { "loadConditions" },
}

local AuraTrackingDisplayFields = {
    "DisplayType", "DisplayLayouts", "CircleTexture", "RingColor", "ShowBackgroundRing",
    "BarTexture", "BarColor", "BarBackgroundColor", "BarShowIcon", "BarIconPosition", "BarInvertFill", "CustomTexts",
    "AuraNameEnabled", "AuraNameFontSize", "AuraNameColor", "AuraNameAnchorPoint", "AuraNameXOffset", "AuraNameYOffset",
    "Spacing", "Limit", "AurasPerRowColumn", "GridGrowDirection", "GridSpacing", "GrowDirection", "Width", "Height", "Zoom",
    "Anchor", "relativeTo", "CustomAnchorFrame", "AttachTo", "xOffset", "yOffset",
    "FrameStrata", "BorderSize", "BorderColor", "BorderSwipeMode", "DispelBorderMode", "DispelBorderSize",
    "HideTooltip", "HideDurationText", "HideLongDurationAuras", "ShowWhitelistedPlayerBuffs", "IncludeImmunities", "HideStackText",
    "EnableCooldownSwipe", "InverseCooldownSwipe", "SortMode",
    "DurationColor", "DurationFormat", "ShowDecimalSeconds", "DecimalThreshold", "ColorDurationUnderThreshold", "ColorDurationThreshold", "DurationThresholdColor",
    "StackColor", "DurationFontSize", "StackFontSize",
    "TextFont", "TextFontFlags", "DurationAnchorPoint", "DurationXOffset", "DurationYOffset", "StackAnchorPoint", "StackXOffset", "StackYOffset",
    "NameEnabled", "UnitNameEnabled", "NamePosition", "NameXOffset", "NameYOffset", "NameFontSize", "NameLength",
    "DisableTargetTracking",
    "OnlyShowFirstTank",
    "MultiTankGrow", "MultiTankXOffset", "MultiTankYOffset",
}

local function CopyAuraTrackingValue(v)
    if type(v) == "table" then return CopyTable(v) end
    return v
end

function NSI:CopyAuraTrackingSection(settingsKey, section)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings then return end
    if section == "Trigger" and self.AuraTrackingBossBuiltins[settings.builtin] then return end
    local data = {}
    if section == "Display" then
        for _, key in ipairs(AuraTrackingDisplayFields) do
            data[key] = CopyAuraTrackingValue(settings[key])
        end
    else
        local fields = AuraTrackingSectionFields[section]
        if not fields then return end
        for _, key in ipairs(fields) do
            data[key] = CopyAuraTrackingValue(settings[key])
        end
    end
    self._AuraTrackingSectionClipboard = { section = section, data = data }
end

function NSI:CanPasteAuraTrackingSection(section, settingsKey)
    local settings = settingsKey and self:GetAuraTrackingSettings(settingsKey)
    if section == "Trigger" and settings and self.AuraTrackingBossBuiltins[settings.builtin] then return false end
    local clip = self._AuraTrackingSectionClipboard
    return clip ~= nil and clip.section == section
end

function NSI:PasteAuraTrackingSection(settingsKey, section)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    local clip = self._AuraTrackingSectionClipboard
    if not settings or not clip or clip.section ~= section then return end
    if section == "Trigger" and self.AuraTrackingBossBuiltins[settings.builtin] then return end
    for key, value in pairs(clip.data) do
        settings[key] = CopyAuraTrackingValue(value)
    end
    self:ApplyBuiltinAuraTrackingSettings(settings)
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
end

local AuraTrackingPreviewData = {
    Player = {
        frameKey = "AuraTrackingPlayerPreviewMover",
        iconKey = "AuraTrackingPlayerPreviewIcons",
        timerKey = "AuraTrackingPlayerPreviewTimer",
        texture = 237555,
        unit = "player",
        previewSpellIDs = {1241058, 474545, 1308113, 1300503, 397077, 1238247, 1238084, 373692, 1216571, 1222103, 1246957},
    },
    Tank = {
        frameKey = "AuraTrackingTankPreviewMover",
        iconKey = "AuraTrackingTankPreviewIcons",
        timerKey = "AuraTrackingTankPreviewTimer",
        secondFrameKey = "AuraTrackingTankPreviewMover2",
        secondIconKey = "AuraTrackingTankPreviewIcons2",
        texture = 236318,
        unit = "player",
        previewSpellIDs = {1291929, 1295858, 1280934, 1303230, 1282873, 1277051},
    },
    External = {
        frameKey = "AuraTrackingExternalPreviewMover",
        iconKey = "AuraTrackingExternalPreviewIcons",
        timerKey = "AuraTrackingExternalPreviewTimer",
        texture = C_Spell.GetSpellTexture(6940) or 135966,
        unit = "player",
    },
}

for _, row in ipairs(AuraMatrixRows) do
    AuraTrackingPreviewData[row.key] = {
        frameKey = row.key .. "PreviewMover",
        iconKey = row.key .. "PreviewIcons",
        timerKey = row.key .. "PreviewTimer",
        texture = 136076,
        unit = "player",
        matrixRow = row,
    }
end

local AuraTrackingPreviewNonMagicDispelTypes = {
    "Curse",
    "Disease",
    "Poison",
    "Bleed",
}

local AuraTrackingPreviewDispelTypes = {
    "Magic",
    "Curse",
    "Disease",
    "Poison",
    "Bleed",
}

local function GetAuraTrackingPreviewData(key)
    if AuraTrackingPreviewData[key] then
        return AuraTrackingPreviewData[key]
    end

    local customIndex = tostring(key or ""):match("^Custom:(%d+)$")
    if customIndex then
        return {
            frameKey = "AuraTrackingCustom" .. customIndex .. "PreviewMover",
            iconKey = "AuraTrackingCustom" .. customIndex .. "PreviewIcons",
            timerKey = "AuraTrackingCustom" .. customIndex .. "PreviewTimer",
            secondFrameKey = "AuraTrackingCustom" .. customIndex .. "PreviewMover2",
            secondIconKey = "AuraTrackingCustom" .. customIndex .. "PreviewIcons2",
            texture = 136076,
            unit = "player",
        }
    end
end

local function StopAuraTrackingPreviewTimer(self, key)
    local previewData = GetAuraTrackingPreviewData(key)
    if not previewData then return end
    local timerKey = previewData.timerKey
    if self[timerKey] then
        self[timerKey]:Cancel()
        self[timerKey] = nil
    end
end

function NSI:GetAuraTrackingSettings(settingsKey)
    if not NSRT.AuraTrackingSettings then return end
    if AuraMatrixRowsByKey[settingsKey] then return NSRT.AuraTrackingSettings.AuraMatrix end
    local customIndex = tostring(settingsKey or ""):match("^Custom:(%d+)$")
    if customIndex then
        local settings = NSRT.AuraTrackingSettings.Custom and NSRT.AuraTrackingSettings.Custom[tonumber(customIndex)]
        self:ApplyBuiltinAuraTrackingSettings(settings)
        return settings
    end
    return NSRT.AuraTrackingSettings[settingsKey]
end

local AuraTrackingDurationFormatterCache = setmetatable({}, {__mode = "k"})

local function GetAuraTrackingDurationFormatter(settings, durationPrefix)
    local decimalEnabled = settings.ShowDecimalSeconds == true
    local decimalThreshold = decimalEnabled and math.min(math.max(tonumber(settings.DecimalThreshold) or 3, 0.1), 59.9) or 0
    local minutesSeconds = settings.DurationFormat == "MinutesSeconds"
    local cache = AuraTrackingDurationFormatterCache[settings]
    if cache and cache.decimalEnabled == decimalEnabled and cache.decimalThreshold == decimalThreshold
        and cache.minutesSeconds == minutesSeconds and cache.durationPrefix == durationPrefix then
        return cache.formatter
    end

    local breakpoints = minutesSeconds and {
        {
            threshold = decimalThreshold,
            step = 1,
            rounding = Enum.NumericRuleFormatRounding.Up,
            format = "%d:%02d",
            components = {
                {div = 60, step = 1, rounding = Enum.NumericRuleFormatRounding.Down},
                {mod = 60},
            },
        },
    } or {
        {
            threshold = 3600,
            rounding = Enum.NumericRuleFormatRounding.Down,
            format = NSI:Loc("%dh"),
            components = {
                {
                    div = 3600,
                    step = 1,
                    rounding = Enum.NumericRuleFormatRounding.Down,
                },
            },
        },
        {
            threshold = 60,
            rounding = Enum.NumericRuleFormatRounding.Down,
            format = "%dm",
            components = {
                {
                    div = 60,
                    step = 1,
                    rounding = Enum.NumericRuleFormatRounding.Down,
                },
            },
        },
        {
            threshold = decimalThreshold,
            step = 1,
            rounding = Enum.NumericRuleFormatRounding.Up,
            format = "%d",
        },
    }
    if decimalEnabled then
        breakpoints[#breakpoints + 1] = {
            threshold = 0,
            step = 0.1,
            rounding = Enum.NumericRuleFormatRounding.Up,
            format = "%.1f",
        }
    end
    if durationPrefix then
        local formatPrefix = durationPrefix:gsub("%%", "%%%%")
        for _, breakpoint in ipairs(breakpoints) do
            breakpoint.format = formatPrefix .. breakpoint.format
        end
    end

    local formatter = C_StringUtil.CreateNumericRuleFormatter()
    formatter:SetBreakpoints(breakpoints)
    AuraTrackingDurationFormatterCache[settings] = {
        decimalEnabled = decimalEnabled,
        decimalThreshold = decimalThreshold,
        minutesSeconds = minutesSeconds,
        durationPrefix = durationPrefix,
        formatter = formatter,
    }
    return formatter
end

local function GetAuraTrackingDurationTextColor(settings)
    if not settings.ColorDurationUnderThreshold then return end
    local threshold = math.min(math.max(tonumber(settings.ColorDurationThreshold) or 3, 0.1), 59.9)
    local cache = AuraTrackingDurationFormatterCache[settings]
    local normalColor = settings.DurationColor or {1, 1, 0.25, 1}
    local thresholdColor = settings.DurationThresholdColor or {1, 0, 0, 1}
    if cache and cache.colorThreshold == threshold
        and cache.normalColor == normalColor and cache.thresholdColor == thresholdColor then
        return cache.textColor
    end

    local curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    curve:AddPoint(0, CreateColor(thresholdColor[1], thresholdColor[2], thresholdColor[3], thresholdColor[4] or 1))
    curve:AddPoint(threshold, CreateColor(normalColor[1], normalColor[2], normalColor[3], normalColor[4] or 1))
    local textColor = {
        curve = curve,
        property = Enum.DurationTextBindingProperty.RemainingDuration,
    }
    cache = cache or { formatter = GetAuraTrackingDurationFormatter(settings) }
    cache.colorThreshold = threshold
    cache.normalColor = normalColor
    cache.thresholdColor = thresholdColor
    cache.textColor = textColor
    AuraTrackingDurationFormatterCache[settings] = cache
    return textColor
end

local function FormatAuraTrackingDuration(seconds, settings)
    seconds = tonumber(seconds) or 0
    if settings.DurationFormat == "MinutesSeconds" then
        return GetAuraTrackingDurationFormatter(settings):FormatNumber(seconds)
    end
    if seconds >= 3600 then
        return string.format(NSI:Loc("%dh"), math.floor(seconds / 3600))
    end
    if settings.ShowDecimalSeconds and seconds < math.max(tonumber(settings.DecimalThreshold) or 3, 0.1) then
        return string.format("%.1f", seconds)
    end
    if seconds >= 60 then
        return string.format("%dm", math.max(1, math.floor(seconds / 60)))
    end
    return tostring(math.ceil(seconds))
end

local function ParseAuraTrackingSpellIDs(value)
    local spellIDs = {}
    local seen = {}
    if type(value) == "table" then
        for _, spellID in ipairs(value) do
            spellID = tonumber(spellID)
            if spellID and not seen[spellID] then
                spellIDs[#spellIDs + 1] = spellID
                seen[spellID] = true
            end
        end
    else
        for token in tostring(value or ""):gmatch("%d+") do
            local spellID = tonumber(token)
            if spellID and not seen[spellID] then
                spellIDs[#spellIDs + 1] = spellID
                seen[spellID] = true
            end
        end
    end
    table.sort(spellIDs)
    return spellIDs
end

local function GetAuraTrackingSpellIDs(settings, settingsKey)
    if tostring(settingsKey or ""):match("^Custom:") then
        return ParseAuraTrackingSpellIDs(settings and settings.SpellIDs)
    end
    if settingsKey == "External" then
        local spellIDs = ParseAuraTrackingSpellIDs(NSI.DefaultExternalAuraTrackingSpellIDs)
        if not settings or settings.IncludeImmunities then
            local seen = {}
            for _, spellID in ipairs(spellIDs) do
                seen[spellID] = true
            end
            for _, spellID in ipairs(ParseAuraTrackingSpellIDs(NSI.DefaultExternalAuraTrackingImmunitySpellIDs)) do
                if not seen[spellID] then
                    spellIDs[#spellIDs + 1] = spellID
                    seen[spellID] = true
                end
            end
            table.sort(spellIDs)
        end
        return spellIDs
    end
    if settingsKey == "PlayerBuffWhitelist" then
        return ParseAuraTrackingSpellIDs(NSI.DefaultPlayerAuraTrackingSpellIDs)
    end
    return {}
end

local function AuraTrackingWantsDispelBorder(settings, key)
    return key ~= "External" and settings and settings.DispelBorderMode ~= "None"
end

local function AuraTrackingUsesCustomDispelBorder(settings)
    return settings.DispelBorderMode == "Colored" or settings.DispelBorderMode == "ColoredWithIcon"
end

local function AuraTrackingUsesCustomDispelIcon(settings)
    return settings.DispelBorderMode == "ColoredWithIcon" or settings.DispelBorderMode == "IconOnly"
end

local AuraTrackingDispelBorderColors
local function GetAuraTrackingDispelBorderColors()
    if not AuraTrackingDispelBorderColors then
        AuraTrackingDispelBorderColors = {}
        for _, dispelType in ipairs(NSI.AuraTrackingCandidateDispelTypes) do
            AuraTrackingDispelBorderColors[dispelType] = AuraUtil.GetAuraBorderColor(dispelType)
        end
    end
    return AuraTrackingDispelBorderColors
end

local function HideAuraTrackingDispelRegions(regions)
    if not regions then return end
    if regions.dispelOverlay then regions.dispelOverlay:Hide() end
    if regions.customDispelBorder then
        for _, texture in pairs(regions.customDispelBorder) do texture:Hide() end
    end
    if regions.customDispelIcon then regions.customDispelIcon:Hide() end
    if regions.dispelSymbol then regions.dispelSymbol:Hide() end
end

local function HideAuraTrackingPreviewDispelRegions(frame)
    if not frame then return end
    if frame.DispelOverlay then frame.DispelOverlay:Hide() end
    if frame.CustomDispelBorder then
        for _, texture in pairs(frame.CustomDispelBorder) do texture:Hide() end
    end
    if frame.CustomDispelIcon then frame.CustomDispelIcon:Hide() end
end

local function GetAuraTrackingSpellIDMap(settings, settingsKey)
    local spellIDs = GetAuraTrackingSpellIDs(settings, settingsKey)
    if #spellIDs == 0 then return end

    local map = {}
    for _, spellID in ipairs(spellIDs) do
        map[spellID] = true
    end
    return map
end

local function BuildAuraTrackingCustomFilterString(settings)
    local filters = settings and settings.AuraFilters
    if type(filters) ~= "table" then return end

    local parts = {}
    for _, filter in ipairs(NSI.AuraTrackingFilterDefinitions) do
        local state = filters[filter.key]
        if state == nil then
            state = filters[filter.value]
        end
        if type(state) == "string" then
            state = strtrim(state)
            local lower = string.lower(state)
            if lower == "enabled" then
                state = "Enabled"
            elseif lower == "inverted" or lower == "negated" or lower == "inverse" then
                state = "Inverted"
            end
        end
        if state == "Enabled" or state == true then
            parts[#parts + 1] = filter.value
        elseif state == "Inverted" then
            parts[#parts + 1] = "!" .. filter.value
        end
    end

    if #parts == 0 then return end
    return table.concat(parts, "|")
end

local function BuildAuraTrackingCandidateFilters(settings)
    local configured = settings and settings.CandidateFilters
    local candidateFilters = {}

    if type(configured) == "table" then
        local spellIDs = ParseAuraTrackingSpellIDs(configured.ExcludeSpellIDs)
        if #spellIDs > 0 then
            candidateFilters.excludeSpellIDs = {}
            for _, spellID in ipairs(spellIDs) do
                candidateFilters.excludeSpellIDs[spellID] = true
            end
        end

        local dispelTypes = configured.DispelTypes
        if type(dispelTypes) == "table" then
            for _, dispelType in ipairs(NSI.AuraTrackingCandidateDispelTypes) do
                if dispelTypes[dispelType] == "Enabled" then
                    candidateFilters.includeDispelTypes = candidateFilters.includeDispelTypes or {}
                    candidateFilters.includeDispelTypes[dispelType] = true
                elseif dispelTypes[dispelType] == "Inverted" then
                    candidateFilters.excludeDispelTypes = candidateFilters.excludeDispelTypes or {}
                    candidateFilters.excludeDispelTypes[dispelType] = true
                end
            end
        end

        if type(configured.MaxDuration) == "number" then
            candidateFilters.maxDuration = configured.MaxDuration
        end

        if configured.ProcessedAuraType and configured.ProcessedAuraType ~= "Disabled" then
            candidateFilters.processedAuraType = AuraUtil.AuraUpdateChangedType[configured.ProcessedAuraType]
        end

        for _, filter in ipairs(NSI.AuraTrackingCandidateFilterDefinitions) do
            local state = configured[filter.key]
            if state == "Enabled" or state == true then
                candidateFilters[filter.key] = true
            elseif state == "Inverted" or state == false then
                candidateFilters[filter.key] = false
            end
        end
    end

    return candidateFilters
end

function NSI:GetAuraTrackingSpellIDList(settingsKey)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    return GetAuraTrackingSpellIDs(settings, settingsKey)
end

-- Accepts a single spell ID or a comma/space separated list of spell IDs and
-- merges any newly-valid ones into the entry's existing SpellIDs.
function NSI:AddAuraTrackingSpellIDs(settingsKey, value)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or self.AuraTrackingBossBuiltins[settings.builtin] then return end
    local newIDs = ParseAuraTrackingSpellIDs(value)
    if #newIDs == 0 then return end
    settings.SpellIDs = settings.SpellIDs or {}
    local seen = {}
    for _, id in ipairs(settings.SpellIDs) do seen[id] = true end
    for _, id in ipairs(newIDs) do
        if not seen[id] then
            settings.SpellIDs[#settings.SpellIDs + 1] = id
            seen[id] = true
        end
    end
    table.sort(settings.SpellIDs)
    settings.SpellIDsEdited = true
    self:UpdateAuraTrackingDisplay(settingsKey)
end

function NSI:RemoveAuraTrackingSpellID(settingsKey, spellID)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if settings and self.AuraTrackingBossBuiltins[settings.builtin] then return end
    if not settings or not settings.SpellIDs then return end
    spellID = tonumber(spellID)
    for i, id in ipairs(settings.SpellIDs) do
        if id == spellID then
            table.remove(settings.SpellIDs, i)
            break
        end
    end
    settings.SpellIDsEdited = true
    self:UpdateAuraTrackingDisplay(settingsKey)
end

function NSI:SetAuraTrackingPreviewSpellID(settingsKey, value)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or self.AuraTrackingBossBuiltins[settings.builtin] then return end
    settings.PreviewSpellID = tonumber(value) or nil
    self:RefreshAuraTrackingUI()
end

function NSI:SetAuraTrackingCustomName(settingsKey, value)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings then return end
    value = strtrim(tostring(value or ""))
    if value == self:GetAuraTrackingDisplayName(settings) then return end
    local oldName = settings.Name
    settings.Name = value ~= "" and value or nil
    if oldName and oldName ~= settings.Name then
        for index, entry in ipairs(self:IterateAuraTrackingEntries()) do
            if entry.settings.AttachTo == oldName then
                entry.settings.AttachTo = settings.Name or ""
            end
        end
    end
    self:InitAuraTracking()
    local previewKey = next(self.AuraTrackingPreviewRequests or {})
    if previewKey then self:PreviewAuraTracking(previewKey, true) end
    self:RefreshAuraTrackingUI()
end

function NSI:SetAuraTrackingAttachment(settingsKey, name)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings or settingsKey == "AuraMatrix" then return false end
    name = strtrim(name)
    if name ~= "" then
        local entriesByName = {}
        for index, entry in ipairs(self:IterateAuraTrackingEntries()) do
            local entryName = entry.settings.Name
            if entryName and entry.settingsKey ~= "AuraMatrix" then
                if entriesByName[entryName] == nil then
                    entriesByName[entryName] = entry.settings
                else
                    entriesByName[entryName] = false
                end
            end
        end
        local target = entriesByName[name]
        if not target then return false end
        local visited = {[settings] = true}
        while target do
            if visited[target] then return false end
            visited[target] = true
            target = entriesByName[target.AttachTo]
        end
    end
    settings.AttachTo = name
    return true
end

function NSI:GetAuraTrackingAttachmentGroups()
    local entries = self:IterateAuraTrackingEntries()
    local entriesByName, parents, children = {}, {}, {}
    local hasAttachments = false
    for index, entry in ipairs(entries) do
        local name = entry.settings.Name
        if name and entry.settingsKey ~= "AuraMatrix" then
            if entriesByName[name] == nil then
                entriesByName[name] = entry
            else
                entriesByName[name] = false
            end
        end
        if entry.settings.AttachTo and entry.settings.AttachTo ~= "" then hasAttachments = true end
    end
    if not hasAttachments then return {}, {} end
    for index, entry in ipairs(entries) do
        if entry.settingsKey ~= "AuraMatrix" then
            local parent = entriesByName[entry.settings.AttachTo]
            local definition = self.AuraTrackingBossBuiltins[entry.settings.builtin]
            local requireEnabled = definition and definition.attachToEnabledOnly
            if parent and (not requireEnabled or (entry.settings.enabled and parent.settings.enabled)) then
                parents[entry] = parent
                children[parent] = children[parent] or {}
                children[parent][#children[parent] + 1] = entry
            end
        end
    end
    local groups, groupsByRoot, groupsBySettings = {}, {}, {}
    for index, entry in ipairs(entries) do
        local root, visited = entry, {}
        while parents[root] and not visited[root] do
            visited[root] = true
            root = parents[root]
        end
        -- Imported settings can contain cycles; leave those displays independent.
        if not visited[root] and (parents[entry] or children[entry]) then
            local group = groupsByRoot[root]
            if not group then
                group = {settings = root.settings, entries = {}, states = {}}
                groupsByRoot[root] = group
                groups[#groups + 1] = group
            end
            groupsBySettings[entry.settings] = group
        end
    end
    local function AppendMembers(entry, group)
        group.entries[#group.entries + 1] = entry
        for index, child in ipairs(children[entry] or {}) do AppendMembers(child, group) end
    end
    for root, group in pairs(groupsByRoot) do
        AppendMembers(root, group)
    end
    return groups, groupsBySettings
end

function NSI:AddCustomAuraTracking(group)
    NSRT.AuraTrackingSettings.Custom = NSRT.AuraTrackingSettings.Custom or {}
    local index = #NSRT.AuraTrackingSettings.Custom + 1
    group = group and strtrim(tostring(group)) or ""
    if group == "" or group == NSI.AuraTrackingBuiltinGroup or group == NSI.AuraTrackingMatrixGroup then group = nil end
    NSRT.AuraTrackingSettings.Custom[index] = self:CreateAuraTrackingSettingsDefaults({
        Name = NSI:Loc("Custom Aura Tracking") .. " " .. index,
        xOffset = 0,
        yOffset = 0,
        HideTooltip = true,
        DispelBorderMode = "ColoredWithIcon",
        SpellIDsEdited = true,
        group = group,
    })
    if group then
        NSRT.AuraTrackingSettings.Groups = NSRT.AuraTrackingSettings.Groups or {}
        NSRT.AuraTrackingSettings.Groups[group] = NSRT.AuraTrackingSettings.Groups[group] or { collapsed = false }
    end
    local settingsKey = "Custom:" .. index
    NSRT.AuraTrackingSettings.UI = NSRT.AuraTrackingSettings.UI or {}
    NSRT.AuraTrackingSettings.UI.Selected = settingsKey
    self:RefreshAuraTrackingUI()
    return settingsKey
end

function NSI:StopAllAuraTrackingPreviews()
    self.AuraTrackingPreviewRequests = nil
    self.AuraTrackingPreviewDisplays = nil
    self.AuraTrackingPreviewLayouts = nil
    local previewKeys = {
        Player = true,
        Tank = true,
        External = true,
    }
    for index in ipairs((NSRT.AuraTrackingSettings and NSRT.AuraTrackingSettings.Custom) or {}) do
        previewKeys["Custom:" .. index] = true
    end
    for fieldName in pairs(self) do
        local suffix = fieldName:match("^IsAuraTracking(.+)Preview$")
        local customIndex = suffix and suffix:match("^Custom(%d+)$")
        if customIndex then
            previewKeys["Custom:" .. customIndex] = true
        end
    end

    for key in pairs(previewKeys) do
        local previewData = GetAuraTrackingPreviewData(key)
        local previewFlag = "IsAuraTracking" .. tostring(key):gsub(":", "") .. "Preview"
        self[previewFlag] = false
        StopAuraTrackingPreviewTimer(self, key)
        if previewData and self[previewData.frameKey] then
            self[previewData.frameKey]:Hide()
        end
        if previewData and self[previewData.iconKey] then
            for _, icon in ipairs(self[previewData.iconKey]) do
                icon:Hide()
            end
        end
        if previewData and previewData.secondFrameKey and self[previewData.secondFrameKey] then
            self[previewData.secondFrameKey]:Hide()
        end
        if previewData and previewData.secondIconKey and self[previewData.secondIconKey] then
            for _, icon in ipairs(self[previewData.secondIconKey]) do
                icon:Hide()
            end
        end
    end

    self.IsAuraTrackingAuraMatrixPreview = false
    self:PreviewAuraTracking("AuraMatrix", false)
end

function NSI:DeleteCustomAuraTracking(settingsKey)
    local customIndex = tonumber(tostring(settingsKey or ""):match("^Custom:(%d+)$"))
    if not customIndex or not NSRT.AuraTrackingSettings.Custom then return end
    local settings = NSRT.AuraTrackingSettings.Custom[customIndex]
    if settings and self.AuraTrackingBossBuiltins[settings.builtin] then return end
    self:StopAllAuraTrackingPreviews()
    table.remove(NSRT.AuraTrackingSettings.Custom, customIndex)
    NSRT.AuraTrackingSettings.UI = NSRT.AuraTrackingSettings.UI or {}
    NSRT.AuraTrackingSettings.UI.Selected = "Player"
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
end

local AuraTrackingBuiltinKeys = {
    Player = true,
    Tank = true,
    External = true,
    AuraMatrix = true,
}

local function NormalizeAuraTrackingImport(settings, builtinKey, groupName)
    if type(settings) ~= "table" then return end
    local data = CopyTable(settings)
    data.builtin = builtinKey or nil
    data.group = builtinKey and nil or groupName or data.group
    if builtinKey then
        for _, info in ipairs(NSI.AuraTrackingBuiltins) do
            if info.key == builtinKey then
                data.Name = data.Name or info.name
                break
            end
        end
    else
        data.Name = data.Name or "Imported Aura Tracking"
    end
    NSI:ApplyBuiltinAuraTrackingSettings(data)
    return NSI:CreateAuraTrackingSettingsDefaults(data)
end

function NSI:ExportAuraTrackingEntry(settingsKey)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if not settings then return "" end
    local builtinKey = AuraTrackingBuiltinKeys[settingsKey] and settingsKey
        or (self.AuraTrackingBossBuiltins[settings.builtin] and settings.builtin) or nil
    return self:EncodeExportData({
        type = "NSRT_AURA_TRACKING",
        version = 1,
        entries = {
            {
                builtin = builtinKey,
                settings = CopyTable(settings),
            },
        },
    }, "AuraTracking") or ""
end

function NSI:ExportAuraTrackingGroup(groupName)
    if not groupName then return "" end
    local entries = {}
    for _, item in ipairs(self:IterateAuraTrackingEntries()) do
        if item.group == groupName then
            entries[#entries + 1] = {
                builtin = item.builtin,
                settings = CopyTable(item.settings),
            }
        end
    end
    if #entries == 0 then return "" end
    return self:EncodeExportData({
        type = "NSRT_AURA_TRACKING",
        version = 1,
        group = groupName,
        entries = entries,
    }, "AuraTracking") or ""
end

function NSI:ImportAuraTrackingString(text)
    local payload = self:DecodeExportData(text, "AuraTracking")
    if not payload or payload.type ~= "NSRT_AURA_TRACKING" or type(payload.entries) ~= "table" then
        return false
    end

    NSRT.AuraTrackingSettings = NSRT.AuraTrackingSettings or {}
    local root = NSRT.AuraTrackingSettings
    root.Custom = root.Custom or {}
    root.Groups = root.Groups or {}

    self:StopAllAuraTrackingPreviews()

    local groupName = payload.group and strtrim(tostring(payload.group)) or nil
    if groupName == "" or groupName == NSI.AuraTrackingBuiltinGroup or groupName == NSI.AuraTrackingMatrixGroup then
        groupName = nil
    end

    local imported = 0
    for _, entry in ipairs(payload.entries) do
        local bossBuiltin = self.AuraTrackingBossBuiltins[entry.builtin]
        local builtinKey = (AuraTrackingBuiltinKeys[entry.builtin] or bossBuiltin) and entry.builtin or nil
        local settings = (not entry.builtin or builtinKey) and NormalizeAuraTrackingImport(entry.settings, builtinKey, groupName)
        if settings then
            if bossBuiltin then
                local existingIndex
                for index, current in ipairs(root.Custom) do
                    if current.builtin == builtinKey then existingIndex = index; break end
                end
                root.Custom[existingIndex or (#root.Custom + 1)] = settings
            elseif builtinKey then
                root[builtinKey] = settings
            else
                root.Custom[#root.Custom + 1] = settings
            end
            imported = imported + 1
        end
    end

    if imported == 0 then return false end
    if groupName then
        root.Groups[groupName] = root.Groups[groupName] or { collapsed = false }
    end
    self:InitAuraTracking()
    self:RefreshAuraTrackingUI()
    return true, imported
end

local function CreateAuraTrackingBorder(parent)
    local border = {
        top = parent:CreateTexture(nil, "OVERLAY"),
        bottom = parent:CreateTexture(nil, "OVERLAY"),
        left = parent:CreateTexture(nil, "OVERLAY"),
        right = parent:CreateTexture(nil, "OVERLAY"),
    }
    return border
end

local function IsAuraTrackingBorderFollowingSwipe(settings)
    return (settings.DisplayType or "Icon") == "Icon" and settings.BorderSwipeMode == "FollowSwipe"
end

local function UpdateAuraTrackingBorder(border, parent, size, color)
    if not border then return end
    size = size or 1
    color = color or {0, 0, 0, 1}
    local hidden = size <= 0
    for _, texture in pairs(border) do
        texture:ClearAllPoints()
        texture:SetColorTexture(unpack(color))
        texture:SetShown(not hidden)
    end
    if hidden then return end

    border.top:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    border.top:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    border.top:SetHeight(size)

    border.bottom:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    border.bottom:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    border.bottom:SetHeight(size)

    border.left:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    border.left:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    border.left:SetWidth(size)

    border.right:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    border.right:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    border.right:SetWidth(size)
end

local function UpdateAuraTrackingBorderLayer(frame, frameLevel, border, borderParent, size, color)
    frame:SetFrameLevel(frameLevel)
    if (size or 1) <= 0 then
        if border then
            for _, texture in pairs(border) do texture:Hide() end
        end
        return border, borderParent
    end
    if borderParent ~= frame then
        if border then
            for _, texture in pairs(border) do texture:Hide() end
        end
        border = CreateAuraTrackingBorder(frame)
    end
    UpdateAuraTrackingBorder(border, frame, size, color)
    return border, frame
end

local function AddAuraTrackingCustomDispelBorder(button, border)
    local options = {
        style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
        customDispelColorMap = GetAuraTrackingDispelBorderColors(),
        showWhenHarmful = true,
        showWhenHelpful = false,
    }
    for _, texture in pairs(border) do
        button:AddDispelTypeTexture(texture, options)
    end
end

local function PositionAuraTrackingUnitName(fontString, parent, settings)
    if not fontString then return end
    local position = settings.NamePosition or "TOP"
    local xOffset = settings.NameXOffset or 0
    local yOffset = settings.NameYOffset or 0

    fontString:ClearAllPoints()
    if position == "BOTTOM" then
        fontString:SetPoint("TOP", parent, "BOTTOM", xOffset, yOffset)
        fontString:SetJustifyH("CENTER")
    elseif position == "LEFT" then
        fontString:SetPoint("RIGHT", parent, "LEFT", xOffset, yOffset)
        fontString:SetJustifyH("RIGHT")
    elseif position == "RIGHT" then
        fontString:SetPoint("LEFT", parent, "RIGHT", xOffset, yOffset)
        fontString:SetJustifyH("LEFT")
    else
        fontString:SetPoint("BOTTOM", parent, "TOP", xOffset, yOffset)
        fontString:SetJustifyH("CENTER")
    end
    fontString:SetJustifyV("MIDDLE")
end

local AURA_TRACKING_FRAME_ANCHOR_PREFIX = "NSRT:AuraFrame:"

local function GetAuraTrackingNamedAnchor(self, frameName, excludedFrame)
    if type(frameName) ~= "string" or frameName:sub(1, #AURA_TRACKING_FRAME_ANCHOR_PREFIX) ~= AURA_TRACKING_FRAME_ANCHOR_PREFIX then
        return
    end

    local auraName = frameName:sub(#AURA_TRACKING_FRAME_ANCHOR_PREFIX + 1)
    if auraName == "" then return end

    local matrixSettings = NSRT.AuraTrackingSettings.AuraMatrix
    if matrixSettings.Name == auraName then
        if self.AuraMatrixAnchor and self.AuraMatrixAnchor ~= excludedFrame and matrixSettings.enabled then
            return self.AuraMatrixAnchor
        end
        return
    end

    for _, key in ipairs(self.AuraTrackingStateOrder or {}) do
        local state = self.AuraTrackingState and self.AuraTrackingState[key]
        if state and state.active and state.settings and state.settings.Name == auraName and state.anchorFrame and state.anchorFrame ~= excludedFrame then
            return state.anchorFrame
        end
    end
end

local function AuraTrackingNameExists(name)
    local settings = NSRT.AuraTrackingSettings
    if settings.Player and settings.Player.Name == name then return true end
    if settings.External and settings.External.Name == name then return true end
    if settings.Tank and settings.Tank.Name == name then return true end
    if settings.AuraMatrix and settings.AuraMatrix.Name == name then return true end
    for _, entry in ipairs(settings.Custom or {}) do
        if entry.Name == name then return true end
    end
end

local function GetAuraTrackingAnchorFrame(self, settings, fallback, excludedFrame)
    local frameName = settings and settings.CustomAnchorFrame
    local auraFrame = GetAuraTrackingNamedAnchor(self, frameName, excludedFrame)
    if auraFrame then return auraFrame end
    local frame = frameName and frameName ~= "" and _G[frameName]
    if type(frame) == "table" and frame.GetCenter and frame.IsShown then
        return frame
    end
    return fallback or UIParent
end

function NSI:IsValidAuraTrackingAnchorFrame(frameName)
    if not frameName or frameName == "" then return true end
    if frameName:sub(1, #AURA_TRACKING_FRAME_ANCHOR_PREFIX) == AURA_TRACKING_FRAME_ANCHOR_PREFIX then
        return AuraTrackingNameExists(frameName:sub(#AURA_TRACKING_FRAME_ANCHOR_PREFIX + 1))
    end
    local frame = _G[frameName]
    return type(frame) == "table" and frame.GetCenter and frame.IsShown
end

local function SetAuraTrackingPoint(frame, settings, fallback, matrixRow)
    frame:ClearAllPoints()
    if matrixRow then
        frame:SetParent(NSI.AuraMatrixAnchor)
        frame:SetPoint("TOPLEFT", NSI.AuraMatrixAnchor, "TOPLEFT", matrixRow.xOffset, matrixRow.yOffset)
    else
        local relativeFrame = GetAuraTrackingAnchorFrame(NSI, settings, fallback, frame)
        frame:SetPoint(settings.Anchor or "CENTER", relativeFrame or fallback, settings.relativeTo or "CENTER", settings.xOffset or 0, settings.yOffset or 0)
    end
end

-- Lightweight, position-only refresh of an active preview mover. Used while
-- live-scrubbing the X/Y-Offset sliders so the mover tracks every tick
-- without going through the full PreviewAuraTracking rebuild (which would
-- reset the preview icons' randomized durations/timer and cause flicker).
function NSI:RepositionAuraTrackingPreview(key)
    if key == "AuraMatrix" then
        self:UpdateAuraMatrixAnchor(self:GetAuraTrackingSettings(key))
        return
    end
    local previewData = GetAuraTrackingPreviewData(key)
    local settings = self:GetAuraTrackingSettings(key)
    if not previewData or not settings then return end
    local mover = self[previewData.frameKey]
    if not mover or not mover:IsShown() then return end
    SetAuraTrackingPoint(mover, settings, UIParent)
    self:LayoutAuraTrackingAttachmentPreviews()
end

local function GetPointCoordinate(frame, point)
    if not frame or not point then return end
    local left, right, top, bottom = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not left or not right or not top or not bottom then return end

    local x
    if point:find("LEFT", 1, true) then
        x = left
    elseif point:find("RIGHT", 1, true) then
        x = right
    else
        x = (left + right) / 2
    end

    local y
    if point:find("TOP", 1, true) then
        y = top
    elseif point:find("BOTTOM", 1, true) then
        y = bottom
    else
        y = (top + bottom) / 2
    end

    return x, y
end

local function SaveAuraTrackingFramePosition(self, frame, settings)
    if not frame or not settings then return end
    local relativeFrame = GetAuraTrackingAnchorFrame(self, settings, UIParent, frame)
    local point = settings.Anchor or "CENTER"
    local relativePoint = settings.relativeTo or "CENTER"
    local frameX, frameY = GetPointCoordinate(frame, point)
    local relativeX, relativeY = GetPointCoordinate(relativeFrame, relativePoint)
    if not frameX or not relativeX then
        self:SaveFramePosition(frame, settings)
        return
    end

    settings.Anchor = point
    settings.relativeTo = relativePoint
    settings.xOffset = Round(frameX - relativeX)
    settings.yOffset = Round(frameY - relativeY)
end

-- Fires the UI's live-refresh hook (if the Aura Tracking window has one
-- registered) so the Display tab's Anchor/X-Offset/Y-Offset controls reflect
-- a drag in progress instead of only updating after the mouse is released.
local function NotifyAuraTrackingPreviewDragged(self, settingsKey)
    if self._OnAuraTrackingPreviewDragged then
        self._OnAuraTrackingPreviewDragged(settingsKey)
    end
end

local function MakeAuraTrackingDraggable(self, frame, settings, enable, settingsKey)
    if not frame then return end
    if not enable then
        self:MakeDraggable(frame, settings, false)
        return
    end

    self:MakeDraggable(frame, nil, true)
    frame:SetFrameStrata(GetAuraTrackingFrameStrata(settings))
    if frame.dragBorder then
        frame.dragBorder:SetFrameStrata(GetAuraTrackingFrameStrata(settings))
    end
    frame:SetScript("OnDragStart", function(f)
        f:StartMoving()
        f._nsrtAuraTrackingDragElapsed = 0
        f._nsrtAuraTrackingUIElapsed = 0
        f:SetScript("OnUpdate", function(updateFrame, elapsed)
            updateFrame._nsrtAuraTrackingDragElapsed = (updateFrame._nsrtAuraTrackingDragElapsed or 0) + elapsed
            updateFrame._nsrtAuraTrackingUIElapsed = (updateFrame._nsrtAuraTrackingUIElapsed or 0) + elapsed
            if updateFrame._nsrtAuraTrackingDragElapsed >= 0.05 then
                updateFrame._nsrtAuraTrackingDragElapsed = 0
                SaveAuraTrackingFramePosition(self, updateFrame, settings)
            end
            -- Throttled slower than the position save itself so the Display
            -- tab isn't rebuilt from scratch 20x/sec while dragging.
            if updateFrame._nsrtAuraTrackingUIElapsed >= 0.15 then
                updateFrame._nsrtAuraTrackingUIElapsed = 0
                NotifyAuraTrackingPreviewDragged(self, settingsKey)
            end
        end)
    end)
    frame:SetScript("OnDragStop", function(f)
        f:SetScript("OnUpdate", nil)
        f._nsrtAuraTrackingDragElapsed = nil
        f._nsrtAuraTrackingUIElapsed = nil
        f:StopMovingOrSizing()
        SaveAuraTrackingFramePosition(self, f, settings)
        self.PendingAuraTrackingUpdate = true
        NotifyAuraTrackingPreviewDragged(self, settingsKey)
    end)
end

function NSI:LayoutAuraTrackingAttachmentPreviews()
    local groups = self:GetAuraTrackingAttachmentGroups()
    for groupIndex, group in ipairs(groups) do
        local previous
        local direction = group.settings.GrowDirection or "RIGHT"
        local spacing = group.settings.Spacing or 0
        for entryIndex, entry in ipairs(group.entries) do
            local settings = entry.settings
            local data = GetAuraTrackingPreviewData(entry.settingsKey)
            local movers = {self[data.frameKey], data.secondFrameKey and self[data.secondFrameKey]}
            for moverIndex, mover in ipairs(movers) do
                if mover:IsShown() then
                    local bounds = {minX = 0, maxX = 0, minY = 0, maxY = 0, mover = mover}
                    for iconIndex = 1, mover.AuraTrackingPreviewCount do
                        local x, y = GetAuraTrackingPreviewOffset(settings, direction, iconIndex, mover.AuraTrackingPreviewCount, group.settings)
                        bounds.minX, bounds.maxX = math.min(bounds.minX, x), math.max(bounds.maxX, x)
                        bounds.minY, bounds.maxY = math.min(bounds.minY, y), math.max(bounds.maxY, y)
                    end
                    bounds.minX, bounds.maxX = bounds.minX - settings.Width / 2, bounds.maxX + settings.Width / 2
                    bounds.minY, bounds.maxY = bounds.minY - settings.Height / 2, bounds.maxY + settings.Height / 2
                    mover:ClearAllPoints()
                    if not previous then
                        SetAuraTrackingPoint(mover, group.settings, UIParent)
                    else
                        local x, y = previous.minX - bounds.minX, previous.maxY - bounds.maxY
                        if direction == "LEFT" then
                            x = previous.minX - spacing - bounds.maxX
                        elseif direction == "UP" then
                            y = previous.maxY + spacing - bounds.minY
                        elseif direction == "DOWN" or direction == "CENTER_VERTICAL" then
                            y = previous.minY - spacing - bounds.maxY
                        else
                            x = previous.maxX + spacing - bounds.minX
                        end
                        mover:SetPoint("CENTER", previous.mover, "CENTER", x, y)
                        MakeAuraTrackingDraggable(self, mover, settings, false)
                    end
                    previous = bounds
                end
            end
        end
    end
end

local function GetAuraTrackingFontPath(self, settings)
    local fontName = settings.TextFont or "Expressway"
    if self.LSM then
        return self.LSM:Fetch("font", fontName, true) or [[Interface\Addons\NorthernSkyRaidTools\Media\Fonts\Expressway.TTF]]
    end
    return [[Interface\Addons\NorthernSkyRaidTools\Media\Fonts\Expressway.TTF]]
end

local function EnsureAuraTrackingFontString(owner, key)
    local overlay = owner.textOverlay or owner.TextOverlay
    if not overlay then
        overlay = CreateFrame("Frame", nil, owner)
        overlay:SetAllPoints(owner)
        owner.TextOverlay = overlay
    end
    if owner.GetFrameLevel then
        overlay:SetFrameLevel(owner:GetFrameLevel() + 3)
    end
    if not owner[key] then
        owner[key] = overlay:CreateFontString(nil, "OVERLAY")
    end
    return owner[key]
end

function NSI:UpdateAuraMatrixAnchor(settings)
    if not self.AuraMatrixAnchor then
        self.AuraMatrixAnchor = CreateFrame("Frame", nil, self.NSRTFrame)
    end
    local anchor = self.AuraMatrixAnchor
    local minX, maxX, minY, maxY = 0, 0, 0, 0
    local limit = GetAuraTrackingDisplayLimit(settings)
    for index = 1, limit do
        local xOffset, yOffset = GetAuraTrackingPreviewOffset(settings, settings.GrowDirection, index, limit)
        minX, maxX = math.min(minX, xOffset), math.max(maxX, xOffset)
        minY, maxY = math.min(minY, yOffset), math.max(maxY, yOffset)
    end
    local trackingWidth = maxX - minX + settings.Width
    local trackingHeight = maxY - minY + settings.Height
    -- Preserve the default 200px column and 30px row steps around the full icon layout.
    local columnSpacing = math.max(200, trackingWidth + 9)
    local rowSpacing = trackingHeight + math.max(10, settings.NameFontSize)
    anchor:SetSize((settings.DisableTargetTracking and 0 or columnSpacing) + trackingWidth, (#AuraMatrixFilters - 1) * rowSpacing + trackingHeight)
    SetAuraTrackingPoint(anchor, settings, UIParent)
    MakeAuraTrackingDraggable(self, anchor, settings, self.AuraMatrixPreviewActive, "AuraMatrix")
    anchor:SetFrameStrata(GetAuraTrackingFrameStrata(settings))
    for _, row in ipairs(AuraMatrixRows) do
        row.xOffset = (row.column - 1) * columnSpacing
        row.yOffset = -(row.index - 1) * rowSpacing
        local label = EnsureAuraTrackingFontString(anchor, row.key .. "Label")
        label:SetFont(GetAuraTrackingFontPath(self, settings), settings.NameFontSize, settings.TextFontFlags)
        label:ClearAllPoints()
        label:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", row.xOffset + settings.NameXOffset, row.yOffset + maxY + settings.NameYOffset)
        label:SetText(NSI:Loc(row.label))
    end
    self:RefreshAuraMatrixVisibility()
end

function NSI:RefreshAuraMatrixVisibility(refreshTargetAuras)
    local settings = NSRT.AuraTrackingSettings.AuraMatrix
    local matrixShown = settings.enabled and self:EvaluateAuraTrackingLoad(settings)
    local playerShown = matrixShown and not (self.AuraTrackingPlayerVehicleDisabled or UnitHasVehicleUI("player"))
    local targetShown = matrixShown and not settings.DisableTargetTracking
        and UnitCanAssist("player", "target", true, true)
    if self.AuraMatrixAnchor then
        self.AuraMatrixAnchor:SetShown(self.AuraMatrixPreviewActive or matrixShown)
    end
    for _, row in ipairs(AuraMatrixRows) do
        local shouldShow = playerShown
        if row.unit == "target" then shouldShow = targetShown end
        local state = self.AuraTrackingState and self.AuraTrackingState[row.key]
        if state then
            shouldShow = shouldShow and state.sourceSettings == settings
            state.container:SetEnabled(shouldShow)
            state.container:SetShown(shouldShow)
            state.anchorFrame:SetShown(shouldShow)
            -- Rows enabled during combat may not belong to the initializer's active refresh list yet.
            if refreshTargetAuras and row.unit == "target" and shouldShow and not state.active then
                state.container:UpdateAllAuras()
            end
        end
        local label = self.AuraMatrixAnchor and self.AuraMatrixAnchor[row.key .. "Label"]
        if label then
            if row.unit == "target" then
                label:SetShown(not settings.DisableTargetTracking and (self.AuraMatrixPreviewActive or shouldShow))
            else
                label:SetShown(self.AuraMatrixPreviewActive or matrixShown)
            end
        end
    end
end

function NSI:ConfigureAuraContainerCircle(container, anchor)
    local settings = NSRT.ReminderSettings.CircleSettings
    local size = settings.Size or 80
    local horizontalDirection = AnchorUtil.FlowDirection.Right
    local verticalDirection = AnchorUtil.FlowDirection.Down
    local layoutAxis = AnchorUtil.FlowLayoutAxis.Horizontal

    if settings.GrowDirection == "Left" then
        horizontalDirection = AnchorUtil.FlowDirection.Left
    elseif settings.GrowDirection == "Up" then
        verticalDirection = AnchorUtil.FlowDirection.Up
        layoutAxis = AnchorUtil.FlowLayoutAxis.Vertical
    elseif settings.GrowDirection == "Down" then
        layoutAxis = AnchorUtil.FlowLayoutAxis.Vertical
    end

    container:SetSize(size, size)
    container:ClearAllPoints()
    if settings.GrowDirection == "Up" then
        container:SetPoint("BOTTOM", anchor, "TOP", 0, 8)
    elseif settings.GrowDirection == "Down" then
        verticalDirection = AnchorUtil.FlowDirection.Down
        container:SetPoint("TOP", anchor, "BOTTOM", 0, -8)
    elseif settings.GrowDirection == "Right" then
        container:SetPoint("LEFT", anchor, "RIGHT", 8, 0)
    else
        horizontalDirection = AnchorUtil.FlowDirection.Left
        container:SetPoint("RIGHT", anchor, "LEFT", -8, 0)
    end

    container:SetFlowLayoutAxis(layoutAxis)
    container:SetFlowLayoutAnchorPoint("CENTER")
    container:SetFlowLayoutGrowthDirection(horizontalDirection, verticalDirection)
    container:SetFlowLayoutMaximumLineSize(size)
    return size
end

local auraCircleButtonRegions = {}

function NSI:ConfigureAuraContainerCircleButton(button, anchor, size, options)
    if self:Restricted() then return end

    options = options or {}
    local texture = options.texture
    if type(texture) ~= "string" then
        texture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_8px.png]]
    end
    local color = options.color or {1, 1, 1, 1}

    local regions = auraCircleButtonRegions[button]
    if not regions then
        regions = {}
        auraCircleButtonRegions[button] = regions
    end

    local circle = regions.circle
    if not circle then
        circle = button:CreateTexture(nil, "ARTWORK")
        regions.circle = circle
    end
    circle:SetAllPoints(button)
    circle:SetTexture(texture)
    circle:SetVertexColor(0, 0, 0, 0.85)
    circle:SetShown(NSRT.ReminderSettings.CircleSettings.showBackground == true)

    button:SetSize(size, size)
    button:ClearAllPoints()
    local settings = NSRT.ReminderSettings.CircleSettings
    if settings.GrowDirection == "Up" then
        button:SetPoint("BOTTOM", anchor, "TOP", 0, 8)
    elseif settings.GrowDirection == "Down" then
        button:SetPoint("TOP", anchor, "BOTTOM", 0, -8)
    elseif settings.GrowDirection == "Right" then
        button:SetPoint("LEFT", anchor, "RIGHT", 8, 0)
    else
        button:SetPoint("RIGHT", anchor, "LEFT", -8, 0)
    end
    if button.ClearApplicationCount then button:ClearApplicationCount() end
    if button.ClearDurationText then button:ClearDurationText() end
    if button.ClearDispelTypeTextures then button:ClearDispelTypeTextures() end
    if button.ClearDispelTypeText then button:ClearDispelTypeText() end
    if button.SetMouseMotionEnabled then button:SetMouseMotionEnabled(false) end

    local duration = regions.duration
    if not duration then
        duration = button:CreateFontString(nil, "OVERLAY")
        regions.duration = duration
    end
    self:PositionCircleText(duration, button, settings)
    duration:SetFont(self.LSM:Fetch("font", settings.Font), settings.FontSize, settings.FontFlags or "OUTLINE")
    duration:SetTextColor(unpack(settings.textColors))
    duration:Show()

    if button.SetDurationText then
        local formatter = regions.durationFormatter
        if not formatter then
            formatter = C_StringUtil.CreateNumericRuleFormatter()
            formatter:SetBreakpoints({
                {
                    threshold = 0,
                    step = 0.1,
                    rounding = Enum.NumericRuleFormatRounding.Up,
                    format = "%.1f",
                },
            })
            regions.durationFormatter = formatter
        end
        button:SetDurationText(duration, {textFormatter = formatter})
    end

    local cooldown = regions.cooldown
    if not cooldown then
        cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        regions.cooldown = cooldown
    end
    cooldown:SetAllPoints(button)
    cooldown:SetDrawBling(false)
    cooldown:SetDrawEdge(false)
    cooldown:SetHideCountdownNumbers(true)
    cooldown:SetReverse(false)
    regions.cooldownColor = color
    cooldown:SetSwipeTexture(texture)
    cooldown:SetSwipeColor(unpack(color))
    if button.SetDurationCooldown then button:SetDurationCooldown(cooldown) end
    return cooldown
end

function NSI:CreateAuraContainerCircle(containerKey, slotKey, alert, filter, candidateFilters)
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        C_AddOns.LoadAddOn("Blizzard_AuraContainer")
    end

    local container = self[containerKey]
    if not container then
        container = CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
        self[containerKey] = container
    end
    local anchorKey = containerKey .. "Anchor"
    local anchor = self[anchorKey]
    if not anchor then
        anchor = CreateFrame("Frame", nil, UIParent)
        self[anchorKey] = anchor
    end
    anchor:SetSize(self.CircleMover:GetSize())
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", self.CircleMover, "CENTER")
    anchor:Show()
    container:SetFrameStrata("HIGH")
    container:SetFrameLevel(10)

    local size = self:ConfigureAuraContainerCircle(container, anchor)
    container:SetUnit("player")

    local function initializeFrame(button)
        self:ConfigureAuraContainerCircleButton(button, anchor, size, {
            color = alert.CircleColor,
            texture = alert.CircleTexture,
        })
    end

    if not self[slotKey] then
        self[slotKey] = container:AddAuraSlot(slotKey, filter, {
            maxFrameCount = 1,
            candidateFilters = candidateFilters,
            initializeFrame = initializeFrame,
        })
    else
        container:SetAuraSlotFilterString(slotKey, filter)
        container:SetAuraSlotCandidateFilters(slotKey, candidateFilters)
        initializeFrame(self[slotKey])
    end

    return container
end

function NSI:UpdateAuraContainerCircle(containerKey, slotKey, alert, shown)
    local container = self[containerKey]
    if not container then return end

    container:SetShown(shown)
    container:SetEnabled(shown)
    if self:Restricted() then return end

    local anchor = self[containerKey .. "Anchor"]
    anchor:SetSize(self.CircleMover:GetSize())
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", self.CircleMover, "CENTER")
    anchor:Show()
    local size = self:ConfigureAuraContainerCircle(container, anchor)
    if self[slotKey] then
        self:ConfigureAuraContainerCircleButton(self[slotKey], anchor, size, {
            color = alert.CircleColor,
            texture = alert.CircleTexture,
        })
    end
end

function NSI:HideAuraContainerCircle(containerKey)
    local container = self[containerKey]
    if container then
        container:SetEnabled(false)
        container:Hide()
    end
end

local function ConfigureAuraTrackingTitle(self, frame, settings, titleText)
    if titleText then
        local title = EnsureAuraTrackingFontString(frame, "auraTrackingTitle")
        title:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 6)
        title:SetFont(GetAuraTrackingFontPath(self, settings), settings.AuraNameFontSize or 24, settings.TextFontFlags)
        title:SetTextColor(unpack(settings.AuraNameColor or {1, 1, 1, 1}))
        title:SetText(titleText)
        title:Show()
    elseif frame.auraTrackingTitle then
        frame.auraTrackingTitle:Hide()
    end
end

local function PositionAuraTrackingDuration(duration, parent, regions, settings, spellLabel, durationPrefix)
    duration:ClearAllPoints()
    local point = settings.DurationAnchorPoint or "CENTER"
    local inlineName = settings.DisplayType == "Text" or settings.DisplayType == "Bar"
    local label = inlineName and spellLabel and regions.auraName
    if durationPrefix then
        duration:SetPoint("CENTER", parent, "CENTER")
    elseif point == "LEFT" and label and label:IsShown() then
        duration:SetPoint("LEFT", label, "RIGHT", settings.DurationXOffset, settings.DurationYOffset)
    else
        duration:SetPoint(point, parent, point, settings.DurationXOffset, settings.DurationYOffset)
    end
end

local AuraTrackingOutsideNamePoints = {
    TOPLEFT = "BOTTOMLEFT", TOP = "BOTTOM", TOPRIGHT = "BOTTOMRIGHT",
    LEFT = "RIGHT", RIGHT = "LEFT",
    BOTTOMLEFT = "TOPLEFT", BOTTOM = "TOP", BOTTOMRIGHT = "TOPRIGHT",
}

function NSI:GetAuraTrackingNameAnchors(settings)
    local displayType = settings.DisplayType or "Icon"
    local anchor = settings.AuraNameAnchorPoint
    if displayType == "Icon" or displayType == "Circle" then
        anchor = anchor or "TOP"
        return anchor, AuraTrackingOutsideNamePoints[anchor] or anchor
    end
    anchor = anchor or (displayType == "Bar" and "LEFT" or "CENTER")
    return anchor, anchor
end

local function ConfigureAuraTrackingVisual(self, parent, regions, settings, width, height, spellLabel)
    local displayType = settings.DisplayType or "Icon"
    local showIcon = displayType == "Icon" or (displayType == "Bar" and settings.BarShowIcon ~= false)
    local iconWidth = showIcon and math.min(height, math.max(0, width - 1)) or 0
    regions.icon:ClearAllPoints()
    if displayType == "Bar" then
        regions.icon:SetSize(iconWidth, height)
        regions.icon:SetPoint(settings.BarIconPosition or "LEFT", parent, settings.BarIconPosition or "LEFT", 0, 0)
    else
        regions.icon:SetAllPoints(parent)
    end
    regions.icon:SetShown(showIcon)

    if displayType == "Bar" then
        if not regions.bar then
            regions.bar = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")
            regions.bar:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8"})
        end
        regions.bar:SetFrameLevel(parent:GetFrameLevel())
        regions.bar:ClearAllPoints()
        regions.bar:SetPoint("TOPLEFT", parent, "TOPLEFT", settings.BarIconPosition ~= "RIGHT" and iconWidth or 0, 0)
        regions.bar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", settings.BarIconPosition == "RIGHT" and -iconWidth or 0, 0)
        regions.bar:SetStatusBarTexture(self.LSM:Fetch("statusbar", settings.BarTexture or "Atrocity"))
        regions.bar:SetStatusBarColor(unpack(settings.BarColor or {1, 0, 0, 1}))
        regions.bar:SetBackdropColor(unpack(settings.BarBackgroundColor or {0, 0, 0, 0.8}))
        regions.bar:Show()
    elseif regions.bar then
        regions.bar:Hide()
    end

    if displayType == "Circle" then
        if not regions.circle then regions.circle = parent:CreateTexture(nil, "BACKGROUND") end
        regions.circle:SetAllPoints(parent)
        regions.circle:SetTexture(settings.CircleTexture or [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_8px.png]])
        regions.circle:SetVertexColor(0, 0, 0, 0.85)
        regions.circle:SetShown(settings.ShowBackgroundRing == true or not settings.EnableCooldownSwipe)
    elseif regions.circle then
        regions.circle:Hide()
    end

    local useSwipe = (displayType == "Icon" or displayType == "Circle") and settings.EnableCooldownSwipe
    if regions.cooldown then regions.cooldown:Hide() end
    if useSwipe then
        local cooldownKey = displayType == "Circle" and "circleCooldown" or "iconCooldown"
        if not regions[cooldownKey] then
            local cooldown = CreateFrame("Cooldown", nil, parent, "CooldownFrameTemplate")
            cooldown:SetDrawEdge(false)
            cooldown:SetDrawBling(false)
            cooldown:SetHideCountdownNumbers(true)
            regions[cooldownKey] = cooldown
        end
        regions.cooldown = regions[cooldownKey]
        regions.cooldown:ClearAllPoints()
        regions.cooldown:SetAllPoints(parent)
        regions.cooldown:SetFrameLevel(parent:GetFrameLevel() + (IsAuraTrackingBorderFollowingSwipe(settings) and 2 or 1))
        regions.cooldown:SetReverse(settings.InverseCooldownSwipe)
        if displayType == "Circle" then
            regions.cooldown:SetSwipeTexture(settings.CircleTexture or [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_8px.png]])
            regions.cooldown:SetSwipeColor(unpack(settings.RingColor or {1, 1, 1, 1}))
        end
        regions.cooldown:Show()
    end
    if displayType == "Circle" and not settings.EnableCooldownSwipe then
        regions.circle:SetVertexColor(unpack(settings.RingColor or {1, 1, 1, 1}))
    end

    if settings.AuraNameEnabled then
        local auraName = EnsureAuraTrackingFontString(regions, "auraName")
        local anchor, textPoint = self:GetAuraTrackingNameAnchors(settings)
        auraName:ClearAllPoints()
        auraName:SetPoint(textPoint, displayType == "Bar" and regions.bar or parent, anchor, settings.AuraNameXOffset or 0, settings.AuraNameYOffset or 0)
        auraName:SetFont(GetAuraTrackingFontPath(self, settings), settings.AuraNameFontSize or 24, settings.TextFontFlags)
        auraName:SetTextColor(unpack(settings.AuraNameColor or {1, 1, 1, 1}))
        if spellLabel then
            local inlineDuration = not settings.HideDurationText and (displayType == "Text" or displayType == "Bar")
            auraName:SetText(inlineDuration and spellLabel .. " -" or spellLabel)
        end
        auraName:Show()
    elseif regions.auraName then
        regions.auraName:Hide()
    end

    local durationPrefix
    local primaryText = settings.CustomTexts and settings.CustomTexts[1]
    if displayType == "Circle" and not settings.HideDurationText
        and primaryText and primaryText.Enabled and primaryText.Text and primaryText.Text ~= "" then
        durationPrefix = primaryText.Text:gsub(" %-%s*$", "") .. " - "
    end
    for index = 1, 2 do
        local textSettings = settings.CustomTexts and settings.CustomTexts[index]
        local textKey = "customText" .. index
        if textSettings and textSettings.Enabled and (index ~= 1 or not durationPrefix) then
            local text = EnsureAuraTrackingFontString(regions, textKey)
            text:ClearAllPoints()
            text:SetPoint(textSettings.Anchor or "CENTER", displayType == "Bar" and regions.bar or parent, textSettings.relativeTo or "CENTER", textSettings.XOffset or 0, textSettings.YOffset or 0)
            text:SetFont(self.LSM:Fetch("font", textSettings.Font or settings.TextFont), textSettings.FontSize or 24, textSettings.FontFlags or settings.TextFontFlags)
            text:SetTextColor(unpack(textSettings.Color or {1, 1, 1, 1}))
            text:SetText(textSettings.Text or "")
            text:Show()
        elseif regions[textKey] then
            regions[textKey]:Hide()
        end
    end
    return showIcon, useSwipe, durationPrefix
end

local function ConfigureAuraTrackingButton(self, state, button, width, height, settings, unit, key, spellID)
    button:ClearIcon()
    button:ClearSpellName()
    button:ClearDurationBar()
    button:ClearDurationCooldown()
    state.buttonRegions = state.buttonRegions or {}
    local durationColor = settings.DurationColor or {1, 1, 0.25, 1}
    local fontPath = GetAuraTrackingFontPath(self, settings)
    local buttonLevel = button:GetFrameLevel()

    if not state.buttonRegions[button] then
        local regions = {}

        regions.icon = button:CreateTexture(nil, "ARTWORK")
        regions.icon:SetAllPoints(button)

        regions.textOverlay = CreateFrame("Frame", nil, button)
        regions.textOverlay:SetAllPoints(button)
        regions.textOverlay:SetFrameLevel(buttonLevel + 3)

        state.buttonRegions[button] = regions
    end

    local regions = state.buttonRegions[button]
    regions.spellID = spellID or regions.spellID
    local spellLabels = state.definition and state.definition.spellLabels
    local spellLabel = spellLabels and spellLabels[regions.spellID]
    local displayType = settings.DisplayType or "Icon"
    button:SetSize(width, height)
    local zoom = ((settings.Zoom or 0) * 0.25) / 100
    regions.icon:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)
    regions.textOverlay:SetFrameLevel(buttonLevel + 3)
    if not regions.borderOverlay then
        regions.borderOverlay = CreateFrame("Frame", nil, button)
        regions.borderOverlay:SetAllPoints(button)
        regions.borderOverlay:EnableMouse(false)
    end
    local followSwipe = IsAuraTrackingBorderFollowingSwipe(settings)
    local borderLevel = buttonLevel + (followSwipe and 0 or 2)
    regions.border, regions.borderParent = UpdateAuraTrackingBorderLayer(
        regions.borderOverlay, borderLevel, regions.border, regions.borderParent,
        (displayType == "Icon" or displayType == "Bar") and settings.BorderSize or 0, settings.BorderColor
    )

    if displayType == "Icon" and AuraTrackingWantsDispelBorder(settings, key) then
        if not regions.dispelOverlay then
            regions.dispelOverlay = CreateFrame("Frame", nil, button)
            regions.dispelOverlay:SetAllPoints(regions.icon)
        end
        regions.dispelOverlay:SetFrameLevel(buttonLevel + (followSwipe and 1 or 3))
        regions.dispelOverlay:ClearAllPoints()
        regions.dispelOverlay:SetAllPoints(regions.icon)
        regions.dispelOverlay:Show()
        button:ClearDispelTypeTextures()
        if AuraTrackingUsesCustomDispelBorder(settings) then
            if not regions.customDispelBorder then
                regions.customDispelBorder = CreateAuraTrackingBorder(regions.dispelOverlay)
            end
            local customBorderSize = settings.DispelBorderSize
            UpdateAuraTrackingBorder(regions.customDispelBorder, regions.dispelOverlay, customBorderSize, {1, 1, 1, 1})
            if customBorderSize > 0 then
                AddAuraTrackingCustomDispelBorder(button, regions.customDispelBorder)
            end
        elseif regions.customDispelBorder then
            for _, texture in pairs(regions.customDispelBorder) do texture:Hide() end
        end
        if AuraTrackingUsesCustomDispelIcon(settings) then
            if not regions.dispelIconOverlay then
                regions.dispelIconOverlay = CreateFrame("Frame", nil, button)
                regions.dispelIconOverlay:SetAllPoints(regions.icon)
            end
            regions.dispelIconOverlay:SetFrameLevel(buttonLevel + (followSwipe and 3 or 4))
            if not regions.customDispelIcon then
                regions.customDispelIcon = regions.dispelIconOverlay:CreateTexture(nil, "OVERLAY")
            end
            local iconSize = math.min(width, height) * 0.35
            regions.customDispelIcon:ClearAllPoints()
            regions.customDispelIcon:SetPoint("TOPRIGHT", regions.dispelIconOverlay, "TOPRIGHT", -2, -2)
            regions.customDispelIcon:SetSize(iconSize, iconSize)
            button:AddDispelTypeTexture(regions.customDispelIcon, {
                style = Enum.CustomAuraButtonDispelTypeTextureStyle.Icon,
                showWhenHarmful = true,
                showWhenHelpful = false,
            })
        elseif regions.customDispelIcon then
            regions.customDispelIcon:Hide()
        end
        if not regions.dispelSymbol then
            regions.dispelSymbol = regions.textOverlay:CreateFontString(nil, "OVERLAY")
            regions.dispelSymbol:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
            regions.dispelSymbol:SetTextColor(1, 1, 1, 1)
        end
        regions.dispelSymbol:SetFont(fontPath, settings.StackFontSize, settings.TextFontFlags)
        button:SetDispelTypeText(regions.dispelSymbol, {
            showWhenHarmful = true,
            showWhenHelpful = false,
        })
    else
        HideAuraTrackingDispelRegions(regions)
        button:ClearDispelTypeTextures()
        if regions.dispelSymbol then
            regions.dispelSymbol:Hide()
        end
        button:ClearDispelTypeText()
    end

    local showIcon, useSwipe, durationPrefix = ConfigureAuraTrackingVisual(self, button, regions, settings, width, height, spellLabel)
    if settings.HideStackText then
        button:ClearApplicationCount()
        if regions.count then
            regions.count:SetText("")
            regions.count:Hide()
        end
    else
        local count = EnsureAuraTrackingFontString(regions, "count")
        count:ClearAllPoints()
        local stackAnchorPoint = settings.StackAnchorPoint or "BOTTOMRIGHT"
        count:SetPoint(stackAnchorPoint, displayType == "Bar" and regions.bar or button, stackAnchorPoint, settings.StackXOffset, settings.StackYOffset)
        count:SetFont(fontPath, settings.StackFontSize, settings.TextFontFlags)
        count:SetTextColor(unpack(settings.StackColor))
        count:Show()
        button:SetApplicationCount(count, {})
    end

    if settings.HideDurationText then
        button:ClearDurationText()
        if regions.duration then
            regions.duration:SetText("")
            regions.duration:Hide()
        end
    else
        local duration = EnsureAuraTrackingFontString(regions, "duration")
        PositionAuraTrackingDuration(duration, button, regions, settings, spellLabel, durationPrefix)
        duration:SetFont(fontPath, settings.DurationFontSize, settings.TextFontFlags)
        duration:SetTextColor(unpack(durationColor))
        duration:Show()
        button:SetDurationText(duration, {
            textFormatter = GetAuraTrackingDurationFormatter(settings, durationPrefix),
            textColor = GetAuraTrackingDurationTextColor(settings),
        })
    end
    local isCustom = tostring(key):match("^Custom") and true or false
    local isGroupUnitTracking = isCustom and self:IsAuraTrackingGroupUnitInput(settings.Unit)
    if key == "External" or isCustom then
        if settings.NameEnabled and not isGroupUnitTracking then
            local casterName = EnsureAuraTrackingFontString(regions, "casterName")
            PositionAuraTrackingUnitName(casterName, button, settings)
            casterName:SetFont(fontPath, settings.NameFontSize or settings.StackFontSize, settings.TextFontFlags)
            button:SetCasterName(casterName, {useClassColors = true})
        elseif regions.casterName then
            button:ClearCasterName()
            regions.casterName:Hide()
        end
    end
    local isCotankTracking = settings.Unit and string.lower(strtrim(settings.Unit)) == "cotank"
    local showUnitName = (tostring(key or ""):match("^Tank") or isCotankTracking) and settings.NameEnabled
        or isGroupUnitTracking and settings.UnitNameEnabled
    if showUnitName then
        local unitName = EnsureAuraTrackingFontString(regions, "unitName")
        PositionAuraTrackingUnitName(unitName, button, settings)
        unitName:SetFont(fontPath, settings.NameFontSize or settings.StackFontSize, settings.TextFontFlags)
        local nameLength = (tostring(key):match("^Tank") or isCotankTracking) and (settings.NameLength or 12) or nil
        unitName:SetText(NSAPI:Shorten(unit, nameLength, false, "GlobalNickNames") or "")
        unitName:Show()
    elseif regions.unitName then
        regions.unitName:SetText("")
        regions.unitName:Hide()
    end

    button:SetMouseMotionEnabled(not settings.HideTooltip)
    if showIcon then
        button:SetIcon(regions.icon)
    end
    if displayType == "Bar" then
        button:SetDurationBar(regions.bar, {
            direction = settings.BarInvertFill and Enum.StatusBarTimerDirection.ElapsedTime or Enum.StatusBarTimerDirection.RemainingTime,
        })
    end
    if not spellLabel and settings.AuraNameEnabled then
        button:SetSpellName(regions.auraName)
    end
    if useSwipe then
        button:SetDurationCooldown(regions.cooldown)
    end
    return button
end

local function QueueAuraTrackingButtonRefresh(self, state)
    local buttons = {}
    for button in pairs(state.buttonRegions) do
        buttons[#buttons + 1] = button
    end
    state.buttonSettingsDirty = nil
    if #buttons == 0 then return end

    if not AuraTrackingButtonRefreshFrame then
        AuraTrackingButtonRefreshFrame = CreateFrame("Frame")
        AuraTrackingButtonRefreshFrame.pending = {}
        AuraTrackingButtonRefreshFrame:SetScript("OnUpdate", function(frame)
            if self:Restricted() or self.IsBuilding then return end
            -- Share the batch limit across all containers so Matrix rows cannot multiply the work per frame.
            local remaining = 5
            while #frame.pending > 0 and remaining > 0 do
                local refresh = frame.pending[1]
                local refreshState = refresh.state
                if refreshState.active then
                    local button = refresh.buttons[refresh.nextIndex]
                    ConfigureAuraTrackingButton(self, refreshState, button, refreshState.width, refreshState.height, refreshState.settings, refreshState.unit, refreshState.key)
                    refresh.nextIndex = refresh.nextIndex + 1
                    remaining = remaining - 1
                else
                    refreshState.buttonSettingsDirty = true
                    refreshState.appliedButtonSettings = nil
                end
                if not refreshState.active or refresh.nextIndex > #refresh.buttons then
                    refreshState.buttonRefresh = nil
                    table.remove(frame.pending, 1)
                end
            end
            if #frame.pending == 0 then frame:Hide() end
        end)
    end

    local refresh = state.buttonRefresh
    if not refresh then
        refresh = { state = state }
        state.buttonRefresh = refresh
        AuraTrackingButtonRefreshFrame.pending[#AuraTrackingButtonRefreshFrame.pending + 1] = refresh
    end
    -- Restart pending work after another display edit, using the latest settings for every button.
    refresh.buttons = buttons
    refresh.nextIndex = 1
    AuraTrackingButtonRefreshFrame:Show()
end

local function ConfigureDebuffOverviewButton(self, state, button, unit)
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local width = settings.Width
    local height = state.height or settings.Height
    local buttonWidth = width + height
    local fontPath = self.LSM:Fetch("font", settings.Font)
    local buttonLevel = button:GetFrameLevel()

    if not state.buttonRegions[button] then
        local regions = {}
        regions.bar = CreateFrame("StatusBar", nil, button, "BackdropTemplate")
        regions.bar:SetFrameLevel(buttonLevel)
        regions.bar:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8"})
        regions.background = button:CreateTexture(nil, "BACKGROUND")
        regions.icon = button:CreateTexture(nil, "ARTWORK")
        regions.icon:SetSize(height, height)
        button:SetIcon(regions.icon)

        regions.border = CreateFrame("Frame", nil, button, "BackdropTemplate")
        regions.border:SetAllPoints(button)
        regions.border:SetFrameLevel(buttonLevel + 1)
        regions.border:SetBackdrop({
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })

        regions.textLayer = CreateFrame("Frame", nil, button)
        regions.textLayer:SetAllPoints(button)
        regions.textLayer:SetFrameLevel(buttonLevel + 2)
        regions.name = regions.textLayer:CreateFontString(nil, "OVERLAY")
        regions.duration = regions.textLayer:CreateFontString(nil, "OVERLAY")
        state.buttonRegions[button] = regions
    end

    local regions = state.buttonRegions[button]
    button:SetSize(buttonWidth, height)
    regions.bar:SetFrameLevel(button:GetFrameLevel())
    regions.border:SetFrameLevel(button:GetFrameLevel() + 1)
    regions.textLayer:SetFrameLevel(button:GetFrameLevel() + 2)
    regions.bar:SetSize(width, height)
    regions.bar:ClearAllPoints()
    regions.icon:ClearAllPoints()
    if settings.IconPosition == "Right" then
        regions.bar:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
        regions.icon:SetPoint("RIGHT", button, "RIGHT", 0, 0)
    else
        regions.bar:SetPoint("TOPLEFT", button, "TOPLEFT", height, 0)
        regions.icon:SetPoint("LEFT", button, "LEFT", 0, 0)
    end
    local barTexture = self.LSM:Fetch("statusbar", settings.Texture)
    regions.bar:SetStatusBarTexture(barTexture)
    regions.bar:SetStatusBarColor(unpack(state.barColors or settings.barColors))
    if state.useBarColorAsBackground then
        regions.background:SetAllPoints(regions.bar)
        regions.background:SetTexture(barTexture)
        regions.background:SetVertexColor(unpack(state.backgroundColors or settings.barColors))
        regions.background:Show()
    else
        regions.background:Hide()
    end
    local backgroundColors = state.backgroundColors or settings.backgroundColors
    regions.bar:SetBackdropColor(unpack(backgroundColors))
    regions.border:SetBackdropBorderColor(unpack(settings.borderColors))
    regions.textLayer:SetFrameLevel(button:GetFrameLevel() + 2)

    regions.name:ClearAllPoints()
    regions.name:SetPoint("LEFT", regions.bar, "LEFT", settings.xTextOffset, settings.yTextOffset)
    regions.name:SetFont(fontPath, settings.FontSize, settings.FontFlags)
    regions.name:SetTextColor(unpack(settings.textColors))
    regions.name:SetText(state.displayName)
    regions.name:Show()

    regions.duration:ClearAllPoints()
    regions.duration:SetPoint("RIGHT", regions.bar, "RIGHT", settings.xTimer, settings.yTimer)
    regions.duration:SetTextColor(unpack(settings.textColors))
    if state.useApplicationBar then
        regions.duration:SetFont(fontPath, settings.TimerFontSize, settings.FontFlags)
        regions.duration:Show()
        button:ClearDurationText()
        button:ClearDurationBar()
        button:SetApplicationCount(regions.duration, {})
        button:SetApplicationBar(regions.bar, {maxApplications = state.maxApplications})
    else
        regions.duration:SetFont(fontPath, settings.TimerFontSize, settings.FontFlags)
        regions.duration:Show()
        button:ClearApplicationCount()
        button:ClearApplicationBar()
        button:SetDurationText(regions.duration, {
            textFormatter = GetAuraTrackingDurationFormatter(settings),
            textColor = GetAuraTrackingDurationTextColor(settings),
        })
        button:SetDurationBar(regions.bar, {
            direction = state.invertFill and Enum.StatusBarTimerDirection.ElapsedTime or Enum.StatusBarTimerDirection.RemainingTime,
        })
    end
    button:SetMouseMotionEnabled(false)
end

local function EnsureDebuffOverviewBaseRow(self, state)
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local container = state.container
    local row = state.baseRow
    if not row then
        row = CreateFrame("Frame", nil, container:GetParent())
        row:SetFrameStrata(container:GetFrameStrata())
        row:SetFrameLevel(math.max(container:GetFrameLevel() - 1, 0))
        row.Background = row:CreateTexture(nil, "BACKGROUND")
        row.Background:SetAllPoints(row)
        row.Background:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.Border = {}
        row.Border.top = row:CreateTexture(nil, "OVERLAY")
        row.Border.top:SetPoint("TOPLEFT", row, "TOPLEFT")
        row.Border.top:SetPoint("TOPRIGHT", row, "TOPRIGHT")
        row.Border.top:SetHeight(1)
        row.Border.bottom = row:CreateTexture(nil, "OVERLAY")
        row.Border.bottom:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT")
        row.Border.bottom:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT")
        row.Border.bottom:SetHeight(1)
        row.Border.left = row:CreateTexture(nil, "OVERLAY")
        row.Border.left:SetPoint("TOPLEFT", row, "TOPLEFT")
        row.Border.left:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT")
        row.Border.left:SetWidth(1)
        row.Border.right = row:CreateTexture(nil, "OVERLAY")
        row.Border.right:SetPoint("TOPRIGHT", row, "TOPRIGHT")
        row.Border.right:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT")
        row.Border.right:SetWidth(1)
        row.Border.top:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.Border.bottom:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.Border.left:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.Border.right:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.Name = row:CreateFontString(nil, "OVERLAY")
        row:Hide()
        state.baseRow = row
    end
    local height = state.height or settings.Height
    local barOffset = settings.IconPosition == "Right" and 0 or height
    row:SetSize(settings.Width + height, height)
    row.Background:SetVertexColor(unpack(state.inactiveColors or state.backgroundColors or settings.backgroundColors))
    local borderColor = settings.borderColors
    for _, border in pairs(row.Border) do
        border:SetVertexColor(unpack(borderColor))
    end
    row.Name:ClearAllPoints()
    row.Name:SetPoint("LEFT", row, "LEFT", barOffset + settings.xTextOffset, settings.yTextOffset)
    row.Name:SetFont(self.LSM:Fetch("font", settings.Font), settings.FontSize, settings.FontFlags)
    row.Name:SetTextColor(unpack(settings.textColors))
    row.Name:SetText(state.displayName)
    return row
end

-- NSI.spectable: tank, melee, range, healer
local function GetDebuffOverviewRolePriority(self, unit)
    local specID = self:GetSpecs(unit)
    return specID and self.spectable[specID] or 100
end

local function GetDebuffOverviewFlow(settings)
    local growDirection = settings.GrowDirection or "Up"
    local flowHorizontal = AnchorUtil.FlowDirection.Right
    local flowVertical = AnchorUtil.FlowDirection.Down
    local flowAxis = AnchorUtil.FlowLayoutAxis.Horizontal
    local flowAnchor = "TOPLEFT"
    if growDirection == "Up" then
        flowAxis = AnchorUtil.FlowLayoutAxis.Vertical
        flowVertical = AnchorUtil.FlowDirection.Up
        flowAnchor = "BOTTOMLEFT"
    elseif growDirection == "Down" then
        flowAxis = AnchorUtil.FlowLayoutAxis.Vertical
    elseif growDirection == "Left" then
        flowHorizontal = AnchorUtil.FlowDirection.Left
        flowAnchor = "TOPRIGHT"
    end
    return growDirection, flowAxis, flowAnchor, flowHorizontal, flowVertical
end

-- overrides.subgroups is an array of raid subgroup numbers ({1, 2, 3, 4}); nil means all subgroups, an empty array means none
local function BuildDebuffOverviewSubgroupFilter(subgroups)
    if type(subgroups) ~= "table" then return nil end
    local filter = {}
    for _, subgroup in ipairs(subgroups) do
        local index = tonumber(subgroup)
        if index then filter[index] = true end
    end
    return filter
end

local function AnchorDebuffOverviewRow(frame, growDirection, previous, anchor, spacing, xOffset, yOffset)
    frame:ClearAllPoints()
    if previous then
        if growDirection == "Up" then
            frame:SetPoint("BOTTOMLEFT", previous, "TOPLEFT", 0, spacing)
        elseif growDirection == "Down" then
            frame:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -spacing)
        elseif growDirection == "Left" then
            frame:SetPoint("TOPRIGHT", previous, "TOPLEFT", -spacing, 0)
        else
            frame:SetPoint("TOPLEFT", previous, "TOPRIGHT", spacing, 0)
        end
    elseif growDirection == "Up" then
        frame:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", xOffset, 8)
    elseif growDirection == "Down" then
        frame:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", xOffset, -8)
    elseif growDirection == "Left" then
        frame:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -8, yOffset)
    else
        frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, yOffset)
    end
end

local function DebuffOverviewUnitMatchesSet(state)
    if not UnitIsVisible(state.unit) then return false end
    if not state.subgroups then return true end
    local subgroup = select(3, GetRaidRosterInfo(state.raidIndex))
    return (subgroup and state.subgroups[subgroup]) == true
end

function NSI:LayoutDebuffOverviewSets()
    local sets = self.DebuffOverviewContainerSetsByName
    local anchor = self.DebuffOverviewMover
    if not sets or not anchor then return end
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local growDirection, _, flowAnchor = GetDebuffOverviewFlow(settings)
    local vertical = growDirection == "Up" or growDirection == "Down"
    local spacing = settings.Spacing or 0
    local shownSets = self.DebuffOverviewShownSets or {}
    local setOffset = 0

    for _, containerName in ipairs(self.DebuffOverviewContainerOrder or {}) do
        local states = sets[containerName]
        if states and states[1] then
            local setShown = shownSets[containerName]
            local sortByRole = states[1].sortByRole
            local height = states[1].height or settings.Height
            local ordered = {}
            for _, state in ipairs(states) do
                local visible = setShown and DebuffOverviewUnitMatchesSet(state)
                state.visible = visible
                if visible then
                    state.sortPriority = sortByRole and GetDebuffOverviewRolePriority(self, state.unit) or state.raidIndex
                    ordered[#ordered + 1] = state
                end
            end
            table.sort(ordered, function(a, b)
                if a.sortPriority == b.sortPriority then return a.raidIndex < b.raidIndex end
                return a.sortPriority < b.sortPriority
            end)

            local iconOffset = settings.IconPosition == "Right" and 0 or -height
            local xOffset = vertical and setOffset + iconOffset or 0
            local yOffset = vertical and 0 or -setOffset
            local previousContainer, previousRow
            for _, state in ipairs(ordered) do
                local container, row = state.container, state.baseRow
                if state.showInactive and row then
                    AnchorDebuffOverviewRow(row, growDirection, previousRow, anchor, spacing, xOffset, yOffset)
                    row:Show()
                    previousRow = row
                    container:ClearAllPoints()
                    container:SetPoint(flowAnchor, row, flowAnchor)
                else
                    AnchorDebuffOverviewRow(container, growDirection, previousContainer, anchor, spacing, xOffset, yOffset)
                    previousContainer = container
                    if row then row:Hide() end
                end
                container:SetShown(true)
                container:SetEnabled(true)
            end
            for _, state in ipairs(states) do
                if not state.visible then
                    state.container:SetShown(false)
                    state.container:SetEnabled(false)
                    if state.baseRow then state.baseRow:Hide() end
                end
            end
            if #ordered > 0 then
                setOffset = setOffset + (vertical and (settings.Width + height + spacing) or (height + spacing))
            end
        end
    end
end

function NSI:CreateDebuffOverviewContainers(regularFilter, candidateFilters, containersPerUnit, maxFrameCount, containerName, invertFill, useBarColorAsBackground, useApplicationBar, maxApplications, overrides, sortByDuration)
    containerName = containerName or "Default"
    self.DebuffOverviewContainerSetsByName = self.DebuffOverviewContainerSetsByName or {}
    self.DebuffOverviewContainerOrder = self.DebuffOverviewContainerOrder or {}
    local existingSet = self.DebuffOverviewContainerSetsByName[containerName]
    if existingSet then
        if useApplicationBar ~= nil or maxApplications ~= nil or overrides or sortByDuration ~= nil then
            for _, state in ipairs(existingSet) do
                if useApplicationBar ~= nil then state.useApplicationBar = useApplicationBar == true end
                state.maxApplications = maxApplications or state.maxApplications
                if sortByDuration ~= nil then state.sortByDuration = sortByDuration == true end
                state.height = overrides and overrides.height or state.height
                state.barColors = overrides and overrides.barColors or state.barColors
                state.backgroundColors = overrides and overrides.backgroundColors or state.backgroundColors
                state.inactiveColors = overrides and overrides.inactiveColors or state.inactiveColors
                if overrides and overrides.subgroups then
                    state.subgroups = BuildDebuffOverviewSubgroupFilter(overrides.subgroups)
                end
                if overrides and overrides.sortByRole ~= nil then
                    state.sortByRole = overrides.sortByRole == true
                end
                if overrides and overrides.showInactive ~= nil then
                    state.showInactive = overrides.showInactive == true
                end
            end
            if overrides and self.DebuffOverviewContainerPreviewActive and self.DebuffOverviewContainerPreviewName == containerName and self.DebuffOverviewFakePreviewConfig then
                self.DebuffOverviewFakePreviewConfig.overrides = overrides
                self.DebuffOverviewFakePreviewConfig.backgroundOnly = overrides.backgroundOnly
            end
        end
        self:UpdateDebuffOverviewContainers()
        return existingSet
    end
    if regularFilter == nil and candidateFilters == nil then
        return self.DebuffOverviewContainerSetsByName[containerName]
    end
    assert(type(regularFilter) == "string" and AuraUtil.IsValidFilterString(regularFilter), "regularFilter must be a valid aura filter string")
    assert(candidateFilters == nil or type(candidateFilters) == "table", "candidateFilters must be a table or nil")
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        C_AddOns.LoadAddOn("Blizzard_AuraContainer")
    end

    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local copies = math.max(1, math.floor(containersPerUnit or 1))
    local frameCount = maxFrameCount or 1
    local _, flowAxis, flowAnchor, flowHorizontal, flowVertical = GetDebuffOverviewFlow(settings)
    local subgroupFilter = BuildDebuffOverviewSubgroupFilter(overrides and overrides.subgroups)
    local containerStates = {}

    if not self.DebuffOverviewContainerSetsByName[containerName] then
        self.DebuffOverviewContainerOrder[#self.DebuffOverviewContainerOrder + 1] = containerName
    end
    self.DebuffOverviewContainerSetsByName[containerName] = containerStates
    local nextRaidIndex = 1
    local function CreateContainerBatch()
        local lastRaidIndex = math.min(nextRaidIndex + 3, 30)
        for raidIndex = nextRaidIndex, lastRaidIndex do
            local unit = "raid" .. raidIndex
            local displayName = NSAPI:Shorten(unit, settings.NameLength or 12, false, "GlobalNickNames", true, true) or UnitName(unit) or unit
            for copyIndex = 1, copies do
                local height = overrides and overrides.height or settings.Height
                local state = {
                    unit = unit,
                    raidIndex = raidIndex,
                    subgroups = subgroupFilter,
                    sortByRole = overrides and overrides.sortByRole == true,
                    showInactive = overrides and overrides.showInactive == true,
                    inactiveColors = overrides and overrides.inactiveColors,
                    displayName = displayName,
                    invertFill = invertFill == true,
                    useBarColorAsBackground = useBarColorAsBackground == true,
                    useApplicationBar = useApplicationBar == true,
                    maxApplications = maxApplications or 1,
                    height = overrides and overrides.height,
                    barColors = overrides and overrides.barColors,
                    backgroundColors = overrides and overrides.backgroundColors,
                    sortByDuration = sortByDuration == true,
                    buttonRegions = {},
                }
                local container = CreateFrame(
                    "AuraContainer",
                    nil,
                    self.NSRTFrame,
                    "CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate"
                )
                state.container = container
                container:SetFrameStrata("HIGH")
                container:SetSize(settings.Width + height, height)
                container:SetUnit(unit)
                container:SetFlowLayoutAxis(flowAxis)
                container:SetFlowLayoutAnchorPoint(flowAnchor)
                container:SetFlowLayoutGrowthDirection(flowHorizontal, flowVertical)
                container:AddAuraGroup("DebuffOverview", regularFilter, {
                    maxFrameCount = frameCount,
                    sortMethod = state.sortByDuration and AuraContainerSortMethod.ExpirationOnly or (state.useApplicationBar and AuraContainerSortMethod.AuraInstanceIDOnly or nil),
                    sortDirection = state.sortByDuration and AuraContainerSortDirection.Reverse or (state.useApplicationBar and AuraContainerSortDirection.Normal or nil),
                    candidateFilters = candidateFilters or {},
                    initializeFrame = function(button)
                        ConfigureDebuffOverviewButton(self, state, button, state.unit)
                    end,
                    layout = {
                        elementWidth = settings.Width + height,
                        elementHeight = height,
                        elementSpacing = 0,
                        lineSpacing = 0,
                    },
                })
                container:Hide()
                container:SetEnabled(false)
                if state.showInactive then EnsureDebuffOverviewBaseRow(self, state) end
                containerStates[#containerStates + 1] = state
            end
        end
        nextRaidIndex = lastRaidIndex + 1
        if nextRaidIndex <= 30 then
            C_Timer.After(0, CreateContainerBatch)
        else
            self:LayoutDebuffOverviewSets()
        end
    end
    C_Timer.After(0, CreateContainerBatch)
    return containerStates
end

function NSI:UpdateDebuffOverviewContainers()
    if self:Restricted() then return end
    local sets = self.DebuffOverviewContainerSetsByName or {}
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local _, flowAxis, flowAnchor, flowHorizontal, flowVertical = GetDebuffOverviewFlow(settings)

    for _, states in pairs(sets) do
        for _, state in ipairs(states) do
            state.displayName = NSAPI:Shorten(state.unit, settings.NameLength or 12, false, "GlobalNickNames", true, true) or UnitName(state.unit) or state.unit
            local container = state.container
            local height = state.height or settings.Height
            container:SetSize(settings.Width + height, height)
            container:SetFlowLayoutAxis(flowAxis)
            container:SetFlowLayoutAnchorPoint(flowAnchor)
            container:SetFlowLayoutGrowthDirection(flowHorizontal, flowVertical)
            container:SetAuraGroupLayout("DebuffOverview", {
                elementWidth = settings.Width + height,
                elementHeight = height,
                elementSpacing = 0,
                lineSpacing = 0,
            })
            if state.sortByDuration then
                container:SetAuraGroupSortMethod("DebuffOverview", AuraContainerSortMethod.ExpirationOnly, AuraContainerSortDirection.Reverse)
            elseif state.useApplicationBar then
                container:SetAuraGroupSortMethod("DebuffOverview", AuraContainerSortMethod.AuraInstanceIDOnly, AuraContainerSortDirection.Normal)
            end
            for button in pairs(state.buttonRegions) do
                ConfigureDebuffOverviewButton(self, state, button, state.unit)
            end
            if state.showInactive then EnsureDebuffOverviewBaseRow(self, state) end
        end
    end
    self:LayoutDebuffOverviewSets()
    local previewConfig = self.DebuffOverviewFakePreviewConfig
    if self.DebuffOverviewContainerPreviewActive and previewConfig then
        self:UpdateDebuffOverviewFakePreview(previewConfig.rowCount, previewConfig.useApplicationBar, previewConfig.maxApplications, previewConfig.overrides, previewConfig.backgroundOnly)
    end
end

function NSI:SetDebuffOverviewContainersShown(shown, containerName, deferLayout)
    local sets = self.DebuffOverviewContainerSetsByName or {}
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    containerName = containerName or "Default"
    local states = sets[containerName]
    if not states then return end
    self.DebuffOverviewShownSets = self.DebuffOverviewShownSets or {}
    self.DebuffOverviewShownSets[containerName] = shown
    if self.DebuffOverviewMover and not self.IsInPreview then -- never pull the mover away while anchors are unlocked
        local anyShown = false
        for _, isShown in pairs(self.DebuffOverviewShownSets) do
            if isShown then anyShown = true break end
        end
        self.DebuffOverviewMover:SetShown(anyShown)
    end
    if not self:Restricted() then
        for _, state in ipairs(states) do
            local displayName = NSAPI:Shorten(state.unit, settings.NameLength or 12, false, "GlobalNickNames", true, true) or UnitName(state.unit) or state.unit
            state.displayName = displayName
            for button, regions in pairs(state.buttonRegions) do
                if regions.name then
                    regions.name:SetText(displayName)
                end
            end
            if state.baseRow then
                state.baseRow.Name:SetText(displayName)
            end
        end
    end
    if not deferLayout then self:LayoutDebuffOverviewSets() end
end

function NSI:RefreshDebuffOverviewContainers()
    if self:Restricted() then
        self.PendingDebuffOverviewUpdate = true
        return
    end
    self.PendingDebuffOverviewUpdate = nil
    for containerName in pairs(self.DebuffOverviewContainerSetsByName or {}) do
        local shown = self.DebuffOverviewShownSets and self.DebuffOverviewShownSets[containerName] or false
        self:SetDebuffOverviewContainersShown(shown, containerName, true)
    end
    self:LayoutDebuffOverviewSets()
end

function NSI:UpdateDebuffOverviewFakePreview(rowCount, useApplicationBar, maxApplications, overrides, backgroundOnly)
    local settings = NSRT.ReminderSettings.DebuffOverviewSettings
    local width = settings.Width
    local height = overrides and overrides.height or settings.Height
    local barColors = overrides and overrides.barColors or settings.barColors
    local backgroundColors = overrides and overrides.backgroundColors
    if not backgroundColors then
        backgroundColors = useApplicationBar and barColors or settings.backgroundColors
    end
    local fillBackgroundColors = backgroundColors or barColors
    local frame = self.DebuffOverviewFakePreview
    if not frame then
        frame = CreateFrame("Frame", nil, UIParent)
        frame:SetFrameStrata("HIGH")
        frame.rows = {}
        self.DebuffOverviewFakePreview = frame
    end
    local growDirection = settings.GrowDirection or "Up"
    local vertical = growDirection == "Up" or growDirection == "Down"
    local rowWidth = width + height
    local rowHeight = height
    local barAnchorOffset = settings.IconPosition == "Right" and 0 or -height
    local columns = overrides and overrides.previewColumns or {{}}
    local showInactive = overrides and overrides.showInactive == true
    local previewActiveRows = 2
    local columnSpan = #columns * ((vertical and rowWidth or rowHeight) + settings.Spacing) - settings.Spacing
    local rowSpan = rowCount * ((vertical and rowHeight or rowWidth) + settings.Spacing) - settings.Spacing
    frame:SetSize(vertical and columnSpan or rowSpan, vertical and rowSpan or columnSpan)
    frame:ClearAllPoints()
    if growDirection == "Up" then
        frame:SetPoint("BOTTOMLEFT", self.DebuffOverviewMover, "TOPLEFT", barAnchorOffset, 8)
    elseif growDirection == "Left" then
        frame:SetPoint("TOPRIGHT", self.DebuffOverviewMover, "TOPLEFT", barAnchorOffset - 8, 0)
    elseif growDirection == "Right" then
        frame:SetPoint("TOPLEFT", self.DebuffOverviewMover, "TOPRIGHT", barAnchorOffset + 8, 0)
    else
        frame:SetPoint("TOPLEFT", self.DebuffOverviewMover, "BOTTOMLEFT", barAnchorOffset, -8)
    end
    local fontPath = self.LSM:Fetch("font", settings.Font)
    local iconInfo = C_Spell.GetSpellInfo(overrides and overrides.previewIcon or 1311611)
    for rowIndex = 1, rowCount * #columns do
        local columnIndex = math.ceil(rowIndex / rowCount)
        local index = rowIndex - (columnIndex - 1) * rowCount
        local isActive = not showInactive or index <= previewActiveRows
        local columnBackgroundColors = columns[columnIndex].backgroundColors or backgroundColors
        if not isActive then
            columnBackgroundColors = columns[columnIndex].inactiveColors or columnBackgroundColors
        end
        local columnOffsetX = vertical and (columnIndex - 1) * (rowWidth + settings.Spacing) or 0
        local columnOffsetY = vertical and 0 or -(columnIndex - 1) * (rowHeight + settings.Spacing)
        local row = frame.rows[rowIndex]
        if not row then
            row = CreateFrame("Frame", nil, frame)
            row.Bar = CreateFrame("StatusBar", nil, row, "BackdropTemplate")
            row.Background = row:CreateTexture(nil, "BACKGROUND")
            row.Icon = row:CreateTexture(nil, "ARTWORK")
            row.Border = CreateFrame("Frame", nil, row, "BackdropTemplate")
            row.TextLayer = CreateFrame("Frame", nil, row)
            row.Name = row.TextLayer:CreateFontString(nil, "OVERLAY")
            row.Value = row.TextLayer:CreateFontString(nil, "OVERLAY")
            row.Bar:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8"})
            row.Border:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1})
            frame.rows[rowIndex] = row
        end
        row:ClearAllPoints()
        if growDirection == "Up" then
            row:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", columnOffsetX, (index - 1) * (height + settings.Spacing))
        elseif growDirection == "Left" then
            row:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(index - 1) * (rowWidth + settings.Spacing), columnOffsetY)
        elseif growDirection == "Right" then
            row:SetPoint("TOPLEFT", frame, "TOPLEFT", (index - 1) * (rowWidth + settings.Spacing), columnOffsetY)
        else
            row:SetPoint("TOPLEFT", frame, "TOPLEFT", columnOffsetX, -(index - 1) * (height + settings.Spacing))
        end
        row:SetSize(width + height, height)
        row.Bar:ClearAllPoints()
        if settings.IconPosition == "Right" then
            row.Bar:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            row.Icon:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        else
            row.Bar:SetPoint("TOPLEFT", row, "TOPLEFT", height, 0)
            row.Icon:SetPoint("LEFT", row, "LEFT", 0, 0)
        end
        row.Bar:SetSize(width, height)
        row.Bar:SetStatusBarTexture(self.LSM:Fetch("statusbar", settings.Texture))
        row.Bar:SetStatusBarColor(unpack(barColors))
        row.Bar:SetMinMaxValues(0, useApplicationBar and maxApplications or 8)
        row.Bar:SetValue(backgroundOnly and 0 or (useApplicationBar and (maxApplications - ((index - 1) % maxApplications)) or 8 - ((index - 1) % 8)))
        row.Bar:SetBackdropColor(unpack(columnBackgroundColors))
        if useBarColorAsBackground or not isActive then
            -- an inactive row has no icon, so its color spans the whole row the way the static row does in game
            row.Background:SetAllPoints(isActive and row.Bar or row)
            row.Background:SetTexture(isActive and self.LSM:Fetch("statusbar", settings.Texture) or "Interface\\Buttons\\WHITE8x8")
            row.Background:SetVertexColor(unpack(columnBackgroundColors or fillBackgroundColors))
            row.Background:Show()
        else
            row.Background:Hide()
        end
        row.Border:SetAllPoints(row)
        row.Border:SetBackdropBorderColor(unpack(settings.borderColors))
        row.TextLayer:SetAllPoints(row)
        row.Icon:SetSize(height, height)
        row.Icon:SetTexture(iconInfo and iconInfo.iconID)
        row.Name:SetPoint("LEFT", row.Bar, "LEFT", settings.xTextOffset, settings.yTextOffset)
        row.Name:SetFont(fontPath, settings.FontSize, settings.FontFlags)
        row.Name:SetTextColor(unpack(settings.textColors))
        local nameLength = settings.NameLength or 12
        local displayName = rowIndex == 1 and (NSAPI:Shorten("player", nameLength, false, "GlobalNickNames", true, true) or "Player") or "Player " .. rowIndex
        if rowIndex ~= 1 then displayName = self:Utf8Sub(displayName, 1, nameLength) end
        row.Name:SetText(displayName)
        row.Value:SetPoint("RIGHT", row.Bar, "RIGHT", settings.xTimer, settings.yTimer)
        row.Value:SetFont(fontPath, settings.TimerFontSize, settings.FontFlags)
        row.Value:SetTextColor(unpack(settings.textColors))
        row.Value:SetText(useApplicationBar and tostring(maxApplications - ((index - 1) % maxApplications)) or tostring(8 - ((index - 1) % 8)))
        row.Icon:SetShown(isActive)
        row.Name:SetShown(true)
        row.Value:SetShown(isActive and not (overrides and overrides.hideValue))
        row:Show()
    end
    for index = rowCount * #columns + 1, #frame.rows do frame.rows[index]:Hide() end
    frame:Show()
end

function NSI:PreviewDebuffOverviewContainers(regularFilter, candidateFilters, containersPerUnit, maxFrameCount, containerName, invertFill, useBarColorAsBackground, useApplicationBar, maxApplications, previewRowCount, overrides, sortByDuration)
    if self.DebuffOverviewContainerPreviewActive then
        self.DebuffOverviewContainerPreviewActive = false
        self:SetDebuffOverviewContainersShown(false, self.DebuffOverviewContainerPreviewName)
        if self.DebuffOverviewFakePreview then self.DebuffOverviewFakePreview:Hide() end
        self.DebuffOverviewContainerPreviewName = nil
        self.DebuffOverviewFakePreviewConfig = nil
        return
    end
    if regularFilter ~= nil or candidateFilters ~= nil then
        self:CreateDebuffOverviewContainers(regularFilter, candidateFilters, containersPerUnit, maxFrameCount, containerName, invertFill, useBarColorAsBackground, useApplicationBar, maxApplications, overrides, sortByDuration)
    end
    self.DebuffOverviewContainerPreviewActive = true
    self.DebuffOverviewContainerPreviewName = containerName or "Default"
    self.DebuffOverviewFakePreviewConfig = {
        rowCount = previewRowCount,
        useApplicationBar = useApplicationBar,
        maxApplications = maxApplications or 1,
        overrides = overrides,
        backgroundOnly = overrides and overrides.backgroundOnly,
    }
    if previewRowCount then
        self:SetDebuffOverviewContainersShown(false, self.DebuffOverviewContainerPreviewName)
        self:UpdateDebuffOverviewFakePreview(previewRowCount, useApplicationBar, maxApplications or 1, overrides, overrides and overrides.backgroundOnly)
    else
        self:SetDebuffOverviewContainersShown(true, self.DebuffOverviewContainerPreviewName)
    end
end

local function AuraTrackingConfigurationsMatch(previous, current)
    if previous == current then return true end
    if type(previous) ~= "table" or type(current) ~= "table" then return false end
    for key, value in pairs(current) do
        if not AuraTrackingConfigurationsMatch(previous[key], value) then return false end
    end
    for key in pairs(previous) do
        if current[key] == nil then return false end
    end
    return true
end

local function SetAuraTrackingGroupMaxFrameCount(state, groupKey, maxFrameCount)
    if not state or not state.container or not groupKey then return end
    state.currentMaxFrameCountByGroup = state.currentMaxFrameCountByGroup or {}
    if state.currentMaxFrameCountByGroup[groupKey] == maxFrameCount then return end
    state.container:SetAuraGroupMaxFrameCount(groupKey, maxFrameCount)
    state.currentMaxFrameCountByGroup[groupKey] = maxFrameCount
end

local function InitAuraTrackingContainer(self, unit, settings, key, reconfigureButtons, unitSetKey, matrixRow, sourceSettings)
    coroutine.yield()
    if not unit or not settings or not settings.enabled then return end
    if not self:EvaluateAuraTrackingLoad(settings, false, true) then return end
    sourceSettings = sourceSettings or settings
    local attachmentGroup = self.AuraTrackingAttachmentGroupsBySettings[sourceSettings]
    local layoutSettings = attachmentGroup and attachmentGroup.settings or settings
    local state = self.AuraTrackingState and self.AuraTrackingState[key]
    settings.Limit = GetAuraTrackingDisplayLimit(settings)
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        C_AddOns.LoadAddOn("Blizzard_AuraContainer")
    end
    local isCustom = tostring(key):match("^Custom") and true or false
    local isExternal = key == "External"
    local customUsesFilters = isCustom and settings.TrackingMode == "Filters"
    local isSpellFiltered = isExternal or (isCustom and not customUsesFilters)
    local spellIDMap
    if isExternal then
        spellIDMap = GetAuraTrackingSpellIDMap(settings, "External")
    elseif isCustom then
        local customIndex = tostring(key):match("^Custom(%d+)")
        if customIndex then
            spellIDMap = GetAuraTrackingSpellIDMap(settings, "Custom:" .. customIndex)
        end
    end
    if isSpellFiltered and not spellIDMap then return end
    local customFilterString = customUsesFilters and BuildAuraTrackingCustomFilterString(settings) or nil
    if customUsesFilters and not customFilterString then return end

    -- Existing containers cannot be reconfigured under restrictions; newly created ones can.
    if self:Restricted() and state and state.container then
        if state.sourceSettings ~= sourceSettings or state.unit ~= unit then return end
        state.active = true
        state.unitSetKey = unitSetKey
        state.configurationDeferred = true
        self.AuraTrackingStateOrder[#self.AuraTrackingStateOrder + 1] = key
        return state
    end

    self.AuraTrackingState = self.AuraTrackingState or {}
    self.AuraTrackingState[key] = self.AuraTrackingState[key] or {}
    state = self.AuraTrackingState[key]
    state.sourceSettings = sourceSettings
    state.configurationDeferred = nil
    reconfigureButtons = reconfigureButtons or state.buttonSettingsDirty or state.settings ~= settings
    if not state.container then
        state.container = CreateFrame("AuraContainer", nil, self.NSRTFrame, "CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate")
        state.container:SetEnabled(false)
        state.buttonRegions = {}
    end
    state.buttonRegions = state.buttonRegions or {}
    if not state.anchorFrame then
        state.anchorFrame = CreateFrame("Frame", nil, self.NSRTFrame)
    end
    local width = settings.Width
    local height = settings.Height
    local container = state.container
    local anchorFrame = state.anchorFrame
    local groupKeyPrefix = "NSRT_" .. key
    local layoutAnchorPoint = GetAuraTrackingLayoutAnchorPoint(layoutSettings)
    local frameStrata = GetAuraTrackingFrameStrata(settings)
    local unitChanged = container:GetUnit() ~= unit
    state.settings = settings
    state.unit = unit
    state.key = key
    state.definition = self.AuraTrackingBossBuiltins[settings.builtin]
    state.unitSetKey = unitSetKey
    state.layoutSettings = layoutSettings
    if isSpellFiltered and (key == "External" or tostring(key):match("^Custom")) then
        state.requiresAssist = ResolveAuraTrackingCustomUnitType(settings, unit) == "Friendly"
    else
        state.requiresAssist = nil
    end
    state.unitCanAssist = nil
    if state.requiresAssist ~= nil then
        state.unitCanAssist = GetAuraTrackingUnitCanAssist(unit, state.requiresAssist)
    end
    state.width = width
    state.height = height
    state.currentMaxFrameCountByGroup = state.currentMaxFrameCountByGroup or {}
    state.appliedGroupSettings = state.appliedGroupSettings or {}
    state.active = true
    self.AuraTrackingStateOrder[#self.AuraTrackingStateOrder + 1] = key

    if isCustom then
        -- Blizzard only populates processedAuraType while this policy is active.
        local processedAuraType = customUsesFilters and settings.CandidateFilters and settings.CandidateFilters.ProcessedAuraType
        local policy = processedAuraType and processedAuraType ~= "Disabled"
            and CustomAuraContainerAuraProcessingPolicy.ProcessAura
            or CustomAuraContainerAuraProcessingPolicy.None
        if state.appliedProcessingPolicy ~= policy then
            container:SetAuraProcessingPolicy(policy)
            state.appliedProcessingPolicy = policy
        end
    end

    if unitChanged then container:SetUnit(unit) end
    local isCotankTracking = settings.Unit and string.lower(strtrim(settings.Unit)) == "cotank"
    local isGroupUnitTracking = isCustom and self:IsAuraTrackingGroupUnitInput(settings.Unit)
    local showUnitName = (tostring(key):match("^Tank") or isCotankTracking) and settings.NameEnabled
        or isGroupUnitTracking and settings.UnitNameEnabled
    if showUnitName then
        local nameLength = (tostring(key):match("^Tank") or isCotankTracking) and (settings.NameLength or 12) or nil
        local unitName = NSAPI:Shorten(unit, nameLength, false, "GlobalNickNames") or ""
        for _, regions in pairs(state.buttonRegions) do
            if regions.unitName then
                regions.unitName:SetText(unitName)
            end
        end
    end
    local horizontalGrowthDirection, verticalGrowthDirection = GetAuraTrackingFlowDirections(layoutSettings.GrowDirection, layoutSettings.GridGrowDirection or "UP")
    local rowWidth = GetAuraTrackingRowWidth(settings, layoutSettings)
    local layoutAxis = GetAuraTrackingLayoutAxis(layoutSettings)
    local elementWidth, elementHeight = width, height
    local elementSpacing = layoutSettings.Spacing or 0
    local lineSpacing = layoutSettings.GridSpacing ~= nil and layoutSettings.GridSpacing or elementSpacing
    if layoutSettings.AurasPerRowColumn == 1 then
        -- With one icon per line, only grid growth matters; Blizzard wraps onto the perpendicular axis.
        local gridGrowDirection = layoutSettings.GridGrowDirection or "UP"
        if gridGrowDirection == "UP" or gridGrowDirection == "DOWN" then
            layoutAxis = AnchorUtil.FlowLayoutAxis.Horizontal
            rowWidth = width
        else
            layoutAxis = AnchorUtil.FlowLayoutAxis.Vertical
            rowWidth = height
        end
    end
    if unitSetKey or attachmentGroup then
        -- Empty Blizzard containers are one pixel wide/high. Include the gap only in occupied bounds,
        -- then overlap containers by one pixel so empty containers contribute no gap to the anchor chain.
        local chainSettings = attachmentGroup and attachmentGroup.settings or settings
        local unitSpacing = (chainSettings.Spacing or 0) + 1
        local growDirection = chainSettings.GrowDirection or "RIGHT"
        local unitSetAxis = AnchorUtil.FlowLayoutAxis.Horizontal
        if growDirection == "UP" or growDirection == "DOWN" or growDirection == "CENTER_VERTICAL" then
            unitSetAxis = AnchorUtil.FlowLayoutAxis.Vertical
            elementHeight = height + unitSpacing
        else
            elementWidth = width + unitSpacing
        end
        if layoutAxis == unitSetAxis then
            elementSpacing = elementSpacing - unitSpacing
            rowWidth = rowWidth + unitSpacing
        else
            lineSpacing = lineSpacing - unitSpacing
        end
    end
    local containerLayout = {
        width = width,
        height = height,
        frameStrata = frameStrata,
        anchor = settings.Anchor,
        relativeTo = settings.relativeTo,
        xOffset = settings.xOffset,
        yOffset = settings.yOffset,
        matrixXOffset = matrixRow and matrixRow.xOffset,
        matrixYOffset = matrixRow and matrixRow.yOffset,
        layoutAxis = layoutAxis,
        layoutAnchorPoint = layoutAnchorPoint,
        horizontalGrowthDirection = horizontalGrowthDirection,
        verticalGrowthDirection = verticalGrowthDirection,
        rowWidth = rowWidth,
        unitSetKey = unitSetKey,
        attachmentRoot = attachmentGroup and attachmentGroup.settings,
    }
    local anchorTarget = matrixRow and self.AuraMatrixAnchor or GetAuraTrackingAnchorFrame(self, settings, UIParent, anchorFrame)
    if state.appliedAnchorTarget ~= anchorTarget or not AuraTrackingConfigurationsMatch(state.appliedContainerLayout, containerLayout) then
        container:Hide()
        container:SetFrameStrata(frameStrata)
        anchorFrame:SetFrameStrata(frameStrata)
        anchorFrame:SetSize(width, height)
        SetAuraTrackingPoint(anchorFrame, settings, UIParent, matrixRow)
        container:ClearAllPoints()
        container:SetSize(width, height)
        local containerAnchorPoint = GetAuraTrackingContainerAnchorPoint(layoutSettings)
        container:SetPoint(containerAnchorPoint, anchorFrame, containerAnchorPoint, 0, 0)
        container:SetFlowLayoutAxis(layoutAxis)
        container:SetFlowLayoutAnchorPoint(layoutAnchorPoint)
        container:SetFlowLayoutGrowthDirection(horizontalGrowthDirection, verticalGrowthDirection)
        container:SetFlowLayoutMaximumLineSize(rowWidth)
        state.appliedContainerLayout = containerLayout
        state.appliedAnchorTarget = anchorTarget
    end

    local auraGroups = {}
    local titleFilter
    if matrixRow then
        auraGroups[#auraGroups + 1] = { filter = matrixRow.filter }
    elseif isExternal then
        auraGroups[#auraGroups + 1] = {
            filter = "HELPFUL",
            spellIDMap = spellIDMap,
        }
    elseif isCustom then
        if customUsesFilters then
            state.customAuraGroupKey = groupKeyPrefix .. "_filters"
            auraGroups[#auraGroups + 1] = {
                filter = customFilterString,
                customGroup = true,
            }
        else
            local unitType = ResolveAuraTrackingCustomUnitType(settings, unit)
            local filter = unitType == "Friendly" and "HELPFUL" or "HARMFUL"
            if settings.SpellIDPlayerFilter == "Enabled" then
                filter = filter .. "|PLAYER"
            elseif settings.SpellIDPlayerFilter == "Inverted" then
                filter = filter .. "|!PLAYER"
            end
            if state.definition and state.definition.spellLabels then
                state.customAuraGroupKey = nil
                titleFilter = state.definition.title and filter
                -- Give each label its own whitelist so the button can use static text.
                for index, spellID in ipairs(settings.SpellIDs) do
                    auraGroups[index] = {
                        key = groupKeyPrefix .. "_spell" .. spellID,
                        filter = filter,
                        spellIDMap = {[spellID] = true},
                        spellID = spellID,
                        maxFrameCount = 1,
                    }
                end
            else
                state.customAuraGroupKey = groupKeyPrefix .. "_" .. string.lower(unitType)
                auraGroups[#auraGroups + 1] = {
                    filter = filter,
                    spellIDMap = spellIDMap,
                    customGroup = true,
                    maxFrameCount = GetAuraTrackingCustomFrameLimit(settings, unit),
                }
            end
        end
    else
        for _, filter in ipairs(AuraTrackingFilters) do
            auraGroups[#auraGroups + 1] = {
                filter = filter,
                useLongDurationFilter = true,
            }
        end
        if key == "Player" and settings.ShowWhitelistedPlayerBuffs then
            local playerBuffSpellIDMap = GetAuraTrackingSpellIDMap(settings, "PlayerBuffWhitelist")
            if playerBuffSpellIDMap then
                auraGroups[#auraGroups + 1] = {
                    filter = "HELPFUL",
                    spellIDMap = playerBuffSpellIDMap,
                }
            end
        end
    end
    if reconfigureButtons then
        local buttonSettings = { Unit = settings.Unit, builtin = settings.builtin, fontPath = GetAuraTrackingFontPath(self, settings) }
        for _, field in ipairs(AuraTrackingDisplayFields) do
            buttonSettings[field] = settings[field]
        end
        if not AuraTrackingConfigurationsMatch(state.appliedButtonSettings, buttonSettings) then
            -- Settings are edited in place; keep a snapshot rather than the live color/text tables.
            QueueAuraTrackingButtonRefresh(self, state)
            state.appliedButtonSettings = CopyTable(buttonSettings)
        end
        state.buttonSettingsDirty = nil
    end
    local activeGroups = {}
    local filterCanAssist = UnitCanAssist("player", unit, true, true)
    local filterIsGroupMember = UnitIsPlayerControlledOrGroupMember(unit)
    for index, group in ipairs(auraGroups) do
        local groupKey = group.key or (group.customGroup and state.customAuraGroupKey or groupKeyPrefix .. index)
        activeGroups[groupKey] = true
        local candidateFilters
        if matrixRow then
            candidateFilters = {}
            if matrixRow.candidate then candidateFilters[matrixRow.candidate] = true end
        elseif isCustom and customUsesFilters then
            candidateFilters = BuildAuraTrackingCandidateFilters(settings)
        elseif isCustom then
            candidateFilters = { includeSpellIDs = group.spellIDMap }
            if self.AuraTrackingBossBuiltins[settings.builtin] then
                candidateFilters.isFromPlayerOrPlayerPet = settings.CandidateFilters.isFromPlayerOrPlayerPet
            end
        elseif group.spellIDMap then
            candidateFilters = { includeSpellIDs = group.spellIDMap }
        elseif group.useLongDurationFilter then
            candidateFilters = {
                isFromPlayerOrPlayerPet = false,
            }
            if settings.HideLongDurationAuras then
                candidateFilters.maxDuration = 300
            end
        end
        candidateFilters = candidateFilters or {}
        if candidateFilters.excludeSpellIDs then
            for spellID in pairs(AuraTrackingExcludedSpellIDs) do
                candidateFilters.excludeSpellIDs[spellID] = true
            end
        else
            candidateFilters.excludeSpellIDs = AuraTrackingExcludedSpellIDs
        end
        local maxFrameCount = group.maxFrameCount
        if maxFrameCount == nil then
            maxFrameCount = GetAuraTrackingDisplayLimit(settings)
        end
        local sortMode = settings.SortMode or "AuraInstanceID"
        local sortMethod = AuraContainerSortMethod.Default
        local sortDirection = AuraContainerSortDirection.Normal
        if sortMode == "LongDurationFirst" then
            sortMethod = AuraContainerSortMethod.ExpirationOnly
            sortDirection = AuraContainerSortDirection.Reverse
        elseif sortMode == "ShortDurationFirst" then
            sortMethod = AuraContainerSortMethod.ExpirationOnly
            sortDirection = AuraContainerSortDirection.Normal
        elseif sortMode == "AuraInstanceID" then
            sortMethod = AuraContainerSortMethod.AuraInstanceIDOnly
            sortDirection = AuraContainerSortDirection.Normal
        end

        local options = {
            maxFrameCount = maxFrameCount,
            sortMethod = sortMethod,
            sortDirection = sortDirection,
            initializeFrame = function(button)
                ConfigureAuraTrackingButton(self, state, button, state.width, state.height, state.settings, state.unit, state.key, group.spellID)
            end,
            candidateFilters = candidateFilters,
            layout = {
                elementWidth = elementWidth,
                elementHeight = elementHeight,
                elementSpacing = elementSpacing,
                lineSpacing = lineSpacing,
                groupSpacing = group.spellID and elementSpacing,
                layoutIndex = group.spellID and index,
            },
        }

        local previous = state.appliedGroupSettings[groupKey]
        local candidatesChanged = not previous or previous.canAssist ~= filterCanAssist or previous.isGroupMember ~= filterIsGroupMember
            or not AuraTrackingConfigurationsMatch(previous.candidateFilters, options.candidateFilters)
        if container:HasAuraGroup(groupKey) then
            SetAuraTrackingGroupMaxFrameCount(state, groupKey, options.maxFrameCount)
            if not previous or previous.filter ~= group.filter then
                container:SetAuraGroupFilterString(groupKey, group.filter)
            end
            -- Reapplying identical candidates forces a full scan; reaction changes still need a fresh evaluation.
            if candidatesChanged then
                container:SetAuraGroupCandidateFilters(groupKey, options.candidateFilters)
            end
            if not previous or not AuraTrackingConfigurationsMatch(previous.layout, options.layout) then
                container:SetAuraGroupLayout(groupKey, options.layout)
            end
            if not previous or previous.sortMethod ~= options.sortMethod or previous.sortDirection ~= options.sortDirection then
                container:SetAuraGroupSortMethod(groupKey, options.sortMethod, options.sortDirection)
            end
        else
            container:AddAuraGroup(groupKey, group.filter, options)
            state.currentMaxFrameCountByGroup[groupKey] = options.maxFrameCount
        end
        local applied = previous or {}
        applied.filter = group.filter
        if candidatesChanged then applied.candidateFilters = CopyTable(options.candidateFilters) end
        applied.layout = options.layout
        applied.sortMethod = options.sortMethod
        applied.sortDirection = options.sortDirection
        applied.canAssist = filterCanAssist
        applied.isGroupMember = filterIsGroupMember
        state.appliedGroupSettings[groupKey] = applied
    end
    for groupKey in pairs(state.appliedGroupSettings) do
        if not activeGroups[groupKey] then
            SetAuraTrackingGroupMaxFrameCount(state, groupKey, 0)
        end
    end
    if titleFilter then
        local titleCandidates = {
            includeSpellIDs = spellIDMap,
            excludeSpellIDs = AuraTrackingExcludedSpellIDs,
            isFromPlayerOrPlayerPet = settings.CandidateFilters.isFromPlayerOrPlayerPet,
        }
        if not state.titleButton then
            -- The slot shares the row filters and is shown by Blizzard when any matching aura exists.
            state.titleButton = container:AddAuraSlot("Title", titleFilter, {
                templateNames = {"DisableUntrustedLayoutScriptsTemplate"},
                candidateFilters = titleCandidates,
                initializeFrame = function(button)
                    button:SetSize(1, 1)
                    button:SetPoint("TOPLEFT", container, "TOPLEFT")
                    button:SetMouseMotionEnabled(false)
                    ConfigureAuraTrackingTitle(self, button, settings, state.definition.title)
                end,
            })
        else
            if state.appliedTitleFilter ~= titleFilter then
                container:SetAuraSlotFilterString("Title", titleFilter)
            end
            if not AuraTrackingConfigurationsMatch(state.appliedTitleCandidates, titleCandidates) then
                container:SetAuraSlotCandidateFilters("Title", titleCandidates)
            end
            if not container:IsAuraSlotEnabled("Title") then
                container:SetAuraSlotEnabled("Title", true)
            end
            ConfigureAuraTrackingTitle(self, state.titleButton, settings, state.definition.title)
        end
        state.appliedTitleFilter = titleFilter
        state.appliedTitleCandidates = titleCandidates
    elseif state.titleButton and container:IsAuraSlotEnabled("Title") then
        container:SetAuraSlotEnabled("Title", false)
    end

    local playerVehicleDisabled = unit == "player" and (self.AuraTrackingPlayerVehicleDisabled or UnitHasVehicleUI("player"))
    local shouldShow = not playerVehicleDisabled
        and (not state.definition or not state.definition.isActive or state.definition.isActive(self))
    if matrixRow and unit == "target" then
        shouldShow = shouldShow and not settings.DisableTargetTracking and UnitCanAssist("player", unit, true, true)
    end
    if shouldShow and not IsAuraTrackingUnitAvailable(state) then
        shouldShow = false
    end
    if state.requiresAssist ~= nil and state.unitCanAssist ~= state.requiresAssist then
        shouldShow = false
    end
    container:SetShown(shouldShow)
    container:SetEnabled(shouldShow)
    anchorFrame:SetShown(shouldShow)
    return state
end

function NSI:LayoutAuraTrackingUnitSet(unitSetKey, allowRestrictedLayout)
    local restricted = self:Restricted()
    if restricted and not allowRestrictedLayout then return end
    local unitSet = self.AuraTrackingUnitSets and self.AuraTrackingUnitSets[unitSetKey]
    if not unitSet or #unitSet.states < 2 then return end
    if self.AuraTrackingAttachmentGroupsBySettings[unitSet.settings] then return end

    local settings = unitSet.settings
    local anchorState = unitSet.states[1]
    local anchorFrame = anchorState and anchorState.anchorFrame
    if not anchorFrame then return end
    local sharedUnitAnchor = anchorState.definition and anchorState.definition.sharedUnitAnchor

    local activeStates = {}
    for _, state in ipairs(unitSet.states) do
        if state.active and state.container:IsShown() and state.container:IsEnabled() then
            activeStates[#activeStates + 1] = state
        end
    end

    anchorFrame:SetShown(#activeStates > 0)
    for index, state in ipairs(unitSet.states) do
        if index > 1 and state.anchorFrame then
            state.anchorFrame:Hide()
        end
    end

    local anchorPoint = GetAuraTrackingContainerAnchorPoint(settings)
    local growDirection = settings.GrowDirection or "RIGHT"
    local spacing = -1
    local previous
    for _, state in ipairs(activeStates) do
        local container = state.container
        if not restricted or not state.configurationDeferred then
            container:ClearAllPoints()
            if not previous or sharedUnitAnchor then
                container:SetPoint(anchorPoint, anchorFrame, anchorPoint)
            elseif growDirection == "LEFT" then
                container:SetPoint("TOPRIGHT", previous.container, "TOPLEFT", -spacing, 0)
            elseif growDirection == "UP" then
                container:SetPoint("BOTTOMLEFT", previous.container, "TOPLEFT", 0, spacing)
            elseif growDirection == "DOWN" then
                container:SetPoint("TOPLEFT", previous.container, "BOTTOMLEFT", 0, -spacing)
            else
                container:SetPoint("TOPLEFT", previous.container, "TOPRIGHT", spacing, 0)
            end
        end
        previous = state
    end
end

function NSI:LayoutAuraTrackingAttachments(allowRestrictedLayout)
    local restricted = self:Restricted()
    if restricted and not allowRestrictedLayout then return end
    for index, group in ipairs(self.AuraTrackingAttachmentGroups or {}) do
        local previous, previousSettings, sharedPrevious
        local growDirection = group.settings.GrowDirection or "RIGHT"
        for stateIndex, state in ipairs(group.states) do
            local sharedUnitAnchor = state.definition and state.definition.sharedUnitAnchor
            local visible = state.active and state.container:IsShown() and state.container:IsEnabled()
            if visible or (state.active and sharedUnitAnchor) then
                local container = state.container
                local previousContainer = previous
                if sharedUnitAnchor then
                    if previousSettings ~= state.sourceSettings then sharedPrevious = previous end
                    previousContainer = sharedPrevious
                end
                if not restricted or not state.configurationDeferred then
                    container:ClearAllPoints()
                    if not previousContainer then
                        local point = GetAuraTrackingContainerAnchorPoint(group.settings)
                        container:SetPoint(point, group.anchorFrame, point)
                    elseif growDirection == "LEFT" then
                        container:SetPoint("TOPRIGHT", previousContainer, "TOPLEFT", 1, 0)
                    elseif growDirection == "UP" then
                        container:SetPoint("BOTTOMLEFT", previousContainer, "TOPLEFT", 0, -1)
                    elseif growDirection == "DOWN" or growDirection == "CENTER_VERTICAL" then
                        container:SetPoint("TOPLEFT", previousContainer, "BOTTOMLEFT", 0, 1)
                    else
                        container:SetPoint("TOPLEFT", previousContainer, "TOPRIGHT", -1, 0)
                    end
                end
                if visible then previous = container end
                previousSettings = state.sourceSettings
            end
        end
    end
end

function NSI:UpdateAuraTrackingEncounterVisibility(allowRestrictedLayout)
    local playerVehicleDisabled = self.AuraTrackingPlayerVehicleDisabled or UnitHasVehicleUI("player")
    for _, state in pairs(self.AuraTrackingState or {}) do
        if state.container and not AuraMatrixRowsByKey[state.key] then
            local settings = state.sourceSettings
            local shouldShow = state.active and settings.enabled and self:EvaluateAuraTrackingLoad(settings)
            if state.unit == "player" and playerVehicleDisabled then
                shouldShow = false
            end
            if shouldShow and not IsAuraTrackingUnitAvailable(state) then
                shouldShow = false
            end
            if state.requiresAssist ~= nil then
                state.unitCanAssist = GetAuraTrackingUnitCanAssist(state.unit, state.requiresAssist)
                shouldShow = shouldShow and state.unitCanAssist == state.requiresAssist
            end
            state.container:SetEnabled(shouldShow)
            state.container:SetShown(shouldShow)
            state.anchorFrame:SetShown(shouldShow)
        end
    end
    for unitSetKey in pairs(self.AuraTrackingUnitSets or {}) do
        self:LayoutAuraTrackingUnitSet(unitSetKey, allowRestrictedLayout)
    end
    self:LayoutAuraTrackingAttachments(allowRestrictedLayout)
    self:RefreshAuraMatrixVisibility()
end

function NSI:ShouldTrackCoTank()
    if not NSRT.AuraTrackingSettings.Tank.enabled or not self:GetRaidDifficulty() then return false end
    return UnitGroupRolesAssigned("player") == "TANK"
end

local function InitAuraTrackingTankSet(self, settings, firstKey, reconfigureButtons)
    local firstTankState
    for index, tankUnit in ipairs(self:GetCoTankUnits()) do
        if index > 2 or (settings.OnlyShowFirstTank and index > 1) then
            break
        end
        local tankKey = index == 1 and firstKey or (firstKey .. "Tank2")
        local containerSettings = settings
        if index == 2 then
            containerSettings = CopyTable(settings)
            local multiTankGrow = settings.MultiTankGrow or "Same"
            containerSettings.GrowDirection = multiTankGrow == "Same" and settings.GrowDirection or multiTankGrow
            containerSettings.CustomAnchorFrame = nil
        end
        local tankState = InitAuraTrackingContainer(self, tankUnit, containerSettings, tankKey, reconfigureButtons, nil, nil, settings)
        if tankState then
            if not firstTankState then
                firstTankState = tankState
            elseif firstTankState.anchorFrame and not tankState.configurationDeferred then
                local frame = tankState.anchorFrame
                local xOffset = settings.MultiTankXOffset
                local yOffset = settings.MultiTankYOffset
                if xOffset == nil then xOffset = settings.Width end
                if yOffset == nil then yOffset = settings.Height end
                frame:ClearAllPoints()
                frame:SetPoint("CENTER", firstTankState.anchorFrame, "CENTER", xOffset, yOffset)
            end
        end
    end
end

local function SetAuraTrackingPlayerVehicleState(self, disabled)
    for _, state in pairs(self.AuraTrackingState or {}) do
        if state.active and state.unit == "player" and not AuraMatrixRowsByKey[state.key] then
            local shouldShow = not disabled and state.settings.enabled and self:EvaluateAuraTrackingLoad(state.settings)
            if state.requiresAssist ~= nil then
                state.unitCanAssist = GetAuraTrackingUnitCanAssist(state.unit, state.requiresAssist)
                shouldShow = shouldShow and state.unitCanAssist == state.requiresAssist
            end
            state.container:SetEnabled(shouldShow)
            state.container:SetShown(shouldShow)
            state.anchorFrame:SetShown(shouldShow)
        end
    end
    for unitSetKey in pairs(self.AuraTrackingUnitSets or {}) do
        self:LayoutAuraTrackingUnitSet(unitSetKey)
    end
    self:LayoutAuraTrackingAttachments()
    self:RefreshAuraMatrixVisibility()
end

local function BuildAuraTracking(self, reconfigureButtons)
    self.AuraTrackingStateOrder = {}
    self.AuraTrackingUnitSets = {}
    self.AuraTrackingAttachmentGroups, self.AuraTrackingAttachmentGroupsBySettings = self:GetAuraTrackingAttachmentGroups()
    local playerControlLost = self.AuraTrackingPlayerVehicleDisabled or UnitHasVehicleUI("player")

    for _, state in pairs(self.AuraTrackingState or {}) do
        state.active = false
        -- Keep display edits pending for disabled trackers until they can refresh their buttons.
        if reconfigureButtons then state.buttonSettingsDirty = true end
    end

    InitAuraTrackingContainer(self, "player", NSRT.AuraTrackingSettings.Player, "Player", reconfigureButtons)
    InitAuraTrackingContainer(self, "player", NSRT.AuraTrackingSettings.External, "External", reconfigureButtons)

    local matrixSettings = NSRT.AuraTrackingSettings.AuraMatrix
    if matrixSettings.enabled and self:EvaluateAuraTrackingLoad(matrixSettings) then
        if not self:Restricted() or not self.AuraMatrixAnchor then
            self:UpdateAuraMatrixAnchor(matrixSettings)
        end
        for _, row in ipairs(AuraMatrixRows) do
            if row.unit ~= "target" or not matrixSettings.DisableTargetTracking then
                InitAuraTrackingContainer(self, row.unit, matrixSettings, row.key, reconfigureButtons, nil, row)
            end
        end
    end

    local rosterRefreshStates = {}
    local tracksPlayer = false
    for index, settings in ipairs(NSRT.AuraTrackingSettings.Custom or {}) do
        -- Prepare phase-gated trackers at pull so a phase change can just toggle visibility.
        if settings.enabled and self:EvaluateAuraTrackingLoad(settings, false, true) then
            coroutine.yield()
            local key = "Custom" .. index
            local units, needsRosterUpdate = ResolveAuraTrackingUnits(self, settings)
            local isCustomCotank = type(settings.Unit) == "string" and string.lower(strtrim(settings.Unit)) == "cotank"
            if needsRosterUpdate then
                rosterRefreshStates[#rosterRefreshStates + 1] = {
                    key = key,
                    settings = settings,
                    multiTank = isCustomCotank,
                }
            end
            if isCustomCotank then
                InitAuraTrackingTankSet(self, settings, key, reconfigureButtons)
            else
                local unitSetKey = key .. "Units"
                local unitSet = { settings = settings, states = {} }
                self.AuraTrackingUnitSets[unitSetKey] = unitSet
                for unitIndex, unit in ipairs(units) do
                    if unit == "player" then tracksPlayer = true end
                    local state = InitAuraTrackingContainer(self, unit, settings, key .. "Unit" .. unitIndex, reconfigureButtons, #units > 1 and unitSetKey)
                    if state then
                        unitSet.states[#unitSet.states + 1] = state
                    end
                end
            end
        end
    end

    if self:ShouldTrackCoTank() then
        InitAuraTrackingTankSet(self, NSRT.AuraTrackingSettings.Tank, "Tank", reconfigureButtons)
    end

    for _, key in ipairs(self.AuraTrackingStateOrder) do
        local state = self.AuraTrackingState[key]
        local settings = state and state.settings
        if state and state.active and not state.configurationDeferred and settings and not AuraMatrixRowsByKey[key] and settings.CustomAnchorFrame and settings.CustomAnchorFrame:sub(1, #AURA_TRACKING_FRAME_ANCHOR_PREFIX) == AURA_TRACKING_FRAME_ANCHOR_PREFIX then
            local anchorFrame = GetAuraTrackingAnchorFrame(self, settings, UIParent, state.anchorFrame)
            state.anchorFrame:ClearAllPoints()
            state.anchorFrame:SetPoint(settings.Anchor or "CENTER", anchorFrame, settings.relativeTo or "CENTER", settings.xOffset or 0, settings.yOffset or 0)
            state.container:ClearAllPoints()
            local containerAnchorPoint = GetAuraTrackingContainerAnchorPoint(state.layoutSettings or settings)
            state.container:SetPoint(containerAnchorPoint, state.anchorFrame, containerAnchorPoint, 0, 0)
        end
    end

    for _, state in pairs(self.AuraTrackingState or {}) do
        if not state.active then
            if state.container then
                state.container:SetEnabled(false)
                state.container:Hide()
            end
            if state.anchorFrame then
                state.anchorFrame:Hide()
            end
        end
    end

    local statesBySettings = {}
    self.AuraTrackingAttachmentAnchors = self.AuraTrackingAttachmentAnchors or setmetatable({}, {__mode = "k"})
    for index, stateKey in ipairs(self.AuraTrackingStateOrder) do
        local state = self.AuraTrackingState[stateKey]
        local states = statesBySettings[state.sourceSettings]
        if self.AuraTrackingAttachmentGroupsBySettings[state.sourceSettings] then
            if not states then
                states = {}
                statesBySettings[state.sourceSettings] = states
            end
            states[#states + 1] = state
        end
    end
    for index, group in ipairs(self.AuraTrackingAttachmentGroups) do
        local anchor = self.AuraTrackingAttachmentAnchors[group.settings]
        local newAnchor = not anchor
        if newAnchor then anchor = CreateFrame("Frame", nil, self.NSRTFrame) end
        self.AuraTrackingAttachmentAnchors[group.settings] = anchor
        group.anchorFrame = anchor
        if newAnchor or not self:Restricted() then
            anchor:SetSize(group.settings.Width, group.settings.Height)
            SetAuraTrackingPoint(anchor, group.settings, UIParent)
        end
        for entryIndex, entry in ipairs(group.entries) do
            for stateIndex, state in ipairs(statesBySettings[entry.settings] or {}) do
                group.states[#group.states + 1] = state
            end
        end
    end

    if playerControlLost then
        SetAuraTrackingPlayerVehicleState(self, true)
    end

    -- Existing Matrix rows can be re-enabled in combat after a full init left them inactive.
    local matrixPlayerState = self.AuraTrackingState and self.AuraTrackingState.AuraMatrixplayer1
    local matrixTargetState = self.AuraTrackingState and self.AuraTrackingState.AuraMatrixtarget1
    AuraTrackingUnitRefreshStates = {
        target = {},
        focus = {},
        mouseover = {},
        boss = {},
        roster = rosterRefreshStates,
        playerControl = false,
        raidExcludesPlayer = false,
    }
    if (NSRT.AuraTrackingSettings.Player and NSRT.AuraTrackingSettings.Player.enabled)
        or (NSRT.AuraTrackingSettings.External and NSRT.AuraTrackingSettings.External.enabled)
        or matrixSettings.enabled or matrixPlayerState or tracksPlayer then
        AuraTrackingUnitRefreshStates.playerControl = true
    end

    if self.AuraTrackingState then
        for _, state in pairs(self.AuraTrackingState) do
            if state.container and state.active and type(state.unit) == "string" then
                local unit = string.lower(state.unit)
                if state.definition and state.definition.excludePlayerFromRaid then
                    AuraTrackingUnitRefreshStates.raidExcludesPlayer = true
                end
                if unit == "target" or unit == "focus" or unit == "mouseover" then
                    AuraTrackingUnitRefreshStates[unit][#AuraTrackingUnitRefreshStates[unit] + 1] = state
                elseif unit:match("^boss%d+$") then
                    AuraTrackingUnitRefreshStates.boss[#AuraTrackingUnitRefreshStates.boss + 1] = state
                end
            end
        end
    end

    if #AuraTrackingUnitRefreshStates.target > 0 or #AuraTrackingUnitRefreshStates.focus > 0 or #AuraTrackingUnitRefreshStates.mouseover > 0 or #AuraTrackingUnitRefreshStates.boss > 0 or #AuraTrackingUnitRefreshStates.roster > 0 or AuraTrackingUnitRefreshStates.playerControl or AuraTrackingUnitRefreshStates.raidExcludesPlayer then
        if not AuraTrackingUnitRefreshFrame then
            AuraTrackingUnitRefreshFrame = CreateFrame("Frame")
            AuraTrackingUnitRefreshFrame:SetScript("OnEvent", function(_, event, unit)
                if NSI.IsBuilding then return end
                if event == "GROUP_ROSTER_UPDATE" then
                    NSI:UpdateAuraTrackingEncounterVisibility()
                    return
                end
                if event == "PLAYER_TARGET_CHANGED" or event == "UNIT_FACTION" or event == "UNIT_FLAGS" or event == "PLAYER_ENTERING_WORLD" then
                    NSI:RefreshAuraMatrixVisibility(event == "PLAYER_TARGET_CHANGED")
                end
                if event == "UNIT_ENTERED_VEHICLE" then
                    if AuraTrackingVehicleStateTimer then
                        AuraTrackingVehicleStateTimer:Cancel()
                        AuraTrackingVehicleStateTimer = nil
                    end
                    NSI.AuraTrackingPlayerVehicleDisabled = true
                    SetAuraTrackingPlayerVehicleState(NSI, true)
                    return
                elseif event == "UNIT_EXITED_VEHICLE" or event == "PLAYER_ENTERING_WORLD" then
                    if AuraTrackingVehicleStateTimer then
                        AuraTrackingVehicleStateTimer:Cancel()
                    end
                    local checks = 0
                    AuraTrackingVehicleStateTimer = C_Timer.NewTicker(0.1, function(timer)
                        checks = checks + 1
                        if checks < 5 or UnitHasVehicleUI("player") then
                            if checks >= 20 then
                                timer:Cancel()
                                AuraTrackingVehicleStateTimer = nil
                            end
                            return
                        end
                        timer:Cancel()
                        AuraTrackingVehicleStateTimer = nil
                        NSI.AuraTrackingPlayerVehicleDisabled = nil
                        SetAuraTrackingPlayerVehicleState(NSI, false)
                    end)
                    return
                end
                local states
                if event == "PLAYER_TARGET_CHANGED" then
                    states = AuraTrackingUnitRefreshStates.target
                elseif event == "PLAYER_FOCUS_CHANGED" then
                    states = AuraTrackingUnitRefreshStates.focus
                elseif event == "UPDATE_MOUSEOVER_UNIT" then
                    states = AuraTrackingUnitRefreshStates.mouseover
                elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
                    states = AuraTrackingUnitRefreshStates.boss
                end
                if not states then return end

                local unitSetsToLayout = {}
                for _, state in ipairs(states) do
                    if state.container and state.active and event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
                        local shouldShow = state.settings.enabled and NSI:EvaluateAuraTrackingLoad(state.settings) and UnitExists(state.unit)
                        if state.requiresAssist ~= nil then
                            state.unitCanAssist = GetAuraTrackingUnitCanAssist(state.unit, state.requiresAssist)
                            shouldShow = shouldShow and state.unitCanAssist == state.requiresAssist
                        end
                        state.container:SetEnabled(shouldShow)
                        state.container:SetShown(shouldShow)
                        state.anchorFrame:SetShown(shouldShow)
                    elseif state.container and state.active and state.requiresAssist ~= nil then
                        local unitCanAssist = GetAuraTrackingUnitCanAssist(state.unit, state.requiresAssist)
                        if state.unitCanAssist ~= unitCanAssist then
                            state.unitCanAssist = unitCanAssist
                            local shouldShow = state.settings.enabled and NSI:EvaluateAuraTrackingLoad(state.settings)
                            shouldShow = shouldShow and unitCanAssist == state.requiresAssist
                            state.container:SetEnabled(shouldShow)
                            state.container:SetShown(shouldShow)
                            state.anchorFrame:SetShown(shouldShow)
                        end
                    end
                    if state.container and state.active and state.container:IsShown() and state.container:IsEnabled() then
                        if state.customAuraGroupKey then
                            SetAuraTrackingGroupMaxFrameCount(state, state.customAuraGroupKey, GetAuraTrackingCustomFrameLimit(state.settings, state.unit))
                        end
                        state.container:UpdateAllAuras()
                    end
                    if state.unitSetKey then
                        unitSetsToLayout[state.unitSetKey] = true
                    end
                end
                for unitSetKey in pairs(unitSetsToLayout) do
                    NSI:LayoutAuraTrackingUnitSet(unitSetKey)
                end
                NSI:LayoutAuraTrackingAttachments()
            end)
        end
        AuraTrackingUnitRefreshFrame:UnregisterAllEvents()
        if #AuraTrackingUnitRefreshStates.target > 0 or matrixTargetState then
            AuraTrackingUnitRefreshFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
        end
        if matrixTargetState or matrixSettings.enabled and not matrixSettings.DisableTargetTracking then
            AuraTrackingUnitRefreshFrame:RegisterUnitEvent("UNIT_FACTION", "target")
            AuraTrackingUnitRefreshFrame:RegisterUnitEvent("UNIT_FLAGS", "target")
        end
        if #AuraTrackingUnitRefreshStates.focus > 0 then
            AuraTrackingUnitRefreshFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
        end
        if #AuraTrackingUnitRefreshStates.mouseover > 0 then
            AuraTrackingUnitRefreshFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
        end
        if #AuraTrackingUnitRefreshStates.boss > 0 then
            AuraTrackingUnitRefreshFrame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
        end
        if AuraTrackingUnitRefreshStates.raidExcludesPlayer then
            AuraTrackingUnitRefreshFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
        end
        if AuraTrackingUnitRefreshStates.playerControl then
            AuraTrackingUnitRefreshFrame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
            AuraTrackingUnitRefreshFrame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
            AuraTrackingUnitRefreshFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        end
    elseif AuraTrackingUnitRefreshFrame then
        AuraTrackingUnitRefreshFrame:UnregisterAllEvents()
    end
    self:UpdateAuraTrackingEncounterVisibility(true)
end

function NSI:InitAuraTracking(allowRestrictedCreate, reconfigureButtons)
    if self.IsBuilding then return end
    self:EnsureBuiltinAuraTrackings()
    reconfigureButtons = reconfigureButtons or self.PendingAuraTrackingReconfigure
        or (AuraTrackingBuildFrame and AuraTrackingBuildFrame.reconfigureButtons)
    local restricted = self:Restricted()
    if restricted and not allowRestrictedCreate then
        self.PendingAuraTrackingUpdate = true
        self.PendingAuraTrackingReconfigure = self.PendingAuraTrackingReconfigure or reconfigureButtons
        self:RefreshAuraMatrixVisibility()
        return
    end

    self.PendingAuraTrackingUpdate = restricted or nil
    self.PendingAuraTrackingReconfigure = restricted and reconfigureButtons or nil
    if not AuraTrackingBuildFrame then
        AuraTrackingBuildFrame = CreateFrame("Frame")
        AuraTrackingBuildFrame:SetScript("OnUpdate", function(frame)
            if self.IsBuilding then return end
            if self:Restricted() then
                self.PendingAuraTrackingUpdate = true
                self.PendingAuraTrackingReconfigure = self.PendingAuraTrackingReconfigure or frame.reconfigureButtons
                if not frame.allowRestrictedCreate then
                    frame.buildCoroutine = nil
                    frame:Hide()
                    return
                end
            end
            -- Limit container setup across all trackers, including raid units and Matrix rows.
            for index = 1, 3 do
                local ok, errorMessage = coroutine.resume(frame.buildCoroutine)
                if not ok or coroutine.status(frame.buildCoroutine) == "dead" then
                    frame.buildCoroutine = nil
                    frame.reconfigureButtons = nil
                    frame:Hide()
                    if not ok then error(errorMessage, 0) end
                    break
                end
            end
        end)
    end
    -- A newer refresh replaces unfinished work and keeps its pending display edits.
    AuraTrackingBuildFrame.buildCoroutine = coroutine.create(function()
        BuildAuraTracking(self, reconfigureButtons)
    end)
    AuraTrackingBuildFrame.allowRestrictedCreate = allowRestrictedCreate
    AuraTrackingBuildFrame.reconfigureButtons = reconfigureButtons
    AuraTrackingBuildFrame:Show()
end

function NSI:InitAuraSystem(firstcall, reconfigureButtons)
    if firstcall then
        self.PendingInitialAuraTracking = true
        C_Timer.After(2, function()
            if not self.PendingInitialAuraTracking then return end
            self.PendingInitialAuraTracking = nil
            self:InitAuraTracking(true, reconfigureButtons)
        end)
        return
    end
    self.PendingInitialAuraTracking = nil
    self:InitAuraTracking(true, reconfigureButtons)
end

local function BuildAuraTrackingPreviewEntries(settings, key, fallbackTexture)
    local entries = {}
    local definition = NSI.AuraTrackingBossBuiltins[settings.builtin]
    local spellLabels = definition and definition.spellLabels
    local previewData = GetAuraTrackingPreviewData(key)
    local spellIDs = spellLabels and settings.SpellIDs
        or (definition and definition.previewSpellIDs)
        or (previewData and previewData.previewSpellIDs or GetAuraTrackingSpellIDs(settings, key))
    local limit = math.min(spellLabels and #spellIDs or GetAuraTrackingDisplayLimit(settings), 20)
    local circleDuration
    if settings.DisplayType == "Circle" then
        local maxDuration = settings.TrackingMode == "Filters" and settings.CandidateFilters and settings.CandidateFilters.MaxDuration
        circleDuration = type(maxDuration) == "number" and maxDuration > 0 and math.min(maxDuration, 20) or math.random(5, 20)
    end
    if not spellLabels then
        spellIDs = CopyTable(spellIDs)
        for i = #spellIDs, 2, -1 do
            local j = math.random(i)
            spellIDs[i], spellIDs[j] = spellIDs[j], spellIDs[i]
        end
    end
    for i = 1, limit do
        local texture = fallbackTexture
        local spellID
        if #spellIDs > 0 then
            spellID = spellIDs[((i - 1) % #spellIDs) + 1]
            texture = C_Spell.GetSpellTexture(spellID) or fallbackTexture
        end
        local dispelType
        if i == 1 then
            dispelType = AuraTrackingPreviewNonMagicDispelTypes[math.random(#AuraTrackingPreviewNonMagicDispelTypes)]
        elseif i > 2 and math.random(#AuraTrackingPreviewDispelTypes + 1) > 1 then
            dispelType = AuraTrackingPreviewDispelTypes[math.random(#AuraTrackingPreviewDispelTypes)]
        end
        local spellLabel = spellLabels and spellLabels[spellID]
        entries[#entries + 1] = {
            index = i,
            duration = circleDuration or math.random(10, 120),
            texture = texture,
            name = spellLabel or (spellID and C_Spell.GetSpellName(spellID) or NSI:Loc("Aura Name")),
            spellLabel = spellLabel,
            dispelType = dispelType,
        }
    end

    if not spellLabels and settings.SortMode == "LongDurationFirst" then
        table.sort(entries, function(a, b)
            if a.duration == b.duration then return a.index < b.index end
            return a.duration > b.duration
        end)
    elseif not spellLabels and settings.SortMode == "ShortDurationFirst" then
        table.sort(entries, function(a, b)
            if a.duration == b.duration then return a.index < b.index end
            return a.duration < b.duration
        end)
    end

    return entries
end

local function StartAuraTrackingPreviewTimer(self, key)
    StopAuraTrackingPreviewTimer(self, key)
    local previewData = GetAuraTrackingPreviewData(key)
    if not previewData then return end
    local settings = NSI:GetAuraTrackingSettings(key)
    local durationColor = settings.DurationColor or {1, 1, 0.25, 1}
    local thresholdColor = settings.DurationThresholdColor or {1, 0, 0, 1}
    local colorUnderThreshold = settings.ColorDurationUnderThreshold
    local durationThreshold = math.max(tonumber(settings.ColorDurationThreshold) or 3, 0.1)
    local timerKey = previewData.timerKey
    self[timerKey] = C_Timer.NewTicker(settings.HideDurationText and settings.DisplayType ~= "Bar" and 1 or 0.05, function()
        local now = GetTime()
        local iconKey = previewData.iconKey
        local secondIconKey = previewData.secondIconKey
        for listIndex = 1, 2 do
            local icons = self[listIndex == 1 and iconKey or secondIconKey]
            if icons then
                for _, frame in ipairs(icons) do
                    if frame:IsShown() and frame.PreviewExpires then
                        local remaining = math.max(0, frame.PreviewExpires - now)
                        if remaining <= 0 then
                            self:PreviewAuraTracking(key, true)
                            return
                        end
                        if not settings.HideDurationText and frame.Duration then
                            frame.Duration:SetText((frame.PreviewDurationPrefix or "") .. FormatAuraTrackingDuration(remaining, settings))
                            if colorUnderThreshold and remaining < durationThreshold then
                                frame.Duration:SetTextColor(unpack(thresholdColor))
                            else
                                frame.Duration:SetTextColor(unpack(durationColor))
                            end
                        end
                        if settings.DisplayType == "Bar" then
                            frame.visualRegions.bar:SetValue(settings.BarInvertFill and frame.PreviewDuration - remaining or remaining)
                        end
                    end
                end
            end
        end
    end)
end

local function UpdateAuraTrackingPreviewFrame(self, frame, settings, key, entry, index, fontPath, previewData, previewUnitName, previewSourceName)
    local duration, dispelType, spellLabel = entry.duration, entry.dispelType, entry.spellLabel
    local displayType = settings.DisplayType or "Icon"
    local durationColor = settings.DurationColor or {1, 1, 0.25, 1}
    local thresholdColor = settings.DurationThresholdColor or {1, 0, 0, 1}
    fontPath = fontPath or GetAuraTrackingFontPath(self, settings)
    local now = GetTime()
    duration = duration or 10
    frame.PreviewDuration = duration
    frame.PreviewExpires = now + duration
    frame:SetSize(settings.Width, settings.Height)
    frame.Icon:SetTexture(entry.texture)
    local zoom = ((settings.Zoom or 0) * 0.25) / 100
    frame.Icon:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)

    if not frame.BorderOverlay then
        frame.BorderOverlay = CreateFrame("Frame", nil, frame)
        frame.BorderOverlay:SetAllPoints(frame)
        frame.BorderOverlay:EnableMouse(false)
    end
    local followSwipe = IsAuraTrackingBorderFollowingSwipe(settings)
    local borderLevel = frame:GetFrameLevel() + (followSwipe and 0 or 2)
    frame.Border, frame.BorderParent = UpdateAuraTrackingBorderLayer(
        frame.BorderOverlay, borderLevel, frame.Border, frame.BorderParent,
        (displayType == "Icon" or displayType == "Bar") and settings.BorderSize or 0, settings.BorderColor
    )

    if displayType == "Icon" and AuraTrackingWantsDispelBorder(settings, key) and dispelType then
        if not frame.DispelOverlay then
            frame.DispelOverlay = CreateFrame("Frame", nil, frame)
            frame.DispelOverlay:SetAllPoints(frame.Icon)
        end
        frame.DispelOverlay:SetFrameLevel(frame:GetFrameLevel() + (followSwipe and 1 or 3))
        frame.DispelOverlay:ClearAllPoints()
        frame.DispelOverlay:SetAllPoints(frame.Icon)
        frame.DispelOverlay:Show()
        if AuraTrackingUsesCustomDispelBorder(settings) then
            if not frame.CustomDispelBorder then
                frame.CustomDispelBorder = CreateAuraTrackingBorder(frame.DispelOverlay)
            end
            UpdateAuraTrackingBorder(frame.CustomDispelBorder, frame.DispelOverlay, settings.DispelBorderSize, {1, 1, 1, 1})
            local color = GetAuraTrackingDispelBorderColors()[dispelType]
            for _, texture in pairs(frame.CustomDispelBorder) do
                texture:SetVertexColor(color:GetRGBA())
            end
        elseif frame.CustomDispelBorder then
            for _, texture in pairs(frame.CustomDispelBorder) do texture:Hide() end
        end
        if AuraTrackingUsesCustomDispelIcon(settings) then
            if not frame.DispelIconOverlay then
                frame.DispelIconOverlay = CreateFrame("Frame", nil, frame)
                frame.DispelIconOverlay:SetAllPoints(frame.Icon)
            end
            frame.DispelIconOverlay:SetFrameLevel(frame:GetFrameLevel() + (followSwipe and 3 or 4))
            if not frame.CustomDispelIcon then
                frame.CustomDispelIcon = frame.DispelIconOverlay:CreateTexture(nil, "OVERLAY")
            end
            local iconSize = math.min(settings.Width, settings.Height) * 0.35
            frame.CustomDispelIcon:ClearAllPoints()
            frame.CustomDispelIcon:SetPoint("TOPRIGHT", frame.DispelIconOverlay, "TOPRIGHT", -2, -2)
            frame.CustomDispelIcon:SetSize(iconSize, iconSize)
            AuraUtil.SetAuraDispelTypeIcon(frame.CustomDispelIcon, dispelType)
            frame.CustomDispelIcon:Show()
        elseif frame.CustomDispelIcon then
            frame.CustomDispelIcon:Hide()
        end
    else
        HideAuraTrackingPreviewDispelRegions(frame)
    end

    if not frame.TextOverlay then
        frame.TextOverlay = CreateFrame("Frame", nil, frame)
        frame.TextOverlay:SetAllPoints(frame)
    end
    frame.TextOverlay:SetFrameLevel(frame:GetFrameLevel() + 3)
    frame.visualRegions = frame.visualRegions or {icon = frame.Icon, textOverlay = frame.TextOverlay}
    local useSwipe, durationPrefix = select(2, ConfigureAuraTrackingVisual(self, frame, frame.visualRegions, settings, settings.Width, settings.Height, spellLabel))
    frame.PreviewDurationPrefix = durationPrefix
    if settings.HideStackText then
        if frame.Stack then
            frame.Stack:SetText("")
            frame.Stack:Hide()
        end
    else
        local stack = EnsureAuraTrackingFontString(frame, "Stack")
        stack:ClearAllPoints()
        local stackAnchorPoint = settings.StackAnchorPoint or "BOTTOMRIGHT"
        stack:SetPoint(stackAnchorPoint, displayType == "Bar" and frame.visualRegions.bar or frame, stackAnchorPoint, settings.StackXOffset, settings.StackYOffset)
        stack:SetFont(fontPath, settings.StackFontSize, settings.TextFontFlags)
        stack:SetTextColor(unpack(settings.StackColor))
        stack:SetText(index)
        stack:Show()
    end

    if settings.HideDurationText then
        if frame.Duration then
            frame.Duration:SetText("")
            frame.Duration:Hide()
        end
    else
        local durationText = EnsureAuraTrackingFontString(frame, "Duration")
        PositionAuraTrackingDuration(durationText, frame, frame.visualRegions, settings, spellLabel, durationPrefix)
        durationText:SetFont(fontPath, settings.DurationFontSize, settings.TextFontFlags)
        durationText:SetTextColor(unpack(durationColor))
        durationText:SetText((durationPrefix or "") .. FormatAuraTrackingDuration(duration, settings))
        if settings.ColorDurationUnderThreshold and duration < math.max(tonumber(settings.ColorDurationThreshold) or 3, 0.1) then
            durationText:SetTextColor(unpack(thresholdColor))
        else
            durationText:SetTextColor(unpack(durationColor))
        end
        durationText:Show()
    end

    local isCustom = tostring(key):match("^Custom") and true or false
    local isGroupUnitTracking = isCustom and self:IsAuraTrackingGroupUnitInput(settings.Unit)
    local isCotankTracking = settings.Unit and string.lower(strtrim(settings.Unit)) == "cotank"
    local showCasterName = (key == "External" or isCustom) and settings.NameEnabled and not isGroupUnitTracking
    if showCasterName then
        local casterName = EnsureAuraTrackingFontString(frame, "CasterName")
        PositionAuraTrackingUnitName(casterName, frame, settings)
        casterName:SetFont(fontPath, settings.NameFontSize or settings.StackFontSize, settings.TextFontFlags)
        casterName:SetText(previewSourceName or "")
        casterName:Show()
    elseif frame.CasterName then
        frame.CasterName:SetText("")
        frame.CasterName:Hide()
    end

    local showUnitName = (key == "Tank" or isCotankTracking) and settings.NameEnabled
        or isCustom and isGroupUnitTracking and settings.UnitNameEnabled
    if showUnitName then
        local unitName = EnsureAuraTrackingFontString(frame, "UnitName")
        PositionAuraTrackingUnitName(unitName, frame, settings)
        unitName:SetFont(fontPath, settings.NameFontSize or settings.StackFontSize, settings.TextFontFlags)
        unitName:SetText(previewUnitName or NSAPI:Shorten(previewData and previewData.unit or "player", nil, false, "GlobalNickNames") or "")
        unitName:Show()
    elseif frame.UnitName then
        frame.UnitName:SetText("")
        frame.UnitName:Hide()
    end
    if useSwipe then frame.visualRegions.cooldown:SetCooldown(now, duration) end
    if displayType == "Bar" then
        frame.visualRegions.bar:SetMinMaxValues(0, duration)
        frame.visualRegions.bar:SetValue(settings.BarInvertFill and 0 or duration)
    end
    if not spellLabel and settings.AuraNameEnabled then
        frame.visualRegions.auraName:SetText(entry.name)
    end
end

GetAuraTrackingPreviewOffset = function(settings, growDirection, index, entryCount, layoutSettings)
    layoutSettings = layoutSettings or settings
    local perLine = layoutSettings.AurasPerRowColumn or 20
    local indexInLine = (index - 1) % perLine
    local lineIndex = math.floor((index - 1) / perLine)
    local width = settings.Width
    local height = settings.Height
    local spacing = layoutSettings.Spacing or 0
    local gridSpacing = layoutSettings.GridSpacing ~= nil and layoutSettings.GridSpacing or spacing
    local xOffset = 0
    local yOffset = 0

    if growDirection == "RIGHT" or growDirection == "LEFT" or growDirection == "CENTER_HORIZONTAL" then
        if growDirection == "CENTER_HORIZONTAL" then
            local lineStart = lineIndex * perLine + 1
            local lineCount = math.min(perLine, entryCount - lineStart + 1)
            xOffset = (indexInLine - (lineCount - 1) / 2) * (width + spacing)
        else
            local direction = growDirection == "RIGHT" and 1 or -1
            xOffset = indexInLine * (width + spacing) * direction
        end
    elseif growDirection == "CENTER_VERTICAL" then
        local lineStart = lineIndex * perLine + 1
        local lineCount = math.min(perLine, entryCount - lineStart + 1)
        yOffset = -(indexInLine - (lineCount - 1) / 2) * (height + spacing)
    else
        local direction = growDirection == "UP" and 1 or -1
        yOffset = indexInLine * (height + spacing) * direction
    end

    local gridGrowDirection = layoutSettings.GridGrowDirection or "UP"
    if gridGrowDirection == "LEFT" then
        xOffset = xOffset - lineIndex * (width + gridSpacing)
    elseif gridGrowDirection == "RIGHT" then
        xOffset = xOffset + lineIndex * (width + gridSpacing)
    elseif gridGrowDirection == "UP" then
        yOffset = yOffset + lineIndex * (height + gridSpacing)
    elseif gridGrowDirection == "DOWN" then
        yOffset = yOffset - lineIndex * (height + gridSpacing)
    end

    return xOffset, yOffset
end

function NSI:PreviewAuraTracking(key, show, individualPreview)
    if self.IsBuilding then return end
    local settings = self:GetAuraTrackingSettings(key)
    if key == "AuraMatrix" then
        self.AuraMatrixPreviewActive = show and true or false
        self:UpdateAuraMatrixAnchor(settings)
        for _, row in ipairs(AuraMatrixRows) do
            self:PreviewAuraTracking(row.key, show and (row.unit ~= "target" or not settings.DisableTargetTracking))
        end
        if not show then self:InitAuraTracking() end
        return
    end
    local previewData = GetAuraTrackingPreviewData(key)
    if not settings or not previewData then return end
    if not individualPreview and not previewData.matrixRow then
        self.AuraTrackingPreviewRequests = self.AuraTrackingPreviewRequests or {}
        self.AuraTrackingPreviewRequests[key] = show and true or nil
        local groupsBySettings = select(2, self:GetAuraTrackingAttachmentGroups())
        local displays, layouts = {}, {}
        for requestedKey in pairs(self.AuraTrackingPreviewRequests) do
            local requestedSettings = self:GetAuraTrackingSettings(requestedKey)
            local group = groupsBySettings[requestedSettings]
            if group then
                for index, entry in ipairs(group.entries) do displays[entry.settingsKey] = true end
            elseif requestedSettings then
                displays[requestedKey] = true
            end
        end
        for displayKey in pairs(self.AuraTrackingPreviewDisplays or {}) do
            if not displays[displayKey] then self:PreviewAuraTracking(displayKey, false, true) end
        end
        local requestedGroup = groupsBySettings[settings]
        for displayKey in pairs(displays) do
            local displaySettings = self:GetAuraTrackingSettings(displayKey)
            local displayGroup = groupsBySettings[displaySettings]
            layouts[displayKey] = displayGroup and displayGroup.settings or displaySettings
            if not (self.AuraTrackingPreviewDisplays and self.AuraTrackingPreviewDisplays[displayKey])
                or not self.AuraTrackingPreviewLayouts or self.AuraTrackingPreviewLayouts[displayKey] ~= layouts[displayKey]
                or show and (displayKey == key or requestedGroup and displayGroup == requestedGroup) then
                self:PreviewAuraTracking(displayKey, true, displayGroup and displayGroup.settings or true)
            end
        end
        self.AuraTrackingPreviewDisplays = displays
        self.AuraTrackingPreviewLayouts = layouts
        self:LayoutAuraTrackingAttachmentPreviews()
        if not show then self:InitAuraTracking() end
        return
    end
    local frameKey = previewData.frameKey
    local layoutSettings = type(individualPreview) == "table" and individualPreview or settings
    local iconKey = previewData.iconKey
    local texture = previewData.texture

    if not self[frameKey] then
        self[frameKey] = CreateFrame("Frame", nil, self.NSRTFrame)
    end

    local mover = self[frameKey]
    local frameStrata = GetAuraTrackingFrameStrata(settings)
    mover:SetFrameStrata(frameStrata)
    if not show then
        StopAuraTrackingPreviewTimer(self, key)
        MakeAuraTrackingDraggable(self, mover, settings, false)
        mover:Hide()
        if self[iconKey] then
            for _, icon in ipairs(self[iconKey]) do
                icon.PreviewExpires = nil
                icon:Hide()
            end
        end
        if previewData.secondIconKey then
            local secondIconKey = previewData.secondIconKey
            local secondFrameKey = previewData.secondFrameKey
            if self[secondIconKey] then
                for _, icon in ipairs(self[secondIconKey]) do
                    icon.PreviewExpires = nil
                    icon:Hide()
                end
            end
            if self[secondFrameKey] then
                self[secondFrameKey]:Hide()
            end
        end
        if not previewData.matrixRow and not individualPreview then self:InitAuraTracking() end
        return
    end

    mover:SetSize(settings.Width, settings.Height)
    mover:SetScale(1)
    SetAuraTrackingPoint(mover, settings, UIParent, previewData.matrixRow)
    local definition = self.AuraTrackingBossBuiltins[settings.builtin]
    ConfigureAuraTrackingTitle(self, mover, settings, definition and definition.title)
    mover:Show()

    local secondMover
    local secondIconKey
    local isCotankTracking = key == "Tank" or (settings.Unit and string.lower(strtrim(settings.Unit)) == "cotank")
    if previewData.secondFrameKey and settings.OnlyShowFirstTank then
        if self[previewData.secondFrameKey] then
            self[previewData.secondFrameKey]:Hide()
        end
        if self[previewData.secondIconKey] then
            for _, icon in ipairs(self[previewData.secondIconKey]) do
                icon.PreviewExpires = nil
                icon:Hide()
            end
        end
    end
    if isCotankTracking and previewData.secondFrameKey and not settings.OnlyShowFirstTank then
        secondIconKey = previewData.secondIconKey
        secondMover = self[previewData.secondFrameKey]
        if not secondMover then
            secondMover = CreateFrame("Frame", nil, self.NSRTFrame)
            self[previewData.secondFrameKey] = secondMover
        end
        secondMover:SetFrameStrata(frameStrata)
        secondMover:SetSize(settings.Width, settings.Height)
        secondMover:ClearAllPoints()
        local grow = settings.MultiTankGrow or "Same"
        local secondGrow = type(individualPreview) == "table" and layoutSettings.GrowDirection or (grow == "Same" and settings.GrowDirection or grow)
        local xOffset = settings.MultiTankXOffset
        local yOffset = settings.MultiTankYOffset
        if xOffset == nil then xOffset = settings.Width end
        if yOffset == nil then yOffset = settings.Height end
        secondMover:SetPoint("CENTER", mover, "CENTER", xOffset, yOffset)
        secondMover:Show()
        if not self[secondIconKey] then self[secondIconKey] = {} end
        secondMover.GrowDirection = secondGrow
    end

    MakeAuraTrackingDraggable(self, mover, settings, not previewData.matrixRow, key)

    if not self[iconKey] then self[iconKey] = {} end
    local fontPath = GetAuraTrackingFontPath(self, settings)
    local previewUnit = previewData and previewData.unit or "player"
    local previewPlayerName = UnitName(previewUnit) or previewUnit
    local previewClass = select(2, UnitClass(previewUnit))
    local previewColor = GetClassColorObj(previewClass)
    local previewSourceName = previewPlayerName
    if previewColor then
        previewSourceName = previewColor:WrapTextInColorCode(previewSourceName)
    end
    local firstPreviewName = previewPlayerName
    local secondPreviewName
    local firstPreviewSuffix
    local secondPreviewSuffix
    if isCotankTracking then
        local cotankPreviewName = NSAPI:Shorten(previewUnit, settings.NameLength or 12, false, "GlobalNickNames") or previewPlayerName
        firstPreviewName = cotankPreviewName
        secondPreviewName = cotankPreviewName
        firstPreviewSuffix = " 1"
        secondPreviewSuffix = " 2"
    end
    if previewColor and not isCotankTracking then
        firstPreviewName = previewColor:WrapTextInColorCode(firstPreviewName)
        if secondPreviewName then
            secondPreviewName = previewColor:WrapTextInColorCode(secondPreviewName)
        end
    end
    firstPreviewName = firstPreviewName .. (firstPreviewSuffix or "")
    secondPreviewName = secondPreviewName and (secondPreviewName .. secondPreviewSuffix) or nil
    local entries = BuildAuraTrackingPreviewEntries(settings, key, texture)
    mover.AuraTrackingPreviewCount = #entries
    if secondMover then secondMover.AuraTrackingPreviewCount = #entries end
    for i = 1, 20 do
        if not self[iconKey][i] then
            local frame = CreateFrame("Frame", nil, mover)
            frame:SetFrameStrata(frameStrata)
            frame.Icon = frame:CreateTexture(nil, "ARTWORK")
            frame.Icon:SetAllPoints(frame)
            self[iconKey][i] = frame
        end
        local icon = self[iconKey][i]
        icon:SetFrameStrata(frameStrata)
        local entry = entries[i]
        if entry then
            local xOffset, yOffset = GetAuraTrackingPreviewOffset(settings, layoutSettings.GrowDirection, i, #entries, layoutSettings)
            icon:ClearAllPoints()
            icon:SetPoint("CENTER", mover, "CENTER", xOffset, yOffset)
            UpdateAuraTrackingPreviewFrame(self, icon, settings, key, entry, i, fontPath, previewData, firstPreviewName, previewSourceName)
            icon:Show()
        else
            icon.PreviewExpires = nil
            icon:Hide()
        end
    end
    if secondMover then
        for i = 1, 20 do
            if not self[secondIconKey][i] then
                local frame = CreateFrame("Frame", nil, secondMover)
                frame:SetFrameStrata(frameStrata)
                frame.Icon = frame:CreateTexture(nil, "ARTWORK")
                frame.Icon:SetAllPoints(frame)
                self[secondIconKey][i] = frame
            end
            local icon = self[secondIconKey][i]
            icon:SetFrameStrata(frameStrata)
            local entry = entries[i]
            if entry then
                local xOffset, yOffset = GetAuraTrackingPreviewOffset(settings, secondMover.GrowDirection, i, #entries, layoutSettings)
                icon:ClearAllPoints()
                icon:SetPoint("CENTER", secondMover, "CENTER", xOffset, yOffset)
                UpdateAuraTrackingPreviewFrame(self, icon, settings, key, entry, i, fontPath, previewData, secondPreviewName, previewSourceName)
                icon:Show()
            else
                icon.PreviewExpires = nil
                icon:Hide()
            end
        end
    end
    StartAuraTrackingPreviewTimer(self, key)
end

function NSI:UpdateAuraTrackingDisplay(key)
    if self.IsBuilding then return end
    if self:Restricted() then
        self.PendingAuraTrackingUpdate = true
        self.PendingAuraTrackingReconfigure = true
        if key == "AuraMatrix" then self:RefreshAuraMatrixVisibility() end
        return
    end

    local customPreviewKey = tostring(key or ""):gsub(":", "")
    if self["IsAuraTracking" .. customPreviewKey .. "Preview"] then
        self:PreviewAuraTracking(key, true)
    end

    self:InitAuraTracking(false, true)
end
