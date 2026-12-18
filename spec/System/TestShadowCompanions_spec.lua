describe("TestShadowCompanions", function()
	-- D-016 increment 1 (docs/phase-decisions.md): Shadow companions score via the trigger-frequency event loop.
	-- * Virulent Burst — Viper Strike's ambush empower ("Ambushing an enemy Empowers your next 3 Melee Attacks
	--   to Trigger Virulent Burst on Hit"); the ambush rate is the ApproxAmbushesPerSecond config input
	--   (the engine has no stealth model, D-017)
	-- * Shade Explosion — the Volatile Shades support on a shade-creating skill; the shade-death rate is the
	--   ApproxShadeDeathsPerSecond config input
	-- Gating: CalcSetup adds the companion off the mapped skillData markers (hidden-Thorns pattern), CalcOffence
	-- scores it; both check Condition:UseApproximations.

	local optimizer, calcs

	before_each(function()
		-- Shadow/1.0 skills need the 1.0 tree (the default latestTreeVersion); no 0_5 pin here
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
		calcs = require("Modules.CalcBase")
	end)

	local quickOptions = {
		rounds = 1, points = 8, ascendancyPoints = 2, maxSupports = 2, supportStarts = 1,
		baseCandidates = 1, weaponCombos = 1, treeVerify = 3, treeRefineFails = 1,
		runes = false, auxSkills = false, flasks = false, uniquePairAnchors = 1,
		weaponSets = false, treeWidth = 1,
	}

	local approxConfig = { useApproximations = true, approxAmbushesPerSecond = 1, approxShadeDeathsPerSecond = 1 }

	-- D-016 stealth gate: Virulent Burst only fires on an AMBUSH, and ambushing requires Stealth, so the
	-- companion is only created when a grantsStealth skill (Eclipse) is socketed. Socket it the same way
	-- the Volatile Shades test sockets its support: into the main group, then a fresh OnFrame pass.
	local function socketEclipse(build)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SkillGemEclipse", nameSpec = "Eclipse", skillId = "EclipsePlayer",
		}
		build.skillsTab:ProcessSocketGroup(group)
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function findSkill(env, skillId)
		for _, s in ipairs(env.player.activeSkillList) do
			if s.activeEffect.grantedEffect.id == skillId then
				return s
			end
		end
	end

	it("Viper Strike: the ambush-empower marker flows, the Virulent Burst companion is added and scored", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local env = build.calcsTab.mainEnv
		-- the mapped marker (SkillStatMap: viper_strike_on_first_hit_from_stealth_empower...) reaches the skill's skillData
		assert.is_true((env.player.mainSkill.skillData.viperStrikeEmpowerNovaHits or 0) > 0)
		-- the stealth gate: no stealth source yet (so no term), then socket Eclipse to turn Virulent Burst on
		assert.is_nil(build.calcsTab.mainOutput.VirulentBurstDPS)
		socketEclipse(build)
		env = build.calcsTab.mainEnv
		-- the nova is the Viper Strike gem's own second effect in 1.0 data (always in the skill list); the
		-- CalcOffence event loop scores it only once the stealth gate is open
		local nova = findSkill(env, "TriggeredViperStrikeNovaPlayer")
		assert.is_not_nil(nova)
		assert.is_true((calcs.getCachedOutputValue(env, nova, "AverageDamage") or 0) > 0)
		assert.is_true((build.calcsTab.mainOutput.VirulentBurstDPS or 0) > 0)
	end)

	it("Viper Strike: no stealth source keeps Virulent Burst silent even with approximations on", function()
		-- mechanic gate (correctness, D-016): without a socketed grantsStealth skill there are no ambushes,
		-- so the term is never scored regardless of the frequency approximation (the nova itself is part of
		-- the 1.0 Viper Strike gem, so the gate is in CalcOffence rather than in the companion's creation)
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		assert.is_nil(build.calcsTab.mainOutput.VirulentBurstDPS)
	end)

	it("Viper Strike: ambushes/s = 0 removes the Virulent Burst term", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike",
			config = { useApproximations = true, approxAmbushesPerSecond = 0 } }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build) -- stealth source present; the rate approximation is what removes the term now
		assert.is_true((build.calcsTab.mainOutput.VirulentBurstDPS or 0) == 0)
	end)

	it("Shadow Extraction + Volatile Shades: the Shade Explosion companion is added and scored", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Shadow Extraction", config = approxConfig }))
		-- the companion's explosion scales off the build's added damage, so optimize first (gear); the
		-- optimizer evicts supports it values below its own picks, so socket Volatile Shades afterwards
		optimizer.Optimize(build, quickOptions)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SkillGemVolatileShadesSupport", nameSpec = "Volatile Shades", skillId = "SupportVolatileShadesPlayer",
		}
		build.skillsTab:ProcessSocketGroup(group)
		build.buildFlag = true
		runCallback("OnFrame")
		local env = build.calcsTab.mainEnv
		local data = env.player.mainSkill.skillData
		-- the support's constantStat merges onto the socketed skill (supportTriggerChance precedent) and the
		-- shade-creation marker is the skill's own
		assert.is_true((data.volatileShadesExplosion or 0) > 0)
		assert.is_true((data.shadeBaseMaximumLife or 0) > 0)
		local explosion = findSkill(env, "TriggeredVolatileShadesExplosionPlayer")
		assert.is_not_nil(explosion)
		assert.is_true((calcs.getCachedOutputValue(env, explosion, "AverageDamage") or 0) > 0)
		assert.is_true((build.calcsTab.mainOutput.ShadeExplosionDPS or 0) > 0)
	end)

	it("no companion and no term while approximations are off", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike" }))
		optimizer.Optimize(build, quickOptions)
		assert.is_nil(build.calcsTab.mainOutput.VirulentBurstDPS)
	end)

	-- D-020 (F1): CombinedDPS is a per-USE figure for showAverage skills (Viper Strike is one), but the companion
	-- terms (Virulent Burst / Shade Explosion / Backlash) are per-second. They must be converted with the impale
	-- precedent (÷ HitSpeed/Speed) before entering CombinedDPS, or the optimizer scores a per-second term against
	-- per-use damage. Exact numbers are probe-verified (shadow_1_0/probe_viper_empower.lua); this is the regression guard.
	it("F1 (D-020): the Virulent Burst term enters CombinedDPS per-use, not per-second", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local base = build.calcsTab.mainOutput.CombinedDPS -- no stealth source -> no Virulent Burst
		socketEclipse(build)
		local out = build.calcsTab.mainOutput
		local vb = out.VirulentBurstDPS or 0 -- stored per-second
		local speed = out.HitSpeed or out.Speed
		assert.is_true(vb > 0)
		assert.is_true(speed > 1)
		-- the delta vs the no-VB baseline is the Virulent Burst contribution to CombinedDPS. F1 converts it to
		-- per-use (vb/speed < vb); the pre-D-020 bug added the full per-second vb, making delta ~= vb.
		-- D-020 (F4) adds the companion's poison term to the same delta; subtract it (same per-use conversion) to
		-- isolate the hit term this guard is about.
		local delta = out.CombinedDPS - base - (out.VirulentBurstPoisonDPS or 0) / speed
		assert.is_true(delta > 0)
		assert.is_true(delta < vb * 0.9,
			string.format("expected per-use VB (~%.1f = %.1f/%.2f), got delta %.1f vs per-second %.1f", vb / speed, vb, speed, delta, vb))
	end)

	-- D-020 (F4): the nova's own poison (global_poison_on_hit + the gem's +200% poison effect) is scored alongside
	-- the hit term, rescaled from the companion's own-rate equilibrium to the trigger rate. The earlier "anomaly"
	-- that blocked this was a misdiagnosis (probe-verified 2026-12-13): the cached PoisonDPS is crit-weighted but
	-- internally consistent with the nova's own hit math.
	it("F4 (D-020): the Virulent Burst companion's poison is scored in CombinedDPS", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build)
		local out = build.calcsTab.mainOutput
		assert.is_true((out.VirulentBurstDPS or 0) > 0)
		assert.is_true((out.VirulentBurstPoisonDPS or 0) > 0)
	end)

	-- D-020 (F2): per-use DoT (poison/bleed/ignite) was excluded from CombinedDPS for showAverage skills, so it was
	-- invisible to build ranking. It is now the stack-cap-aware per-use figure (F3: DPS x duration x
	-- applicationsPerUse/ailmentStacks = ailment DPS / Speed), not the all-stacks PoisonDamage. The optimizer's
	-- early build may carry no active damaging ailment; the poison case is ground-truth probe-verified (L95
	-- CombinedDPS 474,588 -> 1,213,694 once poison is scored). This guard fires whenever the build does poison.
	it("F2 (D-020): per-use ailment damage is scored in CombinedDPS for showAverage skills", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local out = build.calcsTab.mainOutput
		assert.is_true(out.CombinedDPS > 0)
		if (out.PoisonDamage or 0) > 0 then
			-- the per-use poison term (stack-cap aware, <= the all-stacks instance total) must be part of CombinedDPS
			assert.is_true((out.PoisonPerUseDamage or 0) > 0)
			assert.is_true(out.PoisonPerUseDamage <= out.PoisonDamage)
			assert.is_true(out.CombinedDPS >= out.PoisonPerUseDamage)
		end
	end)

	-- D-020 (F3a): Viper Strike "while Dual Wielding, you can apply 1 additional Poison" maps to +1 PoisonStacks
	-- (DualWielding-gated) + PoisonCanStack, following the Escalating Poison precedent. The mapping ships in
	-- SkillStatMap; the +1 stack only shows on a dual-wielding build (ground-truth probe-verified).
	it("F3a (D-020): the dual-wield poison-stack stat is mapped", function()
		-- the mapping ships and constructs into the live skill stat map (Data.lua:950): a PoisonStacks BASE mod
		-- gated on the DualWielding condition, following the Escalating Poison precedent
		local mapped = data.skillStatMap["number_of_additional_poison_stacks_while_dual_wielding"]
		assert.is_not_nil(mapped)
		local foundStacks = false
		for _, m in ipairs(mapped) do
			if m.name == "PoisonStacks" and m.type == "BASE" then foundStacks = true end
		end
		assert.is_true(foundStacks)
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = approxConfig }))
		optimizer.Optimize(build, quickOptions)
		local env = build.calcsTab.mainEnv
		local sml = env.player.mainSkill.skillModList
		-- when the build dual-wields, the mapped stat contributes the +1 PoisonStacks BASE
		if sml:Flag(nil, "DualWielding") then
			assert.is_true((sml:Sum("BASE", nil, "PoisonStacks") or 0) >= 1)
		end
	end)

	-- D-030: Eclipse's Glory/Darkness cycle. Eclipse is cast for 100 Glory; Glory accrues at 100% of the
	-- Darkness gained; Conceal grants 10 Darkness per Stealth entry (the supply); while up, Eclipse drains
	-- the pool (3 s grace, then 9.2/s doubling each second at L1) until it runs out. uptime = drain/(drain+fill).
	-- The stealth-entry frequency is the approxStealthEntriesPerSecond config (no stealth model, D-017).
	local eclipseConfig = { useApproximations = true, approxAmbushesPerSecond = 1, approxShadeDeathsPerSecond = 1, approxStealthEntriesPerSecond = 1 }

	-- Shroud (the GrantsStealth skill) + Conceal (the support that turns its Stealth entries into Darkness),
	-- socketed like socketEclipse sockets Eclipse. Conceal's constantStat merges onto Shroud's skillData
	-- (the Volatile Shades precedent) and calcs.eclipseUptime reads it off the build's skill list.
	local function socketStealthSupply(build)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SkillGemShroud", nameSpec = "Shroud", skillId = "ShroudPlayer",
		}
		group.gemList[#group.gemList + 1] = {
			level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true,
			gemId = "Metadata/Items/Gems/SkillGemConcealSupport", nameSpec = "Conceal", skillId = "SupportConcealPlayer",
		}
		build.skillsTab:ProcessSocketGroup(group)
		build.buildFlag = true
		runCallback("OnFrame")
	end

	it("Eclipse: the Glory/Darkness cycle is scored when Conceal supplies Darkness", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = eclipseConfig }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build)
		socketStealthSupply(build)
		local out = build.calcsTab.mainOutput
		-- the supply merged: Conceal's 10 Darkness/entry is on Shroud's skillData and the cycle ran
		local env = build.calcsTab.mainEnv
		local shroud = findSkill(env, "ShroudPlayer")
		assert.is_not_nil(shroud)
		assert.is_true((shroud.skillData.darknessPerStealthEntry or 0) >= 10)
		-- L1 hand-check: 10 x 1 entry/s x 0.2 supply = 2 Darkness/s -> 2 Glory/s -> 50 s fill; pool 100
		-- drains in 3 + 4 = 7 s -> uptime 7/57 ~= 0.123
		local uptime = out.EclipseUptime
		assert.is_not_nil(uptime)
		assert.is_true(uptime > 0.05 and uptime < 0.5,
			string.format("expected Eclipse uptime ~0.12, got %s", tostring(uptime)))
	end)

	it("Eclipse: +N to Maximum Darkness adds to the pool it drains, Nightguard stays apart", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = eclipseConfig }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build)
		socketStealthSupply(build)
		local function uptime(customMods)
			build.configTab.input.customMods = customMods
			build.configTab:BuildModList()
			build.buildFlag = true
			runCallback("OnFrame")
			return build.calcsTab.mainOutput.EclipseUptime
		end
		local base = uptime("")
		local more = uptime("+300 to Maximum Darkness")
		assert.is_true(more > base, string.format("Darkness pool should lengthen the drain: %s vs %s", tostring(more), tostring(base)))
		assert.are.equals(0, build.calcsTab.mainOutput.Nightguard or 0)
	end)

	-- poe2db Darkness/Eclipse (fetched 2026-12-18): Darkness (default max 30, BaseMaximumDarkness) and the
	-- keystone Nightguard pool are separate resources; Eclipse drains Darkness only.
	local function eclipseSetup()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = eclipseConfig }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build)
		socketStealthSupply(build)
		-- returns (uptime, static Darkness pool from the breakdown) for the given custom mods
		return function(customMods)
			build.configTab.input.customMods = customMods
			build.configTab:BuildModList()
			build.buildFlag = true
			runCallback("OnFrame")
			local static
			for _, l in ipairs(build.calcsTab.mainEnv.player.breakdown.EclipseUptime) do static = static or tonumber(l:match("([%d%.]+) static")) end
			return build.calcsTab.mainOutput.EclipseUptime, static
		end
	end

	it("Eclipse: without Nightguard the drain pool still holds the default 30 Darkness", function()
		local run = eclipseSetup()
		local base, static = run("")
		assert.are.equals(0, build.calcsTab.mainOutput.Nightguard or 0)
		assert.are.equals(30, static)
		-- +10 Darkness lifts the 100 accumulated + 30 static pool over the 4th drain step (138): 7 s -> 8 s up
		local more, moreStatic = run("+10 to Maximum Darkness")
		assert.are.equals(40, moreStatic)
		assert.is_true(more > base, string.format("%s vs %s", tostring(more), tostring(base)))
	end)

	it("Eclipse: the Embrace the Night Nightguard pool adds nothing to the Darkness drain pool", function()
		local run = eclipseSetup()
		local base, baseStatic = run("")
		local uptime, static = run("Base Maximum Nightguard is 100\n+10 to Maximum Nightguard per Level")
		assert.is_true((build.calcsTab.mainOutput.Nightguard or 0) >= 100)
		assert.are.equals(30, static)
		assert.are.equals(baseStatic, static)
		assert.are.equals(base, uptime)
	end)

	it("Eclipse: approximations off means no supply, so no uptime", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = { useApproximations = false } }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build)
		socketStealthSupply(build)
		-- the frequency approximation is gated on UseApproximations: without it the supply is 0 and the
		-- cycle never fills (the engine models "no supply -> zero uptime", never free uptime)
		assert.is_true((build.calcsTab.mainOutput.EclipseUptime or 0) == 0)
	end)

	it("Eclipse: no Conceal support means no Darkness supply and no uptime", function()
		assert.is_true(optimizer.SetupCharacter(build, { class = "Shadow", ascendancy = "Assassin", skill = "Viper Strike", config = eclipseConfig }))
		optimizer.Optimize(build, quickOptions)
		socketEclipse(build) -- Eclipse socketed, but no Stealth skill + Conceal supply
		local out = build.calcsTab.mainOutput
		assert.is_not_nil(out.EclipseUptime) -- the cycle is modelled...
		assert.is_true(out.EclipseUptime == 0) -- ...but with no supply it never fills
	end)
end)