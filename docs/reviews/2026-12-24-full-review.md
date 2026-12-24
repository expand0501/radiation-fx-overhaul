# Radiation FX Overhaul 2.3.0: full code review

Date: 2026-12-24. Commit `7d636d5`, clean tree. MO2 profile for winning files: `Claude Test` (active).
Base GAMMA and the 0.9.6 branch: repository mirrors `gamma-main` (0.9.5.1, d86732d) and `gamma-dev2` (fc88f11), only for the files the mod touches.
Read only: no code changed, game not launched.

**Result:** no crash, save damage or per-frame cost problem found. One behavior bug that players can meet (DAR simple mode)
and one wrong statement about a default; the rest is small.

## Findings

### 1. Medium: changing any option silences environment clicks in DAR simple mode
- **Trigger:** DAR Dosimeter Enhanced with its "simple mode" on (off by default), our DAR integration on (default), dosimeter in
  environment mode. Apply any change in MCM or the game options.
- **Consequence:** DAR sets the dosimeter back to player contamination. Our mod then treats environment clicks as off: field
  beeps, panic clicks and environment ticks stop until the player switches the mode by hand. The next save stores the wrong mode.
- **Evidence (verified in code, not reproduced in game):** `item_geiger.script`, `on_option_change`: `if simple_mode then
  item_device.dosimeter_env_rads_mode = false`. Ours reads that in `get_sound_sources`
  (`zzz_rad_geiger_overhaul.script:244`) and saves it in `save_state` (:673). `on_option_change` (:651) restores nothing.
- **Origin:** DAR's own reset; our integration, which promises to keep the selection, does not cover it.
- **Smallest fix:** remember the mode in `our_update_rad` (runs about every 180 ms; one assignment) and put it back in
  `reapply_options`, only when integration is on and simple mode was on before and after the change. Restoring in the delayed
  call keeps it independent of callback order.
- **Check:** simple mode, environment mode, stand in a field, apply an unrelated MCM option: clicks must continue.
  Inconclusive if simple mode is off.

### 2. Medium (texts): "internal radiation" clicks are off by default already in GAMMA 0.9.5.1
- The readme, the MCM hint and `CLAUDE.md` say the geiger disabler comes with GAMMA 0.9.6. It is already in GAMMA's `main` branch,
  whose patch notes say 0.9.5.1 (`Oleh's Miscellaneous Sound Improvements\...\actor_effects_geiger_disabler.script`, verified).
- **Consequence:** on an up-to-date 0.9.5.1, `get_default` (:81) turns "Play for internal radiation" off, while the readme says
  "default on". Players can take the missing body-dose clicks for a bug. The local install has an older copy without the disabler,
  so it does not show here.
- **Fix:** correct the three texts. Whether off is still the wanted default for all 0.9.5.1 players is Expand's decision.

### 3. Low: the upgraded dosimeter swap can stay stuck, and is no longer needed
- `call_zone_touch` (:433) changes `item_device.device_geiger` around the original call. If any
  `actor_on_feeling_anomaly` handler raises an error, `restore_geiger_section` never runs and the value stays on
  `detector_geiger2`; the stock counter then stops working for field beeps and the dosimeter key.
- The fatal-error mod already sets this value itself (`update_geiger`), so the swap adds only risk. The mod's `CLAUDE.md` planned
  its removal "with the next script change"; 2.3.0 changed the script and kept it.
- **Fix:** delete `restore_geiger_section` and `call_zone_touch`; call `base_zone_touch(obj, ...)` directly.
- **Check:** carry only `detector_geiger2` in a field: beeps still play, also after loading a save.
- Label: verified in code; no handler that fails is known.

### 4. Low: a wrong MO2 priority is silent
- `geiger_panic_while_gaining_rads.script` works only when our copy wins over Scrunkly's Collection and Jack Harris's Anti Lag.
  With a lower priority, GAMMA's fast panic clicks return and ignore the slot, DAR and external settings, and the log says nothing.
- In `Claude Test` our copy wins (verified). This concerns other players.
- **Fix:** a public marker in our copy, and one log line in `on_game_start` when it is missing.

### 5. Low (inherited): dose text can replace another icon's timer
- G_FLAT's `UIIndicators:Update` returns before it clears its `pass` flag when the geiger condition fails. If the radiation icon
  disappears because the counter was dropped or ran empty, and an expiring booster then takes the first slot, its seconds can be
  overwritten by the mSv number.
- The fault exists without our mod, but our icon conditions hide the icon in more cases. Label: inference from code, not seen in game.
- **Fix, only if it is seen:** let `msv_allowed` return true when the icon is not shown; G_FLAT then clears the flag itself.
  This needs the "charged geiger" case checked again, so the number does not reappear above a visible icon.

### 6. Cleanup
- `mod_system_zzzz_rad_geiger_overhaul_postprocess.ltx`: the `![postprocess_base]` block appears to do nothing. No config in the
  vanilla or GAMMA mirrors inherits or names that section, and the engine source does not contain the name (inference: other
  add-ons could use it). `![postprocess_rad]` does the work: radius 0 means the zone effect never starts (`zone_effector.cpp`).
- The dose scale 3870 is defined twice: `geiger_panic_while_gaining_rads.script:11` and `zzz_rad_geiger_overhaul.script:539`.
- `dar_installed()` and `dar_simple_mode()` only return a local variable; use `has_dar` and `dar_simple` directly.
- Two "Callbacks" banner comments follow each other around the save code (:662).
- `SetStatDescr` runs every frame while the cursor is on a stat. If the original fails, our `pcall` logs one line per frame: log once.

## Checked, no problem found
- Load order: all scripts load before any `on_game_start`, so our G_FLAT hook wins over the fatal-error mod's replacement
  (the newest game log lists every hook as patched; the test runner compares the function).
- `CZone_Touch` chain with Nitpickers GeigerHush, return values kept; field battery selection with several counters.
- Geiger caches: take, drop, slot, ruck, use, load and level change; stale ids are checked for section and owner.
- Save data: plain table with a version, old saves and a missing DAR handled.
- Film grain start, strength and removal; the vanilla "Radiation effect" option.
- SidHUD bar including the new 2.3.0 option; status icon stages; UI Rework tooltip in both modes.
- MCM: one defaults table, every option read and applied; English and Russian ids match; Russian file is not UTF-8; CRLF kept.
- Cost: ticks at the vanilla rate, charge checks at most every 500 ms per cache, no full inventory walk without an inventory change.

## Tests run
- `tools\lua-test.ps1`: 3 tests, 0 failed.
- `tools\mod-check.ps1`: 0 errors, 8 warnings (7 are optional mods' globals, 1 is the intended file replacement).
- The live-linked files in `F:\GAMMA\mods` match `src`.

## Not covered
- No game launch for this review. 2.3.0's `hud_bar_slot` has never been tested in game (`tests.md` lists the manual check).
- The mod has not been run in profile `G.A.M.M.A`.
- Sound, film grain and HUD looks can only be judged in game. The built zip was not inspected.

## Recommended order
1. Finding 1, with a `dar_save`-style test. 2. Finding 2 (texts, and the decision on the default).
3. Findings 3, 4 and the cleanup in the same version. 4. Test `hud_bar_slot` in that game run. Finding 5 only if someone sees it.
