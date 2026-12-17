describe("TestShadowGemData", function()
	-- Shadow 1.0 gem data. The fork's hand mirror (shadow_1_0.lua, converted from ExileData) was dropped in the
	-- upstream 1.0 sync: upstream's real 1.0 export (act_*/sup_*, Gems.lua, Bases) replaces it. This spec locks
	-- what the engine still depends on: gem entries, the split trap structure (a no-damage "*TrapThrowPlayer"
	-- skill + a hidden "*TrapPlayer" damage effect granted by the same gem), the mana curve (poe2db cross-check:
	-- Cluster Trap = 60 Mana at gem level 13), cooldown/stored uses, the standard-scaling damage
	-- (baseMultiplier on the trap effect), variable stat arrays, the shade supports, the stealth/glory/shade
	-- SkillTypes, the fork's grantsStealth markers, and the 1.0 dagger / trap-tool bases.

	before_each(function()
		newBuild()
	end)

	local function base(name)
		return data.itemBasesByName[name] and data.itemBasesByName[name][1]
	end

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
		-- the trap's damage effect is the gem's second granted effect (upstream split)
		assert.equal("ClusterTrapPlayer", gem.additionalGrantedEffectId1)
		assert.equal(50, gem.reqDex) -- 1.0 values: 50/50 (the 0.5-era mirror had 4/4)
		assert.equal(50, gem.reqInt)
		assert.equal(20, gem.naturalMaxLevel)
		local s = data.skills[gem.grantedEffectId]
		assert.equal("Cluster Trap", s.name)
		assert.equal(60, s.levels[13].cost.Mana)
		assert.is_true(s.skillTypes[SkillType.Attack])
	end)

	it("carries cooldown + stored uses on the trap throws (D-031)", function()
		-- static cooldown (s) -> levels[L].cooldown + stored_uses -> levels[L].storedUses. The engine caps Speed
		-- at 1/cooldown and routes trap skills through the TrapCooldown branch -- without these fields every
		-- trap scored at weapon speed (Cluster Trap: 1.76/s instead of 0.125/s, a 14x rate overcount).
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

	it("gives the trap effect the standard-scaling damage multiplier", function()
		-- upstream 1.0: the damage effect is its own skill (ClusterTrapPlayer) whose levels carry the standard
		-- scaling as baseMultiplier (= the old fork's active_skill_has_%_standard_scaling_attack_damage / 100)
		local s = data.skills["ClusterTrapPlayer"]
		assert.is_not_nil(s)
		assert.equal("Trap", s.statSets[1].label)
		assert.equal(1.17, s.levels[13].baseMultiplier) -- ExileData damage_multiplier 117 at gem level 13
	end)

	it("loads every granted effect incl. fragments and the weaver support", function()
		for _, id in ipairs({ "WeaverTrapThrowPlayer", "SupportWeaverTrapPlayer",
			"IceFragmentsFreezingTrapPlayer", "EngulfedInDarknessPlayer" }) do
			assert.is_not_nil(data.skills[id], id .. " missing")
		end
	end)

	it("flags trap detonation effects but not the throws", function()
		-- the trap effect carries SkillType.Trapped (-> KeywordFlag.Trap); the throw does not
		-- (TriggeredTrapsRecently belongs to the trap)
		assert.is_true(data.skills["ClusterTrapPlayer"].skillTypes[SkillType.Trapped])
		assert.is_nil(data.skills["ClusterTrapThrowPlayer"].skillTypes[SkillType.Trapped])
	end)

	it("makes the trap throws no-damage umbrellas next to their damage effect", function()
		-- upstream keeps base_deal_no_damage in the throw's `stats` (every throw, Weaver included), and the
		-- damage lives in the separate granted trap effect; genuine utility skills (Eclipse) keep it too
		local function hasStat(set, name)
			for _, stat in ipairs(set.stats or {}) do
				if stat == name then return true end
			end
		end
		for _, id in ipairs({ "ClusterTrapThrowPlayer", "FireTrapThrowPlayer", "PoisonTrapThrowPlayer",
				"WeaverTrapThrowPlayer", "EclipsePlayer" }) do
			assert.is_true(hasStat(data.skills[id].statSets[1], "base_deal_no_damage"), id .. " is not a no-damage umbrella")
		end
		assert.is_nil(hasStat(data.skills["ClusterTrapPlayer"].statSets[1], "base_deal_no_damage"))
	end)

	it("resolves variable stat arrays positionally (Cobra Lash chains)", function()
		local set = data.skills["CobraLashPlayer"].statSets[1]
		local dual
		for _, row in ipairs(set.constantStats) do
			if row[1] == "active_skill_attack_speed_+%_final_while_dual_wielding" then dual = row[2] end
		end
		assert.equal(30, dual)
		-- the variable stat comes first in upstream's stats list; levels[L] is positional
		assert.equal("number_of_additional_chains_when_ambushing", set.stats[1])
		assert.equal(4, set.levels[1][1])
		assert.equal(5, set.levels[9][1]) -- chains scale to 5 at gem level 9
		assert.equal(5, set.levels[13][1])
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
		-- gems are keyed by their 1.0 outer key (gameId keeps the Metadata/Items/Gems/SupportGem* path)
		local gem = data.gems["Metadata/Items/Gems/SkillGemBeguilingShadesSupport"]
		assert.is_not_nil(gem)
		assert.equal("Metadata/Items/Gems/SupportGemBeguilingShades", gem.gameId)
		assert.is_true(gem.tags.support)
		assert.equal("Support", gem.gemType)
		assert.equal(100, gem.reqInt)
	end)

	it("adds the 1.0 dagger and trap-tool bases", function()
		local kris = base("Phantom Kris")
		assert.is_not_nil(kris)
		assert.equal("Dagger", kris.type)
		assert.equal(49, kris.req.level)
		assert.equal(57, kris.req.dex)
		assert.equal(40, kris.req.int)
		assert.is_not_nil(kris.weapon)
		assert.equal(1.75, kris.weapon.AttackRateBase)
		assert.is_not_nil(base("Charged Dirk"))
		local basket = base("Basket Trap")
		assert.is_not_nil(basket)
		-- decision: the TrapTool fallback is gone, trap bases are type "Trap" with weapon tables
		assert.equal("Trap", basket.type)
		assert.is_not_nil(basket.weapon)
		assert.is_not_nil(base("Voltaic Trap"))
	end)

	it("carries the 1.0 base values for the overlapping 0.5-era bases", function()
		-- Glass Shank: 1.0 rate 1.85 / dmg 4-7 / range 14 (upstream keeps socketLimit 3 for daggers)
		local gs = base("Glass Shank")
		assert.is_not_nil(gs)
		assert.equal(1.85, gs.weapon.AttackRateBase)
		assert.equal(4, gs.weapon.PhysicalMin)
		assert.equal(7, gs.weapon.PhysicalMax)
		assert.equal(14, gs.weapon.Range)
		assert.equal(3, gs.socketLimit)
		-- Crone Knife: upstream's 1.0 export has no leech implicit (the fork's 0.5 carry-over is gone); req 5/9/8
		local ck = base("Crone Knife")
		assert.is_not_nil(ck)
		assert.is_nil(ck.implicit)
		assert.equal(5, ck.req.level)
		assert.equal(8, ck.req.int)
		-- Trap tools: req from 1.0 + socketLimit 2
		local clay = base("Clay Trap")
		assert.is_not_nil(clay)
		assert.equal(5, clay.req.level)
		assert.equal(2, clay.socketLimit)
	end)

	it("maps the stealth/shade/glory GGG types to upstream's SkillType slots", function()
		-- upstream 1.0 SkillType values (Global.lua); the fork's 291-295 extension slots are gone
		assert.equal(316, SkillType.GrantsStealth)
		assert.equal(321, SkillType.CreatesShades)
		assert.equal(310, SkillType.CanGainGlory)
		assert.equal(291, SkillType.ThrowsTrap)
		assert.equal(33, SkillType.TriggeredByTrap)
		assert.is_true(data.skills["ClusterTrapThrowPlayer"].skillTypes[SkillType.ThrowsTrap])
		-- Shroud: GrantsStealth + CreatesShades types; the fork's grantsStealth marker (Data.lua) is type-driven;
		-- travel skill, not an aux pattern -> no hasGlobalEffect
		local shroud = data.skills["ShroudPlayer"]
		assert.is_true(shroud.skillTypes[SkillType.GrantsStealth])
		assert.is_true(shroud.skillTypes[SkillType.CreatesShades])
		assert.is_true(shroud.grantsStealth)
		assert.is_nil(shroud.hasGlobalEffect)
		-- Eclipse: stat-effect stealth (Data.lua marker, aux-pickable) + CanGainGlory type
		local eclipse = data.skills["EclipsePlayer"]
		assert.is_true(eclipse.grantsStealth)
		assert.is_true(eclipse.hasGlobalEffect)
		assert.is_true(eclipse.skillTypes[SkillType.CanGainGlory])
		-- shade creators carry CreatesShades (gates the shade supports' filter)
		assert.is_true(data.skills["ShadowAssaultPlayer"].skillTypes[SkillType.CreatesShades])
		assert.is_true(data.skills["ShadowExtractionPlayer"].skillTypes[SkillType.CreatesShades])
	end)

	it("emits support requireSkillTypes from allowed_types", function()
		assert.equal(SkillType.GrantsStealth, data.skills["SupportBeguilingShadesPlayer"].requireSkillTypes[1])
		for _, id in ipairs({ "SupportResilientShadesPlayer", "SupportResilientShadesPlayerTwo",
				"SupportVolatileShadesPlayer" }) do
			assert.equal(SkillType.CreatesShades, data.skills[id].requireSkillTypes[1], id)
		end
		assert.equal(SkillType.ThrowsTrap, data.skills["SupportWeaverTrapPlayer"].requireSkillTypes[1])
		assert.equal(SkillType.TriggeredByTrap, data.skills["SupportWeaverTrapPlayer"].requireSkillTypes[2])
	end)
end)
