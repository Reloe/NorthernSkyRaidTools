-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

-- Function from WeakAuras, thanks rivers
function NSI:IterateGroupMembers(reversed, forceParty)
    local unit = (not forceParty and IsInRaid()) and 'raid' or 'party'
    local numGroupMembers = unit == 'party' and GetNumSubgroupMembers() or GetNumGroupMembers()
    local i = reversed and numGroupMembers or (unit == 'party' and 0 or 1)
    return function()
        local ret
        if i == 0 and unit == 'party' then
            ret = 'player'
        elseif i <= numGroupMembers and i > 0 then
            ret = unit .. i
        end
        i = i + (reversed and -1 or 1)
        return ret
    end
end

function NSI:GetCoTankUnits()
    local tanks = {}
    for member in self:IterateGroupMembers() do
        if UnitGroupRolesAssigned(member) == "TANK" and not UnitIsUnit("player", member) then
            tanks[#tanks + 1] = member
        end
    end
    return tanks
end

function NSI:ResolveGroupMemberUnit(unit)
    if issecretvalue(unit) or type(unit) ~= "string" or unit == "" then return end

    if self:IsForever() then
        local inputName = strlower(unit)
        for member in self:IterateGroupMembers() do
            local firstName, surname = UnitFullName(member)
            local fullName = self:GetNickNameKey(firstName, surname)
            if fullName and strlower(fullName) == inputName then return member end
            if not issecretvalue(firstName) and firstName and strlower(firstName) == inputName then return member end
        end
        return
    end

    local inputName, inputRealm = strsplit("-", unit)
    if not inputName or inputName == "" then return end

    inputName = strlower(Ambiguate(inputName, "none"))
    if inputRealm == "" then inputRealm = nil end
    local playerRealm
    if inputRealm then
        inputRealm = strlower(inputRealm)
        playerRealm = select(2, UnitFullName("player"))
        if issecretvalue(playerRealm) then playerRealm = nil end
    end

    for member in self:IterateGroupMembers() do
        local name, realm = UnitFullName(member)
        if not issecretvalue(name) and name
            and (strlower(name) == inputName or strlower(Ambiguate(name, "none")) == inputName) then
            if not inputRealm then return member end
            if not issecretvalue(realm) and strlower(realm or playerRealm or "") == inputRealm then return member end
        end
    end
end

function NSI:Restricted()
    return C_Secrets.ShouldAurasBeSecret()
end

local interfaceVersion = select(4, GetBuildInfo())
local IsForever = interfaceVersion > 16000 and interfaceVersion < 20000

function NSI:IsForever()
    return IsForever
end

function NSI:GetPrimaryPhase(phase)
    if type(phase) == "table" then
        local primaryPhase
        for _, value in ipairs(phase) do
            value = tonumber(value)
            if value and (not primaryPhase or value < primaryPhase) then
                primaryPhase = value
            end
        end
        return primaryPhase
    end
    return phase
end

function NSI:GetSortedPhaseKeys(phaseTimers)
    local phases = {}
    for phase, timers in pairs(phaseTimers or {}) do
        if type(timers) == "table" then
            phases[#phases + 1] = phase
        end
    end
    table.sort(phases, function(a, b)
        return (tonumber(a) or 0) < (tonumber(b) or 0)
    end)
    return phases
end

function NSI:GetActiveEncounterTimelineEventCount()
    local activeCount = 0
    for _, eventID in ipairs(C_EncounterTimeline.GetEventList()) do
        local info = C_EncounterTimeline.GetEventInfo(eventID)
        if info.source == Enum.EncounterTimelineEventSource.Encounter
            and C_EncounterTimeline.GetEventState(eventID) == Enum.EncounterTimelineEventState.Active then
            activeCount = activeCount + 1
        end
    end
    return activeCount
end

function NSI:SortTable(t, reversed)
    table.sort(t,
        function(a, b)
            if a.prio == b.prio then -- sort by GUID if same spec
                return (reversed and b.GUID > a.GUID) or a.GUID < b.GUID
            else
                return (reversed and a.prio > b.prio) or a.prio < b.prio
            end
    end) -- a < b low first, a > b high first
    return t
end

function NSAPI:Shorten(unit, num, specicon, AddonName, combined, roleicon) -- Returns color coded Name/Nickname
    if issecretvalue(unit) or not unit then return unit, "", "" end
    local name = UnitName(unit)
    if issecretvalue(name) then return unit, "", "" end
    local classFile = select(2, UnitClass(unit))
    if specicon then
        local specid = 0
        if unit then specid = NSI:GetSpecs(unit) or 0 end
        local icon = select(4, GetSpecializationInfoByID(specid))
        if icon then
            specicon = "\124T"..icon..":12:12:0:0:64:64:4:60:4:60\124t"
        elseif not roleicon then -- if we didn't get the specid can at least try to return the role icon unless that one was specifically requested as well
            specicon = UnitGroupRolesAssigned(unit)
            if specicon ~= "NONE" then
                specicon = CreateAtlasMarkup(GetIconForRole(specicon), 0, 0)
            else
                specicon = ""
            end
        else
            specicon = ""
        end
    else
        specicon = ""
    end
    if roleicon then
        roleicon = UnitGroupRolesAssigned(unit)
        if roleicon ~= "NONE" then
            roleicon = CreateAtlasMarkup(GetIconForRole(roleicon), 0, 0)
        else
            roleicon = ""
        end
    else
        roleicon = ""
    end
    if classFile then -- basically "if unit found"
        local color = classFile == "PRIEST" and CreateColor(200/255, 200/255, 200/255) or GetClassColorObj(classFile)
        local newname = num and NSI:Utf8Sub(NSAPI:GetName(unit, AddonName), 1, num) or NSAPI:GetName(unit, AddonName) -- resolve the display name from the current unit before wrapping it in color
        if color then -- should always be true anyway?
            return combined and specicon..roleicon..color:WrapTextInColorCode(newname) or color:WrapTextInColorCode(newname), combined and "" or specicon, combined and "" or roleicon
        else
            return combined and specicon..roleicon..newname or newname, combined and "" or specicon, combined and "" or roleicon
        end
    else
        return unit, "", "" -- return input if nothing was found
    end
end

function NSAPI:GetRange(unit)
    if not unit or not UnitExists(unit) then return false end

    return LibStub("LibRangeCheck-3.0"):GetRange(unit, true)
end

function NSI:GetSpecs(unit)
    if unit then
        local G = UnitGUID(unit)
        if issecretvalue(G) then return false end
        return self.specs[G] or false -- return false if no information available for that unit so it goes to the next fallback
    else
        return self.specs -- if no unit is given then entire table is requested
    end
end

-- Registers or unregisters the LibSpecialization group callback depending on
-- whether the player is currently in a raid. Called on login and GROUP_ROSTER_UPDATE.
function NSI:UpdateLibSpecRegistration()
    self.LS = self.LS or LibStub("LibSpecialization", true)
    if not self.LS then return end
    if not self._libSpecRegistered then
        self._libSpecRegistered = true
        local _, myrealm = UnitFullName("player")
        self.LS.RegisterGroup(self, function(specId, role, position, playerName)
            self.specs = self.specs or {}
            local name, realm = strsplit("-", playerName)
            if (not realm) or (realm == "") then realm = myrealm end
            local u
            for unit in self:IterateGroupMembers() do
                local uname, urealm = UnitFullName(unit)
                if not urealm then urealm = myrealm end
                if uname and uname == name and urealm and urealm == realm then
                    u = unit
                    break
                end
            end
            if u then
                local G = UnitGUID(u) or ""
                self.specs[G] = specId
                NSAPI.specs = self.specs
            end
        end)
    end
end

function NSI:GetNote() -- simply for note comparison now
    if not C_AddOns.IsAddOnLoaded("MRT") then
        return "empty"
    end
    if not VMRT.Note.Text1 then
        return "empty"
    end
    return _G.VMRT.Note.Text1 or ""
end

local RaidDifficulties = IsForever and {243, 256, 242, 255, 9, 186} or {14, 15, 16}
local RetailEncounterDifficulties = {14, 15, 16, 220}
local TimelineDifficulties = IsForever and RaidDifficulties or {8, 14, 15, 16}
local TimelineDifficultyNames = { [8] = "Mythic+", [14] = "Normal", [15] = "Heroic", [16] = "Mythic" }

function NSI:DifficultyCheck(diffs, difficultyID, ignoreDebug)
    local diff = difficultyID or select(3, GetInstanceInfo()) or 0
    if diff == 233 then diff = 16 end -- Just treat Flex myth as normal myth
    return (tContains(diffs, diff) and diff) or (not ignoreDebug and NSRT.Settings.Debug and 16)
end

function NSI:GetRaidDifficulty(difficultyID)
    return self:DifficultyCheck(RaidDifficulties, difficultyID)
end

function NSI:GetTimelineDifficulty(difficultyID)
    return self:DifficultyCheck(TimelineDifficulties, difficultyID)
end

function NSI:GetEncounterDifficulty(encounterID, difficultyID)
    if IsForever then
        return self.CurrentEncounterIDs[encounterID] and self:GetRaidDifficulty(difficultyID)
    end
    return self:DifficultyCheck(RetailEncounterDifficulties)
end

function NSI:GetHash(text)
    local counter = 1
    local len = string.len(text)
    for i = 1, len, 3 do
        counter = math.fmod(counter*8161, 4294967279) +  -- 2^32 - 17: Prime!
                (string.byte(text,i)*16776193) +
                ((string.byte(text,i+1) or (len-i+256))*8372226) +
                ((string.byte(text,i+2) or (len-i+256))*3932164)
    end
    return math.fmod(counter, 4294967291) -- 2^32 - 5: Prime (and different from the prime in the loop)
end

-- keeping these two in global as I might want to use them elsewhere still
function NSAPI:TTSCountdown(num)
    for i= num, 1, -1 do
        if i == num then
            NSAPI:TTS(i)
        else
            C_Timer.After(num-i, function() NSAPI:TTS(i) end)
        end
    end
end

local path = "Interface\\AddOns\\NorthernSkyRaidTools\\Media\\Sounds\\"
local function GetTTSSoundFile(sound)
    if not NSI.LSM or not sound then return end

    sound = strtrim(tostring(sound))
    local soundPath = NSI.LSM:Fetch("sound", sound, true)
    if soundPath then return soundPath end

    if not NSI.LSMSoundCache and NSI.CacheSounds then
        NSI:CacheSounds()
    end

    local numeric = tonumber(sound)
    local cache = NSI.LSMSoundCache
    local lsmKey = cache and (cache[sound] or cache[strlower(sound)])
    if cache and not lsmKey and numeric then
        lsmKey = cache[tostring(numeric)]
    end
    return lsmKey and NSI.LSM:Fetch("sound", lsmKey, true)
end

function NSAPI:TTS(sound, voice) -- NSAPI:TTS("Bait Frontal")
    if NSRT.Settings["TTS"] then
        local secret = issecretvalue(sound)
        local forceTTS = NSRT.ReminderSettings and NSRT.ReminderSettings.TTSOverSoundfile
        local soundFile = (not forceTTS and not secret) and (GetTTSSoundFile(sound) or path..sound..".ogg")
        local handle = soundFile and select(2, PlaySoundFile(soundFile, "Master"))
        if handle then
            return
        else
            sound = tostring(sound)
            local num = voice or NSRT.Settings["TTSVoice"]
            NSI.TTSVoiceValidity = NSI.TTSVoiceValidity or {}
            local validVoice = NSI.TTSVoiceValidity[num]
            if validVoice == nil then
                validVoice = false
                local voices = C_VoiceChat.GetTtsVoices()
                if voices then
                    for i, v in ipairs(voices) do
                        if v.voiceID == num then
                            validVoice = true
                            break
                        end
                    end
                end
                NSI.TTSVoiceValidity[num] = validVoice
            end
            if not validVoice then num = 0 end
            C_VoiceChat.SpeakText(
                num,
                sound,
                C_TTSSettings.GetSpeechRate(),
                NSRT.Settings.TTSVolume,
                NSRT.Settings.TTSOverlap
            )
        end
    end
end

function NSI:GetSubGroup(unit)
    local index = UnitInRaid(unit)
    if issecretvalue(index) or not index then return 1 end
    return select(3, GetRaidRosterInfo(index)) or 1
end

function NSI:EvaluateLoad(info, ignoreEncounter, ignoreDifficulty, encounterID)
    local cond = info.loadConditions
    if not cond then return true end
    local encounters = cond.EncounterIDs
    if not ignoreEncounter and encounters and next(encounters) then
        encounterID = encounterID or self.EncounterID
        if not encounterID or not (encounters[encounterID] or encounters[tostring(encounterID)]) then return false end
    end
    local difficulties = cond.Difficulties
    if not ignoreDifficulty and difficulties and next(difficulties) then
        local difficultyID = self:GetRaidDifficulty()
        if not difficultyID or not (difficulties[difficultyID] or difficulties[tostring(difficultyID)]) then return false end
    end
    local groups = cond.Groups
    if groups and next(groups) then
        local group = self:GetSubGroup("player")
        if not (groups[group] or groups[tostring(group)]) then return false end
    end

    local hasPlayerFilter = false
    local roles = cond.Roles
    if roles and next(roles) then
        hasPlayerFilter = true
        if not self.LS then self.LS = LibStub("LibSpecialization") end
        local _, role, position = self.LS.MySpecialization()
        if roles[role] or roles[position] then return true end
    end
    local classes = cond.Classes
    if classes and next(classes) then
        hasPlayerFilter = true
        local _, class = UnitClass("player")
        if classes[class] then return true end
    end
    local specs = cond.SpecIDs
    if specs and next(specs) then
        hasPlayerFilter = true
        if specs[self:GetMySpecID()] then return true end
    end
    local names = cond.Names
    if names and next(names) then
        hasPlayerFilter = true
        if names[UnitName("player")] or (self:IsForever() and names[self:GetRealName("player")]) then return true end
    end
    return not hasPlayerFilter
end

function NSI:SpecToName(specid)
    if specid == 1 then return "\124T" .. 135724 .. ":10:10:0:0:64:64:4:60:4:60\124t" .. " " .. NSI:Loc("All Specs") end
    local _, specName, _, icon, _, classFile = GetSpecializationInfoByID(specid)
    if not specName then return "" end
    local color = GetClassColorObj(classFile)
    return "\124T" .. icon .. ":10:10:0:0:64:64:4:60:4:60\124t" .. " " .. color:WrapTextInColorCode(specName)
end

function NSI:Utf8Sub(str, startChar, endChar)
    if issecretvalue(str) or not str then return str end
    local startIndex, endIndex = 1, #str
    local currentIndex, currentChar = 1, 0

    while currentIndex <= #str do
        currentChar = currentChar + 1

        if currentChar == startChar then
            startIndex = currentIndex
        end
        if endChar and currentChar > endChar then
            endIndex = currentIndex - 1
            break
        end

        local c = string.byte(str, currentIndex)
        if c < 0x80 then
            currentIndex = currentIndex + 1
        elseif c < 0xE0 then
            currentIndex = currentIndex + 2
        elseif c < 0xF0 then
            currentIndex = currentIndex + 3
        else
            currentIndex = currentIndex + 4
        end
    end

    return string.sub(str, startIndex, endIndex)
end

function NSI:UnitAura(unit, spell) -- simplify aura checking for myself
    if self:Restricted() then return "" end
    if unit and UnitExists(unit) and spell then
        if type(spell) == "string" then
            local spelltable = C_Spell.GetSpellInfo(spell)
            return spelltable and C_UnitAuras.GetAuraDataBySpellName(unit, spelltable.name)
        elseif type(spell) == "number" then
            return C_UnitAuras.GetUnitAuraBySpellID(unit, spell)
        else
            return false
        end
    end
end

NSI.Callbacks = NSI.Callbacks or LibStub("CallbackHandler-1.0"):New(NSI)

function NSI:FireCallback(event, ...)
    self.Callbacks:Fire(event, ...)
end

function NSAPI.RegisterCallback(target, event, callback, owner)
    return NSI.RegisterCallback(target, event, callback, owner)
end

function NSAPI.UnregisterCallback(target, event)
    return NSI.UnregisterCallback(target, event)
end

function NSAPI.UnregisterAllCallbacks(target)
    return NSI.UnregisterAllCallbacks(target)
end

function NSI:RefreshEncounterAlertsUI()
    if self.RefreshEncounterAlertsUIHandler then
        self.RefreshEncounterAlertsUIHandler()
    end
end

local SharedAlertDataKeys = {
    enabled = true,
    DisplayType = true,
    text = true,
    spellID = true,
    isTaunt = true,
    customIcon = true,
    dur = true,
    sticky = true,
    HideTimer = true,
    HideSwipe = true,
    glowunit = true,
    glowColors = true,
    textColors = true,
    ringColors = true,
    showBackground = true,
    Texture = true,
    Ticks = true,
    barColors = true,
    TTS = true,
    TTSTimer = true,
    countdown = true,
    sound = true,
    loadConditions = true,
}

function NSI:SaveAlertData(alert, dataKey, newData, encID, diffID, internalID, difficultyOnly)
    if not alert then return false end
    if not encID then
        for encounterID, encounterAlerts in pairs(NSRT.EncounterAlerts) do
            for difficultyID, difficultyAlerts in pairs(encounterAlerts) do
                for alertKey, savedAlert in pairs(difficultyAlerts) do
                    if savedAlert == alert then
                        encID, diffID, internalID = encounterID, difficultyID, alertKey
                        break
                    end
                end
                if encID then break end
            end
            if encID then break end
        end
    end
    if not encID then return false end

    local changedAlerts = {[diffID] = {[internalID] = alert}}
    if not difficultyOnly and alert.internalID and SharedAlertDataKeys[dataKey] and (dataKey ~= "enabled" or newData ~= false) then
        for difficultyID, difficultyAlerts in pairs(NSRT.EncounterAlerts[encID]) do
            for alertKey, sibling in pairs(difficultyAlerts) do
                if sibling.internalID == alert.internalID then
                    changedAlerts[difficultyID] = changedAlerts[difficultyID] or {}
                    changedAlerts[difficultyID][alertKey] = sibling
                end
            end
        end
    end

    local pendingChanges = self.PendingAlertChanges
    if not pendingChanges then
        pendingChanges = {}
        self.PendingAlertChanges = pendingChanges
        C_Timer.After(0, function()
            self.PendingAlertChanges = nil
            for encounterID, encounterChanges in pairs(pendingChanges) do
                for difficultyID, difficultyChanges in pairs(encounterChanges) do
                    for alertKey, changedAlert in pairs(difficultyChanges) do
                        local hasTimers = changedAlert.timers and next(changedAlert.timers) ~= nil
                        if not hasTimers and changedAlert.phaseTimers then
                            -- Phase entries can exist even when every timer list is empty.
                            for phase, timers in pairs(changedAlert.phaseTimers) do
                                if next(timers) then
                                    hasTimers = true
                                    break
                                end
                            end
                        end
                        if hasTimers then
                            self:FireCallback("NSRT_ALERT_CHANGED", encounterID, difficultyID, alertKey)
                        end
                    end
                end
            end
        end)
    end
    pendingChanges[encID] = pendingChanges[encID] or {}
    for difficultyID, difficultyAlerts in pairs(changedAlerts) do
        local encounterChanges = pendingChanges[encID]
        encounterChanges[difficultyID] = encounterChanges[difficultyID] or {}
        for alertKey, changedAlert in pairs(difficultyAlerts) do
            local value = newData
            if changedAlert ~= alert then
                if type(newData) == "table" then value = CopyTable(newData) end
                if dataKey == "loadConditions" then
                    -- Keep this difficulty's groups even when clearing the shared filters.
                    local groups = changedAlert.loadConditions and changedAlert.loadConditions.Groups
                    if value then
                        value.Groups = groups
                    elseif groups then
                        value = {Groups = groups}
                    end
                end
            end
            changedAlert[dataKey] = value
            if changedAlert.ReloeReminder == true then
                if dataKey == "text" then changedAlert.UserModifiedText = true end
                if dataKey == "enabled" then changedAlert.UserModifiedEnabled = true end
            end
            encounterChanges[difficultyID][alertKey] = changedAlert
        end
    end
    return true
end

function NSAPI:SaveAlertData(encID, diffID, internalID, dataKey, newData)
    if not encID or not diffID or not internalID or not dataKey then return false end
    local alert = NSRT.EncounterAlerts and NSRT.EncounterAlerts[encID] and NSRT.EncounterAlerts[encID][diffID] and NSRT.EncounterAlerts[encID][diffID][internalID]
    if not NSI:SaveAlertData(alert, dataKey, newData, encID, diffID, internalID) then return false end
    NSI:RefreshEncounterAlertsUI()
    return true
end

function NSAPI:OpenAlert(encID, diffID, internalID)
    if not encID or not diffID or not internalID then return false end

    local function openAlert()
        if not NSI.NSUI or not NSI.NSUI.encounters_frame then return false end
        NSI.NSUI.MenuFrame:SelectTabByName("EncounterAlerts")
        return NSI.NSUI.encounters_frame:OpenAlert(encID, diffID, internalID)
    end

    if NSI:LoadUI(true, "EncounterAlerts") then
        return openAlert()
    end

    if NSI.NSUI and NSI.NSUI.Initializing then
        NSI.PendingOpenAlert = {encID = encID, diffID = diffID, internalID = internalID}
        NSI.NSUI.PendingShow = true
        NSI.NSUI.PendingTabName = "EncounterAlerts"
        return true
    end

    return false
end

local function CopySerializableValue(value, copies)
    local valueType = type(value)
    if valueType == "function" then return nil end
    if valueType ~= "table" then return value end

    copies = copies or {}
    if copies[value] then return copies[value] end

    local copy = {}
    copies[value] = copy
    for key, nestedValue in pairs(value) do
        local copiedKey = CopySerializableValue(key, copies)
        local copiedValue = CopySerializableValue(nestedValue, copies)
        if copiedKey ~= nil and copiedValue ~= nil then
            copy[copiedKey] = copiedValue
        end
    end
    return copy
end

function NSI:EncodeExportData(data, exportType)
    local serialized = C_EncodingUtil.SerializeCBOR(CopySerializableValue(data))
    local compressed = C_EncodingUtil.CompressString(serialized, Enum.CompressionMethod.Deflate, Enum.CompressionLevel.OptimizeForSize)
    local encoded = compressed and C_EncodingUtil.EncodeBase64(compressed, Enum.Base64Variant.StandardUrlSafe)
    return encoded and "!NSRT:" .. exportType .. ":" .. encoded
end

function NSI:DecodeExportData(text, exportType)
    if type(text) ~= "string" or text == "" then return end
    local prefix = "!NSRT:" .. exportType .. ":"
    if text:sub(1, #prefix) ~= prefix then
        if text:sub(1, 6) ~= "!NSRT:" then
            self:Print(self:Loc("This import string was exported before patch 12.1.5 and can no longer be imported."), "error")
        end
        return
    end
    local decoded = C_EncodingUtil.DecodeBase64(text:sub(#prefix + 1), Enum.Base64Variant.StandardUrlSafe)
    local decompressed = decoded and C_EncodingUtil.DecompressString(decoded, Enum.CompressionMethod.Deflate)
    if not decompressed then return end
    return C_EncodingUtil.DeserializeCBOR(decompressed)
end

function NSI:SaveFramePosition(F, SettingsTable)
    if not F or not SettingsTable then return end
    local Anchor, _, relativeTo, xOffset, yOffset = F:GetPoint()
    xOffset = Round(xOffset)
    yOffset = Round(yOffset)
    SettingsTable.xOffset = xOffset
    SettingsTable.yOffset = yOffset
    SettingsTable.Anchor = Anchor
    SettingsTable.relativeTo = relativeTo
end

function NSI:StopFrameMove(F, SettingsTable)
    if not F then return end
    F:StopMovingOrSizing()
    self:SaveFramePosition(F, SettingsTable)
end

function NSI:MakeDraggable(F, settingsTable, enable, isNote, onPositionSaved)
    if not F then return end

    if enable then
        -- While the layout editor is open it owns dragging (overlays on top of the frame),
        -- so the frame only shows its preview visuals here and is never made movable.
        local editing = self.LayoutEditorActive
        if not F._nsrtPreservedOnUpdate then
            F._nsrtPreservedOnUpdate = F:GetScript("OnUpdate")
        end
        if (not F.dragBorder) and (not isNote) and not editing then
            F.dragBorder = CreateFrame("Frame", nil, F, "BackdropTemplate")
            F.dragBorder:SetPoint("TOPLEFT",     F, "TOPLEFT",     -8,  8)
            F.dragBorder:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT",  8, -8)
            F.dragBorder:SetBackdrop({
                bgFile   = "Interface\\Buttons\\WHITE8x8", tileSize = 0,
                edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 4,
            })
            F.dragBorder:SetBackdropColor(0, 0, 0, 0)
            F.dragBorder:SetBackdropBorderColor(0.3, 0.67, 0.78, 1)
        end
        if not editing then
            F:SetMovable(true)
            F:EnableMouse(true)
            F:RegisterForDrag("LeftButton")
            F:SetClampedToScreen(true)
            if not isNote then F:SetFrameStrata("DIALOG") end
        end
        F:Show()
        if F.Border and isNote then F.Border:Show() end
        if F.dragBorder and not editing then F.dragBorder:Show() end
        if F.Text then F.Text:Show() end
        if F.IsDebuffOverview then
            for _, row in ipairs(F.PreviewRows) do
                row:Show()
            end
        end
        if editing then
            F:SetScript("OnDragStart", nil)
            F:SetScript("OnDragStop", nil)
            return
        end
        if F.TitleLabel then F.TitleLabel:Show() end
        if F.GearButton then F.GearButton:Show() end

        F:SetScript("OnDragStart", function(f)
            f:StartMoving()
            if settingsTable and not isNote then
                f._nsrtDragSaveElapsed = 0
                f._nsrtLiveSaveDrag = true
                f:SetScript("OnUpdate", function(frame, elapsed)
                    frame._nsrtDragSaveElapsed = (frame._nsrtDragSaveElapsed or 0) + elapsed
                    if frame._nsrtDragSaveElapsed >= 0.05 then
                        frame._nsrtDragSaveElapsed = 0
                        self:SaveFramePosition(frame, settingsTable)
                        if onPositionSaved then onPositionSaved(frame, settingsTable) end
                    end
                    if frame._nsrtPreservedOnUpdate then
                        frame._nsrtPreservedOnUpdate(frame, elapsed)
                    end
                end)
            end
        end)
        F:SetScript("OnDragStop", function(f)
            if f._nsrtLiveSaveDrag then
                f:SetScript("OnUpdate", f._nsrtPreservedOnUpdate)
                f._nsrtLiveSaveDrag = nil
                f._nsrtDragSaveElapsed = nil
            end
            self:StopFrameMove(f, settingsTable)
            if onPositionSaved then onPositionSaved(f, settingsTable) end
        end)
    else
        if F.Border and isNote then F.Border:Hide() end
        if F.dragBorder then F.dragBorder:Hide() end
        if F.Text then F.Text:Hide() end
        if F.IsDebuffOverview then
            for _, row in ipairs(F.PreviewRows) do
                row:Hide()
            end
        end
        if F.TitleLabel then F.TitleLabel:Hide() end
        if F.GearButton then F.GearButton:Hide() end
        if F.SettingsWindow then F.SettingsWindow:Hide() end

        F:SetMovable(false)
        F:EnableMouse(false)
        if F._nsrtLiveSaveDrag then
            F:SetScript("OnUpdate", F._nsrtPreservedOnUpdate)
            F._nsrtLiveSaveDrag = nil
            F._nsrtDragSaveElapsed = nil
        end
        F:SetScript("OnDragStart", nil)
        F:SetScript("OnDragStop",  nil)
    end
end

local function GetTimelineLocation()
    local instanceID = select(8, GetInstanceInfo())
    if issecretvalue(instanceID) or not instanceID then return end
    local uiMapID = C_Map.GetBestMapForUnit("player")
    local zone = GetMinimapZoneText()
    local subZone = GetSubZoneText()
    if issecretvalue(uiMapID) then uiMapID = nil end
    if issecretvalue(zone) or zone == "" then zone = nil end
    if issecretvalue(subZone) or subZone == "" or subZone == zone then subZone = nil end
    local candidates = NSI.DebugRaidAreas[instanceID]
    local matchedAreaID
    if candidates and zone then
        for index, areaID in ipairs(candidates) do
            if C_Map.GetAreaInfo(areaID) == zone then
                if matchedAreaID then
                    matchedAreaID = nil
                    break
                end
                matchedAreaID = areaID
            end
        end
    end
    return instanceID, uiMapID, zone, subZone, matchedAreaID
end

local TimelineStateNames = {[0] = "Active", [1] = "Paused", [2] = "Finished", [3] = "Canceled"}

local function GetBossUnitState()
    local bossUnits = {}
    for i = 1, 8 do
        local unit = "boss" .. i
        if UnitExists(unit) then
            local reaction = UnitReaction("player", unit)
            local state = unit
            if not issecretvalue(reaction) and reaction then
                state = state .. ":r" .. reaction
            end
            local canAttack, isFriend = UnitCanAttack("player", unit), UnitIsFriend("player", unit)
            if not issecretvalue(canAttack) and canAttack then
                state = state .. ":attack"
            elseif not issecretvalue(isFriend) and isFriend then
                state = state .. ":friend"
            end
            bossUnits[#bossUnits + 1] = state
        end
    end
    return #bossUnits > 0 and table.concat(bossUnits, ", ") or "none"
end

function NSI:LogTimeline(e, ...)
    if not NSRT.Settings.DebugLogs then return end
    if e == "CANCEL_PLAYER_COUNTDOWN" then
        self.DebugPrePullLocation = nil
        return
    end
    local isEncounterEvent = e == "ENCOUNTER_START" or e == "ENCOUNTER_END"
    if isEncounterEvent or e == "START_PLAYER_COUNTDOWN" then
        local difficultyID = IsForever and isEncounterEvent and select(3, ...)
        if not self:GetTimelineDifficulty(difficultyID) then
            if isEncounterEvent then self.CurrentEncounterData = nil end
            return
        end
    elseif not self.CurrentEncounterData then
        return
    end
    if e == "START_PLAYER_COUNTDOWN" then
        self.DebugPrePullLocation = nil
        local remaining = select(2, ...)
        if issecretvalue(remaining) or not remaining then return end
        local instanceID, uiMapID, zone, subZone, matchedAreaID = GetTimelineLocation()
        if instanceID then
            self.DebugPrePullLocation = {
                instanceID = instanceID, uiMapID = uiMapID, zone = zone, subZone = subZone,
                matchedAreaID = matchedAreaID, expires = GetTime() + remaining + 5,
            }
        end
    elseif e == "ENCOUNTER_START" then
        local encID, encName, difficultyID, groupSize = ...
        local now = GetTime()
        local date = C_DateAndTime.GetCurrentCalendarTime()
        self.CurrentEncounterData = {
            Name = encName,
            encID = encID,
            interface = select(4, GetBuildInfo()),
            difficultyID = difficultyID,
            groupSize = groupSize,
            recordsAlerts = not IsForever,
            difficulty = IsForever and (GetDifficultyInfo(difficultyID) or tostring(difficultyID)) or TimelineDifficultyNames[difficultyID],
            pullTime = now,
            startTime = string.format("%02d:%02d", date.hour, date.minute),
            success = false,
            length = 0,
            events = {},
        }
        if not IsForever then
            local data = self.CurrentEncounterData
            data.locale = GetLocale()
            data.instanceID, data.uiMapID, data.minimapZone, data.subZone, data.matchedAreaID = GetTimelineLocation()
            local prePull = self.DebugPrePullLocation
            self.DebugPrePullLocation = nil
            if prePull and prePull.instanceID == data.instanceID and now <= prePull.expires then
                data.prePullUiMapID, data.prePullMinimapZone = prePull.uiMapID, prePull.zone
                data.prePullSubZone, data.prePullMatchedAreaID = prePull.subZone, prePull.matchedAreaID
            end
        end
    elseif e == "ENCOUNTER_END" then
        local success = select(5, ...)
        local now = GetTime()
        if self.CurrentEncounterData then
            self.CurrentEncounterData.success = success == 1
            local elapsed = now - self.CurrentEncounterData.pullTime
            if elapsed >= 30 then
                self.CurrentEncounterData.seconds = elapsed
                self.CurrentEncounterData.pullTime = nil
                self.CurrentEncounterData.length = string.format("%02d:%02d", math.floor(elapsed / 60), math.floor(elapsed % 60))
                table.insert(NSRTTimelineData, self.CurrentEncounterData)
            end
        end
        self.CurrentEncounterData = nil
    elseif e == "NSRT_PHASE" then
        local phase = ...
        local data = self.CurrentEncounterData
        tinsert(data.events, string.format("[%7.2f]  Phase Detected: %s", GetTime() - data.pullTime, phase))
    else
        local info, eventState = ...
        if issecretvalue(info) then return end
        local data = self.CurrentEncounterData
        local elapsed = GetTime() - data.pullTime
        local id, duration, queue, state, severity = info
        if e == "ENCOUNTER_TIMELINE_EVENT_ADDED" then
            if hasanysecretvalues(info.duration, info.id, info.maxQueueDuration) then return end
            id, duration, queue = info.id, info.duration, info.maxQueueDuration
        elseif e == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
            if issecretvalue(eventState) then return end
            state = TimelineStateNames[eventState] or tostring(eventState)
        elseif e == "ENCOUNTER_WARNING" then
            if hasanysecretvalues(info.duration, info.severity) then return end
            id, duration, severity = "nil", info.duration, info.severity
        elseif e == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
            id = GetBossUnitState()
        elseif e == "UNIT_FACTION" or e == "UNIT_FLAGS" or e == "UNIT_TARGETABLE_CHANGED" then
            state = GetBossUnitState()
        end
        tinsert(data.events, string.format("[%6.2f]  %-45s  id: %-10s%s%s%s%s",
            elapsed, e, tostring(id or "nil"),
            duration and string.format("  dur: %-10.4f", duration) or "",
            queue and string.format("  queue: %.4f", queue) or "",
            state and string.format("  state: %s", state) or "",
            severity and string.format("  severity: %s", severity) or ""
        ))
    end
end

function NSI:GetMySpecID()
    return C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization()) or 0
end

function NSI:EncounterRegister(frameName, event, enable, units, all)
    if not self.EncounterFrames then
        self.EncounterFrames = {}
    end
    if all then
        for k, v in pairs(self.EncounterFrames or {}) do
            v:UnregisterAllEvents()
        end
        return
    end
    if not frameName then return end
    if event and not self.EncounterFrames[frameName] then
        self.EncounterFrames[frameName] = CreateFrame("Frame", nil, self.NSRTFrame)
    end
    if event and type(event) == "table" then
        for _, e in ipairs(event) do
            self:EncounterRegister(frameName, e, enable, units)
        end
        return
    end
    if enable then
        if units then
            if type(units) == "table" then
                self.EncounterFrames[frameName]:RegisterUnitEvent(event, units[1], units[2], units[3], units[4])
            else
                self.EncounterFrames[frameName]:RegisterUnitEvent(event, units)
            end
        else
            self.EncounterFrames[frameName]:RegisterEvent(event)
        end
    elseif event then
        self.EncounterFrames[frameName]:UnregisterEvent(event)
    end
end

function NSI:EncounterFunction(frameName, func)
    if not frameName then return end
    self.EncounterFrames = self.EncounterFrames or {}
    if not self.EncounterFrames[frameName] then
        self.EncounterFrames[frameName] = CreateFrame("Frame", nil, self.NSRTFrame)
    end
    self.EncounterFrames[frameName]:SetScript("OnEvent", func)
end

function NSI:IsInSameGuild(unit, playerName)
    if not playerName then
        local name, realm = self:GetRealName(unit)
        if not name then return false end
        playerName = self:GetNickNameKey(name, realm)
    end
    for i=1, GetNumGuildMembers() do
        local name = GetGuildRosterInfo(i)
        if name == playerName then
            return true
        end
    end
    return false
end

function NSAPI:IsInSameGuild(unit, playerName)
    return NSI:IsInSameGuild(unit, playerName)
end
