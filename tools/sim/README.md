# NSRT offline encounter tests

Run from the repository root with stock Lua 5.4. No game, downloads or external packages are required.

```sh
lua tools/sim/run.lua check
```

This runs deterministic tests and three performance workloads. Use `test` for correctness alone. The process exits nonzero on errors, failed assertions or changed benchmark work counts. The addon packager excludes `tools/`.

## Coverage

The driver loads selected NSRT sources in a fresh Lua environment and dispatches events through the real central handler and encounter frames. It runs the actual boss scripts, default alert import, note parser, load conditions, scheduling, phase changes and cleanup. The general pass records and replays basic Mythic pulls across three seasons, checks 12.2 Heroic and Mythic starts and wipes across three roles, and exercises a synthetic Forever shared alert. A round trip checks recording consistency. It cannot verify the game mechanics. See `encounters.lua` for targeted assertions.

The clock jumps between callbacks. Timers due at the same time run in creation order before the next external event. Tests and replays run the addon's reminder constructors, SetProperties, AddTickToBar, ArrangeStates, UpdateReminderDisplay, sound timers and hide handlers. The simulated frames invoke the addon's OnUpdate every 25 ms while each reminder is visible. The browser draws the resulting text, timers, tick textures and positions, interpolating progress between recorded changes. Only the performance benchmarks retain the lightweight display recorder for comparable workloads. The sandbox omits protected calls, group communications and the full login path.

## In-game encounter practice

Open **Reminders → Practice** to start with the boss and difficulty from your active shared note, falling back to your personal note. You can also open **Encounter Alerts → Practice**. Practice starts in **Solo** mode by default. Choose **Raid** to start a group session as leader or assistant. Pick a boss and difficulty, adjust the suggested time range if needed, then click **Start Practice**. The host can pause, resume, jump or change speed between 1× and 8× using the floating controls, even after closing the menu.

Use **Show reminders** and **Show encounter alerts** to practice either one or both. The host sets the starting choices for the raid. Each player can change either setting for themselves during the session, including while paused. Practice uses your active personal note if it matches the boss and spec. Otherwise it looks up the boss’s assigned note for your spec, then your character, without switching your live note. Enabled alerts respect load settings and skip trigger conditions and custom hooks.

Click or drag the timeline, or enter a time like `1:30` or `90` in **Jump to** and press Enter. Playback continues at the selected speed. Seeking restores active alerts and skips earlier audio. Jump back before a cue to hear it again. Jumping to the end stops the preview.

Timed alerts from older seasons work when imported. Solo practice samples user-created alerts without a usable timer. Built-in displays without timers or preview estimates are skipped. Use the individual preview to position Warder Energy. Keth'rezar's preview randomizes slam directions and keeps Mythic pairs opposite. Targeted takes priority over Lines for the same hit.

For each new alert, test the encounter trigger, display, audio and cleanup in the sandbox. Cover Solo practice at normal and accelerated speed, including role restrictions. Highly custom displays may keep a dedicated preview.

The simulator reads `NSI.CurrentEncounterIDList` for start, cleanup and 8× preview checks on Heroic and Mythic. Each boss gets a row with unique alerts shown across all roles, total definitions and the number of roles that could start playback. Keth’rezar’s Lines yields to Targeted, and Warder Energy uses a separate preview. An `EMPTY` row means no alerts were tested for that difficulty. Only unfinished bosses listed in `previewtests.lua` can be empty. Remove the exemption when both difficulties have alerts. Coverage starts as soon as definitions exist.

The in-game preview uses saved alert timers, existing boss timelines and Season 3 estimates defined by `NSI.EncounterPreviewTimings[encID]` in each matching boss file under `NorthernSkyRaidTools/EncounterAlerts/MidnightS3/`. Phase starts and special alert impacts are absolute seconds from pull. Keep them separate from live mechanics and from the recorded replay below. Run `lua tools/sim/run.lua check` to exercise playback, phase boundaries, audio, load filters and cleanup. Check actual frame placement and voice playback in WoW.

## Watch a pull

From PowerShell in the repository root, run one of these commands with Lua 5.4 on PATH.

```powershell
.\tools\sim\view.ps1
.\tools\sim\view.ps1 -Pull 43 -Role TANK -Threat 3
.\tools\sim\view.ps1 -Client _retail_ -SavedVariables "path\to\NorthernSkyRaidTools.lua" -Pull 1 -Alerts
.\tools\sim\view.ps1 -Pull 43 -CombatLog "path\to\WoWCombatLog.txt" -CombatPull 7 -NpcId 271466 -Unit boss1
```

By default the launcher looks for a single account with recordings on `_xptr_` under the standard WoW installation. Use `-GameRoot` for another installation or `-SavedVariables` to select the file yourself. The last example needs a verified matching combat log and NPC mapping as described below. Use `-NoOpen` to generate the preview without launching the browser.

Each run replaces the local, Git-ignored `tools/sim/preview.html`. It works offline. To try it without your own logs, use the synthetic recording.

```sh
lua tools/sim/run.lua replay tools/sim/fixtures/pull.fixture 1 --combat tools/sim/fixtures/combat.fixture 1 123 boss1 --view
lua tools/sim/run.lua replay "path/to/NorthernSkyRaidTools.lua" all --view
```

1. Select the pull. Playback starts paused at the first computed NSRT alert. Scrub or use the arrow keys to seek, and use Space to play or pause.
2. Search NSRT by text, internal ID or spell ID. Click a result to inspect the alert exactly when it appears. Hover a row for the timestamp in seconds. Timeline shows the incoming events. Recorded shows the original phase markers and any logged display IDs.
3. After editing a boss script, run the command again with the same pull, role and threat. The HTML is a snapshot. Refresh any existing browser tab. Use `-Alerts` with newer recordings to compare built-in display times as well as phases. A new alert can cause an intentional difference.

### Game view

Press **F** or click **Full screen** to see just the NSRT displays on a 2560 × 1440 UIParent canvas. The preview scales uniformly to fit the window. Press **Space** to play, **N** or **P** to step between alerts, and **Esc** to exit. Choose **Use game screenshot** to supply a local background. The image stays in the browser tab.

The viewer reads the current top-level NSRT reminder display settings from the recording file. It uses NSRT's default layout for missing fields. Layouts reflect the last save, so an older recording can have different settings today. NSRT determines positions, sorting, reflow, text and timer formats. Browser font rasterization, font height, swipes and glows can differ from WoW. Standalone widgets, aura containers, unit-frame glows, per-alert saved overrides and external renderers are outside this view. A missing channel start, aura or threat change can prevent an alert from appearing.

To check a tick, select a long Heroic Azhemoth pull, search NSRT for Dodge and click its row. The white marker disappears halfway through the five-second bar. Rewind to bring it back.

### Audio

Press **Play** to hear cues or choose an **Audio** row to audition one at its timestamp. Press **M** to mute or unmute. Pausing, seeking and changing pulls stop active sounds. Skipping over a cue does not play it. At high replay speeds, speech and clips are capped at 3× and can overlap.

The simulator runs NSRT's English alert translations, PlayReminderSound, TTSCountdown and NSAPI:TTS. It records the actual calls to the simulated sound and speech APIs, including countdowns, direct calls from encounters and cancellations. The saved TTS toggle, volume and sound preference apply. Secret text is never synthesized. Only bundled NSRT audio files are available for sound lookup.

The PowerShell launcher embeds speech using the local Windows voice. When Windows synthesis is unavailable or the HTML was generated with Lua alone, playback tries a local English browser voice. Voice selection and rate can differ from WoW. The generated page works offline. Use `--trace` to see emitted audio events without playing them.

The launcher passes the selected client's AddOns folder to load PT Sans Narrow variants from M33kAuras or TimelineReminders. For direct Lua use, supply `--addons "path/to/Interface/AddOns"`. Expressway is bundled with NSRT and serves as fallback.

### Local spell icons

The renderer uses spell IDs configured in NSRT. Boss casts supply no spell IDs. To refresh after adding a spell, run the following with wow.tools.local already serving your client on loopback. Substitute the current build, paths and season. The last two parameters are optional for custom TGA replacements.

```powershell
.\tools\sim\cache-icons.ps1 -Build 12.2.0.71543 -Season 3 -Listfile "path\to\listfile.csv" -IconDirectory "path\to\_xptr_\Interface\ICONS"
.\tools\sim\view.ps1
```

Use `-Port` for a non-default port or `-SpellMisc` to reuse an exported CSV. The cache uses the base spell icon and supports uncompressed 32-bit TGA overrides. Missing icons are counted in the footer. The generated HTML embeds local media and replay data. Keep it and `tools/sim/local/` out of releases and Git.

## Combat secrets

During simulated encounters the runner applies the following defaults on retail, PTR and Forever. The model follows the [XPTR 71601 API declarations](https://github.com/Gethe/wow-ui-source/tree/a8c7d2407d7189ef471eba5a8b6057f14c15d174/Interface/AddOns/Blizzard_APIDocumentationGenerated) and [aura fields](https://warcraft.wiki.gg/wiki/AuraData).

| Input | Readable | Restricted by default |
| --- | --- | --- |
| Encounter timeline | ID, source, duration, queue duration, state and time remaining | Spell identity, icons, severity and approximation flag |
| Encounter warning | Duration and severity | Text, identities, icon, tooltip spell, deadly flag and color |
| Boss cast starts, channel starts and cast successes | Unit token only | All other payload fields, including cast GUID, spell ID and cast bar ID |
| Units | Existence, reaction, attackability, player threat vs boss | Boss names and power, health, absorb amounts and derived curve colors |
| Auras | Instance ID, helpful, harmful, player or pet source flag, nameplate-only and raid flags | Other fields, including spell ID, names, source unit, stacks and timing |

Aura filtering and expiry use underlying data. Restricted name and spell queries return zero values. Synthetic cases can set `restricted=false` and change `secretName`, `secretPower` or `secretThreat` through `s:unit`. Boss casts stay masked even with that option. Player and pet casts stay readable. Lua sentinels detect many invalid operations, including arithmetic and string conversion. Stock Lua cannot reliably trap truthiness, equality with ordinary values or use as table keys. Confirm sensitive behavior in game.

### Capability checks

Retail simulations use the 12.2 API even when replaying older recordings. They enable checks for Scalar, Format, Color, Toggle, Asset and Index on the modeled APIs. Forever uses ordinary secret values. In a synthetic scenario, use `env.secretwrapwithcaps(mask, ...)` to create typed test values. Wrapping an existing secret preserves its permissions. Use `sim:matchesSecret(value, expected)` in a test to check a synthetic result. Addon code cannot call this assertion.

`lua tools/sim/run.lua test` exercises both individual alert previews and their encounter paths. Warder Energy cycles once per second through 0, 19, 20, 50, 80, 81 and 100. White covers 20 through 80 inclusive. Eternal Nightfall checks bar limits, progress, formatting and cleanup on 12.2. In town, use the individual alert's **Preview** button under Encounter Alerts.

The Pace Comparison tests exercise the single-label display. They cover full-range percentages, abbreviated HP differences, combined output, missing maximum HP, per-unit targets, colors and the town preview. The simulator models step color curves, linear two-point curves on the 0–1 interval and numeric formatter rules with a single divisor. Verify signed thresholds, rounding and rendering on the target client as well.

## Replay a recording

Enable `/ns debuglogs` before pulling, then reload or log out after testing so WoW writes SavedVariables. Turn logging off with the same command. NSRT retains encounters of at least 30 seconds. Pass the file from the relevant client's `WTF/Account/<account>/SavedVariables/NorthernSkyRaidTools.lua`. The runner parses NSRTTimelineData and selected display and audio fields as text. It never executes SavedVariables.

```sh
lua tools/sim/run.lua list "path/to/NorthernSkyRaidTools.lua"
lua tools/sim/run.lua replay "path/to/NorthernSkyRaidTools.lua" all
lua tools/sim/run.lua replay "path/to/NorthernSkyRaidTools.lua" 43 --trace --strict
lua tools/sim/run.lua replay "path/to/NorthernSkyRaidTools.lua" 43 --alerts --role TANK --threat 3
```

Indices are 1-based in saved order. Choose the same file for listing and replay. The runner uses saved interface, difficulty and group size when available. For missing metadata the group size defaults to 20. The launcher supplies the selected client's fallback interface (120200 for retail, PTR and XPTR, 16001 for Forever). The Lua CLI defaults to 120200. Use `--fallback-interface` for legacy pulls or `--interface` to override even recorded values. The default player is a damage dealer with no known threat. Use `--role DAMAGER|TANK|HEALER` and `--threat 0..3` for other scenarios. `--no-defaults` exercises the missing-import path.

Recorded phases are expectations only. The driver replays timeline additions, state changes, removals, warnings, boss snapshots and available boss casts. It suppresses the extra removal NSRT logs synchronously on cancellation. It reports unmatched removals separately because a timer may predate the pull. Historic log lengths can be rounded down by almost one second. If no exact duration exists the last event is a lower bound.

- **MATCH** means detected phases agree within 0.15 seconds by default. Change this with `--tolerance 0.05`.
- **DIFF** means the observed timings, order or number differed. Check the build, changed encounter logic and missing events before calling it a regression.
- **INCOMPLETE** indicates an input gap such as absent reference phases, missing retail timeline additions, unsupported event types or missing alert capture when requested.
- **ERROR** means the replay could not run. The Lua CLI exits nonzero. Exit code 3 indicates a partial preview. The launcher warns and opens the playable pulls. Add `--strict` to also fail on DIFF and INCOMPLETE.

With debug logging enabled on retail or PTR, NSRT records boss1–boss4 cast starts, channel starts and cast successes. Only the event, timestamp and unit are retained. The Timeline tab shows these separately. One cast can produce multiple events. A success can also appear without a start. The runner never pairs events by spell ID or GUID.

`--alerts` compares each built-in alert's display times by ID and occurrence. It does not replay those alerts as inputs. Custom alerts, notes and player identities are not captured by that callback. Different roles, threat, enabled settings, per-player targets, incomplete casts and missing auras can all cause differences. `--trace` prints computed phases and display times.

### Supplement an older recording

Use `--combat FILE PULL NPC_ID UNIT` for one timeline lacking cast events. Count all ENCOUNTER_START records in that combat file from 1, including short wipes. Manually verify the session, kill/wipe, order, timing and NPC-to-unit mapping. Combat logs do not identify boss tokens. The importer streams the file and checks encounter, difficulty, result and elapsed time (within 1.5 seconds). Similar pulls can still be confused. It infers starts and successes from SPELL_CAST_START and SPELL_CAST_SUCCESS for the supplied creature ID. These may differ from actual unit events. Channel starts and continuous unit state cannot be recovered this way.

The bundled synthetic example intentionally misses phase 2 without the combat record. With the additional cast the following should match.

```sh
lua tools/sim/run.lua replay tools/sim/fixtures/pull.fixture 1 --combat tools/sim/fixtures/combat.fixture 1 123 boss1 --strict --trace
```

Keep personal recordings outside Git. `tools/sim/local/` is ignored for scratch files. The fixtures are invented. The runner processes trusted addon and test source from this checkout. It is not a security sandbox for running third-party code.

## Performance checks

```sh
lua tools/sim/run.lua bench --save
lua tools/sim/run.lua bench --compare
lua tools/sim/run.lua bench --compare 20
```

Save once on a known-good revision. This writes or replaces the ignored `local.baseline`. Both `check` and `bench` automatically compare when it exists. Compare mode requires a baseline. The optional percentage threshold fails on median time or allocation growth above the limit, with a 1 KiB denominator floor for near-zero allocations. Count changes also fail comparison, even if the run got faster. Review intended behavior changes before saving a replacement.

The benchmark warms each workload and runs 11 batches. Median and p90 are per-operation batch averages from Lua's host `os.clock`, independent of simulated time. GC is paused within each batch. KiB measures Lua heap growth per operation, not retained memory. Encounter counts cover dispatched events, timers scheduled, callbacks fired and display requests. The encounter measurement includes simulator overhead. The other workloads isolate parsing 100 reminders and evaluating 5,000 aura loads. Compare repeated runs on the same machine and Lua build with similar background load. Low clock resolution and scheduling noise can shift individual samples.

## Adding scenarios

Add a case to `encounters.lua` or `tests.lua` and assert both the expected effect and cleanup. Example inside the test registration function:

```lua
test("Tank hit on Mythic", function()
    local s = new{encounter=3540, difficulty=16, role="TANK", threat=3}
    s:start()
    s:advance(3)
    assert(s.alerts[1].id=="TankHit" and s.alerts[1].time==2.5)
    s:stop(false)
end)
```

Use absolute seconds with `advance`. Time continues across repulls. Use `unit` to modify a token, `emit` for game events, `timeline`, `state` and `remove` for timeline state, and `aura` / `removeAura` for synthetic aura changes. `s.nsi` exposes the live addon namespace and `s.env` its simulated globals. Keep tests independent of real accounts and logs.
