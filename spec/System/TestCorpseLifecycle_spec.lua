describe("TestCorpseLifecycle", function()
	before_each(function()
		newBuild()
	end)

	local function setup(group, customMods, config)
		if group then
			build.skillsTab:PasteSocketGroup(group)
			build.mainSocketGroup = 1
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

	-- A corpse-consuming build: Leap Slam (Mace-only, so it needs a weapon) supported by Profanity (1.0 dropped the "I" tier), which
	-- declares the corpse spend ("up to 1 corpse"). The corpse availability share (D-014 increment 8, the
	-- entity-lifecycle foundation's first family) is min(1, kill rate x corpse lifetime) as a percent.
	local function equip()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nTest Mace\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
	end

	it("grants full corpse availability when kills outpace the lifetime", function()
		-- 1 kill/s x 4 s lifetime = 4 steady-state corpses >= 1 per use -> the full share
		equip()
		local output = setup("Leap Slam 20/0  1\nProfanity 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4 })
		assert.are.equals(100, output.CorpseAvailabilityShare)
	end)

	it("scales the availability share by the kill rate x lifetime product", function()
		equip()
		-- 0.25 kills/s x 2 s = 0.5 corpses per use -> a 50% share
		local half = setup("Leap Slam 20/0  1\nProfanity 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 0.25, approxCorpseLifetime = 2 })
		assert.are.equals(50, half.CorpseAvailabilityShare)
		-- the share caps at one corpse per use: 0.5 kills/s x 4 s = 2 -> still 100%
		local capped = setup(nil, "", { approxKillsPerSecond = 0.5 })
		assert.are.equals(100, capped.CorpseAvailabilityShare)
		-- no kills, no corpses
		local none = setup(nil, "", { approxKillsPerSecond = 0 })
		assert.are.equals(0, none.CorpseAvailabilityShare)
	end)

	it("grants no share when no corpse-consuming skill is socketed", function()
		-- Leap Slam alone consumes nothing, so the share is not defined even with a configured kill rate
		equip()
		local output = setup("Leap Slam 20/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4 })
		assert.is_nil(output.CorpseAvailabilityShare)
	end)

	it("produces no share with approximations off", function()
		-- the whole term is gated on Condition:UseApproximations, so with it off the estimate contributes nothing
		equip()
		local output = setup("Leap Slam 20/0  1\nProfanity 1/0  1", "", { })
		assert.is_nil(output.CorpseAvailabilityShare)
	end)

	-- Gorge Support (increment 9): the consumer gate also accepts SkillType.TargetsDestructibleCorpses
	-- ("Consumes corpses on use") — Profane Ritual qualifies without any weapon — and Gorge's per-corpse
	-- flask charges convert to charges/s = use rate x charges per corpse x availability share.
	it("treats a corpse-targeting skill as a consumer and scales Gorge's charges by the share", function()
		local full = setup("Profane Ritual 20/0  1\nGorge 20/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4 })
		assert.are.equals(100, full.CorpseAvailabilityShare)
		assert.is_true((full.CorpseLifeFlaskChargeGen or 0) > 0)
		assert.is_true((full.CorpseManaFlaskChargeGen or 0) > 0)
		-- Half the availability share halves the charges (same use rate); nil group = no re-paste
		local half = setup(nil, "", { useApproximations = true, approxKillsPerSecond = 0.25, approxCorpseLifetime = 2 })
		assert.are.equals(50, half.CorpseAvailabilityShare)
		assert.are.equals(full.CorpseLifeFlaskChargeGen / 2, half.CorpseLifeFlaskChargeGen)
		assert.are.equals(full.CorpseManaFlaskChargeGen / 2, half.CorpseManaFlaskChargeGen)
	end)

	it("has no flask charges without Gorge socketed", function()
		local output = setup("Profane Ritual 20/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4 })
		assert.are.equals(100, output.CorpseAvailabilityShare)
		assert.is_nil(output.CorpseLifeFlaskChargeGen)
		assert.is_nil(output.CorpseManaFlaskChargeGen)
	end)

	it("has no Gorge charges with approximations off", function()
		local output = setup("Profane Ritual 20/0  1\nGorge 20/0  1", "", { useApproximations = false, approxKillsPerSecond = 1 })
		assert.is_nil(output.CorpseLifeFlaskChargeGen)
	end)
end)