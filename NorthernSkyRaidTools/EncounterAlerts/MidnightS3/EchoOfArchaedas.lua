local addonName, NSI = ...

-- Echo of Archaedas
local encID = 3546

NSI:RegisterBuiltinAuraGlow("ArchaedasTitanicBarrage", {
    name = NSI:Loc("Archaedas: Titanic Barrage"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1319739,
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Magic = "Enabled"}},
})

NSI:RegisterBuiltinAuraGlow("ArchaedasLockdownDarkLightningDarkenedCosmos", {
    name = NSI:Loc("Archaedas: Lockdown&Dark Lightning&Darkened Cosmos"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1321568,
    color = {1, 1, 1, 1},
    auraFilters = {CrowdControl = "Inverted"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI:RegisterBuiltinAuraGlow("ArchaedasDirectiveEradicate", {
    name = NSI:Loc("Archaedas: Directive: Eradicate"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1333721,
    color = {1, 0, 0, 1},
    auraFilters = {CrowdControl = "Enabled"},
    candidateFilters = {isFromPlayerOrPlayerPet = false, MaxDuration = 6},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

