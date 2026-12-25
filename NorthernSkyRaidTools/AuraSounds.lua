-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local IsForever = NSI:IsForever()

-- Built-in aura sound entries accept:
-- {spellID = 12345, sound = "SoundName"}                         -- defaults to unit = "player", eventType = "applied"
-- {spellID = 12345, sound = "SoundName", unit = "target"}         -- unit can also be cotank, a player name, raid/party unit, bossN, raid, party, boss, focus, etc.
-- {spellID = 12345, sound = "SoundName", eventType = "removed"}   -- eventType can be "applied", "removed", or "stackGain"
-- Duplicate spell/unit/event combinations are supported; built-in entry keys are assigned automatically.
NSI.AuraSoundCategories = {Raid = {}, Dungeons = {}, Custom = {}}

function NSI:GetAuraSoundKey(spellID, unit, eventType)
    spellID = tonumber(spellID)
    if not spellID then return end
    if not unit then unit = "player" end
    if not eventType or eventType == "" then eventType = "applied" end
    return tostring(spellID) .. ":" .. unit .. ":" .. eventType
end

function NSI:GetNextAuraSoundKey(spellID, unit, eventType)
    local baseKey = self:GetAuraSoundKey(spellID, unit, eventType)
    if not baseKey then return end

    local index = 1
    local key = baseKey .. ":custom:" .. index
    while NSRT.AuraSounds[key] do
        index = index + 1
        key = baseKey .. ":custom:" .. index
    end
    return key
end

function NSI:ResolveAuraSoundUnit(unit)
    if type(unit) ~= "string" or unit == "" then
        return "player"
    end

    unit = strtrim(unit)
    if unit == "" then
        return "player"
    end

    local lower = strlower(unit)
    if lower == "cotank" then
        return self:GetCoTankUnits()[1]
    end

    if lower == "player"
        or lower == "target"
        or lower == "targettarget"
        or lower == "focus"
        or lower == "focustarget"
        or lower:match("^raid%d+$")
        or lower:match("^party%d+$")
        or lower:match("^boss%d+$")
    then
        return lower
    end

    return self:ResolveGroupMemberUnit(unit)
end

function NSI:ResolveAuraSoundUnits(unit)
    if type(unit) == "string" then
        local lower = strlower(strtrim(unit))
        if lower == "cotank" then
            return self:GetCoTankUnits(), nil, true
        end

        local multiUnitCounts = {raid = 40, party = 4, boss = 10}
        local count = multiUnitCounts[lower]
        if count then
            local units = {}
            local playerRaidIndex = lower == "raid" and (UnitInRaid("player") or 0)
            for index = 1, count do
                if index ~= playerRaidIndex then
                    units[#units + 1] = lower .. index
                end
            end
            return units, playerRaidIndex
        end
    end

    local resolvedUnit = self:ResolveAuraSoundUnit(unit)
    return resolvedUnit and {resolvedUnit}
end

local BuiltinKeyCounts = {}
local RemovedAuraSoundKeys = {}
local AuraSoundDefaultLists = {Raid = {}, Dungeons = {}}
local AuraSoundDefaultsBySpellID = {Raid = {}, Dungeons = {}}

function NSI:RegisterAuraSoundCategory(categoryType, category)
    local categories = self.AuraSoundCategories[categoryType]
    local list = AuraSoundDefaultLists[categoryType]
    local defaults = AuraSoundDefaultsBySpellID[categoryType]
    local visibleEntries = {}
    for _, entry in ipairs(category.entries or {}) do
        -- The default list keeps removal markers so old registrations can be cleared.
        if type(entry) ~= "table" or entry.sound ~= "empty" then
            visibleEntries[#visibleEntries + 1] = entry
        end
        if type(entry) == "table" and entry.spellID then
            local unit = entry.unit or "player"
            local eventType = entry.eventType or "applied"
            local baseKey = self:GetAuraSoundKey(entry.spellID, unit, eventType)
            local count = (BuiltinKeyCounts[baseKey] or 0) + 1
            BuiltinKeyCounts[baseKey] = count
            entry.key = entry.key or (count == 1 and baseKey or baseKey .. ":default:" .. count)

            if entry.sound == "empty" then
                RemovedAuraSoundKeys[entry.key] = true
            elseif categoryType == "Raid" or defaults[entry.spellID] == nil then
                defaults[entry.spellID] = entry.sound
            end
            list[#list + 1] = {
                key = entry.key,
                spellID = entry.spellID,
                unit = unit,
                eventType = eventType,
                sound = entry.sound,
                throttleSeconds = entry.throttleSeconds,
            }
        end
    end
    category.entries = visibleEntries
    categories[#categories + 1] = category
end

function NSI:GetAuraSoundDefault(spellID)
    spellID = tonumber(spellID)
    return spellID and (AuraSoundDefaultsBySpellID.Raid[spellID] or AuraSoundDefaultsBySpellID.Dungeons[spellID])
end

local function GetAuraSoundCategory(categoryType, categoryKey)
    local categories = categoryType == "Custom" and NSRT.AuraSounds.CustomCategories or NSI.AuraSoundCategories[categoryType]
    for _, category in ipairs(categories or {}) do
        if category.key == categoryKey then
            return category
        end
    end
end

local function StripSoundColor(sound)
    if type(sound) ~= "string" then return sound end
    return sound:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function GetSoundPath(sound)
    if not NSI.LSM or not sound then return end
    local cleanSound = StripSoundColor(sound)
    local soundPath = NSI.LSM:Fetch("sound", sound, true) or NSI.LSM:Fetch("sound", cleanSound, true)
    if soundPath then return soundPath end

    if not NSI.LSMSoundCache and NSI.CacheSounds then
        NSI:CacheSounds()
    end

    local lsmKey = NSI.LSMSoundCache and (NSI.LSMSoundCache[cleanSound] or NSI.LSMSoundCache[strlower(cleanSound)])
    return lsmKey and NSI.LSM:Fetch("sound", lsmKey, true)
end

local UnitAuraSoundTrigger = Enum.UnitAuraSoundTrigger
local AuraSoundEventTriggers = {
    applied = UnitAuraSoundTrigger.Added,
    stackGain = UnitAuraSoundTrigger.ApplicationsIncreased,
    removed = UnitAuraSoundTrigger.Removed,
}
local CoTankAuraSounds = {}

local function RemoveRegisteredAuraSound(soundID)
    if type(soundID) == "table" then
        for _, id in pairs(soundID) do
            C_UnitAuras.RemoveAuraSound(id)
        end
    elseif soundID then
        C_UnitAuras.RemoveAuraSound(soundID)
    end
end

local function RegisterAuraSound(self, entryKey, units, trigger, spellID, soundPath, throttleSeconds)
    local soundIDs = {}
    local outputChannel = NSRT.AuraSounds.SoundChannel or "Master"
    for _, unitToken in ipairs(units) do
        local soundInfo = {
            unitToken = unitToken,
            spellID = spellID,
            soundFileName = soundPath,
            outputChannel = outputChannel,
            throttleSeconds = throttleSeconds,
        }
        soundIDs[#soundIDs + 1] = C_UnitAuras.AddAuraSound(trigger, soundInfo)
    end
    local count = #soundIDs
    if count < 2 then
        self.AuraSoundIDs[entryKey] = soundIDs[1]
    else
        self.AuraSoundIDs[entryKey] = soundIDs
    end
    return count == #units
end

function NSI:ClearRegisteredAuraSounds()
    for _, soundID in pairs(self.AuraSoundIDs or {}) do
        RemoveRegisteredAuraSound(soundID)
    end
    self.AuraSoundIDs = {}
    self.AuraSoundPlayerRaidIndex = nil
    CoTankAuraSounds = {}
end

function NSI:RebuildAuraSounds(updateDefaults)
    if self:Restricted() then return end
    self:ClearRegisteredAuraSounds()
    if updateDefaults then
        self:ApplyDefaultAuraSounds(false, false, NSRT.AuraSounds.UseDefaultRaidAuraSounds)
        self:ApplyDefaultAuraSounds(false, true, NSRT.AuraSounds.UseDefaultDungeonAuraSounds)
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if RemovedAuraSoundKeys[key] then
            NSRT.AuraSounds[key] = nil
        elseif type(info) == "table" then
            if info.throttleSeconds ~= nil then
                local throttleSeconds = tonumber(info.throttleSeconds)
                if throttleSeconds and throttleSeconds >= 0 then
                    info.throttleSeconds = math.min(throttleSeconds, 5)
                end
            end
            if info.sound then
                self:AddAuraSound(info.spellID, info.sound, key, info.unit, info.eventType, info.throttleSeconds)
            end
        end
    end
end

function NSI:RefreshRaidAuraSounds()
    if not self.AuraSoundIDs or self:Restricted() then return end
    if self.AuraSoundPlayerRaidIndex then
        local playerRaidIndex = UnitInRaid("player") or 0
        if playerRaidIndex ~= self.AuraSoundPlayerRaidIndex then
            self.AuraSoundPlayerRaidIndex = playerRaidIndex
            for key, info in pairs(NSRT.AuraSounds) do
                if type(info) == "table" and info.sound and type(info.unit) == "string" and strlower(strtrim(info.unit)) == "raid" then
                    self:AddAuraSound(info.spellID, info.sound, key, info.unit, info.eventType, info.throttleSeconds)
                end
            end
        end
    end

    if not next(CoTankAuraSounds) then return end
    local units = self:GetCoTankUnits()
    local unitKey = table.concat(units, ",")
    for key, info in pairs(CoTankAuraSounds) do
        if info.unitKey ~= unitKey then
            RemoveRegisteredAuraSound(self.AuraSoundIDs[key])
            local registered = RegisterAuraSound(self, key, units, info.trigger, info.spellID, info.soundPath, info.throttleSeconds)
            info.unitKey = registered and unitKey or nil
        end
    end
end

function NSI:AddAuraSound(spellID, sound, entryKey, unit, eventType, throttleSeconds)
    spellID = tonumber(spellID)
    if not spellID then return end
    if self:Restricted() then return end
    if not self.AuraSoundIDs then self.AuraSoundIDs = {} end
    if entryKey then
        RemoveRegisteredAuraSound(self.AuraSoundIDs[entryKey])
        self.AuraSoundIDs[entryKey] = nil
        CoTankAuraSounds[entryKey] = nil
    end
    if not sound then return end

    local units, playerRaidIndex, isCoTank = self:ResolveAuraSoundUnits(unit)
    if not units or (not entryKey and #units == 0) then return end
    if not eventType or eventType == "" then eventType = "applied" end
    entryKey = entryKey or self:GetAuraSoundKey(spellID, units[1], eventType)
    local saved = NSRT.AuraSounds[entryKey]
    if IsForever and type(saved) == "table" then
        local categoryType = saved.categoryType
        -- Applied defaults are saved without category metadata.
        if categoryType == "Dungeons"
            or (categoryType == "Raid" and not GetAuraSoundCategory(categoryType, saved.categoryKey))
            or (not categoryType and saved.edited == false and not self:GetAuraSoundDefault(spellID))
        then
            return
        end
    end
    local soundPath = GetSoundPath(sound)
    if soundPath and soundPath ~= 1 then
        if playerRaidIndex then self.AuraSoundPlayerRaidIndex = playerRaidIndex end
        local trigger = AuraSoundEventTriggers[eventType] or AuraSoundEventTriggers.applied
        throttleSeconds = tonumber(throttleSeconds)
        if not throttleSeconds or throttleSeconds < 0 then throttleSeconds = 1 end
        throttleSeconds = math.min(throttleSeconds, 5)
        if type(saved) == "table" and saved.throttleSeconds ~= nil then
            saved.throttleSeconds = throttleSeconds
        end
        local registered = RegisterAuraSound(self, entryKey, units, trigger, spellID, soundPath, throttleSeconds)
        if isCoTank then
            CoTankAuraSounds[entryKey] = {
                unitKey = registered and table.concat(units, ",") or nil,
                trigger = trigger,
                spellID = spellID,
                soundPath = soundPath,
                throttleSeconds = throttleSeconds,
            }
        end
    end
end

function NSI:ApplyDefaultAuraSounds(changed, mplus, enabled) -- only registers/unregisters sounds immediately if changed == true.
    local list = mplus and AuraSoundDefaultLists.Dungeons or AuraSoundDefaultLists.Raid
    if enabled == nil then
        enabled = mplus and NSRT.AuraSounds.UseDefaultDungeonAuraSounds or NSRT.AuraSounds.UseDefaultRaidAuraSounds
    end
    for _, defaultInfo in ipairs(list) do
        local spellID = defaultInfo.spellID
        local sound = defaultInfo.sound
        local curSound = NSRT.AuraSounds[defaultInfo.key]
        if RemovedAuraSoundKeys[defaultInfo.key] then
            NSRT.AuraSounds[defaultInfo.key] = nil
            if changed then self:AddAuraSound(spellID, nil, defaultInfo.key, defaultInfo.unit, defaultInfo.eventType) end
        elseif spellID and (not curSound or not curSound.edited) then
            local appliedSound = enabled and ("|cFF4BAAC8"..sound.."|r") or nil
            NSRT.AuraSounds[defaultInfo.key] = {spellID = spellID, unit = defaultInfo.unit or "player", eventType = defaultInfo.eventType or "applied", sound = appliedSound, throttleSeconds = defaultInfo.throttleSeconds, edited = false}
            if changed then self:AddAuraSound(spellID, appliedSound, defaultInfo.key, defaultInfo.unit, defaultInfo.eventType, defaultInfo.throttleSeconds) end
        end
    end
end

function NSI:SaveAuraSound(entryKey, spellID, sound, categoryType, categoryKey, unit, eventType, throttleSeconds)
    spellID = tonumber(spellID)
    if not spellID then return end
    entryKey = entryKey or self:GetNextAuraSoundKey(spellID, unit, eventType)
    if not entryKey then return end
    local oldExisting = NSRT.AuraSounds[entryKey]
    unit = unit or (type(oldExisting) == "table" and oldExisting.unit) or "player"
    eventType = eventType or (type(oldExisting) == "table" and oldExisting.eventType) or "applied"
    if throttleSeconds == nil and type(oldExisting) == "table" then
        throttleSeconds = oldExisting.throttleSeconds
    end

    NSRT.AuraSounds[entryKey] = {
        spellID = spellID,
        unit = unit,
        eventType = eventType,
        sound = sound,
        edited = true,
        categoryType = categoryType or (type(oldExisting) == "table" and oldExisting.categoryType) or nil,
        categoryKey = categoryKey or (type(oldExisting) == "table" and oldExisting.categoryKey) or nil,
    }
    if throttleSeconds ~= nil then
        throttleSeconds = tonumber(throttleSeconds)
        if throttleSeconds and throttleSeconds >= 0 then
            NSRT.AuraSounds[entryKey].throttleSeconds = math.min(throttleSeconds, 5)
            throttleSeconds = NSRT.AuraSounds[entryKey].throttleSeconds
        end
    end
    self:AddAuraSound(spellID, sound, entryKey, unit, eventType, throttleSeconds)
    return entryKey
end

function NSI:ExportAuraSoundCategories(categoryType, categoryKeys, group)
    if type(categoryType) ~= "string" or type(categoryKeys) ~= "table" then return end

    local export = {
        type = "NSRT_AURA_SOUNDS",
        version = 1,
        categoryType = categoryType,
        categories = {},
        groups = {},
        sounds = {},
    }
    local includedCategories, includedSounds = {}, {}
    for _, categoryKey in ipairs(categoryKeys) do
        local category = GetAuraSoundCategory(categoryType, categoryKey)
        if category then
            includedCategories[categoryKey] = category
            if categoryType == "Custom" then
                export.categories[#export.categories + 1] = CopyTable(category)
            else
                export.categories[#export.categories + 1] = {key = category.key}
            end
        end
    end
    if not next(includedCategories) then return end

    if categoryType == "Custom" then
        local groupKeys = {}
        if group then groupKeys[group.key] = group end
        for _, category in pairs(includedCategories) do
            if category.groupKey then
                for _, customGroup in ipairs(NSRT.AuraSounds.CustomGroups or {}) do
                    if customGroup.key == category.groupKey then groupKeys[customGroup.key] = customGroup break end
                end
            end
        end
        for _, customGroup in pairs(groupKeys) do
            export.groups[#export.groups + 1] = CopyTable(customGroup)
        end
    end

    local defaultsEnabled = categoryType == "Dungeons" and NSRT.AuraSounds.UseDefaultDungeonAuraSounds or NSRT.AuraSounds.UseDefaultRaidAuraSounds
    for categoryKey, category in pairs(includedCategories) do
        for _, entry in ipairs(category.entries or {}) do
            if type(entry) == "table" and entry.spellID then
                local unit, eventType = entry.unit or "player", entry.eventType or "applied"
                local key = entry.key or self:GetAuraSoundKey(entry.spellID, unit, eventType)
                local saved = NSRT.AuraSounds[key]
                local info = type(saved) == "table" and CopyTable(saved) or {}
                info.spellID = entry.spellID
                info.unit = info.unit or unit
                info.eventType = info.eventType or eventType
                info.categoryType = categoryType
                info.categoryKey = categoryKey
                if not info.edited then
                    info.sound = defaultsEnabled and entry.sound or nil
                end
                export.sounds[#export.sounds + 1] = {key = key, info = info}
                includedSounds[key] = true
            end
        end
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if not RemovedAuraSoundKeys[key] and type(info) == "table" and info.spellID and info.categoryType == categoryType
            and includedCategories[info.categoryKey] and not includedSounds[key]
        then
            export.sounds[#export.sounds + 1] = {key = key, info = CopyTable(info)}
        end
    end
    return self:EncodeExportData(export, "AuraSound")
end

function NSI:ImportAuraSoundString(text)
    local import = self:DecodeExportData(text, "AuraSound")
    if type(import) ~= "table" or import.type ~= "NSRT_AURA_SOUNDS"
        or type(import.categoryType) ~= "string" or type(import.categories) ~= "table" or type(import.sounds) ~= "table"
    then
        return false
    end

    local categoryKeys = {}
    if import.categoryType == "Custom" then
        for _, group in ipairs(import.groups or {}) do
            if type(group) == "table" and group.key and group.label then
                local found
                for index, existing in ipairs(NSRT.AuraSounds.CustomGroups) do
                    if existing.key == group.key then NSRT.AuraSounds.CustomGroups[index] = CopyTable(group) found = true break end
                end
                if not found then NSRT.AuraSounds.CustomGroups[#NSRT.AuraSounds.CustomGroups + 1] = CopyTable(group) end
                local id = tonumber(group.key:match("^group_(%d+)$"))
                if id then NSRT.AuraSounds.NextCustomGroupID = math.max(NSRT.AuraSounds.NextCustomGroupID or 1, id + 1) end
            end
        end
        for _, category in ipairs(import.categories) do
            if type(category) == "table" and category.key and category.label then
                categoryKeys[category.key] = true
                local found
                for index, existing in ipairs(NSRT.AuraSounds.CustomCategories) do
                    if existing.key == category.key then NSRT.AuraSounds.CustomCategories[index] = CopyTable(category) found = true break end
                end
                if not found then NSRT.AuraSounds.CustomCategories[#NSRT.AuraSounds.CustomCategories + 1] = CopyTable(category) end
                local id = tonumber(category.key:match("^custom_(%d+)$"))
                if id then NSRT.AuraSounds.NextCustomCategoryID = math.max(NSRT.AuraSounds.NextCustomCategoryID or 1, id + 1) end
            end
        end
    else
        for _, category in ipairs(import.categories) do
            if type(category) == "table" and GetAuraSoundCategory(import.categoryType, category.key) then
                categoryKeys[category.key] = true
            end
        end
    end
    if not next(categoryKeys) then return false end

    local keysToRemove = {}
    for categoryKey in pairs(categoryKeys) do
        local category = GetAuraSoundCategory(import.categoryType, categoryKey)
        for _, entry in ipairs(category and category.entries or {}) do
            if type(entry) == "table" and entry.spellID then
                keysToRemove[entry.key or self:GetAuraSoundKey(entry.spellID, entry.unit or "player", entry.eventType or "applied")] = true
            end
        end
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if type(info) == "table" and info.categoryType == import.categoryType and categoryKeys[info.categoryKey] then
            keysToRemove[key] = true
        end
    end
    for key in pairs(keysToRemove) do NSRT.AuraSounds[key] = nil end

    local imported = 0
    for _, entry in ipairs(import.sounds) do
        if type(entry) == "table" and type(entry.key) == "string" and not RemovedAuraSoundKeys[entry.key] and type(entry.info) == "table"
            and tonumber(entry.info.spellID) and categoryKeys[entry.info.categoryKey]
        then
            NSRT.AuraSounds[entry.key] = CopyTable(entry.info)
            imported = imported + 1
        end
    end
    -- Imported defaults remain unedited so they continue following future built-in updates.
    self:ApplyDefaultAuraSounds(false, false, NSRT.AuraSounds.UseDefaultRaidAuraSounds)
    self:ApplyDefaultAuraSounds(false, true, NSRT.AuraSounds.UseDefaultDungeonAuraSounds)
    self:RebuildAuraSounds()
    return true, imported
end

