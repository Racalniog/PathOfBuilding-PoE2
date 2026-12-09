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

	-- inc 18.1: the flask's share is derived from the charge economy when the build generates charges.
	-- A flask lasts `duration` seconds per use and costs `chargesUsed` charges; generation G (charges/s)
	-- keeps it active for min(1, G x duration / chargesUsed) of the horizon.
	local function withGeneratedFlask(env, flaskRate, genPerSec, duration, chargesUsed)
		env.flasks = { [{ name = "Test Life Flask", flaskData = { duration = duration, chargesUsed = chargesUsed } }] = true }
		env.player.modDB:NewMod("LifeFlaskChargesGenerated", "BASE", genPerSec, "Test")
		env.player.modDB:NewMod("LifeRecovery", "BASE", flaskRate, "Test Life Flask")
		return {
			TotalEHP = 1000,
			Life = 500,
			LifeRecoverable = 500,
			EnergyShieldRecoveryCap = 500,
			ComprehensiveNetLifeRegen = 50 + flaskRate,
		}
	end

	it("derives the flask uptime share from charge generation", function()
		setup({ useApproximations = true })
		-- G = 2.5 charges/s, duration 4 s, 10 charges per use -> share = min(1, 2.5 x 4 / 10) = 1
		local output = withGeneratedFlask(build.calcsTab.mainEnv, 100, 2.5, 4, 10)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 150) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("caps the derived share at 1 when generation outpaces the flask", function()
		setup({ useApproximations = true })
		-- G = 10, duration 4, 10 used -> 10 x 4 / 10 = 4, capped to 1: full count
		local output = withGeneratedFlask(build.calcsTab.mainEnv, 100, 10, 4, 10)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 150) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("scales the derived share by the flask economy", function()
		setup({ useApproximations = true })
		-- G = 1 charge/s base +50% FlaskChargesGained -> 1.5; duration 4, 10 used -> share 0.6
		-- kept = 100 x 0.6 = 60; life = 150 - (100 - 60) = 110
		build.calcsTab.mainEnv.player.modDB:NewMod("FlaskChargesGained", "INC", 50, "Test")
		local output = withGeneratedFlask(build.calcsTab.mainEnv, 100, 1, 4, 10)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 110) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("falls back to the configured share without generation", function()
		setup({ useApproximations = true, approxFlaskUptime = 50 })
		-- No generation mods: the derived share is 0, the flat configured share applies
		local output = withFlask(build.calcsTab.mainEnv, 100)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.True(math.abs(rate - 100) < 1e-9, "rate: " .. tostring(rate))
	end)

	it("ignores generation when approximations are off", function()
		setup()
		-- Generation present but UseApproximations off: derived nil, flat share (absent) = 0
		local output = withGeneratedFlask(build.calcsTab.mainEnv, 100, 10, 4, 10)
		local surv, rate = optimizer.Survivability(output, 10, build.calcsTab.mainEnv)
		assert.are.equals(50, rate)
	end)
end)