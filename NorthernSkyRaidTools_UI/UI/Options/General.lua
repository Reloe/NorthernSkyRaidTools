local addonId = "NorthernSkyRaidTools"
local NSI = _G.NorthernSkyRaidTools
local DF = _G["DetailsFramework"]
local Core = NSI.UI.Core
local NSUI = Core.NSUI
local LDBIcon = Core.LDBIcon
local build_media_options = Core.build_media_options
local build_fontflag_options = Core.build_fontflag_options

-- Languages the addon ships locales for. CJK fonts only exist on a client running that
-- locale, so the native name (and its font) is used only when the client can draw it;
-- every other client sees a plain Latin name that always renders.
local LATIN_FONT = "Fonts\\FRIZQT__.TTF"
local LANGUAGE_CHOICES = {
    { id = "enUS", text = "English (US)", font = LATIN_FONT },
    { id = "deDE", text = "Deutsch",      font = LATIN_FONT },
    { id = "ruRU", text = "Русский",      font = "Fonts\\FRIZQT___CYR.TTF", latin = "Russian" },
    { id = "koKR", native = "한국어",      latin = "Korean" },
    { id = "zhCN", native = "简体中文",    latin = "Chinese (Simplified)" },
    { id = "zhTW", native = "繁體中文",    latin = "Chinese (Traditional)" },
}

local function BuildLanguageValues()
    local clientLocale = GetLocale()
    local values = {}
    for _, lang in ipairs(LANGUAGE_CHOICES) do
        local label, font = lang.text, lang.font
        if lang.native then
            if clientLocale == lang.id then
                label, font = lang.native, STANDARD_TEXT_FONT
            else
                label, font = lang.latin, LATIN_FONT
            end
        end
        values[#values + 1] = {
            label = label,
            value = lang.id,
            font = font,
            onclick = function()
                NSRT.Settings.Language = lang.id
                NSI:ApplySelectedLanguage()
            end,
        }
    end
    return values
end

local function BuildGeneralOptions()
    local tts_text_preview = ""

    return {
        { type = "label", get = function() return "General Options" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") },
        {
            type = "select",
            name = "Language",
            desc = "Language used by the addon's interface and alerts.",
            get = function() return NSI:GetSelectedLanguage() end,
            values = BuildLanguageValues,
        },
        {
            type = "color",
            name = "Accent Color",
            desc = "The colour used across the addon's interface for highlights, borders, hover and selection. The whole interface updates as you pick.",
            get = function()
                local r, g, b = NSI.UI.Style.Accent(1)
                return r, g, b, 1
            end,
            set = function(_, r, g, b)
                NSRT.Settings.AccentColor = { r, g, b }
                NSI.UI.Style.SetAccent(r, g, b)
            end,
        },
        {
            type = "button",
            name = "Reset Accent Color",
            desc = "Go back to the default cyan accent.",
            func = function()
                local d = NSI.UI.Style.DEFAULT_ACCENT
                NSRT.Settings.AccentColor = nil
                NSI.UI.Style.SetAccent(d[1], d[2], d[3])
            end,
        },
        {
            type = "toggle",
            boxfirst = true,
            name = "Disable Minimap Button",
            desc = "Hide the minimap button.",
            get = function() return NSRT.Settings["Minimap"].hide end,
            set = function(self, fixedparam, value)
                NSRT.Settings["Minimap"].hide = value
                LDBIcon:Refresh("NSRT", NSRT.Settings["Minimap"])
            end,
        },
        {
            type = "select",
            name = "Global Font",
            desc = "This changes the Font for everything that doesn't have a specific setting for that. Mainly useful for language compatibility.",
            get = function() return NSRT.Settings.GlobalFont end,
            values = function() return build_media_options(false, false, false, false, false, true) end,
            nocombat = true,
        },
        {
            type = "range",
            name = "Global Font-Size",
            desc = "Size of the global font",
            get = function() return NSRT.Settings["GlobalFontSize"] end,
            set = function(self, fixedparam, value)
                NSRT.Settings["GlobalFontSize"] = value
                NSI.NSRTFrame.generic_display.Text:SetFont(NSI:GetGlobalFontPath(), NSRT.Settings.GlobalFontSize, NSRT.Settings.GlobalFontFlags)
            end,
            min = 10,
            max = 100,
        },
        {
            type = "range",
            name = "Global Encounter Font-Size",
            desc = "Size of the global Encounter font",
            get = function() return NSRT.Settings["GlobalEncounterFontSize"] end,
            set = function(self, fixedparam, value)
                NSRT.Settings["GlobalEncounterFontSize"] = value
            end,
            min = 10,
            max = 100,
        },
        {
            type = "select",
            name = "Global Font Outline",
            desc = "Font outline flags applied to all addon text.",
            get = function() return NSRT.Settings.GlobalFontFlags end,
            set = function(self, fixedparam, value)
                NSRT.Settings.GlobalFontFlags = value
                NSI.NSRTFrame.generic_display.Text:SetFont(NSI:GetGlobalFontPath(), NSRT.Settings.GlobalFontSize, NSRT.Settings.GlobalFontFlags)
            end,
            values = function()
                local t = {}
                for _, option in ipairs(build_fontflag_options()) do
                    local v = option.value
                    tinsert(t, {
                        label = option.label == "None" and NSI:Loc("None") or option.label,
                        value = v,
                        onclick = function()
                            NSRT.Settings.GlobalFontFlags = v
                            NSI:ApplySelectedLanguage()
                            NSI.NSRTFrame.generic_display.Text:SetFont(NSI:GetGlobalFontPath(), NSRT.Settings.GlobalFontSize, NSRT.Settings.GlobalFontFlags)
                        end,
                    })
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "button",
            name = "Move Text Display",
            desc = "This lets you move the generic text display used for example the ready check module or the assignments on pull.",
            func = function(self)
                if NSI.NSRTFrame.generic_display:IsMovable() then
                    NSI:MakeDraggable(NSI.NSRTFrame.generic_display, NSRT.Settings.GenericDisplay, false)
                else
                    NSI.NSRTFrame.generic_display.Text:SetText(NSI:Loc("Things that might be displayed here:\nReady Check Module\nAssignments on Pull\n"))
                    NSI.NSRTFrame.generic_display:SetSize(NSI.NSRTFrame.generic_display.Text:GetStringWidth(), NSI.NSRTFrame.generic_display.Text:GetStringHeight())
                    NSI:MakeDraggable(NSI.NSRTFrame.generic_display, NSRT.Settings.GenericDisplay, true)
                end
            end,
            nocombat = true,
            spacement = true
        },
        {
            type = "breakline"
        },
        { type = "label", get = function() return "TTS Options" end,     text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") },
        {
            type = "select",
            name = "TTS Voice",
            desc = "Voice to use for TTS. Most users will only have ~2 different voices. These voices depend on your installed language packs.",
            get = function() return NSRT.Settings["TTSVoice"] end,
            values = function()
                local t = {}
                local voices = C_VoiceChat.GetTtsVoices()
                if voices then
                    for _, v in ipairs(voices) do
                        tinsert(t, {
                            label = v.name,
                            value = v.voiceID,
                            onclick = function()
                                NSUI.OptionsChanged.general["TTS_VOICE"] = true
                                NSRT.Settings["TTSVoice"] = v.voiceID
                            end,
                        })
                    end
                end
                return t
            end,
        },
        {
            type = "range",
            name = "TTS Volume",
            desc = "Volume of the TTS",
            get = function() return NSRT.Settings["TTSVolume"] end,
            set = function(self, fixedparam, value)
                NSRT.Settings["TTSVolume"] = value
            end,
            min = 0,
            max = 100,
        },
        {
            type = "textentry",
            name = "TTS Preview",
            desc = "Enter any text to preview TTS\n\nPress 'Enter' to hear the TTS",
            get = function() return tts_text_preview end,
            set = function(self, fixedparam, value)
                tts_text_preview = value
            end,
            hooks = {
                OnEnterPressed = function(self)
                    NSAPI:TTS(tts_text_preview, NSRT.Settings["TTSVoice"])
                end
            }
        },
        {
            type = "toggle",
            boxfirst = true,
            name = "Enable TTS",
            desc = "Enable TTS",
            get = function() return NSRT.Settings["TTS"] end,
            set = function(self, fixedparam, value)
                NSUI.OptionsChanged.general["TTS_ENABLED"] = true
                NSRT.Settings["TTS"] = value
            end,
        },
        {
            type = "toggle",
            boxfirst = true,
            name = "Overlap TTS-Sounds",
            desc = "Allow TTS sounds to overlap each other.",
            get = function() return NSRT.Settings.TTSOverlap end,
            set = function(self, fixedparam, value)
                NSRT.Settings.TTSOverlap = value
            end,
            nocombat = true,
        },
        {
            type = "toggle",
            boxfirst = true,
            name = "Mute Game Sounds for TTS",
            desc = "Temporarily mutes game sound files, including dialogue, effects, music, and ambience. Keep the Dialog channel enabled for text-to-speech. Muting and restoring sounds may take a while.",
            get = function() return NSRT.Settings.MuteDialogueForTTS end,
            set = function(self, fixedparam, value)
                NSRT.Settings.MuteDialogueForTTS = value
                NSI:UpdateGameSoundMute()
            end,
        },
        {
            type = "breakline",
        },
        { type = "label", get = function() return "Profile Management" end, text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE") },
        { type = "label", id = "current_profile_label", get = function() return format(NSI.UI.Style.Tint(NSI:Loc("Current Profile: |cFF00FFFF%s|r")), NSRT.CurrentProfile or "default") end },

        {
            type = "textentry",
            name = "New Profile Name",
            desc = "Enter a name and press Enter to create a new profile.",
            get = function() return "" end,
            set = function(self, fixedparam, value) end,
            hooks = {
                OnEnterPressed = function(self)
                    local name = self:GetText()
                    if name and name ~= "" then
                        NSI:CreateProfile(name)
                        print(NSI.UI.Style.AccentCode() .. "NSRT:|r " .. format(NSI:Loc("Created and switched to profile '|cFFFFFFFF%s|r'."), name))
                    end
                end,
            },
        },
        {
            type = "select",
            name = "Load Profile",
            desc = "Select a profile to load.",
            get = function() return NSRT.CurrentProfile or "default" end,
            values = function()
                local t = {}
                for name, _ in pairs(NSRT.Profiles or {}) do
                    tinsert(t, {
                        label = name,
                        value = name,
                        onclick = function()
                            NSI:LoadProfile(name)
                            print(NSI.UI.Style.AccentCode() .. "NSRT:|r " .. format(NSI:Loc("Loaded profile '|cFFFFFFFF%s|r'."), name))
                        end,
                    })
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "select",
            name = "Copy Profile Into Current",
            desc = "Select a profile to copy its settings into your current profile.",
            get = function() return NSI:Loc("Select...") end,
            values = function()
                local t = {}
                for name, _ in pairs(NSRT.Profiles or {}) do
                    if name ~= NSRT.CurrentProfile then
                        tinsert(t, {
                            label = name,
                            value = name,
                            onclick = function()
                                NSI:CopyFromProfile(name)
                                print(NSI.UI.Style.AccentCode() .. "NSRT:|r " .. format(NSI:Loc("Copied profile '|cFFFFFFFF%s|r' into '|cFFFFFFFF%s|r'."), name, NSRT.CurrentProfile))
                            end,
                        })
                    end
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "select",
            name = "Reset Profile",
            desc = "Select a profile to reset to defaults.",
            get = function() return NSI:Loc("Select...") end,
            values = function()
                local t = {}
                for name, _ in pairs(NSRT.Profiles or {}) do
                    tinsert(t, {
                        label = name,
                        value = name,
                        onclick = function()
                            NSI:ResetProfile(name)
                            print(NSI.UI.Style.AccentCode() .. "NSRT:|r " .. format(NSI:Loc("Reset profile '|cFFFFFFFF%s|r'."), name))
                        end,
                    })
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "select",
            name = "Delete Profile",
            desc = "Select a profile to delete. Cannot delete the currently active profile if it is the only one.",
            get = function() return NSI:Loc("Select...") end,
            values = function()
                local t = {}
                for name, _ in pairs(NSRT.Profiles or {}) do
                    if name ~= "default" then
                        tinsert(t, {
                            label = name,
                            value = name,
                            onclick = function()
                                NSI:DeleteProfile(name)
                                print(NSI.UI.Style.AccentCode() .. "NSRT:|r " .. format(NSI:Loc("Deleted profile '|cFFFFFFFF%s|r'."), name))
                            end,
                        })
                    end
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "select",
            name = "Main Profile",
            desc = "Set the main profile. This profile will automatically be loaded on any new character you log into.",
            get = function() return NSRT.MainProfile or "default" end,
            values = function()
                local t = {}
                for name, _ in pairs(NSRT.Profiles or {}) do
                    tinsert(t, {
                        label = name,
                        value = name,
                        onclick = function()
                            if name ~= NSRT.MainProfile then
                                NSI:ConfirmApplyProfileToAllCharacters(name)
                            end
                        end,
                    })
                end
                return t
            end,
            nocombat = true,
        },
        {
            type = "button",
            name = "Export Profile",
            desc = "Exports your currently active profile to a string that can be shared with others.",
            func = function(self)
                NSUI.export_string_popup.IncludeSharedData = false
                if NSUI.export_string_popup:IsShown() then
                    NSUI.export_string_popup:Hide()
                end
                NSUI.export_string_popup:Show()
            end,
            nocombat = true,
            spacement = true
        },
        {
            type = "button",
            name = "Export Profile + Data",
            desc = "Exports your profile together with Encounter Alerts, Aura Sounds, Aura Tracking and Aura Glows. Nicknames are never included.",
            func = function(self)
                NSUI.export_string_popup.IncludeSharedData = true
                if NSUI.export_string_popup:IsShown() then
                    NSUI.export_string_popup:Hide()
                end
                NSUI.export_string_popup:Show()
            end,
            nocombat = true,
            spacement = true
        },
        {
            type = "button",
            name = "Import Profile",
            desc = "Imports a profile from a string shared by another player. It will be saved as a new profile you can then load.",
            func = function(self)
                if NSUI.import_string_popup:IsShown() then
                    NSUI.import_string_popup:Hide()
                else
                    NSUI.import_string_popup:Show()
                end
            end,
            nocombat = true,
            spacement = true
        },
    }
end

local function BuildGeneralCallback()
    return function()
        wipe(NSUI.OptionsChanged["general"])
    end
end

-- Export to namespace
NSI.UI = NSI.UI or {}
NSI.UI.Options = NSI.UI.Options or {}
NSI.UI.Options.General = {
    BuildOptions = BuildGeneralOptions,
    BuildCallback = BuildGeneralCallback,
    GetSelectedLanguage = function() return NSI:GetSelectedLanguage() end,
}
