-- Runic ward regeneration in the optimizer's survivability recovery term.
-- Ward regen is a deterministic engine output (resource loop in CalcDefence), so unlike the
-- recharge approximation it needs no gate: builds without ward contribute 0 (reload-safe),
-- builds with ward count WardRegenRecovery and add the Ward pool.
describe("Ward recovery in the survivability score", function()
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

	it("contributes nothing without ward", function()
		local output, env = rebuild()
		assert.equals(0, output.WardRegenRecovery or 0)
		assert.equals(0, output.Ward or 0)
		local _, rate = optimizer.Survivability(output, 4, env)
		assert.is_truthy(rate)
	end)

	it("counts ward regeneration in the rate and the ward pool", function()
		local output0, env0 = rebuild()
		local _, rate0 = optimizer.Survivability(output0, 4, env0)

		build.configTab.input.customMods = "+100 to maximum Runic Ward\nregenerate 10 Runic Ward per second"
		local output, env = rebuild()
		assert.is_true((output.Ward or 0) >= 100, "ward pool: "..tostring(output.Ward))
		assert.is_true((output.WardRegenRecovery or 0) > 0, "ward regen: "..tostring(output.WardRegenRecovery))

		local _, rate = optimizer.Survivability(output, 4, env)
		assert.is_true(rate > rate0, "rate with ward ("..tostring(rate)..") should exceed baseline ("..tostring(rate0)..")")
	end)
end)