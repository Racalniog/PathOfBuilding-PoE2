describe("TestShadowTrapUmbrellaMerge", function()
	-- Runtime lock for the trap damage reaching the calc. The fork once folded the gem's trap effect into
	-- the throw (Design A umbrella merge); upstream 1.0 keeps the throw (no damage) and the hidden
	-- ClusterTrapPlayer effect (the damage) as two skills of the same gem, so the impale stat
	-- (active_skill_impale_magnitude_+%_final = 200, only on the trap effect) is observed there.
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
		-- upstream 1.0 split: the throw ("ClusterTrapThrowPlayer") has no damage stats; the gem grants the
		-- trap's damage effect ("ClusterTrapPlayer") as a separate skill carrying the impale stat
		local as
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.id == "ClusterTrapPlayer" then as = skill end
		end
		assert.is_not_nil(as)
		-- 200 (active_skill_impale_magnitude_+%_final on the selected "Trap" set; the "Projectiles" set is not
		-- summed any more, upstream's trap effect has no no-damage umbrella set) + 50 (quality 20 x 2.5)
		assert.equal(250, as.skillModList:Sum("MORE", nil, "ImpaleEffect"))
		assert.equal(0, build.calcsTab.mainEnv.player.activeSkillList[2].skillModList:Sum("MORE", nil, "ImpaleEffect"))
	end)

	it("applies Contingency Plan's trap-limit buff to the trap skill (D-076 review fix)", function()
		local function trapLimit(withPlan)
			newBuild()
			build.skillsTab:PasteSocketGroup("Cluster Trap 20/20  1")
			if withPlan then build.skillsTab:PasteSocketGroup("Contingency Plan 20/0  1") end
			build.buildFlag = true
			runCallback("OnFrame")
			return build.calcsTab.mainOutput.ActiveTrapLimit
		end
		-- the buff's +4 active traps reaches the trap skill, not only Contingency Plan's own modList
		assert.are.equals(trapLimit(false) + 4, trapLimit(true))
	end)
end)