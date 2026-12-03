local addonName, NSI = ...

-- The Oracle
local encID = 3544

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

