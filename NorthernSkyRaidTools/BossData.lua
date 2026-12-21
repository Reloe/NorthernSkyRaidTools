local _, NSI = ...

-- Encounter metadata used by runtime reminder and alert import logic.

-- Preview providers return phase starts and alert expirations in seconds from pull.
NSI.EncounterPreviewTimings = {}

NSI.EncounterIDsBySeason = {
    [1] = {
        3176, -- Imperator Averzian
        3177, -- Vorasius
        3179, -- Fallen-King Salhadaar
        3178, -- Vaelgor & Ezzorak
        3180, -- Lightblinded Vanguard
        3181, -- Crown of the Cosmos
        3306, -- Chimaerus
        3182, -- Belo'ren
        3183, -- Midnight Falls
        3159, -- Rotmire
    },
    [2] = {
        3379, -- Nymrissa Wavecaller
        3470, -- Nek'zali the Soulcoiler
        3445, -- Entombed Sentinels
        3455, -- Vashnik the Malignant
        3497, -- The Lost Explorers
        3420, -- Sszorak
        3421, -- The Twin Fangs
        3429, -- The Coiled Altar
        3492, -- Ula'tek
        3513, -- Kith'ix
    },
    [3] = {
        3549, -- Noctinaxx (The Gearhold; separate instance, same tier)
        3540, -- Azhemoth
        3541, -- Keth'rezar, Oblivion's Grasp
        3542, -- Forgewatcher Eccutus
        3543, -- Vixilath
        3545, -- Gemellus Prime
        3544, -- The Oracle
        3546, -- Echo of Archaedas
        3547, -- Xal'atath
    },
}

local interfaceVersion = select(4, GetBuildInfo())
NSI.CurrentMidnightSeason = interfaceVersion >= 120200 and interfaceVersion < 120300 and 3 or 2
NSI.MidnightSeasonOrder = NSI.CurrentMidnightSeason == 3 and {3, 2, 1} or {2, 1}
NSI.CurrentEncounterIDList = NSI.EncounterIDsBySeason[NSI.CurrentMidnightSeason]
NSI.CurrentEncounterIDs = {}
NSI.EncounterSeasons = {}
NSI.EncounterOrder = {}
if NSI.CurrentMidnightSeason ~= 3 then
    for encounterIndex, encID in ipairs(NSI.EncounterIDsBySeason[3]) do
        NSI.EncounterSeasons[encID] = 3
    end
end

for encounterIndex, encID in ipairs(NSI.CurrentEncounterIDList) do
    NSI.CurrentEncounterIDs[encID] = true
end

local encounterOrder = 0
for seasonIndex, season in ipairs(NSI.MidnightSeasonOrder) do
    for encounterIndex, encID in ipairs(NSI.EncounterIDsBySeason[season]) do
        encounterOrder = encounterOrder + 1
        NSI.EncounterOrder[encID] = encounterOrder
        NSI.EncounterSeasons[encID] = season
    end
end

NSI.BossNames = {
    [3176] = "Imperator Averzian",
    [3177] = "Vorasius",
    [3179] = "Fallen-King Salhadaar",
    [3178] = "Vaelgor & Ezzorak",
    [3180] = "Lightblinded Vanguard",
    [3181] = "Crown of the Cosmos",
    [3306] = "Chimaerus",
    [3182] = "Belo'ren",
    [3183] = "Midnight Falls",
    [3159] = "Rotmire",

    [3379] = "Nymrissa Wavecaller",
    [3470] = "Nek'zali the Soulcoiler",
    [3445] = "Entombed Sentinels",
    [3455] = "Vashnik the Malignant",
    [3497] = "The Lost Explorers",
    [3420] = "Sszorak",
    [3421] = "The Twin Fangs",
    [3429] = "The Coiled Altar",
    [3492] = "Ula'tek",
    [3513] = "Kith'ix",

    [3549] = "Noctinaxx",
    [3540] = "Azhemoth",
    [3541] = "Keth'rezar, Oblivion's Grasp",
    [3542] = "Forgewatcher Eccutus",
    [3543] = "Vixilath",
    [3545] = "Gemellus Prime",
    [3544] = "The Oracle",
    [3546] = "Echo of Archaedas",
    [3547] = "Xal'atath",
}

-- Candidates for debug recordings only. Several bosses can share the same localized area name.
NSI.DebugRaidAreas = {
    [3051] = {17174, 17856, 17857, 17858, 17859, 17860, 17861, 17862, 17863}, -- The Worldcore
    [3086] = {17305}, -- The Gearhold
}

NSI.PrePullEncounterZones = {
    -- Add [zoneID] = encounterID entries as zone IDs are confirmed:
    -- [zoneID] = 3176, -- Imperator Averzian
    -- [zoneID] = 3177, -- Vorasius
    -- [zoneID] = 3179, -- Fallen-King Salhadaar
    -- [zoneID] = 3178, -- Vaelgor & Ezzorak
    -- [zoneID] = 3180, -- Lightblinded Vanguard
    -- [zoneID] = 3181, -- Crown of the Cosmos
    -- [zoneID] = 3306, -- Chimaerus
    -- [zoneID] = 3182, -- Belo'ren
    -- [zoneID] = 3183, -- Midnight Falls
    -- [zoneID] = 3159, -- Rotmire
    -- [zoneID] = 3379, -- Nymrissa Wavecaller
    [17680] = 3470, -- Nek'zali the Soulcoiler
    [17688] = 3445, -- Entombed Sentinels
    [17715] = 3455, -- Vashnik the Malignant
    [17682] = 3497, -- The Lost Explorers
    [17686] = 3420, -- Sszorak
    [17681] = 3421, -- The Twin Fangs
    [17701] = 3429, -- The Coiled Altar
    [17702] = 3492, -- Ula'tek
}

-- UI-only deletion policy remains with the UI boss-data module.
