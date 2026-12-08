describe("TestArmourBreakUptime", function()
	before_each(function()
		newBuild()
	end)

	local function setup(config)
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	-- Fully Broken Armour (1.0.0) grants +25% PhysicalDamageTaken on the enemy when the
	-- "Is enemy Armour Broken?" toggle is on. The D-014 approximation scales the gain by the
	-- configured armour-break uptime share (a time-average, since the engine has no
	-- armour-break timeline); approximations-off (or 100%) leaves the gain unchanged.
	-- the gain is a ModFlag.Hit mod; Sum with cfg=nil only matches unflagged mods (ModDB:SumInternal)
	local function physTaken()
		return build.calcsTab.mainEnv.enemyDB:Sum("INC", { flags = ModFlag.Hit }, "PhysicalDamageTaken")
	end

	it("applies the full 25% at 100% uptime", function()
		setup({ conditionEnemyArmourBroken = true, useApproximations = true, approxArmourBreakUptime = 100 })
		assert.True(math.abs(physTaken() - 25) < 1e-9, "got: " .. tostring(physTaken()))
	end)

	it("scales by the configured uptime share", function()
		setup({ conditionEnemyArmourBroken = true, useApproximations = true, approxArmourBreakUptime = 40 })
		assert.True(math.abs(physTaken() - 10) < 1e-9, "got: " .. tostring(physTaken()))
	end)

	it("is unchanged when approximations are off", function()
		setup({ conditionEnemyArmourBroken = true })
		assert.True(math.abs(physTaken() - 25) < 1e-9, "got: " .. tostring(physTaken()))
	end)
end)