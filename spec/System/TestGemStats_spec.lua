describe("TestGemStats", function()
	before_each(function()
		newBuild()
	end)

	local function recalculate()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function equipMace()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
	end

	it("applies the more damage of Combo Finisher I through the skill stat map", function()
		equipMace()
		build.skillsTab:PasteSocketGroup("Leap Slam 1/0  1")
		recalculate()
		local base = build.calcsTab.mainOutput.AverageDamage
		assert.is_true(base > 0)

		newBuild()
		equipMace()
		build.skillsTab:PasteSocketGroup("Leap Slam 1/0  1\nCombo Finisher I 1/0  1")
		-- Combo Finisher I requires 6 combo stacks (1.0 data) (RequiredComboStacks gate in CalcActiveSkill); set the
		-- configured combo count so the skill is enabled and its 40% more-damage applies
		build.configTab.input.multiplierCombo = 6
		build.configTab:BuildModList()
		recalculate()
		assert.are.near(base * 1.4, build.calcsTab.mainOutput.AverageDamage, 0.01 * base)
	end)

	it("applies the damage and area penalties of Echoing Cry", function()
		build.skillsTab:PasteSocketGroup("Infernal Cry 1/0  1\nEchoing Cry 1/0  1")
		recalculate()
		local found
		for _, activeSkill in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "InfernalCryPlayer" then
				found = true
				assert.are.near(0.6, activeSkill.skillModList:More(activeSkill.skillCfg, "Damage"), 0.001)
				-- support -50% final area (x0.5) x the per-repeat +100% MORE (averaged, R=3: 100x2/2 = +100, x2.0)
				-- = x1.0; the per-repeat term is MORE since L12, so it multiplies into this pool
				assert.are.near(1.0, activeSkill.skillModList:More(activeSkill.skillCfg, "AreaOfEffect"), 0.001)
			end
		end
		assert.is_true(found)
	end)

	it("lists only stats without a calculation in the no-calculation list", function()
		local count = 0
		for stat in pairs(data.skillStatNoCalc) do
			count = count + 1
			assert.is_nil(data.skillStatMap[stat], stat)
		end
		assert.is_true(count > 0)
		for id, grantedEffect in pairs(data.skills) do
			for _, statSet in ipairs(grantedEffect.statSets or { }) do
				for stat in pairs(statSet.statMap or { }) do
					assert.is_nil(data.skillStatNoCalc[stat], id .. ": " .. stat)
				end
			end
		end
	end)

	it("converts Wildshards' nova chance into expected additional Projectiles", function()
		-- Wildshards I: 20% chance to fire 8 additional Projectiles in a circle = expected +1.6,
		-- merged onto the base ProjectileCount of 1 (window D13: fits the existing count channel).
		build.skillsTab:PasteSocketGroup("Spark 1/0  1")
		recalculate()
		local baseCount = build.calcsTab.mainOutput.ProjectileCount
		newBuild()
		build.skillsTab:PasteSocketGroup("Spark 1/0  1\nWildshards I 1/0  1")
		recalculate()
		assert.are.near(baseCount + 1.6, build.calcsTab.mainOutput.ProjectileCount, 0.001)
	end)

	it("keeps the G4-2 wired gem stats mapped to their mods", function()
		-- stat -> { mod name, type, tag type of the first tag or nil, tag value key }
		local wired = {
			["hazard_rearm_surpassing_%_chance"] = { "HazardRearmChance", "BASE", "SkillType" },
			["trap_rearm_surpassing_%_chance"] = { "HazardRearmChance", "BASE", "SkillType" },
			["support_ancestral_call_damage_+%_final"] = { "Damage", "MORE" },
			["support_meginord_damage_+%_final"] = { "Damage", "MORE" },
			["support_clustertrap_damage_+%_final"] = { "Damage", "MORE" },
			["support_chain_reaction_damage_+%_final"] = { "Damage", "MORE" },
			["skill_buff_grants_spell_damage_+%_final"] = { "Damage", "MORE", "GlobalEffect" },
			["skill_buff_grants_damage_over_time_+%_final"] = { "Damage", "MORE", "GlobalEffect" },
		}
		for stat, want in pairs(wired) do
			local mod = data.skillStatMap[stat] and data.skillStatMap[stat][1]
			assert.is_truthy(mod, stat)
			assert.are.equals(want[1], mod.name, stat)
			assert.are.equals(want[2], mod.type, stat)
			assert.are.equals(want[3], mod[1] and mod[1].type, stat)
			assert.is_nil(data.skillStatNoCalc[stat], stat)
		end
		-- the Trap keyword on Chain Reaction's "Trap Damage", Spell/Dot flags on the Covenant buffs
		assert.are.equals(KeywordFlag.Trap, data.skillStatMap["support_chain_reaction_damage_+%_final"][1].keywordFlags)
		assert.are.equals(ModFlag.Spell, data.skillStatMap["skill_buff_grants_spell_damage_+%_final"][1].flags)
		assert.are.equals(ModFlag.Dot, data.skillStatMap["skill_buff_grants_damage_over_time_+%_final"][1].flags)
	end)
end)
