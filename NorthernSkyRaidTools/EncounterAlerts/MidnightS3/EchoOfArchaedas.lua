local addonName, NSI = ...

-- Echo of Archaedas
local encID = 3546

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

