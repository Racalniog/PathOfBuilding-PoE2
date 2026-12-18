describe("TestNodeTriggers", function()
	before_each(function()
		newBuild()
	end)

	-- Sorceress, Stormweaver, the node that grants Elemental Storm and triggers it on Critical Hits with Spells (found by its text)
	local function allocStormNode()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap.Sorceress)
		for ascendClassId, ascendClass in pairs(spec.curClass.classes) do
			if ascendClass.name == "Stormweaver" then
				spec:SelectAscendClass(ascendClassId)
			end
		end
		local found
		for _, node in pairs(spec.nodes) do
			if node.ascendancyName == "Stormweaver" and node.sd and node.sd[2] == "Grants Skill: Elemental Storm" then
				found = node
			end
		end
		assert.is_truthy(found)
		spec:AllocNode(found)
		assert.is_true(found.alloc)
	end

	-- Allocates the node, pastes `groups` (each a socket group text), and calculates the main skill of the socket group that
	-- has `skillId`; returns the output and the main skill
	local function calc(groups, skillId, config, customMods, statSet)
		allocStormNode()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\n")
		build.itemsTab:AddDisplayItem()
		for _, group in ipairs(groups) do
			build.skillsTab:PasteSocketGroup(group)
		end
		runCallback("OnFrame")
		build.configTab.input.customMods = customMods or ""
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		for index, socketGroup in ipairs(build.skillsTab.socketGroupList) do
			if socketGroup.gemList[1] and socketGroup.gemList[1].skillId == skillId then
				build.mainSocketGroup = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(skillId, mainSkill.activeEffect.grantedEffect.id)
		if statSet then -- the storm's first stat set deals nothing, its damage is in the "Fire", "Cold" and "Lightning" ones
			local instance = mainSkill.activeEffect.srcInstance
			instance.statSet, instance.statSetCalcs = { [skillId] = statSet }, { [skillId] = statSet }
			build.buildFlag = true
			runCallback("OnFrame")
			mainSkill = build.calcsTab.mainEnv.player.mainSkill
		end
		return copyTable(build.calcsTab.mainOutput, true), mainSkill
	end
	local approx = { useApproximations = true }
	-- upstream's trigger model (CalcTriggers.lua): the source's Critical Hit events are its Hit rate x Critical Hit chance
	local function critRate(output)
		return (output.HitSpeed or output.Speed) * output.CritChance / 100
	end
	-- each source cast is a trigger with the Critical Hit chance; the cooldown wastes the casts in it (calcCooldownAlignmentImpact)
	local function aligned(source, output)
		local interval = 1 / source.Speed
		local events = math.max(math.ceil(1 / output.TriggerRateCap / interval - 1e-9), 1)
		return 1 / ((events - 1) * interval + interval / (source.CritChance / 100))
	end

	it("triggers without Use approximations (upstream models Elemental Storm exactly)", function()
		-- 1.0 upstream triggers the node's skill always; the fork's approximations-off self-cast no longer applies
		local output, skill = calc({ "Spark 20/0  1" }, "ElementalStormPlayer")
		assert.are.equals("Elemental Storm's Trigger: Spark", skill.infoMessage)
		assert.is_true(skill.skillData.triggered)
		assert.is_true(output.Speed > 0 and output.Speed < output.TriggerRateCap)
		-- the node's two lines make one parsed modifier that marks the skill (the optimizer's source rule)
		assert.is_true(skill.skillData.supportTriggerOnSpellCrit)
	end)

	it("triggers on the Critical Hits of the Spell, capped by the cooldown with its alignment", function()
		local spark = calc({ "Spark 20/0  1" }, "SparkPlayer", approx)
		local crits = critRate(spark)
		assert.is_true(crits > 0 and crits < 1 / 3)
		newBuild()
		local output, skill = calc({ "Spark 20/0  1" }, "ElementalStormPlayer", approx)
		assert.are.equals("Elemental Storm's Trigger: Spark", skill.infoMessage)
		assert.are.equals(3, skill.skillData.cooldown)
		assert.are.equals(1, skill.skillData.storedUses)
		-- the cooldown wastes casts and the wait for a Critical Hit follows a geometric distribution, so it is below the Critical Hit rate
		assert.are.near(aligned(spark, output), output.Speed, 1e-9)
		assert.is_true(output.Speed < crits)
		-- more Critical Hits: closer to the cooldown cap but never above it or the Critical Hit rate
		local mods = "+30% to Critical Hit Chance"
		newBuild()
		spark = calc({ "Spark 20/0  1" }, "SparkPlayer", approx, mods)
		crits = critRate(spark)
		assert.is_true(crits > 0.5 and crits < 1)
		newBuild()
		output = calc({ "Spark 20/0  1" }, "ElementalStormPlayer", approx, mods)
		assert.is_true(output.Speed <= crits * (1 + 1e-12) and output.Speed <= output.TriggerRateCap)
		assert.are.near(aligned(spark, output), output.Speed, 1e-9)
	end)

	it("takes the Spell with the most Critical Hits from any socket group", function()
		local rates = { }
		for _, spell in ipairs({ { "Spark", "SparkPlayer" }, { "Fireball", "FireballPlayer" } }) do
			newBuild()
			rates[spell[1]] = critRate(calc({ "Spark 20/0  1", "Fireball 20/0  1" }, spell[2], approx))
		end
		assert.is_true(rates.Spark > 0 and rates.Fireball > 0 and rates.Spark ~= rates.Fireball)
		local best = rates.Spark > rates.Fireball and "Spark" or "Fireball"
		newBuild()
		local output, skill = calc({ "Spark 20/0  1", "Fireball 20/0  1" }, "ElementalStormPlayer", approx)
		assert.are.equals("Elemental Storm's Trigger: " .. best, skill.infoMessage)
		assert.is_true(output.Speed > 0 and output.Speed < rates[best])
	end)

	it("scores the damage of the storms alive: triggers per second x duration (up to the storm limit)", function()
		-- upstream's triggerOverlapsDuration: each trigger's storm keeps hitting for its duration, a Hit every 250 ms
		local dps = { }
		for _, crit in ipairs({ 0, 10 }) do
			newBuild()
			local output = calc({ "Spark 20/0  1" }, "ElementalStormPlayer", approx, crit > 0 and "+" .. crit .. "% to Critical Hit Chance" or "", 2)
			assert.is_true(output.Speed > 0 and output.Speed < 1 / 3)
			assert.are.near(output.Speed * output.Duration, output.TriggerOverlaps, 1e-9)
			assert.are.near(output.AverageDamage * 4 * output.TriggerOverlaps, output.TotalDPS, output.AverageDamage * 4e-9)
			dps[#dps + 1] = output
		end
		assert.is_true(dps[2].Speed > dps[1].Speed)
		assert.are.near(dps[2].Speed / dps[1].Speed, dps[2].TotalDPS / dps[1].TotalDPS, 1e-9)
		-- a long duration: the storms keep stacking, up to the gem's number_of_tornados_allowed (50; 473 uncapped here)
		newBuild()
		local long, longSkill = calc({ "Spark 20/0  1" }, "ElementalStormPlayer", approx, "100000% increased Skill Effect Duration", 2)
		assert.are.equals(50, longSkill.skillData.instanceLimit)
		assert.is_true(long.Speed * long.Duration > 50)
		assert.are.equals(50, long.TriggerOverlaps)
		assert.are.near(long.AverageDamage * 4 * long.TriggerOverlaps, long.TotalDPS, long.AverageDamage * 4e-9)
	end)

	it("assumes a self-cast without a Spell", function()
		local output, skill = calc({ }, "ElementalStormPlayer", approx, nil, 2)
		assert.are.equals("No Elemental Storm Triggering Skill Found", skill.infoMessage)
		assert.are.equals("DPS reported assuming Self-Cast", skill.infoMessage2)
		assert.is_nil(output.TriggerOverlaps)
	end)

	it("doesn't trigger on a Spell that deals no Elemental damage, and names the element of one that does", function()
		-- Bonestorm: Physical only; a Hit without Elemental damage doesn't trigger the storm (self-cast)
		local bonestorm = calc({ "Bonestorm 20/0  1" }, "BonestormPlayer", approx, "+100% to Critical Hit Chance")
		assert.is_true(critRate(bonestorm) > 0)
		newBuild()
		local output, skill = calc({ "Bonestorm 20/0  1" }, "ElementalStormPlayer", approx, "+100% to Critical Hit Chance")
		assert.are.equals("No Elemental Storm Triggering Skill Found", skill.infoMessage)
		-- with an elemental Spell beside it, that one is the source however many Critical Hits the Physical one has
		newBuild()
		output, skill = calc({ "Bonestorm 20/0  1", "Spark 20/0  1" }, "ElementalStormPlayer", approx, "+100% to Critical Hit Chance")
		assert.are.equals("Elemental Storm's Trigger: Spark", skill.infoMessage)
		assert.is_true(output.Speed > 0)
	end)
end)
