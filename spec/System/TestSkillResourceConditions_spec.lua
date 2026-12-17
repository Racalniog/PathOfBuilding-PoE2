describe("TestSkillResourceConditions", function()
	before_each(function()
		newBuild()
	end)

	local function recalculate()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	-- The active skill of the group with this granted effect id, or nil
	local function activeSkill(id)
		for _, activeSkill in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == id then
				return activeSkill
			end
		end
	end

	-- skillFlags live on the stat-set calc, not on the active skill itself
	-- (CalcActiveSkill.lua statSetCalcs / statSet, mirrored by TestBuildDisplayStats_spec)
	local function skillFlags(skill)
		local ae = skill.activeEffect
		return (ae.statSetCalcs and ae.statSetCalcs.skillFlags) or (ae.statSet and ae.statSet.skillFlags)
	end

	local function socket(group)
		build.skillsTab:PasteSocketGroup(group)
		recalculate()
	end

	local function equip(base)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
	end

	it("lights the Firestorm lines while a Fire Infusion is consumed on use", function()
		socket("Firestorm 20/0  1")
		local skill = activeSkill("FirestormPlayer")
		assert.is_not_nil(skill)
		assert.is_true(skill.skillModList:Flag(skill.skillCfg, "ConsumesFireInfusion"))
		-- the new Condition:ConsumedFireInfusion channel, set from the gem's own spend declaration
		assert.is_true(skill.skillModList:GetCondition("ConsumedFireInfusion", skill.skillCfg))
		-- both gated lines land: 100% more Damage (a final multiplier in 1.0) and +15 secondary radius
		assert.are.near(2, skill.skillModList:More(skill.skillCfg, "Damage"), 0.001)
		assert.are.near(15, skill.skillModList:Sum("BASE", skill.skillCfg, "AreaOfEffectSecondary"), 0.001)
	end)

	it("does not light the consumed-Infusion lines for a skill that consumes nothing", function()
		-- Spark declares no resource spend at all (Fireball does consume a Fire Infusion, so it can't be the negative case)
		socket("Spark 20/0  1")
		local skill = activeSkill("SparkPlayer")
		assert.is_not_nil(skill)
		-- Flag/GetCondition return nil (not false) when absent
		assert.is_not_true(skill.skillModList:Flag(skill.skillCfg, "ConsumesFireInfusion"))
		assert.is_not_true(skill.skillModList:GetCondition("ConsumedFireInfusion", skill.skillCfg))
		assert.are.equal(0, skill.skillModList:Sum("BASE", skill.skillCfg, "AreaOfEffect"))
	end)

	it("lights Profanity's more-Chaos-Damage line while a Corpse is consumed on use", function()
		equip("Test Mace\nMarauding Mace") -- Leap Slam is Mace-only and disabled while unarmed
		socket("Leap Slam 20/0  1\nProfanity 1/0  1")
		local skill = activeSkill("LeapSlamPlayer")
		assert.is_not_nil(skill)
		assert.is_true(skill.skillModList:Flag(skill.skillCfg, "ConsumesCorpse"))
		assert.is_true(skill.skillModList:GetCondition("CorpseConsumed", skill.skillCfg))
		assert.are.near(1.3, skill.skillModList:More(skill.skillCfg, "ChaosDamage"), 0.001)
	end)

	it("scales Pervasive Profanity's chaos damage per corpse consumed, capped by the gem's consume limit", function()
		equip("Test Mace\nMarauding Mace") -- Leap Slam is Mace-only and disabled while unarmed
		socket("Leap Slam 20/0  1\nPervasive Profanity 1/0  1")
		local skill = activeSkill("LeapSlamPlayer")
		assert.is_not_nil(skill)
		-- the gem's "up to 10 corpses" declaration caps the per-corpse scaling (mirrors ComboStacksMax)
		assert.are.same(10, skill.skillModList:Sum("BASE", skill.skillCfg, "Multiplier:CorpseConsumedMax"))

		local function setCorpses(n)
			build.configTab.input.multiplierCorpseConsumedRecently = n
			build.configTab:BuildModList()
			recalculate()
			return activeSkill("LeapSlamPlayer")
		end

		-- the count is the CorpseConsumedRecently config ("# of Corpses Consumed Recently")
		skill = setCorpses(0)
		assert.are.same(0, skill.skillModList:Sum("MORE", skill.skillCfg, "ChaosDamage"))
		skill = setCorpses(3)
		assert.are.same(15, skill.skillModList:Sum("MORE", skill.skillCfg, "ChaosDamage")) -- 5% x 3 corpses
		skill = setCorpses(12)
		assert.are.same(50, skill.skillModList:Sum("MORE", skill.skillCfg, "ChaosDamage")) -- capped at the 10-corpse limit
	end)

	it("converts the skill's damage to Fire while Cluster Grenade consumes Crossbow Heat", function()
		equip("Gemini Crossbow")
		socket("Cluster Grenade 20/0  1")
		local skill = activeSkill("ClusterGrenadePlayer")
		assert.is_not_nil(skill)
		assert.is_not_true(skillFlags(skill).disable, skill.disableReason)
		assert.is_true(skill.skillModList:Flag(skill.skillCfg, "ConsumesHeat"))
		assert.is_true(skill.skillModList:GetCondition("ConsumedHeat", skill.skillCfg))
		assert.are.near(50, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsFire"), 0.001)
	end)

	it("gives Runically Boosted Slams extra Physical damage from Fist of Kalguur", function()
		equip("Test Mace\nMarauding Mace") -- Leap Slam is Mace-only and disabled while unarmed
		socket("Leap Slam 20/0  1\nFist Of Kalguur 1/0  1")
		local skill = activeSkill("LeapSlamPlayer")
		assert.is_not_nil(skill)
		assert.are.near(20, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsPhysical"), 0.001)
	end)

	it("maps Briarpatch's thorns modifiers onto its thorny-ground spell", function()
		-- the consumer re-flags Thorns damage onto the spell; the gem only declares the flag
		local mapped = data.skillStatMap["thorns_damage_modifiers_apply_to_spell_damage"]
		assert.is_not_nil(mapped)
		assert.are.equals("ThornsDamageApplyToSpellDamage", mapped[1].name)
		assert.are.equals("FLAG", mapped[1].type)
	end)
end)