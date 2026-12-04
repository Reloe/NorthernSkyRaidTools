local addonName, NSI = ...

-- Gemellus Prime
local encID = 3545

NSI:RegisterBuiltinAuraGlow("GemellusAstralCinders", {
    name = NSI:Loc("Gemellus Prime: Astral Cinders"),
    encounterID = encID,
    difficulties = {[15] = true, [16] = true},
    group = "Season 3",
    menuIcon = 1315895,
    color = {0.10, 0.74, 0.61, 1},
    candidateFilters = {isFromPlayerOrPlayerPet = false, DispelTypes = {Magic = "Enabled"}},
})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

