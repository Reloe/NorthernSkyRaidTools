[CmdletBinding()]
param(
    [ValidateRange(1,65535)]
    [int]$Port = 5000,
    [ValidatePattern('^\d+\.\d+\.\d+\.\d+$')]
    [string]$Build,
    [string]$SpellMisc,
    [string]$Listfile,
    [string]$IconDirectory,
    [string]$Season = '3'
)
$ErrorActionPreference = 'Stop'
if ($Season -notmatch '^\d+$') { throw 'Expected a season number.' }
$base = "http://127.0.0.1:$Port"
$folder = Join-Path $PSScriptRoot 'local\icons'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
if (!$SpellMisc) {
    if (!$Build) { throw 'Specify -Build with the build loaded in wow.tools.local, or -SpellMisc with its exported CSV.' }
    $SpellMisc = Join-Path $PSScriptRoot "local\SpellMisc-$Build.csv"
    Invoke-WebRequest -UseBasicParsing -Uri "$base/dbc/export/?name=SpellMisc&build=$Build&locale=enUS" -OutFile $SpellMisc
}
$spells = @{}
$reminders = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot '..\..\NorthernSkyRaidTools\Reminders.lua')
$taunts = [regex]::Match($reminders,'ClassToTauntID\s*=\s*\{([^}]+)\}').Groups[1].Value
foreach ($match in [regex]::Matches($taunts,'=\s*(\d+)')) { $spells[$match.Groups[1].Value] = $null }
Get-ChildItem (Join-Path $PSScriptRoot "..\..\NorthernSkyRaidTools\EncounterAlerts\MidnightS$Season") -Filter '*.lua' |
    Select-String -Pattern '\bspellID\s*=\s*(\d+)' -AllMatches | ForEach-Object {
        foreach ($match in $_.Matches) { $spells[$match.Groups[1].Value] = $null }
    }
$rows = [IO.File]::ReadLines((Resolve-Path -LiteralPath $SpellMisc).Path)
$header = ($rows | Select-Object -First 1).Split(',')
$id = [array]::IndexOf($header,'SpellID')
$icon = [array]::IndexOf($header,'SpellIconFileDataID')
$difficulty = [array]::IndexOf($header,'DifficultyID')
if ($id -lt 0 -or $icon -lt 0 -or $difficulty -lt 0) { throw 'Missing SpellMisc columns.' }
foreach ($row in $rows) {
    $fields = $row.Split(',')
    $spell = $fields[$id]
    if ($spells.ContainsKey($spell) -and (!$spells[$spell] -or $fields[$difficulty] -eq '0') -and [int]$fields[$icon] -gt 0) {
        $spells[$spell] = [int]$fields[$icon]
    }
}
$overrides = @{}
if ($IconDirectory -and $Listfile) {
    foreach ($number in $spells.Values) { if ($number) { $overrides["$number"] = $null } }
    foreach ($row in [IO.File]::ReadLines((Resolve-Path -LiteralPath $Listfile).Path)) {
        $parts = $row.Split(';',2)
        if ($overrides.ContainsKey($parts[0])) {
            $name = [IO.Path]::ChangeExtension([IO.Path]::GetFileName($parts[1]),'.tga')
            $path = Join-Path $IconDirectory $name
            if (Test-Path -LiteralPath $path) { $overrides[$parts[0]] = $path }
        }
    }
}
$count = 0
$custom = 0
foreach ($spell in $spells.Keys) {
    $file = $spells[$spell]
    $target = Join-Path $folder "$spell.icon"
    if (!$file) { Write-Warning "Missing SpellMisc icon for spell $spell"; continue }
    if ($overrides["$file"]) {
        $bytes = [IO.File]::ReadAllBytes($overrides["$file"])
        if ($bytes[2] -eq 2 -and $bytes[16] -eq 32) {
            [IO.File]::WriteAllBytes($target,$bytes)
            $count++
            $custom++
            continue
        }
    }
    if (!$Build -and (Test-Path -LiteralPath $target) -and [IO.File]::ReadAllBytes($target)[0] -eq 137) {
        $count++
        continue
    }
    $image = Invoke-WebRequest -UseBasicParsing -Uri "$base/casc/blp2png?fileDataID=$file"
    if ($image.Content -isnot [byte[]] -or [BitConverter]::ToString($image.Content,0,8) -ne '89-50-4E-47-0D-0A-1A-0A') {
        throw "Expected a PNG for spell $spell (file $file)."
    }
    [IO.File]::WriteAllBytes($target,$image.Content)
    $count++
}
Write-Output "Cached $count of $($spells.Count) configured spell icons locally, including $custom client overrides."
