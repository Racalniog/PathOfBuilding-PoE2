-- Forward-plan item 6i: summing two damaging Spells under one meta skill. The optimizer spec once asserted
-- FullDPS == sum of the Spells; it was loosened to FullDPS >= CombinedDPS (a buff Spell may win the second slot),
-- which no longer proves the roll-up adds the Spells. This pins the sum with a group of two known damaging Spells.
describe("TestMetaFullDPS", function()
	before_each(function()
		newBuild()
	end)

	local function fullDPS(text)
		build.skillsTab:PasteSocketGroup(text)
		runCallback("OnFrame")
		local index = #build.skillsTab.socketGroupList
		local group = build.skillsTab.socketGroupList[index]
		group.mainActiveSkill = 1
		group.includeInFullDPS = true
		build.mainSocketGroup = index
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		local dps = {}
		local sum = 0
		for _, entry in ipairs(output.SkillDPS or {}) do
			dps[entry.name] = entry.dps * entry.count
			sum = sum + entry.dps * entry.count
		end
		return output.FullDPS, dps, sum
	end

	it("sums the contributions of two damaging Spells under Cast on Critical", function()
		local _, spark = fullDPS("Cast on Critical 20/0  1\nSpark 20/0  1")
		newBuild()
		local _, fireball = fullDPS("Cast on Critical 20/0  1\nFireball 20/0  1")
		newBuild()
		local full, both, sum = fullDPS("Cast on Critical 20/0  1\nSpark 20/0  1\nFireball 20/0  1")
		assert.is_true((spark.Spark or 0) > 0 and (fireball.Fireball or 0) > 0)
		-- each Spell keeps its own contribution when its sibling joins the group
		assert.are.near(spark.Spark, both.Spark or 0, spark.Spark * 1e-6)
		assert.are.near(fireball.Fireball, both.Fireball or 0, fireball.Fireball * 1e-6)
		-- and the group's Full DPS is the sum of all of them
		assert.are.near(sum, full, full * 1e-6)
		assert.is_true(full >= spark.Spark + fireball.Fireball - 1e-6)
	end)
end)
