local _, NSI = ...

-- Encounter metadata used by runtime reminder and alert import logic.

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
        -- Encounter IDs and raid order pending confirmation; names follow the testing schedule.
        -- EncounterID, -- Azhemoth
        -- EncounterID, -- Keth'rezar, Oblivion's Grasp
        -- EncounterID, -- Forgewatcher Eccutus
        -- EncounterID, -- Vixilath
        -- EncounterID, -- Gemellus Prime
        -- EncounterID, -- The Oracle
        -- EncounterID, -- Echo of Archaedas
        -- EncounterID, -- Noctinaxx (The Gearhold; separate instance, same tier)
        -- EncounterID, -- Xal'atath
    },
}

NSI.CurrentMidnightSeason = NSI:IsMidnightSeason3() and 3 or 2
NSI.MidnightSeasonOrder = NSI.CurrentMidnightSeason == 3 and {3, 2, 1} or {2, 1, 3}
NSI.CurrentEncounterIDList = NSI.EncounterIDsBySeason[NSI.CurrentMidnightSeason]
NSI.CurrentEncounterIDs = {}
NSI.EncounterSeasons = {}
NSI.EncounterOrder = {}
local encounterOrder = 0
for seasonIndex, season in ipairs(NSI.MidnightSeasonOrder) do
    for encounterIndex, encID in ipairs(NSI.EncounterIDsBySeason[season]) do
        encounterOrder = encounterOrder + 1
        NSI.EncounterOrder[encID] = encounterOrder
        NSI.EncounterSeasons[encID] = season
        if season == NSI.CurrentMidnightSeason then
            NSI.CurrentEncounterIDs[encID] = true
        end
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

    -- Season 3: replace EncounterID once each encounter ID is confirmed.
    -- [EncounterID] = "Azhemoth",
    -- [EncounterID] = "Keth'rezar, Oblivion's Grasp",
    -- [EncounterID] = "Forgewatcher Eccutus",
    -- [EncounterID] = "Vixilath",
    -- [EncounterID] = "Gemellus Prime",
    -- [EncounterID] = "The Oracle",
    -- [EncounterID] = "Echo of Archaedas",
    -- [EncounterID] = "Noctinaxx",
    -- [EncounterID] = "Xal'atath",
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
