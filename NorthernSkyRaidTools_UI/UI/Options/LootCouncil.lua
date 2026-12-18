-- ============================================================
--  Options/LootCouncil.lua - the Loot Council tab
--
--  Owns: the tab's option tables. The first control is a quick on/off for taking part (it pauses
--  the loaded module; the addon itself is enabled only in the AddOns list, and the switch turns
--  itself back on at the next login). Every other control reads and writes
--  the module's own saved data and does nothing visible while the module is off, so the tab
--  can be built once and works as soon as the switch is turned on.
-- ============================================================
local NSI = _G.NorthernSkyRaidTools
local DF = _G["DetailsFramework"]
NSI.UI = NSI.UI or {}
NSI.UI.Options = NSI.UI.Options or {}

local function LC()
    return NSI.Modules and NSI.Modules:IsLoaded("LootCouncil") and NSI.LootCouncil or nil
end

-- The module only when it is loaded and not paused (for anything that opens a window or acts).
local function Live()
    local lc = LC()
    return lc and not lc.dead and lc or nil
end

local function Ruleset()
    local lc = LC()
    return lc and lc.DB.G().ruleset or nil
end

local function NeedModule()
    NSI:Print(NSI:Loc("|cFF00FFFFNSRT|r Loot Council is off. Turn on the switch at the top of this tab, or enable the addon in the AddOns list and /reload."), "warn")
end

local function Settings()
    local lc = LC()
    return lc and lc.DB.Settings() or nil
end

-- Push the leader's changed ruleset out when the leader edits it during a raid.
local function Changed()
    local lc = LC()
    if lc then lc.Ruleset.Reapply() end
end

local function List(values, getKey, setKey)
    local out = {}
    for _, v in ipairs(values) do
        out[#out + 1] = {
            label = NSI:Loc(v.label), phraseId = v.label, value = v.value,
            onclick = function() setKey(v.value) end,
        }
    end
    return out
end

local function RulesetToggle(key, name, desc)
    return {
        type = "toggle", boxfirst = true, name = name, desc = desc,
        get = function() local r = Ruleset(); return r and r[key] or false end,
        set = function(_, _, value) local r = Ruleset(); if r then r[key] = value; Changed() end end,
    }
end

-- Green / red dot: is the loot council running for the group you are in right now (armed = the raid leader said
-- yes and their ruleset is applied). The reason after a red dot says what is missing.
local DOT_ON, DOT_OFF = "|TInterface\\COMMON\\Indicator-Green:16|t", "|TInterface\\COMMON\\Indicator-Red:16|t"
local function CouncilStatusText()
    local lc = LC()
    if lc and not lc.dead and lc.State.IsArmed() then
        local text = DOT_ON .. " |cff33ff66" .. NSI:Loc("Loot council is active for this raid group") .. "|r"
        local ml = lc.Ruleset.MLKey()
        if ml then text = text .. " (" .. lc.Roster.Display(ml) .. ")" end
        return text
    end
    local why
    if not lc or lc.dead then why = "the loot council is switched off"
    elseif not IsInRaid() then why = "you are not in a raid group"
    elseif lc.Roster.IsLeader(lc.Roster.MyKey()) then why = "use \"Use for this raid\" below"
    else why = "the raid leader has not turned it on" end
    return DOT_OFF .. " |cffff4040" .. NSI:Loc("Loot council is inactive for this raid group") .. "|r |cff999999(" .. NSI:Loc(why) .. ")|r"
end

-- The tab is built once, so keep the status line current while the tab is open. The page is only refreshed
-- when the line changes, so typing in a text box is not overwritten. shownStatus is what is on screen: it is
-- recorded whenever the line is drawn, including by the refresh that a tab switch does.
local shownStatus
local function StatusLabel()
    shownStatus = CouncilStatusText()
    return shownStatus
end
local function RefreshStatus()
    local menu = NSI.UI and NSI.UI.Core and NSI.UI.Core.NSUI and NSI.UI.Core.NSUI.MenuFrame
    local frame = menu and menu.CurrentName == "LootCouncil" and menu.AllFramesByName.LootCouncil
    if not (frame and frame.RefreshOptions and frame:IsVisible()) then return end
    if CouncilStatusText() == shownStatus then return end
    frame.RefreshOptions()
end

local statusTicker
local function KeepStatusFresh()
    if statusTicker then return end
    statusTicker = C_Timer.NewTicker(0.5, RefreshStatus)
end

-- "Use for this raid" / "Stop for this raid": say so when the module is off instead of doing nothing, then
-- bring the status line up to date at once.
local function SetForRaid(yes)
    local lc = Live()
    if not lc then NeedModule() return end
    lc.State.SetForThisRaid(yes)
    RefreshStatus()
end

local function BuildOptions()
    local O = {}
    local function add(t) O[#O + 1] = t end

    add({ type = "label", get = StatusLabel })
    KeepStatusFresh()

    add({ type = "label", get = function() return "Loot Council" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    add({
        type = "toggle", boxfirst = true, name = "Enable Loot Council",
        desc = "Quickly stops or resumes your part in the loot council: while it is off you take no part (no windows, no messages). It does not change the addon's checkbox in the game's AddOns list, which is the only way to load or unload the module, and it switches itself back on at your next login (a /reload keeps your choice).",
        get = function() return NSI.Modules:IsActive("LootCouncil") end,
        set = function(_, _, value) NSI.Modules:SetActive("LootCouncil", value) end,
    })
    add({
        type = "button", name = "Open Loot Council", desc = "Opens the council window.",
        func = function() NSI.Modules:HandleLootCommand("") end,
    })
    add({
        type = "button", name = "Trades", desc = "Items you hold that still have to be traded.",
        func = function() local lc = Live(); if not lc then NeedModule() elseif lc.EnsureUI() then lc.UI.TradesFrame.Open() end end,
    })
    add({
        type = "button", name = "History", desc = "Award history for the current season.",
        func = function() local lc = Live(); if not lc then NeedModule() elseif lc.EnsureUI() then lc.UI.HistoryFrame.Open() end end,
    })
    add({
        type = "button", name = "Response Buttons", desc = "Choose the response buttons raiders see, their colours, and which ones need a note.",
        func = function() local lc = Live(); if not lc then NeedModule() elseif lc.EnsureUI() then lc.UI.ResponseEditor.Open() end end,
    })
    add({
        type = "button", name = "Run Test Session", desc = "Opens a simulated session on your own, no group needed.",
        func = function() NSI.Modules:HandleLootCommand("test") end,
    })

    add({ type = "label", get = function() return "When You Lead a Raid" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    add({
        type = "select", name = "When I become raid leader",
        desc = "Ask shows a prompt once per raid. The answer is remembered until you leave the group or lose lead.",
        get = function() local s = Settings(); return s and s.onLead or "ask" end,
        set = function() end,
        values = function()
            return List({ { label = "Ask me", value = "ask" }, { label = "Always use it", value = "always" }, { label = "Never use it", value = "never" } },
                nil, function(v) local s = Settings(); if s then s.onLead = v end end)
        end,
    })
    add({
        type = "button", name = "Use for this raid", desc = "Turn the loot council on for the group you are leading.",
        func = function() SetForRaid(true) end,
    })
    add({
        type = "button", name = "Stop for this raid", desc = "Stand everyone down for the group you are leading.",
        func = function() SetForRaid(false) end,
    })

    add({ type = "label", get = function() return "Your Loot Settings (only affect you)" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    add({
        type = "toggle", boxfirst = true, name = "Tell me when a raid uses Northern Sky",
        desc = "Prints a chat message when you join a raid whose leader has the loot council on, so you know it is active for that session.",
        get = function() local s = Settings(); return not s or s.joinNotice ~= false end,
        set = function(_, _, value) local s = Settings(); if s then s.joinNotice = value end end,
    })
    add({
        type = "toggle", boxfirst = true, name = "Auto-pass Blizzard rolls",
        desc = "When a raid uses the loot council, pass on Blizzard's roll so the loot master can collect the item. Skipped when the loot master is offline or in another zone.",
        get = function() local s = Settings(); return s and s.autoPass or false end,
        set = function(_, _, value) local s = Settings(); if s then s.autoPass = value end end,
    })
    add({
        type = "toggle", boxfirst = true, name = "Only auto-pass in guild groups",
        desc = "Recommended. In a group that is mostly not your guild (a pug) you keep your normal rolls, so nobody can take loot from you.",
        get = function() local s = Settings(); return s and s.autoPassGuildOnly or false end,
        set = function(_, _, value) local s = Settings(); if s then s.autoPassGuildOnly = value end end,
    })
    add({
        type = "toggle", boxfirst = true, name = "Auto-pass items I cannot use",
        desc = "Answers Pass for you on armor your class cannot wear (for example plate on a cloth wearer), so you are not asked. Weapons and accessories are never auto-passed.",
        get = function() local s = Settings(); return s and s.autoPassUnusable or false end,
        set = function(_, _, value) local s = Settings(); if s then s.autoPassUnusable = value end end,
    })
    add({
        type = "toggle", boxfirst = true, name = "Show auto-passed items under Already voted",
        desc = "Items that were passed for you because your class cannot use them stay in the response window's Already voted list, so you can still change the answer. Turn off to hide them.",
        get = function() local s = Settings(); return not s or s.showAutoPassed ~= false end,
        set = function(_, _, value)
            local s = Settings()
            if s then s.showAutoPassed = value end
            local lc = Live()
            if lc and lc.Frames.LootFrame then lc.Frames.LootFrame.Refresh() end
        end,
    })

    add({ type = "breakline" })     -- right column: what the raid leader sets for everyone

    add({ type = "label", get = function() return "Ruleset (sent to the raid when you lead)" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    local function Audience(key, name, desc)
        return {
            type = "select", name = name, desc = desc,
            get = function() local r = Ruleset(); return r and r[key] or "council" end,
            set = function() end,
            values = function()
                return List({ { label = "Everyone", value = "all" }, { label = "Loot Council", value = "council" } },
                    nil, function(v) local r = Ruleset(); if r then r[key] = v; Changed() end end)
            end,
        }
    end
    add(Audience("viewWindow", "Who can see the voting window?", "Loot Council: raiders only get their response window and chat messages."))
    add(Audience("voters", "Who can vote?", "Everyone: any raider who can see the voting window may vote."))
    add(RulesetToggle("multiVote", "Allow voting for several people", "Each voter may vote for more than one candidate on the same item."))
    add(RulesetToggle("anonymous", "Anonymous voting", "Hide who each council member voted for."))
    add(RulesetToggle("chatAnnounce", "Announce in raid chat", "A raid chat line when the council is turned on."))
    add(RulesetToggle("announceAwards", "Print awarded items in chat", "A raid chat line for every award (item, winner and reason), and when an award is changed to another player."))
    add(RulesetToggle("directTrade", "Looters trade straight to the winner", "On: whoever looted an awarded item is asked to trade it to the winner. Off: they are asked to trade it to the loot master, who then trades it to the winner."))
    add(RulesetToggle("buyerMode", "Buyer mode", "Members of the loot master's guild all roll the highest option on loot. Everyone else keeps auto-passing as usual."))
    add({
        type = "range", name = "Response time (seconds)", desc = "How long raiders have to answer. 0 means unlimited (no timer).",
        get = function() local r = Ruleset(); return r and r.timeout or 60 end,
        set = function(_, _, value)
            local r = Ruleset()
            if not r then return end
            if value > 0 and value < 10 then value = 10 end     -- 0 is unlimited, otherwise at least 10
            r.timeout = value
            Changed()
        end,
        min = 0, max = 300, step = 5,
    })
    add({
        type = "textentry", name = "Backup roller (name)", desc = "Rolls on items alongside the raid leader, in case the raid leader cannot. Character name or nickname. Leave empty for no backup roller. Press Enter to apply.",
        get = function() local r = Ruleset(); return r and r.backupName or "" end,
        set = function(_, _, value) local r = Ruleset(); if r then r.backupName = value or ""; Changed() end end,
    })

    add({ type = "label", get = function() return "Council (the raid leader is always on it)" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    add({
        type = "toggle", boxfirst = true, name = "Raid assistants are on the council",
        get = function() local r = Ruleset(); return r and r.council.assistants or false end,
        set = function(_, _, value) local r = Ruleset(); if r then r.council.assistants = value; Changed() end end,
    })
    add({
        type = "select", name = "Guild rank added to the council",
        desc = "Members of your guild at this rank or higher (closer to Guild Master) are on the council automatically while they are in the raid.",
        get = function() local r = Ruleset(); return r and r.council.minRank or -1 end,
        set = function() end,
        values = function()
            local options = { { label = NSI:Loc("None"), phraseId = "None", value = -1,
                onclick = function() local r = Ruleset(); if r then r.council.minRank = -1; Changed() end end } }
            local ranks, seen = {}, {}
            if IsInGuild() then
                for i = 1, GetNumGuildMembers() do
                    local _, rankName, rankIndex = GetGuildRosterInfo(i)
                    if rankName and rankIndex and not seen[rankIndex] then
                        seen[rankIndex] = true
                        ranks[#ranks + 1] = { rankIndex = rankIndex, rankName = rankName }
                    end
                end
                table.sort(ranks, function(a, b) return a.rankIndex < b.rankIndex end)
            end
            for _, rank in ipairs(ranks) do
                options[#options + 1] = { label = rank.rankName, value = rank.rankIndex,
                    onclick = function() local r = Ruleset(); if r then r.council.minRank = rank.rankIndex; Changed() end end }
            end
            return options
        end,
    })
    add({
        type = "textentry", name = "Extra council members",
        desc = "Comma-separated character names or nicknames. Example: Rav, Reloe. Press Enter to apply.",
        get = function() local r = Ruleset(); return r and table.concat(r.council.names, ", ") or "" end,
        set = function(_, _, value)
            local r = Ruleset()
            if not r then return end
            local names = {}
            for n in tostring(value):gmatch("[^,]+") do
                n = strtrim(n)
                if n ~= "" then names[#names + 1] = n end
            end
            r.council.names = names
            Changed()
        end,
    })

    add({ type = "label", get = function() return "Difficulties" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    for _, d in ipairs({ { 14, "Normal" }, { 15, "Heroic" }, { 16, "Mythic" } }) do
        add({
            type = "toggle", boxfirst = true, name = d[2], desc = "Run the council on kills at this difficulty.",
            get = function() local r = Ruleset(); return r and r.difficulties[d[1]] or false end,
            set = function(_, _, value) local r = Ruleset(); if r then r.difficulties[d[1]] = value; Changed() end end,
        })
    end

    add({ type = "label", get = function() return "Display" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") })
    add({
        type = "range", name = "Window scale", desc = "Scale of the loot council windows.",
        get = function() local s = Settings(); return s and s.scale or 1 end,
        set = function(_, _, value)
            local s = Settings()
            if s then s.scale = value; local lc = LC(); if lc then lc.Fire("NSRT_LC_SCALE_CHANGED", value) end end
        end,
        min = 0.6, max = 2, step = 0.05,
    })
    return O
end

-- Covers the built tab with a grey panel and an enable button while the module is not loaded.
local function BuildDisabledOverlay(tab)
    local overlay = CreateFrame("Frame", nil, tab, "BackdropTemplate")
    overlay:SetAllPoints(tab)
    overlay:SetFrameLevel(tab:GetFrameLevel() + 100)
    overlay:EnableMouse(true)
    overlay:EnableMouseWheel(true)                      -- swallow the wheel so the tab's scrollbox behind it can't scroll
    overlay:SetScript("OnMouseWheel", function() end)
    overlay:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    overlay:SetBackdropColor(0.05, 0.05, 0.08, 0.92)

    local text = overlay:CreateFontString(nil, "OVERLAY")
    NSI:SetUIFont(text, "body")
    text:SetPoint("CENTER", overlay, "CENTER", 0, 30)
    text:SetTextColor(0.55, 0.55, 0.55)
    text:SetText(NSI:Loc("The Loot Council module is disabled."))

    local button = NSI.UI.Components.CreateButton(overlay, NSI:Loc("Enable Addon"), function()
        NSI.Modules:EnableAndReload("LootCouncil")
    end, 180, 30)
    button:SetPoint("CENTER", overlay, "CENTER", 0, -5)

    local hint = overlay:CreateFontString(nil, "OVERLAY")
    NSI:SetUIFont(hint, "small")
    hint:SetPoint("TOP", button.frame or button, "BOTTOM", 0, -8)
    hint:SetTextColor(0.55, 0.55, 0.55)
    hint:SetText(NSI:Loc("This enables the addon and reloads your UI."))

    overlay:SetScript("OnShow", function(self)
        if NSI.Modules:IsLoaded("LootCouncil") then self:Hide() end
    end)
    if NSI.Modules:IsLoaded("LootCouncil") then overlay:Hide() end
    return overlay
end

NSI.UI.Options.LootCouncil = {
    BuildDisabledOverlay = BuildDisabledOverlay,
    BuildOptions = BuildOptions,
    BuildCallback = function() return function() end end,
}
