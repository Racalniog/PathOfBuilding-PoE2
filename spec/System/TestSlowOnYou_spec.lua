describe("TestSlowOnYou", function()
	before_each(function()
		newBuild()
	end)

	-- config values (count options) + optional custom mods, then a full recompute
	local function setup(config, customMods)
		build.configTab.input.customMods = customMods or ""
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function near(a, b)
		return math.abs(a - b) < 1e-9
	end

	it("is inert at the default state", function()
		local output = setup()
		assert.are.equals(1, output.ActionSpeedMod)
		assert.are.equals(1, output.MovementSpeedMod)
	end)

	it("reduces action and movement speed by the configured slow", function()
		local output = setup({ slowedOnYouEffect = 30 })
		assert.True(near(output.ActionSpeedMod, 0.7), "ActionSpeedMod: " .. tostring(output.ActionSpeedMod))
		assert.True(near(output.MovementSpeedMod, 0.7), "MovementSpeedMod: " .. tostring(output.MovementSpeedMod))
	end)

	it("scales the slow with reduced Slowing Potency of Debuffs on You", function()
		local output = setup({ slowedOnYouEffect = 30 }, "25% reduced Slowing Potency of Debuffs on You")
		-- slow 30 * (1 - 25/100) = 22.5 -> speed multiplier 0.775
		assert.True(near(output.ActionSpeedMod, 0.775), "ActionSpeedMod: " .. tostring(output.ActionSpeedMod))
		assert.True(near(output.MovementSpeedMod, 0.775), "MovementSpeedMod: " .. tostring(output.MovementSpeedMod))
	end)

	it("sums increased and reduced Slowing Potency into one multiplier", function()
		local output = setup({ slowedOnYouEffect = 30 }, "20% increased Slowing Potency of Debuffs on You\n25% reduced Slowing Potency of Debuffs on You")
		-- slow 30 * (1 + 20/100 - 25/100) = 28.5 -> speed multiplier 0.715
		assert.True(near(output.ActionSpeedMod, 0.715), "ActionSpeedMod: " .. tostring(output.ActionSpeedMod))
		assert.True(near(output.MovementSpeedMod, 0.715), "MovementSpeedMod: " .. tostring(output.MovementSpeedMod))
	end)

	it("ignores the slow when unaffected by slows", function()
		local output = setup({ slowedOnYouEffect = 30 }, "Your speed is unaffected by slows")
		assert.are.equals(1, output.ActionSpeedMod)
		assert.are.equals(1, output.MovementSpeedMod)
	end)
end)