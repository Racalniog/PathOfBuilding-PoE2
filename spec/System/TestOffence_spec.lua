describe("TestOffence", function()
	before_each(function()
		newBuild()
	end)

	teardown(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	it("rounds each scaled damage conversion to a whole percent", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.customMods = [[
		40% of Physical Damage Converted to Lightning Damage
		40% of Physical Damage Converted to Cold Damage
		40% of Physical Damage Converted to Fire Damage
		]]
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local conversion = build.calcsTab.mainEnv.player.mainSkill.conversionTable.Physical
		assert.are.equals(0.33, conversion.Lightning)
		assert.are.equals(0.33, conversion.Cold)
		assert.are.equals(0.33, conversion.Fire)
		assert.is_true(math.abs(conversion.mult - 0.01) < 0.000001)
	end)

	it("keeps converted damage fractional until destination calculation", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Attuned Wand
		Adds 2 to 2 Physical Damage to Spells
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.customMods = [[
		25% of Physical Damage Converted to Cold Damage
		]]
		build.configTab:BuildModList()
		runCallback("OnFrame")

		assert.are.equals(2, build.calcsTab.mainOutput.PhysicalMinBase)
		assert.are.equals(0.5, build.calcsTab.mainOutput.ColdSummedMinBase)
	end)

	it("makes critical hits lucky when 'your damage with critical hits is lucky'", function()
		-- window-9 task 6: verify the CritLucky flag channel end to end — the crit pass must use
		-- the lucky average (min/3 + 2/3 max, CalcOffence.lua:4374/4381-4383), not the plain average
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.customMods = ""
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local plain = build.calcsTab.mainOutput.FireCritAverage
		assert.is_true(plain and plain > 0, "Fireball must have a fire crit average to test against")
		build.configTab.input.customMods = "your damage with critical hits is lucky"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local lucky = build.calcsTab.mainOutput.FireCritAverage
		-- lucky average > plain average for the same min/max and crit multiplier
		assert.is_true(lucky > plain, string.format("lucky %s <= plain %s", lucky, plain))
	end)

	it("keeps below-zero armour break within its hypothetical Full DPS calculation", function()
		build.skillsTab:PasteSocketGroup("Bonestorm 20/0  1")
		build.skillsTab.socketGroupList[1].includeInFullDPS = true
		build.mainSocketGroup = 1
		build.configTab.input.enemyArmour = 1000
		build.configTab.input.conditionEnemyArmourBroken = true
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local calcFunc, calcBase = build.calcsTab:GetMiscCalculator()
		local options = { fullDPSOnly = true }
		local normalOverride = { }
		local normalDPS = calcFunc(normalOverride, true, options).FullDPS
		assert.is_true(normalDPS > 0)
		assert.are.equal(calcBase.FullDPS, normalDPS)

		local implodingImpacts = build.spec.nodes[36659]
		local negativeDPS = calcFunc({ addNodes = { [implodingImpacts] = true } }, true, options).FullDPS
		assert.is_true(negativeDPS > normalDPS)
		assert.are.equal(normalDPS, calcFunc(normalOverride, true, options).FullDPS)
	end)

	-- B4: Swift Affliction maps its stat to BOTH Duration and DamagingAilmentDuration MORE;
	-- reading both names in one calcLib.mod call applied it twice (0.8 x 0.8 = 0.64).
	local function equipWeapon(slot, name)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. name .. "\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots[slot]:SetSelItemId(build.itemsTab.items[#build.itemsTab.items].id)
	end

	local function pasteSkillWithSwiftAffliction(skillLine)
		build.skillsTab:PasteSocketGroup(skillLine .. "\nSwift Affliction I 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
	end

	it("applies Swift Affliction once to skill duration", function()
		equipWeapon("Weapon 1", "War Spear")
		pasteSkillWithSwiftAffliction("skillId:RakePlayer Rake 20/0  1")
		-- Swift Affliction I is -20% Duration MORE; before B4 it counted twice: 0.64 instead of 0.80.
		assert.are.equals(0.80, build.calcsTab.mainOutput.DurationMod)
	end)

	it("applies Swift Affliction once to skill duration on the dual-wield default attack", function()
		equipWeapon("Weapon 1", "Marauding Mace")
		equipWeapon("Weapon 2", "Marauding Mace")
		pasteSkillWithSwiftAffliction("skillId:MeleeMaceMacePlayer Mace Strike 20/0  1")
		assert.are.equals(0.80, build.calcsTab.mainOutput.DurationMod)
	end)

	it("applies Swift Affliction once to bleed duration", function()
		equipWeapon("Weapon 1", "War Spear")
		pasteSkillWithSwiftAffliction("skillId:RakePlayer Rake 20/0  1")
		-- Base bleed duration is 8s (data.misc.BleedDurationBase); 8 x 0.80, not 8 x 0.64.
		-- Regression guard: the ailment site must read DamagingAilmentDuration exactly once.
		assert.are.equals(6.4, build.calcsTab.mainOutput.BleedDuration)
	end)

	it("applies Swift Affliction once to poison duration", function()
		equipWeapon("Weapon 1", "Warmonger Bow")
		build.configTab.input.customMods = "30% chance to poison"
		pasteSkillWithSwiftAffliction("skillId:PoisonBurstArrowPlayer Poisonburst Arrow 20/0  1")
		-- Base poison duration is 4s; Poisonburst Arrow's poisonDurationIsSkillDuration flag lives on
		-- its burst sub-skill, so this exercises the DamagingAilmentDuration side of the XOR: 4 x 0.80.
		-- ponytail: the skill-duration side (Duration read instead) has no data-reachable skill today;
		-- upgrade path = a skill granting <ailment>DurationIsSkillDuration that inflicts the ailment.
		assert.are.equals(3.2, build.calcsTab.mainOutput.PoisonDuration)
	end)

	-- B5: copyTable(cfg, true) is shallow, so the crit-variant cfgs in the ailment-chance and impale
	-- loops used to mutate the pass config's shared skillCond and leave CriticalStrike = true behind.
	it("keeps crit-only stun buildup modifiers off the poise buildup loop", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local base = build.calcsTab.mainOutput.HeavyStunBuildupAvg

		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
		build.configTab:BuildModList()
		build.configTab.modList:NewMod("EnemyHeavyStunBuildup", "MORE", 30, "Test", 0, 0, { type = "Condition", var = "CriticalStrike" })
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		-- The bleed chance loop runs before the poise buildup loop; pre-B5 its OnCrit iteration left
		-- CriticalStrike = true on the shared table, so the crit-only mod leaked (ratio 1.3).
		assert.are.equals(base, build.calcsTab.mainOutput.HeavyStunBuildupAvg)
	end)

	it("keeps crit-only spell impale modifiers off the OnHit impale chance", function()
		-- Bone Blast is a spell that inflicts Bleeding, so its bleed chance loop runs before the impale loop.
		build.skillsTab:PasteSocketGroup("skillId:BoneBlastPlayer Bone Blast 20/0  1")
		build.configTab.input.customMods = "critical hits with spells inflict impale"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		-- Pre-B5 the leaked CriticalStrike = true made ImpaleChanceOnHit 100 instead of 0.
		assert.are.equals(0, output.ImpaleChanceOnHit)
		assert.are.equals(100, output.ImpaleChanceOnCrit)
		assert.are.equals(0, output.ImpaleChance)
	end)

	it("weights crit-only bleed magnitude by the crit share, not 100%", function()
		local function rakeMagnitude(phrase)
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
			build.itemsTab:AddDisplayItem()
			build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
			build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
			build.configTab.input.customMods = phrase
			build.configTab:BuildModList()
			runCallback("OnFrame")
			build.calcsTab:BuildOutput()
			runCallback("OnFrame")
			local output = build.calcsTab.mainOutput
			return output.BleedMagnitudeEffect, output.CritChance, output.AccuracyHitChance or 100
		end

		newBuild()
		local base = { rakeMagnitude(nil) }
		-- Pre-B5b the bleed dot cfg force-set CriticalStrike = true, so the crit-only mod applied
		-- at 100% (ratio 1.4) instead of weighted by the crit share of applied instances.
		newBuild()
		local withMod = rakeMagnitude("40% increased Magnitude of Bleeding you inflict with Critical Hits")
		local critShare = math.min(base[2] / base[3], 1)
		assert.is_true(math.abs(withMod - base[1] * (1 + 40 / 100 * critShare)) < 0.001)
	end)

	it("keeps full DPS in FINAL repeat mode for non-repeating skills", function()
		local function boneBlastDps(mode)
			build.skillsTab:PasteSocketGroup("skillId:BoneBlastPlayer Bone Blast 20/0  1")
			build.configTab.input.repeatMode = mode
			build.configTab:BuildModList()
			runCallback("OnFrame")
			build.calcsTab:BuildOutput()
			runCallback("OnFrame")
			return build.calcsTab.mainOutput
		end

		local none = boneBlastDps("NONE")
		-- Pre-B6 the MORE was -100/R, so an R = 1 skill in FINAL mode showed 0 DPS.
		local final = boneBlastDps("FINAL")
		assert.are.equals(none.TotalDPS, final.TotalDPS)
	end)

	it("keeps only 1/R of DPS in FINAL repeat mode for 4-repeat skills", function()
		local function zarokhDps(mode)
			build.skillsTab:PasteSocketGroup("skillId:BoneBlastPlayer Bone Blast 20/0  1\nZarokh's Refrain 20/0  1")
			build.configTab.input.repeatMode = mode
			build.configTab:BuildModList()
			runCallback("OnFrame")
			build.calcsTab:BuildOutput()
			runCallback("OnFrame")
			return build.calcsTab.mainOutput
		end

		local none = zarokhDps("NONE")
		assert.are.equals(4, none.Repeats)
		-- Pre-B6 the share was (1 - 1/R) = 0.75 instead of 1/R = 0.25.
		local final = zarokhDps("FINAL")
		assert.is_true(math.abs(final.TotalDPS / none.TotalDPS - 1 / 4) < 0.0001)
	end)

	it("merges skill and global damage conversions independent of pairs order", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
		build.configTab:BuildModList()
		build.configTab.modList:NewMod("SkillPhysicalDamageConvertToLightning", "BASE", 50, "Test")
		build.configTab.modList:NewMod("PhysicalDamageConvertToLightning", "BASE", 20, "Test")
		build.configTab.modList:NewMod("LightningDamageConvertToCold", "BASE", 40, "Test")
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local conv = build.calcsTab.mainEnv.player.activeSkillList[1].conversionTable["Physical"]
		-- Skill 50% Phys->Ltg + global 20% Phys->Ltg + global 40% Ltg->Cold:
		-- Lightning 40 (30 skill part + 10 unconverted part), Cold 20, Physical unconverted 40 (mult).
		-- Pre-B7 the pairs() overwrite could drop the 10% add (Lightning 30, mult 0.5).
		assert.are.equals(0, conv["Physical"])
		assert.are.equals(0.4, conv["Lightning"])
		assert.are.equals(0.2, conv["Cold"])
		assert.are.equals(0.4, conv["mult"])
	end)
	it("F3: dual-wield per-use poison term is per-use, hand-consistent, and DPS/Speed-exact", function()
		-- Dual-wield Viper Strike: showAverage, poison stacks. The old term was the DPS of every
		-- active stack x duration (and for dual wield only the off hand's value survived).
		local optimizer = LoadModule("Modules/BuildOptimizer")
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike" }))
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nGlass Shank\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nGlass Shank\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 2"]:SetSelItemId(build.itemsTab.items[2].id)
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")

		local off = build.calcsTab.mainOutput
		assert.is_true(off.PoisonPerUseDamage ~= nil and off.PoisonPerUseDamage > 0)
		-- Per-use term is smaller than the all-stacks term in this scenario (stacks would be active)
		assert.is_true(off.PoisonPerUseDamage < off.PoisonDamage)
		-- Identical hands: the merged per-use value equals one hand's value (alternate-hand averaging)
		local env = build.calcsTab.mainEnv
		local as
		for _, s in ipairs(env.player.activeSkillList) do
			if s.activeEffect.grantedEffect.id == "ViperStrikePlayer" then as = s end
		end
		assert.is_true(math.abs(off.PoisonPerUseDamage - as.weapon1Cfg.skillStats.PoisonPerUseDamage) < 0.0001)
		-- Independent check (plan §6): the per-use term is the sustained poison damage per use,
		-- PoisonDPS / Speed — stack-cap aware, so faster attacks lower it, never raise it.
		assert.is_true(math.abs(off.PoisonPerUseDamage - off.PoisonDPS / off.Speed) < off.PoisonDPS * 0.0001)
		-- Single-ailment consistency: CombinedAvg keeps the all-stacks term, CombinedDPS the per-use
		-- one, so the difference equals Damage - PerUseDamage.
		assert.is_true(math.abs((off.CombinedAvg - off.CombinedDPS) - (off.PoisonDamage - off.PoisonPerUseDamage)) < 0.0001)
	end)

	it("F3: single-wield per-use poison term equals PoisonDPS / Speed and falls with attack speed", function()
		-- The stack-cap regression guard: a Glass Shank (Viper Strike is Dagger-only) gives
		-- PoisonStackPotential > 1, so a single instance's duration is never fully banked. The
		-- flawed first F3 draft (one instance x applications, no stack-cap share) let attack speed
		-- RAISE the term. Correct values with this vehicle are 37.2 / 19.3 (PoisonDPS / Speed).
		local optimizer = LoadModule("Modules/BuildOptimizer")
		local function viperPerUse(extraMods)
			newBuild()
			assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike" }))
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nGlass Shank\nQuality: 0\n" .. (extraMods or ""))
			build.itemsTab:AddDisplayItem()
			build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
			build.configTab:BuildModList()
			runCallback("OnFrame")
			build.calcsTab:BuildOutput()
			runCallback("OnFrame")
			return build.calcsTab.mainOutput
		end

		local base = viperPerUse()
		assert.is_true(math.abs(base.PoisonPerUseDamage - base.PoisonDPS / base.Speed) < base.PoisonDPS * 0.0001)
		assert.is_true(base.PoisonPerUseDamage < base.PoisonDamage)

		local fast = viperPerUse("150% increased Attack Speed")
		assert.is_true(math.abs(fast.PoisonPerUseDamage - fast.PoisonDPS / fast.Speed) < fast.PoisonDPS * 0.0001)
		-- Faster attacks must LOWER the per-use term (the flawed draft raised it)
		assert.is_true(fast.PoisonPerUseDamage < base.PoisonPerUseDamage)
	end)
	it("RF2: caster staves do not satisfy a Staff-only skill; Trap bases carry weapon data", function()
		-- D-066's slotItem checkType substitution applied to every weaponData that falls back to
		-- unarmed, so caster staves (no weapon table) satisfied Falling Thunder's Staff-only
		-- restriction. TrapTool is gone: trap bases are type "Trap" with their own weapon table.
		local function skillFlags(skill)
			local ae = skill.activeEffect
			return (ae.statSetCalcs and ae.statSetCalcs.skillFlags) or (ae.statSet and ae.statSet.skillFlags)
		end
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nAshen Staff\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local as = build.calcsTab.mainEnv.player.activeSkillList[1]
		assert.is_not_nil(as)
		assert.are.same("FallingThunderPlayer", as.activeEffect.grantedEffect.id)
		assert.is_true(skillFlags(as).disable, "caster staff must not satisfy a Staff-only skill")
		assert.are.same("Main Hand weapon is not usable with this skill", as.disableReason)

		-- Trap bases carry a weapon table, so no unarmed-fallback substitution is needed.
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMechanised Trap\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/20  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		-- upstream 1.0 split: the gem grants the damage effect (ClusterTrapPlayer) and the throw as separate skills
		as = nil
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.id == "ClusterTrapThrowPlayer" then as = skill end
		end
		assert.is_not_nil(as)
		assert.falsy(skillFlags(as).disable, "trap base must still enable the throw")
		assert.are.same("Trap", build.calcsTab.mainEnv.player.weaponData1.type)
	end)
	it("RF3: a weaponTypes skill is disabled by an incompatible off hand", function()
		-- D-066 narrowed the off-hand disable to DualWieldOnly for all skills, so Viper Strike
		-- (Dagger-only) ran main-hand-only with a Shortsword in the off hand. The rule is the
		-- pre-D-066 one, which upstream 3d6df1a66 still carries (CalcActiveSkill.lua:581):
		-- (DualWieldOnly or weapon2Info).
		local function skillFlags(skill)
			local ae = skill.activeEffect
			return (ae.statSetCalcs and ae.statSetCalcs.skillFlags) or (ae.statSet and ae.statSet.skillFlags)
		end
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nGlass Shank\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 2"]:SetSelItemId(build.itemsTab.items[2].id)
		build.skillsTab:PasteSocketGroup("Viper Strike 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local as = build.calcsTab.mainEnv.player.activeSkillList[1]
		assert.is_not_nil(as)
		assert.are.same("ViperStrikePlayer", as.activeEffect.grantedEffect.id)
		assert.is_true(skillFlags(as).disable, "incompatible off hand must disable a weaponTypes skill")
		assert.are.same("Off Hand weapon is not usable with this skill", as.disableReason)
	end)
	it("L1: models the per-second rage cost of a talisman skill", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Changeling Talisman
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Flame Breath 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- Flame Breath level 1 costs 360 rage per minute = 6 per second (was unmodelled before L1)
		assert.are.near(6, output.RagePerSecondCost, 1e-9)
		assert.is_true(output.RagePerSecondHasCost)
	end)

	it("L2: keeps per-minute mana costs fractional per second", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Splintered Tower Shield
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Resonating Shield 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- Resonating Shield level 1 costs 417 mana per minute = 6.95 per second; the whole-unit
		-- rounding pass used to floor this to 6
		assert.are.near(6.95, build.calcsTab.mainOutput.ManaPerSecondCost, 1e-9)
	end)

	it("L3: adds cooldown uses to the warcry stored-uses count", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Marauding Mace
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 1/0  1")
		build.skillsTab:PasteSocketGroup("Infernal Cry 1/0  1")
		build.configTab.input.customMods = "NumInfernalEmpowers 1"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local base = build.calcsTab.mainOutput.InfernalCryUptimeRatio

		build.configTab.input.customMods = "NumInfernalEmpowers 1\nSkills have +1 to Limit"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")

		-- storedUses or 0 + Sum parsed as storedUses or (0 + Sum), dropping the +1; with the fix the
		-- second use roughly doubles the uptime (1.0 data: base ~39% with Rolling Slam, so 2 uses stay below the
		-- 100% cap; pre-1.0 the base was >50% and the second use hit the cap). Not exactly 2x: the extra
		-- Limit also nudges the Rolling Slam speed that feeds the base ratio.
		local boosted = build.calcsTab.mainOutput.InfernalCryUptimeRatio
		assert.is_true(base > 0 and base < 50)
		assert.is_true(boosted > base * 1.9 and boosted <= 100)
	end)

	it("L4: counts the base term of TripleDamageChance", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.customMods = "Elemental skills deal triple damage"
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- latent fix: "a or 0 + b + c" dropped b and c (Sum's 0 is truthy); no data currently grants
		-- the OnCrit/Self terms, so this guards the base term surviving the rework
		assert.are.near(100, build.calcsTab.mainOutput.TripleDamageChance, 1e-9)
	end)

	it("L5: culls magic enemies at the magic threshold", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Marauding Mace
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 1/0  1")
		build.configTab.input.customMods = "Culling Strike"
		build.configTab.input.useApproximations = true
		build.configTab.input.enemyIsBoss = "None"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.near(35, build.calcsTab.mainOutput.CullPercent, 1e-9)

		-- the fork's "Is the enemy Magic?" option used to fall through to the Normal threshold
		build.configTab.input.conditionEnemyMagic = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(20, build.calcsTab.mainOutput.CullPercent, 1e-9)
	end)

	it("L6: partial and chance armour-ignore stack multiplicatively", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Marauding Mace
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 1/0  1")
		local function dpsWith(mods)
			build.configTab.input.customMods = mods
			build.configTab:BuildModList()
			build.buildFlag = true
			runCallback("OnFrame")
			return build.calcsTab.mainOutput.TotalDPS
		end
		local d100 = dpsWith("Hits have 100% chance to ignore enemy physical damage reduction")
		local dPartial = dpsWith("Hits have 60% chance to ignore enemy monster physical damage reduction")
		local dBoth = dpsWith("Hits have 60% chance to ignore enemy physical damage reduction\nHits have 60% chance to ignore enemy monster physical damage reduction")
		-- the two chances multiply the remaining reduction: (1 - E_both) = 0.4 x (1 - E_partial).
		-- Added together, 60+60 = 120% ignore over-ignored the armour and turned its reduction into a
		-- damage bonus (E_both > 1, more damage than ignoring 100%).
		assert.is_true(dBoth < d100)
		assert.is_true(math.abs((1 - dBoth / d100) - 0.4 * (1 - dPartial / d100)) < 1e-6 * d100)

		-- L6 review: the partial sum is clamped to 100 like the chance-to-ignore sum; unclamped,
		-- 150% made the factor negative (resist x -0.5) and turned over-ignore into a damage bonus.
		local dOver = dpsWith("Hits have 150% chance to ignore enemy monster physical damage reduction")
		assert.is_true(math.abs(dOver - d100) < 1e-6 * d100)
	end)

	it("L1 review: CostRageInsteadOfSouls keeps the per-minute rage cost", function()
		-- Flame Breath is a Talman-only Shapeshift skill; without the weapon it is inactive
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nChangeling Talisman\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("Flame Breath 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local base = build.calcsTab.mainOutput
		-- Flame Breath's per-second rage cost (RagePerMinute 360 -> 6/s)
		assert.are.equals(6, base.RagePerSecondCost)

		build.configTab.input.customMods = "vaal attack skills cost rage instead of requiring souls to use"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		-- L1 review: the Hateforge conversion ran for every type == "Rage" loop key, so the
		-- "RagePerMinute" entry re-entered it and copied the zeroed costs.Soul over the
		-- per-minute rage cost (RagePerSecondCost dropped to 0).
		assert.are.equals(6, output.RagePerSecondCost)
		assert.are.equals(0, output.SoulCost)
	end)

	it("L10: attack burst damage counts repeats", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
		New Item
		Marauding Mace
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.equals(1, build.calcsTab.mainOutput.AverageBurstHits)

		-- the pass table's Repeats is only copied in at the Speed block, so the burst line read nil
		-- and burst damage ignored the repeat entirely for attacks (non-attack passes share the
		-- skill-level table and were unaffected)
		build.configTab.input.customMods = "Non-travel attack skills repeat an additional time"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.are.equals(2, output.Repeats)
		assert.are.equals(2, output.AverageBurstHits)
		assert.is_true(output.ShowBurst)
		assert.are.near(2 * output.AverageDamage, output.AverageBurstDamage, 1e-9 * output.AverageDamage)
	end)

	it("L11: Firestorm's consumed-infusion bonus grows the secondary radius", function()
		build.skillsTab:PasteSocketGroup("Firestorm 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		-- the +15 was mapped to AreaOfEffect BASE and grew the primary storm radius (10 -> 25)
		-- instead of the secondary meteor radius (30 -> 45)
		assert.are.equals(10, output.AreaOfEffectRadius)
		assert.are.equals(45, output.AreaOfEffectRadiusSecondary)
	end)

	it("L12: Echoing Cry's per-repeat area is more, not increased", function()
		build.skillsTab:PasteSocketGroup("Infernal Cry 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.equals(40, build.calcsTab.mainOutput.AreaOfEffectRadius)

		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Infernal Cry 1/0  1\nEchoing Cry 1/0  1")
		build.configTab.input.customMods = "100% increased area of effect"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		-- per-repeat +100% (averaged) as MORE x2, the custom +100% INC x2, the support's -50% final x0.5:
		-- area x2 -> radius floor(40 * floor(100 * sqrt(2)) / 100) = 56. Stacked as INC the area came
		-- out x1.5 and the radius 48.
		assert.are.equals(56, build.calcsTab.mainOutput.AreaOfEffectRadius)
	end)

	it("L13: counts Jagged Ground bleed aggravation per infliction, not per hit", function()
		-- The Jagged Ground chance ("chance for bleeding to be aggravated when inflicted") applies per
		-- bleed application: the share of inflicted bleedings aggravated is exactly the chance. Pre-fix it
		-- rode AggravateBleedOnHitChance and counted per hit (1 - e^(-hitRate x 20% x 8s) = 32.3% here).
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
		build.configTab.input.useApproximations = true
		build.configTab.input.conditionEnemyOnJaggedGround = true
		build.configTab.input.customMods = "20% chance for bleeding to be aggravated when inflicted against enemies on jagged ground"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		assert.are.near(20, build.calcsTab.mainOutput.BleedAggravatedApprox, 0.01)
	end)

	it("L15: counts a stronger mirage Ignite in CombinedDPS", function()
		-- The mirage Ignite/Bleed blocks used to add the stronger mirage ailment to MirageDPS only while
		-- zeroing the skill's own value, so CombinedDPS lost the ailment entirely. The mirage output is
		-- stubbed at offence entry (TestApproxSecondPass extraPasses pattern): a real Mirage Archer needs
		-- Spirit reservation and a bow/spear socketed attack, and the consumption block under test is the
		-- real one - only its input is synthetic.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWar Spear\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("skillId:RakePlayer Rake 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local before = build.calcsTab.mainOutput.CombinedDPS
		local calcs = build.calcsTab.calcs
		local offence = calcs.offence
		calcs.offence = function(env, actor, ...)
			if actor == env.player and env.player.mainSkill then
				env.player.mainSkill.mirage = { output = { TotalDPS = 0, IgniteDPS = 999, CullMultiplier = 1 }, count = 1 }
			end
			return offence(env, actor, ...)
		end
		build.buildFlag = true
		runCallback("OnFrame")
		calcs.offence = offence
		local output = build.calcsTab.mainOutput
		assert.are.near(before + 999, output.CombinedDPS, 0.001)
		assert.are.equals(0, output.IgniteDPS)
		assert.are.near(999, output.MirageDPS, 0.001)
	end)

	it("L16: AVERAGE cooldown mode adjusts EffectiveCooldown, BASE does not", function()
		-- Regression guard: the no-consume approximation adjusts EffectiveCooldown only in AVERAGE mode.
		-- The visible defect lived in breakdown-less envs only (headless MAIN mode always builds the
		-- breakdown, CalcSetup 923), so this guards the mode split rather than a headless-observable
		-- wrong value.
		build.skillsTab:PasteSocketGroup("Infernal Cry 1/0  1")
		build.configTab.input.customMods = "Skills have 50% chance to not consume a cooldown when used"
		build.configTab.input.cooldownMode = "BASE"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local base = build.calcsTab.mainOutput
		assert.are.near(8.019, base.Cooldown, 0.001)
		assert.are.near(base.Cooldown, base.EffectiveCooldown, 0.001)

		build.configTab.input.cooldownMode = "AVERAGE"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local avg = build.calcsTab.mainOutput
		assert.are.near(8.019, avg.Cooldown, 0.001)
		assert.are.near(4.0095, avg.EffectiveCooldown, 0.001)
	end)
end)
