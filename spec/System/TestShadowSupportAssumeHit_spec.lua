describe("TestShadowSupportAssumeHit", function()
	-- 1.0 rule: "Support gems no longer assume that attacks hit enemies."
	-- A skill whose every stat set carries base_deal_no_damage (Hollow Form) never
	-- hits, so supports are rejected at calcLib.canGrantedEffectSupportActiveSkill.
	-- Trap throws stay supported once their TriggeredByTrap explosion sets are
	-- merged in (Design A) — only the no-damage umbrella set carries the stat.

	-- calcLib is a global set by Modules/CalcTools (loaded via Launch.lua)

	it("Hollow Form carries base_deal_no_damage on every stat set", function()
		local s = data.skills["MetaHollowFormPlayer"]
		assert.is_not_nil(s)
		assert.is_true(#s.statSets >= 1)
		for i, set in ipairs(s.statSets) do
			local found = false
			for _, stat in ipairs(set.stats or { }) do
				if stat == "base_deal_no_damage" then
					found = true
				end
			end
			assert.is_true(found, "stat set " .. i .. " missing base_deal_no_damage")
		end
	end)

	it("Weaver's Trap throw has a damaging stat set (no umbrella damage stat)", function()
		local s = data.skills["WeaverTrapThrowPlayer"]
		assert.is_not_nil(s)
		local anyDamaging = false
		for _, set in ipairs(s.statSets) do
			local noDamage = false
			for _, stat in ipairs(set.stats or { }) do
				if stat == "base_deal_no_damage" then
					noDamage = true
				end
			end
			if not noDamage then
				anyDamaging = true
			end
		end
		assert.is_true(anyDamaging, "Weaver's Trap has no damaging stat set")
	end)

	it("grantedEffectDealsDamage reads the data as expected", function()
		assert.is_false(calcLib.grantedEffectDealsDamage(data.skills["MetaHollowFormPlayer"]))
		assert.is_true(calcLib.grantedEffectDealsDamage(data.skills["WeaverTrapThrowPlayer"]))
	end)

	-- Minimal active skill / support pair for the gate itself.
	local function makeActive(set, hit)
		return {
			skillTypes = { [SkillType.Attack] = true },
			skillFlags = { hit = hit },
			activeEffect = {
				grantedEffect = {
					cannotBeSupported = false,
					statSets = { set },
				},
			},
		}
	end

	local function makeSupport(requireSkillTypes)
		return {
			support = true,
			supportGemsOnly = false,
			cannotBeSupported = false,
			excludeSkillTypes = { },
			requireSkillTypes = requireSkillTypes or { },
		}
	end

	local noDamageSet = { stats = { "base_deal_no_damage" } }
	local damagingSet = { stats = { "physical_damage_+%_final" } }

	it("rejects supports for a hit skill that deals no damage", function()
		assert.is_false(calcLib.canGrantedEffectSupportActiveSkill(makeSupport(), makeActive(noDamageSet, true)))
	end)

	it("still supports a hit skill that deals damage", function()
		assert.is_true(calcLib.canGrantedEffectSupportActiveSkill(makeSupport(), makeActive(damagingSet, true)))
	end)

	it("leaves non-hit skills alone even when they deal no damage", function()
		assert.is_true(calcLib.canGrantedEffectSupportActiveSkill(makeSupport(), makeActive(noDamageSet, false)))
	end)

	it("is nil-safe when skillFlags is absent", function()
		local active = makeActive(noDamageSet, true)
		active.skillFlags = nil
		assert.is_true(calcLib.canGrantedEffectSupportActiveSkill(makeSupport(), active))
	end)

	it("the no-damage gate outranks a matching requireSkillTypes", function()
		assert.is_false(calcLib.canGrantedEffectSupportActiveSkill(makeSupport({ SkillType.Attack }), makeActive(noDamageSet, true)))
	end)
end)