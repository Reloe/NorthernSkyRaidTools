# Loot Council: what to update each season

Season data lives in `NorthernSkyRaidTools_LootCouncil/Data/Season.lua`. The loot council uses Blizzard's item specialization data for armor, weapons and trinkets, and reads printed class restrictions for tokens. There are no class proficiency or weapon-stat tables to maintain.

On patch 12.2, the Season 3 configuration becomes `LC.Season` and the complete Season 2 configuration remains available as `LC.PreviousSeason`. Season 2 keeps its existing `current` history key; Season 3 uses `midnight-s3`. Existing history stays in place without conversion.

Fill the Season 3 tables in the 12.2 branch when the PTR data is available. Its encounter names follow `NSI.CurrentEncounterIDList` and `NSI.BossNames` from the core addon. Item tables are intentionally empty until confirmed: new token recognition and upgrade-bonus difficulty labels need the new IDs, and current-tier counts stay at zero until the new set IDs are supplied.

Previous-season tokens, encounter token fallbacks and item difficulty bonuses remain usable for visits to old raids. Previous-season tier pieces are recognized as loot but excluded from current-tier counts and highlighting, including while the new tier-set list is empty. Retain the expansion's old encounter IDs, alert definitions and Loot Council item data through its seasons; remove that retained data as part of the next expansion update.

## Seasonal checklist

| Data | Field | Purpose |
|------|-------|---------|
| Season label | `name` | Name of the current season |
| History key | `key` | Keep it to retain one running history, or change it for a separate season |
| Encounter names | `encounters` | Boss labels and history headings |
| Tier set IDs | `tierSetIDs` | Distinguish class tier pieces from other item sets |
| Token IDs by slot | `tokensBySlot` | Identify tokens even without their original encounter |
| Token boss slots | `tokenSlotByBoss` | Fallback for an unlisted miscellaneous drop |
| Omni-token bosses | `omniTokenBosses` | Fallback for a token that can create any tier slot |
| Upgrade-track bonuses | `trackBonus` | Difficulty labels for upgraded and Catalyst gear |
| Difficulty-tag bonuses | `difficultyTagBonus` | Difficulty fallback when no track bonus matches |

## Tier sets

List each current class set as `[setID] = true` in `tierSetIDs`. An equipped tier item's set ID is the sixteenth return value from `C_Item.GetItemInfo`:

```lua
/dump select(16, C_Item.GetItemInfo(<item link>))
```

An empty list accepts any item-set piece in a tier slot only when no previous-season configuration is retained. During the Season 3 rollover, an empty list counts nothing as current tier. A populated list accepts only the listed current sets. Keep the old list in the previous-season configuration when the season changes.

## Tier tokens

Group every token item ID by the slot it creates:

```lua
tokensBySlot = {
    HEAD = { ... },
    SHOULDER = { ... },
    CHEST = { ... },
    HANDS = { ... },
    LEGS = { ... },
    ANY = { ... },
}
```

Verify IDs and output slots against the new raid's loot and individual item pages. Include the omni-token under `ANY`. Each item ID should occur only once. The module builds a direct lookup once for the loaded season.

Class eligibility is read from the token's localized `Classes:` tooltip line. The heading, class names (including feminine names) and list separator come from Blizzard's client localization; no addon translations or separate token-armor mapping are needed. If an item is still loading or its class restriction cannot be read, it stays available for a manual response. An item load completion retries auto-pass without polling.

Keep `tokenSlotByBoss` and `omniTokenBosses` aligned with the raid. Exact token IDs take precedence. Boss fallback only applies to non-equippable miscellaneous items; it cannot identify every token when the encounter is unknown.

## Upgrade tracks

Update the bonus IDs in `trackBonus` for each raid-equivalent difficulty: Veteran `17`, Champion `14`, Hero `15`, Myth `16`. Update the Heroic/Mythic tags in `difficultyTagBonus` too.

Raid-context items use their item context directly. Catalyst and upgraded items check the upgrade-track bonuses first, then difficulty tags. The optional `tracks` table is currently unused; upgrade comparisons show plain item level differences.

## Other seasonal updates

- Update encounter names in the core addon when adding the raid there. Missing season encounter names fall back to the core boss list, then to the encounter ID.
- Keep the interface versions in the core, Kit and both loot council `.toc` files aligned with the supported patch.
- Refresh `Core/Preview.lua` if the preview should use current-season items.
- Add user-visible changes to `CHANGELOG.md`.

## Verification

1. Run `lua tools/lc-tests/run.lua` from the repository root.
2. Run `/ns lc test` in the game and check tier slots, equipped tier counts and difficulty labels.
3. Test auto-pass with an unsuitable weapon, armor piece and trinket. Confirm that a class can respond for gear usable by any of its specializations.
4. Test tokens with a listed and an unlisted class. Confirm that the omni-token remains available to everyone.
5. Check a newly loaded item: it should stay unanswered until the item data arrives, then be judged automatically.
6. Award and trade an item, and verify its boss, difficulty and recipient in history.
