-- Honest doc for the totem output fields (2026-12-03 reload check):
-- mainOutput carries TotemsSummoned/ActiveTotemLimit only when the totem is the group's
-- main active skill (mainActiveSkill defaults to 1), as in this single-skill spec.
-- The optimizer's group builds set mainActiveSkill to the first Spell the totem fires
-- (e.g. Detonate Dead at index 2), so reload of a saved group build finds the totem
-- fields nil on mainOutput: the group's output is the selected spell's output, and the
-- .txt score (Full DPS of the group's spells) is recomputed from the group pass.
-- Verified 2026-12-03: the optimizer-saved totem build reloads with CombinedDPS
-- 205442.42586091 / FullDPS 449288.39393956, an exact match to its .txt. So: this spec asserts the
-- single-skill path, and the group build is verified by reload, not by output fields.
describe("TestTotemLimit", function()
	before_each(function()
		newBuild()
	end)

	it("Cirel's Cultivation caps Ancestral Warrior Totem (non-modifiable 10) to 1", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ancestral Warrior Totem 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- baseline: skill's non_modifiable_totem_limit = 10
		assert.are.equals(10, build.calcsTab.mainOutput.TotemsSummoned)

		newBuild()

		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ancestral Warrior Totem 20/0  1\nCirel's Cultivation 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- support: number_of_totems_allowed_is_1 -> ActiveTotemLimit OVERRIDE 1
		assert.are.equals(1, build.calcsTab.mainOutput.TotemsSummoned)
	end)

	it("Splinter Totem I applies the same OVERRIDE via the shared mapping", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ancestral Warrior Totem 20/0  1\nSplinter Totem I 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- number_of_totems_allowed_is_1 -> ActiveTotemLimit OVERRIDE 1
		assert.are.equals(1, build.calcsTab.mainOutput.TotemsSummoned)
	end)
end)
