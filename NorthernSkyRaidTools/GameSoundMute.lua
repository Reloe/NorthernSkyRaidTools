-- Copyright (c) 2026 Reloe. All Rights Reserved. See LICENSE.
-- Do not copy or adapt NSRT code for other projects without permission, including with AI tools.

local NSI = select(2, ...)

local MaxSoundFileID = 10000000
local PingSoundFiles = {
    [5339002] = true,
    [5340601] = true,
    [5339006] = true,
    [5350036] = true,
    [5340605] = true,
    [5342387] = true,
}
local muteFrame
local mutedCount
local clientStart

function NSI:UpdateGameSoundMute()
    local mute = NSRT.Settings.MuteDialogueForTTS
    if mutedCount == nil then
        local state = NSRT.GameSoundMute
        if not mute and not state then return end

        -- Mutes survive reloads and relogs within the same client process.
        clientStart = GetTime() - GetSessionTime()
        mutedCount = 0
        if state and math.abs(clientStart - state.clientStart) < 1 then
            mutedCount = state.mutedCount
        else
            NSRT.GameSoundMute = nil
        end
    end

    local target = mute and MaxSoundFileID or 0
    if mutedCount == target then
        if muteFrame then muteFrame:Hide() end
        return
    end

    if not muteFrame then
        muteFrame = CreateFrame("Frame")
        muteFrame:SetScript("OnUpdate", function(frame)
            local mute = NSRT.Settings.MuteDialogueForTTS
            local target = mute and MaxSoundFileID or 0
            local apply = mute and MuteSoundFile or UnmuteSoundFile
            local deadline = debugprofilestop() + 1

            -- Start at the highest IDs to reach newer sound files first.
            for batch = 1, 64 do
                if mutedCount == target then break end
                local nextCount = mute and math.min(mutedCount + 128, target) or math.max(mutedCount - 128, target)
                local first = MaxSoundFileID - math.max(mutedCount, nextCount) + 1
                local last = MaxSoundFileID - math.min(mutedCount, nextCount)
                for fileID = first, last do
                    if not PingSoundFiles[fileID] then apply(fileID) end
                end
                mutedCount = nextCount
                if debugprofilestop() >= deadline then break end
            end

            if mutedCount == 0 then
                NSRT.GameSoundMute = nil
            elseif NSRT.GameSoundMute then
                NSRT.GameSoundMute.mutedCount = mutedCount
            else
                NSRT.GameSoundMute = { clientStart = clientStart, mutedCount = mutedCount }
            end
            if mutedCount == target then frame:Hide() end
        end)
    end
    muteFrame:Show()
end
