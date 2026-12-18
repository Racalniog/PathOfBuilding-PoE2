describe("TestParserOther", function()
	before_each(function()
		newBuild()
	end)

	-- parseMod results are cached (and ModCache.lua may hold older results), so drop the entry under test
	local function parse(line)
		modLib.parseModCache[line] = nil
		local list, extra = modLib.parseMod(line)
		assert.is_truthy(list, line)
		assert.is_nil(extra, line)
		return list
	end

	local function check(mod, name, modType, value, flags, keywordFlags)
		assert.are.equals(name, mod.name, name)
		assert.are.equals(modType, mod.type, name)
		assert.are.equals(value, mod.value, name)
		assert.are.equals(flags or 0, mod.flags, name)
		assert.are.equals(keywordFlags or 0, mod.keywordFlags, name)
		return mod
	end

	it("reads Armour Break sources as able to break armour", function()
		for _, line in ipairs({
			"Break Armour equal to 6% of Physical Damage dealt",
			"Breaks Armour equal to 40% of damage from Hits with this weapon",
			"Break 50% of Armour on Pinning an Enemy",
		}) do
			local list = parse(line)
			assert.are.equals(1, #list, line)
			check(list[1], "Condition:CanArmourBreak", "FLAG", true)
			assert.are.equals("ArmourBreak", list[1][1].effectName, line)
		end
		-- "Hits Break N Armour" is a local weapon modifier (Wylund's Stake) and stays unread until it can be limited to that weapon
	end)

	it("reads Rage gained on any event as Rage generation", function()
		for _, line in ipairs({
			"Gain 10 Rage when Critically Hit by an Enemy",
			"Gain 1 Rage when your Hit Ignites a target",
			"Gain 8 Rage when you use a Life Flask",
		}) do
			local list = parse(line)
			assert.are.equals(1, #list, line)
			check(list[1], "Condition:CanGainRage", "FLAG", true)
		end
	end)

	it("reads the overflow family as pool-cap-lift flags", function()
		for _, case in ipairs({
			{ "Life Leech can Overflow Maximum Life", "LifeLeechOverflow" },
			{ "Life Recovery from Flasks can Overflow Maximum Life", "LifeFlaskOverflow" },
			{ "Mana Recovery from Flasks can Overflow maximum Mana during Effect", "ManaFlaskOverflow" },
			{ "Runic Ward recovery can Overflow maximum Runic Ward", "RunicWardOverflow" },
			{ "Mana Recovery from Regeneration Overflows maximum Mana", "ManaRegenOverflow" },
		}) do
			local list = parse(case[1])
			assert.are.equals(1, #list, case[1])
			check(list[1], case[2], "FLAG", true)
		end
	end)

	it("scales damage and crit chance with times pierced", function()
		local list = parse("Projectiles deal 64% increased Damage with Hits for each time they have Pierced")
		local mod = check(list[1], "Damage", "INC", 64, 0, KeywordFlag.Hit)
		assert.are.equals("PiercedCount", mod[1].stat)
		assert.are.equals(SkillType.Projectile, mod[2].skillType)
		list = parse("Projectiles have 53% increased Critical Hit chance for each time they have Pierced")
		mod = check(list[1], "CritChance", "INC", 53)
		assert.are.equals("PiercedCount", mod[1].stat)
		assert.are.equals(SkillType.Projectile, mod[2].skillType)
	end)

	it("reads two additional Projectiles while moving", function()
		local list = parse("Projectile Attacks have a 12% chance to fire two additional Projectiles while moving")
		local mod = check(list[1], "TwoAdditionalProjectilesChance", "BASE", 12, ModFlag.Attack + ModFlag.Projectile)
		assert.are.equals("Moving", mod[1].var)
	end)

	it("splits Chaos damage taken as a random element three ways", function()
		local list = parse("15% of Chaos Damage from Hits taken as Damage of a random Element")
		assert.are.equals(3, #list)
		check(list[1], "ChaosDamageFromHitsTakenAsFire", "BASE", 5)
		check(list[2], "ChaosDamageFromHitsTakenAsCold", "BASE", 5)
		check(list[3], "ChaosDamageFromHitsTakenAsLightning", "BASE", 5)
	end)

	it("reads conditional evasion, stun and chill immunity", function()
		local mod = check(parse("Enemies which are on Full Life cannot Evade your Hits")[1], "CannotBeEvaded", "FLAG", true)
		assert.are.equals("FullLife", mod[1].var)
		assert.are.equals("enemy", mod[1].actor)
		mod = check(parse("You cannot be Light Stunned if you've been Stunned Recently")[1], "StunImmune", "FLAG", true)
		assert.are.equals("StunnedRecently", mod[1].var)
		mod = check(parse("Unaffected by Chill during Dodge Roll")[1], "ChillImmune", "FLAG", true)
		assert.are.equals("InDodgeRoll", mod[1].var)
	end)

	it("reads Empowered Attacks stun buildup behind the empowered gate", function()
		-- tree notable; the "Empowered Attacks have …" subject form was an unreadable gap until
		-- the preFlagList entry existed (window D11). Gate mirrors the "with empowered attacks"
		-- tag convention: Attack flag + Condition:Empowered, on the existing EnemyHeavyStunBuildup channel.
		local list = parse("Empowered Attacks have 50% increased Stun Buildup")
		assert.are.equals(1, #list)
		local mod = check(list[1], "EnemyHeavyStunBuildup", "INC", 50, ModFlag.Attack)
		assert.are.equals("Empowered", mod[1].var)
	end)

	it("reads +N to Level of Socketed [Type] Gems as an item-local gem level property", function()
		-- was misparsed as a live Str BASE 1 before the pattern existed (window-9 task 1)
		local function gemLevel(line, keyword, value)
			local list = parse(line)
			assert.are.equals(1, #list, line)
			assert.are.equals("GemProperty", list[1].name, line)
			assert.are.equals("LIST", list[1].type, line)
			assert.are.equals(keyword, list[1].value.keyword, line)
			assert.are.equals("level", list[1].value.key, line)
			assert.are.equals(value, list[1].value.value, line)
			-- item-local: applies only to gems socketed in this item
			assert.are.equals("SocketedIn", list[1][1].type, line)
			assert.are.equals("{SlotName}", list[1][1].slotName, line)
		end
		gemLevel("+1 to Level of Socketed Strength Gems", "strength", 1)
		gemLevel("+2 to Level of Socketed Aura Gems", "aura", 2)
		gemLevel("+2 to Level of Socketed Elemental Gems", "elemental", 2)
		gemLevel("+3 to Level of Socketed Curse Gems", "curse", 3)
		gemLevel("+4 to Level of Socketed Herald Gems", "herald", 4)
		gemLevel("-5 to Level of Socketed Non-Vaal Gems", "non-vaal", -5)
		gemLevel("+1 to Level of Socketed Skill Gems", "skill", 1)
		gemLevel("+1 to Level of Socketed Gems", "all", 1)
		-- gem level mods are keyed on the item slot; no live attribute mod may leak from the line
		local list = parse("+1 to Level of Socketed Strength Gems")
		assert.are.equals("GemProperty", list[1].name)
	end)

	it("resolves the socketed-gem-level affix to the equipped item's slot in the mod DB", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			Rarity: MAGIC
			Socketed Level Test Gloves
			Vaal Gloves
			Sockets: S S
			Implicits: 0
			+1 to Level of Socketed Strength Gems
		]])
		local item = build.itemsTab.displayItem
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")

		local modDB = build.calcsTab.mainEnv.modDB
		local gemLevelMod
		for _, mod in ipairs(modDB.mods.GemProperty or { }) do
			if mod.value.value == 1 and mod.value.keyword == "strength" then
				gemLevelMod = mod
				break
			end
		end
		assert.is_not_nil(gemLevelMod)
		-- locality: the condition resolved to the item's slot, so the query for this slot matches
		-- and a query for another slot does not
		assert.are.equals("Gloves", gemLevelMod[1].slotName)
		local here = modDB:Tabulate("LIST", { slotName = "Gloves" }, "GemProperty")
		local elsewhere = modDB:Tabulate("LIST", { slotName = "Weapon 1" }, "GemProperty")
		local function contains(list, mod)
			for _, entry in ipairs(list or { }) do
				if entry.mod == mod then return true end
			end
			return false
		end
		assert.is_true(contains(here, gemLevelMod))
		assert.is_false(contains(elsewhere, gemLevelMod))
		-- and the old misparse is gone: no live Str mod from this line
		assert.are.equals(0, item.baseModList:Sum("BASE", nil, "Str"))
	end)

	it("refuses the curse-duration-on-you family instead of leaking a generic Duration INC", function()
		-- no duration model exists for curses applied to the player; the line must stay an
		-- unreadable gap (nil), not a live-wrong generic Duration INC (window-9 task 2)
		modLib.parseModCache["100% increased Duration of Curses on you"] = nil
		local list, extra = modLib.parseMod("100% increased Duration of Curses on you")
		assert.is_nil(list)
		for _, line in ipairs({
			"50% reduced Duration of Curses on you",
			"4% reduced Duration of Curses on you per 10 Devotion",
			"(-100-100)% reduced Duration of Curses on you",
		}) do
			modLib.parseModCache[line] = nil
			list = modLib.parseMod(line)
			assert.is_nil(list, line)
		end
		-- the offensive side is untouched: "curse duration" still reads as curse skill duration
		local list2 = parse("Curse Skills have 20% increased Duration")
		check(list2[1], "Duration", "INC", 20, 0, KeywordFlag.Curse)
	end)

	it("refuses the recovery-share families instead of a live wrong-shape minion Life mod", function()
		-- "Grants N% of Life Recovery to Minions" used to misparse to MinionModifier { Life BASE N }
		-- (flat minion Life); no minion recovery model exists, so the family stays a gap (window-9 task 3)
		for _, line in ipairs({
			"Grants 54% of Life Recovery to Minions",
			"20% of Flask Life Recovery granted to Minions",
			"Life Recovery from Flasks is also applied to Minions in your Presence",
			"30% of Life Recovery from Flasks is applied to nearby Allies instead of You",
		}) do
			modLib.parseModCache[line] = nil
			local list = modLib.parseMod(line)
			assert.is_nil(list, line)
		end
		-- unrelated flask-recovery lines still parse
		local list2 = parse("10% increased Life Recovery from Flasks")
		check(list2[1], "FlaskLifeRecovery", "INC", 10)
	end)

	it("wires deflection-per-missing-ES as an approximation-gated PerStat rating", function()
		-- window-10 A13: replaces the window-9 nil intercept with the confirmed missing-ES
		-- approximation style (the dodge-roll Guard line): half of ES assumed missing, so
		-- per-50-missing ~= floor(ES / 100) on the pinned max-ES snapshot, gated by
		-- UseApproximations. Upgrade path = missing ES from the EHP simulation.
		for _, num in ipairs({ 100, 85 }) do
			local line = "+" .. num .. " to Deflection Rating per 50 missing Energy Shield"
			local list = parse(line)
			assert.are.equals(1, #list, line)
			assert.are.equals("DeflectionRating", list[1].name, line)
			assert.are.equals("BASE", list[1].type, line)
			assert.are.equals(num, list[1].value, line)
			assert.are.equals("PerStat", list[1][1].type, line)
			assert.are.equals("EnergyShield", list[1][1].stat, line)
			assert.are.equals(100, list[1][1].div, line)
			assert.are.equals("Condition", list[1][2].type, line)
			assert.are.equals("UseApproximations", list[1][2].var, line)
		end
		-- the runic-ward sibling is untouched
		local list2 = parse("+3 to Deflection Rating per 10 maximum Runic Ward")
		check(list2[1], "DeflectionRating", "BASE", 3)
		assert.are.equals("PerStat", list2[1][1].type)
		assert.are.equals("Ward", list2[1][1].stat)
		assert.are.equals(10, list2[1][1].div)
		-- plain deflection-rating mods still parse
		local list3 = parse("10% increased Deflection Rating")
		check(list3[1], "DeflectionRating", "INC", 10)
		-- the concatenated legacy line (data-gen artifact): deflection half wires, the
		-- evasion/ES half stays flagged unread in the remainder
		local concat = "+100 to Deflection Rating per 50 missing Energy Shield 300% increased Evasion and Energy Shield"
		modLib.parseModCache[concat] = nil
		local list4, extra4 = modLib.parseMod(concat)
		assert.is_truthy(list4, concat)
		assert.are.equals("DeflectionRating", list4[1].name, concat)
		assert.are.equals(100, list4[1].value, concat)
		assert.is_truthy(extra4, concat)
	end)

	it("splits the concatenated slowing-potency / movement-speed-penalty line into both mods", function()
		-- window-9 task 7: data generation merged two affixes into one line; the old partial parse
		-- leaked the first percentage into MovementSpeed (live wrong). Both halves are real channels.
		local line = "10% reduced Slowing Potency of Debuffs on You 5% reduced Movement Speed Penalty from using Skills while moving"
		modLib.parseModCache[line] = nil
		local list = parse(line)
		assert.are.equals(2, #list)
		check(list[1], "SlowPotency", "INC", -10)
		check(list[2], "MovementSpeedPenalty", "INC", -5)
	end)

	-- Phase G merge-regression close-out (docs/build-optimizer/census/merge-regressions.tsv)
	it("reads Maximum Darkness as the Darkness pool, apart from Nightguard", function()
		check(parse("+5 to Maximum Darkness")[1], "Darkness", "BASE", 5)
		check(parse("+3 to Maximum Nightguard")[1], "Nightguard", "BASE", 3)
	end)

	it("reads the 1.0 wording of lines the parser already knew", function()
		-- Ignite spread: data changed from "for 1 second" to "for 0.5 seconds"
		check(parse("Ignites you inflict spread to other Enemies that stay within 1.5 metres for 0.5 seconds")[1], "IgniteSpreads", "FLAG", true)
		check(parse("Ignites you inflict spread to other Enemies that stay within 1.5 metres for 1 second")[1], "IgniteSpreads", "FLAG", true)
		-- "Inflicts" instead of "Causes"
		local bleed = parse("Inflicts Bleeding on Hit")
		assert.are.equals(1, #bleed)
		check(bleed[1], "BleedChance", "BASE", 100)
		assert.are.equals("{Hand}Attack", bleed[1][1].var)
		check(parse("Physical Damage from Hits also Contributes to Shock Chance")[1], "PhysicalCanShock", "FLAG", true)
		check(parse("Increases and reductions to Projectile speed also apply to Projectile Damage")[1], "ProjectileSpeedAppliesToProjectileDamage", "FLAG", true)
	end)

	it("reads a chance to create an additional Fissure as its expected Fissure count", function()
		local list = parse("Skills which create Fissures have a 50% chance to create an additional Fissure")
		assert.are.equals(1, #list)
		check(list[1], "FissureCount", "BASE", 0.5)
		assert.are.equals(SkillType.CreatesFissure, list[1][1].skillType)
	end)

	it("reads the below-half Energy Shield bypass as five conditional bypass mods", function()
		local list = parse("20% of Damage taken from Hits bypasses Energy Shield if Energy Shield is below half")
		assert.are.equals(5, #list)
		for _, mod in ipairs(list) do
			assert.is_truthy(mod.name:match("EnergyShieldBypass$"), mod.name)
			assert.are.equals(20, mod.value)
			assert.are.equals("BelowHalfEnergyShield", mod[1].var)
		end
	end)

	it("keeps the single surviving Energy and Guard-cap lines after the duplicate keys were removed", function()
		-- specialModList had these keys twice; the later silently won (see OptimizeBuild.py --gaps --selftest)
		local half = parse("Invocated Spells have 20% chance to consume half as much Energy")
		check(half[1], "EnergyConsumeHalfChance", "BASE", 20)
		assert.are.equals(SkillType.Invocation, half[1][1].skillType)
		local guard = parse("Maximum amount of Guard is based on maximum Energy Shield instead")
		assert.are.equals(2, #guard)
	end)

	it("reads the 1.0 radius jewel damage-type transforms as jewel functions", function()
		for _, line in ipairs({
			"Increases and Reductions to Cold and Fire Damage in Radius are transformed to apply to Lightning Damage",
			"Increases and Reductions to Cold and Lightning Damage in Radius are transformed to apply to Fire Damage",
			"Increases and Reductions to Fire and Lightning Damage in Radius are transformed to apply to Cold Damage",
		}) do
			local list = parse(line)
			assert.are.equals("JewelFunc", list[1].name, line)
			assert.are.equals("Other", list[1].value.type, line)
		end
	end)

	it("reads the 1.0 'Surpassing chance' wording onto the existing chance modifiers", function()
		-- Aftershock: every Slam wording, the weapon/shapeshift/empowered restrictions
		local list = parse("10% Surpassing chance for Slam Skills you use yourself to cause an Aftershock")
		check(list[1], "AftershockChance", "BASE", 10)
		assert.are.equals(SkillType.Slam, list[1][1].skillType)
		list = parse("5% Surpassing chance for Slam Skills to cause an Aftershock")
		check(list[1], "AftershockChance", "BASE", 5)
		list = parse("8% Surpassing chance for Mace Slam Skills you use yourself to cause an Aftershock")
		check(list[1], "AftershockChance", "BASE", 8, ModFlag.Mace)
		list = parse("15% Surpassing chance for Shapeshift Slam Skills you use yourself to cause an Aftershock")
		check(list[1], "AftershockChance", "BASE", 15)
		assert.are.equals(SkillType.Slam, list[1][1].skillType)
		assert.are.equals(SkillType.Shapeshift, list[1][2].skillType)
		list = parse("20% Surpassing chance for Empowered Slams to cause an Aftershock")
		check(list[1], "AftershockChance", "BASE", 20)
		assert.are.equals("Empowered", list[1][2].var)
		-- Projectiles, Pierce: expected extra count = chance / 100 in CalcOffence
		list = parse("Bow Attacks have +24% Surpassing chance to fire an additional Projectile")
		assert.are.equals(1, #list)
		check(list[1], "SurpassingProjectileChance", "BASE", 24, ModFlag.Bow)
		check(parse("+30% Surpassing chance to Pierce a target")[1], "PierceChance", "BASE", 30)
		-- Fissures (expected count), Hazard / Trap Rearm
		list = parse("15% Surpassing Chance to create an additional Fissure")
		check(list[1], "FissureCount", "BASE", 0.15)
		assert.are.equals(SkillType.CreatesFissure, list[1][1].skillType)
		check(parse("30% Surpassing Chance for Fissures to Branch an additional time")[1], "FissureCount", "BASE", 0.3)
		list = parse("Hazards have 10% Surpassing Chance to Rearm")
		check(list[1], "HazardRearmChance", "BASE", 10)
		assert.are.equals(SkillType.Hazard, list[1][1].skillType)
		list = parse("Traps have 15% Surpassing Chance to Rearm")
		check(list[1], "HazardRearmChance", "BASE", 15)
		assert.are.equals(SkillType.ThrowsTrap, list[1][1].skillType)
	end)

	it("feeds Surpassing Aftershock and Projectile chance into the calc like the old chance wording", function()
		local function setup(skill, weapon, customMods)
			build.skillsTab:PasteSocketGroup(skill .. " 20/0 1\n")
			build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. weapon .. "\n")
			build.itemsTab:AddDisplayItem()
			build.configTab.input.customMods = customMods
			build.configTab:BuildModList()
			runCallback("OnFrame")
			return build.calcsTab.mainOutput
		end
		local base = setup("Rolling Slam", "Felled Greatclub", nil).TotalDPS
		assert.is_true(base > 0)
		build.configTab.input.customMods = "50% Surpassing chance for Slam Skills you use yourself to cause an Aftershock"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.is_true(math.abs(build.calcsTab.mainOutput.TotalDPS / base - 1.5) < 0.01)
		-- a Slam with a Mace-only line still counts with a Mace, and a Pierce chance is an expected extra pierce
		newBuild()
		local pierce = setup("Rain of Arrows", "Crude Bow", "+50% Surpassing chance to Pierce a target").PierceCount
		assert.are.near(0.5, pierce - 0, 1e-9)
		newBuild()
		local projectiles = setup("Rain of Arrows", "Crude Bow", "Bow Attacks have +50% Surpassing chance to fire an additional Projectile").ProjectileCount
		newBuild()
		local baseProjectiles = setup("Rain of Arrows", "Crude Bow", nil).ProjectileCount
		assert.are.near(baseProjectiles + 0.5, projectiles, 1e-9)
	end)

	it("reads Impale Magnitude as Impale effect and Slow Magnitude as a Chill slow scaler", function()
		check(parse("12% increased Impale Magnitude")[1], "ImpaleEffect", "INC", 12)
		check(parse("Debuffs you inflict have 10% increased Slow Magnitude")[1], "SlowMagnitude", "INC", 10)
		check(parse("Debuffs you inflict have 10% reduced Slow Magnitude")[1], "SlowMagnitude", "INC", -10)
		-- the per-stack forms stay unread: no impale-extraction event, so they must not apply the per-stack value flat
		for _, line in ipairs({
			"4% increased Impale Magnitude per Impale you have extracted in the past 8 seconds, up to 40%",
			"15% increased Impale Magnitude per Necrotic Poison on target, up to a maximum of 45%",
		}) do
			modLib.parseModCache[line] = nil
			local list, extra = modLib.parseMod(line)
			assert.are.equals(0, #list, line)
			assert.is_truthy(extra, line)
		end
		-- scales the slow of the Chill you inflict, not the Chill magnitude
		build.configTab.input.conditionEnemyChilled = true
		build.configTab.input.enemyIsBoss = "None"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local chill = build.calcsTab.mainOutput.CurrentChill
		local function enemyActionSpeed()
			return build.calcsTab.calcs.actionSpeedMod(build.calcsTab.mainEnv.player.enemy)
		end
		assert.are.near(1 - chill / 100, enemyActionSpeed(), 0.001)
		build.configTab.input.customMods = "Debuffs you inflict have 50% increased Slow Magnitude"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.equals(chill, build.calcsTab.mainOutput.CurrentChill)
		assert.are.near(1 - chill * 1.5 / 100, enemyActionSpeed(), 0.001)
	end)

	it("reads the item line the game wraps over two lines (Cracklecreep's Ignite spread) as one modifier", function()
		local item = new("Item"):Item("Rarity: Unique\nCracklecreep\nRuby Ring\nImplicits: 0\nIgnites you inflict spread to other Enemies that\nstay within 1.5 metres for 0.5 seconds")
		assert.is_true(item.baseModList:Flag(nil, "IgniteSpreads"))
		for _, modLine in ipairs(item.explicitModLines) do
			assert.is_nil(modLine.extra, modLine.line)
		end
	end)
end)
