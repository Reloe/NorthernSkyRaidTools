-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

NSI:RegisterAuraSoundCategory("Raid", {key = "hyjal_summit", label = "Hyjal Summit", entries = {
    {spellID = 1327369, sound = "Fixate", throttleSeconds = 1}, -- Fixate
    {spellID = 1250387, sound = "Spread", throttleSeconds = 1}, -- Heaven's Wrath
    {spellID = 1270650, sound = "RunOut", throttleSeconds = 1}, -- Lunar Fire
    {spellID = 1271351, sound = "Debuff", throttleSeconds = 1}, -- Lunar Mark
    {spellID = 1269624, sound = "Debuff", throttleSeconds = 1}, -- Malignancy
    {spellID = 1289133, sound = "Debuff", throttleSeconds = 1}, -- Mass Insect Swarm
    {spellID = 1258971, sound = "RunOut", throttleSeconds = 1}, -- Mycosis
    {spellID = 1272606, sound = "Move", throttleSeconds = 1}, -- Rain of Arrows
    {spellID = 1298627, sound = "Debuff", throttleSeconds = 1}, -- Reeking Miasma
    {spellID = 1286299, sound = "Spread", throttleSeconds = 1}, -- Soul Rip
    {spellID = 1269555, sound = "Spread", throttleSeconds = 1}, -- Soul Rip
    {spellID = 1286298, sound = "Spread", throttleSeconds = 1}, -- Soul Rip
    {spellID = 1271352, sound = "Debuff", throttleSeconds = 1}, -- Umbral Mark
    {spellID = 1269532, sound = "Move", throttleSeconds = 1}, -- Assimilation
}})
