-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local addonName, NSI = ...

local f = CreateFrame("Frame")

f:SetScript("OnEvent", function(self, event, ...)
    NSI:RaidManagerEvents(event, ...)
end)

local CachedInviteKeywords, CachedInviteKeywordsSource

function NSI:MatchesInviteKeyword(msg)
    if issecretvalue(msg) then return false end
    local source = NSRT.QoL.AutoInviteKeywords
    if source ~= CachedInviteKeywordsSource then
        CachedInviteKeywords = {}
        for word in source:gmatch("[^,]+") do
            word = strtrim(word):lower()
            if word ~= "" then
                CachedInviteKeywords[word] = true
            end
        end
        CachedInviteKeywordsSource = source
    end
    if not next(CachedInviteKeywords) then return false end
    return CachedInviteKeywords[strtrim(msg):lower()] or false
end

function NSI:InvalidateInviteKeywordCache()
    CachedInviteKeywordsSource = nil
end

function NSI:RaidManagerEvents(e, ...)
    if self.IsBuilding then return end
    if (e == "CHAT_MSG_WHISPER" or e == "CHAT_MSG_BN_WHISPER") and NSRT.QoL.AutoInvite then
        local msg, playerName = ...
        if issecretvalue(msg) or issecretvalue(playerName) then return end
        if self:MatchesInviteKeyword(msg) then
            if e == "CHAT_MSG_BN_WHISPER" then
                local bnSenderID = select(13, ...)
                for i = 1, BNGetNumFriends() do
                    local accountInfo = C_BattleNet.GetFriendAccountInfo(i)
                    if bnSenderID == accountInfo.bnetAccountID then
                        for j = 1, C_BattleNet.GetFriendNumGameAccounts(i) do
                            local gameInfo = C_BattleNet.GetFriendGameAccountInfo(i, j)
                            if gameInfo then
                                local char = gameInfo.characterName
                                local realm = gameInfo.realmName
                                if char and realm then
                                    playerName = self:IsForever() and char or char.."-"..realm
                                    break
                                end
                            end
                        end
                        break
                    end
                end
            end
            -- unfortunately have to check guild roster because C_GuildInfo.MemberExistsByName is a security risk as it can't check the realm
            if NSRT.QoL.AutoInviteGuildOnly and not self:IsInSameGuild(nil, playerName) then return end
            local now = GetTime()
            self.AutoInviteCooldown = self.AutoInviteCooldown or {}
            local key = playerName:lower()
            if self.AutoInviteCooldown[key] and self.AutoInviteCooldown[key] > now - 10 then return end
            self.AutoInviteCooldown[key] = now
            C_PartyInfo.InviteUnit(playerName)
        end
    elseif (e == "GROUP_ROSTER_UPDATE" or e == "PARTY_LEADER_CHANGED") and NSRT.QoL.AutoPromote then
        self:ScheduleAutoPromotePass()
    elseif e == "PARTY_INVITE_REQUEST" and NSRT.QoL.AutoAcceptGuildInvite then
        local name = ...
        if issecretvalue(name) then return end
        if self:IsInSameGuild(nil, name) then
            AcceptGroup()
            C_Timer.After(0, function() StaticPopup_Hide("PARTY_INVITE") end)
        end
    end
end

function NSI:InitRaidManager()
    if NSRT.QoL.AutoInvite then
        self:ToggleRaidManagerEvent("CHAT_MSG_WHISPER", true)
        self:ToggleRaidManagerEvent("CHAT_MSG_BN_WHISPER", true)
    end
    if NSRT.QoL.AutoPromote then
        self:UpdateAutoPromoteEvents(true)
    end
    if NSRT.QoL.AutoAcceptGuildInvite then
        self:ToggleRaidManagerEvent("PARTY_INVITE_REQUEST", true)
    end
end

function NSI:ToggleRaidManagerEvent(event, enable)
    if self.IsBuilding then return end
    if enable then
        f:RegisterEvent(event)
    else
        f:UnregisterEvent(event)
    end
end

function NSI:ParseAutoPromoteNames() -- original casing preserved, since nicknames are stored case-sensitively
    local list = {}
    local str = NSRT.QoL.AutoPromoteNames
    if str then
        for word in str:gmatch("[^,]+") do
            word = strtrim(word)
            if word ~= "" then
                list[#list + 1] = word
            end
        end
    end
    return list
end

function NSI:UpdateAutoPromoteEvents(enable)
    self:ToggleRaidManagerEvent("GROUP_ROSTER_UPDATE", enable)
    self:ToggleRaidManagerEvent("PARTY_LEADER_CHANGED", enable)
    if enable then
        self:ScheduleAutoPromotePass()
    elseif self.AutoPromoteTimer then
        self.AutoPromoteTimer:Cancel()
        self.AutoPromoteTimer = nil
    end
end

function NSI:ScheduleAutoPromotePass()
    if self.AutoPromoteTimer then
        self.AutoPromoteTimer:Cancel()
    end
    self.AutoPromoteTimer = C_Timer.NewTimer(1.5, function()
        self.AutoPromoteTimer = nil
        self:AutoPromotePass()
    end)
end

function NSI:ConvertPartyToRaid()
    if IsInRaid() then
        return
    end

    if self.ConvertToRaidTimer then
        self.ConvertToRaidTimer:Cancel()
    end
    local attempts = 0
    local maxAttempts = 60 -- ~60s
    self.ConvertToRaidTimer = C_Timer.NewTicker(1, function(ticker)
        attempts = attempts + 1

        if IsInRaid() then
            ticker:Cancel()
            self.ConvertToRaidTimer = nil
            return
        end

        if attempts >= maxAttempts then
            ticker:Cancel()
            self.ConvertToRaidTimer = nil
            return
        end

        -- Need at least one other member actually in the group before converting, and
        -- retry every tick until IsInRaid() confirms it: the call is a no-op while the
        -- group is still forming (e.g. the same instant the invite is accepted).
        if IsInGroup() and GetNumGroupMembers() >= 2 then
            if not InCombatLockdown() and UnitIsGroupLeader("player") then
                C_PartyInfo.ConvertToRaid()
            end
        end
    end)
end

function NSI:InviteOnlineGuildMembers()
    if not IsInGuild() then return end
    if IsInGroup() and not (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")) then return end

    local rankThreshold = NSRT.QoL.AutoInviteGuildRankIndex or 1
    local myName = self:IsForever() and self:GetRealName("player") or UnitName("player")
    local numMembers = GetNumGuildMembers()
    local invited = false
    for i = 1, numMembers do
        local name, rankName, rankIndex, level, className, zone, note, officerNote, online = GetGuildRosterInfo(i)
        if name and online and rankIndex and rankIndex <= rankThreshold then
            local bareName = (name:find("-", 1, true)) and name:match("^([^-]+)") or name
            if bareName ~= myName and not UnitInRaid(name) and not UnitInParty(name) then
                C_PartyInfo.InviteUnit(name)
                invited = true
            end
        end
    end

    if invited and (not IsInGroup() or UnitIsGroupLeader("player")) then
        self:ConvertPartyToRaid()
    end
end

function NSI:AutoPromotePass(force)
    if not force and not NSRT.QoL.AutoPromote then return end
    if not (UnitInRaid("player") and UnitIsGroupLeader("player")) then return end
    if InCombatLockdown() or C_InstanceEncounter.IsEncounterInProgress() then return end
    if self:Restricted() then return end

    local guildRankByName
    if NSRT.QoL.AutoPromoteOfficers and IsInGuild() then
        local numMembers = GetNumGuildMembers()
        if not numMembers or numMembers == 0 then
            C_Timer.After(2, function() self:AutoPromotePass(force) end)
            return
        end
        guildRankByName = {}
        for i = 1, numMembers do
            local name, rankName, rankIndex = GetGuildRosterInfo(i)
            if name and rankIndex then
                guildRankByName[name] = rankIndex
            end
        end
    end

    local nameList = self:ParseAutoPromoteNames()
    local rankThreshold = NSRT.QoL.AutoPromoteRankIndex or 1
    local isForever = self:IsForever()
    local realm = not isForever and GetNormalizedRealmName()

    -- Index eligible (not already leader/assistant) raid members every way we might need to look them up.
    local byUnit, byFullName, byBareNameLower, byFullNameLower = {}, {}, {}, {}
    for i = 1, 40 do
        local name = GetRaidRosterInfo(i)
        if not name then break end
        local unit = "raid"..i
        if not (UnitIsUnit(unit, "player") or UnitIsGroupAssistant(unit) or UnitIsGroupLeader(unit)) then
            local bareName = (strsplit("-", name))
            local fullName = isForever and name or name:find("-", 1, true) and name or (realm and name.."-"..realm) or name
            local entry = { unit = unit, fullName = fullName }
            byUnit[unit] = entry
            byFullName[fullName] = entry
            byFullNameLower[fullName:lower()] = entry
            local bareLower = bareName:lower()
            byBareNameLower[bareLower] = byBareNameLower[bareLower] or {}
            tinsert(byBareNameLower[bareLower], entry)
        end
    end

    local toPromote, queued = {}, {}
    local function Queue(entry)
        if not entry or queued[entry.unit] then return end
        queued[entry.unit] = true
        tinsert(toPromote, entry.unit)
    end

    if guildRankByName then
        for entryIndex, entry in pairs(byUnit) do
            local rankIndex = guildRankByName[entry.fullName]
            if rankIndex and rankIndex <= rankThreshold then
                Queue(entry)
            end
        end
    end

    for keywordIndex, keyword in ipairs(nameList) do
        -- Nicknames first: promote every raid member who shares this nickname, not just one.
        local characters = NSAPI:GetCharacters(keyword)
        if characters then
            for key in pairs(characters) do
                if key:find("-", 1, true) then
                    Queue(byFullName[key])
                else
                    for entryIndex, entry in ipairs(byBareNameLower[key:lower()] or {}) do
                        Queue(entry)
                    end
                end
            end
        end
        -- Then literal character names, in case the entry is actually someone's character name rather than a nickname.
        local lower = keyword:lower()
        Queue(byFullNameLower[lower])
        for entryIndex, entry in ipairs(byBareNameLower[lower] or {}) do
            Queue(entry)
        end
    end

    for idx, unit in ipairs(toPromote) do
        C_Timer.After((idx - 1) * 0.1, function()
            if not UnitExists(unit) then return end
            if UnitIsGroupAssistant(unit) or UnitIsGroupLeader(unit) then return end
            C_PartyInfo.PromoteToAssistant(unit)
        end)
    end
end
