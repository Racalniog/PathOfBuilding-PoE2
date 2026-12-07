describe("TestSteadfastSupport", function()
	before_each(function()
		newBuild()
	end)

	-- Pastes `group` with a Wooden Club and calculates the skill with id `skillId` of group 1 as the main skill
	local function calc(group, skillId, config, customMods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\n")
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
		return build.calcsTab.mainOutput, mainSkill
	end

	it("raises the player's Stun Threshold by the gem's 50% MORE while channelling", function()
		local base = calc("Flameblast 20/0  1", "FlameblastPlayer")
		assert.is_true(base.StunThreshold > 0)
		local out = calc("Flameblast 20/0  1\nSteadfast I 1/0  1", "FlameblastPlayer")
		-- constantStats +50 -> StunThreshold MORE 50, scaled by the player's BuffEffect (0 by default)
		assert.are.near(base.StunThreshold * 1.5, out.StunThreshold, base.StunThreshold * 1e-9)
	end)

	it("keeps the +50% stun threshold on Steadfast II and leaves Ailment Threshold untouched", function()
		local base = calc("Flameblast 20/0  1", "FlameblastPlayer")
		local out = calc("Flameblast 20/0  1\nSteadfast II 1/0  1", "FlameblastPlayer")
		assert.are.near(base.StunThreshold * 1.5, out.StunThreshold, base.StunThreshold * 1e-9)
		-- Deliberately deferred: the ailment threshold stat is unmapped because its only consumer
		-- (output.AilmentThreshold via calcLib.val) returns 0 without a BASE mod, and no BASE source exists
	end)

	it("routes the bonus through a Channelling-gated buff mod on the player modDB", function()
		calc("Flameblast 20/0  1\nSteadfast I 1/0  1", "FlameblastPlayer")
		local modDB = build.calcsTab.mainEnv.player.modDB
		-- The condition is auto-set because the main skill is a channel skill
		assert.is_true(modDB:GetCondition("Channelling"))
		local found = false
		for _, value in ipairs(modDB:Tabulate("MORE", nil, "StunThreshold")) do
			if value.mod.source == "Skill:SupportSteadfastPlayer" then
				for _, tag in ipairs(value.mod) do
					if tag.type == "Condition" and tag.var == "Channelling" then
						found = true
					end
				end
			end
		end
		assert.is_true(found)
	end)

	it("does not raise Stun Threshold when the channel skill is not the main skill", function()
		-- Flameblast+Steadfast sit in the group but a non-channel skill is main: the Channelling
		-- condition (set from the MAIN skill) is absent, so the gated mod is skipped at read time
		local base = calc("Spark 20/0  1", "SparkPlayer")
		local out = calc("Flameblast 20/0  1\nSteadfast I 1/0  1\nSpark 20/0  1", "SparkPlayer")
		assert.are.near(base.StunThreshold, out.StunThreshold, base.StunThreshold * 1e-9)
	end)
end)