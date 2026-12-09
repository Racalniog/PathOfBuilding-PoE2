-- Periodic charge spends, expose-only (D-014 inc 18.5). Charge Regulation (persistent spirit-
-- reservation buff) drains one Frenzy + one Power + one Endurance charge every X ms while active;
-- Oil Barrage's empowered channel drains one Power charge every X ms while channeling with charges
-- available. The term only exposes the steady drain rate (outputs + breakdown); it does not feed
-- the charge-economy average (branch B, not built).
describe("TestPeriodicChargeSpend", function()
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
		return build.calcsTab.mainOutput
	end

	it("exposes the Charge Regulation drain rate from its spend interval", function()
		-- Charge Regulation 1: consume_frenzy_power_and_endurance_charge_every_x_ms = 10000,
		-- i.e. 3 charges per 10 s = 0.3 charges/s.
		local output = setup("Charge Regulation 1/0 1\n", { useApproximations = true })
		assert.are.near(0.3, output.ChargeRegulationChargeDrain, 1e-9)
	end)

	it("exposes the Oil Barrage empowered-channel power drain rate", function()
		-- Oil Barrage needs a talisman (wyvern shapeshift), else the skill is weapon-disabled and
		-- its stat set never builds.
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nChangeling Talisman\n")
		build.itemsTab:AddDisplayItem()
		-- Oil Barrage: electric_spit_empowered_channel_consume_power_charge_per_X_ms = 1500,
		-- i.e. 1 power charge per 1.5 s = 0.666... power/s (potential rate while the channel runs).
		local output = setup("Oil Barrage 1/0 1\n", { useApproximations = true })
		assert.are.near(1000 / 1500, output.EmpoweredChannelPowerDrain, 1e-9)
	end)

	it("exposes nothing with approximations off", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nChangeling Talisman\n")
		build.itemsTab:AddDisplayItem()
		local output = setup("Charge Regulation 1/0 1\nOil Barrage 1/0 1\n", { })
		assert.is_nil(output.ChargeRegulationChargeDrain)
		assert.is_nil(output.EmpoweredChannelPowerDrain)
	end)
end)