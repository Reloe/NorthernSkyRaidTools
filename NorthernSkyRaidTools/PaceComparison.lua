local _, NSI = ...

NSI.PaceComparisonDefaults = {}

local function SortThresholds(a, b)
    local phaseA = tonumber(a.phase) or 1
    local phaseB = tonumber(b.phase) or 1
    if phaseA ~= phaseB then return phaseA < phaseB end

    local timeA = tonumber(a.time) or 0
    local timeB = tonumber(b.time) or 0
    if timeA ~= timeB then return timeA < timeB end

    return tostring(a.unit or "") < tostring(b.unit or "")
end

local function GetPaceComparisonBossSettings(encID)
    if not NSRT or not NSRT.PaceComparison then return end
    NSRT.PaceComparison.Bosses = NSRT.PaceComparison.Bosses or {}
    NSRT.PaceComparison.Bosses[encID] = NSRT.PaceComparison.Bosses[encID] or {
        enabled = false,
        userModified = false,
        thresholds = {},
    }
    return NSRT.PaceComparison.Bosses[encID]
end

local function CopyThresholds(thresholds)
    local copy = {}
    for index, entry in ipairs(thresholds or {}) do
        local expected = tonumber(entry.expected) or 100
        copy[index] = {
            phase = tonumber(entry.phase) or 1,
            time = tonumber(entry.time) or 0,
            unit = entry.unit or "boss1",
            expected = math.max(0, math.min(expected, 100)),
        }
    end
    table.sort(copy, SortThresholds)
    return copy
end

function NSI:ExportPaceComparisonString(encID)
    if not NSRT or not NSRT.PaceComparison then return "" end
    encID = tonumber(encID)
    local bossSettings = encID and NSRT.PaceComparison.Bosses and NSRT.PaceComparison.Bosses[encID]
    if not encID or not bossSettings then return "" end
    return self:EncodeExportData({
        type = "NSRT_PACE_COMPARISON",
        version = 1,
        bosses = {
            [encID] = {thresholds = CopyThresholds(bossSettings.thresholds)},
        },
    }, "PaceComparison") or ""
end

function NSI:ExportAllPaceComparisonString()
    if not NSRT or not NSRT.PaceComparison then return "" end
    local bosses = {}
    for encID, bossSettings in pairs(NSRT.PaceComparison.Bosses or {}) do
        if bossSettings.thresholds and #bossSettings.thresholds > 0 then
            bosses[tonumber(encID) or encID] = {thresholds = CopyThresholds(bossSettings.thresholds)}
        end
    end
    if not next(bosses) then return "" end
    return self:EncodeExportData({type = "NSRT_PACE_COMPARISON", version = 1, bosses = bosses}, "PaceComparison") or ""
end

function NSI:ImportPaceComparisonString(text)
    if not NSRT or not NSRT.PaceComparison then return end
    local payload = self:DecodeExportData(text, "PaceComparison")
    if type(payload) ~= "table" or payload.type ~= "NSRT_PACE_COMPARISON" or type(payload.bosses) ~= "table" then return false, 0, 0 end

    local bossCount, thresholdCount = 0, 0
    for encID, boss in pairs(payload.bosses) do
        local thresholds = type(boss) == "table" and boss.thresholds
        local numericEncID = tonumber(encID)
        if numericEncID and self.BossNames and self.BossNames[numericEncID] and type(thresholds) == "table" and #thresholds > 0 then
            local settings = GetPaceComparisonBossSettings(numericEncID)
            settings.enabled = true
            settings.userModified = true
            settings.thresholds = {}
            for _, threshold in ipairs(CopyThresholds(thresholds)) do
                if type(threshold) == "table" then
                    local phase = tonumber(threshold.phase)
                    local time = tonumber(threshold.time)
                    local expected = tonumber(threshold.expected)
                    if phase and time and expected then
                        settings.thresholds[#settings.thresholds + 1] = {
                            phase = phase,
                            time = time,
                            unit = type(threshold.unit) == "string" and threshold.unit ~= "" and threshold.unit or "boss1",
                            expected = math.max(0, math.min(expected, 100)),
                        }
                    end
                end
            end
            if #settings.thresholds > 0 then
                bossCount = bossCount + 1
                thresholdCount = thresholdCount + #settings.thresholds
            end
        end
    end

    if bossCount == 0 then
        return false, 0, 0
    end
    return true, bossCount, thresholdCount
end

function NSI:ApplyDefaultPaceComparisonData()
    if not NSRT or not NSRT.PaceComparison then
        return
    end
    NSRT.PaceComparison.Bosses = NSRT.PaceComparison.Bosses or {}

    for encID, defaults in pairs(self.PaceComparisonDefaults) do
        local settings = GetPaceComparisonBossSettings(encID)
        if settings and not settings.userModified then
            if defaults.enabled ~= nil then
                settings.enabled = defaults.enabled
            end
            settings.thresholds = CopyThresholds(defaults.thresholds)
        end
    end
end

function NSI:GetPaceComparisonBossSettings(encID)
    return GetPaceComparisonBossSettings(tonumber(encID) or 0)
end

function NSI:SetPaceComparisonBossModified(encID)
    local settings = GetPaceComparisonBossSettings(tonumber(encID) or 0)
    if settings then
        settings.userModified = true
        table.sort(settings.thresholds, SortThresholds)
    end
end

function NSI:AddPaceComparisonThreshold(encID, data)
    local settings = GetPaceComparisonBossSettings(tonumber(encID) or 0)
    if not settings then return end
    settings.thresholds = settings.thresholds or {}
    local expected = tonumber(data.expected) or 100
    settings.thresholds[#settings.thresholds + 1] = {
        phase = tonumber(data.phase) or 1,
        time = tonumber(data.time) or 0,
        unit = data.unit and data.unit ~= "" and data.unit or "boss1",
        expected = math.max(0, math.min(expected, 100)),
    }
    self:SetPaceComparisonBossModified(encID)
end

function NSI:DeletePaceComparisonThreshold(encID, index)
    local settings = GetPaceComparisonBossSettings(tonumber(encID) or 0)
    if not settings or not settings.thresholds then return end
    table.remove(settings.thresholds, index)
    self:SetPaceComparisonBossModified(encID)
end

function NSI:ResetPaceComparisonBoss(encID)
    encID = tonumber(encID) or 0
    local settings = GetPaceComparisonBossSettings(encID)
    if not settings then return end
    settings.userModified = false
    settings.thresholds = CopyThresholds(self.PaceComparisonDefaults[encID] and self.PaceComparisonDefaults[encID].thresholds or {})
end

local function GetPaceComparisonFontPath(settings)
    local font = settings.Font
    if NSI.LSM then
        font = NSI.LSM:Fetch("font", font, true) or font
    end
    return NSI:ValidateFontPath(font)
end

function NSI:CreatePaceComparisonFrame()
    if self.PaceComparisonFrame then return self.PaceComparisonFrame end

    local frame = CreateFrame("Frame", "NSRTPaceComparisonFrame", UIParent, "BackdropTemplate")
    frame:SetFrameStrata("HIGH")
    frame:SetSize(260, 30)
    frame.lines = {}
    frame.GearButton = CreateFrame("Button", nil, frame)
    frame.GearButton:SetSize(18, 18)
    frame.GearButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 2, 2)
    local gearTexture = frame.GearButton:CreateTexture(nil, "OVERLAY")
    gearTexture:SetTexture([[Interface\AddOns\NorthernSkyRaidTools\Media\Icons\settings.png]])
    gearTexture:SetSize(20, 20)
    gearTexture:SetAllPoints(frame.GearButton)
    gearTexture:SetParent(frame.GearButton)
    frame.GearButton:SetScript("OnEnter", function()
        gearTexture:SetVertexColor(0, 0.8, 0.8, 1)
    end)
    frame.GearButton:SetScript("OnLeave", function()
        gearTexture:SetVertexColor(0.8, 0.8, 0.8, 1)
    end)
    frame.GearButton:SetScript("OnClick", function()
        NSI:RunWhenUIReady(function()
            if frame.GearButton:IsVisible() then NSI:TogglePaceComparisonSettingsWindow(frame) end
        end)
    end)
    frame.GearButton:Hide()
    frame:Hide()

    self.PaceComparisonFrame = frame
    return frame
end

function NSI:RefreshPaceComparisonColorCache()
    local display = NSRT.PaceComparison.Display
    local function OpaqueColor(color)
        return CreateColor(color[1], color[2], color[3], 1)
    end
    local colors = C_CurveUtil.CreateColorCurve()
    colors:SetType(Enum.LuaCurveType.Step)
    colors:AddPoint(-100, OpaqueColor(display.AheadColor))
    colors:AddPoint(-0.05, OpaqueColor(display.CloseBehindColor))
    colors:AddPoint(0.55, OpaqueColor(display.BehindColor))
    local farBehind = OpaqueColor(display.FarBehindColor)
    colors:AddPoint(1.55, farBehind)
    colors:AddPoint(100, farBehind)
    self.PaceComparisonColorCurve = colors
end

local percentFormatter, healthFormatter

local function UpdatePaceComparisonDelta(line, unit, sample, isPreview, maxHealth, mode)
    if not percentFormatter then
        percentFormatter = C_StringUtil.CreateNumericRuleFormatter()
        percentFormatter:SetBreakpoints({
            {threshold = 0.05, format = "+%.1f"},
            {threshold = -0.05, format = "0.0"},
            {threshold = -100, format = "%.1f"},
        })
    end

    -- Map the same secret health fraction to both differences before rounding either one.
    if line.expected ~= sample.expected then
        line.DeltaCurve:ClearPoints()
        line.DeltaCurve:AddPoint(0, -sample.expected)
        line.DeltaCurve:AddPoint(1, 100 - sample.expected)
        line.expected = sample.expected
    end
    local health
    if isPreview and sample.previewCurrent then
        health = secretwrapwithcaps(bit.bor(Enum.SecretCapability.Scalar, Enum.SecretCapability.Format), sample.previewCurrent / 100)
    else
        health = UnitHealthPercent(unit, true, CurveConstants.ZeroToOne)
    end
    local value = line.DeltaCurve:Evaluate(health)
    line.Delta:SetTextColor(NSI.PaceComparisonColorCurve:Evaluate(value):GetRGBA())
    if (mode ~= "Health" and mode ~= "Both") or not maxHealth or maxHealth <= 0 then
        line.Delta:SetFormattedText("%s%%", percentFormatter:FormatNumber(value))
        return
    end

    if not healthFormatter then
        healthFormatter = C_StringUtil.CreateNumericRuleFormatter()
        healthFormatter:SetBreakpoints({
            {threshold = 999950000, format = "+%.1fB", components = {{div = 1e9}}},
            {threshold = 999950, format = "+%.1fM", components = {{div = 1e6}}},
            {threshold = 999.5, format = "+%.1fK", components = {{div = 1e3}}},
            {threshold = 0.5, format = "+%.0f"},
            {threshold = -0.5, format = "0"},
            -- Lower bounds are inclusive. Promote exact negative ties to the larger unit as well.
            {threshold = -999.5 + 0.001, format = "%.0f"},
            {threshold = -999950 + 0.001, format = "%.1fK", components = {{div = 1e3}}},
            {threshold = -999950000 + 0.001, format = "%.1fM", components = {{div = 1e6}}},
            {threshold = -1e15, format = "%.1fB", components = {{div = 1e9}}},
        })
    end
    if not line.HealthCurve then
        line.HealthCurve = C_CurveUtil.CreateCurve()
        line.HealthCurve:SetType(Enum.LuaCurveType.Linear)
    end
    if line.maxHealth ~= maxHealth or line.healthExpected ~= sample.expected then
        local expectedHealth = sample.expected * maxHealth / 100
        line.HealthCurve:ClearPoints()
        line.HealthCurve:AddPoint(0, -expectedHealth)
        line.HealthCurve:AddPoint(1, maxHealth - expectedHealth)
        line.maxHealth = maxHealth
        line.healthExpected = sample.expected
    end
    local difference = healthFormatter:FormatNumber(line.HealthCurve:Evaluate(health))
    if mode == "Both" then
        line.Delta:SetFormattedText("%s (%s%%)", difference, percentFormatter:FormatNumber(value))
    else
        line.Delta:SetFormattedText("%s", difference)
    end
end

local function CreatePaceComparisonSample(unit, expected)
    local sample = {
        expected = tonumber(expected) or 100,
    }

    if not UnitExists(unit) then
        local current = unit == "boss1" and 78.5 or 66.0
        sample.previewCurrent = current
    end

    return sample
end

local function ApplyPaceComparisonLineStyle(line, fontPath, fontSize, fontFlags)
    line.Label:SetFont(fontPath, fontSize, fontFlags)
    line.Label:SetTextColor(1, 1, 1, 1)
    line.Delta:SetFont(fontPath, fontSize, fontFlags)
end

function NSI:UpdatePaceComparisonFrameStyle()
    if not NSRT or not NSRT.PaceComparison then return end
    local frame = self:CreatePaceComparisonFrame()
    local settings = NSRT.PaceComparison.Display
    local fontPath = GetPaceComparisonFontPath(settings)
    local fontSize = settings.FontSize
    local fontFlags = settings.FontFlags

    frame:ClearAllPoints()
    frame:SetPoint(settings.Anchor, UIParent, settings.relativeTo, settings.xOffset, settings.yOffset)

    for _, line in ipairs(frame.lines) do
        ApplyPaceComparisonLineStyle(line, fontPath, fontSize, fontFlags)
    end
end

function NSI:AcquirePaceComparisonLine(index)
    local frame = self:CreatePaceComparisonFrame()
    if frame.lines[index] then return frame.lines[index] end

    local line = CreateFrame("Frame", nil, frame)
    line:SetHeight(30)
    line.Label = line:CreateFontString(nil, "OVERLAY")
    line.Label:SetPoint("LEFT", line, "LEFT", 0, 0)
    line.Delta = line:CreateFontString(nil, "OVERLAY")
    line.Delta:SetPoint("LEFT", line.Label, "RIGHT", 8, 0)
    line.DeltaCurve = C_CurveUtil.CreateCurve()
    line.DeltaCurve:SetType(Enum.LuaCurveType.Linear)

    if NSRT and NSRT.PaceComparison then
        local settings = NSRT.PaceComparison.Display
        ApplyPaceComparisonLineStyle(line, GetPaceComparisonFontPath(settings), settings.FontSize, settings.FontFlags)
    end

    frame.lines[index] = line
    return line
end

function NSI:RefreshPaceComparisonDisplay()
    if not self.PaceComparisonActive then
        return
    end
    local frame = self:CreatePaceComparisonFrame()
    local state = self.PaceComparisonState
    if not state then return end

    local display = NSRT.PaceComparison.Display
    local fontSize = display.FontSize
    local lineSpacing = display.LineSpacing
    local units = {}
    for unit in pairs(state.samples) do
        units[#units + 1] = unit
    end
    table.sort(units)
    local showUnitLabels = #units > 1
    local width = showUnitLabels and 240 or 180
    if display.Mode == "Both" then
        width = math.max(width, fontSize * (showUnitLabels and 15 or 11) + 24)
    end
    local shown = 0

    for _, unit in ipairs(units) do
        if UnitExists(unit) or self.PaceComparisonPreview then
            shown = shown + 1
            local line = self:AcquirePaceComparisonLine(shown)
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -((shown - 1) * (fontSize + lineSpacing)))
            line:SetWidth(width)

            local sample = state.samples[unit]
            line.Label:SetText(showUnitLabels and (unit .. ":") or "")
            line.Label:Show()
            UpdatePaceComparisonDelta(line, unit, sample, self.PaceComparisonPreview,
                state.maxHealth and state.maxHealth[unit], display.Mode)
            line:Show()
        end
    end

    for i = shown + 1, #frame.lines do
        frame.lines[i]:Hide()
    end

    frame:SetSize(width, math.max(30, shown * (fontSize + lineSpacing)))
    frame:SetShown(shown > 0 or self.PaceComparisonPreview)
end

function NSI:CancelPaceComparisonTimers()
    if self.PaceComparisonTimers then
        for _, timer in ipairs(self.PaceComparisonTimers) do
            timer:Cancel()
        end
    end
    self.PaceComparisonTimers = {}

    if self.PaceComparisonTicker then
        self.PaceComparisonTicker:Cancel()
        self.PaceComparisonTicker = nil
    end
end

function NSI:SchedulePaceComparisonPhase(phase, encID)
    if not self.PaceComparisonActive or not self.PaceComparisonState then
        return
    end
    self:CancelPaceComparisonTimers()
    local state = self.PaceComparisonState
    phase = tonumber(phase) or 1
    local defaults = self.PaceComparisonDefaults[encID]
    if defaults and not self.PaceComparisonPreview then
        state.maxHealth = (defaults.maxHealthByPhase and defaults.maxHealthByPhase[phase]) or defaults.maxHealth
    end
    state.phaseThresholds = {}
    state.phaseThresholdIndexes = {}

    -- Index the active phase once. The refresh ticker only needs to advance
    -- each unit's cursor instead of rebuilding previous/next tables every tick.
    for _, entry in ipairs(state.thresholds) do
        if (tonumber(entry.phase) or 1) == phase then
            local unit = entry.unit or "boss1"
            local thresholds = state.phaseThresholds[unit]
            if not thresholds then
                thresholds = {}
                state.phaseThresholds[unit] = thresholds
            end
            thresholds[#thresholds + 1] = entry
        end
    end

    state.samples = state.samples or {}
    state.sampleCache = state.sampleCache or {}

    local function RefreshPhaseSamples()
        if self.PaceComparisonState ~= state then return end
        local now = GetTime()
        local phaseStart = self.PhaseSwapTime or now
        local elapsed = now - phaseStart
        for unit in pairs(state.samples) do
            state.samples[unit] = nil
        end

        for unit, thresholds in pairs(state.phaseThresholds) do
            local index = state.phaseThresholdIndexes[unit] or 0
            while index < #thresholds and (tonumber(thresholds[index + 1].time) or 0) <= elapsed do
                index = index + 1
            end
            state.phaseThresholdIndexes[unit] = index

            local previous = thresholds[index]
            local nextThreshold = thresholds[index + 1]
            local expected
            if previous and nextThreshold and nextThreshold.time ~= previous.time then
                local progress = (elapsed - previous.time) / (nextThreshold.time - previous.time)
                expected = previous.expected + ((nextThreshold.expected - previous.expected) * progress)
            elseif previous then
                expected = previous.expected
            elseif nextThreshold then
                expected = nextThreshold.expected
            end

            if expected and (UnitExists(unit) or self.PaceComparisonPreview) then
                expected = math.max(0, math.min(expected, 100))
                local sample = state.sampleCache[unit]
                if sample then
                    sample.expected = expected
                else
                    sample = CreatePaceComparisonSample(unit, expected)
                    state.sampleCache[unit] = sample
                end
                state.samples[unit] = sample
            end
        end

        self:RefreshPaceComparisonDisplay()
    end

    RefreshPhaseSamples()
    self.PaceComparisonTicker = C_Timer.NewTicker(NSRT.PaceComparison.Display.RefreshInterval, RefreshPhaseSamples)
end

function NSI:StartPaceComparison(encID, diff)
    encID = tonumber(encID) or self.EncounterID
    local allowedDifficulty = 16
    local _, _, instanceDifficultyID = GetInstanceInfo()
    diff = instanceDifficultyID or diff or self:DifficultyCheck({allowedDifficulty})
    if diff ~= allowedDifficulty then
        self:StopPaceComparison()
        return
    end

    local bossSettings = GetPaceComparisonBossSettings(encID)
    if not bossSettings or not bossSettings.enabled then
        self:StopPaceComparison()
        return
    end

    local thresholds = CopyThresholds(bossSettings.thresholds)
    if #thresholds == 0 then
        self:StopPaceComparison()
        return
    end

    self.PaceComparisonActive = true
    self.PaceComparisonState = {
        encID = encID,
        thresholds = thresholds,
        samples = {},
    }
    self:RefreshPaceComparisonColorCache()

    self:CreatePaceComparisonFrame():Show()
    self:UpdatePaceComparisonFrameStyle()
    self:SchedulePaceComparisonPhase(self.Phase or 1, encID)
end

function NSI:StopPaceComparison()
    self.PaceComparisonActive = false
    self.PaceComparisonState = nil
    self:CancelPaceComparisonTimers()
    if self.PaceComparisonFrame then
        self.PaceComparisonFrame:Hide()
    end
end

function NSI:OnPaceComparisonPhase(phase, encID, testrun)
    if testrun or not self.PaceComparisonActive then return end
    if encID ~= (self.PaceComparisonState and self.PaceComparisonState.encID) then return end
    C_Timer.After(0, function()
        if self.PaceComparisonActive and self.PaceComparisonState and self.PaceComparisonState.encID == encID then
            self:SchedulePaceComparisonPhase(phase, encID)
        end
    end)
end

function NSI:PreviewPaceComparison()
    self.PaceComparisonPreview = not self.PaceComparisonPreview
    local frame = self:CreatePaceComparisonFrame()
    if self.PaceComparisonPreview then
        self.PaceComparisonActive = true
        self:RefreshPaceComparisonColorCache()
        self.PaceComparisonState = {
            encID = NSRT.PaceComparison.SelectedBoss or 0,
            maxHealth = {boss1 = 200000000, boss2 = 50000000},
            thresholds = {
                { phase = 1, time = 0, unit = "boss1", expected = 80 },
                { phase = 1, time = 0, unit = "boss2", expected = 65 },
            },
            samples = {
                boss1 = CreatePaceComparisonSample("boss1", 80),
                boss2 = CreatePaceComparisonSample("boss2", 65),
            },
        }
        self:UpdatePaceComparisonFrameStyle()
        self:RefreshPaceComparisonDisplay()
        self:MakeDraggable(frame, NSRT.PaceComparison.Display, true)
        frame.GearButton:Show()
    else
        self:MakeDraggable(frame, NSRT.PaceComparison.Display, false)
        frame.GearButton:Hide()
        if frame.SettingsWindow then frame.SettingsWindow:Hide() end
        self.PaceComparisonActive = false
        self.PaceComparisonState = nil
        frame:Hide()
    end
end

NSI.RegisterCallback("NSRT_PaceComparison", "NSRT_PHASE", function(_, phase, encID, testrun)
    NSI:OnPaceComparisonPhase(phase, encID, testrun)
end)
