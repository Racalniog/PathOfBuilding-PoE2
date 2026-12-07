local m_ceil = math.ceil

describe("TestCostCarrier", function()
	before_each(function()
		newBuild()
	end)

	-- Pastes `group` on a fresh build, calculates with `skillId` of group 1 as the main skill
	-- (Steadfast-spec pattern). NOTE: one calc per build — a second PasteSocketGroup+OnFrame on
	-- the same build leaves the offence outputs stale (LifeCost from the previous frame), so
	-- comparisons across builds reset with an explicit newBuild() instead.
	local function calc(group, skillId, customMods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\n")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(group)
		runCallback("OnFrame")
		build.configTab.input.customMods = customMods or ""
		build.configTab:BuildModList()
		build.mainSocketGroup = 1
		local socketGroup = build.skillsTab.socketGroupList[1]
		for index, skill in ipairs(socketGroup.displaySkillList) do
			if skill.activeEffect.grantedEffect.id == skillId then
				socketGroup.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(skillId, mainSkill.activeEffect.grantedEffect.id)
		return build.calcsTab.mainOutput, mainSkill
	end

	-- Window D9 cost carriers: per-use "%-of-max-pool" costs on the existing
	-- <Resource>CostBase + PercentStat channel (SkillStatMap: sacrifice_%_life_on_skill_use,
	-- lose_%_of_life_es_and_mana_when_skill_is_used). Engine percent convention:
	-- PercentStat(stat, percent=1) -> cost = ceil(gemValue * pool/100); no floor tag
	-- (floor would zero the cost for any pool under 100).
	it("charges Atziri's Impatience as a per-use 25%-of-max Life/Mana/ES cost on a cooldown skill", function()
		-- Blink: cooldown spell with no life cost of its own
		local out = calc("Blink 20/0  1\nAtziri's Impatience 1/0  1", "BlinkPlayer")
		assert(out.LifeCost > 0, "life sacrifice must produce a non-zero life cost")
		assert.are.equals(m_ceil(25 * out.Life / 100), out.LifeCost)
		assert.are.equals(m_ceil(25 * (out.EnergyShield or 0) / 100), out.ESCost or 0)
		-- mana cost rose by the 25%-of-max-mana portion (Blink's own mana cost is small)
		assert(out.ManaCost >= m_ceil(25 * out.Mana / 100), "mana cost must include the mana portion")
	end)

	it("leaves a cooldown skill without the support cost-free", function()
		local out = calc("Blink 20/0  1", "BlinkPlayer")
		assert.are.equals(0, out.LifeCost or 0)
	end)

	it("charges Extraction as a per-use 10%-of-max Life cost that leaves mana cost alone", function()
		-- Spark: damaging spell, mana cost but no life cost; Extraction sacrifices 10% of Life
		local out = calc("Spark 20/0  1\nExtraction 1/0  1", "SparkPlayer")
		assert.are.equals(m_ceil(10 * out.Life / 100), out.LifeCost)
		-- sacrifice is life-only: a bare Spark's mana cost is the whole mana cost
		newBuild()
		local base = calc("Spark 20/0  1", "SparkPlayer")
		assert.are.equals(base.ManaCost or 0, out.ManaCost or 0, "sacrifice is life-only")
	end)

	it("scales the sacrificed life with the life pool", function()
		local without = calc("Blink 20/0  1\nAtziri's Impatience 1/0  1", "BlinkPlayer")
		newBuild()
		local with = calc("Blink 20/0  1\nAtziri's Impatience 1/0  1", "BlinkPlayer", "+100 to maximum Life")
		assert(with.Life > without.Life)
		assert.are.equals(m_ceil(25 * with.Life / 100), with.LifeCost)
		assert(with.LifeCost > without.LifeCost, "the 25% life cost must rise with the pool")
	end)
end)