describe("TestBrutalityGemData", function()
	-- PoE2 1.0 reworked the Brutality supports (game data skills.min.json /
	-- base_items "Support Skill Gem", 1.0.0.1):
	--   Brutality I/II = "Gain 25/30% of Damage as Extra Physical Damage" +
	--     "deal 50% less Elemental Damage" — NO hard elemental/chaos block.
	--   SupportGemBrutalityThree was renamed "Pure Brutality" and keeps the old
	--     "30% more Physical, no Elemental, no Chaos" behaviour (and lost the
	--     stale hits-ignore-phys-DR constant that was never in the 1.0 data).
	-- The stale pre-1.0 entries made the old Tier I/II set DealNoChaos, which
	-- gated Poison (DamageType = Chaos) off purely-physical skills like Viper
	-- Strike — the F7 "main skill poison not scored" report (D-026).

	before_each(function()
		newBuild()
	end)

	local function constantStats(id)
		local out = {}
		for _, v in ipairs(data.skills[id].statSets[1].constantStats or {}) do
			out[v[1]] = v[2]
		end
		return out
	end

	local function gemStats(id)
		local out = {}
		for _, v in ipairs(data.skills[id].statSets[1].stats or {}) do
			out[v] = true
		end
		return out
	end

	it("gives Brutality I/II the 1.0 gain-as-physical + less-elemental stats with no hard block", function()
		for id, gain in pairs({ SupportBrutalityPlayer = 25, SupportBrutalityPlayerTwo = 30 }) do
			local cs, gs = constantStats(id), gemStats(id)
			assert.equal(gain, cs["non_skill_base_all_damage_%_to_gain_as_physical"], id .. " gain value")
			assert.equal(-50, cs["support_steel_infusion_elemental_damage_+%_final"], id .. " less-elemental value")
			assert.is_nil(gs["deal_no_elemental_damage"], id .. " still blocks elemental")
			assert.is_nil(gs["base_deal_no_chaos_damage"], id .. " still blocks chaos")
			assert.is_nil(cs["support_brutality_physical_damage_+%_final"], id .. " still has the old more-physical")
		end
	end)

	it("keeps the old hard block on Pure Brutality (tier III, renamed in 1.0)", function()
		assert.equal("Pure Brutality", data.skills["SupportBrutalityPlayerThree"].name)
		local cs, gs = constantStats("SupportBrutalityPlayerThree"), gemStats("SupportBrutalityPlayerThree")
		assert.equal(30, cs["support_brutality_physical_damage_+%_final"])
		assert.is_true(gs["deal_no_elemental_damage"])
		assert.is_true(gs["base_deal_no_chaos_damage"])
		assert.is_nil(cs["hits_ignore_enemy_monster_physical_damage_reduction_%_chance"],
			"stale DR-ignore constant not in 1.0 data")
	end)

	it("maps the two 1.0 stats onto established channels", function()
		local gainAs = data.skillStatMap["non_skill_base_all_damage_%_to_gain_as_physical"]
		assert.is_not_nil(gainAs)
		assert.equal("DamageGainAsPhysical", gainAs[1].name)
		assert.equal("BASE", gainAs[1].type)
		local lessElem = data.skillStatMap["support_steel_infusion_elemental_damage_+%_final"]
		assert.is_not_nil(lessElem)
		assert.equal("ElementalDamage", lessElem[1].name)
		assert.equal("MORE", lessElem[1].type)
	end)
end)