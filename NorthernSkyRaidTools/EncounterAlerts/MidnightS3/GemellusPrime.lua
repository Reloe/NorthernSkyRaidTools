local addonName, NSI = ...

-- Gemellus Prime
local encID = 3545

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

