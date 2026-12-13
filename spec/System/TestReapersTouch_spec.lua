-- Assassin "Reaper's Touch" (1.0.0 notable): parse-level pins for both stat lines.
--
-- Line 1 "Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies" is recognised but
-- unsupported — no engine stat consumes a Reaper's Touch stack count (nil intercept in
-- ModParser; the node must parse clean so the second line is not combine-swallowed).
-- Line 2 "15% more Damage against Rare and Unique enemies" must parse as Damage MORE 15 gated
-- on the enemy being Rare or Unique (ActorCondition tag). The gate mechanism itself is
-- engine-shared infra (same tag as cull/jewel affixes); what was fragile — and what this spec
-- pins — is the parse layer: the remainder/combine-swallow bug class (see Nightguard spec).
describe("Reaper's Touch stat lines", function()
	before_each(function()
		newBuild()
		LoadModule("Modules/ModTools") -- sets the global modLib
	end)

	it("recognises the stack line as unsupported (clean parse, no mods, no remainder)", function()
		local list, extra = modLib.parseMod("Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies")
		assert.is_nil(extra)
		assert.equals(0, list and #list or -1)
	end)

	it("parses the damage line as MORE gated on a rare or unique enemy", function()
		local list, extra = modLib.parseMod("15% more Damage against Rare and Unique enemies")
		assert.is_nil(extra)
		assert.equals(1, #list)
		local mod = list[1]
		assert.equals("Damage", mod.name)
		assert.equals("MORE", mod.type)
		assert.equals(15, mod.value)
		assert.is_true(modLib.hasTag(mod, { type = "ActorCondition", actor = "enemy", var = "RareOrUnique" }),
			"damage line must be gated on the enemy being rare or unique")
	end)
end)
