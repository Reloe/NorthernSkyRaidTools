local addonName, NSI = ...

-- Forgewatcher Eccutus
local encID = 3542

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end

