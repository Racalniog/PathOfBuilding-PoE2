describe("TestESRechargeUptime", function()
	local optimizer

	before_each(function()
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
	end)

	local function setup(config)
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	-- Synthetic output: the fields recoveryRate and Survivability read, with a known ES recharge rate
	local function fakeOutput(esRecharge)
		return {
			TotalEHP = 1000,
			Life = 500,
			LifeRecoverable = 500,
			EnergyShieldRecoveryCap = 500,
			EnergyShieldRecharge = esRecharge,
		}
	end

	it("excludes recharge at the default state", function()
		setup()
		local surv, rate = optimizer.Survivability(fakeOutput(100), 10, build.calcsTab.mainEnv)
		assert.are.equals(1000, surv)
		assert.are.equals(0, rate)
	end)

	it("counts ES recharge at the configured uptime share", function()
		setup({ useApproximations = true, approxESRechargeUptime = 50 })
		-- rate = 100 x 50% = 50; x = 50 x 10 / 1000 = 0.5; surv = 1000 x (1 + 0.5/1.5)
		local surv, rate = optimizer.Survivability(fakeOutput(100), 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 50) < 1e-9, "rate: " .. tostring(rate))
		assert.True(math.abs(surv - 1000 * (1 + 0.5 / 1.5)) < 1e-6, "surv: " .. tostring(surv))
	end)

	it("ignores the share when approximations are off", function()
		setup({ approxESRechargeUptime = 50 })
		local surv, rate = optimizer.Survivability(fakeOutput(100), 10, build.calcsTab.mainEnv)
		assert.are.equals(1000, surv)
		assert.are.equals(0, rate)
	end)
end)