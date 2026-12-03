describe("TestMainHandWeaponRange", function()
	before_each(function()
		newBuild()
	end)

	-- Inert position (verified 2026-12-03): all 9 carriers of main_hand_weapon_range_+ are projectile spears (Glacial Lance, Lightning Spear, Twister,
	-- Whirlwind Lance, Spear Throw). The calc only reads the main-hand MeleeWeaponRange inside
	-- `if skillFlags.melee` (CalcOffence.lua, the weaponRange1/2 path) and only surfaces it via
	-- output.WeaponRange (MeleeSingleTarget) or an area radius via radiusIsWeaponRange, which no
	-- spear carrier flags. So the wiring is faithful but inert for every current carrier. This
	-- probe asserts the wiring lands on the main-hand cfg; no output-level assertion is possible.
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
