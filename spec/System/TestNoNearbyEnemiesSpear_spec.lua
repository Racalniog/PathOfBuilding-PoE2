describe("TestNoNearbyEnemiesSpear", function()
	before_each(function()
		newBuild()
	end)

	-- parseModCache is filled from src/Data/ModCache.lua at boot, so a stale literal for this
	-- line would make the new pattern dead code; this spec is also the regression guard for
	-- the surgical cache deletion (remove_noenemies_cache.py).
	it("parses the increased line as a condition-gated Damage mod", function()
		local mods, extra = modLib.parseMod("40% increased Projectile Damage with Spears while there are no Enemies within 3m")
		assert.is_truthy(mods, "expected mods")
		assert.is_true(extra == nil or extra == "", "expected no extra, got: " .. tostring(extra))
		assert.are.equals(1, #mods)
		local mod = mods[1]
		assert.are.equals("Damage", mod.name)
		assert.are.equals("INC", mod.type)
		assert.are.equals(40, mod.value)
		-- distinct powers of two, so addition is the bitwise or
		assert.are.equals(ModFlag.Hit + ModFlag.Projectile + ModFlag.Spear, mod.flags)
		local hasCondition = false
		for i = 1, #mod do
			local tag = mod[i]
			if type(tag) == "table" and tag.type == "Condition" and tag.var == "NoNearbyEnemies" then
				hasCondition = true
			end
		end
		assert.is_true(hasCondition, "expected a NoNearbyEnemies condition tag")
	end)

	it("parses the reduced line as a negative Damage mod", function()
		local mods, extra = modLib.parseMod("40% reduced Projectile Damage with Spears while there are no Enemies within 3m")
		assert.is_truthy(mods)
		assert.is_true(extra == nil or extra == "")
		assert.are.equals(-40, mods[1].value)
	end)
end)