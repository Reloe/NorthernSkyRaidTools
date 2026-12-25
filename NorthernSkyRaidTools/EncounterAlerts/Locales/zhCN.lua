-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

-- Translation by (Sanxy)
local _, NSI = ...

NSI.EncounterAlertLocales = NSI.EncounterAlertLocales or {}
local L = {}
NSI.EncounterAlertLocales["zhCN"] = L

-- MidnightS3: replace AlertID and fill name/text when real alerts are added.
-- L[3549] = { ["AlertID"] = {text = "", name = "", group = "Noctinaxx"} } -- The Gearhold; separate instance, same tier
L[3540] = {
    ["UnboundAzerite"]    = {group = "艾泽巨兽", name = "天际辉光（小怪）", text = "小怪刷新"},
    ["TankHit"]           = {group = "艾泽巨兽", name = "碎骨重击（坦克）", text = "坦克打击"},
    ["Taunt"]             = {group = "艾泽巨兽", name = "嘲讽", text = "嘲讽"},
    ["Pool"]              = {group = "艾泽巨兽", name = "裂地践踏（引诱）", text = "引水"},
    ["AoE"]               = {group = "艾泽巨兽", name = "裂地践踏", text = "全团伤害"},
    ["Debuffs"]           = {group = "艾泽巨兽", name = "撕裂尖刺（点名）", text = "点名放水"},
    ["CrystalSpawn"]      = {group = "艾泽巨兽", name = "晶体投掷（水晶）", text = "水晶刷新"},
    ["CrystalShoot"]      = {group = "艾泽巨兽", name = "晶体投掷（瞄准）", text = "水晶瞄准"},
    -- ["CrystalTargeted"] = {text = "Targeted", name = "Crystalline Sling (Targeted)", group = "Azhemoth"},
    ["CrystallineTremor"] = {group = "艾泽巨兽", name = "晶体震颤", text = "全团伤害"},
    ["Dodge"]             = {group = "艾泽巨兽", name = "晶体回旋", text = "躲避"},
    ["GetSafe"]           = {group = "艾泽巨兽", name = "碎裂坠落", text = "去安全区"},
}
-- Keth'rezar, Oblivion's Grasp (3541)
L[3541] = {
    ["SlamDirection"]  = {group = "湮灭之握凯瑟雷扎尔", name = "猛击方向", text = "左"},
    ["FirstSoak"]      = {group = "湮灭之握凯瑟雷扎尔", name = "深渊领域（1分摊）", text = "1 分摊"},
    ["SecondSoak"]     = {group = "湮灭之握凯瑟雷扎尔", name = "深渊领域（2分摊）", text = "2 分摊"},
    ["FirstTankSoak"]  = {group = "湮灭之握凯瑟雷扎尔", name = "深渊领域（1坦克踩圈）", text = "猛击"},
    ["SecondTankSoak"] = {group = "湮灭之握凯瑟雷扎尔", name = "深渊领域（2坦克踩圈）", text = "猛击"},
    ["AddSpawns"]      = {group = "湮灭之握凯瑟雷扎尔", name = "幻影回响（小怪）", text = "小怪刷新"},
    ["Lines"]          = {group = "湮灭之握凯瑟雷扎尔", name = "幻影湮灭（瞄准）", text = "射线瞄准"},
    ["LinesTargeted"]  = {group = "湮灭之握凯瑟雷扎尔", name = "幻影湮灭（点名）", text = "点名射线"},
    ["TankSoak"]       = {group = "湮灭之握凯瑟雷扎尔", name = "深渊突袭（坦克踩圈）", text = "猛击"},
}
L[3542] = {
    ["Frontal"]        = {group = "熔炉守望者埃库图斯", name = "信念之锤", text = "正面顺劈"},
    ["Taunt"]          = {group = "熔炉守望者埃库图斯", name = "嘲讽", text = "嘲讽"},
    ["Debuffs"]        = {group = "熔炉守望者埃库图斯", name = "泰坦矩阵（点名）", text = "点名放球"},
    ["MatrixTargeted"] = {group = "熔炉守望者埃库图斯", name = "泰坦矩阵（放球）", text = "放球"},
    ["Blades"]         = {group = "熔炉守望者埃库图斯", name = "引力之刃（点名）", text = "点名消球 刃"},
    ["Arrows"]         = {group = "熔炉守望者埃库图斯", name = "列星之箭（点名）", text = "点名消球 箭"},
    ["ArrowsTargeted"] = {group = "熔炉守望者埃库图斯", name = "列星之箭（消球）", text = "连线消球"},
    ["Staff"]          = {group = "熔炉守望者埃库图斯", name = "启明星法杖（点名）", text = "点名消球 法杖"},
    ["StaffTargeted"]  = {group = "熔炉守望者埃库图斯", name = "启明星法杖（消球）", text = "拉圈消球"},
    ["DmgAmp"]         = {group = "熔炉守望者埃库图斯", name = "协议：锻造秩序（易伤）", text = "准备易伤"},
    ["DmgAmpTimer"]    = {group = "熔炉守望者埃库图斯", name = "易伤倒计时", text = "易伤"},
    ["Lines"]          = {group = "熔炉守望者埃库图斯", name = "Containment Field", text = "Lines"},
    ["Soak"]           = {group = "熔炉守望者埃库图斯", name = "Stellar Reordering", text = "Soak"},
    ["LensFlare"]      = {group = "熔炉守望者埃库图斯", name = "眩光", text = "眩光"},
}
L[3543] = {
    ["TankHit"]          = {group = "维希拉斯", name = "虚爪猛击（坦克）", text = "坦克打击"},
    ["Beam"]             = {group = "维希拉斯", name = "欧米伽光束", text = "射线"},
    ["Debuffs"]          = {group = "维希拉斯", name = "不稳定的能量（点名）", text = "点名水晶"},
    ["CannonReady"]      = {group = "维希拉斯", name = "火炮准备就绪！", text = "火炮"},
    ["OracleSpawnRight"] = {group = "维希拉斯", name = "神谕者刷新（右）", text = "神谕者 右"},
    ["OracleSpawnLeft"]  = {group = "维希拉斯", name = "神谕者刷新（左）", text = "神谕者 左"},
}
L[3545] = {
    ["CosmicRip"]                     = {group = "至尊吉美尔鲁斯", name = "寰宇裂伤（分散）", text = "分散"},
    ["GravityPulse"]                  = {group = "至尊吉美尔鲁斯", name = "引力脉冲（推开）", text = "准备推开：%p"},
    ["GravityPulseChannel"]           = {group = "至尊吉美尔鲁斯", name = "引力脉冲引导", text = "推开"},
    ["CosmicRipTransition"]           = {group = "至尊吉美尔鲁斯", name = "寰宇裂伤（转阶段）", text = "分散"},
    ["GravityPulseTransition"]        = {group = "至尊吉美尔鲁斯", name = "引力脉冲（转阶段）", text = "准备推开：%p"},
    ["GravityPulseChannelTransition"] = {group = "至尊吉美尔鲁斯", name = "引力脉冲引导（转阶段）", text = "准备推开：%p"},
    ["AstralCinders"]                 = {group = "至尊吉美尔鲁斯", name = "星界燃烬（驱散）", text = "驱散"},
    ["PsychicSear"]                   = {group = "至尊吉美尔鲁斯", name = "心灵灼烧（分散）", text = "分散"},
    ["GalacticBlast"]                 = {group = "至尊吉美尔鲁斯", name = "星河轰击（坦克）", text = "坦克击退"},
    ["MercurialGemellus"]             = {group = "至尊吉美尔鲁斯", name = "寂静湮灭（打断）", text = "打断"},
    ["Proliferate"]                   = {group = "至尊吉美尔鲁斯", name = "增殖", text = "星座阶段"},
}
L[3544] = {
    ["Riftshred"]              = {group = "神谕者", name = "裂隙撕扯（吸圈）", text = "吸圈"},
    ["DevourSoul"]             = {group = "神谕者", name = "吞噬灵魂（打断）", text = "打断怪刷新"},
    ["RavenousShade"]          = {group = "神谕者", name = "贪食之影（锁定）", text = "锁定怪刷新"},
    ["DarkDischarge"]          = {group = "神谕者", name = "黑暗释能（坦克）", text = "坦克减益"},
    ["Taunt"]                  = {group = "神谕者", name = "嘲讽", text = "嘲讽"},
    ["CalamityForetold"]       = {group = "神谕者", name = "灾厄预兆", text = "转阶段"},
    ["CosmicThreads"]          = {group = "神谕者", name = "宇宙丝线", text = "射线"},
    ["UmbralCollapse"]         = {group = "神谕者", name = "Umbral Collapse", text = "Dispel Debuffs"},
    ["UmbralCollapseTargeted"] = {group = "神谕者", name = "Umbral Collapse (Targeted)", text = "Dispel debuff"},
    ["AtonementStrike"]        = {group = "神谕者", name = "救赎打击", text = "正面挥砍"},
    ["LightsHammer"]           = {group = "神谕者", name = "圣光之锤（点名）", text = "点名放水"},
    ["RallyTheLight"]          = {group = "神谕者", name = "圣光集结（小怪）", text = "小怪刷新"},
    ["FutureMaterialized"]     = {group = "神谕者", name = "未来显化", text = "击杀时限"},
    ["WavesOfAgony"]           = {group = "神谕者", name = "痛苦之波", text = "躲避"},
    ["LonelinessManifest"]     = {group = "神谕者", name = "孤独具现（治疗）", text = "治疗小怪"},
    ["DesolationBeam"]         = {group = "神谕者", name = "荒芜光束", text = "射线"},
    ["MindCrush"]              = {group = "神谕者", name = "Mind Crush", text = "Tank-Hit"},
    ["MindshatterAssault"]     = {group = "神谕者", name = "碎念强袭（分摊）", text = "分摊"},
}
L[3546] = {
    ["DirectiveWhirlwindStart"] = {group = "阿扎达斯的回响 P1", name = "指令：旋风斩（引诱）", text = "引旋风斩"},
    ["Lockdown"]                = {group = "阿扎达斯的回响 P1", name = "封锁", text = "解谜"},
    ["TransitionPuzzle"]        = {group = "阿扎达斯的回响 P1", name = "转阶段解谜", text = "转阶段解谜"},
    ["ForgingStrike"]           = {group = "阿扎达斯的回响 P1", name = "锻造打击（坦克）", text = "坦克击退"},
    ["TauntP2"]                 = {group = "阿扎达斯的回响 P2", name = "嘲讽", text = "嘲讽"},
    ["DeployConstructs"]        = {group = "阿扎达斯的回响 P1", name = "部署构造体（小怪）", text = "小怪刷新"},
    ["CorruptedCustodian"]      = {group = "阿扎达斯的回响 P1", name = "恶意上传（小怪）", text = "小怪刷新"},
    ["DarkLightning"]           = {group = "阿扎达斯的回响 P1", name = "黑暗闪电（点名）", text = "点名闪电"},
    ["EclipsedVerdict"]         = {group = "阿扎达斯的回响 P2", name = "蚀日裁决（坦克）", text = "坦克打击"},
    ["CorruptedMass"]           = {group = "阿扎达斯的回响 P2", name = "腐化团块（吸圈）", text = "吸圈"},
    ["DarkenedCosmos"]          = {group = "阿扎达斯的回响 P2", name = "晦暗星穹（点名）", text = "点名星座"},
    ["DirectiveEradicate"]      = {group = "阿扎达斯的回响 P2", name = "指令：根除", text = "射线"},
    ["WarderEnergy"]            = {group = "阿扎达斯的回响 P1", name = "守卫能量", text = "守卫能量"},
    ["ReverberatingSlams"]      = {group = "阿扎达斯的回响 P1", name = "回荡猛击", text = "猛击"},
}
-- L[3547] = { ["AlertID"] = {text = "", name = "", group = "Xal'atath"} }

-- ============================================================================
-- MidnightS1
-- ============================================================================
-- Imperator Averzian (3176)
L[3176] = {
    ["Soaks"] = {name = "幽影坍缩（分摊）", text = "分摊"},
}

-- Vorasius (3177)
L[3177] = {
    ["Knock"]  = {name = "始源咆哮（击退）", text = "击退"},
    ["Breath"] = {name = "虚空吐息", text = "吐息"},
}

-- Fallen King Salhadaar (3179)
L[3179] = {
    ["Beams"]      = {name = "熵能瓦解", text = "射线"},
    ["Orbs"]       = {name = "虚空融合（宝珠）", text = "宝珠刷新"},
    ["CC Adds"]    = {name = "破碎投影（控制）", text = "控制小怪"},
    ["CC Display"] = {name = "控制显示（姓名板）"},
}

-- Vaelgor & Ezzorak (3178)
L[3178] = {
    ["Spread"]        = {name = "虚空嚎叫（分散）", text = "分散"},
    ["Tether"]        = {name = "虚无光束（锁链）", text = "锁链"},
    ["Breath"]        = {name = "亡者吐息（恐惧）", text = "恐惧吐息"},
    ["HealthDisplay"] = {name = "生命值对比"},
}

-- Lightblinded Vanguard (3180)
L[3180] = {
    ["Sacred Toll"]       = {name = "神圣鸣罪", text = "全团伤害"},
    ["Heal Absorb Ticks"] = {name = "治疗吸收（分段）"},
    ["Peace Aura"]        = {group = "圣骑士光环", name = "平心光环", text = "平心光环"},
    ["Devotion Aura"]     = {group = "圣骑士光环", name = "虔诚光环", text = "虔诚光环"},
    ["Aura of Wrath"]     = {group = "圣骑士光环", name = "愤怒光环", text = "愤怒光环"},
    ["TauntAlerts"]       = {name = "嘲讽提示（姓名板）", text = "嘲讽"},
}

-- Crown of the Cosmos (3181)
L[3181] = {
    ["Stop Cast"]          = {group = "奥蕾莉亚 P1", name = "干扰震荡（断条）", text = "停止施法"},
    ["Ranged Obelisk_P1"]  = {group = "奥蕾莉亚 P1", name = "空虚之握（远程）", text = "方尖碑"},
    ["Ranged Obelisk_P3"]  = {group = "奥蕾莉亚 P2", name = "空虚之握（远程）", text = "方尖碑"},
    ["Ranged Obelisk_P5"]  = {group = "奥蕾莉亚 P3", name = "空虚之握（远程）", text = "方尖碑"},
    ["Melee Obelisk_P1"]   = {group = "奥蕾莉亚 P1", name = "空虚之握（近战）", text = "方尖碑"},
    ["Melee Obelisk_P3"]   = {group = "奥蕾莉亚 P2", name = "空虚之握（近战）", text = "方尖碑"},
    ["Melee Obelisk_P5"]   = {group = "奥蕾莉亚 P3", name = "空虚之握（近战）", text = "方尖碑"},
    ["Bait_P1"]            = {group = "奥蕾莉亚 P1", name = "虚空斥力（引诱）", text = "引水"},
    ["Bait_P3"]            = {group = "奥蕾莉亚 P2", name = "虚空斥力（引诱）", text = "引水"},
    ["Bait_P5"]            = {group = "奥蕾莉亚 P3", name = "虚空斥力（引诱）", text = "引水"},
    ["Arrows"]             = {group = "奥蕾莉亚 P1", name = "银锋箭", text = "银锋箭"},
    ["Explosion_P1"]       = {group = "奥蕾莉亚 P1", name = "爆炸", text = "爆炸"},
    ["Explosion_P3"]       = {group = "奥蕾莉亚 P2", name = "爆炸", text = "爆炸"},
    ["Explosion_P5"]       = {group = "奥蕾莉亚 P3", name = "爆炸", text = "爆炸"},
    ["Boss-Immune"]        = {name = "首领免疫", text = "免疫"},
    ["Tether"]             = {group = "奥蕾莉亚 P3", name = "终末守护（锁链）", text = "锁链"},
}

-- Chimaerus (3306)
L[3306] = {
    ["Debuffs_P1"] = {name = "裂隙疯狂（点名）", text = "点名救人"},
    ["Debuffs_P2"] = {name = "裂隙疯狂（点名）", text = "点名救人"},
}

-- Belo'ren (3182)
L[3182] = {
    ["Feather Color"] = {name = "羽毛颜色"},
    ["Color Swap"]    = {name = "虚光汇流（换色）", text = "颜色交换"},
    ["Gateway_P2"]    = {group = "贝洛朗 P1", name = "传送门", text = "点门"},
    ["Gateway_P3"]    = {group = "贝洛朗 P2", name = "传送门", text = "点门"},
    ["Next Hit_P2"]   = {group = "贝洛朗 P1", name = "爆发倒计时", text = "下次爆发"},
    ["Next Hit_P3"]   = {group = "贝洛朗 P2", name = "爆发倒计时", text = "下次爆发"},
    ["Soaks_P1"]      = {group = "贝洛朗 P1", name = "俯冲（分摊）", text = "分摊"},
    ["Soaks_P2"]      = {group = "贝洛朗 P2", name = "俯冲（分摊）", text = "分摊"},
    ["Quills_P1"]     = {group = "贝洛朗 P1", name = "注能飞羽（挡线）", text = "挡线"},
    ["Quills_P2"]     = {group = "贝洛朗 P2", name = "注能飞羽（挡线）", text = "挡线"},
}

-- Midnight Falls (3183)
L[3183] = {
    ["MemoryGame"]            = {group = "鲁拉 P1", name = "记忆游戏", text = "记忆游戏"},
    ["Glaives"]               = {group = "鲁拉 P1", name = "天穹战刃", text = "战刃"},
    ["Interrupts"]            = {group = "鲁拉 P1", name = "终结棱柱（打断）", text = "打断"},
    ["Beams"]                 = {group = "鲁拉 P1", name = "黑暗类星体", text = "射线"},
    ["Transition Beams"]      = {group = "鲁拉 P1 转阶段", name = "黑暗类星体", text = "射线"},
    ["Lura Tank-Hits_P1"]     = {group = "鲁拉 坦克", name = "P1 天穹之枪（坦克）", text = "坦克打击"},
    ["Lura Tank-Hits_P3"]     = {group = "鲁拉 坦克", name = "P2 天穹之枪（坦克）", text = "坦克打击"},
    ["Lura Tank-Hits_P4"]     = {group = "鲁拉 坦克", name = "P3 天穹之枪（坦克）", text = "坦克打击"},
    ["Lura Taunts_P1"]        = {group = "鲁拉 坦克", name = "P1 嘲讽", text = "嘲讽"},
    ["Lura Taunts_P3"]        = {group = "鲁拉 坦克", name = "P3 嘲讽", text = "嘲讽"},
    ["Full Blaze"]            = {group = "鲁拉 P1 转阶段", name = "星辰裂片（全团）", text = "全团裂片"},
    ["Seed-Drop"]             = {group = "鲁拉 P2", name = "丢下水晶", text = "丢下水晶"},
    ["Old-Seed-Drop"]         = {group = "鲁拉 P2", name = "丢下水晶（无条件）", text = "丢下水晶"},
    ["Galvanize"]             = {group = "鲁拉 P2 分摊", name = "充电（通用分摊）", text = "分摊"},
    ["Soak Star"]             = {group = "鲁拉 P2 分摊", name = "充电（星星分摊）", text = "分摊 {rt1}"},
    ["Soak Orange"]           = {group = "鲁拉 P2 分摊", name = "充电（橙圈分摊）", text = "分摊 {rt2}"},
    ["Soak Skull"]            = {group = "鲁拉 P2 分摊", name = "充电（骷髅分摊）", text = "分摊 {rt8}"},
    ["Soak Cross"]            = {group = "鲁拉 P2 分摊", name = "充电（红叉分摊）", text = "分摊 {rt7}"},
    ["Spread"]                = {group = "鲁拉 P2", name = "临界状态（分散）", text = "分散"},
    ["Orbs"]                  = {group = "鲁拉 P2", name = "核心收割", text = "核心收割"},
    ["HC Soaks"]              = {group = "鲁拉 P3", name = "圣光虹吸（吸圈）", text = "吸圈"},
    ["Move"]                  = {group = "鲁拉 P3", name = "移动", text = "移动"},
    ["Left Memory Game"]      = {group = "鲁拉 P3 左侧", name = "记忆游戏（左侧）", text = "记忆游戏"},
    ["Right Memory Game"]     = {group = "鲁拉 P3 右侧", name = "记忆游戏（右侧）", text = "记忆游戏"},
    ["Left Soaks"]            = {group = "鲁拉 P3 左侧", name = "圣光虹吸（左侧吸圈）", text = "吸圈"},
    ["Right Soaks"]           = {group = "鲁拉 P3 右侧", name = "圣光虹吸（右侧吸圈）", text = "吸圈"},
    ["Left Soak-Time"]        = {group = "鲁拉 P3 左侧", name = "吸圈倒计时（左侧）", text = "吸圈倒计时"},
    ["Right Soak-Time"]       = {group = "鲁拉 P3 右侧", name = "吸圈倒计时（右侧）", text = "吸圈倒计时"},
    ["Left Stars"]            = {group = "鲁拉 P3 左侧", name = "黑暗符文（左侧星座）", text = "星座"},
    ["Right Stars"]           = {group = "鲁拉 P3 右侧", name = "黑暗符文（右侧星座）", text = "星座"},
    ["Final Slice Stars"]     = {group = "鲁拉 P3", name = "黑暗符文（最后星座）", text = "星座"},
    ["Blazes"]                = {group = "鲁拉 P4", name = "星辰裂片", text = "裂片"},
    ["P4 Move"]               = {group = "鲁拉 P4", name = "移动", text = "移动"},
    ["CrystalDropTimer"]      = {name = "拾取水晶倒计时", text = "拾取水晶"},
    ["RunesDisplay"]          = {name = "符文显示"},
    ["InterruptDisplay"]      = {name = "打断显示"},
}

-- Rotmire (3159)
L[3159] = {
    ["Adds"]             = {name = "唤醒真菌（小怪）", text = "小怪刷新"},
    ["Shrooms"]          = {name = "真菌绽放（蘑菇）", text = "蘑菇刷新"},
    ["BurstingPustules"] = {name = "脓包破裂", text = "全团伤害"},
    ["InterruptDisplay"] = {name = "打断显示"},
    ["Taunts"]           = {group = "腐沼 坦克", name = "嘲讽", text = "嘲讽"},
    ["Tankhits"]         = {group = "腐沼 坦克", name = "腐烂之拳（坦克）", text = "坦克打击"},
}

-- ============================================================================
-- MidnightS2
-- ============================================================================
-- Nymrissa Wavecaller (3379)
L[3379] = {
    ["Adds"]          = {group = "尼姆瑞莎", name = "诱人水泡（小怪）", text = "小怪刷新"},
    ["Waves"]         = {group = "尼姆瑞莎", name = "激荡漩涡（观察）", text = "找缺口"},
    ["Knockback"]     = {group = "尼姆瑞莎", name = "嘭！（击退）", text = "击退"},
    ["ChillingFrost"] = {group = "尼姆瑞莎", name = "刺骨寒霜（点名）", text = "点名宝珠"},
    ["AbyssalRain"]   = {group = "尼姆瑞莎", name = "深渊之雨", text = "全团伤害"},
    ["WaterJet"]      = {group = "尼姆瑞莎", name = "水流喷射", text = "正面喷射"},
    ["WaterFlurry"]   = {group = "尼姆瑞莎", name = "冰刃乱舞（坦克）", text = "坦克打击"},
    ["Taunt"]         = {group = "尼姆瑞莎", name = "嘲讽", text = "嘲讽"},
}

-- Nek'zali the Soulcoiler (3470)
L[3470] = {
    ["Barrage"]          = {group = "内克扎莉", name = "附身弹幕", text = "正面弹幕"},
    ["Debuffs"]          = {group = "内克扎莉", name = "精华撕裂（点名）", text = "点名驱散"},
    ["SoulcoilIgnition"] = {group = "内克扎莉", name = "盘魂点燃", text = "全团伤害"},
    ["HungeringPyre"]    = {group = "内克扎莉", name = "噬灭烈焰（分摊）", text = "分摊"},
    ["RestlessAmani"]    = {group = "内克扎莉", name = "无眠的阿曼尼（小怪）", text = "小怪刷新"},
    ["Invoke"]           = {group = "内克扎莉", name = "祈求", text = "躲避"},
    ["InvokeMythic"]     = {group = "内克扎莉", name = "祈求（断条）", text = "停止施法"},
}

-- Entombed Sentinels (3445)
L[3445] = {
    ["PoisonHits"]         = {group = "哨兵", name = "强化猛击（坦克）", text = "坦克打击"},
    ["BloodHits"]          = {group = "哨兵", name = "鲜血毒液注射（坦克）", text = "坦克打击"},
    ["BloodDropPool"]      = {group = "哨兵", name = "鲜血毒液注射（放水）", text = "坦克放水"},
    ["BloodSoak"]          = {group = "哨兵", name = "不稳定的瘴气（分摊）", text = "鲜血分摊"},
    ["BloodSoakPool"]      = {group = "哨兵", name = "不稳定的瘴气（放水）", text = "分摊放水"},
    ["BloodDispels"]       = {group = "哨兵", name = "凋零之血（驱散）", text = "鲜血驱散"},
    ["PoisonAdd"]          = {group = "哨兵", name = "毒液凝块（小怪）", text = "毒液小怪刷新"},
    ["OrbSpawn"]           = {group = "哨兵", name = "剧毒水滴（引诱）", text = "引水滴"},
    ["ShiftingProtovenom"] = {group = "哨兵", name = "变幻的原型毒液（分散）", text = "分散"},
    ["TransitionDebuffs"]  = {group = "哨兵", name = "螺旋毒素（星座）", text = "数字星座"},
    ["Radar"]              = {group = "哨兵", name = "距离监测", text = ""},
}

-- Vashnik the Malignant (3455)
L[3455] = {
    ["TankHits"]   = {group = "瓦什尼克", name = "滴毒之牙（坦克）", text = "坦克打击"},
    ["Taunts"]     = {group = "瓦什尼克", name = "嘲讽", text = "嘲讽"},
    ["Adds"]       = {group = "瓦什尼克", name = "痛饮（小怪）", text = "小怪刷新"},
    ["Infection"]  = {group = "瓦什尼克", name = "适应性感染（点名）", text = "点名感染"},
    ["AoE"]        = {group = "瓦什尼克", name = "恶性催化剂", text = "全团伤害"},
    ["Soaks"]      = {group = "瓦什尼克", name = "催化胆汁（踩圈）", text = "踩圈"},
    ["Waves"]      = {group = "瓦什尼克", name = "瘟疫泡沫", text = "波浪"},
    ["WaveSpread"] = {group = "瓦什尼克", name = "瘟疫泡沫（分散）", text = "预分散"},
}

-- The Lost Explorers (3497)
L[3497] = {
    ["ShreddingShards"]           = {group = "书卷贤者技能", name = "撕裂碎片（坦克）", text = "坦克打击"},
    ["BlinkNova"]                 = {group = "书卷贤者技能", name = "闪现新星（点名）", text = "点名闪现"},
    ["FrostfireVolley"]           = {group = "书卷贤者技能", name = "霜火连射（点名）", text = "点名放圈"},
    ["ShellSpinNormal"]           = {group = "大副技能", name = "旋壳（引诱）", text = "引龟壳"},
    ["ShellSpinScroll"]           = {group = "大副技能", name = "旋壳（书卷强化）", text = "引龟壳"},
    ["ShellSpinTrader"]           = {group = "大副技能", name = "旋壳（商人强化）", text = "引龟壳"},
    ["MightyThud"]                = {group = "大副技能", name = "巨力重击（分摊）", text = "分摊"},
    ["Fish-Spawn"]                = {group = "商人技能", name = "投掷垃圾（抛鱼）", text = "鱼刷新"},
    ["MushroomBait"]              = {group = "商人技能", name = "蘑菇投掷（引诱）", text = "引蘑菇"},
    ["ExplosiveSurprise"]         = {group = "商人技能", name = "爆炸惊喜（点名）", text = "点名炸弹"},
    ["MushroomJump"]              = {group = "商人技能", name = "弹跳蘑菇", text = "踩蘑菇"},
    ["TimeToThrow"]               = {group = "商人技能", name = "喂鱼倒计时", text = "喂鱼"},
    ["TimeToThrowNonConditional"] = {group = "商人技能", name = "喂鱼倒计时（无条件）", text = "喂鱼"},
}

-- Sszorak (3420)
L[3420] = {
    ["TankCombo"]    = {group = "斯索拉克", name = "劫掠（坦克）", text = "坦克连击"},
    ["SetMarkers"]   = {group = "斯索拉克", name = "设置标记提醒", text = "设置标记"},
    ["DamageAmp"]    = {group = "斯索拉克", name = "掘地固守（易伤）", text = "易伤"},
    ["Bait"]         = {group = "斯索拉克", name = "剧毒涌动（引诱）", text = "引水"},
    ["WindDebuffs"]  = {group = "斯索拉克", name = "狂怒侧风（点名）", text = "点名击退"},
    ["Debuffs"]      = {group = "斯索拉克", name = "剧毒涌动（点名）", text = "点名放球"},
    ["SerpentsFury"] = {group = "斯索拉克", name = "毒蛇之怒（集合）", text = "集合"},
    ["WindsHelper"]  = {group = "斯索拉克", name = "呼啸漩涡助手"},
    ["VenomousSurgeTargets"] = {group = "斯索拉克", name = "剧毒涌动目标"},
}

-- The Twin Fangs (3421)
L[3421] = {
    ["Defensives"]  = {group = "双子毒牙", name = "搅动深渊（减伤）", text = "减伤"},
    ["Soak"]        = {group = "双子毒牙", name = "贪婪盛宴（分摊）", text = "分摊"},
    ["Soak1"]       = {group = "双子毒牙", name = "贪婪盛宴（1分摊）", text = "分摊"},
    ["Soak2"]       = {group = "双子毒牙", name = "贪婪盛宴（2分摊）", text = "分摊"},
    ["Soak3"]       = {group = "双子毒牙", name = "贪婪盛宴（3分摊）", text = "分摊"},
    ["PreSpread"]   = {group = "双子毒牙", name = "盘卷脓液（分散）", text = "预分散"},
    ["WatchSide"]   = {group = "双子毒牙", name = "邪恶洪流（观察）", text = "看方向"},
    ["Adds"]        = {group = "双子毒牙", name = "剧毒涌现（小怪）", text = "小怪刷新"},
    ["Orbs"]        = {group = "双子毒牙", name = "腐蚀洪流（吃球）", text = "吃球"},
    ["TankSoak"]    = {group = "双子毒牙", name = "碎石击（坦克踩圈）", text = "踩圈"},
    ["WatchSpawns"] = {group = "双子毒牙", name = "碎石击（推开）", text = "推开"},
    ["Knock"]       = {group = "双子毒牙", name = "腐蚀洪流（击退）", text = "击退"},
    ["DebuffOverview"] = {group = "双子毒牙", name = "永恒毒液总览", text = "永恒毒液总览"},
    ["InterruptWhisperAlert"] = {group = "双子毒牙", name = "打断密语提醒", text = "打断"},
}

-- The Coiled Altar (3429)
L[3429] = {
    ["P1Frontal"]       = {group = "盘卷祭坛", name = "P1 撕裂", text = "正面顺劈"},
    ["P1OrbDeadline"]   = {group = "盘卷祭坛", name = "P1 搬球时限", text = "搬球时限"},
    ["P1Taunt"]         = {group = "盘卷祭坛", name = "P1 嘲讽", text = "嘲讽"},
    ["P1Soak"]          = {group = "盘卷祭坛", name = "P1 处斩（分摊）", text = "分摊"},
    ["MindControls"]    = {group = "盘卷祭坛", name = "P2 恐惧行军（心控）", text = "心控"},
    ["P2Frontal"]       = {group = "盘卷祭坛", name = "P2 灵魂撕裂", text = "正面顺劈"},
    ["P2Taunt"]         = {group = "盘卷祭坛", name = "P2 嘲讽", text = "嘲讽"},
    ["P2Debuffs"]       = {group = "盘卷祭坛", name = "P2 幽暗炸弹（点名）", text = "点名炸弹"},
    ["P2Shield"]        = {group = "盘卷祭坛", name = "P2 永恒夜幕（破盾）", text = "破盾"},
    ["DebuffCircle"]    = {group = "盘卷祭坛", name = "球/炸弹倒计时（环）", text = ""},
    ["EternalNightfallAbsorb"] = {group = "盘卷祭坛", name = "永恒夜幕吸收盾", text = ""},
    ["InterruptAdds"]          = {group = "盘卷祭坛", name = "P2 恐惧哀嚎（打断）", text = "打断怪刷新"},
    ["InterruptAssignments"]   = {group = "盘卷祭坛", name = "打断分配", text = "打断"},
    ["P3OrbDeadline"]   = {group = "盘卷祭坛", name = "P3 搬球时限", text = "搬球时限"},
    ["P2_5WrongTarget"] = {group = "盘卷祭坛", name = "易伤目标错误", text = "目标错误"},
    ["P3Frontal"]       = {group = "盘卷祭坛", name = "P3 凋零撕裂", text = "正面顺劈"},
    ["P3Soak"]          = {group = "盘卷祭坛", name = "P3 冷酷处斩（分摊）", text = "分摊"},
    ["P3Shield"]        = {group = "盘卷祭坛", name = "P3 永恒夜幕（破盾）", text = "破盾"},
    ["P3Debuffs"]       = {group = "盘卷祭坛", name = "P3 幽暗炸弹（点名）", text = "点名炸弹"},
    ["P3InterruptAdds"] = {group = "盘卷祭坛", name = "P3 恐惧哀嚎（打断）", text = "打断怪刷新"},
    ["P3MindControls"]  = {group = "盘卷祭坛", name = "P3 恐惧行军（心控）", text = "心控"},
    ["P3Taunt"]         = {group = "盘卷祭坛", name = "P3 嘲讽", text = "嘲讽"},
}

-- Ula'tek (3492)
L[3492] = {
    ["HitKnock"]            = {group = "乌拉特克", name = "蛇母之怒（坦克）", text = "坦克击退"},
    ["Waves"]               = {group = "乌拉特克", name = "腐蚀浪潮", text = "波浪"},
    ["DragOut"]             = {group = "乌拉特克", name = "拉出守卫", text = "拉出守卫"},
    ["DamageAmpIn"]         = {group = "乌拉特克", name = "被缚之怒（易伤）", text = "准备易伤"},
    ["DamageAmp"]           = {group = "乌拉特克", name = "易伤倒计时", text = "易伤"},
    ["PlatformBreak"]       = {group = "乌拉特克", name = "盘绕猎物（场地）", text = "摧毁平台"},
    ["Debuffs"]             = {group = "乌拉特克", name = "毒蛇之咬（点名）", text = "点名吸圈"},
    ["Eggs"]                = {group = "乌拉特克", name = "毒蛇呼唤（蛋）", text = "蛋刷新"},
    ["EggDeadline"]         = {group = "乌拉特克", name = "搬蛋时限", text = "搬蛋时限"},
    ["AddSoak"]             = {group = "乌拉特克", name = "溃烂爆发（进圈）", text = "大怪进圈"},
    ["Adds"]                = {group = "乌拉特克", name = "毒蛇呼唤（小怪）", text = "小怪刷新"},
    ["BossSpawn"]           = {group = "乌拉特克", name = "首领刷新", text = "首领刷新"},
    ["FirstBreak"]          = {group = "乌拉特克", name = "攫取毒牙（1拉断）", text = "1 拉断"},
    ["SecondBreak"]         = {group = "乌拉特克", name = "攫取毒牙（2拉断）", text = "2 拉断"},
    ["FirstGate"]           = {group = "乌拉特克", name = "1传送门", text = "点门"},
    ["SecondGate"]          = {group = "乌拉特克", name = "2传送门", text = "点门"},
    ["Sweep"]               = {group = "乌拉特克", name = "恶臭痛击", text = "范围横扫"},
    ["Soak"]                = {group = "乌拉特克", name = "幽魂盘卷（分摊）", text = "分摊"},
    ["TransitionSoakFirst"]   = {group = "乌拉特克", name = "幽魂盘卷（1分摊）", text = "1 分摊"},
    ["TransitionSoakSecond"]  = {group = "乌拉特克", name = "幽魂盘卷（2分摊）", text = "2 分摊"},
    ["GraspingFangsOverview"] = {group = "乌拉特克", name = "攫取毒牙总览", text = ""},
    ["WrongTarget"]           = {group = "乌拉特克", name = "易伤目标错误", text = "目标错误"},
    ["WaveDirection"]         = {group = "乌拉特克", name = "躲波方向显示", text = ""},
    ["WaveDirectionPrompt"]   = {group = "乌拉特克", name = "躲波方向点宏提醒", text = "点击方向宏"},
    ["InterruptAssignments"]  = {group = "乌拉特克", name = "打断分配", text = "打断"},
    ["TransitionPatternSoaks"] = {group = "乌拉特克", name = "转阶段分摊", text = "分摊"},
    ["PrePot"]      = {group = "乌拉特克", name = "预先喝药", text = "预先喝药"},
    ["AutoRelease"] = {group = "乌拉特克", name = "自动释放", text = "自动释放"},
}

-- Kith'ix (3513)
L[3513] = {
    ["DarkDevastation"] = {group = "基希克斯", name = "黑暗毁灭（坦克）", text = "坦克打击"},
    ["Taunt"]           = {group = "基希克斯", name = "嘲讽", text = "嘲讽"},
    ["AoE"]             = {group = "基希克斯", name = "熄灭（吃球）", text = "吃球"},
    ["Darkness"]        = {group = "基希克斯", name = "窒息黑暗", text = "窒息黑暗"},
    ["Adds"]            = {group = "基希克斯", name = "虚空虫群（小怪）", text = "小怪刷新"},
}
