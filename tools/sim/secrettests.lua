-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local function rejects(capability, fn, ...)
    local ok, message = pcall(fn, ...)
    assert(not ok and message:find("requires "..capability, 1, true), message or "expected "..capability.." check")
end

local function preview(sim, key)
    local alert = sim.nsi:GetEncounterAlertsForDifficulty(sim.options.encounter, 16)[key]
    assert(sim.env.loadstring(alert.Preview))()(sim.nsi)
end

return function(test, new)
    test("Player ratings use secret formatting, preserve preview and only resize after layout changes", function()
        local s = new{encounter=3540, defaults=false}
        local n, env = s.nsi, s.env
        env.CR_CRIT_MELEE, env.CR_HASTE_MELEE, env.CR_MASTERY = 1, 2, 3
        local rating, reads = 500, 0
        function env.GetCombatRating(index)
            reads = reads + 1
            if index == 1 then return env.secretwrapwithcaps(env.Enum.SecretCapability.Format, rating) end
            if index == 3 then return 300 end
        end
        env.NSRT.PlayerStatsDisplay = {enabled=true, FontSize=14, TextFont="Expressway"}
        assert(loadfile("NorthernSkyRaidTools/PlayerStatsDisplay.lua", "t", env))("NorthernSkyRaidTools", n)
        n:InitPlayerStatsDisplay()
        local frame = n.NSRTFrame.PlayerStatsDisplay
        assert(s:matchesSecret(frame.text.text, "C: 500\nH: 0\nM: 300") and frame:GetHeight() == 42)
        local layouts = 0
        function frame:SetPoint() layouts = layouts + 1 end
        rating = 611
        s:emit("COMBAT_RATING_UPDATE")
        assert(s:matchesSecret(frame.text.text, "C: 611\nH: 0\nM: 300") and layouts == 0)
        n:SetPlayerStatsPreview(true)
        s:emit("COMBAT_RATING_UPDATE")
        assert(frame.text.text == "C: 1234\nH: 987\nM: 2500" and reads == 6)
        env.NSRT.PlayerStatsDisplay.Stats.Haste = false
        n:SetPlayerStatsPreview(false)
        assert(s:matchesSecret(frame.text.text, "C: 611\nM: 300") and frame:GetHeight() == 28)
        env.NSRT.PlayerStatsDisplay.enabled = false
        n:InitPlayerStatsDisplay()
        s:emit("COMBAT_RATING_UPDATE")
        assert(not frame:IsShown() and reads == 8)
    end)

    test("Player Stats follows profile switches, copies, creation and deletion without a reload", function()
        local s = new{encounter=3540, defaults=false}
        local n, env = s.nsi, s.env
        env.CR_CRIT_MELEE, env.CR_HASTE_MELEE, env.CR_MASTERY = 1, 2, 3
        local rating = 500
        function env.GetCombatRating() return env.secretwrapwithcaps(env.Enum.SecretCapability.Format, rating) end
        assert(loadfile("NorthernSkyRaidTools/Profiles.lua", "t", env))("NorthernSkyRaidTools", n)
        assert(loadfile("NorthernSkyRaidTools/PlayerStatsDisplay.lua", "t", env))("NorthernSkyRaidTools", n)
        local function ignore() end
        n.GetDefaultAuraTrackingSettings, n.RunProfileMigrations = ignore, ignore
        n.ApplyDefaultPaceComparisonData, n.UpdateGameSoundMute = ignore, ignore
        n.RestorePersonalReminder, n.Print = ignore, ignore
        function n:GetProfileKey() return "Test-Realm" end
        local bound
        function n:RefreshAuraTrackingUI() bound = env.NSRT.PlayerStatsDisplay end
        local function listening()
            for _, frame in ipairs(s.frames) do
                if frame:IsEventRegistered("COMBAT_RATING_UPDATE") then return true end
            end
            return false
        end
        n:LoadMyProfile()
        assert(not bound and not listening())
        n:InitPlayerStatsDisplay()
        env.NSRT.Profiles.Crit = {PlayerStatsDisplay={enabled=true, Stats={Haste=false, Mastery=false}}}
        env.NSRT.Profiles.Haste = {PlayerStatsDisplay={enabled=true, Stats={Crit=false, Mastery=false}}}
        n:LoadProfile("Crit")
        local frame = n.NSRTFrame.PlayerStatsDisplay
        assert(frame:IsShown() and listening() and s:matchesSecret(frame.text.text, "C: 500"))
        n:LoadProfile("Haste")
        assert(bound == env.NSRT.PlayerStatsDisplay and s:matchesSecret(frame.text.text, "H: 500"))
        rating = 620
        s:emit("COMBAT_RATING_UPDATE")
        assert(s:matchesSecret(frame.text.text, "H: 620"))
        n:SetPlayerStatsPreview(true)
        n:LoadProfile("default")
        assert(not n.IsPlayerStatsPreview and not frame:IsShown() and not listening())
        n:LoadProfile("Crit")
        n:CreateProfile("Fresh")
        assert(not frame:IsShown() and not listening())
        n:CopyFromProfile("Haste")
        assert(frame:IsShown() and listening() and s:matchesSecret(frame.text.text, "H: 620"))
        n:DeleteProfile("Fresh")
        assert(env.NSRT.CurrentProfile == "default" and not frame:IsShown() and not listening())
    end)

    test("12.2 secret capabilities restrict arguments, preserve existing secrets and qualify curve colors", function()
        local sim = new{encounter=3546}
        local env = sim.env
        local caps = env.Enum.SecretCapability
        local frame = env.CreateFrame("StatusBar")
        sim:unit("boss1", {health=3500, maxHealth=5000})
        local health = env.UnitHealth("boss1")
        assert(env.hasallsecretcaps(health, caps.Scalar | caps.Format))
        assert(sim:matchesSecret(env.UnitHealthPercent("boss1", true, env.CurveConstants.ScaleTo100), 70))
        frame:SetValue(health)
        rejects("Color", frame.SetAlpha, frame, health)
        local number, text, flag = env.secretwrapwithcaps(caps.Scalar | caps.Format | caps.Toggle, 0.75, "test", true)
        assert(env.hasallsecretcaps(number, caps.Scalar | caps.Format))
        assert(not env.hasanysecretcaps(number, caps.Toggle | caps.Color))
        assert(env.hasallsecretcaps(text, caps.Format) and not env.hasanysecretcaps(text, caps.Scalar))
        frame:SetValue(number)
        frame:SetDrawSwipe(flag)
        frame:SetAlphaFromBoolean(flag, 1, 0)
        rejects("Toggle", frame.SetDrawSwipe, frame, number)
        rejects("Toggle", frame.SetDrawBling, frame, number)
        rejects("Color", frame.SetSwipeColor, frame, number, 0, 0, 1)
        rejects("Color", frame.SetAlphaFromBoolean, frame, flag, number, 0)
        rejects("Color", frame.SetTextColor, frame, 1, 1, 1, env.secretwrap(1))
        local opaque = env.secretwrap(123)
        assert(rawequal(opaque, env.secretwrapwithcaps(caps.Scalar, opaque)))
        rejects("Scalar", frame.SetValue, frame, opaque)
        rejects("Scalar", frame.SetMinMaxValues, frame, 0, text)
        rejects("Index", frame.SetSpriteSheetCell, frame, number, 32, 8)
        rejects("public dimensions", frame.SetSpriteSheetCell, frame, 1, number, 8)
        frame:SetSpriteSheetCell(env.secretwrapwithcaps(caps.Index, 1), 32, 8)
        rejects("Asset", frame.SetTexture, frame, opaque)
        frame:SetTexture(env.C_Spell.GetSpellTexture(opaque))
        local scaled = env.CurveConstants.ScaleTo100:Evaluate(env.secretwrapwithcaps(caps.Scalar, 0.5))
        assert(sim:matchesSecret(scaled, 50) and not env.hasanysecretcaps(scaled, caps.Format))
        rejects("Format", env.AbbreviateNumbers, scaled)
        local curve = env.C_CurveUtil.CreateColorCurve()
        curve:AddPoint(0, env.CreateColor(1, 1, 1, 0))
        rejects("Scalar", curve.Evaluate, curve, opaque)
        frame:SetTextColor(curve:Evaluate(number):GetRGBA())
        assert(env.hasallsecretcaps(frame.color[4], caps.Color))
        rejects("Scalar", frame.SetValue, frame, frame.color[4])
    end)

    test("Warder Energy uses the same restricted color thresholds in town and in combat", function()
        local sim = new{encounter=3546, role="TANK"}
        local n, env = sim.nsi, sim.env
        local samples = {0, 19, 20, 50, 80, 81, 100, 0}
        local function check(energy)
            local frame = n.ArchaedasWarderEnergyFrame
            assert(frame:IsShown())
            local white = energy >= 20 and energy <= 80
            assert(sim:matchesSecret(frame.Label.text, "Warder Energy: "..energy))
            assert(#frame.Label.color == 4)
            for channel, component in ipairs(frame.Label.color) do
                assert(env.hasallsecretcaps(component, env.Enum.SecretCapability.Color))
                assert(sim:matchesSecret(component, (channel == 1 or channel == 4 or white) and 1 or 0))
            end
        end
        preview(sim, "WarderEnergy")
        for index, value in ipairs(samples) do
            sim:advance(index-1)
            check(value)
        end
        preview(sim, "WarderEnergy")
        sim:advance(9)
        assert(not n.ArchaedasWarderEnergyFrame:IsShown() and not n.ArchaedasWarderEnergyPreviewTicker)
        sim:unit("boss2", {exists=true, power=50})
        sim:start()
        check(50)
        for index, value in ipairs(samples) do
            sim:unit("boss2", {power=value})
            sim:emit("UNIT_POWER_UPDATE", "boss2", "ENERGY")
            check(value)
        end
        sim:stop(false)
        assert(not n.ArchaedasWarderEnergyFrame:IsShown())
    end)

    test("Pace Comparison uses a single label and one secret health sample per boss", function()
        local sim = new{encounter=3429}
        local n, env = sim.nsi, sim.env
        local display = {RefreshInterval=1, FontSize=20, LineSpacing=3,
            AheadColor={0,1,0}, CloseBehindColor={1,1,0}, BehindColor={1,0.5,0}, FarBehindColor={1,0,0}}
        env.NSRT.PaceComparison = {Display=display, Bosses={[3429]={enabled=true, thresholds={
            {unit="boss1", phase=1, time=0, expected=80}, {unit="boss1", phase=1, time=10, expected=75},
        }}}}
        n.ValidateFontPath = function() return "font" end
        n.PaceComparisonDefaults[3429].maxHealth.boss1 = 200000000
        local health, reads = env.UnitHealthPercent, 0
        env.UnitHealthPercent = function(...)
            reads = reads + 1
            return health(...)
        end
        sim:unit("boss1", {health=785, maxHealth=1000})
        n.PhaseSwapTime = 0
        n:StartPaceComparison(3429,16)
        local line = n.PaceComparisonFrame.lines[1]
        assert(reads == 1 and not line.Deltas and sim:matchesSecret(line.Delta.text, "-1.5%"))
        sim:advance(3)
        assert(reads == 4 and sim:matchesSecret(line.Delta.text, "0.0%"))
        sim:advance(10)
        local function check(percent, text, key)
            sim:unit("boss1", {health=percent, maxHealth=100})
            local before = reads
            n:RefreshPaceComparisonDisplay()
            assert(reads == before + 1 and sim:matchesSecret(line.Delta.text, text), text)
            for channel, component in ipairs(display[key]) do
                assert(sim:matchesSecret(line.Delta.color[channel], component), key)
            end
        end
        check(74.76, "-0.2%", "AheadColor")
        check(74.97, "0.0%", "CloseBehindColor")
        check(75.52, "+0.5%", "CloseBehindColor")
        check(76, "+1.0%", "BehindColor")
        check(76.8, "+1.8%", "FarBehindColor")
        display.AheadColor = {0.25, 0.75, 1}
        n:RefreshPaceComparisonColorCache()
        check(74.88, "-0.1%", "AheadColor")
        check(0, "-75.0%", "AheadColor")
        check(100, "+25.0%", "FarBehindColor")
        display.Mode = "Health"
        check(74.88, "-240.0K", "AheadColor")
        check(75, "0", "CloseBehindColor")
        check(75.0002, "+400", "CloseBehindColor")
        local maxima = n.PaceComparisonState.maxHealth
        maxima.boss1 = 3999800
        check(50, "-1.0M", "AheadColor")
        check(100, "+1.0M", "FarBehindColor")
        maxima.boss1 = 200000000
        display.Mode = "Both"
        check(77, "+4.0M (+2.0%)", "FarBehindColor")
        check(70, "-10.0M (-5.0%)", "AheadColor")
        check(75.02, "+40.0K (0.0%)", "CloseBehindColor")
        maxima.boss1 = 10000000000
        check(90, "+1.5B (+15.0%)", "FarBehindColor")
        check(60, "-1.5B (-15.0%)", "AheadColor")
        maxima.boss1 = 0
        check(60, "-15.0%", "AheadColor")
        display.Mode = "Health"
        maxima.boss1 = nil
        check(85, "+10.0%", "FarBehindColor")
        n.PaceComparisonState.samples.boss1.expected = 0
        check(100, "+100.0%", "FarBehindColor")
        n.PaceComparisonState.samples.boss1.expected = 100
        check(0, "-100.0%", "AheadColor")
        display.Mode = "Both"
        n:StopPaceComparison()
        assert(not n.PaceComparisonTicker and not n.PaceComparisonFrame:IsShown())
    end)

    test("Pace preview uses secret health, text and colors in every display mode", function()
        local sim = new{encounter=3429}
        local n, env = sim.nsi, sim.env
        local display = {FontSize=20, LineSpacing=3, Mode="Both",
            AheadColor={0,1,0}, CloseBehindColor={1,1,0}, BehindColor={1,0.5,0}, FarBehindColor={1,0,0}}
        env.NSRT.PaceComparison = {Display=display}
        n.ValidateFontPath = function() return "font" end
        sim:unit("boss1", {exists=false})
        n:PreviewPaceComparison()
        local lines = n.PaceComparisonFrame.lines
        local caps = env.Enum.SecretCapability
        for index, unit in ipairs({"boss1","boss2"}) do
            local health = n.PaceComparisonState.samples[unit].previewHealth
            assert(env.hasallsecretcaps(health, caps.Scalar | caps.Format))
            assert(sim:matchesSecret(health, index == 1 and 0.785 or 0.66))
        end
        for mode, texts in pairs({
            Percentage={"-1.5%", "+1.0%"},
            Health={"-3.0M", "+500.0K"},
            Both={"-3.0M (-1.5%)", "+500.0K (+1.0%)"},
        }) do
            display.Mode = mode
            n:RefreshPaceComparisonDisplay()
            for index, text in ipairs(texts) do
                local delta = lines[index].Delta
                assert(sim:matchesSecret(delta.text, text), mode)
                local color = index == 1 and display.AheadColor or display.BehindColor
                for channel = 1, 4 do
                    assert(env.hasallsecretcaps(delta.color[channel], caps.Color))
                    assert(sim:matchesSecret(delta.color[channel], color[channel] or 1))
                end
            end
        end
        display.Mode = "Percentage"
        sim:unit("boss1", {exists=true, health=84, maxHealth=100})
        n:RefreshPaceComparisonDisplay()
        assert(sim:matchesSecret(lines[1].Delta.text, "+4.0%"))
        sim:unit("boss1", {exists=false})
        n:RefreshPaceComparisonDisplay()
        assert(sim:matchesSecret(lines[1].Delta.text, "-1.5%"))
        n:SchedulePaceComparisonPhase(1,3429)
        assert(not n.PaceComparisonTicker)
        n:PreviewPaceComparison()
        assert(not n.PaceComparisonState and not n.PaceComparisonFrame:IsShown())
    end)

    test("Pace interpolates from full health at pull per unit unless a starting target exists", function()
        local sim = new{encounter=3540}
        local n, env = sim.nsi, sim.env
        local thresholds = {
            {unit="boss1", phase=1, time=10, expected=80},
            {unit="boss2", phase=1, time=0, expected=70},
            {unit="boss2", phase=1, time=10, expected=60},
            {unit="boss1", phase=2, time=10, expected=40},
        }
        env.NSRT.PaceComparison = {Bosses={[3540]={enabled=true, thresholds=thresholds}},
            Display={RefreshInterval=1, FontSize=20, LineSpacing=3, AheadColor={0,1,0},
                CloseBehindColor={1,1,0}, BehindColor={1,0.5,0}, FarBehindColor={1,0,0}}}
        n.ValidateFontPath = function() return "font" end
        sim:unit("boss1", {exists=true, health=90, maxHealth=100})
        sim:unit("boss2", {exists=true, health=70, maxHealth=100})
        n.PhaseSwapTime = 0
        n:StartPaceComparison(3540,16)
        local lines = n.PaceComparisonFrame.lines
        assert(sim:matchesSecret(lines[1].Delta.text, "-10.0%"))
        assert(sim:matchesSecret(lines[2].Delta.text, "0.0%"))
        sim:advance(5)
        assert(sim:matchesSecret(lines[1].Delta.text, "0.0%"))
        assert(sim:matchesSecret(lines[2].Delta.text, "+5.0%"))
        sim:advance(10)
        assert(sim:matchesSecret(lines[1].Delta.text, "+10.0%"))
        n.PhaseSwapTime = 10
        n:SchedulePaceComparisonPhase(2,3540)
        assert(sim:matchesSecret(lines[1].Delta.text, "+50.0%"))
        assert(#thresholds == 4 and #n.PaceComparisonState.thresholds == 4)
        n:StopPaceComparison()
    end)

    test("Coiled Altar pace uses the revived bosses' health pools from phase 2.5", function()
        local sim = new{encounter=3429}
        local n, env = sim.nsi, sim.env
        env.NSRT.PaceComparison = {Display={Mode="Health", RefreshInterval=1, FontSize=20, LineSpacing=3,
            AheadColor={0,1,0}, CloseBehindColor={1,1,0}, BehindColor={1,0.5,0}, FarBehindColor={1,0,0}}}
        n.ValidateFontPath = function() return "font" end
        n:ApplyDefaultPaceComparisonData()
        n:GetPaceComparisonBossSettings(3429).enabled = true
        sim:unit("boss1", {exists=true, health=90, maxHealth=100})
        sim:unit("boss2", {exists=true, health=90, maxHealth=100})
        n:StartPaceComparison(3429,16)
        local lines = n.PaceComparisonFrame.lines
        assert(sim:matchesSecret(lines[1].Delta.text, "-45.1M"))
        n:SchedulePaceComparisonPhase(2,3429)
        assert(sim:matchesSecret(lines[1].Delta.text, "-31.6M"))
        sim:unit("boss1", {health=10})
        n:SchedulePaceComparisonPhase(2.5,3429)
        assert(sim:matchesSecret(lines[1].Delta.text, "+115.4M"))
        sim:unit("boss1", {health=40.7})
        sim:unit("boss2", {health=79.7})
        n:SchedulePaceComparisonPhase(3,3429)
        assert(sim:matchesSecret(lines[1].Delta.text, "+115.4M"))
        assert(sim:matchesSecret(lines[2].Delta.text, "+37.6M"))
        n:StopPaceComparison()
    end)

    test("Season 3 pace accepts user targets independently of boss health data", function()
        local sim = new{encounter=3540}
        local n, env = sim.nsi, sim.env
        local defaults = n.PaceComparisonDefaults[3540]
        assert(#defaults.thresholds == 0)
        defaults.maxHealth = {boss1=200000000, boss2=100000000}
        env.NSRT.PaceComparison = {Display={Mode="Both", RefreshInterval=1, FontSize=20, LineSpacing=3,
            AheadColor={0,1,0}, CloseBehindColor={1,1,0}, BehindColor={1,0.5,0}, FarBehindColor={1,0,0}}}
        n.ValidateFontPath = function() return "font" end
        n:ApplyDefaultPaceComparisonData()
        n:GetPaceComparisonBossSettings(3540).enabled = true
        n:StartPaceComparison(3540,16)
        assert(not n.PaceComparisonActive)
        for index, unit in ipairs({"boss1","boss2"}) do
            n:AddPaceComparisonThreshold(3540,{unit=unit,expected=60})
            sim:unit(unit, {exists=true, health=62, maxHealth=100})
        end
        n:ApplyDefaultPaceComparisonData()
        n:StartPaceComparison(3540,16)
        local lines = n.PaceComparisonFrame.lines
        assert(sim:matchesSecret(lines[1].Delta.text, "+4.0M (+2.0%)"))
        assert(sim:matchesSecret(lines[2].Delta.text, "+2.0M (+2.0%)"))
        sim:unit("boss1", {exists=false})
        n:RefreshPaceComparisonDisplay()
        assert(sim:matchesSecret(lines[1].Delta.text, "+2.0M (+2.0%)") and not lines[2]:IsShown())
        assert(lines[1].Label.text == "")
        n:SchedulePaceComparisonPhase(2,3540)
        assert(not n.PaceComparisonTicker and not n.PaceComparisonFrame:IsShown())
        sim:unit("boss2", {exists=false})
        n:SchedulePaceComparisonPhase(1,3540)
        assert(n.PaceComparisonTicker and not n.PaceComparisonFrame:IsShown())
        sim:unit("boss1", {exists=true})
        sim:unit("boss2", {exists=true})
        sim:advance(1)
        assert(n.PaceComparisonFrame:IsShown() and lines[2]:IsShown())
        assert(lines[1].Label.text == "boss1:" and lines[2].Label.text == "boss2:")
        n:StopPaceComparison()
        n:ResetPaceComparisonBoss(3540)
        assert(#n:GetPaceComparisonBossSettings(3540).thresholds == 0)
    end)

    test("Eternal Nightfall previews and live shields accept tagged absorbs", function()
        local sim = new{encounter=3429, difficulty=15}
        local n, env = sim.nsi, sim.env
        preview(sim, "EternalNightfallAbsorb")
        local frame = n.CoiledAltarEternalNightfallFrame
        assert(frame:IsShown() and sim:matchesSecret(frame.high, 5200000))
        local caps = env.Enum.SecretCapability
        assert(env.hasallsecretcaps(frame.value, caps.Scalar | caps.Format))
        assert(env.hasallsecretcaps(env.UnitGetTotalAbsorbs("player"), caps.Scalar | caps.Format))
        sim:advance(8.5)
        frame:OnUpdate()
        assert(sim:matchesSecret(frame.value, 2470000) and frame.AbsorbText.text == "Restricted")
        sim:advance(17)
        frame:OnUpdate()
        assert(not frame:IsShown())
        preview(sim, "EternalNightfallAbsorb")
        assert(not n.CoiledAltarEternalNightfallPreview)
        sim:unit("boss2", {exists=true, absorbs=900000})
        sim:start()
        sim:advance(117)
        sim:timeline(101, 70)
        sim:advance(187)
        sim:emit("UNIT_SPELLCAST_START", "boss2")
        sim:emit("UNIT_ABSORB_AMOUNT_CHANGED", "boss2")
        assert(frame:IsShown() and sim:matchesSecret(frame.high, 900000))
        sim:unit("boss2", {absorbs=600000})
        frame:OnUpdate()
        assert(sim:matchesSecret(frame.value, 600000))
        sim:emit("UNIT_SPELLCAST_STOP", "boss2")
        assert(not frame:IsShown())
        sim:stop(false)
    end)
end
