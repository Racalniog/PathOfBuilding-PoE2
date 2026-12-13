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

	it("carries cooldown + stored uses on the trap throws (D-031)", function()
		-- raw static.cooldown (ms) / 1000 -> levels[L].cooldown (seconds, act_dex.lua
		-- convention) + static.stored_uses -> levels[L].storedUses. The engine caps Speed
		-- at 1/cooldown (CalcOffence:3080, = upstream :3161) and routes trap skills through
		-- the TrapCooldown branch -- without these fields every trap scored at weapon speed
		-- (Cluster Trap: 1.76/s instead of 0.125/s, a 14x rate overcount).
		local cluster = data.skills["ClusterTrapThrowPlayer"]
		assert.equal(8, cluster.levels[1].cooldown)
		assert.equal(1, cluster.levels[1].storedUses)
		assert.equal(8, cluster.levels[40].cooldown)
		local concussive = data.skills["ConcussiveTrapThrowPlayer"]
		assert.equal(6, concussive.levels[1].cooldown)
		assert.equal(3, concussive.levels[1].storedUses)
		local poison = data.skills["PoisonTrapThrowPlayer"]
		assert.equal(3, poison.levels[1].cooldown)
		assert.equal(3, poison.levels[1].storedUses)
		-- non-cooldown skills stay cooldown-free (Weaver throw has none in raw data)
		assert.is_nil(data.skills["WeaverTrapThrowPlayer"].levels[1].cooldown)
		assert.is_nil(data.skills["EclipsePlayer"].levels[1].cooldown)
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

	it("syncs overlapping 0.5-era bases to 1.0 values", function()
		-- Glass Shank: 0.5 rate 1.55 / dmg 3-10 / range 10 -> 1.0 1.85 / 4-7 / 14,
		-- socketLimit from 1.0 data (1) instead of the 0.5 convention (3)
		local gs = data.itemBases["Glass Shank"]
		assert.is_not_nil(gs)
		assert.equal(1.85, gs.weapon.AttackRateBase)
		assert.equal(4, gs.weapon.PhysicalMin)
		assert.equal(7, gs.weapon.PhysicalMax)
		assert.equal(14, gs.weapon.Range)
		assert.equal(1, gs.socketLimit)
		-- Crone Knife: 1.0 implicit_text is empty -> the 0.5 leech implicit and
		-- its implicitModTypes are carried over; req synced to 5/9/8
		local ck = data.itemBases["Crone Knife"]
		assert.is_not_nil(ck)
		assert.equal("Leeches 4% of Physical Damage as Mana", ck.implicit)
		assert.equal(5, ck.req.level)
		assert.equal(8, ck.req.int)
		-- Trap tools: req synced from 1.0 (0.5 had none) + socketLimit 2
		local clay = data.itemBases["Clay Trap"]
		assert.is_not_nil(clay)
		assert.equal(5, clay.req.level)
		assert.equal(2, clay.socketLimit)
	end)

	it("maps the stealth/shade/glory GGG types to SkillType slots (#8 state model)", function()
		-- pob2 extension enum slots (Global.lua 291-293, not in the 0.5 ActiveSkillType mirror)
		assert.equal(291, SkillType.Stealth)
		assert.equal(292, SkillType.CreatesShades)
		assert.equal(293, SkillType.CanGainGlory)
		-- trap-chain slots (2026-12-13): throw effects carry ThrowsTrap; the
		-- TriggeredByTrap effects were merged into the throws (Design A) so no
		-- skill entry carries TriggeredByTrap — the support's OR filter does.
		assert.equal(294, SkillType.ThrowsTrap)
		assert.equal(295, SkillType.TriggeredByTrap)
		assert.is_true(data.skills["ClusterTrapThrowPlayer"].skillTypes[SkillType.ThrowsTrap])
		-- Shroud: GGG GrantsStealth + CreatesShades types; grantsStealth marker is
		-- type-driven; travel skill, not an aux pattern -> no hasGlobalEffect
		local shroud = data.skills["ShroudPlayer"]
		assert.is_true(shroud.skillTypes[SkillType.Stealth])
		assert.is_true(shroud.skillTypes[SkillType.CreatesShades])
		assert.is_true(shroud.grantsStealth)
		assert.is_nil(shroud.hasGlobalEffect)
		-- Eclipse: stat-effect stealth (STEALTH_SKILLS marker, aux-pickable) + CanGainGlory type
		local eclipse = data.skills["EclipsePlayer"]
		assert.is_true(eclipse.grantsStealth)
		assert.is_true(eclipse.hasGlobalEffect)
		assert.is_true(eclipse.skillTypes[SkillType.CanGainGlory])
		-- shade creators carry CreatesShades (gates the shade supports' filter)
		assert.is_true(data.skills["ShadowAssaultPlayer"].skillTypes[SkillType.CreatesShades])
		assert.is_true(data.skills["ShadowExtractionPlayer"].skillTypes[SkillType.CreatesShades])
	end)

	it("emits support requireSkillTypes from allowed_types (#8)", function()
		-- Beguiling Shades: GrantsStealth -> SkillType.Stealth filter
		assert.equal(SkillType.Stealth, data.skills["SupportBeguilingShadesPlayer"].requireSkillTypes[1])
		-- Resilient/Volatile Shades: CreatesShades filter
		for _, id in ipairs({ "SupportResilientShadesPlayer", "SupportResilientShadesPlayerTwo",
				"SupportVolatileShadesPlayer" }) do
			assert.equal(SkillType.CreatesShades, data.skills[id].requireSkillTypes[1], id)
		end
		-- WeaverTrap: ThrowsTrap/TriggeredByTrap slots exist since 2026-12-13 (D-028)
		-- -> the OR filter closes (was empty rather than wrong under D-017)
		assert.equal(SkillType.ThrowsTrap, data.skills["SupportWeaverTrapPlayer"].requireSkillTypes[1])
		assert.equal(SkillType.TriggeredByTrap, data.skills["SupportWeaverTrapPlayer"].requireSkillTypes[2])
	end)
end)