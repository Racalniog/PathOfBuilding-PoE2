describe("TestShadowGemData", function()
	-- Shadow 1.0 trap gems converted from ExileData PoE2 1.0.0.1
	-- (shadow_1_0/exiledata_to_pob2.py). Locks the conversion: gem entries,
	-- throw/trap effect wiring, the mana curve (poe2db cross-check: Cluster
	-- Trap = 60 Mana at gem level 13), and the standard-scaling damage stat
	-- that SkillStatMap maps to baseMultiplier = value/100.

	before_each(function()
		newBuild()
	end)

	after_each(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	it("loads all 8 trap gems with their granted effects", function()
		local keys = { "SkillGemClusterTrap", "SkillGemConcussiveTrap", "SkillGemElectrocutionTrap",
			"SkillGemFireTrap", "SkillGemFreezingTrap", "SkillGemNullTrap", "SkillGemPoisonTrap",
			"SkillGemWeaverTrap" }
		for _, k in ipairs(keys) do
			local gem = data.gems["Metadata/Items/Gems/" .. k]
			assert.is_not_nil(gem, k .. " missing")
			assert.is_not_nil(gem.grantedEffectId, k .. " has no grantedEffectId")
			assert.is_not_nil(data.skills[gem.grantedEffectId],
				k .. " granted effect missing: " .. tostring(gem.grantedEffectId))
		end
	end)

	it("wires Cluster Trap to its throw effect with the poe2db mana curve", function()
		local gem = data.gems["Metadata/Items/Gems/SkillGemClusterTrap"]
		assert.equal("ClusterTrapThrowPlayer", gem.grantedEffectId)
		assert.equal(4, gem.reqDex)
		assert.equal(4, gem.reqInt)
		assert.equal(20, gem.naturalMaxLevel)
		local s = data.skills[gem.grantedEffectId]
		assert.equal("Cluster Trap", s.name)
		assert.equal(60, s.levels[13].cost.Mana)
		assert.is_true(s.skillTypes[SkillType.Attack])
	end)

	it("gives trap effects the standard-scaling damage stat", function()
		local s = data.skills["ClusterTrapPlayer"]
		assert.is_not_nil(s)
		local set = s.statSets[1]
		assert.equal("Trap", set.label)
		assert.equal("active_skill_has_%_standard_scaling_attack_damage", set.stats[1])
		assert.is_not_nil(set.levels[13])
		assert.equal(117, set.levels[13][1]) -- ExileData damage_multiplier at gem level 13
	end)

	it("loads every granted effect incl. fragments and the weaver support", function()
		for _, id in ipairs({ "WeaverTrapThrowPlayer", "SupportWeaverTrapPlayer",
			"IceFragmentsFreezingTrapPlayer", "EngulfedInDarknessPlayer" }) do
			assert.is_not_nil(data.skills[id], id .. " missing")
		end
	end)
end)