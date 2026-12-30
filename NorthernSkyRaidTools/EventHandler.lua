-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace
local f = NSI.NSRTFrame
local debugLogFrame = CreateFrame("Frame")
local PendingGroupRosterUpdate = false
local IsForever = NSI:IsForever()
f:RegisterEvent("ENCOUNTER_START")
f:RegisterEvent("ENCOUNTER_END")
f:RegisterEvent("READY_CHECK")
f:RegisterEvent("READY_CHECK_FINISHED")
f:RegisterEvent("GROUP_FORMED")
f:RegisterEvent("GROUP_JOINED")
f:RegisterEvent("GROUP_LEFT")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_ADDED")
f:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_REMOVED")
f:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED")
f:RegisterEvent("START_PLAYER_COUNTDOWN")
f:RegisterEvent("CANCEL_PLAYER_COUNTDOWN")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("PLAYER_ROLES_ASSIGNED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
f:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")

function NSI:UpdateDebugLogEvents()
    if NSRT.Settings.DebugLogs then
        debugLogFrame:RegisterEvent("ENCOUNTER_WARNING")
        debugLogFrame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
        debugLogFrame:RegisterEvent("UNIT_TARGETABLE_CHANGED")
        debugLogFrame:RegisterUnitEvent("UNIT_FACTION", "boss1", "boss2", "boss3", "boss4")
        debugLogFrame:RegisterUnitEvent("UNIT_FLAGS", "boss1", "boss2", "boss3", "boss4")
        if not IsForever then
            self.RegisterCallback("NSRT_DebugAlerts", "NSRT_REMINDER_SHOW", function(event, info)
                if self.CurrentEncounterData and info.ReloeReminder and info.encID == self.CurrentEncounterData.encID then
                    self:LogTimeline(event, info.internalID)
                end
            end)
            debugLogFrame:RegisterUnitEvent("UNIT_SPELLCAST_START", "boss1", "boss2", "boss3", "boss4")
            debugLogFrame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "boss1", "boss2", "boss3", "boss4")
            debugLogFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "boss1", "boss2", "boss3", "boss4")
        end
    else
        self.CurrentEncounterData = nil
        self.DebugPrePullLocation = nil
        debugLogFrame:UnregisterEvent("ENCOUNTER_WARNING")
        debugLogFrame:UnregisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
        debugLogFrame:UnregisterEvent("UNIT_TARGETABLE_CHANGED")
        debugLogFrame:UnregisterEvent("UNIT_FACTION")
        debugLogFrame:UnregisterEvent("UNIT_FLAGS")
        if not IsForever then
            self.UnregisterCallback("NSRT_DebugAlerts", "NSRT_REMINDER_SHOW")
            debugLogFrame:UnregisterEvent("UNIT_SPELLCAST_START")
            debugLogFrame:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_START")
            debugLogFrame:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED")
        end
    end
end

f:SetScript("OnEvent", function(self, e, ...)
    NSI:EventHandler(e, true, false, ...)
end)

debugLogFrame:SetScript("OnEvent", function(self, e, info)
    NSI:LogTimeline(e, info)
end)

local TimelineEvents = {
    ENCOUNTER_TIMELINE_EVENT_ADDED = true,
    ENCOUNTER_TIMELINE_EVENT_REMOVED = true,
    ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED = true,
}

local function HandleTimelineEvent(self, event, value)
    if issecretvalue(value) then return end
    local added = event == "ENCOUNTER_TIMELINE_EVENT_ADDED"
    if added then
        if hasanysecretvalues(value.source, value.id) then return end
        if value.source ~= Enum.EncounterTimelineEventSource.Encounter then
            if not self:GetTimelineDifficulty() then return end
            self.CustomEvents = self.CustomEvents or {}
            self.CustomEvents[value.id] = true
            return
        end
    elseif self.CustomEvents and self.CustomEvents[value] then
        return
    end

    local detectPhase = self.EncounterID and self.DetectPhaseChange[self.EncounterID]
    local recording = self.CurrentEncounterData and NSRT.Settings.DebugLogs
    if not (detectPhase or recording) or not self:GetTimelineDifficulty() then return end
    local stateChanged = event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
    local state
    if stateChanged then
        state = C_EncounterTimeline.GetEventState(value)
        if issecretvalue(state) then return end
    end
    if recording then self:LogTimeline(event, value, state) end
    if detectPhase and self:Restricted() then
        if stateChanged then
            detectPhase(self, event, nil, state, value)
        else
            detectPhase(self, event, added and value or nil)
        end
    end
    if state == Enum.EncounterTimelineEventState.Canceled then
        HandleTimelineEvent(self, "ENCOUNTER_TIMELINE_EVENT_REMOVED", value)
    end
end

local function RefreshAfterCombat(self, updateFrames)
    self:RefreshRaidAuraSounds()
    if self.PendingAuraTrackingUpdate then
        self:InitAuraTracking(false, self.PendingAuraTrackingReconfigure)
    end
    if updateFrames and self.PendingUnitFramesUpdate then self:CacheUnitFrames() end
    if self.PendingAuraGlowRebuild then
        self:RebuildAuraGlows()
    elseif self.PendingAuraGlowUpdate then
        self:InitAuraGlows()
    end
    self:RefreshDebuffOverviewContainers()
end

local function RefreshGroupRoster()
    NSI.GroupUpdateTimer = nil
    local updateRoster = PendingGroupRosterUpdate
    PendingGroupRosterUpdate = false
    if updateRoster then NSI:InitAuraSystem() end
    NSI:RefreshRaidAuraSounds()
    if not updateRoster then return end
    if NSI:GetRaidDifficulty() then NSI:RefreshDebuffOverviewContainers() end
    NSI:CacheUnitFrames()
    if NSI.UpdateRaidBuffFrame then NSI:UpdateRaidBuffFrame() end
end

function NSI:EventHandler(e, wowevent, internal, ...) -- internal checks whether the event comes from addon comms. We don't want to allow blizzard events to be fired manually
    if wowevent and TimelineEvents[e] then
        HandleTimelineEvent(self, e, ...)
    elseif e == "ADDON_LOADED" and wowevent then
        local name = ...
        if name == "NorthernSkyRaidTools" then
            if not NSRTTimelineData then NSRTTimelineData = {} end
            self.Reminder = ""
            self.PersonalReminder = ""
            self.DisplayedReminder = ""
            self.DisplayedPersonalReminder = ""
            self.DisplayedExtraReminder = ""
            self.BlizzardNickNamesHook = false
            self.MRTNickNamesHook = false
            self.ReminderTimer = {}
            self.GlowStarted = {}
            self.UnitFrames = {}
            if self:GetProfileKey() then
                self.LoadedProfile = true
                self:LoadMyProfile()
                self:CreateMoveFrames()
            end
            self:InitNickNames()
        end
    elseif e == "PLAYER_LOGIN" and wowevent then
        if not self.LoadedProfile then
            self.LoadedProfile = true
            self:LoadMyProfile()
            self:CreateMoveFrames()
        end
        if not internal and self.InitWrapped then
            self:InitWrapped()
            if not NSRT.Season3AlertsReset then self:ResetSeason3EncounterAlerts() end
        end
        self:CreateGenericDisplays()
        self:InitLDB()
        self:InitRaidManager()
        if self.InitQoL then self:InitQoL() end
        self:InitPlayerStatsDisplay()
        self:RestoreBreakTimer()
        C_ChatInfo.RegisterAddonMessagePrefix("D5")
        C_ChatInfo.RegisterAddonMessagePrefix("BigWigs")
        f:RegisterEvent("CHAT_MSG_ADDON")
        self:CacheSounds()
        self.NSRTFrame:SetAllPoints(UIParent)
        self.LGF.RegisterCallback(self, "GETFRAME_REFRESH", "CacheUnitFrames")
        local MyFrame = self.LGF.GetUnitFrame("player") -- need to call this once to init the library properly I think
        self:InitAuraSystem(true)
        self:UpdateLibSpecRegistration()
        self:RebuildAuraSounds(true)
        self:UpdateDebugLogEvents()
        if NSRT.StoredSharedReminder then
            self.Reminder = NSRT.StoredSharedReminder
        else
            self:SetReminder(NSRT.ActiveReminder, false, true) -- loading active reminder from last session
        end
        self:RestorePersonalReminder(true)
        self:ProcessReminder()
        self:UpdateReminderFrame(true)
        if NSRT.Settings["Debug"] then
            NSI:Print("Debug mode is currently enabled. Please disable it with '/ns debug' unless you are specifically testing something.", "warn")
        end
        self:ImportReloeReminders()
        self:CacheUnitFrames()
        if self:Restricted() then return end
        if NSRT.Settings["MyNickName"] then self:SendNickName("Any") end -- only send nickname if it exists. If user has ever interacted with it it will create an empty string instead which will serve as deleting the nickname
        if NSRT.Settings["GlobalNickNames"] then -- add own nickname if not already in database (for new characters)
            local name, realm = self:GetRealName("player")
            local key = self:GetNickNameKey(name, realm)
            if (not NSRT.NickNames[key]) or (NSRT.Settings["MyNickName"] ~= NSRT.NickNames[key]) then
                self:NewNickName("player", NSRT.Settings["MyNickName"], name, realm)
            end
        end
    elseif e == "PLAYER_ENTERING_WORLD" then
        local IsLogin, IsReload = ...
        self.DebugPrePullLocation = nil
        if wowevent and not internal and self.WrappedEnteringWorld then self:WrappedEnteringWorld() end
        C_Timer.After(0.01, function()
            if not IsLogin and not IsReload and not PendingGroupRosterUpdate and self:IsForever() then
                local tank = self.AuraTrackingState and self.AuraTrackingState.Tank
                if (tank and tank.active or false) ~= self:ShouldTrackCoTank() then self:InitAuraSystem() end
            end
            if not self:GetRaidDifficulty() then self:HideAllReminders(true) end
            if self.LoadedProfile then
                self:UpdateNoteFrame("ReminderFrame", NSRT.ReminderSettings.ReminderFrame, "skip")
                self:UpdateNoteFrame("PersonalReminderFrame", NSRT.ReminderSettings.PersonalReminderFrame, "skip")
                self:UpdateNoteFrame("ExtraReminderFrame", NSRT.ReminderSettings.ExtraReminderFrame, "skip")
            end
        end)
        C_Timer.After(2, function()
            self:CacheUnitFrames()
        end)
    elseif e == "READY_CHECK_FINISHED" and wowevent then
        self:HideReadyCheckConsumables()
    elseif e == "ENCOUNTER_START" and wowevent then
        local encounterID, encounterName, eventDifficultyID, groupSize = ...
        local diff = self:GetEncounterDifficulty(encounterID, eventDifficultyID)
        if internal then diff = 16 end
        if not internal then
            self:LogTimeline(e, ...)
            if self.StartWrappedPull then self:StartWrappedPull(encounterID, eventDifficultyID) end
        end
        if not diff then return end
        local alertDifficulty = self.ForeverEncounterAlertDifficulty or diff
        if self.NSUI then self:StopAllPreviews() end
        self.NSRTFrame.generic_display:Hide()
        self.EncounterID = encounterID
        if self.PrePullReminderTimers then
            for timerIndex, timer in ipairs(self.PrePullReminderTimers) do timer:Cancel() end
        end
        self.PrePullReminderTimers = {}
        self.PrePullTimerEndTime = GetTime()
        self:LoadPersReminder(self.EncounterID)
        if not self.ProcessedReminder then -- should only happen if there was never a ready check, good to have this fallback though in case the user connected/zoned in after a ready check or they never did a ready check
            self:ProcessReminder()
        end
        self.IsInPreview = false
        self:InitAuraTracking(true)
        self.AuraGlowManualState = {}
        self.AuraGlowLoadCache = {}
        self:InitAuraGlows()
        self.Phase = 1
        self.PhaseSwapTime = GetTime()
        self.ReminderText = self.ReminderText or {}
        self.ReminderIcon = self.ReminderIcon or {}
        self.ReminderBar = self.ReminderBar or {}
        self.ReminderTimer = self.ReminderTimer or {}
        self.AllGlows = self.AllGlows or {}
        self.GlowStarted = {}
        self.Timelines = {}
        self.RemovedTimelines = {}
        self.CustomEvents = self.CustomEvents or {}
        self.DefaultAlertID = 10000
        if not IsForever then
            if self.AddAssignments[self.EncounterID] then self.AddAssignments[self.EncounterID](self) end
            if self.EncounterAlertStart[self.EncounterID] then self.EncounterAlertStart[self.EncounterID](self) end
        end
        self:FireEncounterAlerts(encounterID, alertDifficulty)
        if not IsForever then self:StartPaceComparison(encounterID, diff) end
        self.EncounterAlertHookEncounterID = encounterID
        self.EncounterAlertHookDifficulty = alertDifficulty
        self.EncounterAlertHookPhase = self.Phase
        self:StartReminders(self.Phase)
        self:StartNoteCountdown()
        self:RunEncounterAlertHooks("onEncounterStart", encounterID, alertDifficulty, encounterID, encounterName, eventDifficultyID, groupSize)
    elseif e == "ENCOUNTER_END" and wowevent then
        self:LogTimeline(e, ...)
        local encID, encounterName, eventDifficultyID, groupSize, success = ...
        if not internal and self.EndWrappedPull then self:EndWrappedPull(encID, eventDifficultyID, success) end
        local diff = self:GetEncounterDifficulty(encID, eventDifficultyID)
        if internal then diff = 16 end
        self.CustomEvents = {}
        self.PrePullTimerEndTime = nil
        self.EncounterAlertHookEncounterID = nil
        self.EncounterAlertHookDifficulty = nil
        self.EncounterAlertHookPhase = nil
        if not diff then
            if self.EncounterAlertEnvironments then self.EncounterAlertEnvironments[encID] = nil end
            return
        end
        local alertDifficulty = self.ForeverEncounterAlertDifficulty or diff
        self:RunEncounterAlertHooks("onEncounterEnd", encID, alertDifficulty, encID, encounterName, eventDifficultyID, groupSize, success)
        self:EncounterRegister(nil, nil, nil, nil, true)
        if not IsForever then self:StopPaceComparison() end
        self:HideAllReminders(true)
        self:InitAuraSystem()
        self.AuraGlowManualState = {}
        self.AuraGlowLoadCache = nil
        self:UpdateAuraGlowVisibility()
        if NSRT.ReminderSettings.NoteCountdown then
            self:UpdateReminderFrame(true) -- need to recalculate reminders if the user has countdown enabled
        end
        if success and success ~= 0 then
            local NoteName = NSRT.AutoLoadNote and NSRT.AutoLoadNote[encID]
            local HasAutoLoadNote = NoteName and NSRT.Reminders[NoteName]
            if NSRT.ReminderSettings.ClearOnKill then
                C_Timer.After(0, function()
                    if not HasAutoLoadNote then NSI:SetReminder(nil) end
                    NSI:SetReminder(nil, true)
                end)
            end
            if HasAutoLoadNote then
                C_Timer.After(2, function()
                    if self:Restricted() then return end
                    if UnitIsGroupLeader("player") or UnitIsGroupAssistant("player") then
                        self:Broadcast("NSI_REM_SHARE", "RAID", NSRT.Reminders[NoteName], nil, true)
                    end
                end)
            end
        end
    elseif (e == "START_PLAYER_COUNTDOWN" or e == "CANCEL_PLAYER_COUNTDOWN") and wowevent then -- Do basically the same thing as ready check in case one of them is skipped.
        if e == "CANCEL_PLAYER_COUNTDOWN" and not internal and self.CountWrappedEvent then self:CountWrappedEvent(e) end
        if self.EncounterID then return end
        if not IsForever and not internal and NSRT.Settings.DebugLogs then self:LogTimeline(e, ...) end
        self:HandlePrePullReminders(e, ...)
        if e == "CANCEL_PLAYER_COUNTDOWN" then return end
        if self.LastBroadcast and self.LastBroadcast > GetTime() - 30 then return end -- only do this if there was no recent ready check basically
        self.LastBroadcast = GetTime()
        if UnitIsGroupLeader("player") and UnitInRaid("player") then
            local tosend = false
            if NSRT.ReminderSettings.AutoShare then
                tosend = self.Reminder
            end
            self:Broadcast("NSI_REM_SHARE", "RAID", tosend, NSRT.AssignmentSettings, false)
            self.Assignments = NSRT.AssignmentSettings
        end
    elseif e == "READY_CHECK" and wowevent then
        local initiator = ...
        local raidDifficulty = self:GetRaidDifficulty()
        if raidDifficulty and IsForever then
            self:RefreshRaidAuraSounds()
            self:LoadPersReminder(self:GetEncounterIDFromCurrentZone())
        elseif raidDifficulty or self:DifficultyCheck({23}) then
            self:LoadPersReminder(self:GetEncounterIDFromCurrentZone())
            if NSRT.ReadyCheckSettings.ConsumablesDisplay then
                self:ShowReadyCheckConsumables(initiator)
            else
                self:HideReadyCheckConsumables()
            end
            C_Timer.After(1, function()
                self:EventHandler("NSI_READY_CHECK", false, true)
            end)
        end
        if UnitIsGroupLeader("player") and UnitInRaid("player") then
            -- always doing this, even outside of raid to allow outside raidleading to work. The difficulty check will instead happen client-side
            local tosend = false
            if NSRT.ReminderSettings.AutoShare then
                tosend = self.Reminder
            end
            self:Broadcast("NSI_REM_SHARE", "RAID", tosend, NSRT.AssignmentSettings, false)
            self.Assignments = NSRT.AssignmentSettings
        end
        if C_ChatInfo.InChatMessagingLockdown() then return end
        self.LastBroadcast = GetTime()
        if self:Restricted() then return end
        if NSRT.Settings["CheckCooldowns"] and self:DifficultyCheck({15, 16}) and UnitInRaid("player") then -- only heroic& mythic because in normal you just wanna go fast and don't care about someone having a cd
            self:CheckCooldowns()
        end
    elseif e == "NSI_REM_SHARE"  and internal then
        local unit, reminderstring, assigntable, skipcheck = ...
        if (UnitIsGroupLeader(unit) or (UnitIsGroupAssistant(unit) and skipcheck)) and (self:GetRaidDifficulty() or skipcheck) then -- skipcheck allows manually sent reminders to bypass difficulty checks
            if reminderstring and type(reminderstring) == "string" and reminderstring ~= "" and ((not NSRT.ReminderSettings.OnlyReceiveGuild) or self:IsInSameGuild(unit)) then
                self.Reminder = reminderstring
                NSRT.StoredSharedReminder = reminderstring
                self.ReminderReceivedTime = GetTime()
                self:FireCallback("NSRT_REMINDER_CHANGED", self.PersonalReminder, self.Reminder)
            end
            self:ProcessReminder()
            self:UpdateReminderFrame(true)
            if skipcheck then self:FlashNoteBackgrounds() end -- only show animation if reminder was manually shared
            if assigntable then self.Assignments = assigntable end
        end
    elseif e == "NSI_READY_CHECK" and internal then
        self:InitAuraSystem()
        self:RebuildAuraSounds()
        local raidDifficulty = self:GetRaidDifficulty()
        if raidDifficulty then
            self:CacheUnitFrames()
            self:RefreshDebuffOverviewContainers()
        end
        local text = ""
        if UnitLevel("player") < 90 then return end
        self:CheckRaidBuff()
        if NSRT.ReadyCheckSettings.RaidBuffCheck and not self:Restricted() then
            local buff = self:BuffCheck()
            if buff and buff ~= "" then text = buff end
        end
        if NSRT.ReadyCheckSettings.SoulstoneCheck and not self:Restricted() then
            text = self:SoulstoneCheck(text)
        end
        if NSRT.ReadyCheckSettings.SourceOfMagicCheck and not self:Restricted() then
            text = self:SourceOfMagicCheck(text)
        end
        if NSRT.ReadyCheckSettings.BlisteringScalesCheck and not self:Restricted() then
            text = self:BlisteringScalesCheck(text)
        end
        if NSRT.ReadyCheckSettings.SymbioticRelationshipCheck and not self:Restricted() then
            text = self:SymbioticRelationshipCheck(text)
        end
        if NSRT.ReadyCheckSettings.DisplayGroupCheck and not self:Restricted() then
            local groupNumber = self:GetSubGroup("player")
            if groupNumber then
                local groupText = "You are in group |cFF00FFFF" ..groupNumber .. "|r"
                if text == "" then
                    text = groupText
                else
                    text = text.."\n"..groupText
                end
            end
        end
        if raidDifficulty and NSRT.ReadyCheckSettings.AssignedSpellCheck and not self:Restricted() then
            text = self:AssignedSpellCheck(text)
        end
        if self.ReadyCheckAssignments then
            for _, assignText in ipairs(self.ReadyCheckAssignments) do
                if text == "" then
                    text = assignText
                else
                    text = text.."\n"..assignText
                end
            end
        end
        text = self:GearCheck(text)
        if text ~= "" then
            self:DisplayText(text)
        end
    elseif e == "GROUP_FORMED" and wowevent then
        if self:Restricted() then return end
        if NSRT.Settings["MyNickName"] then self:SendNickName("Any", true) end -- only send nickname if it exists. If user has ever interacted with it it will create an empty string instead which will serve as deleting the nickname
        if self.NSUI and self.NSUI.reminders_frame and self.NSUI.reminders_frame.UpdateButtonAccess then
            self.NSUI.reminders_frame.UpdateButtonAccess()
        end
    elseif e == "GROUP_JOINED" and wowevent then
        C_Timer.After(1, function() self:RequestBreakTimerSync() end)
    elseif e == "GROUP_LEFT" and wowevent then
        self.BreakTimerSyncRequested = nil
        self.BreakTimerSyncPending = nil
    elseif e == "NSI_VERSION_CHECK" and internal then
        if self:Restricted() then return end
        if not self.VersionCheckData then return end -- ignore stale responses from a previous check
        local unit, ver, ignoreCheck, requestID = ...
        if requestID ~= self.VersionCheckData.requestID then return end
        self:VersionResponse({name = UnitName(unit), version = ver, ignoreCheck = ignoreCheck})
    elseif e == "NSI_VERSION_REQUEST" and internal then
        local unit, type, name, encID, diffID, requestID = ...
        if UnitExists(unit) and UnitIsUnit("player", unit) then return end -- don't send to yourself
        if UnitExists(unit) then
            local u, ver, url, ignoreCheck = self:GetVersionNumber(type, name, unit, encID, diffID)
            self:Broadcast("NSI_VERSION_CHECK", "WHISPER", unit, ver, ignoreCheck, requestID)
        end
    elseif e == "NSI_NICKNAMES_COMMS" and internal then
        if self:Restricted() then return end
        local unit, nickname, name, realm, requestback, channel = ...
        if UnitExists(unit) and UnitIsUnit("player", unit) then return end -- don't add new nickname if it's yourself because already adding it to the database when you edit it
        if requestback and (UnitInRaid(unit) or UnitInParty(unit)) then self:SendNickName(channel, false) end -- send nickname back to the person who requested it
        self:NewNickName(unit, nickname, name, realm, channel)
    elseif (e == "GROUP_ROSTER_UPDATE" or e == "PLAYER_ROLES_ASSIGNED") and wowevent then
        local rosterChanged = e == "GROUP_ROSTER_UPDATE"
        if rosterChanged then
            PendingGroupRosterUpdate = true
            if self.ArrangeGroups then self:ArrangeGroups() end
        end
        if self.GroupUpdateTimer then self.GroupUpdateTimer:Cancel() end
        self.GroupUpdateTimer = C_Timer.NewTimer(2, RefreshGroupRoster)
        if not rosterChanged or self:Restricted() then return end
        if self.InviteInProgress and self.InviteList then
            if not UnitInRaid("player") then
                C_PartyInfo.ConvertToRaid()
                C_Timer.After(1, function() -- send invites again if player is now in a raid
                    if UnitInRaid("player") then
                        self:InviteList(self.CurrentInviteList)
                        self.InviteInProgress = nil
                    end
                end)
            end
        end
    elseif e == "ADDON_RESTRICTION_STATE_CHANGED" and wowevent then
        local restrictionType, restrictionState = ...
        local combat = restrictionType == Enum.AddOnRestrictionType.Combat or restrictionType == Enum.AddOnRestrictionType.Encounter
        if combat and self.Practice and restrictionState == Enum.AddOnRestrictionState.Activating then
            self:StopPractice(true)
        end
        if self.BreakTimerSyncPending and not C_ChatInfo.InChatMessagingLockdown() then
            self:RequestBreakTimerSync()
        end
        if combat and restrictionState == Enum.AddOnRestrictionState.Inactive then
            RefreshAfterCombat(self, true)
        end
    elseif e == "PLAYER_REGEN_ENABLED" and wowevent then
        RefreshAfterCombat(self, false)
    elseif e == "ACTIVE_PLAYER_SPECIALIZATION_CHANGED" and wowevent then
        if not self.EncounterID then
            self:LoadPersReminder(self:GetEncounterIDFromCurrentZone() or self:EncIDFromReminder(self.LoadedPersonalReminder, true))
        end
        self:InitAuraTracking()
        self.AuraGlowLoadCache = nil
        self:InitAuraGlows()
    elseif e == "CHAT_MSG_ADDON" and wowevent then
        self:ReceiveExternalBreakTimer(...)
    elseif e == "NSI_BREAK_TIMER" and internal then
        local unit, seconds, endServerTime, duration = ...
        self:ReceiveBreakTimer(unit, seconds, endServerTime, duration)
    elseif e == "NSI_BREAK_TIMER_SYNC_REQUEST" and internal then
        local unit = ...
        self:SendBreakTimerSync(unit)
    elseif e == "NSI_BREAK_TIMER_SYNC" and internal then
        local unit, endServerTime, duration = ...
        self:ReceiveBreakTimerSync(unit, endServerTime, duration)
    elseif e == "QoL_Comms" and internal and self.QoLEvents then
        self:QoLEvents(e, ...)
    elseif e == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        if self:Restricted() and self.EncounterID and self.DetectPhaseChange[self.EncounterID] then self.DetectPhaseChange[self.EncounterID](self, e) end
    elseif e == "PLAYER_LOGOUT" and wowevent then
        if not internal and self.UpdateWrappedBreak then self:UpdateWrappedBreak() end
        self:SaveProfile()
    end
end
