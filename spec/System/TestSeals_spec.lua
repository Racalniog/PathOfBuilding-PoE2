describe("TestSeals", function()
	before_each(function()
		newBuild()
	end)

	-- Crude Bow base attack rate used by the per-use seal pacing (F4): useRate = 1.2 attacks/s.
	local BOW_ATTACK_RATE = 1.2

	local function newCrudeBow()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Crude Bow
Quality: 0
Adds 1 to 1 Physical Damage to Attacks
]])
		build.itemsTab:AddDisplayItem()
	end

	it("Freezing Salvo paces seal-broken repeats per use instead of inflating Repeats", function()
		newCrudeBow()
		build.skillsTab:PasteSocketGroup("Freezing Salvo 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- F4 (gate G3): seal-broken repeats are extra hits per use, not time-consuming repeats —
		-- Repeats stays at 1 so cost/cooldown/repeat bonuses are not scaled by the seal count.
		assert.are.equals(1, output.Repeats)
		assert.are.equals(1, output.ProjectileCount)
		assert.are.equals(10, output.SealMax)
		-- base interval 750 ms (level 20) with no SealGainFrequency mods
		assert.are.equals(0.75, output.SealCooldown)
		assert.are.equals(7.5, output.TimeMaxSeals)
		-- paced seals per use: min(SealMax, 1 / (useRate * SealCooldown)) = min(10, 1/(1.2*0.75))
		assert.is_true(math.abs(output.SealsPerUse - 1 / (BOW_ATTACK_RATE * 0.75)) < 1e-9)
		-- burst view keeps the all-seals volley: 1 use + 10 seals x 1 repeat
		assert.are.equals(11, output.AverageBurstHits)
		-- F4 knock-on: mana per second is no longer divided by the (former) seal repeats:
		-- 105 mana x 1.2 attacks/s, un-divided.
		assert.are.near(105 * BOW_ATTACK_RATE, output.ManaPerSecondCost, 1e-6)
	end)

	it("Freezing Salvo applies number-of-projectiles modifiers to repeats instead", function()
		newCrudeBow()
		build.skillsTab:PasteSocketGroup("Freezing Salvo 20/0  1")
		build.configTab.input.customMods = "Bow attacks fire 2 additional arrows"
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- The projectile-to-repeats conversion still applies (that is a real game mechanic):
		-- 1 base use + 2 additional arrows = 3 repeats; the seal repeats no longer inflate this.
		assert.are.equals(3, output.Repeats)
		assert.are.equals(1, output.ProjectileCount)
		assert.is_true(math.abs(output.SealsPerUse - 1 / (BOW_ATTACK_RATE * 0.75)) < 1e-9)
	end)

	it("Tul's Avalanche keeps the burst view but does not pace block-gained seals", function()
		newCrudeBow()
		build.skillsTab:PasteSocketGroup("Bone Blast 20/0  1\nTul's Avalanche 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- F4: echoes are not repeats anymore; the burst view (4 seals x 1 echo + base use) stays.
		assert.are.equals(1, output.Repeats)
		assert.are.equals(5, output.AverageBurstHits)
		assert.are.equals(4, output.SealMax)
		-- block-gained seals: no time interval, so nothing can be paced per use
		assert.is_nil(output.SealCooldown)
		assert.is_nil(output.TimeMaxSeals)
		assert.is_nil(output.SealsPerUse)
	end)

	it("Salvo fires additional projectiles per broken Seal at the paced rate", function()
		newCrudeBow()
		build.skillsTab:PasteSocketGroup("Ice Shot 20/0  1\nSalvo 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- F4: 1 base projectile + paced seals per use (min(6, 1/(1.2*1.0))) x 1 projectile per seal,
		-- not the max-seal count (which would be 7).
		assert.is_true(math.abs(output.ProjectileCount - (1 + 1 / (BOW_ATTACK_RATE * 1.0))) < 1e-9)
		assert.are.equals(6, output.SealMax)
		-- no seal-broken repeats from Salvo
		assert.are.equals(1, output.Repeats)
	end)

	it("waiting for Max Seals spends SealMax per use and time-costs the volley", function()
		newCrudeBow()
		build.skillsTab:PasteSocketGroup("Freezing Salvo 20/0  1")
		build.configTab.input.waitForMaxSeals = true
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- F4: with "wait for Max Seals" every cast spends the full volley
		assert.are.equals(10, output.SealsPerUse)
		-- and the cast is time-costed at the full seal-up time: max(7.5, 1.1/1.2) = 7.5
		assert.are.equals(7.5, build.calcsTab.mainEnv.player.mainSkill.skillData.hitTimeOverride)
	end)

	it("Expand on Firestorm keeps Firestorm's own hit time", function()
		build.skillsTab:PasteSocketGroup("Firestorm 1/0  1\nExpand 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- F4/L9: Firestorm's data maps fire_storm_fireball_delay_ms to hitTimeOverride (0.2 s).
		-- The AreaSeal branch must not overwrite it with the seal-up time (8.4 s) the way it
		-- used to — same guard the DamageSeal branch has always had.
		assert.are.equals(0.2, output.HitTime)
	end)

	it("Echoing Cry repeats warcries and grows their area per repeat", function()
		build.skillsTab:PasteSocketGroup("Infernal Cry 20/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local base = build.calcsTab.mainOutput
		assert.are.equals(1, base.Repeats)
		local baseAoE = base.AreaOfEffectRadius

		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Infernal Cry 20/0  1\nEchoing Cry 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		-- Echo twice
		assert.are.equals(3, output.Repeats)
		-- Average mode: +100% final per repeat x 2 repeats, averaged = +100%; against the support's
		-- -50% final area the average area comes out equal to the unsupported one (2 x 0.5 = 1).
		-- This is only true with BOTH channels wired: without the per-repeat term the radius would be
		-- halved, without the support's -50% it would be doubled.
		assert.are.near(baseAoE, output.AreaOfEffectRadius, baseAoE * 1e-9)
	end)
end)