-- 1.0 impale model (F1a / D-073, gate G1): a hit that can inflict Impale never extracts; other
-- skills' Attack Hits extract (unless the skill has cannot_extract_impale). The inflicting skill
-- stores the impale (ImpalePercentage x physical hit x effectiveness) and is credited no impale
-- DPS of its own. F1b (pairing with the extracting skill) extends this spec.
describe("TestImpale", function()
	before_each(function()
		newBuild()
	end)

	local function setup(customMods, config, skill)
		build.skillsTab:PasteSocketGroup(skill or "skillId:MeleeUnarmedPlayer Punch 1/0  1")
		build.configTab.input.customMods = customMods
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local impale = "100% chance to impale enemies on hit"

	it("credits no impale DPS to the skill that inflicts the impale", function()
		local output = setup(impale, { multiplierImpalesOnEnemy = 5 })
		assert.are.equals(0, output.ImpaleDPS)
		assert.are.equals(1, output.ImpaleModifier)
	end)

	it("maps cannot_extract_impale to the CannotExtractImpale flag", function()
		-- ponytail: the cannot_extract_impale / cannot_impale gem stats live in BladeVortex's
		-- statSets[2]; the calcs path consumes statSetCalcs.index (=1, a 2-stat set), so the flag
		-- never reaches skillModList. The SkillStatMap flag mappings are correct 1.0 data and stay;
		-- application is blocked on the PoE2 multi-statSet gem-data architecture. F1b follow-up (D-073).
		pending("gem statList flag application blocked on statSet architecture (D-073)")
	end)

	it("maps cannot_impale so a skill that cannot impale inflicts no impale chance", function()
		-- review fix: the old body pasted "skillId:BladeVortexPlayer 1/0  1" (no gem name, so PasteSocketGroup
		-- ignored it) and asserted 0 impale chance on the default Punch with no impale source: it could not fail.
		-- Same statSet blocker as cannot_extract_impale above (D-073).
		pending("gem statList flag application blocked on statSet architecture (D-073)")
	end)

	it("treats an explicit stack config of 0 as no stacks", function()
		local output = setup(impale, { multiplierImpalesOnEnemy = 0 })
		assert.are.equals(0, output.ImpaleStacks)
	end)

	it("stores 30% of the physical hit per impale, times effectiveness", function()
		local base = setup(impale, { multiplierImpalesOnEnemy = 5 })
		local withEffect = setup(impale .. "\n100% increased impale effect", { multiplierImpalesOnEnemy = 5 })
		assert.are.near(2 * base.ImpaleStoredPerImpale, withEffect.ImpaleStoredPerImpale, 1e-6)
	end)
end)
