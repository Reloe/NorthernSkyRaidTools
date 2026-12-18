return function(test, new)
    test("Restricted aura snapshots preserve public fields, filters and expiry", function()
        local sim = new{encounter=3540, interface=120200}
        local env = sim.env
        local api = env.C_UnitAuras
        local events = {}
        local frame = env.CreateFrame()
        frame:RegisterUnitEvent("UNIT_AURA", "player")
        frame:SetScript("OnEvent", function(self, event, unit, info)
            events[#events + 1] = info
        end)

        sim:start()
        local id = sim:aura("player", {spellId=12, name="Test", isHarmful=true, sourceUnit="boss1",
            isRaid=true, isNameplateOnly=false, duration=4, isBossAura=false, dispelName="Magic"})
        local filter = "HARMFUL|RAID|!PLAYER|DISPELLABLE"
        assert(not api.IsAuraFilteredOutByInstanceID("player", id, filter))
        assert(api.IsAuraFilteredOutByInstanceID("player", id, "HELPFUL"))
        local added = events[1].addedAuras[1]
        local snapshots = {added, api.GetAuraDataByIndex("player", 1, filter),
            api.GetAuraDataByAuraInstanceID("player", id), api.GetUnitAuras("player", filter)[1]}
        for index = 1, 4 do
            local aura = snapshots[index]
            assert(aura.auraInstanceID == id and aura.isHelpful == false and aura.isHarmful == true)
            assert(aura.isRaid == true and aura.isFromPlayerOrPlayerPet == false and aura.isNameplateOnly == false)
            for key in ("spellId name sourceUnit duration expirationTime applications isBossAura dispelName"):gmatch("%S+") do
                assert(env.issecretvalue(aura[key]), key)
            end
        end
        assert(select("#", api.GetAuraDataBySpellName("player", "Test", "HARMFUL")) == 0)
        assert(select("#", api.GetUnitAuraBySpellID("player", 12)) == 0)
        assert(select("#", api.GetPlayerAuraBySpellID(12)) == 0)
        sim:advance(2)
        sim:aura("player", {auraInstanceID=id, duration=5, applications=2})
        assert(events[2].updatedAuraInstanceIDs[1] == id)
        sim:advance(4)
        assert(env.issecretvalue(api.GetAuraDataByAuraInstanceID("player", id).applications))
        sim:advance(7)
        assert(events[3].removedAuraInstanceIDs[1] == id and #events == 3)
        assert(not api.GetAuraDataByAuraInstanceID("player", id))
        sim:stop(false)
    end)

    test("Aura secrecy follows combat, interface and restriction settings at query time", function()
        for index, case in ipairs({
            {masked=true, options={encounter=3176, interface=120107}},
            {masked=false, options={encounter=3540, interface=120200, restricted=false}},
            {masked=true, options={encounter=1084, interface=16001, difficulty=9}},
        }) do
            local sim = new(case.options)
            local api = sim.env.C_UnitAuras
            local id = sim:aura("player", {spellId=42, name="Buff", sourceUnit="player"})
            local before = api.GetPlayerAuraBySpellID(42)
            sim.combat = true
            local during = api.GetAuraDataByAuraInstanceID("player", id)
            assert(before.spellId == 42 and sim.env.issecretvalue(during.spellId) == case.masked)
            if not case.masked then assert(api.GetAuraDataBySpellName("player", "Buff").spellId == 42) end
            sim.combat = false
            assert(api.GetPlayerAuraBySpellID(42).name == "Buff")
            assert(sim.env.issecretvalue(during.name) == case.masked)
        end
    end)
end
