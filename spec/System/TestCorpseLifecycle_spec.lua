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

	-- A corpse-consuming build: Leap Slam (Mace-only, so it needs a weapon) supported by Profanity I, which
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
		local output = setup("Leap Slam 20/0  1\nProfanity I 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 1, approxCorpseLifetime = 4 })
		assert.are.equals(100, output.CorpseAvailabilityShare)
	end)

	it("scales the availability share by the kill rate x lifetime product", function()
		equip()
		-- 0.25 kills/s x 2 s = 0.5 corpses per use -> a 50% share
		local half = setup("Leap Slam 20/0  1\nProfanity I 1/0  1", "", { useApproximations = true, approxKillsPerSecond = 0.25, approxCorpseLifetime = 2 })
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
		local output = setup("Leap Slam 20/0  1\nProfanity I 1/0  1", "", { })
		assert.is_nil(output.CorpseAvailabilityShare)
	end)
end)