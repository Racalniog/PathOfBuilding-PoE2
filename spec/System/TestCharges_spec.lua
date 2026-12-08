describe("TestCharges", function()
	before_each(function()
		newBuild()
	end)

	local function setup(customMods, config, skill)
		if skill then
			build.skillsTab:PasteSocketGroup(skill .. " 20/0 1\n")
		end
		build.configTab.input.customMods = customMods
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("applies per-charge effects and maximum changes at the configured count", function()
		local output = setup("+1 to Maximum Power Charges", { usePowerCharges = true })
		assert.are.equals(4, output.PowerChargesMax)
		assert.are.equals(4, output.PowerCharges)
		output = setup("+1 to Maximum Power Charges", { usePowerCharges = true, overridePowerCharges = 2 })
		assert.are.equals(2, output.PowerCharges)
		-- Redflare Conduit: reaching the maximum loses them all, so at most maximum - 1
		assert.are.equals(3, setup("+1 to Maximum Power Charges\nLose all Power Charges on reaching maximum Power Charges", { usePowerCharges = true, overridePowerCharges = 4 }).PowerCharges)
		-- Conduit and its rune versions: the charges go to allies
		output = setup("If you would gain a Frenzy Charge, Allies in your Presence gain that Charge instead", { useFrenzyCharges = true, useEnduranceCharges = true })
		assert.are.equals(0, output.FrenzyCharges)
		assert.are.equals(3, output.EnduranceCharges)
		assert.are.equals(0, setup("If you would gain a Charge, Allies in your Presence gain that Charge instead", { useEnduranceCharges = true }).EnduranceCharges)
	end)

	local nebuloch = "Attacks consume an Endurance Charge to Critically Hit"

	it("Attacks consume an Endurance Charge to Critically Hit only with a charge to consume", function()
		-- the unarmed default attack
		assert.is_true(setup(nebuloch).CritChance < 100)
		assert.are.equals(100, setup(nebuloch, { useEnduranceCharges = true, overrideEnduranceCharges = 1 }).CritChance)
	end)

	it("with approximations on, Nebuloch's crits spend the estimated Endurance Charges instead of always critting", function()
		local output = setup(nebuloch.."\n30% chance to gain an Endurance Charge on kill", { useApproximations = true, approxKillsPerSecond = 1 })
		-- the unarmed attack consumes them, so the kill estimate (4.5 capped at 3) doesn't become the charge count
		assert.are.equals(0, output.EnduranceCharges)
		assert.is_true(output.CritChance < 100)
		-- 0.3 charges/s over the attack rate, at most 100%
		assert.are.near(math.min(1, 0.3 / output.Speed) * 100, output.EnduranceCritShareApprox, 1e-9)
		-- the configured count keeps the exact rule
		assert.are.equals(100, setup(nebuloch, { useEnduranceCharges = true, overrideEnduranceCharges = 1 }).CritChance)
	end)

	it("Spells don't consume Endurance Charges to Critically Hit", function()
		assert.is_true(setup(nebuloch, { useEnduranceCharges = true }, "Fireball").CritChance < 100)
	end)

	local gain = "30% chance to gain a Frenzy Charge on kill"

	it("charge generation does nothing with approximations off", function()
		local output = setup(gain.."\n20% chance to gain a Power Charge on Hit", { approxKillsPerSecond = 0.5 }, "Fireball")
		assert.are.equals(0, output.FrenzyCharges)
		assert.are.equals(0, output.PowerCharges)
		assert.is_nil(output.ApproxSecondPass)
	end)

	it("estimates the average charges from kills with approximations on", function()
		local approx = { useApproximations = true, approxKillsPerSecond = 0.5 }
		local base = setup("", approx, "Fireball")
		assert.are.equals(0, base.FrenzyCharges)
		-- 0.5 kills/s x 30% = 0.15 charges/s, x 15 s duration = 2.25 (at most 3)
		local output = setup(gain, approx)
		assert.are.near(2.25, output.FrenzyCharges, 1e-9)
		-- 50% chance to gain an additional one: 0.225/s x 15 s = 3.375, capped at 3
		assert.are.equals(3, setup(gain.."\n50% chance when you gain a Frenzy Charge to gain an additional Frenzy Charge", approx).FrenzyCharges)
		-- 40% reduced duration: 0.15 x 9 s = 1.35 (PoB floors charge durations to whole seconds)
		assert.are.near(1.35, setup(gain.."\n40% reduced Frenzy Charge Duration", approx).FrenzyCharges, 1e-9)
		-- a random one of the three: 0.5 x 30% / 3 = 0.05/s each, x 15 s = 0.75
		output = setup("30% chance to gain a Power, Frenzy, or Endurance Charge on kill", approx)
		assert.are.near(0.75, output.PowerCharges, 1e-9)
		assert.are.near(0.75, output.EnduranceCharges, 1e-9)
		-- Resonance: Frenzy Charges come as Power Charges
		output = setup(gain.."\nGain Power Charges instead of Frenzy Charges", approx)
		assert.are.equals(0, output.FrenzyCharges)
		assert.are.near(2.25, output.PowerCharges, 1e-9)
		-- Redflare Conduit: the count cycles 0..2, about (3 - 1) / 2 = 1
		assert.are.near(1, setup("90% chance to gain a Power Charge on kill\nLose all Power Charges on reaching maximum Power Charges", approx).PowerCharges, 1e-9)
		-- the estimate feeds per-charge modifiers, which count whole charges (2 of 2.25): 20% increased
		local damage = setup("10% increased Damage per Frenzy Charge", approx).TotalDPS
		assert.are.near(damage * 1.2, setup(gain.."\n10% increased Damage per Frenzy Charge", approx).TotalDPS, damage * 0.001)
	end)

	it("an explicit charge count wins over the estimate", function()
		local approx = { useApproximations = true, approxKillsPerSecond = 0.5, useFrenzyCharges = true }
		-- "Do you use Frenzy Charges?" without a count means the maximum
		local output = setup(gain, approx, "Fireball")
		assert.are.equals(3, output.FrenzyCharges)
		assert.are.equals(1, setup(gain, { overrideFrenzyCharges = 1 }).FrenzyCharges)
	end)

	it("feeds hit-based generation into the count in the second pass", function()
		local approx = { useApproximations = true, approxKillsPerSecond = 0 }
		local output = setup("5% chance to gain a Power Charge on Hit", approx, "Fireball")
		-- hits are only known after offence: the second pass gets the first pass's rate (power charges don't change it)
		assert.is_true(output.ApproxSecondPass)
		assert.are.near(math.min(3, 0.05 * output.Speed * 15), output.PowerCharges, 1e-9)
		-- critical hits: the spell always hits, so crits per second = casts x crit chance
		output = setup("10% chance to gain a Power Charge on Critical Hit", approx)
		assert.are.near(math.min(3, 0.1 * output.Speed * output.CritChance / 100 * 15), output.PowerCharges, 1e-9)
	end)

	it("keeps minimum charges, and gives a converted type's estimate to the charges it becomes", function()
		local approx = { useApproximations = true, approxKillsPerSecond = 1 }
		local output = setup("+1 to Minimum Endurance Charges", approx, "Fireball")
		assert.are.equals(1, output.EnduranceCharges)
		assert.is_nil(output.ApproxSecondPass)
		-- as the kill-based count already did: 30% x casts per second x 15 s, at most 3, become Brutal Charges
		output = setup("30% chance to gain an Endurance Charge on Hit\nGain Brutal Charges instead of Endurance Charges", approx)
		assert.are.equals(0, output.EnduranceCharges)
		assert.are.near(math.min(3, 0.3 * output.Speed * 15), output.BrutalCharges, 1e-9)
	end)

	it("a main skill that consumes the charges gets the charges per use in the second pass", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
		build.itemsTab:AddDisplayItem()
		local mods = "20% chance to gain a Power Charge on kill\nSkills have 10% chance to not remove Charges but still count as consuming them"
		local output = setup(mods, { useApproximations = true, approxKillsPerSecond = 1 }, "Falling Thunder")
		assert.is_true(output.Speed > 0)
		-- 0.2 charges/s; 90% of uses remove them, so a use finds the charges of 1 / (0.9 x speed) seconds
		local perUse = math.min(3, 0.2 * math.min(15, 1 / (0.9 * output.Speed)))
		assert.are.near(perUse, output.PowerCharges, 1e-9)
		-- every use counts as consuming them: consumed in the past 4 seconds, which feeds the multiplier
		assert.are.near(output.Speed * perUse * 4, output.PowerChargesConsumedRecentlyApprox, 1e-9)
		assert.are.near(output.Speed * perUse * 4, build.calcsTab.mainEnv.modDB:GetMultiplier("PowerChargesConsumedRecently"), 1e-9)
	end)

	it("reads skill-sourced charge bonuses once from the skill's mod list", function()
		local approx = { useApproximations = true, approxKillsPerSecond = 0.05, enemyIsBoss = "None" }
		-- Cull the Weak needs a Spear to not be disabled (a disabled skill merges no support mods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nHardwood Spear\n")
		build.itemsTab:AddDisplayItem()
		-- Cull the Weak generates charges; Charge Profusion II adds 30% (any type) + 15% (a random type).
		-- Pasted directly because setup() appends its own " 20/0 1" suffix to the skill argument.
		build.skillsTab:PasteSocketGroup("Cull the Weak 20/0 1\nCharge Profusion II 1/0 1\n")
		-- 0.05 kills/s: 30% on-kill (0.015) + Cull the Weak's own yield of 1 Frenzy Charge per normal-and-magic
		-- kill (0.05) = 0.065 charges/s, perGain 1.45, x 15 s = 1.41375 (at most 3)
		assert.are.near(math.min(3, 0.065 * 1.45 * 15), setup("30% chance to gain a Frenzy Charge on kill", approx).FrenzyCharges, 1e-9)
		-- a configuration-sourced bonus and a skill-sourced one each count once (summing both mod lists would double-count)
		assert.are.near(math.min(3, 0.065 * (1 + 0.10 + 0.30 + 0.15) * 15),
			setup("30% chance to gain a Frenzy Charge on kill\n10% chance when you gain a Frenzy Charge to gain an additional Frenzy Charge", approx).FrenzyCharges, 1e-9)
		-- without the support the per-gain bonus is gone: 0.065 x 15 = 0.975 (PasteSocketGroup appends, so reset first)
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Cull the Weak 20/0 1\n")
		assert.are.near(0.975, setup("30% chance to gain a Frenzy Charge on kill", approx).FrenzyCharges, 1e-9)
	end)

	it("skill-sourced skip-consume chance reduces the removing rate", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
		build.itemsTab:AddDisplayItem()
		-- Perpetual Charge: 25% of consuming uses still count as consuming but do not remove
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\nPerpetual Charge 1/0 1\n")
		local output = setup("30% chance to gain a Power Charge on kill", { useApproximations = true, approxKillsPerSecond = 1 })
		assert.is_true(output.Speed > 0)
		-- 0.3 charges/s; 75% of uses remove them, so a use finds the charges of 1 / (0.75 x speed) seconds
		local perUse = math.min(3, 0.3 * math.min(15, 1 / (0.75 * output.Speed)))
		assert.are.near(perUse, output.PowerCharges, 1e-9)
		-- every consuming use counts (the ponytail rule), even the ones that skipped removing
		assert.are.near(output.Speed * perUse * 4, output.PowerChargesConsumedRecentlyApprox, 1e-9)
	end)

	it("gem-sourced per-hit charge gain reads from the skill's merged view", function()
		local function withRiposte()
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
			build.itemsTab:AddDisplayItem()
			build.skillsTab.socketGroupList = { }
			build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\nFrenzied Riposte 1/0 1\n")
		end
		withRiposte()
		-- "Enemy has Parry Debuff" on: 1 charge per hit x hits per second x 15 s overflows the 3 maximum
		assert.are.equals(3, setup("", { parryActive = true, useApproximations = true, approxKillsPerSecond = 0 }).FrenzyCharges)
		-- ... off: there is no debuff to consume, so no gain
		assert.are.equals(0, setup("", { parryActive = false, useApproximations = true, approxKillsPerSecond = 0 }).FrenzyCharges)
		-- without the support the stat is not on the skill at all
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n")
		assert.are.equals(0, setup("", { parryActive = true, useApproximations = true, approxKillsPerSecond = 0 }).FrenzyCharges)
		-- the rate is exact when it does not overflow: 90% reduced duration floors to 1 s, so the count is the hit rate
		withRiposte()
		local output = setup("90% reduced Frenzy Charge Duration", { parryActive = true, useApproximations = true, approxKillsPerSecond = 0 })
		local hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		assert.are.near(math.min(3, hits), output.FrenzyCharges, 1e-9)
	end)

	it("armour break charge chance rides the enemy fully-broken condition", function()
		local function withArmourBreak()
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
			build.itemsTab:AddDisplayItem()
			build.skillsTab.socketGroupList = { }
			build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\nArmour Break III 1/0 1\n")
		end
		withArmourBreak()
		local approx = { conditionEnemyArmourBroken = true, useApproximations = true, approxKillsPerSecond = 0 }
		-- "Is enemy Armour Broken?" on: 20% of hits fully break Armour; the count is the rate over the duration
		local output = setup("", approx)
		local hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		assert.are.near(math.min(3, 0.2 * hits * output.EnduranceChargesDuration), output.EnduranceCharges, 1e-9)
		-- ... off: no fully-broken enemy, so no gain
		assert.are.equals(0, setup("", { conditionEnemyArmourBroken = false, useApproximations = true, approxKillsPerSecond = 0 }).EnduranceCharges)
		-- without the support the stat is not on the skill at all
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n")
		assert.are.equals(0, setup("", approx).EnduranceCharges)
		-- the rate is exact when it does not overflow: 90% reduced duration floors to 1 s, so the count is 20% of the hit rate
		withArmourBreak()
		output = setup("90% reduced Endurance Charge Duration", approx)
		hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		assert.are.near(math.min(3, 0.2 * hits), output.EnduranceCharges, 1e-9)
	end)

	it("heavy stun charge chance reads the stun buildup rate", function()
		local function withEnduringImpact()
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
			build.itemsTab:AddDisplayItem()
			build.skillsTab.socketGroupList = { }
			build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\nEnduring Impact I 1/0 1\n")
		end
		withEnduringImpact()
		-- the engine's default enemy is boss-type (Unique flag set), which the stat's "non-unique enemy"
		-- qualifier excludes; declare None so the base scenario describes a normal enemy
		local approx = { useApproximations = true, approxKillsPerSecond = 0, enemyIsBoss = "None" }
		-- on: 30% of Heavy Stun events grant a charge; the stun rate is the proportional share of hits that close
		-- the stun threshold (HeavyStunBuildupAvg is % of threshold per hit)
		local output = setup("", approx)
		assert.is_true((output.HeavyStunBuildupAvg or 0) > 0)
		local hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		local stunShare = math.min((output.HeavyStunBuildupAvg or 0) / 100, 1)
		assert.are.near(math.min(3, 0.3 * stunShare * hits * output.EnduranceChargesDuration), output.EnduranceCharges, 1e-9)
		-- without the support the stat is not on the skill at all
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n")
		assert.are.equals(0, setup("", approx).EnduranceCharges)
		-- the rate is exact when it does not overflow: 90% reduced duration floors to 1 s
		withEnduringImpact()
		output = setup("90% reduced Endurance Charge Duration", approx)
		hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		stunShare = math.min((output.HeavyStunBuildupAvg or 0) / 100, 1)
		assert.are.near(math.min(3, 0.3 * stunShare * hits), output.EnduranceCharges, 1e-9)
		-- the stat's "non-unique enemy" qualifier: a declared boss (Unique flag) is excluded from the chance
		-- channel; the gem's unique-enemy stat (flat 1 Endurance Charge per Heavy Stun) grants instead — the
		-- dedicated test below covers that channel in detail
		local bossOutput = setup("", { useApproximations = true, approxKillsPerSecond = 0, enemyIsBoss = "Boss" })
		local bossStunShare = math.min((bossOutput.HeavyStunBuildupAvg or 0) / 100, 1)
		local bossHits = (bossOutput.HitSpeed or bossOutput.Speed) * (bossOutput.HitChance or 0) / 100
		assert.are.near(math.min(3, 1 * bossStunShare * bossHits * bossOutput.EnduranceChargesDuration), bossOutput.EnduranceCharges, 1e-9)
	end)

	it("heavy stuns on a unique enemy grant the flat Enduring Impact count", function()
		local function withEnduringImpact(gem)
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
			build.itemsTab:AddDisplayItem()
			build.skillsTab.socketGroupList = { }
			build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n" .. gem .. " 1/0 1\n")
		end
		withEnduringImpact("Enduring Impact I")
		-- the declared boss (Unique flag) is what the stat's "unique enemy" qualifier needs — the mirror of the
		-- non-unique channel's neg condition, so the two are mutually exclusive through the same declaration
		local approx = { useApproximations = true, approxKillsPerSecond = 0, enemyIsBoss = "Boss" }
		-- on: Enduring Impact I grants a flat 1 Endurance Charge per Heavy Stun event (no chance roll)
		local output = setup("", approx)
		assert.is_true((output.HeavyStunBuildupAvg or 0) > 0)
		local hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		local stunShare = math.min((output.HeavyStunBuildupAvg or 0) / 100, 1)
		assert.are.near(math.min(3, 1 * stunShare * hits * output.EnduranceChargesDuration), output.EnduranceCharges, 1e-9)
		-- the rate is exact when the duration floors to 1 s
		output = setup("90% reduced Endurance Charge Duration", approx)
		hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		stunShare = math.min((output.HeavyStunBuildupAvg or 0) / 100, 1)
		assert.are.near(math.min(3, 1 * stunShare * hits), output.EnduranceCharges, 1e-9)
		-- Enduring Impact II grants 3 instead of 1
		withEnduringImpact("Enduring Impact II")
		output = setup("90% reduced Endurance Charge Duration", approx)
		hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		stunShare = math.min((output.HeavyStunBuildupAvg or 0) / 100, 1)
		assert.are.near(math.min(3, 3 * stunShare * hits), output.EnduranceCharges, 1e-9)
		-- a declared normal enemy excludes the unique stat's condition, so only the 30% non-unique chance
		-- channel grants (exact when the duration floors to 1 s)
		withEnduringImpact("Enduring Impact I")
		local noneOut = setup("90% reduced Endurance Charge Duration", { useApproximations = true, approxKillsPerSecond = 0, enemyIsBoss = "None" })
		local noneStunShare = math.min((noneOut.HeavyStunBuildupAvg or 0) / 100, 1)
		local noneHits = (noneOut.HitSpeed or noneOut.Speed) * (noneOut.HitChance or 0) / 100
		assert.are.near(math.min(3, 0.3 * noneStunShare * noneHits), noneOut.EnduranceCharges, 1e-9)
		-- without the support neither channel is on the skill at all
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n")
		assert.are.equals(0, setup("", approx).EnduranceCharges)
	end)

	it("rarity-scaled charges per kill read the declared enemy rarity", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Killing Palm 20/0 1\n")
		-- Killing Palm: each enemy killed grants Power Charges — 1/2/3 against normal-and-magic/rare/unique
		-- enemies (fixed yields; CalcPerform approxCharges kind.."ChargesPerKill"). 0.5 kills/s and 90% reduced
		-- Power Charge Duration (floors to 1 s) keep every tier under the maximum of 3, so the count is the exact
		-- yield; the boss scenario also proves the tiers are exclusive: a Unique enemy matches only the unique stat.
		local dur = "90% reduced Power Charge Duration"
		local approx = { useApproximations = true, approxKillsPerSecond = 0.5, enemyIsBoss = "None", conditionEnemyRareOrUnique = false, conditionEnemyMagic = false }
		local function withBoss()
			return setup(dur, { useApproximations = true, approxKillsPerSecond = 0.5, enemyIsBoss = "Boss", conditionEnemyRareOrUnique = false, conditionEnemyMagic = false })
		end
		local output = withBoss()
		assert.are.near(math.min(3, 3 * 0.5 * output.PowerChargesDuration), output.PowerCharges, 1e-9)
		-- rare: the RareOrUnique flag without Unique
		output = setup(dur, { useApproximations = true, approxKillsPerSecond = 0.5, enemyIsBoss = "None", conditionEnemyRareOrUnique = true, conditionEnemyMagic = false })
		assert.are.near(math.min(3, 2 * 0.5 * output.PowerChargesDuration), output.PowerCharges, 1e-9)
		-- magic: neither flag, so the normal-and-magic tier matches
		output = setup(dur, { useApproximations = true, approxKillsPerSecond = 0.5, enemyIsBoss = "None", conditionEnemyRareOrUnique = false, conditionEnemyMagic = true })
		assert.are.near(math.min(3, 1 * 0.5 * output.PowerChargesDuration), output.PowerCharges, 1e-9)
		-- a skill without the stats gains nothing
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0 1\n")
		assert.are.equals(0, withBoss().PowerCharges)
	end)

	it("wing blast stun charge stays zero on the gem's own no-buildup constant", function()
		-- Wing Blast (Wyvern shapeshift): "Enemies Primed for Heavy Stun will be stunned ... and have a chance to
		-- grant you a Power Charge" — the stat rides the engine's only stun rate (rates.stuns, the Heavy Stun
		-- buildup share, as Enduring Impact). Wing Blast's own hits build no stun: the gem's -100% "hit damage
		-- stun multiplier" constant maps to EnemyHeavyStunBuildup MORE (SkillStatMap) and zeroes the buildup share,
		-- so the on-stun term is structurally zero in a Wing Blast build. The in-game trigger is a Primed-enemy
		-- stun the engine does not model; a non-zero rate needs the primed-enemy event model (D-014 event loop).
		-- This test locks the honest zero.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nChangeling Talisman\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Wing Blast 20/0 1\n")
		local approx = { useApproximations = true, approxKillsPerSecond = 0 }
		local output = setup("", approx)
		assert.are.equals(0, output.HeavyStunBuildupAvg)
		assert.are.equals(0, output.PowerCharges)
	end)

	it("block charge chances read the enemy-hits-on-you block rate", function()
		-- The block rate: configured enemy hits on you x block chance (approxRates, the energy-on-block shape).
		-- Splintered Tower Shield grants 26% block; the test declares 2 enemy hits on you per second (the default).
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nSplintered Tower Shield\n")
		build.itemsTab:AddDisplayItem()
		local approx = { useApproximations = true, approxKillsPerSecond = 0, approxEnemyHitsOnYouPerSecond = 2 }
		-- The unique affix "20% chance to gain an Endurance Charge when you Block" (Descent Shield and friends):
		-- 20% of the block events grant a charge; 90% reduced Endurance Charge Duration floors to 1 s, so the
		-- count is the exact rate.
		local output = setup("20% chance to gain an Endurance Charge when you Block\n90% reduced Endurance Charge Duration", approx)
		assert.is_true((output.BlockChance or 0) > 0)
		assert.are.near(math.min(3, 0.2 * 2 * output.BlockChance / 100), output.EnduranceCharges, 1e-9)
		-- ... and without the affix there is no gain
		assert.are.equals(0, setup("90% reduced Endurance Charge Duration", approx).EnduranceCharges)
	end)

	it("magma barrier block charge reads the flag stat off the same block rate", function()
		-- Magma Barrier's Ignores the Shield: a flag stat — an Endurance Charge on every Block (the 100% channel),
		-- read from the skill's merged view off the same block rate as the affix above.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nSplintered Tower Shield\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Magma Barrier 20/0 1\n")
		local approx = { useApproximations = true, approxKillsPerSecond = 0, approxEnemyHitsOnYouPerSecond = 2 }
		-- 100% of the block events grant a charge; 90% reduced Endurance Charge Duration floors to 1 s
		local output = setup("90% reduced Endurance Charge Duration", approx)
		assert.is_true((output.BlockChance or 0) > 0)
		assert.are.near(math.min(3, 1.0 * 2 * output.BlockChance / 100), output.EnduranceCharges, 1e-9)
	end)

	it("combo-spend charges read the Combo stacks expended per use", function()
		-- Ailith's Chimes lineage support, reached through Combo Finisher I (which grants the ComboStacking type
		-- and a 3-stack requirement to the supported Melee attack): a chance per Combo stack expended to gain a
		-- Power Charge. The spend event is each use of the skill (the Combo gate disables it below the
		-- requirement); the stacks expended are the configured Combo count. 90% reduced Power Charge Duration
		-- floors to 1 s, so the count is the exact rate: 25% x 3 stacks x uses per second.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nHardwood Spear\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Rake 20/0 1\nCombo Finisher I 1/0 1\nAilith's Chimes 1/0 1\n")
		local dur = "90% reduced Power Charge Duration"
		local approx = { useApproximations = true, approxKillsPerSecond = 0, multiplierCombo = 3 }
		local output = setup(dur, approx)
		assert.are.near(math.min(3, 0.25 * 3 * output.Speed * output.PowerChargesDuration), output.PowerCharges, 1e-9)
		-- without the support there is no gain
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Rake 20/0 1\nCombo Finisher I 1/0 1\n")
		assert.are.equals(0, setup(dur, approx).PowerCharges)
	end)

	it("perfect-timing charges read the skill's Perfect Timing window", function()
		-- Perfected Endurance support: an Endurance Charge on hitting an enemy with Perfect Timing. Only
		-- PerfectTiming skills have a window (output.PerfectTiming); the share of hits landing inside it is the
		-- occupancy heuristic min(1, window x hits/sec). 90% reduced Endurance Charge Duration floors to 1 s, so
		-- the count is the exact rate: in-window share x 100% x hits per second.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Perfect Strike 20/0 1\nPerfected Endurance 1/0 1\n")
		local dur = "90% reduced Endurance Charge Duration"
		local approx = { useApproximations = true, approxKillsPerSecond = 0 }
		local output = setup(dur, approx)
		assert.is_true((output.PerfectTiming or 0) > 0)
		local hits = (output.HitSpeed or output.Speed) * (output.HitChance or 0) / 100
		local share = math.min(1, output.PerfectTiming * hits)
		assert.are.near(math.min(3, share * 1.0 * hits * output.EnduranceChargesDuration), output.EnduranceCharges, 1e-9)
		-- without the support there is no gain
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Perfect Strike 20/0 1\n")
		assert.are.equals(0, setup(dur, approx).EnduranceCharges)
	end)
end)
