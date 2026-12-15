local _, NSI = ...

NSI:RegisterAuraSoundCategory("Raid", {key = "barrow_deeps", label = "Barrow Deeps", entries = {
    {spellID = 1311628, sound = "Move", throttleSeconds = 1}, -- Blizzard
    {spellID = 1305338, sound = "Move", throttleSeconds = 1}, -- Snowdrift
}})
