local addonName, NSI = ...
if NSI.CurrentMidnightSeason ~= 3 then return end

local encID = 3549

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {}})

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

