-- Offline tests for the DAR dosimeter mode (tools\lua-test.ps1 -Mod radiation-fx-overhaul).
-- DAR (simple mode) puts the dosimeter back to player contamination on any option change.
local T = require("harness")

local function setup(dar_first)
	local device = { dosimeter_env_rads_mode = true }
	local events, cbs, opt = {}, {}, { dar_integration = true, simple = true }
	local s = T.load_script("zzz_rad_geiger_overhaul", {
		time_global = function() return 100000 end,
		db = { actor = { radiation = 0 } },
		level = { get_env_rads = function() return 0 end, add_pp_effector = function() end,
			remove_pp_effector = function() end, set_pp_effector_factor = function() end },
		item_device = device,
		item_geiger_mcm = { get_config = function() return opt.simple end },
		ui_mcm = { get = function(path) if path:find("dar_integration") then return opt.dar_integration end end },
		actor_effects = { Update_Rad = function() end },
		ini_sys = { section_exist = function() return false end },
		printf = function() end,
		RegisterScriptCallback = function(name, f) cbs[name] = f end,
		CreateTimeEvent = function(_, id, _, f) events[id] = events[id] or f end,
	})
	s.on_game_start()
	cbs.actor_on_first_update() -- reads the options; a new game starts in contamination
	device.dosimeter_env_rads_mode = true -- the player switches to environment
	s.actor_effects.Update_Rad(nil)
	local function change(apply)
		if apply then apply(opt) end
		local function dar() if opt.simple then device.dosimeter_env_rads_mode = false end end
		if dar_first then dar() end
		cbs.on_option_change()
		if not dar_first then dar() end
	end
	local function later()
		s.actor_effects.Update_Rad(nil) -- may run before the delayed call
		for id, f in pairs(events) do f() events[id] = nil end
	end
	local function saved()
		local m = {}
		cbs.save_state(m)
		return m.rad_geiger_overhaul and m.rad_geiger_overhaul.dar_env
	end
	return device, change, later, saved
end

for _, dar_first in ipairs({ true, false }) do
	T.test("environment mode survives option changes, DAR callback " .. (dar_first and "first" or "last"), function()
		local device, change, later, saved = setup(dar_first)
		change()
		T.eq(saved(), true, "saved before the delayed call")
		change()
		later()
		T.eq(device.dosimeter_env_rads_mode, true)
		T.eq(saved(), true)
	end)
end

T.test("integration off: DAR's reset stays", function()
	local device, change, later = setup(false)
	change(function(o) o.dar_integration = false end)
	later()
	T.eq(device.dosimeter_env_rads_mode, false)
end)

return T.run()
