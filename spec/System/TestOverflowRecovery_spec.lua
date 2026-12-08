describe("TestOverflowRecovery", function()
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

	-- Synthetic output with no recovery sources, so recoveryRate is 0 and the overflow headroom is
	-- isolated in x. pool = LifeRecoverable 500 + EnergyShieldRecoveryCap 500 = 1000.
	local function fakeOutput()
		return {
			TotalEHP = 1000,
			Life = 500,
			LifeRecoverable = 500,
			EnergyShieldRecoveryCap = 500,
		}
	end

	-- The headroom term is gated on a life/ward overflow flag; inject one onto the player modDB.
	local function withOverflowFlag(env)
		env.player.modDB:NewMod("LifeLeechOverflow", "FLAG", true, "Test")
	end

	it("scores no headroom at the default state", function()
		setup()
		local surv, rate = optimizer.Survivability(fakeOutput(), 10, build.calcsTab.mainEnv)
		assert.are.equals(1000, surv)
		assert.are.equals(0, rate)
	end)

	it("adds the configured headroom share to the recovery-equivalent term when a life overflow flag is set", function()
		setup({ useApproximations = true, approxOverflowRecovery = 50 })
		withOverflowFlag(build.calcsTab.mainEnv)
		-- rate 0, x = 0 + 50/100 = 0.5; surv = 1000 x (1 + 0.5/1.5)
		local surv, rate = optimizer.Survivability(fakeOutput(), 10, build.calcsTab.mainEnv)
		assert.are.equals(0, rate)
		assert.True(math.abs(surv - 1000 * (1 + 0.5 / 1.5)) < 1e-6, "surv: " .. tostring(surv))
	end)

	it("scores no headroom when the build has no overflow flag", function()
		setup({ useApproximations = true, approxOverflowRecovery = 50 })
		-- share set but no overflow flag: the headroom must not fire
		local surv, rate = optimizer.Survivability(fakeOutput(), 10, build.calcsTab.mainEnv)
		assert.are.equals(1000, surv)
		assert.are.equals(0, rate)
	end)

	it("ignores the headroom share when approximations are off", function()
		setup({ approxOverflowRecovery = 50 })
		withOverflowFlag(build.calcsTab.mainEnv)
		-- OverflowRecoveryShare is gated on UseApproximations: share reads 0, no headroom
		local surv, rate = optimizer.Survivability(fakeOutput(), 10, build.calcsTab.mainEnv)
		assert.are.equals(1000, surv)
		assert.are.equals(0, rate)
	end)
end)