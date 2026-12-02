local addonName, NSI = ...

-- Keth'rezar, Oblivion's Grasp
-- TODO: Replace EncounterID with the confirmed encounter ID and uncomment the initializer.
--[[
local encID = EncounterID

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
end
]]

