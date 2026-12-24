-- Offline tests for the panic clicks (tools\lua-test.ps1 -Mod radiation-fx-overhaul).
-- 2.2.0: GAMMA's 5 clicks per mSv, one per frame, made every field sound the same.
local T = require("harness")

-- plays `sec` seconds at 60 fps in a field of the given power (hits every 0.1 s, immunity 0.9), then 2 s outside it;
-- returns clicks per second inside and the clicks after leaving
local function walk(power, sec, allowed)
	local now, clicks, event, cbs = 100000, 0, nil, {}
	local actor = { radiation = 0, alive = function() return true end }
	local s = T.load_script("geiger_panic_while_gaining_rads", {
		time_global = function() return now end,
		db = { actor = actor },
		load_var = function() return false end,
		utils_obj = { play_sound = function() clicks = clicks + 1 end },
		zzz_rad_geiger_overhaul = { MSV_PER_RADIATION = 3870, external_click_allowed = function() return allowed end },
		RegisterScriptCallback = function(name, f) cbs[name] = f end,
		CreateTimeEvent = function(_, _, _, f) event = event or f end,
		RemoveTimeEvent = function() event = nil end,
	})
	s.on_game_start()
	local zone = { section = function() return "zone_field_radioactive_average" end }
	local last = now
	local function frame()
		now = now + 1000 / 60
		if event and event() == true then event = nil end
	end
	for _ = 1, sec * 60 do
		if now - last >= 100 then
			last = now
			cbs.actor_on_before_hit({ draftsman = zone })
			actor.radiation = actor.radiation + power * 0.1 * 0.9
		end
		frame()
	end
	local inside = clicks
	for _ = 1, 120 do frame() end
	return inside / sec, clicks - inside
end

T.test("stronger fields click faster, never above the cap", function()
	local weak, mid, strong = walk(0.01, 5, true), walk(0.02, 5, true), walk(0.06, 5, true)
	T.ok(weak > 2 and weak < 5, "weak " .. weak)
	T.ok(mid > weak * 1.5, "mid " .. mid)
	T.ok(strong > mid * 1.5 and strong <= 15.5, "strong " .. strong)
end)

T.test("clicks stop right after leaving the field", function()
	local _, after = walk(0.06, 5, true)
	T.ok(after <= 3, "after leaving " .. after)
end)

T.test("no clicks when external clicks are not allowed", function()
	T.eq((walk(0.06, 5, false)), 0)
end)

return T.run()
