# Radiation FX Overhaul - automatic test plan

### 2.1.3 regression checks

- In `geiger_check`, carry two counters, discharge whichever the engine returns first, and keep the other charged. The inventory gate should pass with either counter charged and fail when both are empty. If the second counter never spawns, the duplicate test is inconclusive.
- In `dar_save`, check both modes after an actual save and load. In DAR simple mode, load a save made without Radiation FX Overhaul and verify that first update selects contamination mode. Check that switching to DAR self-scan still leaves its mode under DAR's control. Without DAR or a pre-mod save, the corresponding check is inconclusive.
- In a busy save with a large backpack, keep one discharged counter while sampling frame time and confirm that the charged-counter checks still use the existing half-second cache.

### Test suite

Runner: `tools\autotest\mod\gamedata\scripts\zzz_claude_autotest_rad.script`, `run.ps1 -Suite rad` (flag `-clauderad=`,
log `claude_autotest_rad.log`). Tests the **installed zip unchanged**: the mod has no debug log, so its module locals
(options, caches, `geiger_snd`, `mrandom`, `level_get_env_rads`, the `base_*` originals of each wrapper) are read and
replaced through the upvalues of its public functions and wrappers (`debug.getupvalue` / `setupvalue`, only functions
whose source is `zzz_rad_geiger_overhaul`). Expected values come from the runner's own copy of the rules.
Deterministic: `mrandom` stubbed (tick chance 100 %), sounds replaced by counters, environment radiation stubbed,
geiger caches frozen where a scenario tests the gate and not the inventory scan.

| Scenario | Setup | Proof |
|---|---|---|
| `basics` | none | version header 2.1.2; every hook reachable from its entry point (`actor_effects.Update_Rad`, `utils_obj.play_sound`, `_G.CZone_Touch`, SidHUD `Update`, UI Rework `SetStatDescr`/`FormatStatDescrLine`, `actor_status.prepare_indictors_list`, G_FLAT `eval_geiger_requirement`); "patched" log lines; geiger section = `devices.ltx`; DAR / Silent detection; defaults table = runner's; MCM menu ids/defaults; eng strings resolve, rus ids/cp1251; DLTX postprocess values 0; env formula on fixed inputs |
| `geiger_check` | all geigers removed, one spawned | gate false without geiger; take / to slot / to ruck / drop callbacks invalidate the cache (frozen cache, only the callback can change it); charge rule (condition > `power_critical`) |
| `ticks` | stubs | full matrix (geiger, slot, slot-only, DAR present / integration / simple mode / env mode, internal / external options, own dose, env radiation): tick or not and sound id equal the runner's rules; 2D flag; Silent Radiation present = no ticks |
| `env` | stubs | arszi value used when a number, engine value when not, formula |
| `external_clicks` | stub `base_play_sound` | geiger paths gated by the external rule, other paths and nil pass, all args and results passed through |
| `zone_clicks` | stub `base_zone_touch` | radiation zones gated, other zones untouched, base `false` kept, extra results kept |
| `grain` | stub ppe functions | off: removed once; on: added once, factor = max(dose, env) capped at 1, removed below 0.01; MCM off while active removes it |
| `hud` | stubs | SidHUD bar set to 0 only without geiger, result returned; icon functor for modes 0-4 x geiger; `msv_allowed`; indicator functor; G_FLAT hook |
| `tooltip` | stub `base_set` | modes 0/1 x geiger: real dose / "???" / rate only; other stats and other lines untouched; flag reset after a call and after an error |
| `options_live` | MCM in memory | every option applied live; delayed re-apply (0.2 s) picks up a later value; invalid list values fall back to defaults; DAR simple mode refreshed |
| `no_mcm` | every MCM value missing | mod defaults |
| `live` | no stubs, real sounds counted | engine calls `Update_Rad` (~every 180 ms); real dose + no geiger = 0 ticks; charged geiger = ticks; discharged = 0 ticks |
| `dar_save` | DAR simple mode | contamination / environment mode saved and restored after a load (overwrites save `claude_autotest`) |

UNCLEAR: DAR not installed (`dar_save`, DAR rows), SidHUD / UI Rework / G_FLAT missing (their checks SKIP), log lines of
`on_game_start` not captured (runner started after the mod).

## Not automated (for Expand)
- How the clicks sound (volume, 2D in the head, rate in a real radiation field).
- Real radiation fields: zone clicks heard / silent per mode (gate is tested with a stub base).
- Film grain look; no grain with the default settings.
- HUD looks: icon colors, mSv number above the icon, SidHUD bar.
- Inventory tooltip as shown on screen.
- DAR self-scan clicks (played by DAR itself).
