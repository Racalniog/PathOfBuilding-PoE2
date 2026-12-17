-- Caltrops hazard DPS term (1.0.0 [NEEDS OFFICIAL CONFIRMATION]).
-- Trail of Caltrops (persistent spirit buff, socketed) + the CaltropsTriggerShare config
-- (default 0 = excluded). The trigger rate is dodge-driven and PoB has no dodge-rate model,
-- so the share absorbs dodge rate x scatters per dodge x enemy encounter rate x active cap.
-- See docs/archive/calculationGapsPlan.md (A4 build path) and the CalcOffence ponytail note.
describe("TestCaltrops", function()
	before_each(function()
		newBuild()
	end)

	local function setup(share, withCaltrops)
		-- One gem per socket group: a group holding two active skills does not socket the first
		-- (the buff would become the main skill); Punch in its own group keeps it the main skill.
		build.skillsTab:PasteSocketGroup("skillId:MeleeUnarmedPlayer Punch 1/0  1")
		if withCaltrops ~= false then
			build.skillsTab:PasteSocketGroup("Trail of Caltrops 20/0  1")
		end
		build.configTab.input.multiplierCaltropsTriggerShare = share
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("emits no Caltrops DPS with the default share of 0", function()
		local output = setup(0)
		assert.is_true(output.CaltropsDPS == nil or output.CaltropsDPS == 0)
	end)

	it("emits Caltrops DPS scaled by the share while the buff is socketed", function()
		local fifty = setup(50)
		assert.is_true(fifty.CaltropsDPS and fifty.CaltropsDPS > 0)
		local hundred = setup(100)
		assert.are.near(2 * fifty.CaltropsDPS, hundred.CaltropsDPS, 1e-6)
	end)

	it("emits no Caltrops DPS without the buff socketed even with a share", function()
		local output = setup(50, false)
		assert.is_true(output.CaltropsDPS == nil or output.CaltropsDPS == 0)
	end)
end)