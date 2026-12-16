describe("TestShadowTrapUmbrellaMerge", function()
	-- Runtime lock for the Shadow trap umbrella merge (Design A, 2026-12-11):
	-- the converter merges the gem's TriggeredByTrap damage effect into the
	-- throw as damaging siblings and makes the throw's first set the
	-- no-damage umbrella (base_deal_no_damage in stats). The engine's B1 merge
	-- (CalcActiveSkill.mergeSkillInstanceMods) must then sum the sibling sets so
	-- the trap's damage reaches the optimizer score.
	-- Observable: ImpaleEffect MORE comes from the trap sets'
	-- active_skill_impale_magnitude_+%_final = 200, which exists ONLY on the
	-- merged sets (the throw set has no damage stats). Both ClusterTrapPlayer
	-- sets ("Trap" and "Projectiles") carry the 200 stat, and B1 merges them
	-- wholesale -> 400. The 2x stacking is the known B1 ceiling (shared
	-- constantStats aggregate across sets; uncalibrated — phase-decisions
	-- D-014 trap increment).
	before_each(function()
		newBuild()
	end)

	it("sums the merged trap sets into the throw skill", function()
		-- D-066: Cluster Trap is TrapTool-only; an empty main hand disables the throw
		-- (correct engine behavior), so equip a trap tool to keep the merge observable.
		build.itemsTab:CreateDisplayItemFromRaw("Test Trap Tool\nMechanised Trap\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(build.itemsTab.items[1].id)
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/20  1")
		runCallback("OnFrame")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local as = build.calcsTab.mainEnv.player.activeSkillList[1]
		assert.is_not_nil(as)
		assert.equal(400, as.skillModList:Sum("MORE", nil, "ImpaleEffect"))
	end)
end)