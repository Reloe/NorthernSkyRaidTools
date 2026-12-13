local _, NSI = ...

NSI.EncounterAlertLocales = NSI.EncounterAlertLocales or {}
local L = {}
NSI.EncounterAlertLocales["ruRU"] = L

-- MidnightS3: replace AlertID and fill name/text when real alerts are added.
-- L[3549] = { ["AlertID"] = {text = "", name = "", group = "Noctinaxx"} } -- The Gearhold; separate instance, same tier
L[3540] = {
    -- ["UnboundAzerite"] = {text = "Adds", name = "Brilliant Ascent (Unbound Azerite)", group = "Azhemoth"},
    -- ["CrystalShoot"] = {text = "Lines", name = "Crystalline Sling (Shoot)", group = "Azhemoth"},
    -- ["CrystallineTremor"] = {text = "AoE", name = "Crystalline Tremor", group = "Azhemoth"},
    -- ["CrystalSpawn"] = {text = "Crystals", name = "Crystalline Sling (Spawn)", group = "Azhemoth"},
    -- ["Debuffs"] = {text = "Debuffs", name = "Rupturing Spikes", group = "Azhemoth"},
    -- ["TankHit"] = {text = "Tank-Hit", name = "Bonecrumble Slam", group = "Azhemoth"},
    -- ["Taunt"] = {text = "Taunt", name = "Taunt", group = "Azhemoth"},
    -- ["Pool"] = {text = "Bait Pool", name = "Earthfracture Stomp", group = "Azhemoth"},
    -- ["AoE"] = {text = "AoE", name = "Earthfracture Stomp (AoE)", group = "Azhemoth"},
    -- ["Dodge"] = {text = "Dodge", name = "Crystalline Rebound", group = "Azhemoth"},
    -- ["GetSafe"] = {text = "Get Safe", name = "Shattering Descent", group = "Azhemoth"},
}
-- Keth'rezar, Oblivion's Grasp (3541)
L[3541] = {
    -- ["SlamDirection"] = {text = "Left", name = "Slam Direction", group = "Keth'rezar"},
    -- ["FirstSoak"] = {text = "First Soak", name = "Abyssal Domain (First Soak)", group = "Keth'rezar"},
    -- ["SecondSoak"] = {text = "Second Soak", name = "Abyssal Domain (Second Soak)", group = "Keth'rezar"},
    -- ["FirstTankSoak"] = {text = "Slam", name = "Abyssal Domain (First Tank-Soak)", group = "Keth'rezar"},
    -- ["SecondTankSoak"] = {text = "Slam", name = "Abyssal Domain (Second Tank-Soak)", group = "Keth'rezar"},
    -- ["AddSpawns"] = {text = "Add Spawns", name = "Phantasmal Echoes", group = "Keth'rezar"},
    -- ["Lines"] = {text = "Lines", name = "Phantasmal Oblivion", group = "Keth'rezar"},
    -- ["LinesTargeted"] = {text = "Targeted", name = "Phantasmal Oblivion (Targeted)", group = "Keth'rezar"},
    -- ["TankSoak"] = {text = "Slam", name = "Abyssal Assault (P2)", group = "Keth'rezar"},
}
L[3542] = {
    -- ["Frontal"] = {text = "Frontal", name = "Hammer of Conviction", group = "Forgewatcher Eccutus"},
    -- ["Taunt"] = {text = "Taunt", name = "Taunt", group = "Forgewatcher Eccutus"},
    -- ["Debuffs"] = {text = "Matrices", name = "Titanic Matrices", group = "Forgewatcher Eccutus"},
    -- ["MatrixTargeted"] = {text = "Drop Matrix", name = "Titanic Matrices (Targeted)", group = "Forgewatcher Eccutus"},
    -- ["Blades"] = {text = "Blades", name = "Alignment Blade", group = "Forgewatcher Eccutus"},
    -- ["Arrows"] = {text = "Arrows", name = "Constellating Arrow", group = "Forgewatcher Eccutus"},
    -- ["ArrowsTargeted"] = {text = "Targeted", name = "Constellating Arrow (Targeted)", group = "Forgewatcher Eccutus"},
    -- ["Staff"] = {text = "Staff", name = "Cynosure Staff", group = "Forgewatcher Eccutus"},
    -- ["StaffTargeted"] = {text = "Targeted", name = "Cynosure Staff (Targeted)", group = "Forgewatcher Eccutus"},
    -- ["DmgAmp"] = {text = "Dmg amp inc", name = "Protocol: Forge Order", group = "Forgewatcher Eccutus"},
    -- ["DmgAmpTimer"] = {text = "Dmg amp", name = "Protocol: Forge Order duration", group = "Forgewatcher Eccutus"},
    -- ["Lines"] = {text = "Lines", name = "Containment Field", group = "Forgewatcher Eccutus"},
    -- ["Soak"] = {text = "Soak", name = "Stellar Reordering", group = "Forgewatcher Eccutus"},
    -- ["LensFlare"] = {text = "Lens Flare", name = "Lens Flare", group = "Forgewatcher Eccutus"},
}
L[3543] = {
    -- ["TankHit"] = {text = "Tank-Hit", name = "Voidclaw Slam", group = "Vixilath"},
    -- ["Beam"] = {text = "Beam", name = "Omega Beam", group = "Vixilath"},
    -- ["Debuffs"] = {text = "Pillars", name = "Unstable Energy", group = "Vixilath"},
    -- ["CannonReady"] = {text = "Cannon", name = "Cannon Primed!", group = "Vixilath"},
    -- ["OracleSpawnRight"] = {text = "Oracle Right", name = "Oracle Spawn (Right)", group = "Vixilath"},
    -- ["OracleSpawnLeft"] = {text = "Oracle Left", name = "Oracle Spawn (Left)", group = "Vixilath"},
}
L[3545] = {
    -- ["CosmicRip"] = {text = "Spread", name = "Cosmic Rip", group = "Gemellus Prime"},
    -- ["GravityPulse"] = {text = "Push in: %p", name = "Gravity Pulse", group = "Gemellus Prime"},
    -- ["GravityPulseChannel"] = {text = "Push", name = "Gravity Pulse Channel", group = "Gemellus Prime"},
    -- ["CosmicRipTransition"] = {text = "Spread", name = "Cosmic Rip (Transition)", group = "Gemellus Prime"},
    -- ["GravityPulseTransition"] = {text = "Push in: %p", name = "Gravity Pulse (Transition)", group = "Gemellus Prime"},
    -- ["GravityPulseChannelTransition"] = {text = "Push", name = "Gravity Pulse Channel (Transition)", group = "Gemellus Prime"},
    -- ["AstralCinders"] = {text = "Dispels", name = "Astral Cinders", group = "Gemellus Prime"},
    -- ["PsychicSear"] = {text = "Spread", name = "Psychic Sear", group = "Gemellus Prime"},
    -- ["GalacticBlast"] = {text = "Hit+Knock", name = "Galactic Blast", group = "Gemellus Prime"},
    -- ["MercurialGemellus"] = {text = "Interrupt Adds", name = "Mercurial Gemellus", group = "Gemellus Prime"},
    -- ["Proliferate"] = {text = "Star Formation", name = "Proliferate", group = "Gemellus Prime"},
}
L[3544] = {
    -- ["Riftshred"] = {text = "Soaks", name = "Riftshred", group = "The Oracle"},
    -- ["DevourSoul"] = {text = "Interrupt Adds", name = "Devour Soul", group = "The Oracle"},
    -- ["RavenousShade"] = {text = "Fixate Adds", name = "Ravenous Shade", group = "The Oracle"},
    -- ["DarkDischarge"] = {text = "Tank-Debuff", name = "Dark Discharge", group = "The Oracle"},
    -- ["Taunt"] = {text = "Taunt", name = "Taunt", group = "The Oracle"},
    -- ["CalamityForetold"] = {text = "Transition", name = "Calamity Foretold", group = "The Oracle"},
    -- ["CosmicThreads"] = {text = "Beams", name = "Cosmic Threads", group = "The Oracle"},
    -- ["UmbralCollapse"] = {text = "Dispel Debuffs", name = "Umbral Collapse", group = "The Oracle"},
    -- ["UmbralCollapseTargeted"] = {text = "Dispel debuff", name = "Umbral Collapse (Targeted)", group = "The Oracle"},
    -- ["AtonementStrike"] = {text = "Frontal", name = "Atonement Strike", group = "The Oracle"},
    -- ["LightsHammer"] = {text = "Debuffs", name = "Light's Hammer", group = "The Oracle"},
    -- ["RallyTheLight"] = {text = "Adds", name = "Rally the Light", group = "The Oracle"},
    -- ["FutureMaterialized"] = {text = "Time to Kill", name = "Future Materialized", group = "The Oracle"},
    -- ["WavesOfAgony"] = {text = "Dodge", name = "Waves of Agony", group = "The Oracle"},
    -- ["LonelinessManifest"] = {text = "Healer Adds", name = "Loneliness Manifest", group = "The Oracle"},
    -- ["DesolationBeam"] = {text = "Beam", name = "Desolation Beam", group = "The Oracle"},
    -- ["MindCrush"] = {text = "Tank-Hit", name = "Mind Crush", group = "The Oracle"},
    -- ["MindshatterAssault"] = {text = "Soak", name = "Mindshatter Assault", group = "The Oracle"},
}
L[3546] = {
    -- ["DirectiveWhirlwindStart"] = {text = "Bait", name = "Directive: Whirlwind (Start)", group = "Echo of Archaedas (P1)"},
    -- ["DirectiveWhirlwindEnd"] = {text = "Bait End", name = "Directive: Whirlwind (End)", group = "Echo of Archaedas (P1)"},
    -- ["Lockdown"] = {text = "Puzzle", name = "Lockdown", group = "Echo of Archaedas (P1)"},
    -- ["TransitionPuzzle"] = {text = "Transition Puzzle", name = "Transition Puzzle", group = "Echo of Archaedas (P1)"},
    -- ["ForgingStrike"] = {text = "Hit+Knock", name = "Forging Strike", group = "Echo of Archaedas (P1)"},
    -- ["TauntP2"] = {text = "Taunt", name = "Taunt", group = "Echo of Archaedas (P2)"},
    -- ["DeployConstructs"] = {text = "Adds", name = "Deploy Constructs", group = "Echo of Archaedas (P1)"},
    -- ["CorruptedCustodian"] = {text = "Adds", name = "Corrupted Custodian", group = "Echo of Archaedas (P1)"},
    -- ["DarkLightning"] = {text = "Debuffs", name = "Dark Lightning", group = "Echo of Archaedas (P1)"},
    -- ["EclipsedVerdict"] = {text = "Tank-Hit", name = "Eclipsed Verdict", group = "Echo of Archaedas (P2)"},
    -- ["CorruptedMass"] = {text = "Soaks", name = "Corrupted Mass", group = "Echo of Archaedas (P2)"},
    -- ["DarkenedCosmos"] = {text = "Debuffs", name = "Darkened Cosmos", group = "Echo of Archaedas (P2)"},
    -- ["DirectiveEradicate"] = {text = "Beams", name = "Directive: Eradicate", group = "Echo of Archaedas (P2)"},
    -- ["WarderEnergy"] = {text = "Warder Energy", name = "Warder Energy", group = "Echo of Archaedas (P1)"},
    -- ["ReverberatingSlams"] = {text = "Slam", name = "Reverberating Slams", group = "Echo of Archaedas (P1)"},
}
-- L[3547] = { ["AlertID"] = {text = "", name = "", group = "Xal'atath"} }

-- ============================================================================
-- MidnightS1
-- ============================================================================
-- Imperator Averzian (3176)
L[3176] = {
    ["Soaks"] = {name = "Поглощения", text = "Поглощение"},
}

-- Vorasius (3177)
L[3177] = {
    ["Breath"] = {name = "Дыхание", text = "Дыхание"},
    ["Knock"] = {name = "Удар", text = "Удар"},
}

-- Fallen King Salhadaar (3179)
L[3179] = {
    ["CC Display"] = {name = "Отображение контроля"},
    ["Beams"] = {name = "Лучи", text = "Лучи"},
    ["CC Adds"] = {name = "Контроль аддов", text = "Контроль аддов"},
    ["Orbs"] = {name = "Сферы", text = "Сферы"},
}

-- Vaelgor & Ezzorak (3178)
L[3178] = {
    ["Breath"] = {name = "Дыхание", text = "Дыхание"},
    ["HealthDisplay"] = {name = "Отображение здоровья"},
    ["Spread"] = {name = "Разойтись", text = "Разойтись"},
    ["Tether"] = {name = "Узы", text = "Узы"},
}

-- Lightblinded Vanguard (3180)
L[3180] = {
    ["Aura of Wrath"] = {group = "Ауры паладина", name = "Аура гнева", text = "Аура гнева"},
    ["TauntAlerts"] = {name = "Оповещения о провокации (таунт)", text = "Провокация"},
    ["Heal Absorb Ticks"] = {name = "Тики поглощения лечения"},
    ["Peace Aura"] = {group = "Ауры паладина", name = "Аура мира", text = "Аура мира"},
    ["Sacred Toll"] = {name = "Священный благовест", text = "Священный благовест"},
    ["Devotion Aura"] = {group = "Ауры паладина", name = "Аура благочестия", text = "Аура благочестия"},
}

-- Crown of the Cosmos (3181)
L[3181] = {
    ["Tether"] = {group = "Аллерия [3-я фаза]", name = "Узы", text = "Узы"},
    ["Bait_P1"] = {group = "Аллерия [1-я фаза]", name = "Байт", text = "Байт"},
    ["Bait_P3"] = {group = "Аллерия [2-я фаза]", name = "Байт", text = "Байт"},
    ["Bait_P5"] = {group = "Аллерия [3-я фаза]", name = "Байт", text = "Байт"},
    ["Explosion_P1"] = {group = "Аллерия [1-я фаза]", name = "Взрыв", text = "Взрыв"},
    ["Explosion_P3"] = {group = "Аллерия [2-я фаза]", name = "Взрыв", text = "Взрыв"},
    ["Explosion_P5"] = {group = "Аллерия [3-я фаза]", name = "Взрыв", text = "Взрыв"},
    ["Arrows"] = {group = "Аллерия [1-я фаза]", name = "Стрелки", text = "Стрелки"},
    ["Ranged Obelisk_P1"] = {group = "Аллерия [1-я фаза]", name = "Дальний обелиск", text = "Обелиск"},
    ["Ranged Obelisk_P3"] = {group = "Аллерия [2-я фаза]", name = "Дальний обелиск", text = "Обелиск"},
    ["Ranged Obelisk_P5"] = {group = "Аллерия [3-я фаза]", name = "Дальний обелиск", text = "Обелиск"},
    ["Boss-Immune"] = {name = "Иммунитет босса", text = "Иммунитет"},
    ["Melee Obelisk_P1"] = {group = "Аллерия [1-я фаза]", name = "Ближний обелиск", text = "Обелиск"},
    ["Melee Obelisk_P3"] = {group = "Аллерия [2-я фаза]", name = "Ближний обелиск", text = "Обелиск"},
    ["Melee Obelisk_P5"] = {group = "Аллерия [3-я фаза]", name = "Ближний обелиск", text = "Обелиск"},
    ["Stop Cast"] = {group = "Аллерия [1-я фаза]", name = "Прекратить чтение заклинаний", text = "Прекратить чтение заклинаний"},
}

-- Chimaerus (3306)
L[3306] = {
    ["Debuffs_P1"] = {name = "Дебаффы", text = "Дебаффы"},
    ["Debuffs_P2"] = {name = "Дебаффы", text = "Дебаффы"},
}

-- Belo'ren (3182)
L[3182] = {
    ["Feather Color"] = {name = "Цвет пера"},
    ["Soaks_P1"] = {group = "Бело'рен [1-я фаза]", name = "Поглощения", text = "Поглощения"},
    ["Soaks_P2"] = {group = "Бело'рен [2-я фаза]", name = "Поглощения", text = "Поглощения"},
    ["Color Swap"] = {name = "Смена цвета", text = "СМЕНА ЦВЕТА"},
    ["Next Hit_P2"] = {group = "Бело'рен [2-я фаза]", name = "Следующий удар", text = "Следующий удар"},
    ["Next Hit_P3"] = {group = "Бело'рен [2-я фаза]", name = "Следующий удар", text = "Следующий удар"},
    ["Quills_P1"] = {group = "Бело'рен [1-я фаза]", name = "Перья", text = "Перья"},
    ["Quills_P2"] = {group = "Бело'рен [2-я фаза]", name = "Перья", text = "Перья"},
    ["Gateway_P2"] = {group = "Бело'рен [1-я фаза]", name = "Врата", text = "Врата"},
    ["Gateway_P3"] = {group = "Бело'рен [2-я фаза]", name = "Врата", text = "Врата"},
}

-- Midnight Falls (3183)
L[3183] = {
    ["HC Soaks"] = {group = "Л'ура [3-я фаза]", name = "Поглощения", text = "Поглощения"},
    ["Right Stars"] = {group = "Л'ура [3-я фаза, справа]", name = "Звёзды (справа)", text = "Звёзды"},
    ["Left Memory Game"] = {group = "Л'ура [3-я фаза, слева]", name = "Игра на запоминание (слева)", text = "Игра на запоминание"},
    ["Right Soak-Time"] = {group = "Л'ура [3-я фаза, справа]", name = "Поглощение (справа)", text = "Поглощение"},
    ["Left Stars"] = {group = "Л'ура [3-я фаза, слева]", name = "Звёзды (слева)", text = "Звёзды"},
    ["Lura Tank-Hits_P4"] = {group = "Л'ура [Танки]", name = "Урон по танкам (3-я фаза)", text = "Урон по танку"},
    ["Spread"] = {group = "Л'ура [2-я фаза]", name = "Разойтись", text = "Разойтись"},
    ["Transition Beams"] = {group = "Л'ура [1-я фаза, переходка]", name = "Лучи", text = "Лучи"},
    ["Orbs"] = {group = "Л'ура [2-я фаза]", name = "Сферы", text = "Сферы"},
    ["Soak Cross"] = {group = "Л'ура [2-я фаза, поглощения]", name = "Поглощение (крест)", text = "Поглощение {rt7}"},
    ["Right Soaks"] = {group = "Л'ура [3-я фаза, справа]", name = "Поглощения (справа)", text = "Поглощения"},
    ["MemoryGame"] = {group = "Л'ура [1-я фаза]", name = "Игра на запоминание", text = "Игра на запоминание"},
    ["InterruptDisplay"] = {name = "Отображение прерываний"},
    ["Glaives"] = {group = "Л'ура [1-я фаза]", name = "Глефы", text = "Глефы"},
    ["Interrupts"] = {group = "Л'ура [1-я фаза]", name = "Прерывания", text = "Прерывания"},
    ["Old-Seed-Drop"] = {group = "Л'ура [2-я фаза]", name = "Безусловное выпадение семян", text = "Выпадение семян"},
    ["Right Memory Game"] = {group = "Л'ура [3-я фаза, справа]", name = "Игра на запоминание (справа)", text = "Игра на запоминание"},
    ["Left Soaks"] = {group = "Л'ура [3-я фаза, слева]", name = "Поглощения (слева)", text = "Поглощения"},
    ["CrystalDropTimer"] = {name = "Подобрать кристаллы", text = "ПОДОБРАТЬ КРИСТАЛЛ"},
    ["Beams"] = {group = "Л'ура [1-я фаза]", name = "Лучи", text = "Лучи"},
    ["Galvanize"] = {group = "Л'ура [2-я фаза, поглощения]", name = "Обычное поглощение", text = "Поглощения"},
    ["Blazes"] = {group = "Л'ура [4-я фаза]", name = "Пламя", text = "Пламя"},
    ["P4 Move"] = {group = "Л'ура [4-я фаза]", name = "Двигаться", text = "Двигаться"},
    ["Move"] = {group = "Л'ура [3-я фаза]", name = "Двигаться", text = "Двигаться"},
    ["RunesDisplay"] = {name = "Отображение рун"},
    ["Soak Skull"] = {group = "Л'ура [2-я фаза, поглощения]", name = "Поглощение (череп)", text = "Поглощение {rt8}"},
    ["Seed-Drop"] = {group = "Л'ура [2-я фаза]", name = "Выпадение семян", text = "Выпадение семян"},
    ["Left Soak-Time"] = {group = "Л'ура [3-я фаза, слева]", name = "Поглощение (слева)", text = "Поглощение"},
    ["Lura Taunts_P1"] = {group = "Л'ура [Танки]", name = "Таунт (1-я фаза)", text = "Провокация"},
    ["Lura Taunts_P3"] = {group = "Л'ура [Танки]", name = "Таунт (2-я фаза)", text = "Провокация"},
    ["Full Blaze"] = {group = "Л'ура [1-я фаза, переходка]", name = "Пламя", text = "Пламя"},
    ["Lura Tank-Hits_P1"] = {group = "Л'ура [Танки]", name = "Урон по танку (1-я фаза)", text = "Урон по танку"},
    ["Lura Tank-Hits_P3"] = {group = "Л'ура [Танки]", name = "Урон по танку (2-я фаза)", text = "Урон по танку"},
    ["Soak Star"] = {group = "Л'ура [2-я фаза, поглощения]", name = "Поглощение (звезда)", text = "Поглощение {rt1}"},
    ["Final Slice Stars"] = {group = "Л'ура [3-я фаза]", name = "Звезды финального куска", text = "Звёзды"},
    ["Soak Orange"] = {group = "Л'ура [2-я фаза, поглощения]", name = "Поглощение (круг)", text = "Поглощение {rt2}"},
}

-- Rotmire (3159)
L[3159] = {
    ["BurstingPustules"] = {name = "АоЕ", text = "АоЕ"},
    ["Shrooms"] = {name = "Грибы", text = "Грибы"},
    ["InterruptDisplay"] = {name = "Отображение прерываний"},
    ["Taunts"] = {group = "Гнилотоп [Танки]", name = "Таунт", text = "Провокация"},
    ["Tankhits"] = {group = "Гнилотоп [Танки]", name = "Урон по танкам", text = "Урон по танку"},
    ["Adds"] = {name = "Адды", text = "Адды"},
}

-- ============================================================================
-- MidnightS2
-- ============================================================================
-- Nymrissa Wavecaller (3379)
L[3379] = {
    ["Adds"]          = {group = "Нимрисса", name = "Появление аддов", text = "Адды"},
    ["Waves"]         = {group = "Нимрисса", name = "Волны", text = "Волны"},
    ["Knockback"]     = {group = "Нимрисса", name = "Отбрасывание", text = "Удар"},
    ["ChillingFrost"] = {group = "Нимрисса", name = "Леденящий холод", text = "Дебаффы"},
    ["AbyssalRain"]   = {group = "Нимрисса", name = "Глубинный дождь", text = "АоЕ"},
    ["WaterJet"]      = {group = "Нимрисса", name = "Сильная струя воды", text = "Фронтальный удар"},
    ["WaterFlurry"]   = {group = "Нимрисса", name = "Шквал ледяных клинков", text = "Урон по танку"},
    ["Taunt"]         = {group = "Нимрисса", name = "Таунт", text = "Таунт"},
}

-- Nek'zali the Soulcoiler (3470)
L[3470] = {
    ["RestlessAmani"] = {group = "Нек'зали", name = "Появление аддов", text = "Адды"},
    ["Barrage"] = {group = "Нек'зали", name = "Шквал", text = "Фронтальный удар"},
    ["HungeringPyre"] = {group = "Нек'зали", name = "Алчущий костер", text = "Поглощение"},
    ["Debuffs"] = {group = "Нек'зали", name = "Раздирание сущности", text = "Дебаффы"},
    ["SoulcoilIgnition"] = {group = "Нек'зали", name = "Поджигание плененных душ", text = "АоЕ"},
    ["InvokeMythic"] = {group = "Нек'зали", name = "Воззвание", text = "Прекратить чтение заклинаний"},
    ["Invoke"] = {group = "Нек'зали", name = "Воззвание", text = "Уклонение"},
}

-- Entombed Sentinels (3445)
L[3445] = {
    ["BloodSoakPool"] = {group = "Стражи", name = "Поглощение лужи", text = "Оставить лужу"},
    ["BloodHits"] = {group = "Стражи", name = "Урон по танку (Кровь)", text = "Урон по танку"},
    ["BloodDispels"] = {group = "Стражи", name = "Рассеивания (Кровь)", text = "Рассеивания"},
    ["TransitionDebuffs"] = {group = "Стражи", name = "Дебаффы (переходная фаза)", text = "Игра чисел"},
    ["PoisonHits"] = {group = "Стражи", name = "Урон по танку (яд)", text = "Урон по танку"},
    ["ShiftingProtovenom"] = {group = "Стражи", name = "Изменчивый протояд", text = "Разойтись"},
    ["OrbSpawn"] = {group = "Стражи", name = "Появление сферы", text = "Байт сферы"},
    ["BloodDropPool"] = {group = "Стражи", name = "Оставить лужу (танк)", text = "Оставить лужу"},
    ["PoisonAdd"] = {group = "Стражи", name = "Ядовитый адд", text = "Ядовитый адд"},
    ["BloodSoak"] = {group = "Стражи", name = "Поглощение (Кровь)", text = "Поглощение (Кровь)"},
    ["Radar"] = {group = "Стражи", name = "Радар", text = ""},
}

-- Vashnik the Malignant (3455)
L[3455] = {
    ["Taunts"] = {group = "Вашник", name = "Таунт", text = "Провокация"},
    ["Adds"] = {group = "Вашник", name = "Адды", text = "Адды"},
    ["TankHits"] = {group = "Вашник", name = "Урон по танку", text = "Урон по танку"},
    ["Infection"] = {group = "Вашник", name = "Заражение", text = "Заражение"},
    ["WaveSpread"] = {group = "Вашник", name = "Разойтись от волны", text = "Заранее разойтись"},
    ["Waves"] = {group = "Вашник", name = "Волны", text = "Волны"},
    ["Soaks"] = {group = "Вашник", name = "Поглощения", text = "Поглощения"},
    ["AoE"] = {group = "Вашник", name = "АоЕ", text = "АоЕ"},
}

-- The Lost Explorers (3497)
L[3497] = {
    ["MushroomJump"] = {group = "Способности Торговца Геббо", name = "Прыжок на грибе", text = "Прыжок"},
    ["ShreddingShards"] = {group = "Способности Хранительницы свитков Ику", name = "Урон по танку", text = "Урон по танку"},
    ["Fish-Spawn"] = {group = "Способности Торговца Геббо", name = "Появление рыбы", text = "Появление рыбы"},
    ["FrostfireVolley"] = {group = "Способности Хранительницы свитков Ику", name = "Залп ледяного огня", text = "Дебаффы (залп ледяного огня)"},
    ["ShellSpinScroll"] = {group = "Способности Первого помощника Нама", name = "Крутящийся панцирь - Усиленный Нама", text = "Байт"},
    ["MushroomBait"] = {group = "Способности Торговца Геббо", name = "Байт гриба", text = "Байт"},
    ["BlinkNova"] = {group = "Способности Хранительницы свитков Ику", name = "Скачок-вспышка", text = "Скачок-вспышка"},
    ["ShellSpinTrader"] = {group = "Способности Первого помощника Нама", name = "Крутящийся панцирь - Усиленный Геббо", text = "Байт"},
    ["TimeToThrowNonConditional"] = {group = "Способности Торговца Геббо", name = "Пора бросать рыбу (безусловно)", text = "Время для броска"},
    ["TimeToThrow"] = {group = "Способности Торговца Геббо", name = "Пора бросать рыбу", text = "Время для броска"},
    ["ShellSpinNormal"] = {group = "Способности Первого помощника Нама", name = "Крутящийся панцирь (обычный режим)", text = "Байт"},
    ["ExplosiveSurprise"] = {group = "Способности Торговца Геббо", name = "Дебафф бомбы", text = "Бомба"},
    ["MightyThud"] = {group = "Способности Первого помощника Нама", name = "Поглощения", text = "Поглощения"},
}

-- Sszorak (3420)
L[3420] = {
    ["SetMarkers"] = {group = "Ссзорак", name = "Напоминание о метке", text = "Установить метки"},
    ["DamageAmp"] = {group = "Ссзорак", name = "Усиление урона", text = "Усиление урона"},
    ["Debuffs"] = {group = "Ссзорак", name = "Дебаффы", text = "Дебаффы"},
    ["WindDebuffs"] = {group = "Ссзорак", name = "Дебаффы ветра", text = "Дебаффы ветра"},
    ["TankCombo"] = {group = "Ссзорак", name = "Танковое комбо", text = "Танковое комбо"},
    ["Bait"] = {group = "Ссзорак", name = "Байт", text = "Байт"},
    ["WindsHelper"] = {group = "Ссзорак", name = "Помощник ветров"},
    ["SerpentsFury"] = {group = "Ссзорак", name = "Змеиное неистовство", text = "Собраться"},
    ["VenomousSurgeTargets"] = {group = "Ссзорак", name = "Дебафф цели"},
}

-- The Twin Fangs (3421)
L[3421] = {
    ["Adds"] = {group = "Два Клыка", name = "Адды", text = "Адды"},
    ["Soak"] = {group = "Два Клыка", name = "Поглощение", text = "Поглощение"},
    ["Soak1"] = {group = "Два Клыка", name = "Поглощение 1", text = "Поглощение"},
    ["Soak2"] = {group = "Два Клыка", name = "Поглощение 2", text = "Поглощение"},
    ["Soak3"] = {group = "Два Клыка", name = "Поглощение 3", text = "Поглощение"},
    ["TankSoak"] = {group = "Два Клыка", name = "Поглощение танка", text = "Поглощение"},
    ["PreSpread"] = {group = "Два Клыка", name = "Заранее разойтись", text = "Заранее разойтись"},
    ["WatchSide"] = {group = "Два Клыка", name = "Смотреть по сторонам", text = "Смотреть по сторонам"},
    ["Orbs"] = {group = "Два Клыка", name = "Сферы", text = "Сферы"},
    ["WatchSpawns"] = {group = "Два Клыка", name = "Толчок", text = "Толчок"},
    ["Defensives"] = {group = "Два Клыка", name = "Защитные способности", text = "Защитные способности"},
    ["Knock"] = {group = "Два Клыка", name = "Удар", text = "Удар"},
    ["DebuffOverview"] = {group = "Два Клыка", name = "Обзор Вечного яда", text = "Обзор Вечного яда"},
    ["InterruptWhisperAlert"] = {group = "Два Клыка", name = "Предупреждение о прерывании (шёпот)", text = "Твоё прерывание"},
}

-- The Coiled Altar (3429)
L[3429] = {
    ["P3OrbDeadline"] = {group = "Спиральный алтарь", name = "Горящая сфера (3-я фаза)", text = "Горящая сфера"},
    ["InterruptAdds"] = {group = "Спиральный алтарь", name = "Прерывание аддов (2-я фаза)", text = "Призраки"},
    ["InterruptAssignments"] = {group = "Спиральный алтарь", name = "Назначенные прерываний", text = "Прерывания"},
    ["P2Taunt"] = {group = "Спиральный алтарь", name = "Таунт (2-я фаза)", text = "Провокация"},
    ["P2Frontal"] = {group = "Спиральный алтарь", name = "Фронтальный удар (2-я фаза)", text = "Фронтальный удар"},
    ["P1Soak"] = {group = "Спиральный алтарь", name = "Поглощение (1-я фаза)", text = "Поглощение"},
    ["P2Shield"] = {group = "Спиральный алтарь", name = "Щит (2-я фаза)", text = "Щит"},
    ["DebuffCircle"] = {group = "Спиральный алтарь", name = "Круг сферы/бомбы", text = ""},
    ["EternalNightfallAbsorb"] = {group = "Спиральный алтарь", name = "Поглощение Вечной полночи", text = ""},
    ["MindControls"] = {group = "Спиральный алтарь", name = "Контроль над разумом (2-я фаза)", text = "Контроль над разумом"},
    ["P2Debuffs"] = {group = "Спиральный алтарь", name = "Дебаффы (2-я фаза)", text = "Дебаффы"},
    ["P1Taunt"] = {group = "Спиральный алтарь", name = "Таунт (1-я фаза)", text = "Провокация"},
    ["P1Frontal"] = {group = "Спиральный алтарь", name = "Фронтальный удар (1-я фаза)", text = "Фронтальный удар"},
    ["P1OrbDeadline"] = {group = "Спиральный алтарь", name = "Горящая сфера", text = "Горящая сфера"},
    ["P2_5WrongTarget"] = {group = "Спиральный алтарь", name = "Неверная цель", text = "НЕВЕРНАЯ ЦЕЛЬ"},
    ["P3Frontal"] = {group = "Спиральный алтарь", name = "Фронтальный удар (3-я фаза)", text = "Фронтальный удар"},
    ["P3Soak"] = {group = "Спиральный алтарь", name = "Поглощение (3-я фаза)", text = "Поглощение"},
    ["P3Shield"] = {group = "Спиральный алтарь", name = "Щит (3-я фаза)", text = "Щит"},
    ["P3Debuffs"] = {group = "Спиральный алтарь", name = "Дебаффы (3-я фаза)", text = "Дебаффы"},
    ["P3InterruptAdds"] = {group = "Спиральный алтарь", name = "Прерывания у аддов (3-я фаза)", text = "Призраки"},
    ["P3MindControls"] = {group = "Спиральный алтарь", name = "Контроль над разумом (3-я фаза)", text = "Контроль над разумом"},
    ["P3Taunt"] = {group = "Спиральный алтарь", name = "Таунт (3-я фаза)", text = "Провокация"},
}

-- Ula'tek (3492)
L[3492] = {
    ["HitKnock"]            = {group = "Ула'тек", name = "Гнев матери", text = "Урон + удар"},
    ["Waves"]               = {group = "Ула'тек", name = "Едкие волны", text = "Волны"},
    ["DragOut"]             = {group = "Ula'tek", name = "Перетащить наружу", text = "Перетащить наружу"},
    ["DamageAmpIn"]         = {group = "Ула'тек", name = "Ядовитое сердце", text = "Усиление урона через"},
    ["DamageAmp"]           = {group = "Ула'тек", name = "Ядовитое сердце", text = "Усиление урона"},
    ["PlatformBreak"]       = {group = "Ула'тек", name = "Обвивание добычи", text = "Разрушение платформы"},
    ["Debuffs"]             = {group = "Ула'тек", name = "Змеиный укус", text = "Дебаффы"},
    ["Eggs"]                = {group = "Ула'тек", name = "Яйца", text = "Яйца"},
    ["EggDeadline"]         = {group = "Ула'тек", name = "Горящее яйцо", text = "Горящее яйцо"},
    ["AddSoak"]             = {group = "Ула'тек", name = "Поглощение адда", text = "Поглощение адда"},
    ["Adds"]                = {group = "Ула'тек", name = "Адды (3-я фаза)", text = "Адды"},
    ["BossSpawn"]           = {group = "Ула'тек", name = "Появление босса", text = "Появление босса"},
    ["FirstBreak"]          = {group = "Ула'тек", name = "Первое разрушение", text = "Первое разрушение"},
    ["SecondBreak"]         = {group = "Ула'тек", name = "Второе разрушение", text = "Второе разрушение"},
    ["FirstGate"]           = {group = "Ула'тек", name = "Первые ворота", text = "Ворота"},
    ["SecondGate"]          = {group = "Ула'тек", name = "Вторые ворота", text = "Ворота"},
    ["Sweep"]               = {group = "Ула'тек", name = "Сбивание", text = "Сбивание"},
    ["Soak"]                = {group = "Ула'тек", name = "Поглощение", text = "Поглощение"},
    ["TransitionSoakFirst"] = {group = "Ула'тек", name = "Первое поглощение", text = "Первое поглощение"},
    ["TransitionSoakSecond"] = {group = "Ула'тек", name = "Второе поглощение", text = "Второе поглощение"},
    ["GraspingFangsOverview"] = {group = "Ула'тек", name = "Обзор Хватающих клыков", text = ""},
    ["WrongTarget"] = {group = "Ула'тек", name = "Неверная цель", text = "НЕВЕРНАЯ ЦЕЛЬ"},
    ["WaveDirection"] = {group = "Ула'тек", name = "Отображение направления волны", text = ""},
    ["WaveDirectionPrompt"] = {group = "Ула'тек", name = "Направление волны", text = "Направление"},
    ["InterruptAssignments"] = {group = "Ула'тек", name = "Назначение прерываний", text = "Прерывания"},
    ["TransitionPatternSoaks"] = {group = "Ула'тек", name = "Поглощения на переходной фазе", text = "Поглощение"},
    ["PrePot"] = {group = "Ула'тек", name = "Препот", text = "Препот"},
    ["AutoRelease"] = {group = "Ула'тек", name = "Автоматическое воскрешение", text = "Автоматическое воскрешение"},
}

-- Kith'ix (3513)
L[3513] = {
    ["DarkDevastation"] = {group = "Кит'икс", name = "Темное опустошение", text = "Урон по танку"},
    ["Taunt"]           = {group = "Кит'икс", name = "Taunt", text = "Таунт"},
    ["AoE"]             = {group = "Кит'икс", name = "АоЕ", text = "Взять сферу"},
    ["Darkness"]        = {group = "Кит'икс", name = "Мрак", text = "Мрак"},
    ["Adds"]            = {group = "Кит'икс", name = "Адды", text = "Адды"},
    ["AlertID"]         = {group = "Кит'икс", name = "Название оповещения", text = "Текст оповещения"},
}
