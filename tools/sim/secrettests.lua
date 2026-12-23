local function rejects(capability, fn, ...)
    local ok, message = pcall(fn, ...)
    assert(not ok and message:find("requires "..capability, 1, true), message or "expected "..capability.." check")
end

local function preview(sim, key)
    local alert = sim.nsi:GetEncounterAlertsForDifficulty(sim.options.encounter, 16)[key]
    assert(sim.env.loadstring(alert.Preview))()(sim.nsi)
end

return function(test, new)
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

    test("Warder Energy preview uses tagged curve colors at both warning thresholds", function()
        local sim = new{encounter=3546, interface=120200, role="TANK"}
        local n, env = sim.nsi, sim.env
        local energy = 19
        env.math = setmetatable({random=function() return energy end}, {__index=math})
        preview(sim, "WarderEnergy")
        local frame = n.ArchaedasWarderEnergyFrame
        for index, value in ipairs({19, 20, 80, 81}) do
            energy = value
            sim:advance(index-1)
            assert(frame:IsShown())
            local white = value >= 20 and value <= 80
            for i, label in ipairs(frame.Labels) do
                assert(sim:matchesSecret(label.text, "Warder Energy: "..value))
                local alpha = label.color[4]
                assert(env.hasallsecretcaps(alpha, env.Enum.SecretCapability.Color))
                assert(sim:matchesSecret(alpha, (i == 1) == white and 1 or 0))
            end
        end
        preview(sim, "WarderEnergy")
        sim:advance(5)
        assert(not frame:IsShown() and not n.ArchaedasWarderEnergyPreviewTicker)
    end)

    test("Eternal Nightfall previews and live shields accept 12.2 tagged and 12.1 untagged absorbs", function()
        for index, interface in ipairs({120200,120107}) do
            local sim = new{encounter=3429, difficulty=15, interface=interface}
            local n, env = sim.nsi, sim.env
            preview(sim, "EternalNightfallAbsorb")
            local frame = n.CoiledAltarEternalNightfallFrame
            assert(frame:IsShown() and sim:matchesSecret(frame.high, 5200000))
            if interface == 120200 then
                local caps = env.Enum.SecretCapability
                assert(env.hasallsecretcaps(frame.value, caps.Scalar | caps.Format))
                assert(env.hasallsecretcaps(env.UnitGetTotalAbsorbs("player"), caps.Scalar | caps.Format))
            else
                assert(not env.secretwrapwithcaps and not env.Enum.SecretCapability)
            end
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
        end
    end)
end
