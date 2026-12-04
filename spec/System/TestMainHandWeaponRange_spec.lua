describe("TestMainHandWeaponRange", function()
	before_each(function()
		newBuild()
	end)

	-- Inert-for-everything-today position (verified 2026-12-03): all 9 carriers of
	-- main_hand_weapon_range_+ are projectile spears (Glacial Lance, Lightning Spear,
	-- Twister, Whirlwind Lance, Spear Throw). The calc only reads the main-hand
	-- MeleeWeaponRange inside `if skillFlags.melee` (CalcOffence.lua weaponRange1/2),
	-- and only surfaces it via output.WeaponRange (MeleeSingleTarget) or an area radius
	-- via radiusIsWeaponRange, which no spear carrier flags. Reverted 2026-12-03
	-- (432b3bfcc): the stat is NOT wired. Honest state: unmapped — invisible per-gem
	-- in the coverage report (only supports are named per-gem); the gem is counted in
	-- the global "Skill gems" unmappable-count line (verified 2026-12-03).
	it("main_hand_weapon_range_+ is intentionally unmapped (no melee consumer)", function()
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
		assert.are.same(0, mainHandRange)
	end)
end)
