-- Feast of Flesh corpse->Life/Mana recovery (D-014 inc 18.3). The gem (fromItem — the optimizer's
-- socket pool never offers it, but the calc scores it whenever the skill is active from any
-- source) recovers Life/Mana per corpse consumed. The corpse block's steady rate = use rate x
-- corpses per use x per-corpse amount x availability share, written as plain recovery mods.
-- The 3 s window is flattened to a steady rate; the use rate proxies the main skill's action
-- rate (the Gorge caveat). The spec pastes the gem directly — the harness accepts it even though
-- the optimizer excludes fromItem gems from its candidate pool.
describe("TestFeastOfFlesh", function()
	before_each(function()
		newBuild()
	end)

	local function setup(group, config)
		build.skillsTab:PasteSocketGroup(group)
		build.mainSocketGroup = 1
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("recovers Life/Mana per corpse consumed, scaled by the availability share", function()
		local output, env = setup("skillId:FeastOfFleshPlayer Feast of Flesh 1/0  1", {
			useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4,
		})
		assert.True(env.player.modDB:Flag(nil, "Condition:UseApproximations"))
		-- Steady state 1 kill/s x 4 s lifetime = 4 corpses >= the share cap -> share 100.
		assert.are.equals(100, output.CorpseAvailabilityShare)
		-- 5 corpses per use (the gem's own constant) x 21 Life/Mana per corpse @ L1.
		assert.True(math.abs(output.Speed * 5 * 21 - output.CorpseFeastLifeRecovery) < 1e-6,
			"life: " .. tostring(output.CorpseFeastLifeRecovery))
		assert.True(math.abs(output.Speed * 5 * 21 - output.CorpseFeastManaRecovery) < 1e-6,
			"mana: " .. tostring(output.CorpseFeastManaRecovery))
		-- The recovery lands as plain recovery mods, so the life recovery breakdown and the
		-- recoveryRate survivability term count it (the source is not a flask name).
		local foundLife, foundMana
		for _, m in ipairs(env.player.modDB:Tabulate("BASE", nil, "LifeRecovery")) do
			if m.mod.source == "Feast of Flesh (approx.)" then foundLife = m end
		end
		for _, m in ipairs(env.player.modDB:Tabulate("BASE", nil, "ManaRecovery")) do
			if m.mod.source == "Feast of Flesh (approx.)" then foundMana = m end
		end
		assert.is_not_nil(foundLife)
		assert.is_not_nil(foundMana)
		assert.True(math.abs(foundLife.mod.value - output.CorpseFeastLifeRecovery) < 1e-6)
		assert.True(math.abs(foundMana.mod.value - output.CorpseFeastManaRecovery) < 1e-6)
	end)

	it("scales with the corpse lifetime through the availability share", function()
		-- kills x lifetime < 1 caps the share below 100: 0.1 x 2 = 0.2 -> share 20.
		local output = setup("skillId:FeastOfFleshPlayer Feast of Flesh 1/0  1", {
			useApproximations = true, approxKillsPerSecond = 0.1, approxCorpseLifetime = 2,
		})
		assert.are.equals(20, output.CorpseAvailabilityShare)
		assert.True(math.abs(output.Speed * 5 * 21 * 0.2 - output.CorpseFeastLifeRecovery) < 1e-6,
			"life: " .. tostring(output.CorpseFeastLifeRecovery))
	end)

	it("is zero when the approximations are off", function()
		local output = setup("skillId:FeastOfFleshPlayer Feast of Flesh 1/0  1", { useApproximations = false })
		assert.is_nil(output.CorpseFeastLifeRecovery)
	end)
end)