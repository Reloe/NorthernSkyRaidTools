-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ... -- Internal namespace

-- TheCoiledAltar (3429)

local heroicData = {
    duration = 588,
    phases = {
        [1] = {start = 0},
        [2] = {start = 167},
        [2.5] = {start = 293},
        [3] = {start = 331},
        [4] = {start = 588},
    },
    abilities = {
        {name = "Coalesced Venom", spellID = 1282408, category = "raid dot", phase = 1, times = {7.09}, duration = 233},
        {name = "Fangs of the Coiled Altar", spellID = 1282487, category = "raid damage", phase = 1, times = {0.01, 84.97, 169.93}, duration = 7},
        {name = "Toxic Deluge", spellID = 1299960, category = "movement", phase = 1, times = {1.95, 44.95, 86.99, 129.97, 172.02, 215}, duration = 0},
        {name = "Axegrinder", spellID = 1283832, category = "event", phase = 1, times = {13.96, 98.98, 183.99}, duration = 0, castTime = 2},
        {name = "Sever", spellID = 1299684, category = "tankbuster, tank debuff, frontal", phase = 1, times = {22.96, 39.96, 59.97, 76.96, 107.99, 124.99, 144.99, 161.99, 193.02, 210.02, 230.02, 247.02}, duration = 0, castTime = 3},
        {name = "Venom Rupture", spellID = 1299838, category = "raid damage", phase = 1, times = {22.96, 39.96, 59.97, 76.96, 107.99, 124.99, 144.99, 161.99, 193.02, 210.02, 230.02, 247.02}, duration = 10},
        {name = "Venomfang", spellID = 1282287, category = "raid debuff", phase = 1, times = {29.95, 64.97, 114.97, 149.97, 199.98, 234.99}, duration = 0, castTime = 2},
        {name = "Guillotine", spellID = 1283489, category = "group soak", phase = 1, times = {47.97, 132.99, 218.01}, duration = 5, castTime = 5},
        {name = "Dreadful Presence", spellID = 1288635, category = "raid dot", phase = 2, times = {2}, duration = 318},
        {name = "Dreadful Presence", spellID = 1288624, category = "phase change", phase = 2, times = {0}, duration = 0},
        {name = "Dreadmarch", spellID = 1285643, category = "cc, add spawn", phase = 2, times = {7.54, 44.07, 92.55, 129.11, 177.58, 214.14}, duration = 0, castTime = 2},
        {name = "Spiritcackle", spellID = 1286441, category = "add spawn", phase = 2, times = {13.01, 46.04, 98.05, 131.04, 183.06, 216.05}, duration = 0},
        {name = "Gloombomb", spellID = 1310882, category = "spread", phase = 2, times = {24.04, 62.03, 109.04, 147.03, 194.04, 232.03}, duration = 5, castTime = 2},
        {name = "Soul Sever", spellID = 1286620, category = "tank debuff, frontal", phase = 2, times = {38.02, 69.02, 123.05, 154.06, 208.08, 239.09}, duration = 0, castTime = 4},
        {name = "Retaliatory Malice", spellID = 1308311, category = "event", phase = 2, times = {17.53, 50.55, 102.56, 135.56, 187.58, 220.57}, duration = 0},
        {name = "Eternal Nightfall", spellID = 1286918, category = "event", phase = 2, times = {70.03, 170.03}, duration = 12},
        {name = "Suffocating Darkness", spellID = 1286947, category = "healing absorb", phase = 2, times = {72.03, 172.03}, duration = 12},
        {name = "Spirit Erasure", spellID = 1287722, category = "raid damage", phase = 2.5, times = {5.81}, duration = 29},
        {name = "Ghastly Regeneration", spellID = 1304033, category = "damage buff", phase = 2.5, times = {0.17}, duration = 0},
        {name = "Coalesced Venom", spellID = 1282408, category = "raid dot", phase = 3, times = {7.23}, duration = 250},
        {name = "Defilement of the Coiled Altar", spellID = 1298381, category = "healing absorb", phase = 3, times = {0.01, 105.73, 210.43}, duration = 8},
        {name = "Toxic Deluge", spellID = 1299960, category = "movement", phase = 3, times = {2.31, 49.42, 106.9, 149.44, 211.59}, duration = 0},
        {name = "Grim Guillotine", spellID = 1299267, category = "group soak", phase = 3, times = {22.26, 192.43}, duration = 5, castTime = 5},
        {name = "Gloombomb", spellID = 1310882, category = "spread", phase = 3, times = {28.43, 79.02, 112.37, 179.06}, duration = 5, castTime = 2},
        {name = "Blighted Sever", spellID = 1307292, category = "tankbuster, tank debuff, frontal", phase = 3, times = {36.35, 68.53, 103.05, 140.98, 173.18, 206.55}, duration = 0, castTime = 3},
        {name = "Venom Rupture", spellID = 1299838, category = "raid damage", phase = 3, times = {36.36, 68.56, 103.06, 140.99, 173.18, 206.55}, duration = 10},
        {name = "Eternal Nightfall", spellID = 1286918, category = "event", phase = 3, times = {39.08, 139.09}, duration = 12},
        {name = "Suffocating Darkness", spellID = 1286947, category = "healing absorb", phase = 3, times = {41.08, 141.08}, duration = 12},
        {name = "Dreadmarch", spellID = 1285643, category = "cc, add spawn", phase = 3, times = {62.97, 164.18, 207.91}, duration = 0, castTime = 2},
    },
}

local mythicData = {
    duration = 677,
    phases = {
        [1] = {start = 0},
        [2] = {start = 175},
        [2.5] = {start = 382},
        [3] = {start = 420},
        [4] = {start = 677},
    },
    abilities = {
        {name = "Coalesced Venom", spellID = 1282408, category = "raid dot", phase = 1, times = {7.09}, duration = 233},
        {name = "Fangs of the Coiled Altar", spellID = 1282487, category = "raid damage", phase = 1, times = {0.01, 84.97, 169.93}, duration = 7},
        {name = "Toxic Deluge", spellID = 1299960, category = "movement", phase = 1, times = {1.95, 44.95, 86.99, 129.97, 172.02, 215}, duration = 0},
        {name = "Axegrinder", spellID = 1283832, category = "event", phase = 1, times = {13.96, 98.98, 183.99}, duration = 0, castTime = 2},
        {name = "Sever", spellID = 1299684, category = "tankbuster, tank debuff, frontal", phase = 1, times = {22.96, 39.96, 59.97, 76.96, 107.99, 124.99, 144.99, 161.99, 193.02, 210.02, 230.02, 247.02}, duration = 0, castTime = 3},
        {name = "Venom Rupture", spellID = 1299838, category = "raid damage", phase = 1, times = {22.96, 39.96, 59.97, 76.96, 107.99, 124.99, 144.99, 161.99, 193.02, 210.02, 230.02, 247.02}, duration = 10},
        {name = "Venomfang", spellID = 1282287, category = "raid debuff", phase = 1, times = {29.95, 64.97, 114.97, 149.97, 199.98, 234.99}, duration = 0, castTime = 2},
        {name = "Guillotine", spellID = 1283489, category = "group soak", phase = 1, times = {47.97, 132.99, 218.01}, duration = 5, castTime = 5},
        {name = "Dreadful Presence", spellID = 1288635, category = "raid dot", phase = 2, times = {2}, duration = 318},
        {name = "Dreadful Presence", spellID = 1288624, category = "phase change", phase = 2, times = {0}, duration = 0},
        {name = "Dreadmarch", spellID = 1285643, category = "cc, add spawn", phase = 2, times = {7.54, 44.07, 92.55, 129.11, 177.58, 214.14}, duration = 0, castTime = 2},
        {name = "Spiritcackle", spellID = 1286441, category = "add spawn", phase = 2, times = {13.01, 46.04, 98.05, 131.04, 183.06, 216.05}, duration = 0},
        {name = "Gloombomb", spellID = 1310882, category = "spread", phase = 2, times = {20.06, 57.04, 105.04, 142.08, 190.1}, duration = 5, castTime = 2},
        {name = "Soul Sever", spellID = 1286620, category = "tank debuff, frontal", phase = 2, times = {38.02, 69.02, 123.05, 154.06, 208.08, 239.09}, duration = 0, castTime = 4},
        {name = "Retaliatory Malice", spellID = 1308311, category = "event", phase = 2, times = {17.53, 50.55, 102.56, 135.56, 187.58, 220.57}, duration = 0},
        {name = "Eternal Nightfall", spellID = 1286918, category = "event", phase = 2, times = {70.03, 155.05}, duration = 12},
        {name = "Suffocating Darkness", spellID = 1286947, category = "healing absorb", phase = 2, times = {72.03, 157.05}, duration = 12},
        {name = "Spirit Erasure", spellID = 1287722, category = "raid damage", phase = 2.5, times = {5.81}, duration = 29},
        {name = "Ghastly Regeneration", spellID = 1304033, category = "damage buff", phase = 2.5, times = {0.17}, duration = 0},
        {name = "Coalesced Venom", spellID = 1282408, category = "raid dot", phase = 3, times = {6.86}, duration = 250},
        {name = "Defilement of the Coiled Altar", spellID = 1298381, category = "healing absorb", phase = 3, times = {0.01, 102.25, 204.43}, duration = 8},
        {name = "Toxic Deluge", spellID = 1299960, category = "movement", phase = 3, times = {2.23, 43.33, 103.33, 144.46, 204.45}, duration = 0},
        {name = "Grim Guillotine", spellID = 1299267, category = "group soak", phase = 3, times = {21.69, 86.13, 186.13}, duration = 5, castTime = 5},
        {name = "Gloombomb", spellID = 1310882, category = "spread", phase = 3, times = {26.45, 70.91, 108.68, 172.02}, duration = 5, castTime = 2},
        {name = "Blighted Sever", spellID = 1307292, category = "tankbuster, tank debuff, frontal", phase = 3, times = {35.25, 66.35, 99.69, 136.36, 167.44, 199.66}, duration = 0, castTime = 3},
        {name = "Venom Rupture", spellID = 1299838, category = "raid damage", phase = 3, times = {35.26, 66.36, 99.71, 136.36, 167.46, 199.8}, duration = 10},
        {name = "Eternal Nightfall", spellID = 1286918, category = "event", phase = 3, times = {37.8, 134.47}, duration = 12},
        {name = "Suffocating Darkness", spellID = 1286947, category = "healing absorb", phase = 3, times = {39.79, 136.47}, duration = 12},
        {name = "Dreadmarch", spellID = 1285643, category = "cc, add spawn", phase = 3, times = {56.63, 153.29, 201.06}, duration = 0, castTime = 2},
        {name = "Spiritcackle", spellID = 1286441, category = "add spawn", phase = 3, times = {62.25, 158.9}, duration = 0},
    },
}

NSI.BossTimelines[3429] = {
    Heroic = heroicData,
    Mythic = mythicData,
}
