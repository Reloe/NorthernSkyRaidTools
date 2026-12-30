-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

return function(test, new)
    local function tracking(sim)
        local n, env = sim.nsi, sim.env
        local definitions = n.AuraTrackingBossBuiltins
        -- The encounter runner stubs tracking builds. Restore the real coroutine and visibility methods.
        assert(loadfile("NorthernSkyRaidTools/AuraTracking.lua", "t", env))("NorthernSkyRaidTools", n)
        env.NSRT.AuraTrackingSettings = {Player={}, External={}, Tank={}, AuraMatrix={}, Custom={}, UseBuiltinAuraTrackings=true}
        env.coroutine = coroutine
        env.AnchorUtil = {FlowDirection={}, FlowLayoutAxis={}}
        env.CustomAuraContainerAuraProcessingPolicy = {None=0}
        env.UnitHasVehicleUI = function() return false end
        env.UnitCanAssist = function() return true end
        env.UnitIsPlayerControlledOrGroupMember = env.UnitCanAssist
        local create = env.CreateFrame
        local counts = {writes=0, points=0, loads=0, raid=0, tanks=0}
        local function ignore() end
        env.CreateFrame = function(kind)
            local frame = create()
            function frame:SetShown(value)
                counts.writes = counts.writes + 1
                self.shown = value
            end
            function frame:Hide() self:SetShown(false) end
            function frame:SetPoint(point, relative)
                counts.points = counts.points + 1
                self.relative = relative
            end
            if kind == "AuraContainer" then
                function frame:GetUnit() return self.unit end
                function frame:IsEnabled() return self.enabled == true end
                function frame:SetEnabled(value)
                    counts.writes = counts.writes + 1
                    self.enabled = value
                end
                function frame:HasAuraGroup(key) return self.group == key end
                function frame:AddAuraGroup(key, filter, options)
                    self.group, self.filter, self.candidates = key, filter, options.candidateFilters
                end
                function frame:SetAuraGroupCandidateFilters(key, filters) self.candidates = filters end
                frame.SetAuraProcessingPolicy, frame.SetFlowLayoutAxis, frame.SetFlowLayoutAnchorPoint = ignore, ignore, ignore
                frame.SetFlowLayoutGrowthDirection, frame.SetFlowLayoutMaximumLineSize = ignore, ignore
            end
            return frame
        end
        local load, tanks = n.EvaluateAuraTrackingLoad, n.GetCoTankUnits
        function n:EvaluateAuraTrackingLoad(...)
            counts.loads = counts.loads + 1
            return load(self, ...)
        end
        function n:GetCoTankUnits()
            counts.tanks = counts.tanks + 1
            return tanks(self)
        end
        local function build()
            n:InitAuraTracking(true)
            for index, frame in ipairs(sim.frames) do
                if frame.buildCoroutine then
                    for tick = 1, 50 do
                        frame:OnUpdate()
                        if not frame.buildCoroutine then return end
                    end
                end
            end
            error("aura build did not complete")
        end
        return n, env, definitions, counts, build
    end

    test("Raid visibility keeps one anchor across roster and restriction changes", function()
        local sim = new{encounter=3543}
        local n, env, definitions, counts, build = tracking(sim)
        n.EncounterID = 3543
        n.AuraTrackingBossBuiltins.VixilathRaidSoak = definitions.VixilathRaidSoak
        for i = 2, 20 do sim:unit("raid"..i, {exists=true}) end
        local player = 1
        env.UnitInRaid = function() counts.raid = counts.raid + 1 return player end
        build()
        local states = n.AuraTrackingUnitSets.Custom1Units.states
        assert(#states == 40 and states[2].container.filter == "HARMFUL")
        local filters = states[2].container.candidates
        assert(filters == states[40].container.candidates)
        assert(filters.isFromPlayerOrPlayerPet == false and filters.maxDuration == 8 and filters.isBossAura)
        env.NSRT.AuraTrackingSettings.Custom[1].CandidateFilters.ExcludeSpellIDs = {123}
        build()
        local updated = states[2].container.candidates.excludeSpellIDs
        assert(updated[123] and updated[57723] and not n.AuraTrackingExcludedSpellIDs[123])
        local function unchanged()
            counts.loads, counts.raid, counts.writes, counts.points = 0, 0, 0, 0
            n:UpdateAuraTrackingEncounterVisibility()
            assert(counts.loads == 1 and counts.raid == 1 and counts.writes == 0)
            if sim.combat then assert(counts.points == 0) end
            for index, state in ipairs(states) do assert(state.anchorFrame.shown == (index == 1)) end
        end
        assert(states[2].container.relative == states[1].anchorFrame)
        unchanged()
        sim.combat = true
        unchanged()
        build()
        assert(states[2].configurationDeferred and states[1].anchorFrame.shown and not states[2].anchorFrame.shown)
        unchanged()
        assert(not states[1].container.enabled and states[20].container.shown and not states[21].container.shown)
        player = 2
        states[1].anchorFrame:Hide()
        states[3].anchorFrame:Show()
        states[4].container:Hide()
        states[5].container.enabled = false
        n.NSRTFrame:Hide()
        sim:emit("GROUP_ROSTER_UPDATE")
        assert(states[1].container.enabled and not states[2].container.shown)
        assert(states[1].anchorFrame.shown and not states[3].anchorFrame.shown)
        assert(states[4].container.shown and states[5].container.enabled)
        states[5].container.shown = sim:secret(false)
        n:UpdateAuraTrackingEncounterVisibility()
        assert(states[5].container.shown == true)
        player = sim:secret(1)
        n:UpdateAuraTrackingEncounterVisibility()
        for index, state in ipairs(states) do assert(not state.container.enabled and not state.anchorFrame.shown) end
        player = 1
        n:UpdateAuraTrackingEncounterVisibility()
        unchanged()
        sim.combat = false
        unchanged()
        n.EncounterID = nil
        n:UpdateAuraTrackingEncounterVisibility()
        assert(not states[1].anchorFrame.shown and not states[2].container.shown)
    end)

    test("Raid trackers attached to Player retain their individual anchor visibility", function()
        local sim = new{encounter=3543}
        local n, env, definitions, counts, build = tracking(sim)
        n.EncounterID = 3543
        n.AuraTrackingBossBuiltins.VixilathRaidSoak = definitions.VixilathRaidSoak
        env.NSRT.AuraTrackingSettings.Player = n:CreateAuraTrackingSettingsDefaults({enabled=true, Name="Player"})
        sim:unit("raid2", {exists=true})
        build()
        local states = n.AuraTrackingUnitSets.Custom1Units.states
        assert(states[2].container.relative == n.AuraTrackingState.Player.container)
        states[2].anchorFrame:Hide()
        sim.combat = true
        n:UpdateAuraTrackingEncounterVisibility()
        assert(not states[1].anchorFrame.shown and states[2].anchorFrame.shown)
        counts.writes = 0
        sim.combat = false
        n:UpdateAuraTrackingEncounterVisibility()
        assert(counts.writes == 0)
    end)

    test("Archaedas callbacks switch prepared player trackers during restrictions", function()
        local sim = new{encounter=3546, difficulty=15, defaults=false}
        local n, env, definitions, counts, build = tracking(sim)
        n.AuraTrackingBossBuiltins.ArchaedasDarkLightning = definitions.ArchaedasDarkLightning
        n.AuraTrackingBossBuiltins.ArchaedasDarkenedCosmos = definitions.ArchaedasDarkenedCosmos
        sim:start()
        build()
        local lightning = n.AuraTrackingState.Custom1Unit1.container
        local cosmos = n.AuraTrackingState.Custom2Unit1.container
        assert(not lightning.enabled and not cosmos.enabled)
        sim:timeline(1, 210)
        sim:advance(210)
        sim:state(1, 3)
        sim:advance(216)
        assert(lightning.enabled and not cosmos.enabled)
        sim:advance(250)
        for id, duration in ipairs({32.5, 18, 24.5}) do sim:timeline(id+1, duration) end
        assert(not lightning.enabled and cosmos.enabled)
        sim:stop(false)
    end)

    test("Co-tank tracking resolves once and preserves mixed tokens on both clients", function()
        for index, options in ipairs({{encounter=3543}, {encounter=1084, interface=16001, difficulty=9}}) do
            local sim = new(options)
            local n, env, definitions, counts, build = tracking(sim)
            local custom = env.NSRT.AuraTrackingSettings.Custom
            custom[1] = n:CreateAuraTrackingSettingsDefaults({enabled=true, Unit=" cotank ", TrackingMode="Filters", AuraFilters={Harmful=true}})
            build()
            assert(counts.tanks == 1 and #n.AuraTrackingStateOrder == 0)
            sim:unit("raid2", {exists=true, role="TANK"})
            sim:unit("raid3", {exists=true, role="TANK"})
            custom[2] = n:CreateAuraTrackingSettingsDefaults({enabled=true, Unit="player,cotank,raid2", TrackingMode="Filters", AuraFilters={Harmful=true}})
            build()
            assert(counts.tanks == 3 and n.AuraTrackingState.Custom1Tank2.unit == "raid3")
            assert(#n.AuraTrackingUnitSets.Custom2Units.states == 3)
            sim.combat = true
            counts.points = 0
            sim:emit("UNIT_ENTERED_VEHICLE", "player")
            assert(not n.AuraTrackingState.Custom2Unit1.container.enabled and n.AuraTrackingState.Custom2Unit2.container.enabled)
            assert(n.AuraTrackingState.Custom2Unit1.anchorFrame.shown and not n.AuraTrackingState.Custom2Unit2.anchorFrame.shown)
            sim:emit("UNIT_EXITED_VEHICLE", "player")
            sim:advance(0.6)
            assert(n.AuraTrackingState.Custom2Unit1.container.enabled and counts.points == 0)
            sim.combat = false
            sim:unit("raid2", {role="HEALER"})
            build()
            assert(n.AuraTrackingState.Custom1.unit == "raid3" and not n.AuraTrackingState.Custom1Tank2.container.enabled)
        end
    end)
end
