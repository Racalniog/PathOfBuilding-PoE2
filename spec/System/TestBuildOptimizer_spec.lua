describe("BuildOptimizer", function()
	local optimizer
	-- The 1.0.0 tree (#2699) became latestTreeVersion; these specs predate it and reference
	-- 0_5 node IDs/skills (e.g. the Acidic Concoction node, renamed "Brew Concoction" in 1_0).
	-- Pin to 0_5 until the specs are rebased on 1_0 data (needs the 1.0 client skill data).
	-- NOTE: must write _G.latestTreeVersion, not the bare global: busted loads specs in a
	-- sandboxed env where bare writes shadow _G, while app chunks (LoadModule/loadfile)
	-- read the real _G. (Verified by probe: a bare pin left _G at "1_0" and TreeTab:48
	-- still built a 1_0 spec; _G.latestTreeVersion reaches it.)
	local origTreeVersion = rawget(_G, "latestTreeVersion")

	before_each(function()
		_G.latestTreeVersion = "0_5"
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
	end)

	after_each(function()
		_G.latestTreeVersion = origTreeVersion
	end)

	local function score()
		local output = build.calcsTab.mainOutput
		return (output.CombinedDPS or 0) + (output.Minion and output.Minion.CombinedDPS or 0)
	end

	-- Small search space so the test stays fast
	local quickOptions = {
		rounds = 1,
		points = 8,
		ascendancyPoints = 2,
		maxSupports = 2,
		supportStarts = 1,
		baseCandidates = 1,
		weaponCombos = 1,
		treeVerify = 3,
		treeRefineFails = 1,
		runes = false,
		auxSkills = false,
		flasks = false,
		uniquePairAnchors = 1,
		weaponSets = false,
		treeWidth = 1,
	}

	it("leaves out legacy and unobtainable uniques unless asked to include them", function()
		local legacy = { legacyUniques = true }
		local function variants(source, withLegacy)
			return optimizer.UniqueVariants(source, withLegacy and legacy or { })
		end
		assert.are.same({ false }, variants({ }, false))
		assert.are.same({ }, variants({ source = "No longer obtainable" }, false))
		assert.are.same({ false }, variants({ source = "No longer obtainable" }, true))
		local changed = { variantList = { "Pre 0.1.1", "Pre 0.4.0", "Current" }, variant = 3 }
		assert.are.same({ 3 }, variants(changed, false))
		assert.are.same({ 3, 1, 2 }, variants(changed, true))
		-- A legacy or test variant selected by default falls back to the newest current one
		assert.are.same({ 2 }, variants({ variantList = { "Fire (Pre 0.2.1 )", "Fire", "0.2.0" }, variant = 3 }, false))
		assert.are.same({ 1 }, variants({ variantList = { "Zealot's Oath", "Everything (QoL Test Variant)" }, variant = 2 }, true))
		-- Real alternatives are not legacy; they are all tried only on request
		local alternatives = { variantList = { "Pre 0.3.0", "Helmet", "Gloves", "Everything (QoL Test Variant)" }, variant = 2 }
		assert.are.same({ 2 }, variants(alternatives, false))
		assert.are.same({ 2, 3 }, optimizer.UniqueVariants(alternatives, { uniqueVariants = true }))
		assert.are.same({ 2, 1, 3 }, optimizer.UniqueVariants(alternatives, { uniqueVariants = true, legacyUniques = true }))
		-- A unique with several choices at once keeps its selection
		alternatives.hasAltVariant = true
		assert.are.same({ 2 }, optimizer.UniqueVariants(alternatives, { uniqueVariants = true }))

		-- None of the database's uniques comes out as a legacy version or the test variant by default
		for _, source in pairs(main.uniqueDB.list) do
			for _, variant in ipairs(variants(source, false)) do
				local name = variant and source.variantList[variant] or ""
				assert.is_falsy(name:match("^Pre ") or name:match("%(Pre ") or name:match("^%d+%.%d+") or name:find("Test Variant", 1, true))
			end
		end
		assert.are.same({ }, variants(main.uniqueDB.list["Infernoclasp, Plate Belt"], false))
	end)

	it("rejects unknown classes, ascendancies and skills", function()
		local ok, errMsg = optimizer.SetupCharacter(build, { class = "Bard", skill = "Spark" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg:match("Unknown class"))

		ok, errMsg = optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Deadeye", skill = "Spark" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg:match("Unknown ascendancy"))

		ok, errMsg = optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Not A Real Skill Gem" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg)
	end)

	it("sets up class, ascendancy, level and main skill", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark", level = 90 }))
		assert.are.equals("Sorceress", build.spec.curClassName)
		assert.are.equals("Stormweaver", build.spec.curAscendClassName)
		assert.are.equals(90, build.characterLevel)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		assert.are.equals("Spark", group.gemList[1].nameSpec)
		assert.is_true(score() > 0)
	end)

	it("improves a spell build within its budgets", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local before = score()
		local result, errMsg = optimizer.Optimize(build, quickOptions)
		assert.is_nil(errMsg)
		assert.is_true(result.score > before)
		assert.are.equals(0, result.errors)
		-- The reported score is what the build actually calculates to
		assert.is_true(math.abs(result.score - score()) <= result.score * 1e-6)

		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		assert.is_true(#group.gemList - 1 <= quickOptions.maxSupports)
		assert.is_true(#group.gemList > 1)
		local used, ascUsed = build.spec:CountAllocNodes()
		assert.is_true(used > 0 and used <= quickOptions.points)
		assert.is_true(ascUsed <= quickOptions.ascendancyPoints)
		assert.is_truthy(build.itemsTab.items[build.itemsTab.slots["Weapon 1"].selItemId])
		-- Jewels are only left in sockets that are allocated
		for nodeId, slot in pairs(build.itemsTab.sockets) do
			if slot.selItemId ~= 0 then
				assert.is_true(build.spec.nodes[nodeId].alloc)
			end
		end
	end)

	it("refreshes mainOutput so the report matches the build it scored", function()
		-- Optimize's callers (OptimizerSubScript.finish / OptimizeBuild.save) read
		-- calcsTab.mainOutput right after Optimize returns, for Describe + SaveDB. The
		-- reprofix probe showed this can lag the winner the search scored on a DoT build
		-- (Combined under-reported ~6% while EHP matched), so Optimize recomputes before
		-- returning. Two guards, because a fast hit-based build never goes stale on its own:
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local options = copyTable(quickOptions)
		options.restarts = 2
		options.survivability = 0.5
		local result = optimizer.Optimize(build, options)
		assert.is_truthy(result)

		-- Invariant: the returned score is what mainOutput computes to right now --
		-- score = CombinedDPS^0.5 * TotalEHP^0.5. A stale mainOutput breaks this identity.
		local output = build.calcsTab.mainOutput
		local expected = score() ^ 0.5 * output.TotalEHP ^ 0.5
		assert.is_true(math.abs(result.score - expected) <= expected * 1e-6)

		-- Mechanism (deterministic): RefreshMainOutput -- the exact function Optimize calls --
		-- must rebuild a stale mainOutput. Corrupt the cached value with a sentinel; if the
		-- refresh ever regresses to a no-op the sentinel survives and this fails.
		local truth = output.CombinedDPS
		assert.is_true(truth > 0)
		output.CombinedDPS = truth * 100
		optimizer.RefreshMainOutput(build)
		local refreshed = build.calcsTab.mainOutput
		assert.is_true(math.abs(refreshed.CombinedDPS - truth * 100) > truth * 100 * 1e-6)
		assert.is_true(math.abs(refreshed.CombinedDPS - truth) <= truth * 1e-6)
	end)

	it("finds a weapon for an attack skill and never gets worse when uniques are allowed", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow" }))
		assert.are.equals(0, score())
		local rares = optimizer.Optimize(build, quickOptions)
		assert.is_true(rares.score > 0)
		assert.are.equals("Bow", build.itemsTab.items[build.itemsTab.slots["Weapon 1"].selItemId].base.type)
		for _, item in pairs(build.itemsTab.items) do
			assert.are_not.equals("UNIQUE", item.rarity)
		end

		local options = copyTable(quickOptions)
		options.allowUniques = true
		local uniques = optimizer.Optimize(build, options)
		assert.is_true(uniques.score >= rares.score)
	end)

	it("crafts base implicits onto rare gear so belts grant charm slots", function()
		-- makeRare used to build the item from raw text only, which carries no implicit lines: a rare-only
		-- belt had charmLimit 0 and charms never came online (Item.lua sums the parsed CharmLimit mods
		-- into item.charmLimit, and CalcSetup only grants the slots when the implicit parsed).
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local result = optimizer.Optimize(build, quickOptions)
		assert.is_truthy(result)
		local belt = build.itemsTab.items[build.itemsTab.slots["Belt"].selItemId]
		assert.is_truthy(belt)
		assert.are.equals("Belt", belt.base.type)
		local charmLine
		for _, modLine in ipairs(belt.implicitModLines or { }) do
			if modLine.line:find("Charm Slot") then
				charmLine = modLine
			end
		end
		assert.is_truthy(charmLine)
		assert.is_true(belt.charmLimit >= 1)
		assert.is_true(build.calcsTab.mainOutput.CharmLimit >= 1)
		-- Rings and amulets carry their base implicits too
		for _, slotName in ipairs({ "Amulet", "Ring 1" }) do
			local item = build.itemsTab.items[build.itemsTab.slots[slotName].selItemId]
			assert.is_truthy(item)
			assert.is_true(#(item.implicitModLines or { }) > 0, slotName .. " has no implicit lines")
		end
		-- The implicits are rolled like crafted affixes; a minimum roll still grants the slot
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local options = copyTable(quickOptions)
		options.affixRoll = 0
		optimizer.Optimize(build, options)
		local belt0 = build.itemsTab.items[build.itemsTab.slots["Belt"].selItemId]
		assert.is_truthy(belt0)
		assert.is_true(belt0.charmLimit >= 1)
		assert.is_true(build.calcsTab.mainOutput.CharmLimit >= 1)
	end)

	it("does not fully craft unusable weapon bases for weapon-restricted skills", function()
		-- rankBases kept every base tied with the TAIL of the result list; once the usable weapon types
		-- ran out, the remaining zero-score types were all "tied" (0 == 0) and fully crafted.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow" }))
		local one = optimizer.Optimize(build, quickOptions)
		assert.is_true(one.score > 0)
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow" }))
		local options = copyTable(quickOptions)
		options.baseCandidates = 3
		local three = optimizer.Optimize(build, options)
		assert.is_true(three.score > 0)
		assert.are.equals("Bow", build.itemsTab.items[build.itemsTab.slots["Weapon 1"].selItemId].base.type)
		-- One extra candidate may only add bases that are actually usable: pre-fix this ratio was ~1.54
		-- for Lightning Arrow (every unusable weapon type fully crafted). Inc 5.1 raised the floor a
		-- little: the weapon picks now add the crit/rate/implicit category bases on top (bounded by
		-- max(baseCandidates, 4)) and craftAffixes swap-polishes every crafted item, so bc=1 already
		-- raises the bc=1/bc=3 eval ratio to ~1.20 (measured). The guard still catches the unusable-type blow-up.
		assert.is_true(three.evals <= one.evals * 1.3)
	end)

	it("crafts affixes no higher tier than the character's level allows", function()
		-- affixCandidates only checked the item level, so a level-40 build could craft a tier whose
		-- m_floor(mod.level * 0.8) requirement the character has not reached (pre-fix maxReqLevel 65).
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark", level = 40 }))
		local options = copyTable(quickOptions)
		assert.is_truthy(optimizer.Optimize(build, options))
		assert.are.equals(40, build.characterLevel)
		for _, item in pairs(build.itemsTab.items) do
			if item and item.requirements then
				assert.is_true((item.requirements.level or 0) <= 40, "crafted item requires level " .. tostring(item.requirements.level))
			end
		end
	end)

	it("does not stack augments past their shared limit across equipped items", function()
		-- optimizeRunes counted copies of a rune only within the item being socketed AND only across armour:
		-- equippedAugmentCounts scanned no weapon slots, so the same limit-1 augment (the AldursLegacyLimit1
		-- soul cores) stacked across a weapon and a piece of armour. With weapons now scanned (the active weapon
		-- set, matching CalcSetup), at most one AldursLegacyLimit1 augment is socketed and CalcSetup raises no
		-- augmentLimitWarning. (Pre-fix this stacked two and fired the warning — see review fix #4.)
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", ascendancy = "Titan", skill = "Hammer of the Gods" }))
		local options = copyTable(quickOptions)
		options.runes = true
		assert.is_truthy(optimizer.Optimize(build, options))
		local aldurs = 0
		for _, item in pairs(build.itemsTab.items) do
			for _, runeName in ipairs(item.runes or { }) do
				if runeName ~= "None" then
					local dbAugment = build.data.itemMods.Runes[runeName] or { }
					local _, dbMod = next(dbAugment)
					if dbMod and dbMod.limitId == "AldursLegacyLimit1" then
						aldurs = aldurs + 1
					end
				end
			end
		end
		assert.are.equals(1, aldurs)
		-- CalcSetup must not have flagged the limit on the final equipped items
		local warnings = build.calcsTab.mainEnv and build.calcsTab.mainEnv.itemWarnings
		assert.is_nil(warnings and warnings.augmentLimitWarning)
	end)

	it("adds supporting skills without overspending Spirit, and at most one mark", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow" }))
		local options = copyTable(quickOptions)
		options.auxSkills = true
		options.flasks = true
		local plain = optimizer.Optimize(build, quickOptions)
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > plain.score)
		assert.is_true((build.calcsTab.mainOutput.SpiritUnreserved or 0) >= 0)
		local marks, others = 0, 0
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if index ~= build.mainSocketGroup and not group.source then
				others = others + 1
				if group.gemList[1].gemData.tags.mark then
					marks = marks + 1
				end
			end
		end
		assert.is_true(others > 0 and others < 9)
		assert.is_true(marks <= 1)
		-- The main skill is still the one being measured
		assert.are.equals("Lightning Arrow", build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1].nameSpec)
	end)

	it("sockets a remnant buff gem as an aux skill when recovery counts towards the score", function()
		-- D-014 increment 6: remnant gems are neither supports nor global-effect buffs, so they only
		-- reach the aux pass through the isRecoveryBuff branch of the auxCandidates gate.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", ascendancy = "Titan", skill = "Hammer of the Gods" }))
		local options = copyTable(quickOptions)
		options.auxSkills = true
		options.approximations = true
		-- D-070b parses the 1.0 "Surpassing chance for slam skills ... aftershock" wording into
		-- AftershockChance, raising this slam build's damage and its damage-aux rival's score. Weight recovery
		-- heavily (and widen the horizon) so the remnant's recovery still decides the aux slot: the damage
		-- rival is capped at (1 - survivability) of the score no matter how far the aftershock boost scales it.
		options.survivability = 0.9
		options.recoveryHorizon = 20
		local result, errMsg = optimizer.Optimize(build, options)
		assert.is_nil(errMsg)
		assert.are.equals(0, result.errors)
		local found = false
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if index ~= build.mainSocketGroup and not group.source and group.gemList[1].nameSpec == "Remnants of Kalguur" then
				found = true
			end
		end
		assert.is_true(found, "Remnants of Kalguur was not socketed as an aux skill")
	end)

	it("scores a minion skill by the number of minions the Spirit pays for", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Witch", ascendancy = "Lich", skill = "Skeletal Sniper" }))
		local result = optimizer.Optimize(build, quickOptions)
		local gemInstance = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
		local output = build.calcsTab.mainOutput
		assert.is_true(gemInstance.count > 1)
		assert.is_true((output.SpiritUnreserved or 0) >= 0)
		assert.is_true(math.abs(result.score - output.Minion.CombinedDPS * gemInstance.count) <= result.score * 1e-6)
	end)

	it("keeps the point budget when the second weapon set is used, and builds trees of different widths", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local options = copyTable(quickOptions)
		options.auxSkills = true
		options.weaponSets = true
		options.treeWidth = 2
		options.points = 30
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local used, _, _, _, set1Used, set2Used = build.spec:CountAllocNodes()
		assert.is_true(used - math.min(set1Used, set2Used) <= options.points)
		assert.is_true(set2Used <= 24)
		assert.is_truthy(optimizer.ConfigReport(build, options):match("== Configuration =="))
		assert.is_truthy(optimizer.CoverageReport(build):match("Unique items"))
		assert.is_truthy(optimizer.BlindSpotReport(build, options):match("== Strong options the engine could not fully evaluate =="))
	end)

	it("prices a passive's exact budget cost, including a weapon-set branch promotion", function()
		-- D-051/2.1: #node.path is not the budget cost -- a normal allocation through a weapon-set branch promotes that
		-- branch (GetEffectiveAllocationPath) and costs more than the stored path length. effectivePathAndBudgetCost
		-- returns the exact delta in `used - min(set1Used, set2Used)`, which is what the allocation guard must compare
		-- against the remaining points (otherwise the point budget overflows).
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local options = copyTable(quickOptions)
		options.auxSkills = true
		options.weaponSets = true
		options.treeWidth = 2
		options.points = 30
		optimizer.Optimize(build, options)
		local spec = build.spec
		local function usedMinusMin()
			local used, _, _, _, s1, s2 = spec:CountAllocNodes()
			return used - math.min(s1 or 0, s2 or 0)
		end
		local checked = 0
		for _, node in pairs(spec.nodes) do
			if not node.alloc and not node.ascendancyName and node.path and #node.path > 0 and node.type ~= "Socket" and checked < 5 then
				local _, predicted = optimizer.EffectivePathAndBudgetCost(spec, node)
				local before = usedMinusMin()
				local ok = pcall(function() spec:AllocNode(node) end)
				if ok then
					assert.are.equals(predicted, usedMinusMin() - before)
					checked = checked + 1
				end
			end
		end
		assert.is_true(checked > 0)
	end)

	it("weighs survivability into the score and switches on approximations", function()
		local setup = { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }
		assert.is_true(optimizer.SetupCharacter(build, setup))
		-- Resistances below the cap cost effective hit pool, so the blend has a reason to cap them:
		-- without the endgame penalty (-60% by default) they are higher, and so is the EHP
		local penalised = build.calcsTab.mainOutput.TotalEHP
		local penalty = build.configTab.input.resistancePenalty
		build.configTab.input.resistancePenalty = 0
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.is_true(build.calcsTab.mainOutput.TotalEHP > penalised)
		build.configTab.input.resistancePenalty = penalty
		build.configTab:BuildModList()

		optimizer.Optimize(build, quickOptions)
		local damageOnlyEHP = build.calcsTab.mainOutput.TotalEHP
		assert.is_nil(build.configTab.input.useApproximations)

		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, setup))
		local options = copyTable(quickOptions)
		options.survivability = 0.5
		options.approximations = true
		local result = optimizer.Optimize(build, options)
		local output = build.calcsTab.mainOutput
		assert.is_true(output.TotalEHP > damageOnlyEHP)
		local expected = score() ^ 0.5 * output.TotalEHP ^ 0.5
		assert.is_true(math.abs(result.score - expected) <= expected * 1e-6)
		assert.is_true(build.configTab.input.useApproximations)
		assert.are.equals(1, build.configTab.input.approxKillsPerSecond)
		assert.is_truthy(optimizer.ConfigReport(build, options):match("Approximations: on, 1 kills per second"))
		assert.is_truthy(optimizer.Describe(build):match("== Survivability ==\nSurvivability score %(effective hit pool%): %d+"))
	end)

	it("counts recovery over the horizon into the survivability score, and not at all at 0", function()
		local function run(horizon)
			newBuild()
			assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
			local options = copyTable(quickOptions)
			options.survivability = 0.5
			options.approximations = true
			options.flasks = true
			options.recoveryHorizon = horizon
			return optimizer.Optimize(build, options), build.calcsTab.mainOutput, options
		end
		local plain, plainOutput = run(nil)
		-- A horizon of 0 is the hit pool alone, bit for bit
		local zero = run(0)
		assert.are.equals(plain.score, zero.score)
		assert.are.equals(math.min(plainOutput.TotalEHP, 1e12), (optimizer.Survivability(plainOutput, 0)))

		local result, output, options = run(4)
		-- score = damage ^ (1 - w) * (EHP x (1 + x / (1 + |x|))) ^ w, x = recovery per second x horizon / pool, from the final build's own outputs
		local env = build.calcsTab.mainEnv
		local rate = (output.ComprehensiveNetLifeRegen or ((output.NetLifeRegen or output.LifeRegenRecovery or 0) + (output.LifeRecoupRecoveryAvg or 0) - (output.LifeLossLostAvg or 0)))
			+ (output.ComprehensiveNetEnergyShieldRegen or ((output.NetEnergyShieldRegen or output.EnergyShieldRegenRecovery or 0) + (output.EnergyShieldRecoupRecoveryAvg or 0)))
			+ (output.LifeLeechRate or 0) + (output.LifeOnHitRate or 0) + (output.EnergyShieldLeechRate or 0) + (output.EnergyShieldOnHitRate or 0)
		-- ... without the flasks, which the engine counts as a permanent rate (at the configured
		-- uptime share; this test leaves the share at its 0 default). Runic ward regen is a
		-- deterministic output and counts ungated; the other approximation-gated shares (ES
		-- recharge uptime) also default to 0 here, so they add nothing to re-derive.
		+ (output.WardRegenRecovery or 0)
		local flaskNames = { }
		for item in pairs(env.flasks) do
			flaskNames[item.name] = true
		end
		for resource, mod in pairs({ Life = output.LifeRecoveryRateMod, EnergyShield = output.EnergyShieldRecoveryRateMod }) do
			for _, entry in ipairs(env.player.modDB:Tabulate("BASE", nil, resource .. "Recovery")) do
				if flaskNames[entry.mod.source] then
					rate = rate - entry.value * mod
				end
			end
		end
		local pool = output.LifeRecoverable + output.EnergyShieldRecoveryCap + (output.Ward or 0)
		local x = rate * 4 / pool
		local survivability = output.TotalEHP * (1 + x / (1 + math.abs(x)))
		local expected = score() ^ 0.5 * survivability ^ 0.5
		assert.is_true(math.abs(result.score - expected) <= expected * 1e-6)
		assert.is_true(math.abs(survivability - (optimizer.Survivability(output, 4, env))) <= survivability * 1e-6)

		-- Recovery saturates below doubling the hit pool, whatever the pool: a huge rate on a tiny pool is no exploit,
		-- a small one counts about linearly, and net degeneration lowers it symmetrically
		local function factor(rate, pool)
			return optimizer.Survivability({ TotalEHP = 1e6, LifeRecoverable = pool, EnergyShieldRecoveryCap = 0, LifeRegenRecovery = rate }, 4) / 1e6
		end
		assert.is_true(factor(1000, 1) > 1.99 and factor(1000, 1) < 2)
		assert.is_true(factor(1000, 1) < factor(2000, 1))
		assert.is_true(math.abs(factor(1, 4000) - 1.001) < 1e-4)
		assert.is_true(math.abs(factor(-1000, 1) - 0.001) < 1e-3 and factor(-1000, 1) > 0)
		-- A flask's recovery is left out of the rate; other sources stay
		-- The mock implements the modDB interface recoveryRate uses: Sum (channel reads), Tabulate
	-- (the flask recovery entries) and Flag (the UseApproximations gate; false = approximations off)
	local fakeEnv = { flasks = { [{ name = "Flask" }] = true }, player = { modDB = { Sum = function() return 0 end, Flag = function() return false end, Tabulate = function(_, _, _, name)
			return name == "LifeRecovery" and { { value = 100, mod = { source = "Flask" } }, { value = 5, mod = { source = "Other" } } } or { }
		end } } }
		local _, flaskRate = optimizer.Survivability({ TotalEHP = 100, LifeRecoverable = 1000, EnergyShieldRecoveryCap = 0, LifeRegenRecovery = 130, LifeRecoveryRateMod = 1 }, 10, fakeEnv)
		assert.are.equals(30, flaskRate)
		-- Recovery is worth searching for: the build ends with more of it than the one that ignored it
		assert.is_true(rate > select(2, optimizer.Survivability(plainOutput, 1)))
		local text = optimizer.Describe(build, options)
		assert.is_truthy(text:match("Recovery: [%d%.%-]+ per second"))
		assert.is_truthy(text:match("Survivability with 4 seconds of recovery: %d+"))
		assert.is_truthy(optimizer.ConfigReport(build, options):match("Recovery in the survivability score: on, 4 seconds"))
	end)

	it("breaks the tie between endless hit pools by the smallest hit the build survives", function()
		-- A finite pool below the cap is untouched
		assert.are.equals(5e4, optimizer.Survivability({ TotalEHP = 5e4 }, 0))
		-- An endless pool is capped above every finite one, and two endless builds rank by their WEAKEST finite hit
		-- (the hit that kills them first), not the biggest -- D-048/1.5: m_max rewarded stacking one resistance while
		-- leaving another type one hit away from death
		local small = optimizer.Survivability({ TotalEHP = 1e20, PhysicalMaximumHitTaken = 1000, FireMaximumHitTaken = 500 }, 0)
		local big = optimizer.Survivability({ TotalEHP = 1e30, PhysicalMaximumHitTaken = 9000, FireMaximumHitTaken = 26000 }, 0)
		assert.is_true(small > 1e12 and big > small)
		assert.are.equals(1e12 * (1 + 500 / 1e4), small)
		assert.are.equals(1e12 * (1 + 9000 / 1e4), big)
		-- The spread between two endless builds stays far above the comparison epsilon (1e-6), so better() can tell them apart
		assert.is_true(big - small > 1e12 * 1e-6)
		-- A non-finite hit (Chaos Inoculation makes ChaosMaximumHitTaken math.huge) is skipped, not taken as the weakest
		-- link: m_max would turn ehp into math.huge and scoreOutput into 0
		local ci = optimizer.Survivability({ TotalEHP = 1e20, PhysicalMaximumHitTaken = 5000, FireMaximumHitTaken = 3000, ChaosMaximumHitTaken = math.huge }, 0)
		assert.is_true(ci > 1e12 and ci < math.huge)
		assert.are.equals(1e12 * (1 + 3000 / 1e4), ci)
		-- An endless pool without any maximum hit taken still outranks a finite one
		assert.are.equals(1e12, optimizer.Survivability({ TotalEHP = 1e20 }, 0))
	end)

	it("does not slash survivability under Zealot's Oath with a Life Flask active", function()
		-- Zealot's Oath turns Life recovery into Energy Shield recovery: the engine zeroes LifeRegenRecovery, so the
		-- Life Flask's LifeRecovery must not be subtracted from the (zeroed) Life pool -- that produced a large negative
		-- recovery rate and slashed survivability. D-048/1.5: skip the subtraction when Zealot's Oath is on and Life
		-- regen is not already covered by on-kill recovery.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", skill = "Molten Crash" }))
		local options = copyTable(quickOptions)
		options.flasks = true
		optimizer.Optimize(build, options)
		local env = build.calcsTab.mainEnv
		local output = build.calcsTab.mainOutput
		local modDB = env.player.modDB
		-- a Life Flask with a 100/s LifeRecovery mod, registered as an active flask
		local flask = { name = "Test Life Flask", base = { subType = "Life" }, flaskData = { duration = 5, chargesUsed = 10 } }
		env.flasks[flask] = true
		modDB:AddMod(modLib.createMod("LifeRecovery", "BASE", 100, "Test Life Flask"))
		-- the engine's behaviour under Zealot's Oath: LifeRegenRecovery is zeroed
		output.LifeRegenRecovery = 0
		output.ComprehensiveNetLifeRegen = nil
		output.NetLifeRegen = nil
		-- without Zealot's Oath the flask's recovery is subtracted from the (zeroed) Life pool: negative
		local noOath = optimizer.RecoveryRate(output, env)
		assert.is_true(noOath < 0)
		-- with Zealot's Oath the subtraction is skipped, so the rate is not pushed negative by the flask
		modDB:AddMod(modLib.createMod("ZealotsOath", "FLAG", 1, "test"))
		local withOath = optimizer.RecoveryRate(output, env)
		assert.is_true(withOath > noOath)
	end)

	it("restarts the search from the starting build and keeps the best result", function()
		local setup = { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }
		local function run(options)
			newBuild()
			assert.is_true(optimizer.SetupCharacter(build, setup))
			local result = optimizer.Optimize(build, options)
			return result, score()
		end
		local single = run(quickOptions)
		local options = copyTable(quickOptions)
		options.restarts = 1
		assert.are.equals(single.score, run(options).score)
		-- more restarts never end lower, and the build that ends up open is the one that was kept
		options.restarts = 3
		local multi, multiScore = run(options)
		assert.is_true(multi.score >= single.score)
		assert.is_true(multi.evals > single.evals)
		assert.is_true(math.abs(multi.score - multiScore) <= multi.score * 1e-6)
	end)

	it("undoes a round that makes the build worse", function()
		local setup = { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }
		local function run(rounds)
			newBuild()
			assert.is_true(optimizer.SetupCharacter(build, setup))
			local options = copyTable(quickOptions)
			options.rounds = rounds
			-- From the second round on, everything scores half: that round can only look worse
			local factor, undone = 1, false
			options.metric = function(output) return (output.CombinedDPS or 0) * factor end
			options.log = function(text)
				factor = text:match("^%[round 2%]") and 0.5 or factor
				undone = undone or text:match("^Last round made the build worse") ~= nil
			end
			return optimizer.Optimize(build, options), undone, factor
		end
		local first = run(1)
		local both, undone, factor = run(2)
		assert.is_true(undone)
		assert.is_true(math.abs(both.score - first.score * factor) <= first.score * 1e-6)
		assert.is_true(math.abs(build.calcsTab.mainOutput.CombinedDPS - first.score) <= first.score * 1e-6)
	end)

	it("survives a save and reload with the same result", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Monk", ascendancy = "Invoker", skill = "Ice Strike" }))
		local result = optimizer.Optimize(build, quickOptions)
		local xmlText = build:SaveDB("Optimizer Test")
		loadBuildFromXML(xmlText, "Optimizer Test")
		assert.is_true(math.abs(result.score - score()) <= result.score * 1e-6)
	end)

	it("keeps a worker tree's attribute choices when re-evaluating it in the parent", function()
		-- D-052/2.2: RestoreUndoState wipes hashOverrides, so a worker's tree used to come back with its attribute
		-- nodes unswitched (0 stats) and the parent scored a broken tree, falsely rejecting the worker's win. The worker
		-- now reports its attribute assignments (RunTreeVariant's 3rd return) and the parent re-applies them.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", ascendancy = "Titan", skill = "Hammer of the Gods" }))
		local options = copyTable(quickOptions)
		options.points = 20
		options.treeWidth = 2
		optimizer.Optimize(build, options)
		-- every allocated attribute node maps to a valid option index (1..#options), recovered from hashOverrides
		local attrs = optimizer.AttributeAssignments(build.spec)
		local checked = 0
		for id, index in pairs(attrs) do
			local treeNode = build.spec.tree.nodes[id]
			assert.is_truthy(treeNode)
			assert.is_true(treeNode.isAttribute)
			assert.is_true(index >= 1 and index <= #treeNode.options)
			checked = checked + 1
		end
		-- the optimizer allocates attribute nodes on this build, so the map is not empty
		assert.is_true(checked > 0)
		-- RunTreeVariant returns (score, nodeIds, attributeAssignments) -- the worker contract the parent relies on
		local _, _, workerAttrs = optimizer.RunTreeVariant(build, options, 1.0)
		assert.is_table(workerAttrs)
	end)

	it("collects the passives inside an equipped radius jewel's radius", function()
		-- D-053/2.3: single-node gains are cached by modKey, and a radius jewel (Time-Lost) adds extra mods to the small
		-- passives in its radius -- so radiusAffectedNodes must report those node ids so they get their own cache bucket.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		-- find an allocated-able jewel socket node and socket a Time-Lost jewel in it
		local socketNodeId, socketNode
		for nodeId, node in pairs(build.spec.nodes) do
			if node.isJewelSocket and node.name == "Jewel Socket" then
				socketNodeId, socketNode = nodeId, node
				break
			end
		end
		assert.is_truthy(socketNode)
		build.spec:AllocNode(socketNode)
		local jewel = new("Item"):Item([[
Rarity: RARE
Test Mind
Time-Lost Sapphire
--------
Radius: Large
--------
Item Level: 80
--------
+10 to Intelligence
]])
		build.itemsTab:AddItem(jewel, true)
		build.spec.jewels[socketNodeId] = jewel.id
		if build.itemsTab.sockets[socketNodeId] then
			build.itemsTab.sockets[socketNodeId]:SetSelItemId(jewel.id)
		end
		build.buildFlag = true
		-- the affected set matches the socket node's nodesInRadius for the jewel's radius index
		local affected = optimizer.RadiusAffectedNodes(build.spec)
		local inRadius = build.spec.nodes[socketNodeId].nodesInRadius[jewel.jewelRadiusIndex] or { }
		local expected = 0
		for nodeId in pairs(inRadius) do
			expected = expected + 1
			assert.is_true(affected[nodeId])
		end
		assert.is_true(expected > 0)
	end)

	it("repairs aux-gem attribute requirements against the engine's computed shortfall", function()
		-- D-054/3.1: repairGemRequirements now judges feasibility by the engine's computed shortfall
		-- (sum max(0, ReqAttr - Attr) from calcOutput), not a gem's raw reqStr/reqDex/reqInt -- so the cumulative
		-- "+5 per Support Gem" requirement and reqMultGem/Jarngreipr/Gemling are all honoured. After a full Optimize
		-- the build is already repaired, so a second repair call is a no-op (idempotent) and the gem-driven
		-- shortfall is closed.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		local options = copyTable(quickOptions)
		options.points = 30
		options.auxSkills = true
		optimizer.Optimize(build, options)
		-- build a context for the repaired build and confirm repairGemRequirements has nothing left to do
		local ctx = optimizer.NewContext(build, options)
		local changed = optimizer.RepairGemRequirements(ctx)
		assert.is_false(changed)
		-- the aux gems' attribute requirements are met (Str/Dex/Int each >= their required amount). The main skill's own gem
		-- is not the repair's to touch: its 1.0 level-20 requirement (Spark: Int 157) can exceed what 30 points reach
		local output, env = optimizer.CalcOutput(ctx)
		local main = build.skillsTab.socketGroupList[build.mainSocketGroup]
		local checked = 0
		for _, reqSource in ipairs(env.requirementsTableGems or { }) do
			local isMain = false
			for _, gem in ipairs(main.gemList) do
				isMain = isMain or reqSource.sourceGem == gem
			end
			if reqSource.source == "Gem" and not isMain then
				checked = checked + 1
				for _, attr in ipairs({ "Str", "Dex", "Int" }) do
					assert.is_true((reqSource[attr] or 0) <= (output[attr] or 0) + 1e-9, tostring(reqSource.sourceGem and reqSource.sourceGem.nameSpec) .. " " .. attr)
				end
			end
		end
		assert.is_true(checked > 0)
	end)

	it("repairs two aux gems tied at the same unmet attribute requirement (review fix #9)", function()
		-- D-062/#9: the engine's aggregate ReqInt is a running MAX across every source, so two level-20 Int
		-- aux gems that require the same Int cannot be broken apart by the aggregate shortfall alone --
		-- lowering either one leaves the other still holding the max, so the shortfall never drops and the
		-- old aggregate-driven repair reverted both, leaving the build unrepairable. repairGemRequirements
		-- now judges each gem by its OWN requirement (gemUnmet), so a tied pair is lowered until both fit.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", ascendancy = "Titan", skill = "Hammer of the Gods", level = 100 }))
		local function addAuxGem(gemName)
			local gemData
			for _, data in pairs(build.data.gems) do
				if data.name == gemName then
					gemData = data
					break
				end
			end
			assert.is_true(gemData ~= nil, gemName .. " gem data not found")
			local group = { label = "", enabled = true, gemList = { {
				level = gemData.naturalMaxLevel,
				quality = 0,
				count = 1,
				enabled = true,
				enableGlobal1 = true,
				enableGlobal2 = true,
				gemId = gemData.id,
				nameSpec = gemData.name,
				skillId = gemData.grantedEffectId,
				gemData = gemData,
			} } }
			local groups = build.skillsTab.socketGroupList
			groups[#groups + 1] = group
			build.skillsTab:ProcessSocketGroup(group)
		end
		addAuxGem("Despair")
		addAuxGem("Enfeeble")
		local ctx = optimizer.NewContext(build, copyTable(quickOptions))
		-- premise: both level-20 gems require the same Int, above the Titan's (Str-based) Int
		local output = optimizer.CalcOutput(ctx)
		assert.is_true((output.ReqInt or 0) > (output.Int or 0), "premise: the tied Int requirement should be unmet")
		local changed = optimizer.RepairGemRequirements(ctx)
		assert.is_true(changed, "repair should lower the tied gems")
		output = optimizer.CalcOutput(ctx)
		assert.is_true((output.ReqInt or 0) <= (output.Int or 0) + 1e-9, "ReqInt should be met after repair")
	end)
	it("seeds the search with a saved build, and refuses one that doesn't match", function()
		local setup = { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }
		assert.is_true(optimizer.SetupCharacter(build, setup))
		local first = optimizer.Optimize(build, quickOptions)
		local xmlText = build:SaveDB("Optimizer Seed")
		-- the seed comes back as it was saved, and a search from it never ends lower
		newBuild()
		assert.is_true(optimizer.SeedBuild(build, xmlText, setup))
		assert.is_true(math.abs(score() - first.score) <= first.score * 1e-6)
		local again = optimizer.Optimize(build, quickOptions)
		assert.is_true(again.score >= first.score * (1 - 1e-6))
		for _, wrong in ipairs({ { class = "Monk", skill = "Spark" }, { class = "Sorceress", ascendancy = "Chronomancer", skill = "Spark" }, { class = "Sorceress", skill = "Ice Strike" } }) do
			newBuild()
			local ok, errMsg = optimizer.SeedBuild(build, xmlText, wrong)
			assert.is_nil(ok)
			assert.is_truthy(errMsg:match("^The seed build"))
		end
	end)

	it("builds around a skill that a unique item grants, and keeps that item", function()
		-- not a gem: only Fury of the King grants it
		local ok, pin = optimizer.SetupCharacter(build, { class = "Warrior", skill = "Molten Crash" })
		assert.is_true(ok)
		assert.are.equals("Weapon 1", pin.slotName)
		assert.are.equals("Fury of the King", pin.itemName)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		assert.are.equals("Molten Crash", group.gemList[1].nameSpec)
		assert.is_truthy(group.sourceItem)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.allowUniques = false -- rares only still keeps the item that grants the skill
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local slot = build.itemsTab.slots["Weapon 1"]
		assert.are.equals("Fury of the King", build.itemsTab.items[slot.selItemId].title)
		assert.are.equals("Molten Crash", build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1].nameSpec)
	end)

	it("builds around a skill that a passive node grants, and keeps the node", function()
		-- Pathfinder's node; the class has no ascendancy yet, the skill's node selects it
		local ok, pin = optimizer.SetupCharacter(build, { class = "Ranger", skill = "Acidic Concoction", skillSource = "tree" })
		assert.is_true(ok)
		assert.is_truthy(pin.nodeId)
		assert.are.equals("Pathfinder", build.spec.curAscendClassName)
		local options = copyTable(quickOptions)
		options.pin = pin
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		assert.is_true(build.spec.nodes[pin.nodeId].alloc)
		assert.are.equals("Acidic Concoction", build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1].nameSpec)
		-- an ascendancy that was asked for for another one: refused
		newBuild()
		local refused, errMsg = optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Acidic Concoction", skillSource = "tree" })
		assert.is_nil(refused)
		assert.is_truthy(errMsg:match("can be allocated for this class and ascendancy"))
	end)

	it("says what it can't build around", function()
		local ok, errMsg = optimizer.SetupCharacter(build, { class = "Ranger", skill = "No Such Skill" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg:match("no unique or passive node grants it"))
		-- a skill that is a gem comes from the gem unless the item is asked for
		newBuild()
		local gem, pin = optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Spark" })
		assert.is_true(gem)
		assert.is_nil(pin)
		assert.is_nil(build.skillsTab.socketGroupList[build.mainSocketGroup].sourceItem)
	end)

	it("keeps an off hand that grants the skill through a main hand search, with its supports", function()
		-- the shield goes to Weapon 2 (the main hand is empty), the weapon search tries two-handers and rare off hands
		-- (1.0: Parry is a gem and every buckler grants it as a base implicit, so Svalinn's Cast on Block is the item-only skill)
		local ok, pin = optimizer.SetupCharacter(build, { class = "Warrior", skill = "Cast on Block" })
		assert.is_true(ok)
		assert.are.equals("Weapon 2", pin.slotName)
		local shield = build.itemsTab.items[build.itemsTab.slots["Weapon 2"].selItemId]
		local options = copyTable(quickOptions)
		options.pin = pin
		options.allowUniques = true
		options.approximations = true -- a meta skill deals nothing without a Spell and the trigger rate
		options.maxMetaSpells = 1
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local slot = build.itemsTab.slots["Weapon 2"]
		assert.are.equals(shield, build.itemsTab.items[slot.selItemId])
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		assert.are.equals("Cast on Block", group.gemList[1].nameSpec)
		assert.is_truthy(group.sourceItem)
		assert.is_true(#group.gemList > 1) -- the supports are still in the group the program keeps for the skill
	end)

	it("refuses a skill source that isn't gem, item or tree, and one that doesn't fit", function()
		local ok, errMsg = optimizer.SetupCharacter(build, { class = "Warrior", skill = "Molten Crash", skillSource = "items" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg:match("expects gem, item or tree"))
		ok, errMsg = optimizer.SetupCharacter(build, { class = "Warrior", skill = "Molten Crash", skillSource = "gem" })
		assert.is_nil(ok)
		assert.is_truthy(errMsg:match("is not an active skill gem"))
	end)

	it("selects the stat set that deals the damage when the selected one deals none", function()
		-- Volatile Dead: set 1 is the skill, "Explosion" and "Core" hit
		local ok, pin = optimizer.SetupCharacter(build, { class = "Witch", skill = "Volatile Dead", skillSource = "item" })
		assert.is_true(ok)
		assert.are.equals(0, build.calcsTab.mainOutput.CombinedDPS)
		local options = copyTable(quickOptions)
		options.pin = pin
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local instance = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
		local index = instance.statSet.VolatileDeadPlayer
		assert.is_true(index == 2 or index == 3)
		-- a skill that deals damage in its first set keeps it
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Spark" }))
		optimizer.Optimize(build, quickOptions)
		local spark = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
		assert.is_true(not spark.statSet or not next(spark.statSet) or spark.statSet.SparkPlayer == nil or spark.statSet.SparkPlayer == 1)
	end)

	it("scores a skill that shows average damage by damage per second when asked to", function()
		-- Volatile Dead's Core set shows average damage per cast (1.25 casts per second)
		local function run(perSecond)
			newBuild()
			local ok, pin = optimizer.SetupCharacter(build, { class = "Witch", skill = "Volatile Dead", skillSource = "item" })
			assert.is_true(ok)
			local options = copyTable(quickOptions)
			options.pin = pin
			options.perSecond = perSecond
			local result = optimizer.Optimize(build, options)
			return result.score, build.calcsTab.mainOutput
		end
		local perUse, output = run(false)
		-- D-020 (F2): the per-use score is the skill's CombinedDPS, which now includes the
		-- per-use DoT (Volatile Dead ignites), so it is no longer equal to the bare AverageDamage.
		-- Assert the invariant that survives the DoT split: score == per-use CombinedDPS.
		-- (DoT visibility itself is asserted in TestShadowCompanions_spec.)
		assert.are.near(output.CombinedDPS, perUse, perUse * 1e-6)
		local perSecond, output2 = run(true)
		-- D-049/1.6: perSecond no longer rescales the per-use CombinedDPS by the hit rate (that inflated a non-stacking
		-- Ignite by IgniteDuration * Speed and ignored PoisonStacksMax). It rebuilds the true per-second figure from the
		-- engine's own per-second outputs: hit DPS + DoT DPS + the per-second extras, times the cull / reservation
		-- multipliers. Volatile Dead has no per-second extras (extra = 0) and cull / reservation = 1, so the score is
		-- TotalDPS + TotalDotDPS.
		local extra = 0
		for _, key in ipairs({ "ImpaleDPS", "ImpaleExplosionDPS", "VirulentBurstDPS", "ShadeExplosionDPS", "BacklashDPS", "ThornsOnHitDPS", "FissureDPS", "CaltropsDPS", "ThornyGroundDPS" }) do
			extra = extra + (output2[key] or 0)
		end
		local truePerSecond = ((output2.TotalDPS or 0) + (output2.TotalDotDPS or 0) + extra) * (output2.CullMultiplier or 1) * (output2.ReservationDpsMultiplier or 1)
		assert.are.near(truePerSecond, perSecond, perSecond * 1e-6)
		assert.is_true(output2.TotalDPS > output2.AverageDamage)
	end)

	it("scores the program's Full DPS when asked for the FullDPS metric", function()
		-- D-049/1.6: --metric FullDPS used to evaluate output.FullDPS == nil -> 0 and always fail, because FullDPS is
		-- only computed for a meta skill's group with several Spells. newContext now marks the group includeInFullDPS for
		-- this metric and addGroupTotal runs calcFullDPS for it, so a normal skill scores its Full DPS.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		-- a single evaluation, not a full search: calcFullDPS runs on every evaluation, so a full search with this metric
		-- is too slow for the suite (the metric is a niche opt-in; the per-candidate cost is inherent to Full DPS)
		local ctx = optimizer.NewContext(build, { metric = "FullDPS" })
		local output = optimizer.CalcOutput(ctx)
		-- the group is marked includeInFullDPS for the metric, so calcFullDPS ran and populated output.FullDPS
		assert.is_true(build.skillsTab.socketGroupList[build.mainSocketGroup].includeInFullDPS)
		assert.is_true(output.FullDPS and output.FullDPS > 0)
		-- for a single-skill build the group's Full DPS equals its Combined DPS (there is only one skill to roll up)
		assert.is_true(output.FullDPS >= (output.CombinedDPS or 0))
	end)

	it("does not scale an already per-second metric by the rate a second time", function()
		-- D-049/1.6: --per-second only rescales the per-use metrics (CombinedDPS / AverageDamage); scaling an already
		-- per-second metric (TotalDPS) by the rate would multiply Speed in twice. Volatile Dead with metric=TotalDPS and
		-- perSecond scores output.TotalDPS unchanged.
		local ok, pin = optimizer.SetupCharacter(build, { class = "Witch", skill = "Volatile Dead", skillSource = "item" })
		assert.is_true(ok)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.metric = "TotalDPS"
		options.perSecond = true
		local result = optimizer.Optimize(build, options)
		local output = build.calcsTab.mainOutput
		assert.are.near(output.TotalDPS, result.score, result.score * 1e-6)
	end)

	it("sockets a Spell into a meta skill and supports that Spell", function()
		-- Cast on Block comes from Svalinn: the group is the meta skill alone, with no damage of its own
		local ok, pin = optimizer.SetupCharacter(build, { class = "Warrior", skill = "Cast on Block" })
		assert.is_true(ok)
		assert.are.equals(0, build.calcsTab.mainOutput.CombinedDPS or 0)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.approximations = true
		options.maxSupports = 2
		options.maxMetaSpells = 1
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		assert.are.equals("Cast on Block", group.gemList[1].nameSpec)
		local spell = group.gemList[2].gemData
		assert.is_falsy(spell.grantedEffect.support)
		-- the Spell is the group's selected skill, the supports come after it
		assert.are.equals(spell.grantedEffectId, group.displaySkillList[group.mainActiveSkill].activeEffect.grantedEffect.id)
		for index = 3, #group.gemList do
			assert.is_true(group.gemList[index].gemData.grantedEffect.support)
		end
		assert.is_true(#group.gemList >= 3)
		assert.is_falsy(group.includeInFullDPS) -- one Spell: scored by the selected skill, as before
		-- 1.0 Cast on Block gains Energy from blocking, not from a skill of the build: there is no source skill to name,
		-- so the engine's message is "<meta> Trigger" (CalcTriggers metaGemTriggerHandler)
		assert.are.equals("Cast on Block Trigger", build.calcsTab.mainEnv.player.mainSkill.infoMessage)
		-- the same with a meta skill that is a gem
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Cast on Critical" }))
		options.pin = nil
		local gem = optimizer.Optimize(build, options)
		assert.is_true(gem.score > 0)
		assert.is_falsy(build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[2].gemData.grantedEffect.support)
	end)

	it("adds Spells to a meta skill while the group's Full DPS rises, and scores the group by it", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Cast on Critical" }))
		local options = copyTable(quickOptions)
		options.approximations = true
		options.maxMetaSpells = 2
		local result = optimizer.Optimize(build, options)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		-- the meta skill, two Spells, then the supports
		assert.is_falsy(group.gemList[2].gemData.grantedEffect.support)
		assert.is_falsy(group.gemList[3].gemData.grantedEffect.support)
		assert.are_not.equals(group.gemList[2].gemData, group.gemList[3].gemData)
		for index = 4, #group.gemList do
			assert.is_true(group.gemList[index].gemData.grantedEffect.support)
		end
		assert.is_true(group.includeInFullDPS)
		-- the score is the program's Full DPS of the group, which is more than the selected Spell's own damage
		local output = build.calcsTab.mainOutput
		assert.are.near(output.FullDPS, result.score, result.score * 1e-6)
		-- (>=: the best second Spell can be a buff with no damage of its own, e.g. Mana Battery empowering the first Spell, which
		-- the exact Cast on Critical triggering now picks over a damaging one; its gain is then inside the selected Spell's damage)
		assert.is_true(output.FullDPS >= output.CombinedDPS)
		assert.are.equals(group.gemList[2].skillId, group.displaySkillList[group.mainActiveSkill].activeEffect.grantedEffect.id)
	end)

	it("adds the source skill of a node-triggered skill, and only for one", function()
		-- Elemental Storm triggers on Critical Hits with Spells of the build: built alone it has no source and never triggers
		local ok, pin = optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Elemental Storm", skillSource = "tree" })
		assert.is_true(ok)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.approximations = true
		options.rounds = 2 -- (the second round starts from the saved build: the group is found again by its label)
		local result = optimizer.Optimize(build, options)
		assert.is_true(result.score > 0)
		local groups = build.skillsTab.socketGroupList
		-- Item-granted groups (sourceItem) come from equipped bases that grant skills (e.g. Siphoning Wand's Mana
		-- Drain) and are not skill-source groups; the trigger-source behaviour is about the optimizer's own groups
		local skillGroups = {}
		for _, group in ipairs(groups) do
			-- (1.0: a wielded weapon also makes a "Default Attack" group, e.g. Sword Slash, with no sourceItem)
			if not group.sourceItem and group.source ~= "Default Attack" then
				table.insert(skillGroups, group)
			end
		end
		assert.are.equals(2, #skillGroups)
		local source = skillGroups[2]
		assert.are.equals("Trigger source", source.label)
		assert.is_true(source.gemList[1].gemData.grantedEffect.skillTypes[SkillType.Spell])
		-- (Elemental Storm needs Elemental damage on the Hit: the source has an elemental damage type)
		local types = source.gemList[1].gemData.grantedEffect.skillTypes
		assert.is_truthy(types[SkillType.Fire] or types[SkillType.Cold] or types[SkillType.Lightning])
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("ElementalStormPlayer", mainSkill.activeEffect.grantedEffect.id)
		assert.is_nil(mainSkill.infoMessage2)
		assert.are.equals("Elemental Storm's Trigger: " .. source.gemList[1].nameSpec, mainSkill.infoMessage)
		assert.is_true(build.calcsTab.mainOutput.Speed > 0)
		-- a main skill without such a rule gets no extra group
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", skill = "Spark" }))
		options.pin = nil
		options.rounds = 1
		optimizer.Optimize(build, options)
		local sparkGroups = 0
		for _, group in ipairs(build.skillsTab.socketGroupList) do
			if not group.sourceItem and group.source ~= "Default Attack" then
				sparkGroups = sparkGroups + 1
			end
		end
		assert.are.equals(1, sparkGroups)
	end)

	it("adds the source of Elemental Storm without Use approximations (upstream models it exactly)", function()
		local ok, pin = optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Elemental Storm", skillSource = "tree" })
		assert.is_true(ok)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.approximations = false
		assert.is_truthy(optimizer.Optimize(build, options))
		local source
		for _, group in ipairs(build.skillsTab.socketGroupList) do
			source = source or (group.label == "Trigger source" and group)
		end
		assert.is_truthy(source)
		assert.are.equals("Elemental Storm's Trigger: " .. source.gemList[1].nameSpec, build.calcsTab.mainEnv.player.mainSkill.infoMessage)
	end)

	it("gives Midnight Zenith a source of Critical Hits and selects its Crystal stat set", function()
		-- its damage is in the second stat set and needs Critical Hits of another skill: with no source both sets score 0
		local ok, pin = optimizer.SetupCharacter(build, { class = "Witch", skill = "Midnight Zenith", skillSource = "item", level = 95 })
		assert.is_true(ok)
		local options = copyTable(quickOptions)
		options.pin = pin
		options.approximations = true
		local result = optimizer.Optimize(build, options)
		assert.is_truthy(result)
		assert.is_true(result.score > 0)
		local main = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
		assert.are.equals(2, main.statSet.MidnightStarPlayer)
		local source
		for _, group in ipairs(build.skillsTab.socketGroupList) do
			source = source or (group.label == "Trigger source" and group)
		end
		assert.is_truthy(source)
		assert.are.equals("Midnight Zenith's Trigger: " .. source.gemList[1].nameSpec, build.calcsTab.mainEnv.player.mainSkill.infoMessage)
		-- without Use approximations the skill keeps its self-cast numbers (the Crystal set alone scores): no source group is added
		newBuild()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Witch", skill = "Midnight Zenith", skillSource = "item", level = 95 }))
		options.approximations = false
		assert.is_truthy(optimizer.Optimize(build, options))
		-- Midnight Zenith is granted by an item, so its main group carries sourceItem; the assertion is
		-- about the trigger-source group, so count the groups that are NOT the trigger source
		local mzGroups = 0
		for _, group in ipairs(build.skillsTab.socketGroupList) do
			-- (a rare staff also grants Firebolt as an item group; only the main group counts)
			if group.label ~= "Trigger source" and group.source ~= "Default Attack" and (not group.sourceItem or group == build.skillsTab.socketGroupList[build.mainSocketGroup]) then
				mzGroups = mzGroups + 1
			end
		end
		assert.are.equals(1, mzGroups)
	end)

	it("ranks a weapon slot whose top base is unusable for the skill (review fix #2)", function()
		-- Feral Invocation allows only Talismans, but the bare evaluation ranks a One Hand Mace above them, so
		-- picked[1] is an UNUSABLE type. Pre-fix, the `index == 1` guard was skipped for the filtered head and the
		-- first usable base's tie check crashed on result[1].score (nil index). Post-fix the first usable base is kept.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Warrior", ascendancy = "Titan", skill = "Feral Invocation" }))
		local ctx = optimizer.NewContext(build, quickOptions)
		assert.is_not_nil(ctx)
		local result = optimizer.RankBases(ctx, "Weapon 1")
		assert.is_not_nil(result)
		assert.is_true(#result >= 1)
		for _, entry in ipairs(result) do
			assert.are.equals("Talisman", entry.base.type)
		end
	end)
	it("RF1/RF4: the unique-pair anchor pass leaves no orphaned off hand", function()
		-- Pre-fix the anchor pass equipped a 2H unique, PopulateSlots cleared the invalid off hand
		-- inside that equip, and the follow-up unequip found nothing to save: the shield was left
		-- in the item list with an empty Weapon 2 (orphaned, uniqueCount stale). Post-fix the off
		-- hand is either still equipped (restored after the anchor) or fully removed by a committed
		-- 2H pair - never a cleared slot with the item still in the list.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark" }))
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nSplintered Tower Shield\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		local shieldId = build.itemsTab.items[1].id
		build.itemsTab.slots["Weapon 2"]:SetSelItemId(shieldId)
		-- Drive the anchor pass directly: a full Optimize run would legitimately equip a 2H staff
		-- through the weapon pass and remove the shield for real, which this spec cannot tell apart
		-- from the bug (and the item ids get reused).
		local ctx = optimizer.NewContext(build, quickOptions)
		assert.is_not_nil(ctx)
		optimizer.OptimizeUniquePairs(ctx)
		-- Post-fix the off hand is either still equipped (restored after the anchor) or fully
		-- removed by a committed 2H pair - never a cleared slot with the item still in the list.
		for id, item in pairs(build.itemsTab.items) do
			local selected = false
			for _, slot in pairs(build.itemsTab.slots) do
				if slot.selItemId == id then
					selected = true
					break
				end
			end
			assert.is_true(selected, "orphaned item after the anchor pass: " .. tostring(item.name))
		end
	end)

	it("RF9: the Weapon 1 unique pool is restricted to the skill's weapon types", function()
		-- D-066 part 2 pin: uniquesForSlot filters by gemData.grantedEffect.weaponTypes (baseCouldFitSlot
		-- alone only checks hand count, so an unfiltered pool offers every 2H weapon unique). Lightning
		-- Arrow is Bow-only: the pool must hold bows and no staff/spear/sceptre uniques. A trap-skill
		-- vehicle would be vacuous - the data has no trap tool uniques at all. Red evidence: with the
		-- weaponTypes filter disabled the pool picks up non-bow uniques.
		assert.is_true(optimizer.SetupCharacter(build, { class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow" }))
		local ctx = optimizer.NewContext(build, quickOptions)
		assert.is_not_nil(ctx)
		local pool = optimizer.UniquesForSlot(ctx, "Weapon 1")
		assert.is_true(#pool > 0)
		for _, item in ipairs(pool) do
			assert.are.equals("Bow", item.base.type)
		end
	end)
end)
