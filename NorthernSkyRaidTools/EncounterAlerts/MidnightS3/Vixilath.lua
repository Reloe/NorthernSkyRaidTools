local addonName, NSI = ...

-- Vixilath
local encID = 3543

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

