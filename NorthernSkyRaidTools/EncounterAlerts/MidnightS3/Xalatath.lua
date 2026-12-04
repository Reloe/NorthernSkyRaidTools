local addonName, NSI = ...

-- Xal'atath
local encID = 3547

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

