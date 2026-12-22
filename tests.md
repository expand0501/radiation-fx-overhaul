# Radiation FX Overhaul - automatic test plan

### 2.1.4 regression checks

- In `geiger_check`, discharge the first counter the engine returns while another is charged. Check that the inventory gate and field debit select the charged one. Mute external clicks and check that field debits stop and manual readout debits still work. With both counters empty, repeated charge refreshes should reuse the same inventory list.
- In a real field with two counters, test external clicks on/off, DAR contamination/environment and slot-only. Record alert sounds and battery condition with the charged counter in the backpack and in slot 9. Control for ordinary battery use by keeping the counter out of hand. A non-radiation anomaly should follow its usual rules. Hear the manual body-dose confirmation with external clicks off. Test panic clicks with the stock geiger requirement enabled.
- In `dar_save`, check both modes after an actual save and load. With integration enabled, a pre-mod save starts in contamination mode. With integration off, loading takes no action on the DAR mode and saving creates no Radiation FX selection. In DAR self-scan mode, DAR controls the mode throughout. Missing DAR or a pre-mod save makes the relevant case inconclusive.
- In a busy save with a large backpack, leave one discharged counter and sample frame time and inventory walks. After the first scan, polling charge alone should cause zero full inventory walks. Pick up or drop a counter, then recharge one without changing inventory.

### Test suite

Runner: `tools\autotest\mod\gamedata\scripts\zzz_claude_autotest_rad.script`, `run.ps1 -Suite rad` (flag `-clauderad=`,
log `claude_autotest_rad.log`). Tests the **installed zip unchanged**: the mod has no debug log, so its module locals
(options, caches, `mrandom`, `level_get_env_rads`, the `base_*` originals of each wrapper) are read and
replaced through the upvalues of its public functions and wrappers (`debug.getupvalue` / `setupvalue`, only functions
whose source is `zzz_rad_geiger_overhaul`). Expected values come from the runner's own copy of the rules.
Deterministic: `mrandom` stubbed (tick chance 100 %), sounds replaced by counters, environment radiation stubbed,
geiger caches frozen where a scenario tests the gate and not the inventory scan.

| Scenario | Setup | Proof |
|---|---|---|
| `basics` | none | version header matches the build; field battery, zone, actor effects, HUD, and tooltip hooks are reachable; "patched" log lines; geiger section from `devices.ltx`; DAR / Silent detection; defaults, MCM labels in both languages, DLTX and environment formula |
| `geiger_check` | remove all geigers, then spawn one and eventually a duplicate | take, slot, ruck, and drop invalidations; charge rule; choice of battery for native and manual debits; zero inventory-list rebuilds between charge refreshes |
| `ticks` | stubs | full matrix (geiger, slot, slot-only, DAR present / integration / simple mode / env mode, internal / external options, own dose, env radiation): tick or not and sound id equal the runner's rules; 2D flag; Silent Radiation present = no ticks |
| `env` | stubs | arszi value used when a number, engine value when not, formula |
| `external_clicks` | frozen charge results | shared gate for GAMMA panic clicks and native field alerts across the MCM and DAR mode matrix |
| `zone_clicks` | stub `base_zone_touch` | radiation zones gated, other zones untouched, base `false` kept, extra results kept |
| `grain` | stub ppe functions | off: removed once; on: added once, factor = max(dose, half the env level) capped at 1, removed below 0.01; MCM off while active removes it |
| `hud` | stubs | SidHUD bar set to 0 only without geiger, result returned; icon functor and `msv_allowed` for all 16 checkbox combinations x geiger none / backpack / slot; color stages; indicator functor; G_FLAT hook |
| `tooltip` | stub `base_set` | modes 0/1 x geiger: real dose / "???" / rate only; other stats and other lines untouched; flag reset after a call and after an error |
| `options_live` | MCM in memory | every option applied live; delayed re-apply (0.2 s) picks up a later value; invalid list values fall back to defaults; DAR simple mode refreshed |
| `no_mcm` | every MCM value missing | mod defaults |
| `live` | no stubs, real sounds counted | engine calls `Update_Rad` (~every 180 ms); real dose + no geiger = 0 ticks; charged geiger = ticks; discharged = 0 ticks |
| `dar_save` | DAR simple mode | contamination / environment mode saved and restored after a load (overwrites save `claude_autotest`) |

UNCLEAR: DAR not installed (`dar_save`, DAR rows), SidHUD / UI Rework / G_FLAT missing (their checks SKIP), log lines of
`on_game_start` not captured (runner started after the mod).

## Not automated (for Expand)
- Panic clicks (2.2.0): weak and strong fields sound different; clicks stop right after leaving the field.
- Only `detector_geiger2` carried (fatal-error mod): field beeps, clicks, HUD bar, icon conditions.
- How the clicks sound (volume, 2D in the head, rate in a real radiation field).
- Real radiation fields: zone clicks heard / silent per mode (gate is tested with a stub base).
- Film grain look; no grain with the default settings.
- HUD looks: icon colors, mSv number above the icon, SidHUD bar.
- 2.3.0 `hud_bar_slot` (not run): irradiated, charged geiger in the backpack - off: bar filled; on: bar empty; move it to
  the detector slot: bar fills; empty battery: bar empty. MCM page shows both names and hints in English and Russian.
- Inventory tooltip as shown on screen.
- DAR self-scan clicks (played by DAR itself).
