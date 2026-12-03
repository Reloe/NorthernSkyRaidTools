local addonName, NSI = ...

-- Azhemoth
local encID = 3540

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

