-- Nightguard reservation pool (1.0.0 keystone "Embrace the Night").
-- Damage taken is first Reserved from Nightguard; only the remainder hits Life/ES.
-- The pool is modelled like Runic Ward but is a fixed BASE-only reservation pool;
-- the 5-second reservation window is ignored (ponytail in CalcDefence, Phase 6 calibration).
describe("Nightguard reservation pool", function()
	local optimizer

	before_each(function()
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("is zero without the keystone mods", function()
		local output, env = rebuild()
		assert.equals(0, output.Nightguard or 0)
		local surv = optimizer.Survivability(output, 4, env)
		assert.is_truthy(surv)
	end)

	it("counts the pool and raises effective hit pool when granted", function()
		local output0, env0 = rebuild()
		local surv0 = optimizer.Survivability(output0, 4, env0)

		build.configTab.input.customMods = "+1000 to maximum Nightguard"
		local output, env = rebuild()
		assert.is_true((output.Nightguard or 0) >= 1000, "nightguard pool: "..tostring(output.Nightguard))

		-- Nightguard absorbs damage before Life/ES, so the simulated hit pool grows
		assert.is_true((output.TotalEHP or 0) > (output0.TotalEHP or 0),
			"TotalEHP with nightguard ("..tostring(output.TotalEHP)..") should exceed baseline ("..tostring(output0.TotalEHP)..")")
		local surv = optimizer.Survivability(output, 4, env)
		assert.is_true(surv > surv0, "survivability with nightguard ("..tostring(surv)..") should exceed baseline ("..tostring(surv0)..")")
	end)
end)