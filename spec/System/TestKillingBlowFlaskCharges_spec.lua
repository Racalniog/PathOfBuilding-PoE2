describe("TestKillingBlowFlaskCharges", function()
	before_each(function()
		newBuild()
	end)

	local function setup(group, customMods, config)
		if group then
			build.skillsTab:PasteSocketGroup(group)
			build.mainSocketGroup = 1
		end
		build.configTab.input.customMods = customMods
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	-- Bounty II (1.0 renamed the INC gem from "Bounty I"; level 1): enemies killed by the supported skill grant 100% more Life/Mana/Charm
	-- flask charges. The base grant per killing blow is not in the PoB data (the gems only carry
	-- the INC stat), so it is the configured approximation (default 0 = excluded). Leap Slam is
	-- Mace-only, so the build needs a weapon.
	local function equip()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nTest Mace\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
	end

	it("grants flask charges per killing blow, scaled by the gem's INC", function()
		equip()
		-- 1 kill/s x 1 charge base x (1 + 100/100) = 2 charges/s per resource
		local output = setup("Leap Slam 20/0  1\nBounty II 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxKillingBlowFlaskCharges = 1 })
		assert.are.near(2, output.KillingBlowLifeFlaskChargeGen, 1e-9)
		assert.are.near(2, output.KillingBlowManaFlaskChargeGen, 1e-9)
		assert.are.near(2, output.KillingBlowCharmFlaskChargeGen, 1e-9)
	end)

	it("is excluded at the default base (0)", function()
		equip()
		local output = setup("Leap Slam 20/0  1\nBounty II 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1 })
		assert.are.equals(0, output.KillingBlowLifeFlaskChargeGen or 0)
		assert.are.equals(0, output.KillingBlowCharmFlaskChargeGen or 0)
	end)

	it("scales linearly with the kill rate", function()
		equip()
		local one = setup("Leap Slam 20/0  1\nBounty II 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxKillingBlowFlaskCharges = 2 })
		local two = setup(nil, "", { approxKillsPerSecond = 2 })
		assert.are.near(2 * one.KillingBlowLifeFlaskChargeGen, two.KillingBlowLifeFlaskChargeGen, 1e-9)
	end)

	it("contributes nothing when approximations are off", function()
		equip()
		local output = setup("Leap Slam 20/0  1\nBounty II 1/0  1", "", { approxKillingBlowFlaskCharges = 1 })
		assert.are.equals(0, output.KillingBlowLifeFlaskChargeGen or 0)
	end)

	it("feeds the flask uptime derivation (inc 18.1 keystone)", function()
		-- The killing-blow charges join the LifeFlaskChargesGenerated channel, so the flask
		-- uptime derivation counts them: 2 charges/s x 4 s duration / 10 charges used = 0.8 share
		equip()
		setup("Leap Slam 20/0  1\nBounty II 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxKillingBlowFlaskCharges = 1 })
		local env = build.calcsTab.mainEnv
		env.flasks = { [{ name = "Test Life Flask", flaskData = { duration = 4, chargesUsed = 10 } }] = true }
		env.player.modDB:NewMod("LifeRecovery", "BASE", 100, "Test Life Flask")
		local output = {
			TotalEHP = 1000,
			Life = 500,
			LifeRecoverable = 500,
			EnergyShieldRecoveryCap = 500,
			ComprehensiveNetLifeRegen = 50 + 100,
		}
		local optimizer = LoadModule("Modules/BuildOptimizer")
		local surv, rate = optimizer.Survivability(output, 10, env)
		-- share 0.8: kept 80 of the flask 100, life = 150 - (100 - 80) = 130
		assert.True(math.abs(rate - 130) < 1e-9, "rate: " .. tostring(rate))
	end)
end)