local addonName, NSI = ...

-- Keth'rezar, Oblivion's Grasp
local encID = 3541

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

