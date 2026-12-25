-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

local encID = 3181

NSI:RegisterAuraSoundCategory("Raid", {key = encID, entries = {
    {spellID = 1232470, sound = "Obelisk"}, -- Grasp of Emptiness
    {spellID = 1260027, sound = "Obelisk"}, -- Grasp of Emptiness Mythic
    {spellID = 1239111, sound = "Break"}, -- Aspect of the End
    {spellID = 1233602, sound = "Targeted"}, -- Silverstrike Arrow
    {spellID = 1237623, sound = "Targeted"}, -- Ranger Captain's Mark
    {spellID = 1259861, sound = "Targeted"}, -- Ranger Captain's Mark Mythic
    {spellID = 1283236, sound = "DropPool"}, -- Void Expulsion
    {spellID = 1238708, sound = "Feather"}, -- Feather
}})

-- /run NSAPI:DebugEncounter(3181)

NSI.InitializeAlerts[encID] = function(self)
    NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}

    local rangedConditions = self:DefaultLoadConditions()
    rangedConditions.Roles.RANGED = true
    local dpsConditions = self:DefaultLoadConditions()
    dpsConditions.Roles.DAMAGER = true
    local data = {group = "Alleria P1", internalID = "Stop Cast", text = "Stop Cast", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = nil,
    loadConditions = rangedConditions,
    timers = {
            [16] = {9.6, 30.4},
        },
    }
    self:AddEncounterAlert(data)


    local RangedObeliskConditions = self:DefaultLoadConditions()
    RangedObeliskConditions.Roles.RANGED = true
    RangedObeliskConditions.Roles.HEALER = true
    local MeleeObeliskConditions = self:DefaultLoadConditions()
    MeleeObeliskConditions.SpecIDs = {
        [263]  = true, -- Shaman: Enhancement
        [255]  = true, -- Hunter: Survival
        [259]  = true, -- Rogue: Assassination
        [260]  = true, -- Rogue: Outlaw
        [261]  = true, -- Rogue: Subtlety
        [71]   = true, -- Warrior: Arms
        [72]   = true, -- Warrior: Fury
        [251]  = true, -- Death Knight: Frost
        [252]  = true, -- Death Knight: Unholy
        [103]  = true, -- Druid: Feral
        [70]   = true, -- Paladin: Retribution
        [269]  = true, -- Monk: Windwalker
        [577]  = true, -- Demon Hunter: Havoc
    }
    local data = {group = {"Alleria P1", nil, "Alleria P2", nil, "Alleria P3"}, internalID = "Ranged Obelisk", text = "Obelisk", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 6, spellID = nil,
        loadConditions = RangedObeliskConditions,
        timers = {
            [16] = {{5, 28.3, 54.9, 81.2, 104.5}, {}, {13.8, 38.8, 65.8, 90.8, 117.8, 142.8, 165.8, 190.8}, {}, {10.8, 19.8, 54.8, 70.8, 79.8, 114.8, 130.8, 139.8, 174.8}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = {"Alleria P1", nil, "Alleria P2", nil, "Alleria P3"}, internalID = "Melee Obelisk", text = "Obelisk", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 6, spellID = nil,
        loadConditions = MeleeObeliskConditions,
        timers = {
            [16] = {{7, 30.3, 56.9, 83.2, 106.5}, {}, {15.8, 40.8, 67.8, 92.8, 119.8, 144.8, 169.8, 194.8}, {}, {12.8, 21.8, 56.8, 72.8, 81.8, 116.8, 132.8, 141.8, 176.8}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = {"Alleria P1", nil, "Alleria P2", nil, "Alleria P3"}, internalID = "Bait", text = "Bait", DisplayType = "Text", encID = encID, phase = 1, TTS = true, dur = 5, spellID = nil,
        loadConditions = rangedConditions,
        timers = {
            [15] = {{15, 63, 102}, {}, {19, 39, 61, 81, 103, 123, 145, 165, 187, 207}},
            [16] = {{13, 53, 85.6, 112.6}, {}, {23, 48, 75, 100, 127, 152, 179}, {}, {40, 100, 160}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Alleria P1", internalID = "Arrows", text = "Arrows", DisplayType = "Text", encID = encID, phase = 1, TTS = false, dur = 5, spellID = nil,
        loadConditions = dpsConditions,
        timers = {
            [16] = {20, 37.5, 56.8, 75.8, 93.5, 119.6},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = {"Alleria P1", nil, "Alleria P2", nil, "Alleria P3"}, internalID = "Explosion", text = "Explosion", DisplayType = "Bar", encID = encID, phase = 1, TTS = true, TTSTimer = 4, dur = 12, spellID = 1233819,
        Ticks = {6},
        timers = {
            [16] = {{27, 67, 99.5, 126.6}, {}, {37, 62, 89, 114}, {}, {54, 114, 174}},
        },
    }
    self:AddEncounterAlert(data)

    local data = {internalID = "Boss-Immune", text = "Immune", DisplayType = "Text", encID = encID, phase = 2, TTS = false, dur = 10, spellID = nil,
        timers = {
            [14] = {25},
            [15] = {25},
            [16] = {25},
        },
    }
    self:AddEncounterAlert(data)

    local data = {group = "Alleria P3", internalID = "Tether", text = "Tether", DisplayType = "Text", encID = encID, phase = 5, TTS = false, dur = 6, spellID = nil,
        timers = {
            [16] = {9.5, 50.5, 69.5, 110.5, 129.5, 170.5},
        },
    }
    self:AddEncounterAlert(data)
end

local detectedDurations = {
    [14] = {
        { time = 1.5, phase = function(num) return 2 end },
        { time = 24,  phase = function(num) return 3 end },
        { time = 1.5, phase = function(num) return 4 end },
        { time = 60,  phase = function(num) return 5 end },
    },
    [15] = {
        { time = 1.5, phase = function(num) return 2 end },
        { time = 24,  phase = function(num) return 3 end },
        { time = 1.5, phase = function(num) return 4 end },
        { time = 60,  phase = function(num) return 5 end },
    },
}

local RequiredTimers = { 2, 4, false, 4 }

local function MythicPhaseDetect(self, e, info)
    local now = GetTime()
    if (not info) or (not self.PhaseSwapTime) or (not (now > self.PhaseSwapTime + 5)) then return end
    if e == "ENCOUNTER_TIMELINE_EVENT_REMOVED" then
        table.insert(self.RemovedTimelines, now)
    else
        if self.Phase >= 2 or (self.Phase == 1 and (info.duration == 1.5 or info.duration == 25 or info.duration == 6)) then
            table.insert(self.Timelines, now)
        end
    end
    local addedcount = 0
    for k, v in ipairs(self.Timelines) do
        if now < v + 0.3 then addedcount = addedcount + 1 end
    end
    if self.Phase ~= 3 and RequiredTimers[self.Phase] and addedcount >= RequiredTimers[self.Phase] then
        self.Phase = self.Phase + 1
        self:StartReminders(self.Phase)
        self.Timelines = {}
        self.RemovedTimelines = {}
        self.PhaseSwapTime = now
        return
    end
    if self.Phase == 3 and (addedcount >= 8 or (e == "ENCOUNTER_TIMELINE_EVENT_ADDED" and info.duration == 60)) then
        self.Phase = 5
        self:StartReminders(self.Phase)
        self.Timelines = {}
        self.RemovedTimelines = {}
        self.PhaseSwapTime = now
        return
    end
end

NSI.DetectPhaseChange[encID] = function(self, e, info)
    local now = GetTime()
    local difficultyID = self:DifficultyCheck({14, 15, 16})
    if difficultyID and difficultyID == 16 then
        MythicPhaseDetect(self, e, info)
        return
    end
    if e == "ENCOUNTER_TIMELINE_EVENT_REMOVED" or (not info) or (not self.PhaseSwapTime) or (not (now > self.PhaseSwapTime + 5)) or (not self.EncounterID) or (not self.Phase) then return end
    if (not difficultyID) or (not detectedDurations[difficultyID]) then return end
    local phaseinfo = detectedDurations[difficultyID][self.Phase]
    if phaseinfo and info.duration == phaseinfo.time then
        local newphase = phaseinfo.phase(self.Phase)
        if newphase > self.Phase then
            self.Phase = newphase
            self:StartReminders(self.Phase)
            self.PhaseSwapTime = now
        end
    end
end
