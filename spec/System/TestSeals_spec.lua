describe("TestSeals", function()
	before_each(function()
		newBuild()
	end)

	it("Freezing Salvo repeats the skill per broken Seal", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Crude Bow
Quality: 0
Adds 1 to 1 Physical Damage to Attacks
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Freezing Salvo 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- Freezing Salvo: 10 max seals x 1 repeat per broken seal = 10 extra repeats
		assert.are.equals(11, output.Repeats)
		assert.are.equals(11, output.RepeatCount)
		assert.are.equals(1, output.ProjectileCount)
		assert.are.equals(10, output.SealMax)
		-- base interval 750 ms (level 20) with no SealGainFrequency mods
		assert.are.equals(0.75, output.SealCooldown)
		assert.are.equals(7.5, output.TimeMaxSeals)
	end)

	it("Freezing Salvo applies number-of-projectiles modifiers to repeats instead", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Crude Bow
Quality: 0
Adds 1 to 1 Physical Damage to Attacks
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Freezing Salvo 20/0  1")
		build.configTab.input.customMods = "Bow attacks fire 2 additional arrows"
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- 10 seal-broken repeats + 2 additional arrows (applied to repeats) = 12 extra repeats
		assert.are.equals(13, output.Repeats)
		assert.are.equals(1, output.ProjectileCount)
	end)

	it("Tul's Avalanche echoes the supported Cascadable spell per broken Seal", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Crude Bow
Quality: 0
Adds 1 to 1 Physical Damage to Attacks
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Bone Blast 20/0  1\nTul's Avalanche 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- 4 max seals x 1 echo per broken seal = 4 extra repeats
		assert.are.equals(5, output.Repeats)
		assert.are.equals(5, output.RepeatCount)
		assert.are.equals(4, output.SealMax)
		-- block-gained seals: no time interval, so SealCooldown/TimeMaxSeals stay unset
		assert.is_nil(output.SealCooldown)
		assert.is_nil(output.TimeMaxSeals)
	end)

	it("Salvo fires additional projectiles per broken Seal", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Crude Bow
Quality: 0
Adds 1 to 1 Physical Damage to Attacks
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ice Shot 20/0  1\nSalvo 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		-- Ice Shot: 1 base projectile + 6 max seals x 1 projectile per broken seal
		assert.are.equals(7, output.ProjectileCount)
		assert.are.equals(6, output.SealMax)
		-- no seal-broken repeats from Salvo
		assert.are.equals(1, output.Repeats)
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
