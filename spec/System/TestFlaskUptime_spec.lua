describe("TestFlaskUptime", function()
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

	-- Put a flask in the env and a flask-sourced LifeRecovery mod so recoveryRate's flask branch
	-- tabulates a known rate. ComprehensiveNetLifeRegen is supplied as base regen (50) + flask (100).
	local function withFlask(env, flaskRate)
		env.flasks = { [{ name = "Test Life Flask" }] = true }
		env.player.modDB:NewMod("LifeRecovery", "BASE", flaskRate, "Test Life Flask")
		return {
			TotalEHP = 1000,
			Life = 500,
			LifeRecoverable = 500,
			EnergyShieldRecoveryCap = 500,
			ComprehensiveNetLifeRegen = 50 + flaskRate,
		}
	end

	it("excludes flask recovery at the default state", function()
		setup()
		local output = withFlask(build.calcsTab.mainEnv, 100)
		-- share 0: life = 150 - 100 = 50 (base regen only)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.are.equals(50, rate)
	end)

	it("counts flask recovery at the configured uptime share", function()
		setup({ useApproximations = true, approxFlaskUptime = 50 })
		local output = withFlask(build.calcsTab.mainEnv, 100)
		-- share 0.5: life = 150 - 100 x 0.5 = 100
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 100) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("counts the full flask recovery at 100% uptime", function()
		setup({ useApproximations = true, approxFlaskUptime = 100 })
		local output = withFlask(build.calcsTab.mainEnv, 100)
		-- share 1: life = 150 - 100 x 0 = 150
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 150) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("ignores the share when approximations are off", function()
		setup({ approxFlaskUptime = 50 })
		local output = withFlask(build.calcsTab.mainEnv, 100)
		-- FlaskUptimeShare is gated on the mod is absent: share reads 0, flask excluded
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.are.equals(50, rate)
	end)
end)