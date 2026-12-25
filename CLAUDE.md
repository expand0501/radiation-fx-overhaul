# Radiation FX Overhaul by Expand

Standalone radiation mod for G.A.M.M.A., meant for other players too (no dependency on Expand's modpack).
Shipped readme: `src/readme.md` (all features, MCM options, compatibility).

## Files
- `src/gamedata/scripts/zzz_rad_geiger_overhaul.script`: main logic (log tag `[zzz_rad_geiger_overhaul]`).
- `src/gamedata/scripts/zzz_rad_geiger_overhaul_mcm.script`: MCM menu (tab without author name; credit on the page).
- `src/gamedata/scripts/geiger_panic_while_gaining_rads.script`: compatibility replacement for the one-purpose GAMMA panic-click script in Scrunkly's Collection and Jack Harris's Anti Lag. Radiation FX needs higher MO2 priority than either copy.
- `src/gamedata/configs/mod_system_zzzz_rad_geiger_overhaul_postprocess.ltx`: removes radiation grain/noise.
- `src/gamedata/configs/text/{eng,rus}/ui_mcm_rad_geiger_overhaul.xml`: strings (rus = Windows-1251).

## Version
The version is part of the zip name (`Radiation_FX_Overhaul_by_Expand_<version>.zip`). It appears in: `mod.json`,
`src/readme.md` title, header line of `zzz_rad_geiger_overhaul.script`.

## Decisions (keep)
- Starting loadout pick (2.4.0, from `mods\geiger-starting-loadout`): DLTX `![shared] detector_geiger = true,1,100` in
  `configs/items/settings/mod_new_game_loadouts_expand_geiger.ltx`; no FOMOD, no MCM (Expand, 2026-12-25).
- Replaces "Radiation_Overhaul - Silent Radiation" and "No geiger sound in my head".
  Must work with or without: Grain RGB & Psi Color Effects Remover, DAR Dosimeter Enhanced,
  G_FLAT's Msv Above Radiation Icon, G.A.M.M.A. Minimalist HUD, UI Rework G.A.M.M.A. Style.
- Geiger ticks only with a geiger counter with a charged battery anywhere in the inventory.
  MCM "Geiger clicks": DAR integration / internal / external / only in detector slot. "Only in hand" was dropped.
- Optional DAR Dosimeter Enhanced integration (MCM toggle, no dependency); when enabled, the mod saves DAR's simple-mode selection
  and puts it back after option changes (DAR resets it).
- No radiation grain (optional film grain in MCM, off by default).
- HUD icon (2.2.0): checkboxes `hud_icon_show` / `_geiger` / `_slot` / `_msv`; all ticked conditions must be met (AND), slot is
  stricter than inventory, mSv also needs a charged geiger. The old `hud_icon_mode` value is not migrated. Color stages
  350 / 1000 / 2000 mSv (fixed; GAMMA damage: `grok_progressive_rad_damages.script`).
- Panic clicks: 0.1 per mSv, 66 ms gap (fixed). GAMMA's 5 per mSv gave one click per frame in almost any field.
- Film grain: fields at half strength, no minimum (the 15 % minimum is for ticks only).
- `detector_geiger2` (fatal-error mod) counts as a geiger. That mod already points `item_device.device_geiger` at it
  (`zzzzzzzzzz_fatal_error_overrides.script`, `update_geiger`), so we do not (2.3.1 removed our swap).
- HUD rad bar shows 0 without a charged geiger (2.3.0: MCM `hud_bar_slot`, default off = inventory is enough; on =
  detector slot only). Inventory tooltip dose: always hidden or
  "???" without a charged geiger.
- GAMMA 0.9.5.1 (`main`) and `dev2` ship Oleh's `actor_effects_geiger_disabler.script` (empty `Update_Rad`, loads before us).
  Our `Update_Rad` still wins; with the disabler present `snd_internal` defaults to off (`get_default`, read lazily
  because MCM may build its menu before `on_game_start`). A saved MCM value and DAR's contamination mode still win.
- Vanilla option `video/player/radiation_effect` off = no ticks and no film grain (as vanilla `Update_Rad`).
- MCM `def` values come from `zzz_rad_geiger_overhaul.get_default` (one defaults table).
- Not touched: Wearable Devices radiation displays, DAR self-scan, item stats (smokes/drinks).
- Campfire regen from Silent Radiation is intentionally gone (separate mod later, see ROADMAP.md).

## Check in game
After loading a save the log shows `[zzz_rad_geiger_overhaul]` lines saying what was patched.
2.1.5 tested in game by Expand on 2026-12-09 and released (GitHub `v2.1.5`). For 2.1.4, see the field battery, duplicate-counter, manual dosimeter, DAR save-load, and inventory checks in `tests.md`.

## Automatic tests
Plan and what stays manual: `tests.md`. Suite: `tools\autotest\run.ps1 -Suite rad` (13 scenarios, ~6 min for two launches).
- 2026-11-26, 2.1.2 (installed zip `Radiation_FX_Overhaul_by_Expand_2.1.2`, same files as `src`), profile `Claude Test`, save `claude_test`,
  runs `20261126-140957` (basics) + `20261126-141057` (other 12): **13 PASS, 0 FAIL, 0 UNCLEAR**, 116 checks, 0 Lua errors, 0 FATAL.
  Covered: hooks, defaults, MCM menu, eng/rus strings, DLTX, 4608-case tick matrix (gate x DAR x sources), external / zone click gates,
  grain, SidHUD bar, icon modes, G_FLAT, tooltip modes, live MCM apply + delayed re-apply, no MCM, real dose with real sounds
  (0 ticks without geiger, 9 in 27 updates with a charged one, 0 with an empty battery), DAR mode save/load. Found no mod bug.
  Runner fix during the run (test bug, verified): a check text with "result" was counted as a RESULT line by run.ps1 (case-insensitive `-like`).
- 2026-12-22, 2.2.0 (live link), profile `Claude Test`, save `claude_test`, Quark: **13 of 13 PASS** over runs `20261222-185818`
  (9 PASS, 4 FAIL, all runner faults) + `20261222-190558` (those 4 + `geiger_check` after the runner fix). No Lua error of the mod.
  Runner faults: it read the sound table removed in 2.1.5; Hardcore Saves blocked the save of `dar_save` (now off in memory,
  and the save file must change). Panic click rate: offline tests `tests\unit\panic_test.lua`, 3 PASS.
- 2026-12-24, 2.3.1 (live link), profile `Claude Test`, save `claude_test`, Quark: **13 of 13 PASS** over runs `20261224-054547`
  (12 PASS; `basics` FAIL from outdated runner checks) + `20261224-055236` (`basics` after the runner fix).
- Not run in profile `G.A.M.M.A` yet. Not tested by Expand by ear/eye (see `tests.md`, "Not automated").
