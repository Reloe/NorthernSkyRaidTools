local addonName, NSI = ...

-- Forgewatcher Eccutus
-- TODO: Replace EncounterID with the confirmed encounter ID and uncomment the initializer.
--[[
local encID = EncounterID

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end
]]

