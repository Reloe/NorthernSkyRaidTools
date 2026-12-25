-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

SLASH_NSUI1 = "/ns"
SLASH_NSUI2 = "/nsrt"
SlashCmdList["NSUI"] = function(msg)
    local function LoadUI(showOptions, pendingTabName)
        if NSI:LoadUI(showOptions, pendingTabName) then return true end
        NSI:ShowUIDisabledMessage()
        return false
    end

    local function OpenUI(tabName)
        if not LoadUI(true, tabName) then return end
        NSI.NSUI:Show()
        if tabName then NSI.NSUI.MenuFrame:SelectTabByName(tabName) end
    end

    if msg == "wipe" then
        wipe(NSRT)
        ReloadUI()
    elseif msg == "debug" then
        if NSRT.Settings["Debug"] then
            NSRT.Settings["Debug"] = false
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Debug mode is now disabled"))
        else
            NSRT.Settings["Debug"] = true
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Debug mode is now enabled, please disable it when you are done testing."))
        end
    elseif msg == "cd" then
        NSI:RunWhenUIReady(function()
            local frame = NSI.NSUI.cooldowns_frame
            frame:SetShown(not frame:IsShown())
        end)
    elseif msg == "reminders" or msg == "r" then
        OpenUI("SharedNotes")
    elseif msg == "preminders" or msg == "pr" then
        OpenUI("PersonalNotes")
    elseif msg == "note" or msg == "n" then -- Toggle Showing/Hiding ALL Notes
        local ShouldShow = not (NSRT.ReminderSettings.ReminderFrame.enabled or NSRT.ReminderSettings.PersonalReminderFrame.enabled or NSRT.ReminderSettings.ExtraReminderFrame.enabled)
        NSRT.ReminderSettings.ReminderFrame.enabled = ShouldShow
        NSRT.ReminderSettings.PersonalReminderFrame.enabled = ShouldShow
        NSRT.ReminderSettings.ExtraReminderFrame.enabled = ShouldShow
        NSI:ProcessReminder()
        NSI:UpdateReminderFrame(true)
    elseif msg == "anote" or msg == "an" or msg == "snote" or msg == "sn" then -- Toggle the "All Reminders Note"
        NSRT.ReminderSettings.ReminderFrame.enabled = not NSRT.ReminderSettings.ReminderFrame.enabled
        NSI:ProcessReminder()
        NSI:UpdateReminderFrame(false, true)
    elseif msg == "pnote" or msg == "pn" then -- Toggle the "Personal Reminders Note"
        NSRT.ReminderSettings.PersonalReminderFrame.enabled = not NSRT.ReminderSettings.PersonalReminderFrame.enabled
        NSI:ProcessReminder()
        NSI:UpdateReminderFrame(false, false, true)
    elseif msg == "tnote" or msg == "tn" then -- Toggle the "Text Note"
        NSRT.ReminderSettings.ExtraReminderFrame.enabled = not NSRT.ReminderSettings.ExtraReminderFrame.enabled
        NSI:ProcessReminder()
        NSI:UpdateReminderFrame(false, false, false, true)
    elseif msg == "clear" or msg == "c" then -- Clear Active Reminder
        NSI:SetReminder(nil)
        if UnitIsGroupLeader("player") or UnitIsGroupAssistant("player") then NSI:Broadcast("NSI_REM_SHARE", "RAID", " ", nil, true) end
    elseif msg == "pclear" or msg == "pc" then -- Clear Active Personal Reminder
        NSI:SetReminder(nil, true)
    elseif msg == "timeline" or msg == "tl" then
        NSI:RunWhenUIReady(function()
            NSI:ToggleTimelineWindow()
        end)
    elseif msg:match("^break") or msg:match("^brb") then
        NSI:BreakCommand(msg:match("^%a+%s*(.*)$"))
    elseif msg == "invite" then
        if NSI.InviteFromReminder then NSI:InviteFromReminder(NSRT.ActiveReminder, true) end
    elseif msg == "inv" then
        if NSI.InviteOnlineGuildMembers then NSI:InviteOnlineGuildMembers() end
    elseif msg == "arrange" then
        if NSI.ArrangeFromReminder then NSI:ArrangeFromReminder(NSRT.ActiveReminder, true) end
    elseif msg == "debuglogs" then
        NSRT.Settings.DebugLogs = not NSRT.Settings.DebugLogs
        NSI:UpdateDebugLogEvents()
        if NSRT.Settings.DebugLogs then
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Debug logs are now enabled"))
        else
            NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Debug logs are now disabled."))
        end
    elseif msg == "resetlogs" then
        NSRTTimelineData = {}
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Timeline logs have been reset."))
    elseif msg:lower():match("^lc%s+options%s*$") then -- before the module's commands: works while it is off too
        OpenUI("LootCouncil")
    elseif msg == "lc" or msg:match("^lc%s") then
        NSI.Modules:HandleLootCommand(msg:match("^%a+%s*(.*)$"))
    elseif msg == "help" then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Available commands: (either '/ns' or '/nsrt' work)\n"))
        print(NSI:Loc("  |cFF00FFFF/ns debug|r - Toggle debug mode - mainly used for development"))
        print(NSI:Loc("  |cFF00FFFF/ns wipe|r - Wipe ALL NSRT settings and reload UI"))
        print(NSI:Loc("  |cFF00FFFF/ns cd|r - Toggle cooldowns frame"))
        print(NSI:Loc("  |cFF00FFFF/ns clear|r or |cFF00FFFF/ns c|r - Clear active reminder"))
        print(NSI:Loc("  |cFF00FFFF/ns pclear|r or |cFF00FFFF/ns pc|r - Clear active personal reminder"))
        print(NSI:Loc("  |cFF00FFFF/ns reminders|r or |cFF00FFFF/ns r|r - Shortcut to shared reminders list"))
        print(NSI:Loc("  |cFF00FFFF/ns preminders|r or |cFF00FFFF/ns pr|r - Shortcut to personal reminders list"))
        print(NSI:Loc("  |cFF00FFFF/ns note|r or |cFF00FFFF/ns n|r - Toggle all notes (all reminders, personal reminders, and text note)"))
        print(NSI:Loc("  |cFF00FFFF/ns anote|r or |cFF00FFFF/ns an|r or |cFF00FFFF/ns snote|r or |cFF00FFFF/ns sn|r - Toggle shared reminders note"))
        print(NSI:Loc("  |cFF00FFFF/ns pnote|r or |cFF00FFFF/ns pn|r - Toggle personal reminders note"))
        print(NSI:Loc("  |cFF00FFFF/ns tnote|r or |cFF00FFFF/ns tn|r - Toggle text note"))
        print(NSI:Loc("  |cFF00FFFF/ns timeline|r or |cFF00FFFF/ns tl|r - Toggle timeline window"))
        print(NSI:Loc("  |cFF00FFFF/ns break <minutes>|r or |cFF00FFFF/ns brb <minutes>|r - Start a raid break timer for everyone in the group, use 0 to cancel it"))
        print(NSI:Loc("  |cFF00FFFF/ns invite|r - Invite players from active reminder to group"))
        print(NSI:Loc("  |cFF00FFFF/ns inv|r - Invite online guild members (same as the QoL tab button)"))
        print(NSI:Loc("  |cFF00FFFF/ns arrange|r - Arrange players from active reminder in group"))
        print(NSI:Loc("  |cFF00FFFF/ns lc|r - Loot council: |cFF00FFFF/ns lc loot|r (council window), |cFF00FFFF/ns lc options|r (settings tab), |cFF00FFFF/ns lc roll|r (responding window), |cFF00FFFF/ns lc history|r, |cFF00FFFF/ns lc trade|r (trade window), |cFF00FFFF/ns lc start|r, |cFF00FFFF/ns lc test|r, |cFF00FFFF/ns lc end|r (ends session and any test), |cFF00FFFF/ns lc stop|r (test only), |cFF00FFFF/ns lc status|r, |cFF00FFFF/ns lc on|r, |cFF00FFFF/ns lc off|r"))
    elseif msg == "" then
        if LoadUI(true) then NSI.NSUI:ToggleOptions() end
    elseif msg then
        NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Unknown command. Type |cFF00FFFF/ns help|r for a list of commands."), "warn")
    else
        if LoadUI(true) then NSI.NSUI:ToggleOptions() end
    end
end
