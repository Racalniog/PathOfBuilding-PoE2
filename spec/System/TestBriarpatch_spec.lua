-- Thorny Ground DPS term (1.0.0 [NEEDS OFFICIAL CONFIRMATION]).
-- Briarpatch (persistent spirit buff, socketed) + the BriarpatchGroundShare config
-- (default 0 = excluded). The store rate / patch uptime / enemy coverage have no PoB
-- model, so the share absorbs store rate x cap x patch uptime x enemy coverage x
-- moving-enemy share. See docs/archive/calculationGapsPlan.md (A5 build path) and the
-- CalcOffence ponytail note.
describe("TestBriarpatch", function()
	before_each(function()
		newBuild()
	end)

	local function setup(share, withBriarpatch)
		-- One gem per socket group: a group holding two active skills does not socket the first
		-- (the buff would become the main skill); Punch in its own group keeps it the main skill.
		build.skillsTab:PasteSocketGroup("skillId:MeleeUnarmedPlayer Punch 1/0  1")
		if withBriarpatch ~= false then
			build.skillsTab:PasteSocketGroup("Briarpatch 20/0  1")
		end
		build.configTab.input.multiplierBriarpatchGroundShare = share
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("emits no Thorny Ground DPS with the default share of 0", function()
		local output = setup(0)
		assert.is_true(output.ThornyGroundDPS == nil or output.ThornyGroundDPS == 0)
	end)

	it("emits Thorny Ground DPS scaled by the share while the buff is socketed", function()
		local fifty = setup(50)
		assert.is_true(fifty.ThornyGroundDPS and fifty.ThornyGroundDPS > 0)
		local hundred = setup(100)
		assert.are.near(2 * fifty.ThornyGroundDPS, hundred.ThornyGroundDPS, 1e-6)
	end)

	it("emits no Thorny Ground DPS without the buff socketed even with a share", function()
		local output = setup(50, false)
		assert.is_true(output.ThornyGroundDPS == nil or output.ThornyGroundDPS == 0)
	end)
end)