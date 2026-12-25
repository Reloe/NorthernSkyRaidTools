-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

local dungeons = {
    -- Season 1
    {key = "magisters_terrace", label = "Magister's Terrace", icon = 7439625, seasons = {1, 3}, entries = {
        {spellID = 1225792, sound = "Debuff"}, -- Runic Mark
        {spellID = 1223958, sound = "Debuff"}, -- Cosmic Sting
        {spellID = 1215897, sound = "Targeted"}, -- Devouring Entropy
        {spellID = 1253709, sound = "Linked"}, -- Neural Link
        {spellID = 1224299, sound = "Targeted"}, -- Astral Grasp
    }},
    {key = "maisara_caverns", label = "Maisara Caverns", icon = 7322719, seasons = {1, 3}, entries = {
        {spellID = 1260643, sound = "Targeted"}, -- Barrage
        {spellID = 1249478, sound = "Charge"}, -- Carrion Swoop
        {spellID = 1251775, sound = "Fixate"}, -- Final Pursuit
        {spellID = 1252675, sound = "Targeted"}, -- Crush Souls
    }},
    {key = "nexus_point", label = "Nexus Point", icon = 7553062, entries = {
        {spellID = 1251785, sound = "Targeted"}, -- Reflux Charge
        {spellID = 1282678, sound = "Fixate"}, -- Flailstorm
        {spellID = 1283506, sound = "Fixate"}, -- Fixate
        {spellID = 1225011, sound = "Debuff"}, -- Ethereal Shards
        {spellID = 1222098, sound = "Targeted"}, -- Nether Dash
    }},
    {key = "windrunners_spire", label = "Windrunner's Spire", icon = 7266215, entries = {
        {spellID = 466559, sound = "Targeted"}, -- Flaming Updraft
        {spellID = 474129, sound = "Spread"}, -- Splattering Spew
        {spellID = 472793, sound = "Targeted"}, -- Heaving Yank
        {spellID = 1253054, sound = "Stack"}, -- Intimidating Shout
        {spellID = 1283247, sound = "Targeted"}, -- Reckless Leap
        {spellID = 1282911, sound = "Targeted"}, -- Bolt Gale
        {spellID = 470966, sound = "Fixate"}, -- Bladestorm
        {spellID = 1253834, sound = "Fixate"}, -- Curse of Darkness
        {spellID = 1253979, sound = "Clear"}, -- Gust Shot
    }},
    {key = "pit_of_saron", label = "Pit of Saron", icon = 343641, entries = {
        {spellID = 1261286, sound = "Targeted"}, -- Throw Saronite
        {spellID = 1264453, sound = "Fixate"}, -- Lumbering Fixation
        {spellID = 1262772, sound = "Targeted"}, -- Rime Blast
    }},
    {key = "seat_of_the_triumvirate", label = "Seat of the Triumvirate", icon = 1711340, entries = {
        {spellID = 1265426, sound = "Targeted"}, -- Discordant Beam
        {spellID = 1280064, sound = "Targeted"}, -- Phase Dash
    }},
    {key = "skyreach", label = "Skyreach", icon = 1002596, entries = {
        {spellID = 1252733, sound = "Targeted"}, -- Gale Surge
        {spellID = 1253511, sound = "Fixate"}, -- Burning Pursuit
        {spellID = 153954, sound = "Targeted"}, -- Cast Down
        {spellID = 1253531, sound = "Beam"}, -- Lens Flare
        {spellID = 1253541, sound = "Debuff"}, -- Scorching Ray
        {spellID = 1249020, sound = "Spread"}, -- Eclipsing Step
    }},
    {key = "algethar_academy", label = "Algethar Academy", icon = 4578414, entries = {
    }},
    -- Season 2
    {key = "altar_of_fangs", label = "Altar of Fangs", icon = 7956175, seasons = 2, entries = {
        {spellID = 1308865, sound = "Adds"}, -- Infest
        {spellID = 1297876, sound = "Spread"}, -- Triple Shot
    }},
    {key = "temple_of_sethraliss", label = "Temple of Sethraliss", icon = 2011143, seasons = 2, entries = {
        {spellID = 1311979, sound = "Spread"}, -- Latent Hex
        {spellID = 1311981, sound = "Spread"}, -- Latent Hex
        {spellID = 1290030, sound = "Stack"}, -- A Knot of Snakes
        {spellID = 1289109, sound = "Targeted"}, -- Thunder Spit
    }},
    {key = "ruby_life_pools", label = "Ruby Life Pools", icon = 4578416, seasons = 2, entries = {
        {spellID = 373693, sound = "Bomb"}, -- Living Bomb
        {spellID = 381862, sound = "DropPool"}, -- Inferno Spit
        {spellID = 385518, sound = "Targeted"}, -- Chillstorm
        {spellID = 372865, sound = "Targeted"}, -- Ritual of Blazebinding
    }},
    {key = "kings_rest", label = "King's Rest", icon = 2011123, seasons = 2, entries = {
        {spellID = 1298304, sound = "Spread"}, -- Dark Revelation
        {spellID = 1306736, sound = "DropPool"}, -- Spit Gold
        {spellID = 267618, sound = "Targeted"}, -- Drain Fluids
        {spellID = 270927, sound = "Fixate"}, -- Bladestorm
    }},
    {key = "voidscar_arena", label = "Voidscar Arena", icon = 7439626, seasons = 2, entries = {
        {spellID = 1263983, sound = "Orb"}, -- Condensed Mass
        {spellID = 1310309, sound = "Targeted"}, -- Macestorm
    }},
    {key = "blinding_vale", label = "Blinding Vale", icon = 7354408, seasons = 2, entries = {
        {spellID = 1237091, sound = "Fixate"}, -- Bloodthirsty Gaze
        {spellID = 1261276, sound = "Targeted"}, -- Thornblade
        {spellID = 1240222, sound = "Targeted"}, -- Pulverizing Strikes
        {spellID = 1236747, sound = "Root"}, -- Verdant Stomp
        {spellID = 1238368, sound = "Spread"}, -- Lightmaw Beams
        {spellID = 1239825, sound = "Spread"}, -- Lightfire
        {spellID = 1240222, sound = "Targeted"}, -- Pulverizing Strikes
    }},
    {key = "murder_row", label = "Murder Row", icon = 7266213, seasons = 2, entries = {
        {spellID = 474545, sound = "Hide"}, -- Murder in a Row
        {spellID = 1218187, sound = "Beam"}, -- Fel Beam
        {spellID = 1214352, sound = "Bomb"}, -- Fire Bomb
        {spellID = 1217973, sound = "Stack"}, -- Cures of Doom
        {spellID = 1218465, sound = "Server"}, -- Server
        {spellID = 1218468, sound = "Bouncer"}, -- Bouncer
        {spellID = 1218467, sound = "Entertainer"}, -- Entertainer
        {spellID = 1218466, sound = "Cleaner"}, -- Cleaner
    }},
    {key = "den_of_nalorakk", label = "Den of Nalorakk", icon = 7266214, seasons = 2, entries = {
        {spellID = 1242869, sound = "Spread"}, -- Echoing Maul
    }},
    -- Season 3
    {key = "thraegars_stand", label = "Thraegar's Stand", icon = 8500165, seasons = 3, entries = {
    }},
    {key = "uldaman", label = "Uldaman", icon = 4578418, seasons = 3, entries = {
    }},
    {key = "sanguine_depths", label = "Sanguine Depths", icon = 3601540, seasons = 3, entries = {
    }},
    {key = "the_underrot", label = "The Underrot", icon = 2011151, seasons = 3, entries = {
    }},
    {key = "iron_docks", label = "Iron Docks", icon = 1003154, seasons = 3, entries = {
    }},
    {key = "the_stonecore", label = "The Stonecore", icon = 409595, seasons = 3, entries = {
    }},
}

for _, dungeon in ipairs(dungeons) do
    NSI:RegisterAuraSoundCategory("Dungeons", dungeon)
end
