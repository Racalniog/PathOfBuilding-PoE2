-- Combo-stack wiring (window-14 batch).
-- The combo requirement gate (active + support) in CalcActiveSkill disables the skill when the configured
-- combo count (Multiplier:ComboStacks, ConfigOptions "Combo:") is below the gem's requirement, and Vruun's
-- Inevitability scales Area of Effect per combo stack on the existing Multiplier:ComboStacks channel.
--
-- Charge-gain bonuses (Charge Profusion II / Perpetual Charge) were also mapped this window but REVERTED:
-- the charge pipeline (approxCharges, CalcPerform.lua) reads the player modDB, and skill-sourced values land
-- on the main skill's skillModList, which overlaps the player modDB - a naive read-extension double-counts
-- (TestCharges). The family is also unobservable end-to-end (PoE2 gem data has no charge-on-hit/kill/crit
-- gain stat; gains come from unmapped event mechanics). Documented in section 2 as needing the gain-side
-- event model first. See docs/archive/calculationGapsPlan.md.
describe("TestComboStacks", function()
	before_each(function()
		newBuild()
	end)

	local function recalculate()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function activeSkill(id)
		for _, activeSkill in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == id then
				return activeSkill
			end
		end
	end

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

	local function setCombo(n)
		build.configTab.input.multiplierCombo = n
		build.configTab:BuildModList()
		recalculate()
	end

	it("Mantra of Destruction is gated on its combo requirement", function()
		equip("Test Staff\nAegis Quarterstaff")
		socket("Mantra of Destruction 1/0  1")
		setCombo(0)
		local skill = activeSkill("MantraOfDestructionPlayer")
		assert.are.same(8, skill.skillModList:Sum("BASE", skill.skillCfg, "RequiredComboStacks"))
		assert.is_true(skillFlags(skill).disable)
		assert.are.same("Requires 8 Combo stacks to use", skill.disableReason)
		setCombo(8)
		skill = activeSkill("MantraOfDestructionPlayer")
		assert.falsy(skillFlags(skill).disable)
		assert.falsy(skill.disableReason)
	end)

	it("Combo Finisher support gates the supported skill", function()
		equip("Test Mace\nMarauding Mace")
		socket("Leap Slam 20/0  1\nCombo Finisher I 1/0  1")
		setCombo(0)
		local skill = activeSkill("LeapSlamPlayer")
		assert.are.same(6, skill.skillModList:Sum("BASE", skill.skillCfg, "RequiredComboStacks")) -- 1.0 data: Combo Finisher I needs 6 stacks (was 3)
		assert.is_true(skillFlags(skill).disable)
		assert.are.same("Requires 6 Combo stacks to use", skill.disableReason)
		setCombo(6)
		skill = activeSkill("LeapSlamPlayer")
		assert.falsy(skillFlags(skill).disable)
	end)

	it("Vruun's Inevitability scales Area of Effect per combo stack", function()
		equip("Test Mace\nMarauding Mace")
		socket("Leap Slam 20/0  1\nVruun's Inevitability 1/0  1")
		setCombo(0)
		local skill = activeSkill("LeapSlamPlayer")
		assert.are.same(0, skill.skillModList:Sum("INC", skill.skillCfg, "AreaOfEffect"))
		assert.are.same(10, skill.skillModList:Sum("BASE", skill.skillCfg, "Multiplier:ComboStacksMax"))
		setCombo(3)
		skill = activeSkill("LeapSlamPlayer")
		-- 6% per stack x 3 stacks, capped by the 10-stack maximum
		assert.are.same(18, skill.skillModList:Sum("INC", skill.skillCfg, "AreaOfEffect"))
	end)

	it("Practiced Combo's extra gain chance scales the per-stack view, capped by the maximum", function()
		equip("Test Mace\nMarauding Mace")
		socket("Armour Breaker 20/0  1\nPracticed Combo 1/0  1\nVruun's Inevitability 1/0  1")
		setCombo(3)
		local skill = activeSkill("ArmourBreakerPlayer")
		assert.is_not_nil(skill)
		assert.falsy(skillFlags(skill).disable)
		-- floor(3 x 40%) = 1 extra stack on the skill-side view: 4 stacks x 6% AoE
		assert.are.same(24, skill.skillModList:Sum("INC", skill.skillCfg, "AreaOfEffect"))
		setCombo(10)
		skill = activeSkill("ArmourBreakerPlayer")
		-- 10 + floor(10 x 40%) = 14, capped by the 10-stack maximum: same as unboosted
		assert.are.same(60, skill.skillModList:Sum("INC", skill.skillCfg, "AreaOfEffect"))
	end)
end)