local _, NSI = ...

NSI:RegisterAuraSoundCategory("Raid", {key = "barrow_deeps", label = "Barrow Deeps", entries = {
    {spellID = 1311628, sound = "Move", throttleSeconds = 1}, -- Blizzard
    {spellID = 1305338, sound = "Move", throttleSeconds = 1}, -- Snowdrift
    {spellID = 1295767, sound = "Move", throttleSeconds = 1}, -- Mark of Chaos
    {spellID = 1295704, sound = "Spread", throttleSeconds = 1}, -- Mark of Doom
    {spellID = 1295719, sound = "Move", throttleSeconds = 1}, -- Rain of Chaos
    {spellID = 1297904, sound = "Move", throttleSeconds = 1}, -- Overflowing Mana
    {spellID = 1292407, sound = "DropPool", throttleSeconds = 1}, -- Out With a Bang
    {spellID = 1292397, sound = "DropPool", throttleSeconds = 1}, -- Out With a Bang
}})
