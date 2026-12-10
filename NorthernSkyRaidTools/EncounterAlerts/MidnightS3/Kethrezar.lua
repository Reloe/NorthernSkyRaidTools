local addonName, NSI = ...
if NSI.CurrentMidnightSeason ~= 3 then return end

-- Keth'rezar, Oblivion's Grasp
local encID = 3541

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local data = {group = "Keth'rezar", internalID = "FirstSoak", name = "Abyssal Domain (First Soak)", text = "First Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1306631,
        textColors = {0, 1, 0, 1},
        phaseTimers = {
            [15] = {[1] = {17.0, 117.0}},
            [16] = {[1] = {17.0, 117.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "SecondSoak", name = "Abyssal Domain (Second Soak)", text = "Second Soak", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1306631,
        textColors = {1, 0, 0, 1},
        phaseTimers = {
            [15] = {[1] = {57.0, 157.0}},
            [16] = {[1] = {57.0, 157.0}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "FirstTankSoak", name = "Abyssal Domain (First Tank-Soak)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1325041,
        phaseTimers = {
            [15] = {[1] = {21.5, 26.2, 31.0, 35.7, 121.5, 126.2, 131.0, 135.7}},
            [16] = {[1] = {21.5, 24.5, 29.2, 32.2, 37.0, 40.0, 121.8, 124.8, 129.5, 132.5, 137.3, 140.3}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "SecondTankSoak", name = "Abyssal Domain (Second Tank-Soak)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1325041,
        phaseTimers = {
            [15] = {[1] = {61.5, 66.2, 71.0, 75.7, 161.5, 166.2, 171.0, 175.7}},
            [16] = {[1] = {61.9, 64.9, 69.6, 72.6, 77.4, 80.4, 162.1, 165.1, 169.9, 172.9, 177.6, 180.7}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "AddSpawns", name = "Phantasmal Echoes", text = "Add Spawns", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1308191,
        phaseTimers = {
            [15] = {[1] = {85.0, 185.0}},
            [16] = {[1] = {85.0, 185.0}, [2] = {8.0, 42.5, 70.5}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "Lines", name = "Phantasmal Oblivion", text = "Lines", DisplayType = "Text", encID = encID, TTS = false, dur = 10, spellID = 1308484,
        phaseTimers = {
            [15] = {[1] = {101.0, 201.0}},
            [16] = {[1] = {96.6, 196.8}, [2] = {20.7, 54.7, 83.9}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Keth'rezar", internalID = "TankSoak", name = "Abyssal Assault (P2)", text = "Slam", DisplayType = "Text", encID = encID, TTS = false, dur = 6, spellID = 1309589,
        phaseTimers = {
            [15] = {[2] = {14.5, 28.6, 35.5, 49.7, 56.5, 70.7, 77.5, 91.7, 98.5, 112.7, 119.5}},
            [16] = {[2] = {14.5, 21.5, 28.5, 35.5, 42.5, 49.5, 56.5, 63.5, 70.5, 77.5, 84.5, 91.5, 98.5}},
        },
    }
    self:AddEncounterAlert(data)
end

NSI.DetectPhaseChange[encID] = function(self, event, info)
    if event ~= "ENCOUNTER_TIMELINE_EVENT_ADDED" or self.Phase ~= 1 or info.duration ~= 8 then return end

    self.Phase = 2
    self.PhaseSwapTime = GetTime()
    self:StartReminders(self.Phase)
end
