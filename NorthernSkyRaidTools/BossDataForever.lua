-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

local encounters = {
    -- Hyjal Summit
    {3337, "Bandalar, Summit Guardian"},
    {3338, "Old Gloomlurker"},
    {3339, "Time-Lost Battalion"},
    {3340, "Sylvestris and Stormwraith"},
    {3341, "Priestess of the Eclipse"},
    {3342, "The Restoration of Ala'ro"},
    {3343, "Tracker Stillwind"},
    {3344, "Ancient of Decay"},
    {3345, "Gharalis the Abyssal"},
    {3346, "Kathris the Haunted"},
    {3347, "Council of Thorns"},
    {3348, "Nythus the Dreambound"},
    {3349, "The Wild King"},

    -- The Barrow Deeps
    {3491, "Chillhowl"},
    {3486, "Elder Tangleclaw"},
    {3489, "Khalith the Dreadspinner"},
    {3483, "Well of Sorrow"},
    {3484, "Amethrax"},
    {3487, "Del'lynar Songwood"},
    {3485, "Torment of the Sayaad"},
    {3490, "Sonya Darkhallow"},
    {3488, "Umbrinoth"},

    -- Onyxia's Lair
    {1084, "Onyxia"},
}

NSI.EncounterIDsBySeason = {}
NSI.MidnightSeasonOrder = {}
NSI.EncounterSeasons = {}
NSI.CurrentEncounterIDList = {}
NSI.CurrentEncounterIDs = {}
NSI.EncounterOrder = {}
NSI.BossNames = {}
-- Store an alert once per boss across the Forever raid difficulty IDs.
NSI.ForeverEncounterAlertDifficulty = 0
NSI.PrePullEncounterZones = {}
NSI.PrePullInstanceEncounters = {
    [249] = 1084, -- Onyxia's Lair
}

for index, encounter in ipairs(encounters) do
    local encounterID, name = encounter[1], encounter[2]
    NSI.CurrentEncounterIDList[index] = encounterID
    NSI.CurrentEncounterIDs[encounterID] = true
    NSI.EncounterOrder[encounterID] = index
    NSI.BossNames[encounterID] = name
end
