describe("TestStatSetUmbrella", function()
	before_each(function()
		newBuild()
	end)

	local function setup(skill, weapon)
		build.skillsTab:PasteSocketGroup(skill .. " 20/0 1\n")
		if weapon then
			build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. weapon .. "\n")
			build.itemsTab:AddDisplayItem()
		end
		build.configTab:BuildModList()
		runCallback("OnFrame")
	end

	-- Regression check for the B1 statSet-umbrella fix in
	-- CalcActiveSkill.mergeSkillInstanceMods: a skill whose default statSet is a
	-- base_deal_no_damage umbrella must compute its damaging sibling sets, not zero.
	it("sums a multi-hit skill's damaging stat sets instead of its no-damage umbrella", function()
		-- Rolling Slam models a double slam as statSet[1] "Rolling Slam" (a
		-- base_deal_no_damage umbrella) + "First Slam"/"Second Slam". The calc defaults
		-- to index 1; before the fix that yielded TotalDPS 0 and the optimizer avoided it.
		setup("Rolling Slam", "Felled Greatclub")
		local output = build.calcsTab.mainOutput
		assert.is_true(output and output.TotalDPS and output.TotalDPS > 0)
	end)

	it("leaves no-damage utility skills at zero damage", function()
		-- Overwhelming Presence is an aura whose only stat set deals no damage; the umbrella
		-- summation must not invent damage for skills that have no damaging set.
		-- (1.0: Discipline is item-granted only, so it can no longer be pasted as a gem.)
		setup("Overwhelming Presence", nil)
		local output = build.calcsTab.mainOutput
		assert.is_true((output and output.TotalDPS) == nil or output.TotalDPS == 0)
	end)
end)