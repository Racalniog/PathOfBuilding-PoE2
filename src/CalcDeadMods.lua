-- Dead-mod census: mod names ModParser declares but nothing queries while the 5.0 proof-harness
-- fixtures run. Records every string argument passed to ModStore's public query methods (the
-- fixtures run from the harness spec itself through a busted stub, so nothing is duplicated here),
-- then diffs against the universe: every name in Data/ModCache plus ModParser's modNameList
-- vocabulary. A dead name is a candidate for a missing consumer, not a confirmed dead mod: names
-- built at run time (damageType.."DamageGainAs".., attribute pairs) never appear as literals, and
-- GetStat's stat names count as queries, which errs towards fewer dead names.
--   python OptimizeBuild.py --deadmods [out.tsv]
--   python OptimizeBuild.py --deadmods --selftest
local outPath = arg and arg[1]
local selftest = outPath == "--selftest"
local realPrint = print
print = function() end
dofile("HeadlessWrapper.lua")
print = realPrint
newBuild()

-- 1. Wrap the query surface. Inheritance copies methods at class-definition time, so ModDB/ModList
-- carry their own copies of ModStore's; wrapping every registered class covers the whole family.
local queryMethods = { "Sum", "More", "Flag", "Override", "List", "Tabulate", "Max", "Combine",
	"SumPositiveValues", "SumNegativeValues", "HasMod", "GetStat" }
local recorded = { }
local wrapped = 0
for _, class in pairs(common.classes) do
	for _, method in ipairs(queryMethods) do
		local orig = class[method]
		if type(orig) == "function" then
			class[method] = function(self, ...)
				for i = 1, select("#", ...) do
					local v = select(i, ...)
					if type(v) == "string" then recorded[v] = true end
				end
				return orig(self, ...)
			end
			wrapped = wrapped + 1
		end
	end
end

-- 2. Universe part 1: ModCache names (deep walk; conditions carry no name). Each cache line counts
-- once per name it contains, so the line counts say how much data a name covers.
local cache = LoadModule("Data/ModCache")
local universe, cacheLines = { }, { }
for _, entry in pairs(cache) do
	local names = { }
	local function walk(t)
		if type(t) ~= "table" then return end
		if type(t.name) == "string" and not names[t.name] then
			names[t.name] = true
			universe[t.name] = true
		end
		for _, v in pairs(t) do walk(v) end
	end
	walk(entry)
	for name in pairs(names) do cacheLines[name] = (cacheLines[name] or 0) + 1 end
end

-- 3. Universe part 2: ModParser's modNameList vocabulary. The list is local to the module, so
-- text-scan it: ["keyword"] = "Name" or ["keyword"] = { "A", "B" } entries up to the closing brace.
local parserNames = { }
local inList = false
for line in io.lines("Modules/ModParser.lua") do
	if inList then
		if line:match("^}") then
			inList = false
		else
			local rhs = line:match("^%s*%[[^%]]+%]%s*=%s*(.+)$")
			if rhs then
				for name in rhs:gmatch("\"([^\"]+)\"") do
					parserNames[name] = true
					universe[name] = true
				end
			end
		end
	elseif line:match("^local modNameList = {") then
		inList = true
	end
end

local function deadOf(universe, recorded)
	local dead = { }
	for name in pairs(universe) do
		if not recorded[name] then dead[#dead + 1] = name end
	end
	return dead
end

if selftest then
	assert(wrapped >= 3, "query methods not wrapped on the ModStore family")
	-- The wrapper records before calling through, so a nil-self call still proves the recording
	local ok = pcall(common.classes.ModStore.Sum, nil, "MORE", nil, "SelftestProbeName")
	assert(recorded.SelftestProbeName, "wrapped query did not record its name argument")
	assert(universe.Armour, "ModCache name extraction missed a known name")
	assert(universe.Str, "modNameList extraction missed a known name")
	local probe = deadOf({ AliveName = true, DeadName = true }, { AliveName = true })
	assert(#probe == 1 and probe[1] == "DeadName", "dead set computation wrong")
	realPrint("selftest ok")
	return
end

-- 4. Run the 5.0 proof-harness fixtures through a busted stub: the spec registers describe/it/
-- hooks, we execute them in order. Fixture failures abort the census (the harness is green at HEAD).
-- Lua functions can't carry fields, so the stub swaps in a callable table (busted does the same)
local realAssert = assert
assert = setmetatable({
	is_true = function(x, msg) realAssert(x, msg or "expected true") end,
	is_nil = function(x, msg) if x ~= nil then realAssert(false, msg or ("expected nil, got " .. tostring(x))) end end,
	is_truthy = function(x, msg) realAssert(x, msg or "expected truthy") end,
	are = { },
}, { __call = function(_, ...) return realAssert(...) end })
assert.are.equals = function(expected, actual, msg)
	if expected ~= actual then
		realAssert(false, msg or string.format("expected %s, got %s", tostring(expected), tostring(actual)))
	end
end
local befores, afters, its = { }, { }, { }
_G.describe = function(_, fn) fn() end
_G.before_each = function(fn) table.insert(befores, fn) end
_G.after_each = function(fn) table.insert(afters, fn) end
_G.it = function(_, fn) table.insert(its, fn) end
print = function() end
dofile("../spec/System/TestBuildOptimizerHarness_spec.lua")
for _, fn in ipairs(its) do
	for _, hook in ipairs(befores) do hook() end
	fn()
	for _, hook in ipairs(afters) do hook() end
end
print = realPrint
assert(#its == 5, "harness fixtures not registered: " .. #its)

-- 5. Report
local dead = deadOf(universe, recorded)
table.sort(dead, function(a, b)
	local la, lb = cacheLines[a] or 0, cacheLines[b] or 0
	return la ~= lb and la > lb or la == lb and a < b
end)
local deadCacheLines = 0
local nUniverseCache, nUniverseParser = 0, 0
for name in pairs(universe) do
	if cacheLines[name] then nUniverseCache = nUniverseCache + 1 end
	if parserNames[name] then nUniverseParser = nUniverseParser + 1 end
end
local nRecorded, nUniverse = 0, 0
for _ in pairs(recorded) do nRecorded = nRecorded + 1 end
for _ in pairs(universe) do nUniverse = nUniverse + 1 end
for _, entry in ipairs(dead) do deadCacheLines = deadCacheLines + (cacheLines[entry] or 0) end

realPrint(string.format("universe: %d names (%d in ModCache, %d in modNameList, %d both)",
	nUniverse, nUniverseCache, nUniverseParser, nUniverseCache + nUniverseParser - nUniverse))
realPrint(string.format("recorded query names: %d (incl. modType strings)", nRecorded))
realPrint(string.format("dead candidates: %d names, %d ModCache lines covered", #dead, deadCacheLines))
realPrint("== Dead-mod candidates by ModCache lines ==")
for i = 1, math.min(30, #dead) do
	local name = dead[i]
	realPrint(string.format("%-40s %4d lines  %s", name, cacheLines[name] or 0,
		parserNames[name] and "modNameList" or "-"))
end
realPrint("== Plan candidates (calculationGapsPlan.md static scan) ==")
for _, name in ipairs({ "ExplodeMod", "PhysicalDamageTakenFromAttacks", "FreezeThreshold",
		"LowManaPercentage", "ManaCostAsPhysical", "LifeCostEfficiency", "TrapDuration" }) do
	local status = recorded[name] and "queried (alive)"
		or universe[name] and "DEAD candidate"
		or "not in universe"
	realPrint(string.format("%-40s %s", name, status))
end

if outPath then
	local f = assert(io.open(outPath, "w"))
	for _, name in ipairs(dead) do
		f:write(name, "\t", cacheLines[name] or "-", "\t", parserNames[name] and "yes" or "-", "\n")
	end
	f:close()
	realPrint("Dead-mod names written to " .. outPath)
end