describe("TestRemnantAdditionalSpawn", function()
	before_each(function()
		newBuild()
	end)

	local function setup(skill, customMods, config)
		if skill then
			build.skillsTab:PasteSocketGroup(skill)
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

	-- Remnants of Kalguur at level 20 / quality 0: 205 ward per orb, 25% chance to spawn an orb on kill.
	-- It is a persistent buff, so on its own it lands no hits and builds no Heavy Stun.
	local kalguur = "Remnants of Kalguur 20/0 1"
	-- Harmonic Remnants II (level 1) supports skills which create Remnants and grants a 20% chance to create
	-- an additional Remnant. (Its +35% remnant pickup range is a separate effect this term does not model.)
	local harmonic = "Harmonic Remnants II 1/0 1"

	it("recovers the baseline ward from Kalguur alone", function()
		-- 1 kill/s x 25% x 205 ward per orb x 100% pickup = 51.25 ward/s
		local output = setup(kalguur, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.are.near(51.25, output.RemnantWardRecovery, 1e-9)
	end)

	it("multiplies the remnant spawn count by the additional-remnant chance", function()
		-- Harmonic Remnants II grants a 20% chance to create an additional remnant, so the expected spawn
		-- count (and recovery) is multiplied by 1.2: 51.25 x 1.2 = 61.5 ward/s
		local output = setup(kalguur .. "\n" .. harmonic, "", { useApproximations = true, approxKillsPerSecond = 1, approxRemnantPickupShare = 100 })
		assert.are.near(61.5, output.RemnantWardRecovery, 1e-9)
	end)

	it("scales the additional-remnant term linearly with the kill rate", function()
		-- 2 kill/s x 25% x 1.2 x 205 x 100% = 123 ward/s
		local output = setup(kalguur .. "\n" .. harmonic, "", { useApproximations = true, approxKillsPerSecond = 2, approxRemnantPickupShare = 100 })
		assert.are.near(123, output.RemnantWardRecovery, 1e-9)
	end)

	it("produces no recovery with approximations off", function()
		-- the whole term is gated on Condition:UseApproximations, so with it off the estimate contributes nothing
		local output = setup(kalguur .. "\n" .. harmonic, "", { })
		assert.is_nil(output.RemnantWardRecovery)
	end)
end)