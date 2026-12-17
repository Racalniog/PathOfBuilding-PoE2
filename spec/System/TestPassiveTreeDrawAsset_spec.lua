-- Regression for the 1.0-tree class-background crash:
-- "DrawImage() argument 10: expected integer, got nil" on New build.
-- 1.0 tree class backgrounds are spriteMap entries ({found, handle, width,
-- height, [1..4]} — no [5]); the drawing helpers passed data[5] (the optional
-- stack index) unconditionally, so the nil landed in the integer slot.
local viewClass
local recorded
local stubs = {}

local function stubGlobal(name, fn)
	stubs[name] = { old = _G[name], new = fn }
	_G[name] = fn
end

local function restoreStubs()
	for name, s in pairs(stubs) do
		_G[name] = s.old
	end
	stubs = {}
end

describe("PassiveTreeView draw helpers handle optional stack index", function()
	before_each(function()
		LoadModule("Classes/PassiveTreeView")
		viewClass = common.classes.PassiveTreeView
		recorded = nil
		stubGlobal("DrawImage", function(...)
			recorded = { n = select("#", ...), args = { ... } }
		end)
		stubGlobal("DrawImageQuad", function(...)
			recorded = { n = select("#", ...), args = { ... } }
		end)
		stubGlobal("GetTime", function() return 0 end)
		stubGlobal("main", { showAnimations = false })
	end)

	after_each(function()
		restoreStubs()
	end)

	local function quadData(extra)
		local data = { found = true, handle = {}, width = 100, height = 100, [1] = 0, [2] = 0, [3] = 1, [4] = 1 }
		if extra then
			for k, v in pairs(extra) do data[k] = v end
		end
		return data
	end

	it("DrawAsset draws a sprite quad (no stack index) with the default stack index 1", function()
		-- upstream 1.0 resolves the nil stack index by defaulting to 1 (data[5] or 1), never nil
		viewClass:DrawAsset(quadData(), 0, 0, 1)
		assert.are.equal(10, recorded.n)
		assert.are.equal(1, recorded.args[10])
	end)

	it("DrawAsset passes the stack index when the asset carries one", function()
		viewClass:DrawAsset(quadData({ [5] = 3 }), 0, 0, 1)
		assert.are.equal(10, recorded.n)
		assert.are.equal(3, recorded.args[10])
	end)

	it("DrawAsset keeps the single-value form for number-coord assets", function()
		local data = { found = true, handle = {}, width = 100, height = 100, [1] = 7 }
		viewClass:DrawAsset(data, 0, 0, 1)
		assert.are.equal(6, recorded.n)
		assert.are.equal(7, recorded.args[6])
	end)

	it("DrawQuadAndRotate draws 4-element data without a nil stack index", function()
		local data = quadData()
		viewClass:DrawQuadAndRotate(data, 0, 0, 0, function(x, y) return x, y end)
		assert.are.equal(17, recorded.n)
		assert.is_nil(recorded.args[18])
	end)

	it("DrawQuadAndRotate passes the stack index for 5-element data", function()
		local data = quadData({ [5] = 2 })
		viewClass:DrawQuadAndRotate(data, 0, 0, 0, function(x, y) return x, y end)
		assert.are.equal(18, recorded.n)
		assert.are.equal(2, recorded.args[18])
	end)

	it("DrawImageRotated (no animations) unpacks 4-element data to 9 args", function()
		local data = quadData()
		viewClass:DrawImageRotated({}, 0, 0, 10, 10, 0, data)
		assert.are.equal(9, recorded.n)
	end)
end)