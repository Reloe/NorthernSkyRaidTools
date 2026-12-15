local _, NSI = ... -- Internal namespace

local IsForever = NSI:IsForever()

-- Built-in aura sound entries accept:
-- {spellID = 12345, sound = "SoundName"}                         -- defaults to unit = "player", eventType = "applied"
-- {spellID = 12345, sound = "SoundName", unit = "target"}         -- unit can also be cotank, a player name, raid/party unit, bossN, raid, party, boss, focus, etc.
-- {spellID = 12345, sound = "SoundName", eventType = "removed"}   -- eventType can be "applied", "removed", or "stackGain"
-- Duplicate spell/unit/event combinations are supported; built-in entry keys are assigned automatically.
NSI.AuraSoundCategories = {
    Raid = not IsForever and {
        -- Season 1
        {key = 3176, entries = { -- Imperator Averzian
            {spellID = 1260203, sound = "Soak"}, -- Umbral Collapse
            {spellID = 1249265, sound = "Soak"}, -- Umbral Collapse (one of them is 2nd cast I think?)
            {spellID = 1280023, sound = "Targeted"}, -- Void Marked
            {spellID = 1283069, sound = "Fixate"}, -- Weakened
        }},
        {key = 3177, entries = { -- Vorasius
            {spellID = 1254113, sound = "Fixate"}, -- Vorasius Fixate
        }},
        {key = 3179, entries = { -- Fallen-King Salhadaar
            {spellID = 1248697, sound = "Debuff"}, -- Despotic Command
            {spellID = 1268992, sound = "Targeted"}, -- Shattering Twilight
            {spellID = 1253024, sound = "Targeted"}, -- Shattering Twilight (Tank)
        }},
        {key = 3178, entries = { -- Vaelgor & Ezzorak
            {spellID = 1255612, sound = "Targeted"}, -- Dread Breath
            {spellID = 1270497, sound = "Spread"}, -- Shadowmark
        }},
        {key = 3180, entries = { -- Lightblinded Vanguard
            {spellID = 1248994, sound = "Targeted"}, -- Execution Sentence
            {spellID = 1248985, sound = "Targeted"}, -- Execution Sentence (not sure if this one is used)
            {spellID = 1246487, sound = "Spread"}, -- Avenger's Shield
            {spellID = 1248721, sound = "HealAbsorb"}, -- Tyr's Wrath
        }},
        {key = 3181, entries = { -- Crown of the Cosmos
            {spellID = 1232470, sound = "Obelisk"}, -- Grasp of Emptiness
            {spellID = 1260027, sound = "Obelisk"}, -- Grasp of Emptiness Mythic
            {spellID = 1239111, sound = "Break"}, -- Aspect of the End
            {spellID = 1233602, sound = "Targeted"}, -- Silverstrike Arrow
            {spellID = 1237623, sound = "Targeted"}, -- Ranger Captain's Mark
            {spellID = 1259861, sound = "Targeted"}, -- Ranger Captain's Mark Mythic
            {spellID = 1283236, sound = "DropPool"}, -- Void Expulsion
            {spellID = 1238708, sound = "Feather"}, -- Feather
        }},
        {key = 3306, entries = { -- Chimaerus
            {spellID = 1257087, sound = "Clear"}, -- Consuming Miasma
            {spellID = 1264756, sound = "Targeted"}, -- Rift Madness
        }},
        {key = 3182, entries = { -- Belo'ren
            {spellID = 1241339, sound = "Void"}, -- Void Dive
            {spellID = 1241292, sound = "Light"}, -- Light Dive
            {spellID = 1242091, sound = "Targeted"}, -- Void Quill
            {spellID = 1241992, sound = "Targeted"}, -- Light Quill
        }},
        {key = 3183, entries = { -- Midnight Falls
            {spellID = 1284527, sound = "Targeted"}, -- Galvanize
            {spellID = 1281184, sound = "Spread"}, -- Criticality
            {spellID = 1249609, sound = "Rune"}, -- Dark Rune
            {spellID = 1285510, sound = "Targeted"}, -- Starsplinter
            {spellID = 1279512, sound = "Targeted"}, -- Starsplinter
            {spellID = 1286294, sound = "Red"}, -- Blue Memory Game
            {spellID = 1284984, sound = "Blue"}, -- Red Memory Game
        }},
        {key = 3159, entries = { -- Rotmire
            {spellID = 1222088, sound = "Spread"}, -- Festering Vines
            {spellID = 1221639, sound = "Boss"}, -- Shroomling Fixate
            {spellID = 1299508, sound = "Ranged"}, -- Fungling Fixate
        }},
        -- Season 2
        {key = 3379, entries = { -- Nymrissa Wavecaller
            {spellID = 1258901, sound = "Targeted"}, -- Water Jet
            {spellID = 1313393, sound = "Debuff"}, -- Chilling Frost
        }},
        {key = 3470, entries = { -- Nek'zali the Soulcoiler
            {spellID = 1306666, sound = "Targeted"}, -- Hungering Pyre
            {spellID = 1294933, sound = "Clear"}, -- Slithering Flame
            {spellID = 1287427, sound = "Debuff"}, -- Essence Rend
        }},
        {key = 3445, entries = { -- Entombed Sentinels
            {spellID = 1288260, sound = "Targeted"}, -- Unstable Miasma
            {spellID = 1288297, sound = "DropPool"}, -- Clinging Murk
            {spellID = 1288297, sound = "Move", eventType = "removed"}, -- Clinging Murk
            {spellID = 1296880, sound = "Debuff"}, -- Shifting Protovenom
        }},
        {key = 3455, entries = { -- Vashnik the Malignant
            {spellID = 1295224, sound = "Suck"}, -- Siphoning Infection
            {spellID = 1294994, sound = "Move"}, -- Stygian Infusion
            {spellID = 1281913, sound = "Targeted"}, -- Plague Froth
            {spellID = 1295173, sound = "empty"}, -- Exploding Infection
        }},
        {key = 3497, entries = { -- The Lost Explorers
            {spellID = 1295886, sound = "Fire"}, -- Frostfire Volley (Fire)
            {spellID = 1295935, sound = "Frost"}, -- Frostfire Volley (Frost)
            {spellID = 1297625, sound = "Bomb"}, -- Explosive Surprise
            {spellID = 1296092, sound = "Targeted"}, -- Mighty Thud
            {spellID = 1296025, sound = "Targeted"}, -- Blink Nova
        }},
        {key = 3420, entries = { -- Sszorak
            {spellID = 1305963, sound = "Debuff"}, -- Venomous Surge
            {spellID = 1285453, sound = "North"}, -- Raging Crosswinds South Debuff (so we tell player to go North)
            {spellID = 1285425, sound = "South"}, -- Raging Crosswinds North Debuff (so we tell player to go South)
            {spellID = 1297096, sound = "West"}, -- Raging Crosswinds East Debuff (so we tell player to go West)
            {spellID = 1297111, sound = "East"}, -- Raging Crosswinds West Debuff (so we tell player to go East)
            {spellID = 1305621, sound = "Targeted"}, -- Serpent's Fury
            {spellID = 1297707, sound = "Left"}, -- Virulence
            {spellID = 1299899, sound = "Right"}, -- Virulence - both debuffs are real, similar to Starsplinters
        }},
        {key = 3421, entries = { -- The Twin Fangs
            {spellID = 1293979, sound = "Targeted"}, -- Corrosive Spit
            {spellID = 1290814, sound = "Spread"}, -- Coiling Ichor
        }},
        {key = 3429, entries = { -- The Coiled Altar
            {spellID = 1283485, sound = "Targeted"}, -- Guillotine
            {spellID = 1299266, sound = "Targeted"}, -- Grim Guillotine
            {spellID = 1297435, sound = "Targeted"}, -- Dreadmarch
            {spellID = 1282419, sound = "5seconds321"}, -- Volatile Venom
            {spellID = 1310498, sound = "5seconds321"}, -- Mutagenic Venom
            {spellID = 1282419, sound = "Move", eventType = "removed"}, -- Volatile Venom
            {spellID = 1310498, sound = "Move", eventType = "removed"}, -- Mutagenic Venom
            {spellID = 1286901, sound = "Bomb"}, -- Gloombomb
            {spellID = 1310881, sound = "Bomb"}, -- Gloombomb
            {spellID = 1286837, sound = "Collect"}, -- Gravebound
            {spellID = 1286837, sound = "Done", eventType = "removed"}, -- Gravebound
            {spellID = 1285911, sound = "Fixate"}, -- Unnerving Fixation
        }},
        {key = 3492, entries = { -- Ula'tek
            {spellID = 1305163, sound = "Targeted"}, -- Petrifying Sting
            {spellID = 1293046, sound = "Targeted"}, -- Serpent's Bite
            {spellID = 1312967, sound = "Spread"}, -- Volatile Purge
            {spellID = 1301118, sound = "Debuff"}, -- Grasping Fangs
            {spellID = 1311611, sound = "Break"}, -- Grasping Fangs
        }},
        {key = 3513, entries = { -- Kith'ix
            {spellID = 1304045, sound = "RunOut"}, -- Unspeakable Horrors
            {spellID = 1304526, sound = "Safe"}, -- Light's Embrace
        }},
        -- Season 3
        {key = 3549, entries = { -- Noctinaxx
        }},
        {key = 3540, entries = { -- Azhemoth
            {spellID = 1313462, sound = "Fixate"}, -- Fixate
            {spellID = 1310960, sound = "DropPool"}, -- Rupturing Spikes
            {spellID = 1308553, sound = "Targeted"}, -- Crystalline Sling
        }},
        {key = 3541, entries = { -- Keth'rezar, Oblivion's Grasp
            {spellID = 1305273, sound = "Orb"}, -- Writhing Madness
            {spellID = 1305273, sound = "Orb", eventType = "stackGain"}, -- Writhing Madness
        }},
        {key = 3542, entries = { -- Forgewatcher Eccutus
            {spellID = 1321121, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
            {spellID = 1326794, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
            {spellID = 1326795, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
            {spellID = 1326797, sound = "Targeted"}, -- Targeting Signature (Alignment Blade)
            {spellID = 1323845, sound = "Beam"}, -- Energy Beam
        }},
        {key = 3543, entries = { -- Vixilath
            {spellID = 1307527, sound = "Taunt", unit = "cotank"}, -- Umbral Formation
            {spellID = 1307527, sound = "Pillar"}, -- Umbral Formation
            {spellID = 1324208, sound = "Pillar"}, -- Unstable Energy
            {spellID = 1324212, sound = "Pillar"}, -- Unstable Energy
            {spellID = 1324214, sound = "Pillar"}, -- Unstable Energy
            {spellID = 1324218, sound = "Pillar"}, -- Unstable Energy
            {spellID = 1308158, sound = "Soak", unit = "raid"}, -- Cosmic Collision
            {spellID = 1308158, sound = "Targeted"}, -- Cosmic Collision
            {spellID = 1308611, sound = "Boss Buffed", unit = "boss1"}, -- Aegisguard Canister
            {spellID = 1308611, sound = "Safe"}, -- Aegisguard Canister
        }},
        {key = 3545, entries = { -- Gemellus Prime
            {spellID = 1315808, sound = "Taunt", unit = "cotank"}, -- Galactic Blast
            {spellID = 1315863, sound = "Spread"}, -- Psychic Sear
            {spellID = 1327119, sound = "Large"}, -- Hunger: Star (Large)
            {spellID = 1327159, sound = "No Star"}, -- Hunger: Entropy
            {spellID = 1327136, sound = "Small"}, -- Hunger: Mote (Small)
        }},
        {key = 3544, entries = { -- The Oracle
            {spellID = 1326654, sound = "Fixate"}, -- Ravenous Shade
            {spellID = 1326658, sound = "Fixate", throttleSeconds = 3}, -- Fixate
            {spellID = 1317908, sound = "Targeted"}, -- Devour Soul
            {spellID = 1317910, sound = "Targeted"}, -- Devour Soul
            {spellID = 1317648, sound = "Targeted"}, -- Devour Soul
            {spellID = 1317861, sound = "Targeted"}, -- Devour Soul
            {spellID = 1335119, sound = "empty"}, -- Umbral Collapse
        }},
        {key = 3546, entries = { -- Echo of Archaedas
            {spellID = 1321541, sound = "Spread"}, -- Lockdown
            {spellID = 1335603, sound = "Spread"}, -- Umbral Grasp
            {spellID = 1325254, sound = "Spread"}, -- Dark Lightning
            {spellID = 1330866, sound = "DropStar"}, -- Darkened Cosmos
            {spellID = 1321860, sound = "Targeted"}, -- Forging Strike
            {spellID = 1323435, sound = "Targeted"}, -- Eclipsed Verdict
            {spellID = 1326106, sound = "Go Light", eventType = "removed"}, -- Unauthorized Access
            {spellID = 1326854, sound = "Fixate"}, -- Containment
            {spellID = 1324619, sound = "Done", eventType = "removed"}, -- Mainframe Component
            {spellID = 1324619, sound = "Collect"}, -- Mainframe Component
        }},
        {key = 3547, entries = { -- Xal'atath
        }},
    } or {},
    Dungeons = not IsForever and {
        -- Season 1
        {key = "magisters_terrace", label = "Magister's Terrace", entries = {
            {spellID = 1225792, sound = "Debuff"}, -- Runic Mark
            {spellID = 1223958, sound = "Debuff"}, -- Cosmic Sting
            {spellID = 1215897, sound = "Targeted"}, -- Devouring Entropy
            {spellID = 1253709, sound = "Linked"}, -- Neural Link
            {spellID = 1224299, sound = "Targeted"}, -- Astral Grasp
        }},
        {key = "maisara_caverns", label = "Maisara Caverns", entries = {
            {spellID = 1260643, sound = "Targeted"}, -- Barrage
            {spellID = 1249478, sound = "Charge"}, -- Carrion Swoop
            {spellID = 1251775, sound = "Fixate"}, -- Final Pursuit
            {spellID = 1252675, sound = "Targeted"}, -- Crush Souls
        }},
        {key = "nexus_point", label = "Nexus Point", entries = {
            {spellID = 1251785, sound = "Targeted"}, -- Reflux Charge
            {spellID = 1282678, sound = "Fixate"}, -- Flailstorm
            {spellID = 1283506, sound = "Fixate"}, -- Fixate
            {spellID = 1225011, sound = "Debuff"}, -- Ethereal Shards
            {spellID = 1222098, sound = "Targeted"}, -- Nether Dash
        }},
        {key = "windrunners_spire", label = "Windrunner's Spire", entries = {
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
        {key = "pit_of_saron", label = "Pit of Saron", entries = {
            {spellID = 1261286, sound = "Targeted"}, -- Throw Saronite
            {spellID = 1264453, sound = "Fixate"}, -- Lumbering Fixation
            {spellID = 1262772, sound = "Targeted"}, -- Rime Blast
        }},
        {key = "seat_of_the_triumvirate", label = "Seat of the Triumvirate", entries = {
            {spellID = 1265426, sound = "Targeted"}, -- Discordant Beam
            {spellID = 1280064, sound = "Targeted"}, -- Phase Dash
        }},
        {key = "skyreach", label = "Skyreach", entries = {
            {spellID = 1252733, sound = "Targeted"}, -- Gale Surge
            {spellID = 1253511, sound = "Fixate"}, -- Burning Pursuit
            {spellID = 153954, sound = "Targeted"}, -- Cast Down
            {spellID = 1253531, sound = "Beam"}, -- Lens Flare
            {spellID = 1253541, sound = "Debuff"}, -- Scorching Ray
            {spellID = 1249020, sound = "Spread"}, -- Eclipsing Step
        }},
        {key = "algethar_academy", label = "Algethar Academy", entries = {
        }},
        -- Season 2
        {key = "altar_of_fangs", label = "Altar of Fangs", entries = {
            {spellID = 1308865, sound = "Adds"}, -- Infest
            {spellID = 1297876, sound = "Spread"}, -- Triple Shot
        }},
        {key = "temple_of_sethraliss", label = "Temple of Sethraliss", entries = {
            {spellID = 1311979, sound = "Spread"}, -- Latent Hex
            {spellID = 1311981, sound = "Spread"}, -- Latent Hex
            {spellID = 1290030, sound = "Stack"}, -- A Knot of Snakes
            {spellID = 1289109, sound = "Targeted"}, -- Thunder Spit
        }},
        {key = "ruby_life_pools", label = "Ruby Life Pools", entries = {
            {spellID = 373693, sound = "Bomb"}, -- Living Bomb
            {spellID = 381862, sound = "DropPool"}, -- Inferno Spit
            {spellID = 385518, sound = "Targeted"}, -- Chillstorm
            {spellID = 372865, sound = "Targeted"}, -- Ritual of Blazebinding
        }},
        {key = "kings_rest", label = "King's Rest", entries = {
            {spellID = 1298304, sound = "Spread"}, -- Dark Revelation
            {spellID = 1306736, sound = "DropPool"}, -- Spit Gold
            {spellID = 267618, sound = "Targeted"}, -- Drain Fluids
            {spellID = 270927, sound = "Fixate"}, -- Bladestorm
        }},
        {key = "voidscar_arena", label = "Voidscar Arena", entries = {
            {spellID = 1263983, sound = "Orb"}, -- Condensed Mass
            {spellID = 1310309, sound = "Targeted"}, -- Macestorm
        }},
        {key = "blinding_vale", label = "Blinding Vale", entries = {
            {spellID = 1237091, sound = "Fixate"}, -- Bloodthirsty Gaze
            {spellID = 1261276, sound = "Targeted"}, -- Thornblade
            {spellID = 1240222, sound = "Targeted"}, -- Pulverizing Strikes
            {spellID = 1236747, sound = "Root"}, -- Verdant Stomp
            {spellID = 1238368, sound = "Spread"}, -- Lightmaw Beams
            {spellID = 1239825, sound = "Spread"}, -- Lightfire
            {spellID = 1240222, sound = "Targeted"}, -- Pulverizing Strikes
        }},
        {key = "murder_row", label = "Murder Row", entries = {
            {spellID = 474545, sound = "Hide"}, -- Murder in a Row
            {spellID = 1218187, sound = "Beam"}, -- Fel Beam
            {spellID = 1214352, sound = "Bomb"}, -- Fire Bomb
            {spellID = 1217973, sound = "Stack"}, -- Cures of Doom
            {spellID = 1218465, sound = "Server"}, -- Server
            {spellID = 1218468, sound = "Bouncer"}, -- Bouncer
            {spellID = 1218467, sound = "Entertainer"}, -- Entertainer
            {spellID = 1218466, sound = "Cleaner"}, -- Cleaner
        }},
        {key = "den_of_nalorakk", label = "Den of Nalorakk", entries = {
            {spellID = 1242869, sound = "Spread"}, -- Echoing Maul
        }},
        -- Season 3
        {key = "thraegars_stand", label = "Thraegar's Stand", entries = {
        }},
        {key = "uldaman", label = "Uldaman", entries = {
        }},
        {key = "sanguine_depths", label = "Sanguine Depths", entries = {
        }},
        {key = "the_underrot", label = "The Underrot", entries = {
        }},
        {key = "iron_docks", label = "Iron Docks", entries = {
        }},
        {key = "the_stonecore", label = "The Stonecore", entries = {
        }},
    } or {},
    Custom = {},
}

if IsForever then
    table.insert(NSI.AuraSoundCategories.Raid, {key = "hyjal_summit", label = "Hyjal Summit", entries = {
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
    table.insert(NSI.AuraSoundCategories.Raid, {key = "barrow_deeps", label = "Barrow Deeps", entries = {
        {spellID = 1311628, sound = "Move", throttleSeconds = 1}, -- Blizzard
        {spellID = 1305338, sound = "Move", throttleSeconds = 1}, -- Snowdrift
    }})
end

NSI.AuraSoundDungeonIcons = {
    altar_of_fangs = 7956175,
    temple_of_sethraliss = 2011143,
    ruby_life_pools = 4578416,
    kings_rest = 2011123,
    voidscar_arena = 7439626,
    blinding_vale = 7354408,
    murder_row = 7266213,
    den_of_nalorakk = 7266214,
    magisters_terrace = 7439625,
    maisara_caverns = 7322719,
    nexus_point = 7553062,
    windrunners_spire = 7266215,
    pit_of_saron = 343641,
    seat_of_the_triumvirate = 1711340,
    skyreach = 1002596,
    algethar_academy = 4578414,
    thraegars_stand = 8500165,
    uldaman = 4578418,
    sanguine_depths = 3601540,
    the_underrot = 2011151,
    iron_docks = 1003154,
    the_stonecore = 409595,
}

NSI.AuraSoundDungeonSeasonKeys = {
    magisters_terrace = {1, 3},
    maisara_caverns = {1, 3},
    altar_of_fangs = 2,
    temple_of_sethraliss = 2,
    ruby_life_pools = 2,
    kings_rest = 2,
    voidscar_arena = 2,
    blinding_vale = 2,
    murder_row = 2,
    den_of_nalorakk = 2,
    thraegars_stand = 3,
    uldaman = 3,
    sanguine_depths = 3,
    the_underrot = 3,
    iron_docks = 3,
    the_stonecore = 3,
}

function NSI:GetAuraSoundKey(spellID, unit, eventType)
    spellID = tonumber(spellID)
    if not spellID then return end
    if not unit then unit = "player" end
    if not eventType or eventType == "" then eventType = "applied" end
    return tostring(spellID) .. ":" .. unit .. ":" .. eventType
end

local builtInKeyCounts = {}
for _, categoryType in ipairs({"Raid", "Dungeons"}) do
    for _, category in ipairs(NSI.AuraSoundCategories[categoryType]) do
        for _, entry in ipairs(category.entries or {}) do
            if type(entry) == "table" and entry.spellID then
                local baseKey = NSI:GetAuraSoundKey(entry.spellID, entry.unit, entry.eventType)
                builtInKeyCounts[baseKey] = (builtInKeyCounts[baseKey] or 0) + 1
                entry.key = entry.key or (builtInKeyCounts[baseKey] == 1 and baseKey or baseKey .. ":default:" .. builtInKeyCounts[baseKey])
            end
        end
    end
end

if NSI.CurrentMidnightSeason ~= 3 then
    for categoryType, seasons in pairs({Raid = NSI.EncounterSeasons, Dungeons = NSI.AuraSoundDungeonSeasonKeys}) do
        local categories = NSI.AuraSoundCategories[categoryType]
        for index = #categories, 1, -1 do
            if seasons[categories[index].key] == 3 then
                table.remove(categories, index)
            end
        end
    end
end

function NSI:GetNextAuraSoundKey(spellID, unit, eventType)
    local baseKey = self:GetAuraSoundKey(spellID, unit, eventType)
    if not baseKey then return end

    local index = 1
    local key = baseKey .. ":custom:" .. index
    while NSRT.AuraSounds[key] do
        index = index + 1
        key = baseKey .. ":custom:" .. index
    end
    return key
end

function NSI:ResolveAuraSoundUnit(unit)
    if type(unit) ~= "string" or unit == "" then
        return "player"
    end

    unit = strtrim(unit)
    if unit == "" then
        return "player"
    end

    local lower = strlower(unit)
    if lower == "cotank" then
        return self:GetCoTankUnits()[1]
    end

    if lower == "player"
        or lower == "target"
        or lower == "targettarget"
        or lower == "focus"
        or lower == "focustarget"
        or lower:match("^raid%d+$")
        or lower:match("^party%d+$")
        or lower:match("^boss%d+$")
    then
        return lower
    end

    return self:ResolveGroupMemberUnit(unit)
end

function NSI:ResolveAuraSoundUnits(unit)
    if type(unit) == "string" then
        local lower = strlower(strtrim(unit))
        if lower == "cotank" then
            return self:GetCoTankUnits(), nil, true
        end

        local multiUnitCounts = {raid = 40, party = 4, boss = 10}
        local count = multiUnitCounts[lower]
        if count then
            local units = {}
            local playerRaidIndex = lower == "raid" and (UnitInRaid("player") or 0)
            for index = 1, count do
                if index ~= playerRaidIndex then
                    units[#units + 1] = lower .. index
                end
            end
            return units, playerRaidIndex
        end
    end

    local resolvedUnit = self:ResolveAuraSoundUnit(unit)
    return resolvedUnit and {resolvedUnit}
end

local RemovedAuraSoundKeys = {}
local function BuildAuraSoundDefaultList(categoryType)
    local list = {}
    for _, category in ipairs(NSI.AuraSoundCategories[categoryType] or {}) do
        local visibleEntries = {}
        for _, entry in ipairs(category.entries or {}) do
            -- The default list keeps removal markers so old registrations can be cleared.
            if type(entry) ~= "table" or entry.sound ~= "empty" then
                visibleEntries[#visibleEntries + 1] = entry
            end
            if type(entry) == "table" and entry.spellID then
                local eventType = entry.eventType or "applied"
                local unit = entry.unit or "player"
                local key = entry.key or NSI:GetAuraSoundKey(entry.spellID, unit, eventType)
                if entry.sound == "empty" then RemovedAuraSoundKeys[key] = true end
                list[#list + 1] = {
                    key = key,
                    spellID = entry.spellID,
                    unit = unit,
                    eventType = eventType,
                    sound = entry.sound,
                    throttleSeconds = entry.throttleSeconds,
                }
            end
        end
        category.entries = visibleEntries
    end
    return list
end

local SoundListRaid = BuildAuraSoundDefaultList("Raid")
local SoundListMPlus = BuildAuraSoundDefaultList("Dungeons")
local AuraSoundDefaultBySpellID = {}
for _, info in ipairs(SoundListRaid) do
    if not RemovedAuraSoundKeys[info.key] then
        AuraSoundDefaultBySpellID[info.spellID] = info.sound
    end
end
for _, info in ipairs(SoundListMPlus) do
    if not RemovedAuraSoundKeys[info.key] and AuraSoundDefaultBySpellID[info.spellID] == nil then
        AuraSoundDefaultBySpellID[info.spellID] = info.sound
    end
end

function NSI:GetAuraSoundDefault(spellID)
    spellID = tonumber(spellID)
    return spellID and AuraSoundDefaultBySpellID[spellID]
end

local function GetAuraSoundCategory(categoryType, categoryKey)
    local categories = categoryType == "Custom" and NSRT.AuraSounds.CustomCategories or NSI.AuraSoundCategories[categoryType]
    for _, category in ipairs(categories or {}) do
        if category.key == categoryKey then
            return category
        end
    end
end

local function StripSoundColor(sound)
    if type(sound) ~= "string" then return sound end
    return sound:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function GetSoundPath(sound)
    if not NSI.LSM or not sound then return end
    local cleanSound = StripSoundColor(sound)
    local soundPath = NSI.LSM:Fetch("sound", sound, true) or NSI.LSM:Fetch("sound", cleanSound, true)
    if soundPath then return soundPath end

    if not NSI.LSMSoundCache and NSI.CacheSounds then
        NSI:CacheSounds()
    end

    local lsmKey = NSI.LSMSoundCache and (NSI.LSMSoundCache[cleanSound] or NSI.LSMSoundCache[strlower(cleanSound)])
    return lsmKey and NSI.LSM:Fetch("sound", lsmKey, true)
end

local UnitAuraSoundTrigger = Enum.UnitAuraSoundTrigger
local AuraSoundEventTriggers = {
    applied = UnitAuraSoundTrigger.Added,
    stackGain = UnitAuraSoundTrigger.ApplicationsIncreased,
    removed = UnitAuraSoundTrigger.Removed,
}
local CoTankAuraSounds = {}

local function RemoveRegisteredAuraSound(soundID)
    if type(soundID) == "table" then
        for _, id in pairs(soundID) do
            C_UnitAuras.RemoveAuraSound(id)
        end
    elseif soundID then
        C_UnitAuras.RemoveAuraSound(soundID)
    end
end

local function RegisterAuraSound(self, entryKey, units, trigger, spellID, soundPath, throttleSeconds)
    local soundIDs = {}
    local outputChannel = NSRT.AuraSounds.SoundChannel or "Master"
    for _, unitToken in ipairs(units) do
        local soundInfo = {
            unitToken = unitToken,
            spellID = spellID,
            soundFileName = soundPath,
            outputChannel = outputChannel,
            throttleSeconds = throttleSeconds,
        }
        soundIDs[#soundIDs + 1] = C_UnitAuras.AddAuraSound(trigger, soundInfo)
    end
    local count = #soundIDs
    if count < 2 then
        self.AuraSoundIDs[entryKey] = soundIDs[1]
    else
        self.AuraSoundIDs[entryKey] = soundIDs
    end
    return count == #units
end

function NSI:ClearRegisteredAuraSounds()
    for _, soundID in pairs(self.AuraSoundIDs or {}) do
        RemoveRegisteredAuraSound(soundID)
    end
    self.AuraSoundIDs = {}
    self.AuraSoundPlayerRaidIndex = nil
    CoTankAuraSounds = {}
end

function NSI:RebuildAuraSounds(updateDefaults)
    if self:Restricted() then return end
    self:ClearRegisteredAuraSounds()
    if updateDefaults then
        self:ApplyDefaultAuraSounds(false, false, NSRT.AuraSounds.UseDefaultRaidAuraSounds)
        self:ApplyDefaultAuraSounds(false, true, NSRT.AuraSounds.UseDefaultDungeonAuraSounds)
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if RemovedAuraSoundKeys[key] then
            NSRT.AuraSounds[key] = nil
        elseif type(info) == "table" then
            if info.throttleSeconds ~= nil then
                local throttleSeconds = tonumber(info.throttleSeconds)
                if throttleSeconds and throttleSeconds >= 0 then
                    info.throttleSeconds = math.min(throttleSeconds, 5)
                end
            end
            if info.sound then
                self:AddAuraSound(info.spellID, info.sound, key, info.unit, info.eventType, info.throttleSeconds)
            end
        end
    end
end

function NSI:RefreshRaidAuraSounds()
    if not self.AuraSoundIDs or self:Restricted() then return end
    if self.AuraSoundPlayerRaidIndex then
        local playerRaidIndex = UnitInRaid("player") or 0
        if playerRaidIndex ~= self.AuraSoundPlayerRaidIndex then
            self.AuraSoundPlayerRaidIndex = playerRaidIndex
            for key, info in pairs(NSRT.AuraSounds) do
                if type(info) == "table" and info.sound and type(info.unit) == "string" and strlower(strtrim(info.unit)) == "raid" then
                    self:AddAuraSound(info.spellID, info.sound, key, info.unit, info.eventType, info.throttleSeconds)
                end
            end
        end
    end

    if not next(CoTankAuraSounds) then return end
    local units = self:GetCoTankUnits()
    local unitKey = table.concat(units, ",")
    for key, info in pairs(CoTankAuraSounds) do
        if info.unitKey ~= unitKey then
            RemoveRegisteredAuraSound(self.AuraSoundIDs[key])
            local registered = RegisterAuraSound(self, key, units, info.trigger, info.spellID, info.soundPath, info.throttleSeconds)
            info.unitKey = registered and unitKey or nil
        end
    end
end

function NSI:AddAuraSound(spellID, sound, entryKey, unit, eventType, throttleSeconds)
    spellID = tonumber(spellID)
    if not spellID then return end
    if self:Restricted() then return end
    if not self.AuraSoundIDs then self.AuraSoundIDs = {} end
    if entryKey then
        RemoveRegisteredAuraSound(self.AuraSoundIDs[entryKey])
        self.AuraSoundIDs[entryKey] = nil
        CoTankAuraSounds[entryKey] = nil
    end
    if not sound then return end

    local units, playerRaidIndex, isCoTank = self:ResolveAuraSoundUnits(unit)
    if not units or (not entryKey and #units == 0) then return end
    if not eventType or eventType == "" then eventType = "applied" end
    entryKey = entryKey or self:GetAuraSoundKey(spellID, units[1], eventType)
    local saved = NSRT.AuraSounds[entryKey]
    if IsForever and type(saved) == "table" then
        local categoryType = saved.categoryType
        -- Applied defaults are saved without category metadata.
        if categoryType == "Dungeons"
            or (categoryType == "Raid" and not GetAuraSoundCategory(categoryType, saved.categoryKey))
            or (not categoryType and saved.edited == false and not AuraSoundDefaultBySpellID[spellID])
        then
            return
        end
    end
    local soundPath = GetSoundPath(sound)
    if soundPath and soundPath ~= 1 then
        if playerRaidIndex then self.AuraSoundPlayerRaidIndex = playerRaidIndex end
        local trigger = AuraSoundEventTriggers[eventType] or AuraSoundEventTriggers.applied
        throttleSeconds = tonumber(throttleSeconds)
        if not throttleSeconds or throttleSeconds < 0 then throttleSeconds = 1 end
        throttleSeconds = math.min(throttleSeconds, 5)
        if type(saved) == "table" and saved.throttleSeconds ~= nil then
            saved.throttleSeconds = throttleSeconds
        end
        local registered = RegisterAuraSound(self, entryKey, units, trigger, spellID, soundPath, throttleSeconds)
        if isCoTank then
            CoTankAuraSounds[entryKey] = {
                unitKey = registered and table.concat(units, ",") or nil,
                trigger = trigger,
                spellID = spellID,
                soundPath = soundPath,
                throttleSeconds = throttleSeconds,
            }
        end
    end
end

function NSI:ApplyDefaultAuraSounds(changed, mplus, enabled) -- only registers/unregisters sounds immediately if changed == true.
    local list = mplus and SoundListMPlus or SoundListRaid
    if enabled == nil then
        enabled = mplus and NSRT.AuraSounds.UseDefaultDungeonAuraSounds or NSRT.AuraSounds.UseDefaultRaidAuraSounds
    end
    for _, defaultInfo in ipairs(list) do
        local spellID = defaultInfo.spellID
        local sound = defaultInfo.sound
        local curSound = NSRT.AuraSounds[defaultInfo.key]
        if RemovedAuraSoundKeys[defaultInfo.key] then
            NSRT.AuraSounds[defaultInfo.key] = nil
            if changed then self:AddAuraSound(spellID, nil, defaultInfo.key, defaultInfo.unit, defaultInfo.eventType) end
        elseif spellID and (not curSound or not curSound.edited) then
            local appliedSound = enabled and ("|cFF4BAAC8"..sound.."|r") or nil
            NSRT.AuraSounds[defaultInfo.key] = {spellID = spellID, unit = defaultInfo.unit or "player", eventType = defaultInfo.eventType or "applied", sound = appliedSound, throttleSeconds = defaultInfo.throttleSeconds, edited = false}
            if changed then self:AddAuraSound(spellID, appliedSound, defaultInfo.key, defaultInfo.unit, defaultInfo.eventType, defaultInfo.throttleSeconds) end
        end
    end
end

function NSI:SaveAuraSound(entryKey, spellID, sound, categoryType, categoryKey, unit, eventType, throttleSeconds)
    spellID = tonumber(spellID)
    if not spellID then return end
    entryKey = entryKey or self:GetNextAuraSoundKey(spellID, unit, eventType)
    if not entryKey then return end
    local oldExisting = NSRT.AuraSounds[entryKey]
    unit = unit or (type(oldExisting) == "table" and oldExisting.unit) or "player"
    eventType = eventType or (type(oldExisting) == "table" and oldExisting.eventType) or "applied"
    if throttleSeconds == nil and type(oldExisting) == "table" then
        throttleSeconds = oldExisting.throttleSeconds
    end

    NSRT.AuraSounds[entryKey] = {
        spellID = spellID,
        unit = unit,
        eventType = eventType,
        sound = sound,
        edited = true,
        categoryType = categoryType or (type(oldExisting) == "table" and oldExisting.categoryType) or nil,
        categoryKey = categoryKey or (type(oldExisting) == "table" and oldExisting.categoryKey) or nil,
    }
    if throttleSeconds ~= nil then
        throttleSeconds = tonumber(throttleSeconds)
        if throttleSeconds and throttleSeconds >= 0 then
            NSRT.AuraSounds[entryKey].throttleSeconds = math.min(throttleSeconds, 5)
            throttleSeconds = NSRT.AuraSounds[entryKey].throttleSeconds
        end
    end
    self:AddAuraSound(spellID, sound, entryKey, unit, eventType, throttleSeconds)
    return entryKey
end

function NSI:ExportAuraSoundCategories(categoryType, categoryKeys, group)
    if type(categoryType) ~= "string" or type(categoryKeys) ~= "table" then return end

    local export = {
        type = "NSRT_AURA_SOUNDS",
        version = 1,
        categoryType = categoryType,
        categories = {},
        groups = {},
        sounds = {},
    }
    local includedCategories, includedSounds = {}, {}
    for _, categoryKey in ipairs(categoryKeys) do
        local category = GetAuraSoundCategory(categoryType, categoryKey)
        if category then
            includedCategories[categoryKey] = category
            if categoryType == "Custom" then
                export.categories[#export.categories + 1] = CopyTable(category)
            else
                export.categories[#export.categories + 1] = {key = category.key}
            end
        end
    end
    if not next(includedCategories) then return end

    if categoryType == "Custom" then
        local groupKeys = {}
        if group then groupKeys[group.key] = group end
        for _, category in pairs(includedCategories) do
            if category.groupKey then
                for _, customGroup in ipairs(NSRT.AuraSounds.CustomGroups or {}) do
                    if customGroup.key == category.groupKey then groupKeys[customGroup.key] = customGroup break end
                end
            end
        end
        for _, customGroup in pairs(groupKeys) do
            export.groups[#export.groups + 1] = CopyTable(customGroup)
        end
    end

    local defaultsEnabled = categoryType == "Dungeons" and NSRT.AuraSounds.UseDefaultDungeonAuraSounds or NSRT.AuraSounds.UseDefaultRaidAuraSounds
    for categoryKey, category in pairs(includedCategories) do
        for _, entry in ipairs(category.entries or {}) do
            if type(entry) == "table" and entry.spellID then
                local unit, eventType = entry.unit or "player", entry.eventType or "applied"
                local key = entry.key or self:GetAuraSoundKey(entry.spellID, unit, eventType)
                local saved = NSRT.AuraSounds[key]
                local info = type(saved) == "table" and CopyTable(saved) or {}
                info.spellID = entry.spellID
                info.unit = info.unit or unit
                info.eventType = info.eventType or eventType
                info.categoryType = categoryType
                info.categoryKey = categoryKey
                if not info.edited then
                    info.sound = defaultsEnabled and entry.sound or nil
                end
                export.sounds[#export.sounds + 1] = {key = key, info = info}
                includedSounds[key] = true
            end
        end
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if not RemovedAuraSoundKeys[key] and type(info) == "table" and info.spellID and info.categoryType == categoryType
            and includedCategories[info.categoryKey] and not includedSounds[key]
        then
            export.sounds[#export.sounds + 1] = {key = key, info = CopyTable(info)}
        end
    end
    return self:EncodeExportData(export, "AuraSound")
end

function NSI:ImportAuraSoundString(text)
    local import = self:DecodeExportData(text, "AuraSound")
    if type(import) ~= "table" or import.type ~= "NSRT_AURA_SOUNDS"
        or type(import.categoryType) ~= "string" or type(import.categories) ~= "table" or type(import.sounds) ~= "table"
    then
        return false
    end

    local categoryKeys = {}
    if import.categoryType == "Custom" then
        for _, group in ipairs(import.groups or {}) do
            if type(group) == "table" and group.key and group.label then
                local found
                for index, existing in ipairs(NSRT.AuraSounds.CustomGroups) do
                    if existing.key == group.key then NSRT.AuraSounds.CustomGroups[index] = CopyTable(group) found = true break end
                end
                if not found then NSRT.AuraSounds.CustomGroups[#NSRT.AuraSounds.CustomGroups + 1] = CopyTable(group) end
                local id = tonumber(group.key:match("^group_(%d+)$"))
                if id then NSRT.AuraSounds.NextCustomGroupID = math.max(NSRT.AuraSounds.NextCustomGroupID or 1, id + 1) end
            end
        end
        for _, category in ipairs(import.categories) do
            if type(category) == "table" and category.key and category.label then
                categoryKeys[category.key] = true
                local found
                for index, existing in ipairs(NSRT.AuraSounds.CustomCategories) do
                    if existing.key == category.key then NSRT.AuraSounds.CustomCategories[index] = CopyTable(category) found = true break end
                end
                if not found then NSRT.AuraSounds.CustomCategories[#NSRT.AuraSounds.CustomCategories + 1] = CopyTable(category) end
                local id = tonumber(category.key:match("^custom_(%d+)$"))
                if id then NSRT.AuraSounds.NextCustomCategoryID = math.max(NSRT.AuraSounds.NextCustomCategoryID or 1, id + 1) end
            end
        end
    else
        for _, category in ipairs(import.categories) do
            if type(category) == "table" and GetAuraSoundCategory(import.categoryType, category.key) then
                categoryKeys[category.key] = true
            end
        end
    end
    if not next(categoryKeys) then return false end

    local keysToRemove = {}
    for categoryKey in pairs(categoryKeys) do
        local category = GetAuraSoundCategory(import.categoryType, categoryKey)
        for _, entry in ipairs(category and category.entries or {}) do
            if type(entry) == "table" and entry.spellID then
                keysToRemove[entry.key or self:GetAuraSoundKey(entry.spellID, entry.unit or "player", entry.eventType or "applied")] = true
            end
        end
    end
    for key, info in pairs(NSRT.AuraSounds) do
        if type(info) == "table" and info.categoryType == import.categoryType and categoryKeys[info.categoryKey] then
            keysToRemove[key] = true
        end
    end
    for key in pairs(keysToRemove) do NSRT.AuraSounds[key] = nil end

    local imported = 0
    for _, entry in ipairs(import.sounds) do
        if type(entry) == "table" and type(entry.key) == "string" and not RemovedAuraSoundKeys[entry.key] and type(entry.info) == "table"
            and tonumber(entry.info.spellID) and categoryKeys[entry.info.categoryKey]
        then
            NSRT.AuraSounds[entry.key] = CopyTable(entry.info)
            imported = imported + 1
        end
    end
    -- Imported defaults remain unedited so they continue following future built-in updates.
    self:ApplyDefaultAuraSounds(false, false, NSRT.AuraSounds.UseDefaultRaidAuraSounds)
    self:ApplyDefaultAuraSounds(false, true, NSRT.AuraSounds.UseDefaultDungeonAuraSounds)
    self:RebuildAuraSounds()
    return true, imported
end

