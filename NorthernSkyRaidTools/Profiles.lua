-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local _, NSI = ...

local function CopyAuraTrackingSetting(source, target, key)
    if source and target and source[key] ~= nil then
        target[key] = source[key]
    end
end

local function CopyPrivateAuraSettingsToAuraTracking(source, target)
    if not source or not target or source.enabled ~= true then return end
    for _, key in ipairs({
        "Spacing",
        "Limit",
        "GrowDirection",
        "enabled",
        "Width",
        "Height",
        "Anchor",
        "relativeTo",
        "xOffset",
        "yOffset",
        "HideTooltip",
        "HideDurationText",
    }) do
        CopyAuraTrackingSetting(source, target, key)
    end
    if source.HideBorder ~= nil then
        target.DispelBorderMode = source.HideBorder and "None" or "ColoredWithIcon"
    end
    if source.StackScale then
        local fontSize = math.max(6, math.floor((source.StackScale * 16) + 0.5))
        target.DurationFontSize = fontSize
        target.StackFontSize = fontSize
    end
end

local AuraTrackingBuiltinDefaultOverrides = {
    Player = {
        Name = "Player Debuffs",
        builtin = "Player",
        HideLongDurationAuras = false,
        ShowWhitelistedPlayerBuffs = true,
        DispelBorderMode = "ColoredWithIcon",
        DispelBorderSize = 3,
    },
    Tank = {
        Name = "Co-Tank Debuffs",
        builtin = "Tank",
        GrowDirection = "LEFT",
        xOffset = -242,
        yOffset = -590,
        NameEnabled = true,
        Unit = "cotank",
        OnlyShowFirstTank = false,
        MultiTankGrow = "RIGHT",
        MultiTankXOffset = 500,
        MultiTankYOffset = 0,
        HideLongDurationAuras = false,
        DispelBorderMode = "ColoredWithIcon",
        DispelBorderSize = 3,
    },
    External = {
        Name = "External & Immunity",
        builtin = "External",
        Width = 120,
        Height = 120,
        GrowDirection = "UP",
        xOffset = 319,
        yOffset = 152,
        DurationFontSize = 50,
        StackFontSize = 50,
        HideStackText = true,
        HideTooltip = true,
        IncludeImmunities = true,
        NameEnabled = true,
        NamePosition = "LEFT",
        NameXOffset = 0,
        NameYOffset = 0,
    },
    AuraMatrix = {
        Name = "Aura Matrix",
        builtin = "AuraMatrix",
        enabled = false,
        DisableTargetTracking = false,
        Width = 20,
        Height = 20,
        Anchor = "TOPLEFT",
        relativeTo = "TOPLEFT",
        xOffset = 300,
        yOffset = -50,
        HideTooltip = true,
        HideDurationText = true,
        DispelBorderSize = 1,
        DurationFontSize = 8,
        StackFontSize = 8,
        NameFontSize = 10,
        NameYOffset = 1,
    },
}

function NSI:GetDefaultAuraTrackingSettings(settingsKey)
    local overrides = AuraTrackingBuiltinDefaultOverrides[settingsKey]
    if overrides then return self:CreateAuraTrackingSettingsDefaults(overrides) end
    local settings = self:GetAuraTrackingSettings(settingsKey)
    if settings and self.AuraTrackingBossBuiltins[settings.builtin] then
        return self:CreateBuiltinAuraTrackingSettings(settings.builtin)
    end
end

function NSI:ResetBuiltinAuraTracking(settingsKey)
    local settings = self:GetAuraTrackingSettings(settingsKey)
    local defaults = self:GetDefaultAuraTrackingSettings(settingsKey)
    if not settings or not settings.builtin or not defaults then return end
    for key in pairs(settings) do
        settings[key] = nil
    end
    for key, value in pairs(defaults) do
        settings[key] = value
    end
    self:InitAuraTracking(false, true)
    self:RefreshAuraTrackingUI()
end

function NSI:ConvertPrivateAuraSettingsToAuraTracking()
    if NSRT.PASounds then
        if NSRT.PASounds.UseDefaultPASounds ~= nil then
            NSRT.AuraSounds.UseDefaultRaidAuraSounds = NSRT.PASounds.UseDefaultPASounds
        end
        if NSRT.PASounds.UseDefaultMPlusPASounds ~= nil then
            NSRT.AuraSounds.UseDefaultDungeonAuraSounds = NSRT.PASounds.UseDefaultMPlusPASounds
        end
    end
    CopyPrivateAuraSettingsToAuraTracking(NSRT.PASettings, NSRT.AuraTrackingSettings.Player)
    CopyPrivateAuraSettingsToAuraTracking(NSRT.PATankSettings, NSRT.AuraTrackingSettings.Tank)
    NSRT.ReminderSettings.BarSettings.HideTimerText = nil
    NSRT.ReminderSettings.TextSettings.HideTimerText = nil
    NSRT.ReminderSettings.CircleSettings.HideTimerText = nil
    NSRT.PASettings = nil
    NSRT.PATankSettings = nil
    NSRT.PARaidSettings = nil
    NSRT.PATextSettings = nil
    NSRT.PASounds = nil
end

function NSI:RunProfileMigrations()
    local profileVersion = tonumber(NSRT.ProfileVersion) or 0
    if profileVersion < 2 then
        self:ConvertPrivateAuraSettingsToAuraTracking()
        NSRT.ProfileVersion = 2
    end
end

function NSI:AddMissingDefaults()
    local defaults = {
        -- Saved data tables (user-populated, empty by default)
        NickNames = {},
        Reminders = {},
        PersonalReminders = {},
        PersonalReminderSpecs = {},
        InviteList = {},
        AssignmentSettings = {},
        CooldownList = {},
        AuraSounds = {
            UseDefaultRaidAuraSounds = false,
            UseDefaultDungeonAuraSounds = false,
            SoundChannel = "Master",
            CustomGroups = {},
            CustomCategories = {},
            NextCustomCategoryID = 1,
        },
        AuraGlows = {
            Custom = {},
            Builtins = {},
            UseBuiltinAuraGlows = false,
            UI = {},
            Groups = {},
        },
        PhaseTimings = {},

        -- Active reminder persistence
        ActiveReminder = nil,
        ActivePersonalReminder = {},
        ActivePersonalReminderSpecs = {},
        StoredSharedReminder = nil,
        StoredPersonalReminder = {},

        -- NSUI / timeline window
        NSUI = {
            scale = 1,
            timeline_window = {
                scale = 1,
            },
            AutoComplete = {
                Addon = {},
            },
            reminders_frame = {},
        },

        -- General Settings
        Settings = {
            RaidPractice = "Guild",
            PracticeReminders = true,
            PracticeAlerts = true,
            Language = "Auto",
            GlobalFont = "Expressway",
            GlobalFontSize = 20,
            GlobalEncounterFontSize = 20,
            GlobalFontFlags = "SLUG, OUTLINE",
            MyNickName = nil,
            ShareNickNames = 4,
            AcceptNickNames = 4,
            GlobalNickNames = false,
            TTS = true,
            TTSVolume = 50,
            TTSVoice = 1,
            TTSOverlap = true,
            MuteDialogueForTTS = false,
            Minimap = {hide = false},
            VersionCheckPresets = {},
            CooldownThreshold = 20,
            MissingRaidBuffs = true,
            CheckCooldowns = false,
            UnreadyOnCooldown = false,
            Debug = false,
            GenericDisplay = {
                Anchor = "CENTER",
                relativeTo = "CENTER",
                xOffset = -200,
                yOffset = 400,
            },
        },

        Alerts = {
            ReloeReminders = false,
            Language = "Auto",
            Groups = {},
        },

        -- Reminder Settings
        ReminderSettings = {
            enabled = true,
            PersNote = true,
            SpellTTS = true,
            TextTTS = true,
            TTSOverSoundfile = false,
            SpellDuration = 10,
            TextDuration = 10,
            SpellCountdown = 0,
            TextCountdown = 0,
            SpellDisplayType = "Icon",
            SpellName = true,
            SpellTTSTimer = 5,
            TextTTSTimer = 5,
            AutoShare = false,
            OnlyReceiveGuild = false,
            OverwriteSharedNoteOnImport = false,
            OverwritePersonalNoteOnImport = false,
            NoteCountdown = false,
            ClearOnKill = true,
            PersonalReminderFrame = {
                enabled = true,
                Width = 500,
                Height = 600,
                Anchor = "TOPLEFT",
                relativeTo = "TOPLEFT",
                xOffset = 500,
                yOffset = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 14,
                BGcolor = { 0, 0, 0, 0.3 },
            },
            ReminderFrame = {
                enabled = false,
                Width = 500,
                Height = 600,
                Anchor = "TOPLEFT",
                relativeTo = "TOPLEFT",
                xOffset = 0,
                yOffset = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 14,
                BGcolor = { 0, 0, 0, 0.3 },
            },
            ExtraReminderFrame = {
                enabled = false,
                Width = 500,
                Height = 600,
                Anchor = "TOPLEFT",
                relativeTo = "TOPLEFT",
                xOffset = 0,
                yOffset = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 14,
                BGcolor = { 0, 0, 0, 0.3 },
            },
            IconSettings = {
                GrowDirection = "Down",
                Anchor = "CENTER",
                relativeTo = "CENTER",
                Sticky = 5,
                textColors = { 1, 1, 1, 1 },
                borderColors = { 0, 0, 0, 1 },
                xOffset = -500,
                yOffset = 400,
                xTextOffset = 0,
                yTextOffset = 0,
                xTimer = 0,
                yTimer = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 30,
                TimerFontSize = 40,
                Width = 80,
                Height = 80,
                Spacing = -1,
                Glow = 0,
                Zoom = 0,
                HideTimerText = false,
                HideSwipe = false,
                Decimals = 3,
            },
            BarSettings = {
                GrowDirection = "Up",
                TextFormat = "%text",
                TimerFormat = "%p",
                HiddenTextFormat = "%text",
                HiddenTimerFormat = "",
                Anchor = "CENTER",
                relativeTo = "CENTER",
                Sticky = 5,
                Width = 300,
                Height = 40,
                xIcon = 0,
                yIcon = 0,
                textColors = { 1, 1, 1, 1 },
                barColors = { 1, 0, 0, 1 },
                backgroundColors = { 0, 0, 0, 0.8 },
                borderColors = { 0, 0, 0, 1 },
                Texture = "Atrocity",
                xOffset = -400,
                yOffset = 0,
                xTextOffset = 2,
                yTextOffset = 0,
                xTimer = -2,
                yTimer = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 22,
                TimerFontSize = 22,
                Spacing = -1,
                Decimals = 3,
            },
            DebuffOverviewSettings = {
                NameLength = 12,
                GrowDirection = "Up",
                Anchor = "LEFT",
                relativeTo = "LEFT",
                xOffset = 100,
                yOffset = 0,
                Width = 300,
                Height = 40,
                IconPosition = "Left",
                textColors = { 1, 1, 1, 1 },
                barColors = { 1, 0, 0, 1 },
                backgroundColors = { 0, 0, 0, 0.8 },
                borderColors = { 0, 0, 0, 1 },
                Texture = "Atrocity",
                xTextOffset = 2,
                yTextOffset = 0,
                xTimer = -2,
                yTimer = 0,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 22,
                TimerFontSize = 22,
                Spacing = -1,
            },
            TextSettings = {
                textColors = { 1, 1, 1, 1 },
                TextFormat = "%icon%text (%p)",
                HiddenTextFormat = "%icon%text",
                GrowDirection = "Up",
                Anchor = "CENTER",
                relativeTo = "CENTER",
                Sticky = 0,
                xOffset = 0,
                yOffset = 200,
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 50,
                Spacing = 1,
                Decimals = 3,
            },
            CircleSettings = {
                GrowDirection = "Up",
                TextFormat = "%icon%text (%p)",
                HiddenTextFormat = "%icon%text",
                Anchor = "CENTER",
                relativeTo = "CENTER",
                Sticky = 0,
                xOffset = 0,
                yOffset = -200,
                textColors = { 1, 1, 1, 1 },
                ringColors = { 1, 1, 1, 1 },
                Size = 80,
                Texture = [[Interface\AddOns\NorthernSkyRaidTools\Media\Textures\circle_8px.png]],
                Font = "Expressway",
                FontFlags = "SLUG, OUTLINE",
                FontSize = 18,
                TextPosition = "Top",
                xTextOffset = 0,
                yTextOffset = 4,
                Spacing = 5,
                showBackground = false,
                Decimals = 3,
            },
            UnitIconSettings = {
                Position = "CENTER",
                xOffset = 0,
                yOffset = 0,
                Width = 25,
                Height = 25,
            },
            GlowSettings = {
                colors = { 0, 1, 0, 1 },
                Lines = 10,
                Frequency = 0.2,
                Length = 10,
                Thickness = 4,
                xOffset = 0,
                yOffset = 0,
            },
        },

        SharedNotes = {

        },

        PersonalNotes = {

        },

        AuraTrackingSettings = {
            UseBuiltinAuraTrackings = false,
            UI = {
                Selected = "Player",
                StyleCopySource = "Player",
            },
            Player = self:GetDefaultAuraTrackingSettings("Player"),
            Tank = self:GetDefaultAuraTrackingSettings("Tank"),
            External = self:GetDefaultAuraTrackingSettings("External"),
            AuraMatrix = self:GetDefaultAuraTrackingSettings("AuraMatrix"),
            Custom = {},
            Groups = {
                ["Built-in"] = { collapsed = false },
                ["Aura Matrix"] = { collapsed = false },
            },
        },
        PaceComparison = {
            SelectedBoss = 0,
            NewThreshold = {
                phase = 1,
                time = 0,
                unit = "boss1",
                expected = 100,
            },
            Display = {
                Anchor = "CENTER",
                relativeTo = "CENTER",
                xOffset = -400,
                yOffset = 400,
                Font = "Expressway",
                FontSize = 28,
                FontFlags = "SLUG, OUTLINE",
                LineSpacing = 4,
                RefreshInterval = 1,
                Mode = "Percentage",
                AheadColor = {0, 1, 0, 1},
                CloseBehindColor = {1, 1, 0, 1},
                BehindColor = {1, 0.5, 0, 1},
                FarBehindColor = {1, 0, 0, 1},
            },
            Bosses = {},
        },

        -- Ready Check Settings
        ReadyCheckSettings = {
            AssignedSpellCheck = false,
            RaidBuffCheck = false,
            SoulstoneCheck = false,
            CraftedCheck = false,
            EnchantCheck = false,
            GemCheck = false,
            ItemLevelCheck = false,
            RepairCheck = false,
            TierCheck = false,
            MissingItemCheck = false,
            GatewayShardCheck = false,
            SkipGatewayKeybindCheck = false,
            SourceOfMagicCheck = false,
            BlisteringScalesCheck = false,
            SymbioticRelationshipCheck = false,
            ConsumablesDisplay = true,
        },

        -- QoL Settings
        QoL = {
            GatewayUseableDisplay = false,
            ResetBossDisplay = false,
            LootBossReminder = false,
            AutoRepair = false,
            AutoInvite = false,
            AutoInviteKeywords = "inv",
            AutoInviteGuildOnly = true,
            AutoPromote = false,
            AutoPromoteOfficers = true,
            AutoPromoteNames = "",
            AutoPromoteRankIndex = 1,
            AutoInviteGuildRankIndex = 1,
            AutoAcceptGuildInvite = false,
            AddSpellIDToTooltips = false,
            ConsumableNotificationDurationSeconds = 5,
            ConsumableNotificationTTS = false,
            TextDisplay = {
                Anchor = "CENTER",
                relativeTo = "CENTER",
                xOffset = 0,
                yOffset = 0,
                FontSize = 30,
                FontFlags = "SLUG, OUTLINE",
            },
        },

        -- Player Stats Display
        PlayerStatsDisplay = {
            enabled = false,
            Anchor = "CENTER",
            relativeTo = "CENTER",
            CustomAnchorFrame = "UIParent",
            xOffset = 0,
            yOffset = 250,
            FrameStrata = "MEDIUM",
            TextFont = "Expressway",
            TextFontFlags = "OUTLINE",
            TextAlign = "CENTER",
            FontSize = 14,
            Stats = { Crit = true, Haste = true, Mastery = true },
            TextColor = { 1, 1, 1, 1 },
        },

        -- Break Timer
        BreakTimer = {
            enabled = true,
            ListenToBossMods = false,
            Anchor = "CENTER",
            relativeTo = "CENTER",
            xOffset = 0,
            yOffset = 200,
            Width = 300,
            Height = 40,
            Texture = "Atrocity",
            Font = "Expressway",
            FontSize = 22,
            FontFlags = "SLUG, OUTLINE",
            barColors = { 0.29, 0.67, 0.78, 1 },
            backgroundColors = { 0, 0, 0, 0.8 },
            borderColors = { 0, 0, 0, 1 },
            textColors = { 1, 1, 1, 1 },
            ShowMeme = false,
            MemeSize = 128,
            PlaySound = false,
            AnnounceChat = true,
            Sound = "|cFF4BAAC8Break|r",
            SendRaidWarning = false,
        },

        -- Encounter Alerts
        EncounterAlerts = {
            [3176] = {},
            [3177] = {},
            [3178] = {},
            [3179] = {},
            [3180] = {},
            [3181] = {},
            [3182] = {},
            [3183] = {},
            [3306] = {},
        },

        -- Interrupt Display
        InterruptSettings = {
            ShowBar = false,
            Anchor = "CENTER",
            relativeTo = "CENTER",
            xOffset = -600,
            yOffset = 400,
            Width = 100,
            Height = 100,
            NumberxOffset = 0,
            NumberyOffset = 0,
            NumberAnchor = "CENTER",
            NumberRelativeTo = "CENTER",
            NamexOffset = 0,
            NameyOffset = 10,
            NameAnchor = "BOTTOM",
            NameRelativeTo = "TOP",
            NumberFont = "Expressway",
            NumberFontFlags = "OUTLINE",
            NumberFontSize = 60,
            NameFont = "Expressway",
            NameFontFlags = "OUTLINE",
            NameFontSize = 30,
            InterruptSound = "|cFF4BAAC8Interrupt|r",
            InterruptNowColor = {0, 1, 0, 1},
            InterruptNowTextColor = {1, 0, 0, 1},
            InterruptNextColor = {1, 1, 0, 1},
            InterruptNextTextColor = {1, 0, 0, 1},
            InterruptDefaultColor = {1, 0, 0, 1},
            InterruptDefaultTextColor = {1, 1, 1, 1},
        },
        Profiles = {},
        ProfileKeys = {},
        CurrentProfile = "default",
        MainProfile = "default",
        ProfileVersion = 0,

        AutoLoadNote = {},
        HasNewAlertStructure = true,
    }
    if not NSRT then
        NSRT = {}
    end
    if not NSRT.HasNewAlertStructure then
        NSRT.HasNewAlertStructure = true
        NSRT.EncounterAlerts = {}
    end
    for k, v in pairs(NSRT.EncounterAlerts or {}) do
        if v.enabled ~= nil then
            v.enabled = nil
        end
    end
    for k, v in pairs(defaults) do
        if NSRT[k] == nil then
            NSRT[k] = v
        elseif type(v) == "table" then
            if type(NSRT[k]) == "table" then
                self:AddMissingTableDefaults(NSRT[k], v)
            else
                NSRT[k] = v
            end
        end
    end
    self:RunProfileMigrations()
    self:ApplyDefaultPaceComparisonData()
    self:UpdateGameSoundMute()
end

function NSI:AddMissingTableDefaults(NSRTTable, defaultsTable)
    for k, v in pairs(defaultsTable) do
        if NSRTTable[k] == nil then
            NSRTTable[k] = v
        elseif type(v) == "table" then
            if type(NSRTTable[k]) == "table" then
                self:AddMissingTableDefaults(NSRTTable[k], v)
            else
                NSRTTable[k] = v
            end
        end
    end
end

local ignored = {
    ["Profiles"]         = true,
    ["ProfileKeys"]      = true,
    ["CurrentProfile"]   = true,
    ["MainProfile"]      = true,
    ["EncounterAlerts"]  = true,
    ["Season3AlertsReset"] = true,
    ["EncounterAlertTranslationRevision"] = true,
    ["AuraTrackingSettings"] = true,
    ["AuraGlows"] = true,
    ["AuraSounds"]       = true,
    ["NickNames"]        = true,
    ["GameSoundMute"]    = true,
}

local ProfileNoteKeys = {
    PersonalReminders = true,
    Reminders = true,
    PersonalNotes = true,
    SharedNotes = true,
    ActivePersonalReminder = true,
    PersonalReminderSpecs = true,
    ActivePersonalReminderSpecs = true,
    StoredPersonalReminder = true,
    StoredSharedReminder = true,
}

local ProfileSharedDataKeys = {
    EncounterAlerts = true,
    AuraSounds = true,
    AuraTrackingSettings = true,
    AuraGlows = true,
}

local function CopyProfileValue(key, value)
    local copy = type(value) == "table" and CopyTable(value) or value
    if key == "Settings" and type(copy) == "table" then
        copy.MyNickName = nil
    end
    return copy
end

function NSI:GetProfileKey()
    local CharName, Realm = UnitFullName("player")
    if hasanysecretvalues(CharName, Realm) or not CharName or CharName == "" then return end
    if not Realm or Realm == "" then
        if self:IsForever() then return end
        Realm = GetNormalizedRealmName()
        if not Realm or Realm == "" then return end
    end
    return CharName.."-"..Realm
end

function NSI:SetMainProfile(name, applyToAllCharacters)
    if not NSRT.Profiles[name] then return false end

    NSRT.MainProfile = name
    if applyToAllCharacters then
        for profileKey in pairs(NSRT.ProfileKeys) do
            NSRT.ProfileKeys[profileKey] = name
        end
        self:LoadProfile(name)
    end
    return true
end

local function ActivateProfile(self, name, init)
    local profileKey = self:GetProfileKey()
    if profileKey then
        NSRT.ProfileKeys[profileKey] = name
    end
    NSRT.CurrentProfile = name
    self:AddMissingDefaults()
    if not init and profileKey then self:RestorePersonalReminder() end
    if self.PlayerStatsDisplayInitialized then
        if self.IsPlayerStatsPreview then self:SetPlayerStatsPreview(false) end
        self:InitPlayerStatsDisplay()
        self:RefreshAuraTrackingUI()
    end
    self:SaveProfile()
end

function NSI:CreateProfile(name, init)
    if not name then
        name = "default"
    end
    NSRT.Profiles = NSRT.Profiles or {}
    NSRT.ProfileKeys = NSRT.ProfileKeys or {}
    if NSRT.Profiles[name] then
        self:LoadProfile(name)
        return
    end
    NSRT.Profiles[name] = {}
    self:SaveProfile()
    if name ~= "default" then
        for k, v in pairs(NSRT) do
            if not ignored[k] then
                NSRT[k] = nil
            end
        end
    end
    ActivateProfile(self, name, init)
end

function NSI:LoadProfile(name, skipsave, init)
    if not skipsave then self:SaveProfile() end
    if NSRT.Profiles[name] then
        NSRT.PersonalReminderSpecs = {}
        NSRT.ActivePersonalReminderSpecs = {}
        for k, v in pairs(NSRT.Profiles[name]) do
            if not ignored[k] then
                local myNickName = k == "Settings" and NSRT.Settings and NSRT.Settings.MyNickName
                NSRT[k] = CopyProfileValue(k, v)
                if myNickName and k == "Settings" and type(NSRT.Settings) == "table" then
                    NSRT.Settings.MyNickName = myNickName
                end
            end
        end
        ActivateProfile(self, name, init)
    end
end

function NSI:SaveProfile()
    if NSRT.CurrentProfile then
        NSRT.Profiles[NSRT.CurrentProfile] = {}
        for k, v in pairs(NSRT) do
            if not ignored[k] then
                NSRT.Profiles[NSRT.CurrentProfile][k] = CopyProfileValue(k, v)
            end
        end
    end
end

function NSI:DeleteProfile(name, allowdefault)
    if name == "default" and not allowdefault then return end
    if NSRT.Profiles[name] then
        NSI:Print("deleting profile " .. tostring(name))
        NSRT.Profiles[name] = nil
    end
    for k, profileName in pairs(NSRT.ProfileKeys) do
        if profileName == name then
            NSRT.ProfileKeys[k] = nil
        end
    end
    if name == NSRT.CurrentProfile then
        NSRT.CurrentProfile = nil
        self:LoadMyProfile()
    end
end

function NSI:ResetProfile(name)
    self:DeleteProfile(name, true)
    self:CreateProfile(name)
end

function NSI:CopyFromProfile(name)
    if not NSRT.CurrentProfile then return end
    if NSRT.Profiles[name] then
        NSRT.Profiles[NSRT.CurrentProfile] = CopyTable(NSRT.Profiles[name])
        self:LoadProfile(NSRT.CurrentProfile, true)
    end
end

function NSI:ExportProfileString(includeSharedData, profileName)
    profileName = profileName or NSRT.CurrentProfile
    if profileName == NSRT.CurrentProfile then
        self:SaveProfile()
    end

    local profileData = NSRT.Profiles[profileName]
    if not profileData then return nil end
    local exportData = {}
    for key, value in pairs(profileData) do
        if not ignored[key] then
            exportData[key] = CopyProfileValue(key, value)
        end
    end
    local exportTable = {
        profileName = profileName,
        mainProfile = NSRT.MainProfile,
        data = exportData,
    }
    if includeSharedData then
        local sharedData = {}
        for key in pairs(ProfileSharedDataKeys) do
            sharedData[key] = CopyProfileValue(key, NSRT[key])
        end
        exportTable.sharedData = sharedData
    end
    return self:EncodeExportData(exportTable, "Profile")
end

function NSAPI:ExportProfile(profileKey, includeExtraData)
    return NSI:ExportProfileString(includeExtraData == true, profileKey)
end

function NSAPI:ImportProfile(profileString, profileKey)
    if type(profileString) ~= "string" or profileString == "" then return false end
    if profileKey ~= nil and (type(profileKey) ~= "string" or profileKey == "") then return false end

    if NSI:LoadUI() then
        return NSI.NSUI.import_string_popup:ImportProfileFromAPI(profileString, profileKey)
    end

    if NSI.NSUI and NSI.NSUI.Initializing then
        NSI.PendingProfileImport = { string = profileString, profileKey = profileKey }
        return true
    end

    return false
end

function NSAPI:DecodeProfileString(profileString)
    local exportTable = NSI:DecodeExportData(profileString, "Profile")
    if type(exportTable) ~= "table" or type(exportTable.data) ~= "table" then return nil end
    return CopyTable(exportTable.data)
end

function NSAPI:SetProfile(profileKey)
    if not NSAPI:ProfileExists(profileKey) then return false end
    NSI:LoadProfile(profileKey)
    return true
end

function NSAPI:GetProfileKeys()
    local profileKeys = {}
    for profileKey in pairs(NSRT.Profiles) do
        profileKeys[profileKey] = true
    end
    return profileKeys
end

function NSAPI:GetProfileAssignments()
    return CopyTable(NSRT.ProfileKeys)
end

function NSAPI:GetCurrentProfileKey()
    return NSRT.CurrentProfile
end

function NSAPI:OpenConfig()
    if NSI:LoadUI(true, "General") then
        NSI.NSUI:Show()
        NSI.NSUI.MenuFrame:SelectTabByName("General")
        return true
    end
    return NSI.NSUI and NSI.NSUI.Initializing == true
end

function NSAPI:CloseConfig()
    if not NSI.NSUI then return false end
    NSI.NSUI.PendingShow = false
    NSI.NSUI:Hide()
    return true
end

function NSAPI:ProfileExists(name)
    return name and NSRT.Profiles and NSRT.Profiles[name] ~= nil
end

function NSAPI:DeleteProfile(name)
    if not name then return false end
    if not NSRT.Profiles or not NSRT.Profiles[name] then
        return false
    end

    NSI:DeleteProfile(name)
    return true
end

function NSAPI:SetMainProfile(name)
    if not name then return false end
    if not NSRT.Profiles or not NSRT.Profiles[name] then
        return false
    end

    NSI:SetMainProfile(name)
    return true
end

function NSAPI:ImportProfileString(importString, name, allowSharedData, ignoreSharedData) -- name is optional
    local exportTable = NSI:DecodeExportData(importString, "Profile")
    if type(exportTable) ~= "table" then return nil end
    local sharedData = type(exportTable.sharedData) == "table" and exportTable.sharedData or nil
    if sharedData and next(sharedData) and not allowSharedData then
        if ignoreSharedData then
            sharedData = nil
        else
            return nil, "shared_data"
        end
    end
    local name = name or exportTable.profileName or "Imported"
    local function EnsureUniqueName(name)
        if NSRT.Profiles[name] then
            name = name .. " 2"
            return EnsureUniqueName(name)
        end
        return name
    end
    name = EnsureUniqueName(name)
    NSRT.Profiles[name] = {}
    if type(exportTable.data) == "table" then
        for key, value in pairs(exportTable.data) do
            if not ignored[key] then
                NSRT.Profiles[name][key] = CopyProfileValue(key, value)
            end
        end
    end
    NSI:LoadProfile(name)
    if sharedData then
        for key in pairs(ProfileSharedDataKeys) do
            if sharedData[key] ~= nil then
                NSRT[key] = CopyProfileValue(key, sharedData[key])
            end
        end
        NSI:AddMissingDefaults()
        if sharedData.EncounterAlerts then
            NSI:TranslateAllEncounterAlerts()
            NSI:FireCallback("NSRT_ALERT_FULL_UPDATE")
        end
        if sharedData.AuraSounds then
            NSI:RebuildAuraSounds()
        end
        if sharedData.AuraTrackingSettings then
            NSI:InitAuraTracking()
            NSI:RefreshAuraTrackingUI()
        end
        if sharedData.AuraGlows then
            NSI:RefreshAuraGlows()
            NSI:RefreshAuraGlowsUI()
        end
    end
    return name
end

function NSAPI:OverrideProfile(importString, name, options)
    if not name then
        return nil, "missing_name"
    end

    if not NSAPI:ProfileExists(name) then
        return nil, "profile_not_found"
    end

    local exportTable = NSI:DecodeExportData(importString, "Profile")
    if type(exportTable) ~= "table" then
        return nil, "invalid_import"
    end

    options = options or {}

    local sharedData = type(exportTable.sharedData) == "table" and exportTable.sharedData or nil
    if sharedData and next(sharedData) and not options.allowSharedData then
        if options.ignoreSharedData then
            sharedData = nil
        else
            return nil, "shared_data"
        end
    end

    local preserved = {}

    -- Preserve existing notes if requested.
    if options.preserveNotes then
        local source = name == NSRT.CurrentProfile and NSRT or NSRT.Profiles[name]

        for key in pairs(ProfileNoteKeys) do
            if source[key] ~= nil then
                preserved[key] = CopyProfileValue(key, source[key])
            end
        end
    end


    -- Build the new profile from export
    local importedProfile = {}

    if type(exportTable.data) == "table" then
        for key, value in pairs(exportTable.data) do
            if not ignored[key] then
                importedProfile[key] = CopyProfileValue(key, value)
            end
        end
    end

    -- Restore preserved notes
    for key, value in pairs(preserved) do
        importedProfile[key] = value
    end

    NSRT.Profiles[name] = importedProfile
    NSI:LoadProfile(name, true)

    -- Apply shared data if explicitly allowed
    if sharedData then
        for key in pairs(ProfileSharedDataKeys) do
            if sharedData[key] ~= nil then
                NSRT[key] = CopyProfileValue(key, sharedData[key])
            end
        end

        NSI:AddMissingDefaults()

        if sharedData.EncounterAlerts ~= nil then
            NSI:TranslateAllEncounterAlerts()
            NSI:FireCallback("NSRT_ALERT_FULL_UPDATE")
        end

        if sharedData.AuraSounds ~= nil then
            NSI:RebuildAuraSounds()
        end

        if sharedData.AuraTrackingSettings ~= nil then
            NSI:InitAuraTracking()
            NSI:RefreshAuraTrackingUI()
        end
        if sharedData.AuraGlows ~= nil then
            NSI:RefreshAuraGlows()
            NSI:RefreshAuraGlowsUI()
        end
    end

    return name
end

function NSI:ExportAlertsString(encID, diffID)
    local source = encID and NSRT.EncounterAlerts[encID] or NSRT.EncounterAlerts
    local encounterAlerts
    if diffID then
        encounterAlerts = {}
        if encID then
            local diffTable = source and source[diffID]
            if diffTable then
                encounterAlerts[encID] = { [diffID] = diffTable }
            end
        else
            for eid, encTable in pairs(source or {}) do
                if self.BossNames[eid] and type(encTable) == "table" and encTable[diffID] then
                    encounterAlerts[eid] = { [diffID] = encTable[diffID] }
                end
            end
        end
    else
        encounterAlerts = source or {}
    end
    local exportTable = {
        version         = 1,
        type            = "alerts",
        encID           = encID,
        diffID          = diffID,
        encounterAlerts = encounterAlerts,
    }
    return self:EncodeExportData(exportTable, "EncounterAlert")
end

function NSI:ExportSingleAlertString(alertType, encID, diffID, alertKey, data)
    local exportTable = {
        version   = 1,
        type      = "single_alert",
        alertType = alertType,
        encID     = encID,
        diffID    = diffID,
        alertKey  = alertKey,
        data      = data,
    }
    return self:EncodeExportData(exportTable, "EncounterAlert")
end

function NSI:ExportGroupString(encID, groupName, diffID)
    if not encID or not groupName then return nil end
    local encounterAlerts = {}
    local encTable = encID and NSRT.EncounterAlerts and NSRT.EncounterAlerts[encID]
    if not encTable then return nil end
    for did, diffTable in pairs(encTable) do
        if (not diffID) or did == diffID then
            for key, alert in pairs(diffTable or {}) do
                if alert.group and alert.group == groupName then
                    encounterAlerts[encID] = encounterAlerts[encID] or {}
                    encounterAlerts[encID][did] = encounterAlerts[encID][did] or {}
                    encounterAlerts[encID][did][key] = alert
                end
            end
        end
    end
    local gk = tostring(encID) .. "|" .. groupName
    local exportTable = {
        version         = 1,
        type            = "alert_group",
        groupName       = groupName,
        groupEncID      = encID,
        diffID          = diffID,
        groupMeta       = (NSRT.Alerts and NSRT.Alerts.Groups and NSRT.Alerts.Groups[gk]) or {},
        encounterAlerts = encounterAlerts,
    }
    return self:EncodeExportData(exportTable, "EncounterAlert")
end

function NSAPI:ImportAlertsString(importString)
    local t = NSI:DecodeExportData(importString, "EncounterAlert")
    if type(t) ~= "table" then return nil end

    local function ResolveImportedAlertKey(destDiff, alertKey, alert, encID)
        if alert.ReloeReminder then
            NSI:TranslateEncounterAlert(encID, alertKey, alert)
            return alertKey
        end

        local importedID = alert.internalID or alertKey
        local existing = alertKey and destDiff[alertKey]
        if not existing then return alertKey or NSI:UniqueAlertID(destDiff, false) end
        if type(existing) == "table" and not existing.ReloeReminder and existing.internalID == importedID then
            return alertKey
        end

        if importedID then
            for existingKey, existingAlert in pairs(destDiff) do
                if type(existingAlert) == "table" and not existingAlert.ReloeReminder and existingAlert.internalID == importedID then
                    return existingKey
                end
            end
        end
        return NSI:UniqueAlertID(destDiff, false)
    end

    if t.type == "alerts" then
        local count = 0
        NSRT.EncounterAlerts = NSRT.EncounterAlerts or {}
        if t.encID then
            if t.encounterAlerts then
                NSRT.EncounterAlerts[t.encID] = NSRT.EncounterAlerts[t.encID] or {}
                for diffID, diffData in pairs(t.encounterAlerts[t.encID] or t.encounterAlerts or {}) do
                    if (not t.diffID) or diffID == t.diffID then
                        NSRT.EncounterAlerts[t.encID][diffID] = NSRT.EncounterAlerts[t.encID][diffID] or {}
                        local destDiff = NSRT.EncounterAlerts[t.encID][diffID]
                        for k, a in pairs(destDiff) do
                            if type(a) == "table" and a.ReloeReminder then destDiff[k] = nil end
                        end
                        for alertKey, alert in pairs(diffData) do
                            if type(alert) == "table" then
                                local importKey = ResolveImportedAlertKey(destDiff, alertKey, alert, t.encID)
                                destDiff[importKey] = alert
                                count = count + 1
                            end
                        end
                    end
                end
            end
            NSI:FireCallback("NSRT_ALERT_ENCOUNTER_UPDATE", t.encID)
            return count
        end
        if t.encounterAlerts then
            local overwritecount = 0
            for encID, encData in pairs(t.encounterAlerts or {}) do
                NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
                for diffID, diffData in pairs(encData) do
                    if (not t.diffID) or diffID == t.diffID then
                        NSRT.EncounterAlerts[encID][diffID] = NSRT.EncounterAlerts[encID][diffID] or {}
                        local destDiff = NSRT.EncounterAlerts[encID][diffID]
                        for k, a in pairs(destDiff) do
                            if type(a) == "table" and a.ReloeReminder then destDiff[k] = nil end
                        end
                        for alertKey, alert in pairs(diffData) do
                            if type(alert) == "table" then
                                local importKey = ResolveImportedAlertKey(destDiff, alertKey, alert, encID)
                                destDiff[importKey] = alert
                                count = count + 1
                            end
                        end
                    end
                end
            end
            NSI:FireCallback("NSRT_ALERT_FULL_UPDATE")
            return count, overwritecount
        end
        NSI:FireCallback("NSRT_ALERT_FULL_UPDATE")
        return count
    elseif t.type == "single_alert" then
        NSRT.EncounterAlerts = NSRT.EncounterAlerts or {}
        if t.encID and t.diffID then
            NSRT.EncounterAlerts[t.encID] = NSRT.EncounterAlerts[t.encID] or {}
            NSRT.EncounterAlerts[t.encID][t.diffID] = NSRT.EncounterAlerts[t.encID][t.diffID] or {}
            local diffTable = NSRT.EncounterAlerts[t.encID][t.diffID]
            local importKey
            if t.alertKey then
                -- Keep the original key for both Reloe and user alerts so re-imports update in place
                importKey = t.alertKey
            else
                importKey = NSI:UniqueAlertID(diffTable, false)
            end
            if t.data then
                t.data.ReloeReminder = t.alertType == "encounter" and t.data.ReloeReminder or nil
                NSI:TranslateEncounterAlert(t.encID, importKey, t.data)
            end
            diffTable[importKey] = t.data
            NSI:FireCallback("NSRT_ALERT_CHANGED", t.encID, t.diffID, importKey)
            return 1
        end
    elseif t.type == "alert_group" then
        local count = 0
        NSRT.EncounterAlerts = NSRT.EncounterAlerts or {}
        NSRT.Alerts = NSRT.Alerts or {}
        NSRT.Alerts.Groups = NSRT.Alerts.Groups or {}
        if t.groupName then
            NSRT.Alerts.Groups[t.groupName] = t.groupMeta or { collapsed = false }
        end
        local encID = t.groupEncID
        local encData = encID and t.encounterAlerts and t.encounterAlerts[encID]
        if encID and encData then
            NSRT.EncounterAlerts[encID] = NSRT.EncounterAlerts[encID] or {}
            for diffID, diffData in pairs(encData) do
                if (not t.diffID) or diffID == t.diffID then
                    NSRT.EncounterAlerts[encID][diffID] = NSRT.EncounterAlerts[encID][diffID] or {}
                    local destDiff = NSRT.EncounterAlerts[encID][diffID]
                    for alertKey, alert in pairs(diffData) do
                        if type(alert) == "table" then
                            local importKey = ResolveImportedAlertKey(destDiff, alertKey, alert, encID)
                            destDiff[importKey] = alert
                            count = count + 1
                        end
                    end
                end
            end
            NSI:FireCallback("NSRT_ALERT_ENCOUNTER_UPDATE", encID)
        end
        return count
    end
    return nil
end

function NSI:LoadMyProfile()
    local ProfileKey = self:GetProfileKey()
    local ProfileToLoad = "default"
    NSRT = NSRT or {}
    if ProfileKey and NSRT.ProfileKeys and NSRT.ProfileKeys[ProfileKey] then
        ProfileToLoad = NSRT.ProfileKeys[ProfileKey]
    elseif NSRT.MainProfile then
        ProfileToLoad = NSRT.MainProfile
    elseif NSRT.CurrentProfile then
        ProfileToLoad = NSRT.CurrentProfile
    end
    if NSRT.Profiles and NSRT.Profiles[ProfileToLoad] then
        self:LoadProfile(ProfileToLoad, true, true)
    else
        self:CreateProfile("default", true)
    end
end
