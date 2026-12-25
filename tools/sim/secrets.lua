-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local caps = {Scalar=2, Index=4, Format=8, Toggle=16, Color=32, Asset=64}
local numeric = caps.Scalar | caps.Format
local valid = {number=numeric | caps.Index | caps.Color | caps.Asset, string=caps.Format | caps.Asset, boolean=caps.Toggle}
local secrets = {caps=caps, numeric=numeric}

local function secretError() error("attempt to use a secret value",2) end
local Secret = {__lt=secretError, __le=secretError, __add=secretError, __sub=secretError,
    __mul=secretError, __div=secretError, __mod=secretError, __unm=secretError, __pow=secretError,
    __tostring=secretError, __concat=secretError, __index=secretError, __newindex=secretError,
    __len=secretError, __pairs=secretError, __eq=secretError}
-- Keep payloads outside the tables handed to addon code, including during CopyTable.
local masks = setmetatable({}, {__mode="k"})
local payloads = setmetatable({}, {__mode="k"})

function secrets.isSecret(value)
    return getmetatable(value) == Secret
end

function secrets.check(method, capability, ...)
    for i=1,select("#",...) do
        local value = select(i,...)
        if secrets.isSecret(value) and ((masks[value] or 0) & caps[capability]) == 0 then
            error(method.." requires "..capability.." for secret argument "..i, 3)
        end
    end
end

function secrets.wrap(sim, value, mask)
    if secrets.isSecret(value) then return value end
    local token = setmetatable({}, Secret)
    if not sim.env.Enum.SecretCapability then
        masks[token] = ~0
    elseif mask then
        masks[token] = mask
    end
    if value ~= nil then payloads[token] = value end
    return token
end

function secrets.formatText(format, ...)
    local args
    for i=1,select("#",...) do
        local value = select(i,...)
        if secrets.isSecret(value) then
            args = args or table.pack(...)
            if payloads[value] == nil then return setmetatable({},Secret) end
            args[i] = payloads[value]
        end
    end
    if not args then return format:format(...) end
    local text = setmetatable({},Secret)
    payloads[text] = format:format(table.unpack(args,1,args.n))
    return text
end

function secrets.install(sim)
    local env = sim.env
    env.issecretvalue = secrets.isSecret
    local function wrapMany(mask, ...)
        if select("#",...) == 0 then return end
        local value = ...
        return sim:secret(value, mask & (valid[type(value)] or 0)), wrapMany(mask, select(2,...))
    end
    env.secretwrap = function(...) return wrapMany(0, ...) end
    if not sim.isForever then
        env.Enum.SecretCapability = env.CopyTable(caps)
        env.bit = {bor=function(...)
            local result = 0
            for i=1,select("#",...) do result = result | select(i,...) end
            return result
        end}
        env.secretwrapwithcaps = wrapMany
        env.hasallsecretcaps = function(value, mask)
            return secrets.isSecret(value) and (masks[value] or 0) & mask == mask
        end
        env.hasanysecretcaps = function(value, mask)
            return secrets.isSecret(value) and (masks[value] or 0) & mask ~= 0
        end
    end
    -- Test assertions can check synthetic output without giving the addon a way to read it.
    function sim:matchesSecret(value, expected)
        return secrets.isSecret(value) and payloads[value] == expected
    end
    env.AbbreviateNumbers = function(value)
        secrets.check("AbbreviateNumbers", "Format", value)
        if secrets.isSecret(value) then return sim:secret() end
        return tostring(value)
    end
    env.C_StringUtil = {AbbreviateNumbers=env.AbbreviateNumbers}
    local formatter = {}
    function formatter:SetBreakpoints(rules)
        self.rules = rules
    end
    function formatter:FormatNumber(value)
        secrets.check("FormatNumber", "Format", value)
        local hidden = secrets.isSecret(value)
        local x = hidden and payloads[value] or value
        local rule
        for index, candidate in ipairs(self.rules) do
            if candidate.threshold <= x and (not rule or candidate.threshold > rule.threshold) then rule = candidate end
        end
        assert(rule and not rule.step and not rule.min and not rule.max,
            "only simple numeric format rules are simulated")
        if rule.components then
            local component = rule.components[1]
            assert(#rule.components == 1 and component.div and not component.mod and not component.step,
                "only a single divisor component is simulated")
            x = x / component.div
        end
        local text = rule.format:format(x)
        if hidden then return sim:secret(text) end
        return text
    end
    function env.C_StringUtil.CreateNumericRuleFormatter()
        return setmetatable({}, {__index=formatter})
    end
    env.C_Spell = {}
    function env.C_Spell.GetSpellTexture(id)
        if secrets.isSecret(id) then return sim:secret(nil,caps.Asset) end
    end
    env.CreateColor = function(r,g,b,a)
        return {GetRGBA=function() return r,g,b,a end}
    end
    local curve = {}
    function curve:SetType(kind)
        assert(kind == env.Enum.LuaCurveType.Step, "only step curves are simulated")
    end
    function curve:AddPoint(at, color) self.points[at] = color end
    function curve:Evaluate(input)
        secrets.check("ColorCurve:Evaluate", "Scalar", input)
        local hidden = secrets.isSecret(input)
        local x = hidden and payloads[input] or input
        local best, first
        for at in pairs(self.points) do
            if not first or at < first then first = at end
            if at <= x and (not best or at > best) then best = at end
        end
        local color = self.points[best or first] or env.CreateColor(0,0,0,0)
        if not hidden then return color end
        return env.CreateColor(wrapMany(caps.Color, color:GetRGBA()))
    end
    env.C_CurveUtil = {CreateColorCurve=function() return setmetatable({points={}}, {__index=curve}) end}
    local linear = {}
    function linear:SetType(kind)
        assert(kind == env.Enum.LuaCurveType.Linear, "only linear numeric curves are simulated")
    end
    function linear:ClearPoints() self.low, self.high = nil, nil end
    function linear:AddPoint(at, value)
        assert(at == 0 or at == 1, "only normalized two-point numeric curves are simulated")
        if at == 0 then self.low = value else self.high = value end
    end
    function linear:Evaluate(input)
        secrets.check("Curve:Evaluate", "Scalar", input)
        local hidden = secrets.isSecret(input)
        local x = hidden and payloads[input] or input
        local value = self.low + (self.high - self.low) * math.max(0, math.min(1, x))
        if hidden then return sim:secret(value, masks[input] & numeric) end
        return value
    end
    function env.C_CurveUtil.CreateCurve()
        return setmetatable({}, {__index=linear})
    end
    env.CurveConstants = {}
    for name, scale in pairs({ZeroToOne=1, ScaleTo100=100}) do
        local numericCurve = env.C_CurveUtil.CreateCurve()
        numericCurve:AddPoint(0, 0)
        numericCurve:AddPoint(1, scale)
        env.CurveConstants[name] = numericCurve
    end
end

return secrets
