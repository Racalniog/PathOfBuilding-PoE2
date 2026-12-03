describe("TestMainHandWeaponRange", function()
	before_each(function()
		newBuild()
	end)

	it("applies +105 main-hand weapon range through the main-hand cfg", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Hardwood Spear
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Spear Throw 20/0  1")
		build.buildFlag = true
		runCallback("OnFrame")

		local found
		for _, activeSkill in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "SpearThrowPlayer" then
				found = activeSkill
			end
		end
		assert.is_not_nil(found)
		assert.is_not_nil(found.weapon1Cfg)
		local mainHandRange = found.skillModList:Sum("BASE", found.weapon1Cfg, "MeleeWeaponRange")
		assert.are.same(105, mainHandRange)
	end)
end)
