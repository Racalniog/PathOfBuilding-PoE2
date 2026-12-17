describe("TestSupportTriggers", function()
	before_each(function()
		newBuild()
	end)

	-- Pastes `group` with `weapon` and calculates the skill with id `skillId` of group 1 as the main skill
	local function calc(weapon, group, skillId, config, customMods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. weapon .. "\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(group)
		runCallback("OnFrame")
		build.configTab.input.customMods = customMods or ""
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.mainSocketGroup = 1
		local socketGroup = build.skillsTab.socketGroupList[1]
		for index, skill in ipairs(socketGroup.displaySkillList) do
			if skill.activeEffect.grantedEffect.id == skillId then
				socketGroup.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(skillId, mainSkill.activeEffect.grantedEffect.id)
		return copyTable(build.calcsTab.mainOutput, true), mainSkill
	end
	local approx = { useApproximations = true }

	-- upstream models the supports' triggers exactly (CalcTriggers.lua, configTable), with or without Use approximations; each source
	-- cast is a trigger with the Critical Hit chance, and the cooldown wastes the casts in it (calcCooldownAlignmentImpact)
	local function aligned(interval, cooldown, chance)
		local events = math.max(math.ceil(cooldown / interval - 1e-9), 1)
		return 1 / ((events - 1) * interval + interval / chance)
	end
	local flareCooldown = math.ceil(data.misc.ServerTickRate) / data.misc.ServerTickRate

	it("triggers Mana Flare without Use approximations too", function()
		local output, skill = calc("Wooden Club", "Spark 20/0  1\nMana Flare 1/0  1", "TriggeredManaFlarePlayer")
		assert.are.equals("Mana Flare's Trigger: Spark", skill.infoMessage)
		assert.is_true(skill.skillData.triggered)
		assert.is_true(output.Speed > 0 and output.Speed < 1 / flareCooldown)
	end)

	it("triggers Mana Flare on the supported Spell's Critical Hits, with the cooldown's alignment", function()
		local group = "Spark 20/0  1\nMana Flare 1/0  1"
		for _, crit in ipairs({ 10, 20, 30, 40, 45, 50, 100 }) do
			newBuild()
			local mods = "+" .. crit .. "% to Critical Hit Chance"
			local spark = calc("Wooden Club", group, "SparkPlayer", approx, mods)
			local chance = spark.CritChance / 100
			newBuild()
			local output, skill = calc("Wooden Club", group, "TriggeredManaFlarePlayer", approx, mods)
			assert.are.equals("Mana Flare's Trigger: Spark", skill.infoMessage)
			assert.are.near(aligned(1 / spark.Speed, flareCooldown, chance), output.Speed, 1e-9)
			assert.is_true(output.Speed <= spark.Speed * chance * (1 + 1e-12) and output.Speed <= output.TriggerRateCap)
			assert.are.near(output.AverageDamage * output.Speed, output.TotalDPS, 1e-6)
		end
		-- every Hit a Critical Hit, one per 0.7 s cast: the 1 s cooldown (31 server ticks) lets every second one trigger
		newBuild()
		local output = calc("Wooden Club", group, "TriggeredManaFlarePlayer", approx, "+100% to Critical Hit Chance")
		assert.are.near(1 / 0.7 / 2, output.Speed, 1 / 0.7 / 2 * 2e-3)
	end)

	it("recalculates a support-triggered skill's Full DPS when only its source changes", function()
		calc("Wooden Club", "Spark 20/0  1\nMana Flare 1/0  1", "TriggeredManaFlarePlayer", approx, "+30% to Critical Hit Chance")
		build.skillsTab.socketGroupList[1].includeInFullDPS = true
		build.buildFlag = true
		runCallback("OnFrame")
		-- the per-skill Full DPS cache keys a skill on its own mod list: Mana Flare's doesn't change when Spark becomes Arc
		local calcFunc = build.calcsTab:GetMiscCalculator(build)
		local gem = build.skillsTab.socketGroupList[1].gemList[1]
		gem.gemData = data.gems[data.gemForBaseName["arc"]]
		local fast = calcFunc(nil, true, { nodeAlloc = true, requirementsItems = true, requirementsGems = true, skipEHP = true, fullDPSOnly = true })
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals("Mana Flare's Trigger: Arc", build.calcsTab.mainEnv.player.mainSkill.infoMessage)
		assert.are.near(build.calcsTab.mainOutput.FullDPS, fast.FullDPS, 1e-6)
	end)

	it("previews a hovered gem from the group's current state", function()
		-- the gem-sorting fast path reuses one environment: the source rates it caches must not outlive one call
		calc("Wooden Club", "Spark 20/0  1\nMana Flare 1/0  1", "TriggeredManaFlarePlayer", approx, "+30% to Critical Hit Chance")
		local calcFunc = build.calcsTab:GetMiscCalculator(build)
		local fastOptions = { nodeAlloc = true, requirementsItems = true, requirementsGems = true, skipEHP = true }
		local before = calcFunc(nil, false, fastOptions).Speed
		local gemData = data.gems[data.gemForBaseName["rapid casting i support"]]
		table.insert(build.skillsTab.socketGroupList[1].gemList, { level = 1, quality = 0, count = 1, enabled = true, gemId = gemData.id, nameSpec = gemData.name, skillId = gemData.grantedEffectId, gemData = gemData })
		local preview = calcFunc(nil, false, fastOptions).Speed
		local fresh = calcFunc({ }).Speed
		assert.is_true(fresh > before * 1.05)
		assert.are.near(fresh, preview, 1e-9)
	end)


	it("doesn't trigger from a triggered skill", function()
		-- Fireball triggered by Cast on Critical, supported by Mana Flare: no source, so the Mana Flare is a self-cast
		local output, skill = calc("Wooden Club", "Cast on Critical 20/0  1\nFireball 20/0  1\nMana Flare 1/0  1", "TriggeredManaFlarePlayer", approx)
		assert.are.equals("No Mana Flare Triggering Skill Found", skill.infoMessage)
		assert.are.equals("DPS reported assuming Self-Cast", skill.infoMessage2)
		assert.is_nil(skill.skillData.triggered)
		assert.are.near(1 / flareCooldown, output.Speed, 1e-9)
	end)

	it("triggers Coursing Current on Shocks, capped by its cooldown with stored uses", function()
		local group = "Spark 20/0  1\nCoursing Current 1/0  1"
		local mods = "+100% chance to Shock"
		local spark = calc("Wooden Club", group, "SparkPlayer", approx, mods)
		assert.are.equals(100, spark.ShockChance)
		newBuild()
		local output, skill = calc("Wooden Club", group, "TriggeredDeadlyCurrentPlayer", approx, mods)
		assert.are.equals("Coursing Current's Trigger: Spark", skill.infoMessage)
		assert.are.near(spark.Speed * spark.HitChance / 100, output.Speed, 1e-9)
		-- 8.6 Shocks per second, more than its 0.2 s cooldown allows: 6 stored uses smooth it to 1 / 0.2 (no tick rounding)
		newBuild()
		output = calc("Wooden Club", group, "TriggeredDeadlyCurrentPlayer", approx, mods .. "\n500% increased Cast Speed")
		assert.are.equals(0.2, data.skills.TriggeredDeadlyCurrentPlayer.levels[1].cooldown)
		assert.are.near(5, output.Speed, 1e-9)
	end)

	it("triggers Fan the Flames on Hits against Ignited enemies, the enemy configured as Ignited", function()
		local group = "Wind Blast 20/0  1\nFan The Flames I 1/0  1"
		local wind = calc("Long Quarterstaff", group, "GaleStrikePlayer", approx)
		newBuild()
		local output, skill = calc("Long Quarterstaff", group, "TriggeredFanTheFlamesPlayer", { conditionEnemyIgnited = true })
		assert.are.equals("Fan the Flames's Trigger: Wind Blast", skill.infoMessage)
		assert.is_true(output.Speed > 0 and output.Speed <= wind.Speed * wind.HitChance / 100 * (1 + 1e-9))
		-- an enemy that isn't Ignited: no triggers
		newBuild()
		output, skill = calc("Long Quarterstaff", group, "TriggeredFanTheFlamesPlayer", approx)
		assert.are.equals(0, output.Speed)
	end)

	it("triggers Fiery Death on kills of Ignited enemies and Doom Blast once per use of a Curse (every Hit assumed to kill)", function()
		local output, skill = calc("Wooden Club", "Fireball 20/0  1\nFiery Death 1/0  1", "TriggeredFieryDeathPlayer", { conditionEnemyIgnited = true })
		assert.are.equals("Fiery Death's Trigger: Fireball", skill.infoMessage)
		assert.is_true(output.Speed > 0)
		-- Impending Doom: when the Cursed enemy is killed, assumed on every use of the Curse
		newBuild()
		local curse = calc("Wooden Club", "Vulnerability 20/0  1\nImpending Doom 1/0  1", "VulnerabilityPlayer", approx)
		newBuild()
		output, skill = calc("Wooden Club", "Vulnerability 20/0  1\nImpending Doom 1/0  1", "DoomBlastPlayer", approx)
		assert.are.equals("Doom Blast's Trigger: Vulnerability", skill.infoMessage)
		assert.is_true(output.Speed > 0 and output.Speed <= curse.Speed * (1 + 1e-9))
	end)
end)
