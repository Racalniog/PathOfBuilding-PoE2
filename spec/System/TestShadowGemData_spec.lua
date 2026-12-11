describe("TestShadowGemData", function()
	-- Shadow 1.0 gems converted from ExileData PoE2 1.0.0.1
	-- (shadow_1_0/exiledata_to_pob2.py, v2: 8 trap gems + 14 actives + 4 shade
	-- supports, plus the 1.0 dagger / trap-tool bases). Locks the conversion:
	-- gem entries, throw/trap effect wiring + the trap base flag, the mana curve
	-- (poe2db cross-check: Cluster Trap = 60 Mana at gem level 13), the
	-- standard-scaling damage stat (SkillStatMap -> baseMultiplier = value/100),
	-- variable stat arrays resolved positionally, the shade supports, and the
	-- new weapon bases.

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

	it("gives the merged trap sets the standard-scaling damage stat", function()
		-- Design A: the TriggeredByTrap damage effect is merged into the throw as
		-- a damaging sibling set (statSets[2]) — no standalone ClusterTrapPlayer
		local s = data.skills["ClusterTrapThrowPlayer"]
		assert.is_nil(data.skills["ClusterTrapPlayer"], "merged trap emitted standalone")
		local set = s.statSets[2]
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

	it("flags trap detonation effects but not the throws", function()
		-- the merged detonation set (and the freezing fragment) carry
		-- KeywordFlag.Trap; the throw's own umbrella set does not
		-- (TriggeredTrapsRecently belongs to the trap)
		assert.is_true(data.skills["ClusterTrapThrowPlayer"].statSets[2].baseFlags.trap)
		assert.is_true(data.skills["IceFragmentsFreezingTrapPlayer"].statSets[1].baseFlags.trap)
		assert.is_nil(data.skills["ClusterTrapThrowPlayer"].statSets[1].baseFlags.trap)
	end)

	it("umbrellas merged trap throws over the trap damage sets", function()
		-- converter rule (emit_statset, Design A): merged trap gems move
		-- base_deal_no_damage into the throw set's `stats` (AncestralCry umbrella
		-- convention) so the engine's B1 merge sums the trap's damaging siblings;
		-- Weaver (no TriggeredByTrap companion) keeps the proxy (flag dropped);
		-- ContingencyPlan/Eclipse are genuine utility skills and keep it in
		-- constantStats
		for _, id in ipairs({ "ClusterTrapThrowPlayer", "FireTrapThrowPlayer",
			"PoisonTrapThrowPlayer" }) do
			local set = data.skills[id].statSets[1]
			local umbrella
			for _, stat in ipairs(set.stats or {}) do
				if stat == "base_deal_no_damage" then umbrella = true end
			end
			assert.is_true(umbrella, id .. " set1 is not a no-damage umbrella")
			assert.is_true(#data.skills[id].statSets >= 2, id .. " has no merged damage sibling")
		end
		for _, set in ipairs(data.skills["WeaverTrapThrowPlayer"].statSets) do
			for _, row in ipairs(set.constantStats or {}) do
				assert.not_equal("base_deal_no_damage", row[1], "Weaver kept the flag")
			end
			for _, stat in ipairs(set.stats or {}) do
				assert.not_equal("base_deal_no_damage", stat, "Weaver umbrella-flagged")
			end
		end
		local kept
		for _, row in ipairs(data.skills["EclipsePlayer"].statSets[1].constantStats) do
			if row[1] == "base_deal_no_damage" then kept = true end
		end
		assert.is_true(kept)
	end)

	it("resolves variable stat arrays positionally (Cobra Lash chains)", function()
		local set = data.skills["CobraLashPlayer"].statSets[1]
		local dual
		for _, row in ipairs(set.constantStats) do
			if row[1] == "active_skill_attack_speed_+%_final_while_dual_wielding" then dual = row[2] end
		end
		assert.equal(30, dual)
		-- DM_STAT first, then the variable stat; levels[L] is positional
		assert.equal("number_of_additional_chains_when_ambushing", set.stats[2])
		assert.equal(4, set.levels[1][2])
		assert.equal(5, set.levels[9][2]) -- chains scale to 5 at gem level 9
		assert.equal(5, set.levels[13][2])
	end)

	it("emits the shade supports with their sacrifice constants", function()
		local s = data.skills["SupportBeguilingShadesPlayer"]
		assert.is_true(s.support)
		assert.equal("BeguilingShades", s.gemFamily[1])
		local immunity
		for _, row in ipairs(s.statSets[1].constantStats) do
			if row[1] == "support_sacrificial_shades_detection_immunity_ms" then immunity = row[2] end
		end
		assert.equal(1000, immunity)
		local gem = data.gems["Metadata/Items/Gems/SupportGemBeguilingShades"]
		assert.is_not_nil(gem)
		assert.is_true(gem.tags.support)
		assert.equal("Support", gem.gemType)
		assert.equal(100, gem.reqInt)
	end)

	it("adds the 1.0 dagger and trap-tool bases", function()
		local kris = data.itemBases["Phantom Kris"]
		assert.is_not_nil(kris)
		assert.equal("Dagger", kris.type)
		assert.equal(49, kris.req.level)
		assert.equal(57, kris.req.dex)
		assert.equal(40, kris.req.int)
		assert.is_not_nil(kris.weapon)
		assert.equal(1.75, kris.weapon.AttackRateBase)
		assert.is_not_nil(data.itemBases["Charged Dirk"])
		local basket = data.itemBases["Basket Trap"]
		assert.is_not_nil(basket)
		assert.equal("TrapTool", basket.type)
		assert.is_not_nil(data.itemBases["Voltaic Trap"])
	end)
end)