-- Cirel's Cultivation (Greatwood) per-totem scaling. The support caps the supported totem skill to
-- one active totem (covered by TestTotemLimit) and scales the totem's damage / area / life-regen by
-- the allied totems in radius, capped by the gem's own maximum (5). The per-totem count is read with
-- the engine's PerStat-on-TotemsSummoned convention; with Cirel's the limit is 1, so each benefit is
-- its flat per-totem value (damage 10%, area 5%, regen 60%/min folded to 1%/sec).
-- Fixture: Ancestral Warrior Totem (non-modifiable limit 10, so 10 totems without the support) +
-- Wooden Club, matching TestTotemLimit.
describe("TestGreatwoodTotem", function()
	before_each(function()
		newBuild()
	end)

	local function socket(group)
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(group)
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainEnv.player.activeSkillList[1].skillModList
	end

	it("scales damage / area / regen by the totem count, capped", function()
		local m = socket("Ancestral Warrior Totem 20/0  1\nCirel's Cultivation 1/0  1\n")

		assert.are.equals(5, m:GetMultiplier("GreatwoodTotemCap", nil))
		-- totem count = 1 (Cirel's caps the limit), so 10% damage / 5% area / 1%/sec regen
		assert.are.equals(1.1, m:More(nil, "Damage"))
		assert.are.equals(5, m:Sum("INC", nil, "AreaOfEffect"))
		assert.are.equals(1, m:Sum("BASE", nil, "LifeRegenPercent"))
	end)

	it("adds nothing without the support", function()
		local m = socket("Ancestral Warrior Totem 20/0  1\n")

		assert.are.equals(1, m:More(nil, "Damage"))
		assert.are.equals(0, m:Sum("INC", nil, "AreaOfEffect"))
		assert.are.equals(0, m:Sum("BASE", nil, "LifeRegenPercent"))
	end)
end)