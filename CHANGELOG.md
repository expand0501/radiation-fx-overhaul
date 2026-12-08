# Changelog - Radiation FX Overhaul by Expand

Earlier builds were named RadiationGeigerOverhaul_GAMMA (1.3.1, 1.3.2, 1.3.3, 1.4.0).

- 1.5.0: first build under the name Radiation FX Overhaul by Expand.
- 1.7.0: (details not recorded)
- 2.0.0: state documented in the readme (geiger sound sources, DAR integration, HUD icon modes, tooltip modes, film grain option).
- 2.1.0: robustness fixes - 2D sound flag fallback, environment radiation read falls back to the engine value when arszi's value is not a number, MCM options re-applied 0.2 s after a change (stale MCM cache, e.g. DOGMA), HUD update wrapped in pcall, DAR mode from a previously loaded save no longer carried over.
- 2.1.1: robustness - wrapped HUD/tooltip/status-icon functions now return the original results; geiger tick skipped when there is no actor.
- 2.1.2: fix - the clicks a radiation field plays itself (engine HUD zone list) were not gated: they played in DAR player contamination mode, with "Play for external radiation" off and with "Only with geiger in detector slot". They now follow the same rules as the other environment clicks (wraps _G.CZone_Touch, like Nitpickers GeigerHush).
  Tested automatically 2026-11-26 (profile Claude Test, runs 20261126-140957 + 20261126-141057): 13 of 13 scenarios PASS, no Lua errors.
- 2.1.3: A discharged geiger counter no longer masks a charged counter elsewhere in the inventory. DAR simple mode restores the saved mode on first update and starts in contamination mode when the save has no valid stored mode.

- 2.1.4: Muted field beeps no longer spend geiger power under this mod's sound rules. Native field beeps and GAMMA panic clicks use charged-counter selection, including the detector slot setting. Manual dosimeter confirmations play independently of ambient clicks. DAR simple-mode persistence follows the integration switch. The charge check reuses the list of carried counters until inventory changes.
- 2.1.5: GAMMA 0.9.6: when its geiger disabler (Oleh's Miscellaneous Sound Improvements) is installed, "Play for internal radiation" defaults to off, keeping that mod's choice (the setting stays changeable; a saved value is kept). The game option "Radiation effect" turns off geiger ticks and film grain again, as in vanilla. MCM defaults come from the script's defaults table (one source). A log line warns when another mod replaces the tick function after this one. Failed optional reads are logged; each geiger tick uses its own sound object, as in vanilla, so ticks no longer cut each other off.
