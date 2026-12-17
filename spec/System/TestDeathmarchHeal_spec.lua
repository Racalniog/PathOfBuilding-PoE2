-- Deathmarch minion-on-death heal (D-014 inc 18.8, expose-only). The support gem (requireSkillTypes
-- Minion + Persistent) heals nearby allied minions for a share of their life when a supported minion
-- dies. Expose-only event-rate term: heal% x the configured minion death rate, in "% of a nearby
-- minion's life healed per second" — no nearby-geometry model, no minion life pool, ailment
-- removal not modelled. Feeds no scoring channel (ponytail in CalcPerform names the ceiling).
describe("TestDeathmarchHeal", function()
	before_each(function()
		newBuild()
	end)

	local function setup(group, config)
		build.skillsTab:PasteSocketGroup(group)
		build.mainSocketGroup = 1
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("exposes the heal share scaled by the configured death rate", function()
		local output, env = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nDeathmarch 1/0 1\n", {
			useApproximations = true, approxMinionDeathsPerSecond = 2,
		})
		-- The heal stat lands on the supported minion skill via the support gem.
		local ms = env.player.mainSkill
		assert.are.equals(25, ms.skillModList:Sum("BASE", ms.skillCfg, "MinionOnDeathHealLifePct"))
		assert.are.equals(30, ms.skillModList:Sum("BASE", ms.skillCfg, "MinionOnDeathHealRadius"))
		-- 25% of a nearby minion's life per death x 2 deaths/s = 50 %/s.
		assert.are.near(50, output.DeathmarchLifeHealPctPerSecond, 1e-9)
	end)

	it("scales linearly with the configured minion death rate", function()
		local output = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nDeathmarch 1/0 1\n", {
			useApproximations = true, approxMinionDeathsPerSecond = 5,
		})
		-- 25% x 5 deaths/s = 125 %/s.
		assert.are.near(125, output.DeathmarchLifeHealPctPerSecond, 1e-9)
	end)

	it("is nil when the approximations are off", function()
		local output = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nDeathmarch 1/0 1\n", {
			useApproximations = false,
		})
		assert.is_nil(output.DeathmarchLifeHealPctPerSecond)
	end)
end)