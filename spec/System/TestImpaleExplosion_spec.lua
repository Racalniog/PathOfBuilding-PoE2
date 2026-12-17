-- 1.0.0 impale explosion [NEEDS OFFICIAL CONFIRMATION; source: 1.0 mirror EN L819-823 / CN L813-817].
-- Extracting Impale from a Poisoned enemy explodes for secondary Physical damage equal to the stored
-- Impale damage (all stacks), unaffected by damage modifiers. PoB approximates the fraction of
-- extractions that occur while the enemy is Poisoned via the share config (default 0).
describe("TestImpaleExplosion", function()
	before_each(function()
		newBuild()
	end)

	local function setup(customMods, config)
		build.skillsTab:PasteSocketGroup("skillId:MeleeUnarmedPlayer Punch 1/0  1")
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
	local impaleConfig = { conditionEnemyPoisoned = true, multiplierImpalesOnEnemy = 5 }

	it("adds no explosion DPS with the default share of 0", function()
		local output = setup(impale, impaleConfig)
		assert.are.equals(0, output.ImpaleExplosionDamage)
		assert.is.True(output.ImpaleExplosionDPS == nil or output.ImpaleExplosionDPS == 0)
		-- sanity: the 1.0 stored-damage export works, and the inflicting skill is not credited
		-- (F1a / D-073: other skills' Attack Hits extract the impale)
		assert.is.True(output.ImpaleStoredPerImpale and output.ImpaleStoredPerImpale > 0)
		assert.are.equals(0, output.ImpaleDPS)
	end)

	it("scales the explosion with the inflicting skill's physical hit", function()
		local base = setup(impale, { conditionEnemyPoisoned = true, multiplierImpalesOnEnemy = 5, multiplierImpaleExplosionShare = 100 })
		local doubled = setup(impale .. "\n100% increased physical damage", { conditionEnemyPoisoned = true, multiplierImpalesOnEnemy = 5, multiplierImpaleExplosionShare = 100 })
		assert.are.near(2 * base.ImpaleExplosionDPS, doubled.ImpaleExplosionDPS, 1e-6)
	end)

	it("scales explosion DPS with the configured share while the enemy is Poisoned", function()
		local half = setup(impale, { conditionEnemyPoisoned = true, multiplierImpalesOnEnemy = 5, multiplierImpaleExplosionShare = 50 })
		assert.is.True(half.ImpaleExplosionDPS and half.ImpaleExplosionDPS > 0)
		local full = setup(impale, { conditionEnemyPoisoned = true, multiplierImpalesOnEnemy = 5, multiplierImpaleExplosionShare = 100 })
		assert.are.near(2 * half.ImpaleExplosionDPS, full.ImpaleExplosionDPS, 1e-6)
	end)

	it("uses the 1.0 default of 20 stacks when the config is unset", function()
		-- [NEEDS OFFICIAL CONFIRMATION; source: 1.0 mirror EN L819 / CN L813 "default maximum number of Impale stacks is now 20 was 60"]
		local output = setup(impale, { conditionEnemyPoisoned = true })
		assert.are.equals(20, output.ImpaleStacks)
		assert.are.equals(20, output.ImpaleStacksMax)
	end)

	it("adds no explosion DPS against a non-Poisoned enemy even with a share", function()
		local output = setup(impale, { multiplierImpalesOnEnemy = 5, multiplierImpaleExplosionShare = 50 })
		assert.are.equals(0, output.ImpaleExplosionDamage)
		assert.is.True(output.ImpaleExplosionDPS == nil or output.ImpaleExplosionDPS == 0)
	end)
end)