-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3177

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1254113, sound = "Fixate"}, -- Vorasius Fixate
}})

-- /run NSAPI:DebugEncounter(3177)
NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local data = {internalID = "Knock", text = "Knock", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = nil,
        timers = {
            [14] = {12, 132, 252},
            [15] = {12, 132, 252},
            [16] = {12, 132, 252},
        },
    }
    self:AddEncounterAlert(data)
    data.internalID, data.text = "Breath", "Breath"
    data.timers = {
        [14] = {102, 223, 343},
        [15] = {102, 223, 343},
        [16] = {102, 223, 343},
    }
    self:AddEncounterAlert(data)
end
