-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local filterFields = {
    HELPFUL = "isHelpful", HARMFUL = "isHarmful", PLAYER = "isFromPlayerOrPlayerPet",
    CANCELABLE = "isCancelable", CROWD_CONTROL = "isCrowdControl", IMPORTANT = "isImportant",
    BIG_DEFENSIVE = "isBigDefensive", EXTERNAL_DEFENSIVE = "isExternalDefensive",
    RAID_IN_COMBAT = "isRaidInCombat", RAID_PLAYER_DISPELLABLE = "isRaidPlayerDispellable",
    DISPELLABLE = "isDispellable", RAID = "isRaid",
}

local publicFields = {
    auraInstanceID = true, isHelpful = true, isHarmful = true,
    isFromPlayerOrPlayerPet = true, isNameplateOnly = true, isRaid = true,
}

local function copy(data, result)
    -- Keep the world's opaque secret values intact when snapshotting aura fields.
    if type(data) ~= "table" or getmetatable(data) then return data end
    result = result or {}
    for key, value in pairs(data) do result[key] = copy(value) end
    return result
end

local function matches(aura, filter)
    if not filter then return true end
    for token in filter:gmatch("[^|%s]+") do
        local negated = token:sub(1, 1) == "!"
        local key = negated and token:sub(2) or token
        local field = assert(filterFields[key], "Unsupported simulator aura filter: " .. key)
        local value = aura[field]
        if value == nil and key == "DISPELLABLE" then value = aura.dispelName ~= nil end
        if value == nil and key == "RAID" then
            value = (aura.isHelpful and aura.canApplyAura) or (aura.isHarmful and aura.canDispel)
        end
        if (value == true) == negated then return false end
    end
    return true
end

return function(sim)
    local env = sim.env
    local api = env.C_UnitAuras or {}
    env.C_UnitAuras = api
    local units, nextID = {}, 0

    local restricted = env.C_Secrets.ShouldAurasBeSecret

    local function snapshot(aura)
        if not aura or not restricted() then return copy(aura) end
        -- Only mask outgoing data. Timers and filters still operate on the original fields.
        local result = {}
        for key, value in pairs(aura) do
            if publicFields[key] or env.issecretvalue(value) then
                result[key] = value
            else
                result[key] = sim:secret(value)
            end
        end
        return result
    end

    function sim:removeAura(unit, id)
        local state = units[unit]
        if not state or not state.byID[id] then return false end
        if state.timers[id] then state.timers[id]:Cancel() end
        state.timers[id], state.byID[id] = nil, nil
        for index, instance in ipairs(state.order) do
            if instance == id then
                table.remove(state.order, index)
                break
            end
        end
        if #state.order == 0 then units[unit] = nil end
        self:emit("UNIT_AURA", unit, {isFullUpdate = false, removedAuraInstanceIDs = {id}})
        return true
    end

    function sim:aura(unit, data)
        local state = units[unit] or {byID = {}, order = {}, timers = {}}
        local id = data.auraInstanceID or nextID + 1
        nextID = math.max(nextID, id)
        local old = state.byID[id]
        local aura = copy(data, copy(old))
        aura.auraInstanceID = id
        aura.spellId = data.spellId or data.spellID or aura.spellId
        aura.spellID = nil
        aura.name = aura.name or tostring(type(aura.spellId) == "number" and aura.spellId or id)
        aura.applications = aura.applications or 0
        if data.isHarmful ~= nil then
            aura.isHelpful = not data.isHarmful
        elseif data.isHelpful ~= nil or not old then
            aura.isHelpful = data.isHelpful ~= false
        end
        aura.isHarmful = not aura.isHelpful
        if data.isFromPlayerOrPlayerPet == nil and (not old or data.sourceUnit ~= nil) then
            aura.isFromPlayerOrPlayerPet = aura.sourceUnit == "player" or aura.sourceUnit == "pet" or aura.sourceUnit == "vehicle"
        end

        -- A stack-only update keeps its deadline. Supplying duration refreshes it.
        local now = env.GetTime()
        aura.duration = aura.duration or math.max(0, (aura.expirationTime or 0) - now)
        if data.expirationTime == nil and (not old or data.duration ~= nil) then
            aura.expirationTime = aura.duration > 0 and now + aura.duration or 0
        end
        local expires = aura.expirationTime
        if expires > 0 and expires <= now then
            self:removeAura(unit, id)
            return id
        end
        units[unit], state.byID[id] = state, aura
        if not old then state.order[#state.order + 1] = id end
        if not old or old.expirationTime ~= expires then
            if state.timers[id] then state.timers[id]:Cancel() end
            state.timers[id] = nil
            if expires > 0 then
                state.timers[id] = env.C_Timer.NewTimer(expires - now, function()
                    state.timers[id] = nil
                    self:removeAura(unit, id)
                end)
            end
        end
        local update = {isFullUpdate = false}
        if old then
            update.updatedAuraInstanceIDs = {id}
        else
            update.addedAuras = {snapshot(aura)}
        end
        self:emit("UNIT_AURA", unit, update)
        return id
    end

    local function find(unit, filter, index, field, value)
        if field and restricted() then
            -- Name and spell ID queries require a non-secret aura. We model no per-spell exemptions.
            return
        end
        local state = units[unit]
        if not state then return nil end
        for position, id in ipairs(state.order) do
            local aura = state.byID[id]
            if (not field or aura[field] == value) and matches(aura, filter) then
                if index == 1 then return snapshot(aura) end
                index = index - 1
            end
        end
        return nil
    end

    function api.GetAuraDataByIndex(unit, index, filter)
        return find(unit, filter or "HELPFUL", index)
    end

    function api.GetAuraDataBySpellName(unit, name, filter)
        return find(unit, filter or "HELPFUL", 1, "name", name)
    end

    function api.GetUnitAuraBySpellID(unit, spellID)
        return find(unit, nil, 1, "spellId", spellID)
    end

    function api.GetPlayerAuraBySpellID(spellID)
        return api.GetUnitAuraBySpellID("player", spellID)
    end

    function api.GetAuraDataByAuraInstanceID(unit, id)
        local state = units[unit]
        return snapshot(state and state.byID[id])
    end

    function api.IsAuraFilteredOutByInstanceID(unit, id, filter)
        local state = units[unit]
        local aura = state and state.byID[id]
        return not aura or not matches(aura, filter)
    end

    function api.GetUnitAuras(unit, filter, maxCount)
        local state, result = units[unit], {}
        if state then
            for position, id in ipairs(state.order) do
                if maxCount and #result >= maxCount then break end
                local aura = state.byID[id]
                if matches(aura, filter) then result[#result + 1] = snapshot(aura) end
            end
        end
        return result
    end
end
