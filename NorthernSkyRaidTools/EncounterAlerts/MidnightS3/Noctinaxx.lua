local addonName, NSI = ...

-- Noctinaxx (The Gearhold; separate instance, same Season 3 tier)
-- TODO: Replace EncounterID with the confirmed encounter ID and uncomment the initializer.
--[[
local encID = EncounterID

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end
]]

