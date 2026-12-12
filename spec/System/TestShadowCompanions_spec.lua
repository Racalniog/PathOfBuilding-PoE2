describe("TestShadowCompanions", function()
	-- D-016 increment 1 (docs/phase-decisions.md): Shadow companions score via the trigger-frequency event loop.
	-- * Virulent Burst — Viper Strike's ambush empower ("Ambushing an enemy Empowers your next 3 Melee Attacks
	--   to Trigger Virulent Burst on Hit"); the ambush rate is the ApproxAmbushesPerSecond config input
	--   (the engine has no stealth model, D-017)
	-- * Shade Explosion — the Volatile Shades support on a shade-creating skill; the shade-death rate is the
	--   ApproxShadeDeathsPerSecond config input
	-- Gating: CalcSetup adds the companion off the mapped skillData markers (hidden-Thorns pattern), CalcOffence
	-- scores it; both check Condition:UseApproximations.

	local optimizer, calcs

	before_each(function()
		-- Shadow/1.0 skills need the 1.0 tree (the default latestTreeVersion); no 0_5 pin here
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
		calcs = require("Modules.CalcBase")
	end)

	local quickOptions = {
		rounds = 1, points = 8, ascendancyPoints = 2, maxSupports = 2, supportStarts = 1,
		baseCandidates = 1, weaponCombos = 1, treeVerify = 3, treeRefineFails = 1,
		runes = false, auxSkills = false, flasks = false, uniquePairAnchors = 1,
		weaponSets = false, treeWidth = 1,
	}

	local approxConfig = { useApproximations = true, approxAmbushesPerSecond = 1, approxShadeDeathsPerSecond = 1 }

	-- D-016 stealth gate: Virulent Burst only fires on an AMBUSH, and ambushing requires Stealth, so the
	-- companion is only created when a grantsStealth skill (Eclipse) is socketed. Socket it the same way
	-- the Volatile Shades test sockets its support: into the main group, then a fresh OnFrame pass.
	local function socketEclipse(build)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SkillGemEclipse", nameSpec = "Eclipse", skillId = "EclipsePlayer",
		}
		build.skillsTab:ProcessSocketGroup(group)
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function findSkill(env, skillId)
		for _, s in ipairs(env.player.activeSkillList) do
			if s.activeEffect.grantedEffect.id == skillId then
				return s
			end
		end
	end

	it("Viper Strike: the ambush-empower marker flows, the Virulent Burst companion is added and scored", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local env = build.calcsTab.mainEnv
		-- the mapped marker (SkillStatMap: viper_strike_on_first_hit_from_stealth_empower...) reaches the skill's skillData
		assert.is_true((env.player.mainSkill.skillData.viperStrikeEmpowerNovaHits or 0) > 0)
		-- the stealth gate: no stealth source yet, so socket Eclipse to turn Virulent Burst on
		assert.is_nil(findSkill(env, "TriggeredViperStrikeNovaPlayer"))
		socketEclipse(build)
		env = build.calcsTab.mainEnv
		-- the gated CalcSetup wiring added the companion and the CalcOffence event loop scored it
		local nova = findSkill(env, "TriggeredViperStrikeNovaPlayer")
		assert.is_not_nil(nova)
		assert.is_true((calcs.getCachedOutputValue(env, nova, "AverageDamage") or 0) > 0)
		assert.is_true((build.calcsTab.mainOutput.VirulentBurstDPS or 0) > 0)
	end)

	it("Viper Strike: no stealth source keeps Virulent Burst silent even with approximations on", function()
		-- mechanic gate (correctness, D-016): without a socketed grantsStealth skill there are no ambushes,
		-- so the companion is never created regardless of the frequency approximation
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local env = build.calcsTab.mainEnv
		assert.is_nil(findSkill(env, "TriggeredViperStrikeNovaPlayer"))
		assert.is_nil(build.calcsTab.mainOutput.VirulentBurstDPS)
	end)

	it("Viper Strike: ambushes/s = 0 removes the Virulent Burst term", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike",
			config = { useApproximations = true, approxAmbushesPerSecond = 0 } }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build) -- stealth source present; the rate approximation is what removes the term now
		assert.is_true((build.calcsTab.mainOutput.VirulentBurstDPS or 0) == 0)
	end)

	it("Shadow Extraction + Volatile Shades: the Shade Explosion companion is added and scored", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Shadow Extraction", config = approxConfig }))
		-- the companion's explosion scales off the build's added damage, so optimize first (gear); the
		-- optimizer evicts supports it values below its own picks, so socket Volatile Shades afterwards
		optimizer.Optimize(build, quickOptions)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SupportGemVolatileShades", nameSpec = "Volatile Shades", skillId = "SupportVolatileShadesPlayer",
		}
		build.skillsTab:ProcessSocketGroup(group)
		build.buildFlag = true
		runCallback("OnFrame")
		local env = build.calcsTab.mainEnv
		local data = env.player.mainSkill.skillData
		-- the support's constantStat merges onto the socketed skill (supportTriggerChance precedent) and the
		-- shade-creation marker is the skill's own
		assert.is_true((data.volatileShadesExplosion or 0) > 0)
		assert.is_true((data.shadeBaseMaximumLife or 0) > 0)
		local explosion = findSkill(env, "TriggeredVolatileShadesExplosionPlayer")
		assert.is_not_nil(explosion)
		assert.is_true((calcs.getCachedOutputValue(env, explosion, "AverageDamage") or 0) > 0)
		assert.is_true((build.calcsTab.mainOutput.ShadeExplosionDPS or 0) > 0)
	end)

	it("no companion and no term while approximations are off", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike" }))
		optimizer.Optimize(build, quickOptions)
		local env = build.calcsTab.mainEnv
		assert.is_nil(findSkill(env, "TriggeredViperStrikeNovaPlayer"))
		assert.is_nil(build.calcsTab.mainOutput.VirulentBurstDPS)
	end)
end)