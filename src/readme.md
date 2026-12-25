**Radiation FX Overhaul by Expand 2.4.0**

For S.T.A.L.K.E.R. Anomaly G.A.M.M.A. Author: Expand

Standalone: needs no other radiation mod.

**What it does**
1. Geiger ticks play only when you carry a geiger counter (anywhere in the inventory) whose battery has charge. Without one there are no clicks, even when irradiated (replaces "No geiger sound in my head").
   The upgraded dosimeter of the fatal-error mod (`detector_geiger2`) counts as a geiger counter too.
   Geiger clicks (MCM):
   - Play for internal radiation (default on; default off when the geiger disabler from Oleh's Miscellaneous Sound Improvements is installed, as in up-to-date GAMMA 0.9.5.1 and later, because this mod takes over the function that mod empties): clicks for your own dose
   - Play for external radiation (default on): clicks while you stand in a radiation field
   - Only with geiger in detector slot (default off): the charged geiger must be in the detector slot (sound only)
   - DAR Dosimeter Enhanced integration (default on, used only if DAR is installed): overrides internal/external.
     Environment mode = environment clicks; contamination mode = body clicks; DAR self-scan mode = environment clicks (DAR plays body clicks during the self-scan).
     When integration is on, DAR's simple-mode selection is saved and restored on load. Turning integration off gives DAR control of its selection and restores the internal/external checkboxes.
   The game's own option Options > Video > Player > "Radiation effect" still works as in vanilla: turned off, there are no geiger ticks and no film grain.
   GAMMA's panic clicks while gaining dose are slowed down (0.1 per mSv gained, at most about 15 per second), so stronger fields sound stronger. They and native field beeps follow the external click rules. Muting field beeps through these rules also prevents their battery drain. The manual dosimeter key still gives its usual confirmation.
2. No radiation grain on screen (vanilla radiation effect and radioactive zone post-process).
   MCM "Film grain" (off by default): brings back the radiation film grain; its strength follows your own dose and, at half strength, the radiation around you. With Grain RGB & Psi Color Effects Remover installed the grain is invisible, because that mod blanks the effect.
3. The HUD radiation bar (SidHUD bar from G.A.M.M.A. Minimalist HUD) shows 0 without a charged geiger counter. MCM "Only with a charged geiger in the detector slot" (default off): it shows your dose only with the counter in the slot.
4. Inventory (UI Rework G.A.M.M.A. Style): the radiation icon still lights up and its tooltip still opens. MCM option for the dose line:
   - Always hidden: the dose is removed from the tooltip (the radiation removal rate of your gear stays)
   - Shown only with charged geiger (default): "???" without a charged geiger counter, the real mSv value with one
   Without UI Rework the inventory shows no dose at all, so nothing is changed there.
5. HUD radiation status icon, MCM checkboxes (every condition you tick must be met):
   - Show radiation icon (default on)
   - Only with a charged geiger in the inventory (default off)
   - Only with a charged geiger in the detector slot (default off; stricter than the inventory condition)
   - Show mSv above the icon (default on): G_FLAT's "Msv Above Radiation Icon" (part of base G.A.M.M.A.) writes the dose above the visible icon while you carry a charged geiger counter
   The icon color changes at 350 mSv (coughing starts), 1000 mSv (clear health loss) and 2000 mSv (death within half a minute).
   Updating from 2.1.5 or older: the old icon list is gone, so set the icon once again if you had changed it.
6. New game: the Geiger counter can be picked in the starting loadout screen (100 points, every faction and economy difficulty). Needs GAMMA's Starting Loadouts. If you use my "Geiger Counter Starting Loadout", you can disable it.

Not touched: Wearable Devices, the dosimeter self-scan from DAR Dosimeter Enhanced, item stats (smokes, drinks).

**Compatibility**
- Works with or without: DAR Dosimeter Enhanced, Grain RGB & Psi Color Effects Remover, G_FLAT's Msv Above Radiation Icon, G.A.M.M.A. Minimalist HUD, UI Rework G.A.M.M.A. Style.
- Replaces "Radiation_Overhaul - Silent Radiation" and "No geiger sound in my head" (both can be disabled). If Silent Radiation stays enabled, its ticks also require a charged geiger.
- Give Radiation FX Overhaul higher MO2 priority than Scrunkly's Collection and Jack Harris's Anti Lag if present. It replaces their `geiger_panic_while_gaining_rads.script` so panic clicks use the same charged-counter rules as field beeps. No new game needed.

**Check**
After loading a save, the log (Anomaly\appdata\logs) shows lines starting with [zzz_rad_geiger_overhaul] saying what was patched.
