-- ============================================================
--  Data/Season.lua - EVERYTHING that changes from season to season lives in this file.
--  Nothing else in the module hard-codes a season: Items, History and the council window read LC.Season.
--  At the start of a new season, update the sections below and nothing else.
--
--  Midnight Season 2 (patch 12.1) and Season 3 (patch 12.2).
--  Entries marked TODO could not be confirmed and are left empty: the module still works without them
--  (it falls back as described next to each one).
-- ============================================================
local ADDON, LC = ...

LC.Season = {
    -- History is filed per key. Change it at a new season to start a fresh history list (the old list is kept).
    -- Leave it as it is to keep one running history.
    key  = "current",
    name = "Midnight Season 2",

    -- ---- 1. Encounters: encounterID -> name (history headings, boss labels) ------------------------------
    encounters = {
        [3470] = "Nek'zali the Soulcoiler",
        [3445] = "Entombed Sentinels",
        [3497] = "The Lost Explorers",
        [3455] = "Vashnik the Malignant",
        [3420] = "Sszorak",
        [3421] = "The Twin Fangs",
        [3429] = "The Coiled Altar",
        [3492] = "Ula'tek",
        [3379] = "Nymrissa Wavecaller",     -- the lair boss
        [3513] = "Kith'ix",
    },

    -- ---- 2. Tier sets ------------------------------------------------------------------------------------
    -- The item set IDs of this season's class tier sets, as [setID] = true (one per class, 13 of them).
    -- Find them with: /dump select(16, C_Item.GetItemInfo(<link of any piece of the set>))
    -- Source: the ItemSet table (build 12.1.7.70892); IDs 2055-2067, 5 pieces each. Only these sets count as tier.
    tierSetIDs = {
        [2055] = true, -- Baleful Grave-Knight's Crucible
        [2056] = true, -- Abyssal Doomhound's Pursuit
        [2057] = true, -- Bark of the Enigmatic Dreamwatcher
        [2058] = true, -- Echo of Calamity
        [2059] = true, -- Skulking Viper's Ambush
        [2060] = true, -- Primal Leywarden's Attire
        [2061] = true, -- Guile of the Monkey King
        [2062] = true, -- Radiance of the Consecrated Flame
        [2063] = true, -- Cosmic Penitent's Raiment
        [2064] = true, -- Chosen Bloodslayer's Hexweave
        [2065] = true, -- Ophidian Oracle's Prophecy
        [2066] = true, -- Damned Necrolyte's Shattered Restraints
        [2067] = true, -- Jade Warlord's Dominion
    },

    -- Tier tokens drop from specific bosses. encounterID -> the slot of the token it drops.
    -- A non-equippable "Miscellaneous" item from one of these bosses is treated as that slot's token.
    tokenSlotByBoss = {
        [3445] = "HANDS",       -- Entombed Sentinels
        [3497] = "SHOULDER",    -- The Lost Explorers
        [3455] = "CHEST",       -- Vashnik the Malignant
        [3420] = "LEGS",        -- Sszorak
        [3421] = "HEAD",        -- The Twin Fangs
    },
    -- Bosses whose non-equippable drop is an "omni" token that converts to ANY tier slot.
    omniTokenBosses = {
        [3492] = true,          -- Ula'tek
    },
    -- Tokens grouped by the tier slot they create. Class restrictions come from the item tooltip.
    tokensBySlot = {
        HEAD = { 270914, 270915, 270916, 270917 },
        SHOULDER = { 270922, 270923, 270924, 270925 },
        CHEST = { 270926, 270927, 270928, 270929 },
        HANDS = { 270910, 270911, 270912, 270913 },
        LEGS = { 270918, 270919, 270920, 270921 },
        ANY = { 270909 },
    },

    -- ---- 3. Upgrade tracks (optional) -------------------------------------------------------------------
    -- Not used yet: the council window shows plain item level differences.
    tracks = {},

    -- ---- 4. Difficulty of items whose item string has no raid context ------------------------------------
    -- Catalyst, upgraded and crafted pieces carry another item context, so the difficulty letter in the tier
    -- column is read from their bonus IDs instead: first the upgrade track, then the Heroic/Mythic tag.
    -- Source: Raidbots bonuses.json, upgrade groups 614-618 (Midnight Season 2, 6 ranks per track).
    -- [bonusID] = DifficultyID: Veteran = LFR (17), Champion = Normal (14), Hero = Heroic (15), Myth = Mythic (16).
    trackBonus = {
        [12825] = 17, [12826] = 17, [12827] = 17, [12828] = 17, [12829] = 17, [12830] = 17,   -- Veteran 1-6/6
        [12833] = 14, [12834] = 14, [12835] = 14, [12836] = 14, [12837] = 14, [12838] = 14,   -- Champion 1-6/6
        [12841] = 15, [12842] = 15, [12843] = 15, [12844] = 15, [12845] = 15, [12846] = 15,   -- Hero 1-6/6
        [12849] = 16, [12850] = 16, [12851] = 16, [12852] = 16, [12853] = 16, [12854] = 16,   -- Myth 1-6/6
    },
    -- Fallback when no track bonus is present: the serverside difficulty tags on the item.
    difficultyTagBonus = { [13334] = 15, [13335] = 16 },   -- Heroic, Mythic
}

if LC.NSI:IsMidnightSeason3() then
    LC.PreviousSeason = LC.Season
    LC.Season = {
        key = "midnight-s3",
        name = LC.Loc("Midnight Season 3"),
        encounters = {},
        -- Source: 12.2.0.71269 ItemSet, item effects, Journal loot, and bonus trees.
        tierSetIDs = {
            [2116] = true, -- Death Knight: Undying Plaguefiend's Grasp
            [2117] = true, -- Demon Hunter: Dance of the Shivarra
            [2118] = true, -- Druid: Raiment of Elune's Chosen
            [2119] = true, -- Evoker: Visage of the Dread Aspect
            [2120] = true, -- Hunter: Trappings of the Lightless Tracker
            [2121] = true, -- Mage: Fury of the Flights
            [2122] = true, -- Monk: Burden of the Ox's Chosen
            [2123] = true, -- Paladin: Stand of the Wrathful Judicator
            [2124] = true, -- Priest: Wings of Dawn
            [2125] = true, -- Rogue: Blacktalon Enforcer's Attire
            [2126] = true, -- Shaman: Echoes of the Radiant Song
            [2127] = true, -- Warlock: Chains of the Fel Dominator
            [2128] = true, -- Warrior: Apex of Slaughter
        },
        tokenSlotByBoss = {
            [3541] = "SHOULDER", -- Keth'rezar, Oblivion's Grasp
            [3542] = "HANDS", -- Forgewatcher Eccutus
            [3543] = "CHEST", -- Vixilath
            [3544] = "HEAD", -- The Oracle
            [3545] = "LEGS", -- Gemellus Prime
        },
        omniTokenBosses = {
            [3547] = true, -- Xal'atath
        },
        tokensBySlot = {
            HEAD = { 281875, 281876, 281877, 281878 },
            SHOULDER = { 281883, 281884, 281885, 281886 },
            CHEST = { 281887, 281888, 281889, 281890 },
            HANDS = { 281871, 281872, 281873, 281874 },
            LEGS = { 281879, 281880, 281881, 281882 },
            ANY = { 281870 },
        },
        tracks = {},
        -- Groups 627-630: Veteran, Champion, Hero, and Myth.
        trackBonus = {
            [12873] = 17, [12874] = 17, [12875] = 17, [12876] = 17, [12877] = 17, [12878] = 17, [12879] = 17, [12880] = 17,
            [12881] = 14, [12882] = 14, [12883] = 14, [12884] = 14, [12885] = 14, [12886] = 14, [12887] = 14, [12888] = 14,
            [12889] = 15, [12890] = 15, [12891] = 15, [12892] = 15, [12893] = 15, [12894] = 15, [12895] = 15, [12896] = 15,
            [12897] = 16, [12898] = 16, [12899] = 16, [12900] = 16, [12901] = 16, [12902] = 16, [12903] = 16, [12904] = 16, [13955] = 16,
        },
        difficultyTagBonus = { [13332] = 17, [13333] = 14, [13334] = 15, [13335] = 16 },
    }
    for encounterIndex, encID in ipairs(LC.NSI.CurrentEncounterIDList) do
        LC.Season.encounters[encID] = LC.NSI.BossNames[encID]
    end
end
