-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

-- Pure-logic specs for the Loot Council. Run from the repo root: lua tools/lc-tests/run.lua
-- Lua 5.4 host: shims below stand in for the WoW globals the pure files touch at load time.
unpack = unpack or table.unpack
date = date or os.date
wipe = wipe or function(t) for k in pairs(t) do t[k] = nil end return t end
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end, UnregisterAllEvents = function() end } end
C_Timer = { After = function() end, NewTimer = function() return { Cancel = function() end } end }
GetServerTime = function() return 1000 end
local LC = { NSI = { EncounterIDsBySeason = { [3] = { 3541 } }, BossNames = { [3541] = "Test boss" } },
    PROTOCOL = 1, Frames = {}, UI = {}, RegisterShutdown = function() end, Fire = function() end, On = function() end,
    Loc = function(k) return k end, Debug = function() end, Print = function() end,
    SafeCall = function(f, ...) return true, f(...) end }
local ROOT = "NorthernSkyRaidTools_LootCouncil/"
local function load(path) local f = assert(loadfile(ROOT .. path)); f("NSLC", LC) end
LC.Roster = { Key = function(n) return (n:find("-", 1, true)) and n or (n .. "-R") end, IsAssistant = function(k) return k == "Asst-R" end,
    GuildRank = function(k) return ({ ["Officer-R"] = 1, ["Raider-R"] = 4 })[k] end, MyKey = function() return "Lead-R" end }
for _, p in ipairs({ "Core/DB.lua", "Data/Season.lua", "Core/Items.lua", "Core/Strings.lua", "Core/Session.lua", "Core/Queue.lua", "Core/Ruleset.lua", "Core/History.lua", "Core/BonusRoll.lua", "Core/Trade.lua" }) do load(p) end

local pass, fail = 0, 0
local function eq(a, b, name)
    if a == b then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name .. ": got " .. tostring(a) .. " want " .. tostring(b)) end
end

-- Strings
local e, errs = LC.Strings.ParseTrade("212401/15:Bob-Realm;212402:Al;bad;212403/13:Cy;")
eq(#e, 3, "trade entries"); eq(#errs, 1, "trade errors"); eq(e[3].difficulty, 17, "13 reads as 17")
eq(LC.Strings.BuildLoot({ { itemID = 5, difficulty = 15 }, { itemID = 6 } }), "5/15;6;", "build loot")

-- Items
eq(LC.Items.TradeKey(5, 15), "5/15", "trade key"); eq(LC.Items.TradeKey(5), "5/0", "key any")
local id, d = LC.Items.ParseKey("5/15"); eq(id, 5, "parse id"); eq(d, 15, "parse diff")
eq(LC.Items.DropID(1, 2, 3, 4), "1:2:3:4", "drop id")
eq(LC.Items.ParseDropID("1:2:3:4").index, 4, "parse drop id")

-- DB merge/strip
local dst = { a = 1, n = { x = 1 } }
LC.DB.Merge(dst, { a = 9, b = 2, n = { x = 5, y = 6 } })
eq(dst.a, 1, "merge keeps"); eq(dst.b, 2, "merge adds"); eq(dst.n.y, 6, "merge nested")
LC.DB.Strip(dst, { a = 1, b = 2, n = { x = 1, y = 6 } })
eq(dst.a, nil, "strip default"); eq(dst.n, nil, "strip empties nested")

-- Queue expiry: three hours from the kill
local q = { { id = "a", kill = 1000 - 3600 }, { id = "b", kill = 1000 - 3 * 3600 }, { id = "c", kill = 1000 - 3 * 3600 - 1 },
    { id = "d", kill = 0, expires = 2000 } }
local alive = LC.Queue.Prune(q, 1000, LC.Queue.TTL)
eq(#alive, 2, "queue keeps a and d"); eq(alive[1].id, "a", "queue keeps young"); eq(alive[2].id, "d", "queue honours expires")
eq(LC.Queue.TTL, 10800, "queue ttl is 3h")

-- Session open carries per-drop kill info and the open time; TimeLeft uses them
local st = LC.Session.NewState()
LC.Session.Apply(st, { t = "open", rev = 1, guid = "g", time = 500, drops = { { id = "9:1:5:1", itemID = 5, enc = 9, kill = 1, boss = "B" } } })
eq(st.drops["9:1:5:1"].boss, "B", "drop keeps boss"); eq(st.openTime, 500, "open time stored")
eq(LC.Session.TimeLeft(st, 60, 530), 30, "time left"); eq(LC.Session.TimeLeft(st, 60, 600) < 0, true, "time left negative when over")
eq(LC.Session.TimeLeft(LC.Session.NewState(), 60, 600), nil, "no open time, no timer")
eq(LC.Session.TimeLeft(st, 0, 100000), nil, "timeout 0 never expires")
-- Bag copy choice: bonus IDs
local drop = "item:1:0:0:0:0:0:0:0:0:0:0:5:3:100:200:300"
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:3:300:100:200", drop), 2, "same bonus ids in any order")
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:2:100:200", drop) > 1, true, "partial match beats nothing")
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:2:100:200", drop) < 2, true, "partial is not exact")
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:4:100:200:300:999", drop) < 2, true, "extra bonus id is not exact")
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:2:100:200", drop) > LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:1:777", drop), true, "closer copy scores higher")
eq(LC.Items.BonusScore("item:1:0:0:0:0:0:0:0:0:0:0:5:0", "item:1:0:0:0:0:0:0:0:0:0:0:5:0"), 1, "nothing to compare scores 1")

-- Class restrictions and eligibility from game data
local byName = { Mage = "MAGE", Priest = "PRIEST", Hunter = "HUNTER", ["Demon Hunter"] = "DEMONHUNTER" }
eq(LC.Items.MatchClassLine("Classes: Mage, Priest", "Classes: %s"), "Mage, Priest", "class line list")
eq(LC.Items.MatchClassLine("Requires Level 90", "Classes: %s"), nil, "other tooltip lines ignored")
eq(LC.Items.MatchClassLine("|cffffffffClasses: Mage|r", "Classes: %s"), "Mage", "class line ignores colors")
eq(LC.Items.MatchClassLine("Klassen: Magier", "Klassen: %s"), "Magier", "localized template")
local set = LC.Items.ParseClassList("Demon Hunter, Mage", byName, ", ")
eq(set.DEMONHUNTER, true, "whole class names parsed"); eq(set.HUNTER, nil, "hunter is not demon hunter")
eq(LC.Items.ParseClassList("Mage, Unknown", byName, ", "), nil, "partial class list cannot exclude anyone")
eq(LC.Items.ParseClassList("Mage", byName, ""), nil, "invalid separator cannot exclude anyone")
eq(LC.Items.ParseClassList("Mage, ", byName, ", "), nil, "incomplete class list cannot exclude anyone")

do
    local cases = {
        { "Klassen: %s", "Magier, Priester", ", ", { Magier = "MAGE", Priester = "PRIEST" } },
        { "Classes : %s", "Mage, Prêtresse", ", ", { Mage = "MAGE", ["Prêtresse"] = "PRIEST" } },
        { "Классы: %s", "Маг, Жрица", ", ", { ["Маг"] = "MAGE", ["Жрица"] = "PRIEST" } },
        { "职业：%s", "法师，牧师", "，", { ["法师"] = "MAGE", ["牧师"] = "PRIEST" } },
        { "職業：%s", "法師、牧師", "、", { ["法師"] = "MAGE", ["牧師"] = "PRIEST" } },
        { "직업: %s", "마법사, 사제", ", ", { ["마법사"] = "MAGE", ["사제"] = "PRIEST" } },
        { "Class(es): [%s]", "Mage.*Priest", ".*", { Mage = "MAGE", Priest = "PRIEST" } },
    }
    for index, case in ipairs(cases) do
        local text = string.format(case[1], case[2])
        local list = LC.Items.MatchClassLine(text, case[1])
        local classes = LC.Items.ParseClassList(list, case[4], case[3])
        eq(classes and classes.MAGE, true, "localized class list mage " .. index)
        eq(classes and classes.PRIEST, true, "localized class list priest " .. index)
        eq(classes and classes.WARRIOR, nil, "localized class list excludes warrior " .. index)
    end
end

do
    local I = LC.Items
    local secret = {}
    local originalFire = LC.Fire
    local ready, requests, callbacks, calls = {}, {}, {}, {}
    local loaded, result = true, true
    local classReads = 0
    local classes = { [1] = "WARRIOR", [5] = "PRIEST", [8] = "MAGE", [13] = "EVOKER" }
    local gear = {
        [101] = { "INVTYPE_CHEST", 4, 4 },
        [102] = { "INVTYPE_WEAPON", 2, 15 },
        [103] = { "INVTYPE_TRINKET", 4, 0 },
        [104] = { "INVTYPE_CLOAK", 4, 1 },
        [105] = { "INVTYPE_HEAD", 4, 5 },
        [201] = { "", 15, 0, "Classes: Mage, Priest" },
        [202] = { "", 15, 0 },
        [203] = { "INVTYPE_CHEST", 4, 1, "Classes: Priest" },
        [204] = { "", 15, 0, "Classes: Mage" },
    }
    issecretvalue = function(value) return value == secret end
    LC.Restrict = { IsSecret = issecretvalue }
    LOCALIZED_CLASS_NAMES_MALE = { MAGE = "Mage", PRIEST = "Priest" }
    LOCALIZED_CLASS_NAMES_FEMALE = {}
    ITEM_CLASSES_ALLOWED = "Classes: %s"
    LIST_DELIMITER = ", "
    Enum = { ItemClass = { Weapon = 2, Armor = 4 }, ItemArmorSubclass = { Cosmetic = 5 } }
    GetNumClasses = function() return 13 end
    C_CreatureInfo = { GetClassInfo = function(id)
        classReads = classReads + 1
        if classes[id] then return { classID = id, classFile = classes[id] } end
    end }
    UnitClass = function() return "Mage", "MAGE" end
    C_Item = {
        GetItemInfoInstant = function(item)
            local id = tonumber(item) or I.IDFromLink(item)
            local data = gear[id]
            if data then return id, "", "", data[1], 0, data[2], data[3] end
        end,
        IsItemDataCachedByID = function() return loaded end,
        DoesItemContainSpec = function(item, classID, specID)
            calls[#calls + 1] = { item = item, classID = classID, specID = specID }
            return result
        end,
    }
    C_TooltipInfo = { GetHyperlink = function(item)
        local data = gear[I.IDFromLink(item)]
        return { lines = { { leftText = data[4] or "Test item" } } }
    end }
    Item = { CreateFromItemID = function(self, id)
        requests[#requests + 1] = id
        return { ContinueOnItemLoad = function(self, callback) callbacks[id] = callback end }
    end }
    LC.Fire = function(event, id) ready[#ready + 1] = { event, id } end

    result = false
    eq(I.UsableBy("MAGE", 101), false, "game rejects armor for the class")
    eq(I.CanUse(101), false, "unusable armor is auto-passed")
    result = true
    eq(I.UsableBy("WARRIOR", 101), true, "game accepts armor for the class")
    eq(I.UsableBy("PRIEST", 102), true, "any specialization of a class may use the weapon")
    eq(calls[#calls].classID, 5, "class ID comes from the game")
    eq(calls[#calls].specID, 0, "query covers the whole class")
    result = false
    eq(I.UsableBy("WARRIOR", 102), false, "game rejects unsuitable weapon")
    eq(I.UsableBy("WARRIOR", 103), false, "game rejects unsuitable trinket")
    result = true
    eq(I.UsableBy("EVOKER", 103), true, "game accepts suitable trinket")
    eq(I.UsableBy("MAGE", 104), true, "game accepts shared armor slots")
    local link = "|cff0070dd|Hitem:102::::::::90:::::|h[Test]|h|r"
    eq(I.UsableBy("MAGE", link), true, "hyperlinks are accepted")
    eq(calls[#calls].item, link, "full link is passed through to the game")
    eq(classReads, 13, "class IDs only looked up once")
    eq(I.UsableBy("UNKNOWN", 101), nil, "unknown class has no verdict")
    eq(I.UsableBy("MAGE", 999), nil, "unknown item has no verdict")
    eq(I.UsableBy("MAGE", secret), nil, "secret input is not sent to item APIs")
    result = secret
    eq(I.UsableBy("MAGE", 102), nil, "secret verdict cannot trigger auto-pass")
    result = nil
    eq(I.UsableBy("MAGE", 102), nil, "missing verdict cannot trigger auto-pass")
    eq(I.CanUse(102), true, "unknown verdict keeps the response open")
    result = false
    local before = #calls
    eq(I.UsableBy("MAGE", 105), nil, "cosmetic armor has no loot verdict")
    eq(I.UsableBy("MAGE", 201), true, "listed class can use a token")
    eq(I.UsableBy("WARRIOR", 201), false, "unlisted class cannot use a token")
    eq(I.UsableBy("MAGE", 202), nil, "unrestricted non-equipment is not rejected")
    eq(I.UsableBy("MAGE", 203), false, "printed class restriction takes precedence")
    eq(#calls, before, "tokens and class restrictions need no spec query")

    loaded = false
    eq(I.UsableBy("MAGE", 101), nil, "unloaded armor cannot trigger auto-pass")
    eq(I.UsableBy("PRIEST", 101), nil, "another class waits for the same data")
    eq(#requests, 1, "pending item load is shared")
    eq(requests[1], 101, "correct item requested")
    loaded = true
    callbacks[101]()
    eq(ready[1][1], "NSRT_LC_ITEM_READY", "loaded data triggers retry notification")
    eq(ready[1][2], 101, "notification identifies the item")
    eq(I.UsableBy("MAGE", 101), false, "loaded item is judged on retry")

    loaded = false
    I.UsableBy("MAGE", 102)
    LC.dead = true
    callbacks[102]()
    eq(#ready, 1, "shutdown prevents load callbacks from refreshing frames")
    LC.dead, loaded = false, true
    C_TooltipInfo.GetHyperlink = function() return { lines = { { leftText = secret } } } end
    eq(I.AllowedClasses(204), nil, "secret tooltip line is not parsed or cached")
    C_TooltipInfo.GetHyperlink = function() return { lines = { { leftText = "Classes: Mage" } } } end
    eq(I.AllowedClasses(204).MAGE, true, "readable tooltip can be retried")
    LC.Fire = originalFire
    C_Item, C_TooltipInfo, Item = nil, nil, nil
end

-- Session reducer
local S = LC.Session
local st = S.NewState()
local open = { t = "open", rev = 1, guid = "g", ml = "M", epoch = 0, drops = { { id = "d1", itemID = 1 } } }
eq(S.Apply(st, open), true, "open"); eq(select(2, S.Apply(st, open)), "dup", "open dup")
eq(select(2, S.Apply(st, { t = "award", rev = 3, id = "d1", winner = "A" })), "gap", "gap")
eq(S.Apply(st, { t = "award", rev = 2, id = "d1", winner = "A" }), true, "award")
eq(st.drops.d1.state, "awarded", "awarded"); eq(select(2, S.Apply(st, { t = "award", rev = 2, id = "d1", winner = "A" })), "dup", "award dup")
S.Apply(st, { t = "undo", rev = 3, id = "d1" }); eq(st.drops.d1.state, "open", "undo")
eq(S.ApplyFree(st, { t = "response", id = "d1", from = "A", response = "bis", seq = 2 }), true, "resp")
eq(S.ApplyFree(st, { t = "response", id = "d1", from = "A", response = "pass", seq = 1 }), false, "stale resp")
-- snapshots: gear sent at session open, kept apart from responses so a silent player is not counted as responded
eq(S.ApplyFree(st, { t = "snapshot", id = "d1", from = "B", gear = { { item = "item:1", ilvl = 250 } }, tier = 2, seq = 1 }), true, "snapshot")
eq(st.snapshots.d1.B.tier, 2, "snapshot stored"); eq(st.responses.d1.B, nil, "snapshot is not a response")
eq(S.ApplyFree(st, { t = "snapshot", id = "d1", from = "B", tier = 1, seq = 1 }), false, "stale snapshot")
eq(S.ApplyFree(st, { t = "snapshot", id = "d9", from = "B", seq = 5 }), false, "snapshot for unknown drop")
local old = S.NewState(); old.snapshots = nil; old.drops.d1 = { id = "d1" }
eq(S.ApplyFree(old, { t = "snapshot", id = "d1", from = "C", seq = 1 }), true, "snapshot on a session saved without the table")
S.ApplyFree(st, { t = "vote", id = "d1", voter = "V", candidate = "A", seq = 1 }); eq(S.VoteCount(st, "d1", "A"), 1, "votes")
eq(select(2, S.Apply(st, { t = "authority", rev = 4, ml = "N", epoch = 0 })), "epoch", "authority epoch")
eq(S.Apply(st, { t = "authority", rev = 4, ml = "N", epoch = 1 }), true, "authority")
eq(select(2, S.Apply(st, { t = "undo", rev = 5, id = "d1", epoch = 0 })), "epoch", "old epoch rejected")

-- Player lookback
do
    local H, DAY = LC.History, 86400
    local now = 100 * DAY
    local list = {
        { id = "a", winner = "P-R", time = now - 1 * DAY, itemID = 1 },
        { id = "b", winner = "P-R", time = now - 9 * DAY, itemID = 2 },
        { id = "c", winner = "P-R", time = now - 31 * DAY, itemID = 3 },                 -- older than a month
        { id = "d", winner = "Q-R", time = now - 2 * DAY, itemID = 4 },                  -- someone else
        { id = "e", winner = "P-R", time = now - 3 * DAY, itemID = 5, void = { who = "x" } },   -- undone
        { id = "f", winner = "P-R", time = now - 8 * DAY, itemID = 6, source = "bonus" },
    }
    local got = H.ForPlayer(list, "P-R", now, 30)
    eq(#got, 3, "lookback count"); eq(got[1].id, "a", "newest first"); eq(got[2].id, "f", "then 8 days ago"); eq(got[3].id, "b", "then 9 days ago")
    -- ties on time: stable by id, newest first otherwise
    got = H.ForPlayer({ { id = "x1", winner = "P-R", time = now - DAY }, { id = "x2", winner = "P-R", time = now - DAY } }, "P-R", now)
    eq(#got, 2, "same-time entries kept")
    eq(H.WeeksAgo(now - 6 * DAY, now), 0, "6 days is this week"); eq(H.WeeksAgo(now - 7 * DAY, now), 1, "7 days is 1 week")
    eq(H.WeeksAgo(now + 5, now), 0, "future clamps to 0")
    eq(H.WeekLabel(0), "This week", "label 0"); eq(H.WeekLabel(1), "1 week ago", "label 1"); eq(H.WeekLabel(3), "3 weeks ago", "label 3")
    local groups = H.GroupByWeek({ { time = now - 1 * DAY }, { time = now - 2 * DAY }, { time = now - 9 * DAY }, { time = now - 10 * DAY }, { time = now - 25 * DAY } }, now)
    eq(#groups, 3, "week groups"); eq(#groups[1].items, 2, "group 1 size"); eq(groups[2].weeks, 1, "group 2 weeks"); eq(groups[3].weeks, 3, "group 3 weeks")
    eq(H.SlotsOverlap({ [11] = true, [12] = true }, { [12] = true }), true, "ring overlap")
    eq(H.SlotsOverlap({ [13] = true }, { [11] = true }), false, "trinket vs ring")
    eq(H.SlotsOverlap(nil, { [1] = true }), false, "unknown slot")
end

-- Socket and tertiary stats
do
    local I = LC.Items
    eq(#I.ExtrasOf(nil), 0, "no stats, no extras"); eq(#I.ExtrasOf({ ITEM_MOD_CRIT_RATING_SHORT = 1 }), 0, "secondary stats are not extras")
    local e = I.ExtrasOf({ EMPTY_SOCKET_PRIME = 1, ITEM_MOD_CR_LIFESTEAL_SHORT = 5, ITEM_MOD_CR_SPEED_SHORT = 9 })
    eq(table.concat(e, ","), "Socket,Speed,Leech", "socket first, then tertiaries in a fixed order")
    eq(table.concat(I.ExtrasOf({ ITEM_MOD_CR_AVOIDANCE_SHORT = 3 }), ","), "Avoidance", "avoidance alone")
end

-- Token slot lookup, equipped tier pieces and encounter fallback
do
    local I, saved = LC.Items, LC.Season
    C_Item = {
        GetItemInfoInstant = function(item)
            local id = tonumber(item) or I.IDFromLink(item)
            if id == 301 or id == 302 then return id, "", "", "INVTYPE_HEAD", 0, 4, 1 end
            if id == 304 then return id, "", "", "INVTYPE_LEGS", 0, 4, 1 end
            if id == 303 then return id, "", "", "", 0, 7, 0 end
            return id, "", "", "", 0, 15, 0
        end,
        GetItemInfo = function(item)
            local info = {}
            local id = tonumber(item) or I.IDFromLink(item)
            info[16] = id == 301 and 2055 or id == 304 and 2116 or 999
            return table.unpack(info, 1, 16)
        end,
    }
    eq(I.TierSlotOfDrop(nil, nil, 270916), "HEAD", "token identified without encounter or link")
    eq(I.TierSlotOfDrop(nil, nil, 270909), "ANY", "omni token identified without encounter")
    eq(I.TierSlotOfDrop(nil, 270911), "HANDS", "numeric item argument identifies token")
    eq(I.TierSlotOfDrop(nil, "item:270923::::::::::::"), "SHOULDER", "bare item string identifies token")
    eq(I.TierSlotOfDrop("3445:1:270914:1", nil, 270914), "HEAD", "exact token wins over boss fallback")
    eq(I.TierSlotOfDrop(nil, 304), "LEGS", "equipped tier piece uses its inventory slot")
    eq(I.TierSlotOfDrop(nil, 302), nil, "non-tier gear has no tier slot")
    eq(I.TierSlotOfDrop("3445:1:303:1", nil, 303), nil, "non-token item class ignores boss fallback")
    eq(I.TierSlotOfDrop("3445:1:999:1", nil, 999), "HANDS", "unknown miscellaneous drop retains boss fallback")
    eq(I.TierSlotOfDrop("3492:1:999:1", nil, 999), "ANY", "omni boss fallback")
    eq(I.TierSlotOfDrop(nil, nil, 999), nil, "unknown drop without encounter has no slot")
    eq(LC.History.SeasonKey(), "midnight-s3", "season 3 has its own history")
    eq(LC.PreviousSeason.key, "current", "season 2 retains its history")
    eq(LC.Season.encounters[3541], "Test boss", "season 3 uses core encounter names")
    eq(I.TierSlotOfDrop(nil, nil, 281875), "HEAD", "season 3 token")
    eq(I.TierSlotOfDrop("3541:1:999:1", nil, 999), "SHOULDER", "season 3 boss fallback")
    eq(I.TierSlotOfDrop("3547:1:999:1", nil, 999), "ANY", "season 3 omni boss fallback")
    eq(I.TierSlotOfDrop(nil, nil, 270914), "HEAD", "retained season 2 token")
    eq(I.TierSlotOfDrop(nil, 301), "HEAD", "previous tier remains identifiable")
    eq(I.IsTier(301), false, "previous tier is excluded from current tier counts")
    eq(I.IsTier(304), true, "season 3 tier is current")
    GetInventoryItemLink = function(unit, slot)
        if slot == 1 then return "item:301" end
        if slot == 7 then return "item:304" end
    end
    eq(I.TierCount(), 1, "only current tier counts when wearing both seasons")
    eq(I.DifficultyLabel("item:304::::::::::::1:12897"), "M", "season 3 upgrade track")
    eq(I.DifficultyLabel("item:301::::::::::::1:12841"), "H", "season 2 upgrade track")

    LC.Season = { tokensBySlot = { LEGS = { 500 } } }
    eq(I.TierSlotOfDrop(nil, nil, 500), "LEGS", "changing season rebuilds token lookup")
    eq(I.TierSlotOfDrop(nil, nil, 281875), nil, "unretained season token lookup discarded")
    eq(I.TierSlotOfDrop(nil, nil, 270914), "HEAD", "retained token survives cache rebuild")
    LC.Season, C_Item, GetInventoryItemLink = saved, nil, nil
end

-- Bonus roll entries
do
    local B, H = LC.BonusRoll, LC.History
    local dec = { itemID = 212401, itemString = "item:212401::::::::::::1:3524", context = nil }
    local fresh = { encounterID = 3009, difficulty = 15, killTime = 900, name = "Boss" }
    local rec = B.Build("Raider-R", dec, fresh, 1000, "MAGE")
    eq(rec.source, "bonus", "bonus source"); eq(rec.winner, "Raider-R", "bonus winner"); eq(rec.difficulty, 15, "difficulty from the kill")
    eq(rec.boss, "Boss", "boss from the kill"); eq(rec.holder, "Raider-R", "bonus holder is the roller")
    eq(H.Sanitize(rec) ~= nil, true, "bonus entry survives sanitising"); eq(H.Sanitize(rec).source, "bonus", "source kept")
    eq(H.Status(rec, 1000), "self", "bonus roll is nothing to trade")
    local old = B.Build("Raider-R", dec, { encounterID = 1, difficulty = 16, killTime = 1, name = "Old" }, 1000000, nil)
    eq(old.boss, nil, "stale kill is not attached"); eq(old.kill, 1000000, "kill falls back to now")
    eq(B.Build(nil, dec, fresh, 1000), nil, "no player, no entry")
    eq(B.Build("Raider-R", dec, fresh, 1000, "MAGE", "Lead-R").lm, "Lead-R", "bonus roll records the loot master")
    eq(H.Sanitize(B.Build("Raider-R", dec, fresh, 1000, "MAGE", "Lead-R")).lm, "Lead-R", "loot master survives sanitising")
end

-- Ruleset
local R = LC.Ruleset
local clean = R.Sanitize({ timeout = 9999, junk = 1, council = { minRank = 2, names = { "Bob" } },
    responses = { { id = "a", text = "A", needsNote = true }, { id = "b", text = "B" } } })
eq(clean.junk, nil, "sanitize drops unknown"); eq(clean.timeout, 300, "timeout clamped")
eq(R.Sanitize({ timeout = 0 }).timeout, 0, "timeout 0 (unlimited) kept")
eq(clean.responses[1].needsNote, true, "needsNote kept"); eq(clean.responses[2].needsNote, nil, "needsNote default off")
eq(R.Hash(clean), R.Hash(R.Sanitize(clean)), "hash stable"); eq(#R.Hash(clean), 8, "hash length")
eq(#R.Sanitize({ responses = {} }).responses, 6, "empty responses fall back")
R.current = { rs = R.Sanitize({ council = { assistants = true, minRank = 1, names = { "Extra" } } }), leader = "Lead-R", active = true }
eq(R.IsCouncil("Lead-R"), true, "leader on council"); eq(R.IsCouncil("Asst-R"), true, "assistant")
eq(R.IsCouncil("Officer-R"), true, "rank at or above"); eq(R.IsCouncil("Raider-R"), false, "rank below")
eq(R.IsCouncil("Extra-R"), true, "manual name"); eq(R.IsCouncil("Nobody-R"), false, "stranger")
eq(R.MLKey(), "Lead-R", "ml is leader")


-- History: entries follow the session (award, trade, reassign, undo) and group into day / difficulty / boss
LC.Preview = true                       -- History keeps its list in memory while previewing
local H = LC.History
local hs = S.NewState()
S.state = hs
local dropA, dropB, dropC = "9:100000:5:1", "9:100000:6:1", "8:90000:7:1"
local function bonus(ctx) return "item:5:0:0:0:0:0:0:0:0:0:0:" .. ctx .. ":1:100" end
S.Apply(hs, { t = "open", rev = 1, guid = "g", time = 500, encounterID = 9, killTime = 100000, ml = "Lead-R", drops = {
    { id = dropA, item = bonus(5), itemID = 5, difficulty = 15, enc = 9, kill = 100000, boss = "Boss", holder = "Lead-R" },
    { id = dropB, item = bonus(5), itemID = 6, difficulty = 15, enc = 9, kill = 100000, boss = "Boss", holder = "Lead-R" },
    { id = dropC, item = bonus(6), itemID = 7, difficulty = 16, enc = 8, kill = 90000, boss = "Other", holder = "Lead-R" } } })
S.Apply(hs, { t = "award", rev = 2, id = dropA, winner = "Bob-R", reason = "bis", by = "Lead-R", time = 100100, council = { ["Lead-R"] = "Bob-R", ["Asst-R"] = "Cy-R" } })
S.Apply(hs, { t = "award", rev = 3, id = dropB, winner = "Lead-R", reason = "major", by = "Lead-R", time = 100110 })
S.Apply(hs, { t = "award", rev = 4, id = dropC, winner = "Al-R", reason = "minor", by = "Lead-R", time = 90100 })
eq(H.Record(), true, "history records new awards"); eq(#H.Query(), 3, "three entries")
eq(H.Record(), false, "recording again changes nothing")
local ea = H.Get(dropA)
eq(ea.boss, "Boss", "entry keeps boss"); eq(ea.holder, "Lead-R", "entry keeps who held it"); eq(ea.votes["for"], 1, "votes for winner"); eq(ea.votes.total, 2, "votes total")
eq(ea.audit[1].action, "award", "audit has the award")
eq(H.Status(ea, 100200), "pending", "not traded yet"); eq(H.Status(ea, 100000 + 4 * 3600 + 1), "expired", "window closed")
eq(H.Status(H.Get(dropB), 100200), "self", "winner looted it themselves")
-- the trade that delivered it
eq(S.RecordTrade(hs, dropA, { to = "Bob-R", by = "Lead-R", at = 100300, item = bonus(5) }), true, "trade recorded")
H.Record(); ea = H.Get(dropA)
eq(ea.trade.to, "Bob-R", "entry has the trade"); eq(ea.upd, 100300, "update time follows the trade"); eq(H.Status(ea, 100400), "traded", "delivered to the winner")
-- a later holder report must not rewrite who held it
S.Apply(hs, { t = "holder", rev = 5, id = dropA, holder = "Bob-R" }); H.Record()
eq(H.Get(dropA).holder, "Lead-R", "holder frozen at the award")
-- reassigned after the trade: delivered to someone other than the winner
S.Apply(hs, { t = "edit", rev = 6, id = dropA, winner = "Cy-R", by = "Lead-R", time = 100500, why = "oops" }); H.Record(); ea = H.Get(dropA)
eq(ea.winner, "Cy-R", "entry follows the reassignment"); eq(H.Status(ea, 100600), "mismatch", "traded to someone else is flagged"); eq(#ea.audit, 2, "audit has both steps")
-- undone: stays in the history, marked void
S.Apply(hs, { t = "undo", rev = 7, id = dropC, by = "Lead-R", time = 90200, why = "wrong item" }); H.Record()
eq(#H.Query(), 3, "undo keeps the entry"); eq(H.Status(H.Get(dropC), 90300), "void", "undone is void"); eq(H.Get(dropC).void.why, "wrong item", "void keeps why")
S.Apply(hs, { t = "award", rev = 8, id = dropC, winner = "Dee-R", reason = "bis", by = "Lead-R", time = 90400 }); H.Record()
eq(H.Status(H.Get(dropC), 90500), "pending", "given again, no longer void"); eq(#H.Get(dropC).audit, 3, "audit keeps award, undo, award")
-- an older copy never overwrites a newer one
local old = LC.DB.Copy(H.Get(dropA)); old.upd = 1; old.winner = "Zed-R"
eq(H.Upsert(old), false, "older entry rejected"); eq(H.Get(dropA).winner, "Cy-R", "newer entry kept")
-- network entries are cleaned
eq(H.Sanitize({ id = "x", itemID = "abc" }), nil, "bad item id rejected"); eq(H.Sanitize({ id = 5, itemID = 1 }), nil, "bad id rejected")
eq(H.Sanitize({ id = "x", itemID = 1, item = "item:1|hevil" }).item, nil, "bad item string dropped")
eq(H.Sanitize({ id = "x", itemID = 1, winner = ("a"):rep(500) }).winner:len(), 80, "long names cut")
-- tree: newest day first, difficulties Mythic first, bosses in kill order, items in award order
-- (times are built in local time because the day key is a local date)
local function T(d, h) return os.time({ year = 2026, month = 11, day = d, hour = h, min = 0, sec = 0 }) end
local function entry(id, kill, diff, enc, boss, t) return { id = id, itemID = 1, kill = kill, time = t or kill, difficulty = diff, encounterID = enc, boss = boss } end
local tree = H.Tree({
    entry("a", T(17, 10), 15, 2, "Second"), entry("b", T(17, 9), 15, 1, "First"),
    entry("c", T(17, 11), 16, 3, "Mythic one"), entry("d", T(16, 10), 14, 1, "First"),
    entry("e", T(17, 9), 15, 1, "First", T(17, 9) + 5) }, T(17, 12))
eq(#tree, 2, "two days"); eq(tree[1].day > tree[2].day, true, "newest day first")
eq(tree[1].diffs[1].difficulty, 16, "mythic first"); eq(tree[1].diffs[2].difficulty, 15, "then heroic")
eq(tree[1].diffs[2].bosses[1].name, "First", "bosses in kill order"); eq(#tree[1].diffs[2].bosses[1].items, 2, "items under their boss")
eq(tree[1].diffs[2].bosses[1].items[1].id, "b", "items in award order"); eq(tree[1].counts.items, 4, "day counts")
eq(tree[1].counts.pending, 4, "pending counted up the tree")
eq(H.DayKey(T(17, 1)), H.DayKey(T(16, 22)), "a raid night past midnight stays one day")
eq(H.DayKey(T(17, 7)) ~= H.DayKey(T(16, 22)), true, "the morning after starts a new day")
-- exports
local csv = H.ToCSV({ ea }, 100600)
eq(csv:find("tradedTo", 1, true) ~= nil, true, "csv header"); eq(csv:find("mismatch", 1, true) ~= nil, true, "csv carries the status")
local json = H.ToJSON({ ea }, 100600)
eq(json:find('"status":"mismatch"', 1, true) ~= nil, true, "json carries the status"); eq(json:find('"trade":{', 1, true) ~= nil, true, "json carries the trade")
-- clearing: everything goes, and the awards of the open session do not come back
local realTime = GetServerTime
GetServerTime = function() return 200000 end
eq(H.Clear(), 3, "clear reports how many it removed"); eq(#H.Query(), 0, "history is empty after clear")
H.Record(); eq(#H.Query(), 0, "recording does not bring cleared awards back")
S.Apply(hs, { t = "undo", rev = 9, id = dropB, by = "Lead-R", time = 200050 })
S.Apply(hs, { t = "award", rev = 10, id = dropB, winner = "Bob-R", reason = "bis", by = "Lead-R", time = 200100 })
H.Record(); eq(#H.Query(), 1, "an award made after the clear is recorded")
GetServerTime = realTime
LC.Preview = false

-- Items traded to the loot master: the master becomes the holder, the looter is remembered
do
    local st = S.NewState()
    S.Apply(st, { t = "open", rev = 1, guid = "t", ml = "Lead-R", drops = { { id = "a", itemID = 5, holder = "Raider-R" }, { id = "b", itemID = 6, holder = "Raider-R" } } })
    S.Apply(st, { t = "award", rev = 2, id = "a", winner = "Bob-R", reason = "bis" })
    S.Apply(st, { t = "holder", rev = 3, id = "a", holder = "Lead-R", from = "Raider-R", moved = true })
    S.Apply(st, { t = "holder", rev = 4, id = "b", holder = "Lead-R", from = "Raider-R", moved = true })
    S.Apply(st, { t = "award", rev = 5, id = "b", winner = "Bob-R", reason = "bis" })
    eq(st.drops.a.holder, "Lead-R", "traded in: master holds it"); eq(st.drops.a.moved, true, "traded in: marked")
    eq(st.awards.a.holder, "Raider-R", "traded in after the award: looter kept")
    eq(st.awards.b.holder, "Raider-R", "traded in before the award: looter kept")
end

-- Votes: one pick, or several (multiVote)
do
    local S = LC.Session
    local s = S.NewState(); s.drops.d = { id = "d" }
    S.ApplyFree(s, { t = "vote", id = "d", voter = "V", candidate = "A", candidates = { "A", "B" }, seq = 1 })
    S.ApplyFree(s, { t = "vote", id = "d", voter = "W", candidate = "B", seq = 1 })
    eq(S.VoteCount(s, "d", "A"), 1, "multi vote A"); eq(S.VoteCount(s, "d", "B"), 2, "multi vote B")
    S.ApplyFree(s, { t = "vote", id = "d", voter = "V", candidates = {}, seq = 2 })
    eq(S.VoteCount(s, "d", "A"), 0, "multi vote taken back"); eq(S.VoteCount(s, "d", "B"), 1, "other voter kept")
end

-- Redo: clears answers, votes and the award; old answers stay out; own timer
do
    local S = LC.Session
    local s = S.NewState()
    S.Apply(s, { t = "open", rev = 1, guid = "g", ml = "M", time = 100, drops = { { id = "d" }, { id = "e" } } })
    S.ApplyFree(s, { t = "response", id = "d", from = "A", response = "bis", seq = 1 })
    S.ApplyFree(s, { t = "vote", id = "d", voter = "V", candidate = "A", seq = 1 })
    S.Apply(s, { t = "award", id = "d", rev = 2, winner = "A" })
    eq(S.Apply(s, { t = "redo", id = "d", rev = 3, time = 500, by = "M" }), true, "redo applies")
    eq(s.awards.d, nil, "award cleared"); eq(s.drops.d.state, "open", "open again")
    eq(next(s.responses.d), nil, "responses cleared"); eq(next(s.votes.d), nil, "votes cleared")
    eq(S.ApplyFree(s, { t = "response", id = "d", from = "A", response = "bis", seq = 9 }), false, "old round rejected")
    eq(S.ApplyFree(s, { t = "response", id = "d", from = "A", response = "major", seq = 10, round = 1 }), true, "new answer kept")
    eq(S.ApplyFree(s, { t = "response", id = "e", from = "A", response = "bis", seq = 1 }), true, "other item untouched")
    eq(S.TimeLeft(s, 60, 510, "d"), 50, "redone item has its own timer")
    eq(S.TimeLeft(s, 60, 510, "e"), -350, "other item stays expired"); eq(S.TimeLeft(s, 60, 510), 50, "session bar shows the latest")
end

-- Who may see and vote
do
    local R = LC.Ruleset
    R.current = { rs = R.Sanitize({}), leader = "Lead-R", active = true }
    eq(R.CanSee("Lead-R"), true, "leader sees"); eq(R.CanSee("Raider-R"), false, "council only by default")
    R.current.rs = R.Sanitize({ viewWindow = "all" })
    eq(R.CanSee("Raider-R"), true, "everyone sees"); eq(R.CanVote("Raider-R"), false, "but does not vote")
    eq(R.Sanitize({ buyerMode = true }).buyerMode, true, "buyer mode kept")
    eq(R.Sanitize({}).announceAwards, true, "awards printed by default"); eq(R.Sanitize({}).directTrade, false, "via the loot master by default")
end

-- Trade queue: saved, removals stick, hand-off through the loot master
do
    local T = LC.Trade
    local char = { trades = {} }
    local me, rs = "Looter-R", { directTrade = true }
    local saved = { Char = LC.DB.Char, Get = LC.Ruleset.Get, MyKey = LC.Roster.MyKey, state = LC.Session.state }
    LC.DB.Char = function() return char end
    LC.Ruleset.Get = function() return rs end
    LC.Roster.MyKey = function() return me end
    LC.Roster.ShortName = function(k) return k end
    LC.Awards = { ItemText = function() return "item" end }
    LC.Restrict = { RunOrDefer = function() end }
    LC.NSI.Print = function() end
    local id = "9:1000:5:1"
    local function session()
        local s = LC.Session.NewState()
        s.guid, s.ml = "g", "Lead-R"
        s.drops[id] = { id = id, itemID = 5, difficulty = 15, holder = "Looter-R" }
        s.order = { id }
        s.awards[id] = { winner = "Bob-R" }
        LC.Session.state = s
        return s
    end

    LC.Events = { ClearGroup = function() end }
    T.Load()
    local s = session()
    T.Refresh()
    eq(#T.queue, 1, "award queued"); eq(T.queue[1].player, "Bob-R", "direct to the winner")
    eq(char.trades.queue[1], T.queue[1], "queue is the saved table")
    T.Clear(); T.Refresh()
    eq(#T.queue, 0, "cleared stays cleared")
    T.Shutdown(); T.Load(); T.Refresh()
    eq(#T.queue, 0, "cleared survives a reload")
    s.awards[id].winner = "Cy-R"; T.Refresh()
    eq(#T.queue, 1, "reassigned award queues again")
    T.Shutdown(); eq(#char.trades.queue, 1, "shutdown keeps the saved queue"); T.Load()
    eq(#T.queue, 1, "queue survives a reload")
    T.SetOverride(true); eq(#T.queue, 0, "test starts empty"); T.Add(1, 15, "Fake-R"); T.Clear(); T.SetOverride(false)
    eq(#T.queue, 1, "a test leaves the real queue alone")
    T.Remove(T.queue[1]); T.Refresh()
    eq(#T.queue, 0, "removed entry stays removed")

    rs.directTrade = false
    char.trades = {}; T.Load(); s = session(); T.Refresh()
    eq(T.queue[1].player, "Lead-R", "via the loot master"); eq(T.queue[1].winner, "Bob-R", "winner remembered")
    rs.directTrade = true; T.Refresh()
    eq(T.queue[1].player, "Bob-R", "setting change redirects")

    -- loot master: the item arrives after the next session replaced the one that awarded it
    rs.directTrade = false
    me = "Lead-R"
    char.trades = {}; T.Load(); session(); T.Refresh()
    eq(#T.queue, 0, "nothing to trade before the item arrives")
    eq(T.expected[id].winner, "Bob-R", "expected from the looter")
    LC.Session.state = LC.Session.NewState(); LC.Session.state.guid, LC.Session.state.ml = "h", "Lead-R"
    local decode, key = LC.Items.Decode, LC.Items.TradeKey
    LC.Items.Decode = function() return { itemID = 5, context = 0, bonusIDs = {} } end
    T.Receive({ "item:5" }, "Looter-R")
    LC.Items.Decode = decode
    eq(#T.queue, 1, "queued on arrival"); eq(T.queue[1].player, "Bob-R", "for the winner"); eq(T.expected[id], nil, "no longer expected")

    LC.DB.Char, LC.Ruleset.Get, LC.Roster.MyKey, LC.Session.state = saved.Char, saved.Get, saved.MyKey, saved.state
end

print(string.format("%d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
