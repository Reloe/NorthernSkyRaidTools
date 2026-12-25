-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3176

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1260203, sound = "Soak"}, -- Umbral Collapse
    {spellID = 1249265, sound = "Soak"}, -- Umbral Collapse (one of them is 2nd cast I think?)
    {spellID = 1280023, sound = "Targeted"}, -- Void Marked
    {spellID = 1283069, sound = "Fixate"}, -- Weakened
}})

-- /run NSAPI:DebugEncounter(3176)

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
    local data = {internalID = "Soaks", text = "Soak", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5.5, spellID = nil,
        timers = {
            [14] = {25.5, 33, 97.5, 105, 176.5, 184, 248.5, 256, 325.5, 333},
            [15] = {25.5, 33, 97.5, 105, 176.5, 184, 248.5, 256, 325.5, 333},
            [16] = {37.5, 45, 117.5, 125, 223.5, 231, 303.5, 311, 407.5, 415},
        },
    }
    self:AddEncounterAlert(data)
end