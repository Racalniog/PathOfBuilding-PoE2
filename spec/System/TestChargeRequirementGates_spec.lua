-- Charge requirement gates: "Requires N <type> Charges to use" - Ancestral Warrior Totem (3 Endurance),
-- Wind Serpent's Fury (1 Frenzy), Charged Staff (1 Power), Spell Totem (3 Power or Endurance).
--
-- The gate reads the CONFIGURED charge count: the ConfigOptions "Do you use ... Charges?" check plus the
-- "# of ... Charges" override, else the base maximum - the same static-config class as the combo gate
-- (TestComboStacks_spec.lua), not a charge-economy simulation. A charge type the build does not model
-- (check off) is unknown, never zero, and never gates: the approximation estimate may still supply the
-- charges. (ponytail: gate on the effective count once a charge acquisition model exists - see the gate
-- comment in CalcActiveSkill.lua.)
--
-- Note: a "# of ... Charges" override of 0 is skipped by ConfigTab (count-type vars treat 0 as unset), so
-- the minimum modeled count is 1 - a required-1 skill is never disabled through the channel; the disabled
-- path is asserted through Ancestral Warrior Totem (required 3) and Spell Totem (required 3).
--
-- Spell Totem is a meta container gem: it generates no player skill of its own, so the requirement is read
-- from the meta skill's own mod list in the group's displaySkillList. Whether that disable flag routes to
-- the totem's in-game usage is a meta-gem routing concern outside this gate.
describe("TestChargeRequirementGates", function()
	before_each(function()
		newBuild()
	end)

	local function recalculate()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	-- Totems need no weapon; Wind Serpent's Fury needs a spear; Charged Staff needs a staff.
	local function socket(gemText, weaponRaw)
		build.itemsTab:CreateDisplayItemFromRaw(weaponRaw or "New Item\nWooden Club")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup(gemText)
		build.configTab:BuildModList()
		recalculate()
	end

	local function setChargeConfig(vars)
		for k, v in pairs(vars) do
			build.configTab.input[k] = v
		end
		build.configTab:BuildModList()
		recalculate()
	end

	local function activeSkill(id)
		for _, s in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if s.activeEffect.grantedEffect.id == id then
				return s
			end
		end
	end

	local function displaySkill(id)
		for _, s in ipairs(build.skillsTab.socketGroupList[1].displaySkillList) do
			if s.activeEffect.grantedEffect.id == id then
				return s
			end
		end
	end

	local function skillFlags(skill)
		local ae = skill.activeEffect
		return (ae.statSetCalcs and ae.statSetCalcs.skillFlags) or (ae.statSet and ae.statSet.skillFlags)
	end

	local function metaSpellTotem()
		return displaySkill("SummonMetaTotemSpellTotemPlayer")
	end

	describe("Ancestral Warrior Totem - 3 Endurance Charges", function()
		it("maps the requirement and is enabled when the type is not modeled", function()
			socket("Ancestral Warrior Totem 20/0  1")
			local s = activeSkill("AncestralWarriorTotemPlayer")
			assert.is_not_nil(s)
			assert.are.same(3, s.skillModList:Sum("BASE", s.skillCfg, "RequiredEnduranceCharges"))
			assert.falsy(skillFlags(s).disable)
		end)

		it("is disabled below the required count", function()
			socket("Ancestral Warrior Totem 20/0  1")
			setChargeConfig({ useEnduranceCharges = true, overrideEnduranceCharges = 2 })
			local s = activeSkill("AncestralWarriorTotemPlayer")
			assert.is_true(skillFlags(s).disable)
			assert.are.same("Requires 3 Endurance Charges to use", s.disableReason)
		end)

		it("is enabled at exactly the required count", function()
			socket("Ancestral Warrior Totem 20/0  1")
			setChargeConfig({ useEnduranceCharges = true, overrideEnduranceCharges = 3 })
			local s = activeSkill("AncestralWarriorTotemPlayer")
			assert.falsy(skillFlags(s).disable)
		end)

		it("is enabled at the maximum when no override is set", function()
			socket("Ancestral Warrior Totem 20/0  1")
			setChargeConfig({ useEnduranceCharges = true })
			local s = activeSkill("AncestralWarriorTotemPlayer")
			assert.falsy(skillFlags(s).disable)
		end)
	end)

	describe("single-charge requirements", function()
		it("Wind Serpent's Fury maps its 1 Frenzy Charge requirement (spear)", function()
			socket("Wind Serpent's Fury 20/0  1", "New Item\nHardwood Spear")
			local s = activeSkill("WindSerpentsFuryPlayer")
			assert.is_not_nil(s)
			assert.are.same(1, s.skillModList:Sum("BASE", s.skillCfg, "RequiredFrenzyCharges"))
			assert.falsy(skillFlags(s).disable)
		end)

		it("Charged Staff maps its 1 Power Charge requirement (staff)", function()
			socket("Charged Staff 20/0  1", "New Item\nRazor Quarterstaff")
			local s = activeSkill("ChargedStaffPlayer")
			assert.is_not_nil(s)
			assert.are.same(1, s.skillModList:Sum("BASE", s.skillCfg, "RequiredPowerCharges"))
			assert.falsy(skillFlags(s).disable)
		end)
	end)

	describe("Spell Totem - 3 Power or Endurance Charges", function()
		it("maps the requirement on the meta skill", function()
			socket("Spell Totem 20/0  1\nSpark 20/0  1")
			local meta = metaSpellTotem()
			assert.is_not_nil(meta)
			assert.are.same(3, meta.skillModList:Sum("BASE", meta.skillCfg, "RequiredPowerOrEnduranceCharges"))
		end)

		it("is enabled when neither type is modeled", function()
			socket("Spell Totem 20/0  1\nSpark 20/0  1")
			assert.falsy(skillFlags(metaSpellTotem()).disable)
		end)

		it("is disabled when both modeled types are short", function()
			socket("Spell Totem 20/0  1\nSpark 20/0  1")
			setChargeConfig({
				useEnduranceCharges = true, overrideEnduranceCharges = 1,
				usePowerCharges = true, overridePowerCharges = 1,
			})
			local meta = metaSpellTotem()
			assert.is_true(skillFlags(meta).disable)
			assert.are.same("Requires 3 Power or Endurance Charges to use", meta.disableReason)
		end)

		it("is enabled when either type meets the requirement", function()
			socket("Spell Totem 20/0  1\nSpark 20/0  1")
			setChargeConfig({
				useEnduranceCharges = true, overrideEnduranceCharges = 3,
				usePowerCharges = true, overridePowerCharges = 3,
			})
			assert.falsy(skillFlags(metaSpellTotem()).disable)
		end)

		it("is enabled when only one type is modeled and it suffices", function()
			socket("Spell Totem 20/0  1\nSpark 20/0  1")
			setChargeConfig({ useEnduranceCharges = true, overrideEnduranceCharges = 3 })
			assert.falsy(skillFlags(metaSpellTotem()).disable)
		end)
	end)
end)