describe("TestRemnantOrbRecovery", function()
	before_each(function()
		newBuild()
	end)

	local function setup(skill, customMods, config)
		if skill then
			build.skillsTab:PasteSocketGroup(skill)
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

	-- Remnants of Kalguur at level 20 / quality 0: 205 ward per orb, 25% chance to spawn an orb on kill,
	-- 50% chance on stun (capped at one stun-spawn per 3000 ms cooldown). It is a persistent buff, so on its
	-- own it lands no hits and builds no Heavy Stun.
	local kalguur = "Remnants of Kalguur 20/0 1"

	it("recovers ward per second from orbs spawned on kill", function()
		-- 1 kill/s x 25% spawn chance x 205 ward per orb x 100% pickup share = 51.25 ward/s
		local one = setup(kalguur, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.are.near(51.25, one.RemnantWardRecovery, 1e-9)
		-- the kill term is linear in the kill rate: a second kill/s adds another 0.25 x 205 = 51.25
		local two = setup(nil, "", { approxKillsPerSecond = 2 })
		assert.are.near(51.25, two.RemnantWardRecovery - one.RemnantWardRecovery, 1e-9)
	end)

	it("scales the recovery by the configured pickup share", function()
		-- the pickup share stands in for the entity-with-timer model (orbs despawn base_remnant_duration_ms
		-- after spawning if not collected), so only a share of spawned orbs is actually recovered
		local full = setup(kalguur, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		local half = setup(nil, "", { approxRemnantPickupShare = 50 })
		local zero = setup(nil, "", { approxRemnantPickupShare = 0 })
		assert.are.near(51.25, full.RemnantWardRecovery, 1e-9)
		assert.are.near(25.625, half.RemnantWardRecovery, 1e-9)
		assert.are.equals(0, zero.RemnantWardRecovery)
	end)

	it("adds the stun-spawn term when the main skill lands hits", function()
		-- Fireball is the main skill (socket group 1) and Kalguur the remnant buff (group 2). The kill term
		-- alone is still 1 kill/s x 25% x 205 = 51.25; Fireball's hits build a little Heavy Stun, which spawns
		-- extra orbs on top (the stun spawn is capped at one per 3 s, a limit no simple build reaches).
		local output = setup("Fireball 20/0 1\n" .. kalguur, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.is_true(output.RemnantWardRecovery > 51.25)
	end)

	it("produces no recovery with approximations off", function()
		-- the whole term is gated on Condition:UseApproximations, so with it off the estimate contributes nothing
		local output = setup(kalguur, "", { })
		assert.is_nil(output.RemnantWardRecovery)
	end)

	-- Life Remnants at level 20 / quality 0: 410 life per orb, 25% chance to spawn an orb on kill, plus an
	-- unconditioned on-hit spawn capped at one per 3000 ms. It is a persistent buff, so on its own it lands
	-- no hits. (D-014 increment 4: the life family; Grim Feast is not part of it — its remnants feed the
	-- minion-revival side in CalcDefence, not player recovery.)
	-- 1.0: Life Remnants is a tree-granted skill (no gem), so it is pasted by skillId.
	local lifeRemnants = "skillId:LifeRemnantsPlayer Life Remnants 20/0 1"
	-- Mana Remnants at level 20 / quality 0: 281 mana per orb, 25% chance to spawn on killing an enemy
	-- affected by an Elemental Ailment, plus an on-crit spawn vs an ailed enemy (capped at one per 2000 ms).
	-- Both events are ailment-gated. Mana is not a survivability pool, so the term is display-only.
	local manaRemnants = "Mana Remnants 20/0 1"

	it("recovers life per second from Life Remnant orbs spawned on kill", function()
		-- 1 kill/s x 25% x 410 life per orb x 100% pickup = 102.5 life/s; on its own it lands no hits, so the
		-- on-hit term is 0
		local output = setup(lifeRemnants, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.are.near(102.5, output.RemnantLifeRecovery, 1e-9)
	end)

	it("adds the on-hit term when the main skill lands hits", function()
		-- Fireball is the main skill (socket group 1) and Life Remnants the buff (group 2). The kill term is
		-- still 102.5; Fireball's hits spawn extra orbs on top (capped at one per 3 s)
		local output = setup("Fireball 20/0 1\n" .. lifeRemnants, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.is_true(output.RemnantLifeRecovery > 102.5)
	end)

	it("gates the mana recovery on enemies affected by elemental ailments", function()
		-- Mana Remnants alone: no hits and no ailments, so the ailment share is 0 and the term is 0 even with
		-- a configured kill rate
		local idle = setup(manaRemnants, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.are.equals(0, idle.RemnantManaRecovery)
	end)

	it("recovers mana when the main skill afflicts elemental ailments", function()
		-- Fireball is the main skill (socket group 1) and Mana Remnants the buff (group 2). Fireball's fire
		-- damage ignites, so the ailment share is nonzero and the kill/crit terms recover mana (a tiny amount —
		-- the ailment share is the per-hit ignite chance)
		local output = setup("Fireball 20/0 1\n" .. manaRemnants, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.is_true(output.RemnantManaRecovery > 0)
	end)
end)