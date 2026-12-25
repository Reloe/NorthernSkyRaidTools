-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

NSI.EncounterAlerts = NSI.EncounterAlerts or {}

local ID_CHARS = "abcdefghijklmnopqrstuvwxyz0123456789"
function NSI.EncounterAlerts:GenerateAlertID()
    local id = ""
    for _ = 1, 5 do
        local i = math.random(1, #ID_CHARS)
        id = id .. ID_CHARS:sub(i, i)
    end
    return id
end

function NSI:DefaultLoadConditions()
    return {
        Roles   = {},
        Classes = {},
        SpecIDs = {},
        Names = {},
    }
end

local function IsPhaseTimerTable(timerData)
    for _, value in pairs(timerData or {}) do
        if type(value) == "table" then
            return true
        end
    end
    return false
end

-- Builds a flat alert definition for use with AddEncounterAlert.
-- displayType: "Text", "Bar", "Icon", or "Circle"
-- timers: { [phase] = {times...} }
function NSI:MakeEncounterAlert(data, timers)
    local a = {}
    for k, v in pairs(data) do
        a[k] = v
    end

    a.phase = data.phaseTimers and (data.phases or self:GetSortedPhaseKeys(data.phaseTimers)) or (data.phases or data.phase) or 1
    a.phases = nil
    local primaryPhase = self:GetPrimaryPhase(a.phase)
    local group = data.group
    if group and type(group) == "table" then
        group = primaryPhase and group[primaryPhase]
    end
    local name = data.name
    if name and type(name) == "table" then
        name = primaryPhase and name[primaryPhase]
    elseif data.phaseNames and primaryPhase and type(a.phase) ~= "table" then
        name = "P"..primaryPhase.." "..name
    end
    local isEnabled
    if data.enabled ~= nil then
        isEnabled = data.enabled
    end
    local defaultEnabled = isEnabled ~= false
    if isEnabled == nil then
        isEnabled = NSRT.Alerts.ReloeReminders
    end
    a.name = name or data.internalID
    a.group = group
    a.TTSTimer = data.TTSTimer or data.dur
    a.bossID = data.bossID
    a.castDuration = data.castDuration
    a.timerVariance = data.timerVariance
    a.bossEvent = data.bossEvent
    a.timers = timers or data.timers or {}
    if data.loadConditions then
        a.loadConditions = CopyTable(data.loadConditions)
    end
    a.IsAlert = true
    a.ReloeReminder = true
    a.enabled = isEnabled
    a.DefaultEnabled = defaultEnabled
    a.sticky = data.sticky or 0
    return a
end

function NSI:UniqueAlertID(diffTable, ReloeReminder, internalID)
    local id = internalID
    if ReloeReminder and not id then
        NSI:Print("No internalID found for Reloe reminder alert. Aborting", "error")
        return
    elseif not id then
        repeat id = NSI.EncounterAlerts:GenerateAlertID() until not diffTable[id]
    end
    return id
end

local function GetSettingsVersionNumber(version)
    if type(version) == "table" then version = version.versionNumber end
    return type(version) == "number" and version or nil
end

local function GetVersionUpdateSteps(version)
    if type(version) ~= "table" then return end
    local steps
    for versionNumber, updates in pairs(version) do
        if type(versionNumber) == "number" and type(updates) == "table" then
            steps = steps or {}
            steps[#steps + 1] = versionNumber
        end
    end
    if steps then table.sort(steps) end
    return steps
end

local function ShouldApplyVersionUpdate(existing, alertDef)
    local newVersion = GetSettingsVersionNumber(alertDef and alertDef.Version)
    if not newVersion then return false end

    local oldVersion = GetSettingsVersionNumber(existing and existing.Version)
    return not oldVersion or newVersion > oldVersion
end

local function ApplyVersionFields(target, updates)
    if type(updates) ~= "table" then return end
    for key, value in pairs(updates) do
        target[key] = type(value) == "table" and CopyTable(value) or value
    end
end

local function ApplyLegacyVersionFields(target, version)
    if type(version) ~= "table" then return end

    for key, value in pairs(version) do
        if key ~= "versionNumber" and type(key) ~= "number" then
            target[key] = type(value) == "table" and CopyTable(value) or value
        end
    end
end

local function ApplyVersionFieldUpdates(existing, version)
    local steps = GetVersionUpdateSteps(version)
    if steps then
        local oldVersion = GetSettingsVersionNumber(existing and existing.Version) or 0
        local newVersion = GetSettingsVersionNumber(version)
        for _, versionNumber in ipairs(steps) do
            if versionNumber > oldVersion and (not newVersion or versionNumber <= newVersion) then
                ApplyVersionFields(existing, version[versionNumber])
            end
        end
        return
    end

    ApplyLegacyVersionFields(existing, version)
end

function NSI:ApplyBuiltinAuraSettingsVersion(settings, version, isNew)
    local newVersion = GetSettingsVersionNumber(version)
    if not newVersion or (GetSettingsVersionNumber(settings.Version) or 0) >= newVersion then return end

    if not isNew then ApplyVersionFieldUpdates(settings, version) end
    settings.Version = newVersion
end

function NSI:GetEncounterAlertID(encID)
    self.EncounterAlertID = self.EncounterAlertID or {}
    if not self.EncounterAlertID[encID] then
        self.EncounterAlertID[encID] = 0
    end
    self.EncounterAlertID[encID] = self.EncounterAlertID[encID] + 1
    return self.EncounterAlertID[encID]
end

function NSI:AddEncounterAlert(data)
    self.EncounterAlertID = self.EncounterAlertID or {}
    if data.difficulties and not data.timers then -- special case for alerts that don't use the actual reminder system but have their own display
        for _, diff in ipairs(data.difficulties) do
            local alertDef = self:MakeEncounterAlert(data)
            alertDef.id = data.id or self:GetEncounterAlertID(data.encID)
            self:InsertEncounterAlert(data.encID, diff, alertDef, true)
        end
        return
    end
    if data.phaseTimers then
        for diffID, phaseTimers in pairs(data.phaseTimers or {}) do
            if IsPhaseTimerTable(phaseTimers) then
                local phaseDataCopy = {}
                for k, v in pairs(data) do
                    phaseDataCopy[k] = v
                end
                phaseDataCopy.phase = data.phases or self:GetSortedPhaseKeys(phaseTimers)
                phaseDataCopy.phases = nil
                phaseDataCopy.phaseTimers = phaseTimers
                phaseDataCopy.timers = nil
                local alertDef = self:MakeEncounterAlert(phaseDataCopy)
                alertDef.id = data.id or self:GetEncounterAlertID(data.encID)
                self:InsertEncounterAlert(data.encID, diffID, alertDef, true)
            end
        end
        return
    end
    for diffID, phaseData in pairs(data.timers or {}) do
        if IsPhaseTimerTable(phaseData) then -- different timers were provided for multiple phases
            for _, phase in ipairs(self:GetSortedPhaseKeys(phaseData)) do
                local timers = phaseData[phase]
                if next(timers) then
                    local phaseDataCopy = {}
                    for k, v in pairs(data) do
                        phaseDataCopy[k] = v
                    end
                    phaseDataCopy.phase = phase
                    phaseDataCopy.phases = nil
                    local alertDef = self:MakeEncounterAlert(phaseDataCopy, timers)
                    alertDef.internalID = data.internalID.."_P"..phase
                    alertDef.id = data.id or self:GetEncounterAlertID(data.encID)
                    self:InsertEncounterAlert(data.encID, diffID, alertDef, true)
                end
            end
        else
            local timers = phaseData
            local alertDef = self:MakeEncounterAlert(data, timers)
            alertDef.id = data.id or self:GetEncounterAlertID(data.encID)
            self:InsertEncounterAlert(data.encID, diffID, alertDef, true)
        end
    end
end

-- Adds or updates an alert entry keyed by a short unique ID at NSRT.EncounterAlerts[encId][diffID].
-- `name` is the human-readable display name stored in alertDef.name and used for lookup.
-- to preserve user-modified settings (enabled, TTS overrides, etc.).
function NSI:InsertEncounterAlert(encId, diffID, alertDef, ReloeReminder)
    NSRT.EncounterAlerts[encId]         = NSRT.EncounterAlerts[encId] or {}
    NSRT.EncounterAlerts[encId][diffID] = NSRT.EncounterAlerts[encId][diffID] or {}
    local diffTable = NSRT.EncounterAlerts[encId][diffID]
    local existing = diffTable[alertDef.internalID]
    local FullOverwrite = existing and existing.Reset
    local applyDefaultEnabled = self._ApplyReloeAutoEnable or (NSRT.Alerts and NSRT.Alerts.ReloeReminders)
    if FullOverwrite then
        if applyDefaultEnabled and not existing.UserModifiedEnabled then
            alertDef.enabled = alertDef.DefaultEnabled ~= false
        else
            alertDef.enabled = existing.enabled
        end
        alertDef.UserModifiedEnabled = existing.UserModifiedEnabled
        self:TranslateEncounterAlert(encId, alertDef.internalID, alertDef)
        diffTable[self:UniqueAlertID(diffTable, ReloeReminder, alertDef.internalID)] = alertDef
        return
    elseif existing then
        existing.timers = alertDef.timers
        existing.phaseTimers = alertDef.phaseTimers
        existing.id = alertDef.id
        existing.isConditional = alertDef.isConditional
        existing.extraOptions = alertDef.extraOptions
        existing.Preview = alertDef.Preview
        existing.phase = alertDef.phase
        existing.bossID = alertDef.bossID
        existing.castDuration = alertDef.castDuration
        existing.timerVariance = alertDef.timerVariance
        existing.bossEvent = alertDef.bossEvent
        existing.isSpecialDisplay = alertDef.isSpecialDisplay
        existing.DefaultEnabled = alertDef.DefaultEnabled
        existing.BlockCopy = alertDef.BlockCopy
        existing.NoEdit = alertDef.NoEdit
        if applyDefaultEnabled and not existing.UserModifiedEnabled then
            existing.enabled = alertDef.DefaultEnabled ~= false
        end
        if ShouldApplyVersionUpdate(existing, alertDef) then
            ApplyVersionFieldUpdates(existing, alertDef.Version)
            self:TranslateEncounterAlert(encId, alertDef.internalID, existing)
        end
        existing.Version = alertDef.Version
        return
    end
    self:TranslateEncounterAlert(encId, alertDef.internalID, alertDef)
    diffTable[self:UniqueAlertID(diffTable, ReloeReminder, alertDef.internalID)] = alertDef
end

function NSI:GetEncounterAlertsForDifficulty(encID, difficultyID)
    local encounterAlerts = NSRT.EncounterAlerts and NSRT.EncounterAlerts[encID]
    return encounterAlerts and encounterAlerts[difficultyID]
end

-- Returns the alert entry for the given encId/diffID whose name matches, or nil.
function NSI:GetEncounterAlertByName(encId, diffID, name)
    local diffTable = self:GetEncounterAlertsForDifficulty(encId, diffID)
    if not diffTable then return nil end
    for _, entry in pairs(diffTable) do
        if type(entry) == "table" and entry.name == name then return entry end
    end
end

function NSI:RemoveEncounterAlert(encID, diffID, internalID)
    if NSRT.EncounterAlerts and NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][diffID] then
        NSRT.EncounterAlerts[encID][diffID][internalID] = nil
    end
end

function NSI:GetEncounterAlertEnvironment(encID, alertID)
    self.EncounterAlertEnvironments = self.EncounterAlertEnvironments or {}
    self.EncounterAlertEnvironments[encID] = self.EncounterAlertEnvironments[encID] or {}
    local environments = self.EncounterAlertEnvironments[encID]
    environments[alertID] = environments[alertID] or {}
    return environments[alertID]
end

function NSI:RunCustomAlertPreview(alertData, encID, alertID)
    alertData.IsAlert = true
    local previewCode = alertData.customPreview
    if type(previewCode) ~= "string" or previewCode == "" then return false end

    local chunk, err = loadstring(previewCode)
    if not chunk then
        geterrorhandler()(err)
        return true
    end

    local compileOk, preview = pcall(chunk)
    if not compileOk then
        geterrorhandler()(preview)
    elseif type(preview) ~= "function" then
        geterrorhandler()("Custom alert preview must return a function")
    else
        local environment = self:GetEncounterAlertEnvironment(encID, alertData.internalID or alertID)
        local previewOk, previewError = pcall(preview, self, alertData, environment)
        if not previewOk then geterrorhandler()(previewError) end
    end
    return true
end

function NSI:RunEncounterAlertHooks(hookKey, encID, diffID, ...)
    local alerts = self:GetEncounterAlertsForDifficulty(encID, diffID)
    if not alerts then
        if hookKey == "onEncounterEnd" and self.EncounterAlertEnvironments then
            self.EncounterAlertEnvironments[encID] = nil
        end
        return
    end

    for alertKey, alertData in pairs(alerts) do
        local hookCode = type(alertData) == "table" and not alertData.ReloeReminder and alertData.enabled and alertData[hookKey]
        if type(hookCode) == "string" and hookCode ~= "" and self:EvaluateLoad(alertData) then
            alertData.IsAlert = true
            local chunk, err = loadstring(hookCode)
            if not chunk then
                geterrorhandler()(err)
            else
                local compileOk, hook = pcall(chunk)
                if not compileOk then
                    geterrorhandler()(hook)
                elseif type(hook) ~= "function" then
                    geterrorhandler()("Encounter alert hook must return a function: " .. hookKey)
                else
                    local environment = self:GetEncounterAlertEnvironment(encID, alertData.internalID or alertKey)
                    local hookOk, hookError = pcall(hook, self, alertData, environment, ...)
                    if not hookOk then geterrorhandler()(hookError) end
                end
            end
        end
    end

    if hookKey == "onEncounterEnd" and self.EncounterAlertEnvironments then
        self.EncounterAlertEnvironments[encID] = nil
    end
end
