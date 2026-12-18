[CmdletBinding()]
param(
    [ValidateSet('_xptr_', '_ptr_', '_retail_', '_forever_')]
    [string]$Client = '_xptr_',
    [string]$GameRoot = "${env:ProgramFiles(x86)}\World of Warcraft",
    [string]$SavedVariables,
    [ValidatePattern('^(all|[1-9][0-9]*)$')]
    [string]$Pull = 'all',
    [ValidateSet('TANK', 'HEALER', 'DAMAGER')]
    [string]$Role = 'DAMAGER',
    [ValidateRange(0,3)]
    [int]$Threat,
    [string]$CombatLog,
    [int]$CombatPull,
    [int]$NpcId,
    [ValidatePattern('^boss[1-8]$')]
    [string]$Unit = 'boss1',
    [switch]$Alerts,
    [switch]$NoOpen
)

$ErrorActionPreference = 'Stop'
$clientDir = Join-Path $GameRoot $Client
if (!$SavedVariables) {
    $recordings = @(
        Get-ChildItem -Path (Join-Path $clientDir 'WTF\Account\*\SavedVariables\NorthernSkyRaidTools.lua') -File |
            Where-Object {
                $inTimelines = $false
                foreach ($line in [IO.File]::ReadLines($_.FullName)) {
                    if ($line -match '^NSRTTimelineData\s*=\s*\{\s*$') { $inTimelines = $true }
                    elseif ($inTimelines -and $line.Trim()) { return $line.Trim() -eq '{' }
                }
                return $false
            }
    )
    if ($recordings.Count -ne 1) {
        throw "Found $($recordings.Count) files with timeline data in $Client. Specify -SavedVariables with the path to the recorded account's NorthernSkyRaidTools.lua."
    }
    $SavedVariables = $recordings[0].FullName
}
$inputPath = (Resolve-Path -LiteralPath $SavedVariables).Path
$interfaces = @{ _xptr_ = 120200; _ptr_ = 120107; _retail_ = 120107; _forever_ = 16001 }
$arguments = @('tools/sim/run.lua', 'replay', $inputPath, $Pull.ToLowerInvariant(), '--view', '--role', $Role.ToUpperInvariant(),
    '--fallback-interface', $interfaces[$Client], '--addons', (Join-Path $clientDir 'Interface\AddOns'))
if ($PSBoundParameters.ContainsKey('Threat')) { $arguments += @('--threat', $Threat) }
if ($CombatLog -or $CombatPull -or $NpcId) {
    if (!$CombatLog -or $CombatPull -lt 1 -or $NpcId -lt 1 -or $Pull -eq 'all') {
        throw 'Specify a single -Pull together with -CombatLog, -CombatPull and -NpcId.'
    }
    $arguments += @('--combat', (Resolve-Path -LiteralPath $CombatLog).Path, $CombatPull, $NpcId, $Unit)
}
if ($Alerts) { $arguments += '--alerts' }
Push-Location -LiteralPath (Join-Path $PSScriptRoot '..\..')
try {
    & lua @arguments
    if ($LASTEXITCODE -eq 3) { Write-Warning 'Some pulls failed. The preview includes only playable pulls. See errors above.' }
    elseif ($LASTEXITCODE) { throw 'Replay failed. Check the errors above.' }
    $preview = Join-Path $PSScriptRoot 'preview.html'
    $page = [IO.File]::ReadAllText($preview)
    $speech = [regex]::Match($page, 'id="phrases">([^<]+)</script>').Groups[1].Value
    if ($speech -and $speech -ne '[]') {
        $synth = $null
        try {
            Add-Type -AssemblyName System.Speech
            $synth = [System.Speech.Synthesis.SpeechSynthesizer]::new()
            $waves = foreach ($phrase in ($speech | ConvertFrom-Json)) {
                $stream = [IO.MemoryStream]::new()
                try {
                    $synth.SetOutputToWaveStream($stream)
                    $synth.Speak([string]$phrase)
                    $synth.SetOutputToNull()
                    'data:audio/wav;base64,' + [Convert]::ToBase64String($stream.ToArray())
                } finally {
                    $stream.Dispose()
                }
            }
            $encoded = ConvertTo-Json -InputObject @($waves) -Compress
            $page = $page.Replace('id="voices">[]', 'id="voices">' + $encoded)
        } catch {
            Write-Warning "Local speech synthesis failed. The viewer will try browser speech. $($_.Exception.Message)"
        } finally {
            if ($synth) { $synth.Dispose() }
        }
        [IO.File]::WriteAllText($preview, $page, [Text.UTF8Encoding]::new($false))
    }
    if (!$NoOpen) { Invoke-Item -LiteralPath $preview }
} finally {
    Pop-Location
}
