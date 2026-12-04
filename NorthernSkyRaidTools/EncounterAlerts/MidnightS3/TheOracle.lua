local addonName, NSI = ...

-- The Oracle
local encID = 3544

NSI:RegisterBuiltinAuraGlow("TheOracleConsumeShatteredMind", {
    name = NSI:Loc("The Oracle: Consume & Shattered Mind"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1326672,
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 10},
})

NSI:RegisterBuiltinAuraGlow("TheOracleMindshatterDevourSoul", {
    name = NSI:Loc("The Oracle: Mindshatter & Devour Soul"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1319371,
    color = {1, 1, 1, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, isBossAura = true, MaxDuration = 12},
})

NSI:RegisterBuiltinAuraGlow("TheOracleArdentLeap", {
    name = NSI:Loc("The Oracle: Ardent Leap"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1317555,
    color = {1, 0.5, 0, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Bleed = "Enabled"}, MaxDuration = 10},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

