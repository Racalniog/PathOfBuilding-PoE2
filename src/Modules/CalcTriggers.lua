-- Path of Building
--
-- Module: Calc Triggers
-- Performs trigger rate calculations
--

---@class Calcs
local calcs = require("Modules.CalcBase")

local ipairs = ipairs
local t_insert = table.insert
local t_remove = table.remove
local m_min = math.min
local m_max = math.max
local m_floor = math.floor
local m_ceil = math.ceil
local m_sqrt = math.sqrt
local s_format = string.format
local m_huge = math.huge

-- Mods a skill that triggers others grants to the skills it triggers, such as from its quality or supports
---@param skill ActiveSkill
---@param triggerSkill ActiveSkill
local function addTriggerSkillMods(skill, triggerSkill)
	local source = "Skill:" .. triggerSkill.activeEffect.grantedEffect.id
	for _, value in ipairs(triggerSkill.skillModList:List(triggerSkill.skillCfg, "TriggeredSkillMod")) do
		local mod = value.mod
		skill.skillModList:NewMod(mod.name, mod.type, mod.value, mod.source or source, mod.flags, mod.keywordFlags, unpack(mod))
	end
end

local function isTriggered(skill)
	return skill.skillData.triggeredByUnique or skill.skillData.triggered or skill.skillTypes[SkillType.InbuiltTrigger] or skill.skillTypes[SkillType.Triggered] or skill.activeEffect.grantedEffect.triggered or (skill.activeEffect.srcInstance and skill.activeEffect.srcInstance.triggered)
end

local dmgTypeList = {"Physical", "Lightning", "Cold", "Fire", "Chaos"}

---@param env Env
---@param skill ActiveSkill
---@return table<string, boolean>
local function getSkillFlags(env, skill)
	local statSet = env.mode == "CALCS" and skill.activeEffect.statSetCalcs or skill.activeEffect.statSet
	return statSet and statSet.skillFlags or {}
end

-- PoE2 Meta gems
--
-- A meta gem accumulates Energy from its own condition and triggers every skill
-- socketed alongside it once Energy reaches maximum while discarding excess energy.
-- Maximum Energy is the sum of the Energy cost of each socketed skill, which is
-- derived from that skill's total cast time.

-- Energy cost of a single skill socketed in a meta gem.
-- Modifiers to Total cast time count double towards the cost.
---@param skill ActiveSkill
---@return number
local function calcSocketedSkillEnergy(skill)
	local energyPerSecond = 1000 / skill.skillData.energyPerCastTimeMs
	local baseCastTime = skill.activeEffect.grantedEffect.castTime or 0
	local addedCastTime = skill.skillModList:Sum("BASE", skill.skillCfg, "TotalCastTime")
	return baseCastTime * energyPerSecond + addedCastTime * energyPerSecond * 2
end

-- The meta gem driving the skill currently being calculated
---@param env Env
---@param actor Actor
---@return ActiveSkill?
local function findMetaGemSkill(env, actor)
	local srcInstance = actor.mainSkill.triggeredBy.srcInstance
	for _, skill in ipairs(env.player.activeSkillList) do
		if skill.skillTypes[SkillType.Meta] and skill.socketGroup == actor.mainSkill.socketGroup and skill.activeEffect.srcInstance == srcInstance then
			return skill
		end
	end
end

-- Total Energy needed for one trigger, and the skills that will be triggered.
-- Invocations store up to their own maximum Energy and spend the socketed skills' total on each trigger
---@param env Env
---@param metaSkill ActiveSkill
---@param breakdown string[]?
---@return number maxEnergy
---@return ActiveSkill[] triggeredSkills
local function calcMaxEnergy(env, metaSkill, breakdown)
	local isInvocation = metaSkill.skillTypes[SkillType.Invocation]
	local maxEnergy = not isInvocation and metaSkill.skillData.maxEnergy or 0
	local triggeredSkills = {}
	for _, skill in ipairs(env.player.activeSkillList) do
		if skill.socketGroup == metaSkill.socketGroup and skill.skillData.energyPerCastTimeMs and not getSkillFlags(env, skill).disable then
			t_insert(triggeredSkills, skill)
			if metaSkill.skillData.maxEnergyFromSocketedSkills or isInvocation then
				local energy = calcSocketedSkillEnergy(skill)
				maxEnergy = maxEnergy + energy
				if breakdown then
					t_insert(breakdown, s_format("+ %.0f ^8(%s)", energy, skill.activeEffect.grantedEffect.name))
				end
			end
		end
	end
	return maxEnergy, triggeredSkills
end

---@param skill ActiveSkill
local function canHit(skill)
	return skill.skillTypes[SkillType.Attack] or skill.skillTypes[SkillType.Damage]
end

---@param output Output
---@param kind "StoredCritAvg"|"StoredCombinedAvg"
---@return number
local function sumDamageTypes(output, kind)
	local total = 0
	for _, damageType in ipairs(dmgTypeList) do
		total = total + (output[damageType .. kind] or 0)
	end
	return total
end

-- Hit damage before mitigation, as used for ailments.
---@param output Output
---@param kind "StoredCritAvg"|"StoredCombinedAvg"
---@param skillData table<string, any>
---@return number
local function unmitigatedDamage(output, kind, skillData)
	if output.MainHand or output.OffHand then
		local mainHand = output.MainHand and sumDamageTypes(output.MainHand, kind) or 0
		local offHand = output.OffHand and sumDamageTypes(output.OffHand, kind) or 0
		if mainHand > 0 and offHand > 0 and not skillData.combinesHitsWhenDualWielding then
			return (mainHand + offHand) / 2
		end
		return mainHand + offHand
	end
	return sumDamageTypes(output, kind)
end

---@param env Env
---@return number
local function getMonsterPower(env)
	return env.modDB:Override(nil, "MonsterPower") or env.modDB:Sum("BASE", nil, "MonsterPower")
end

---@alias MetaGemEnergyFunc fun(env: Env, actor: Actor, metaData: table<string, any>, energyMult: number, maxEnergy: number, config: MetaGemConfig, capacity: number?): energyPerEvent: number?, eventRate: number?, source: ActiveSkill?, breakdown: string[]?, sourceEnergyMult: number?

---@class MetaGemConfig
---@field eventName string What gains the Energy, used in breakdowns
---@field energy MetaGemEnergyFunc? Energy per event, events per second, and the skill causing them if any. No Energy means no source was found
---@field energyStat string? hitEnergy: skillData key of the meta gem's Energy per Monster Power
---@field onCrit boolean? hitEnergy: only Critical Hits generate Energy
---@field sourceCond (fun(skill: ActiveSkill): boolean?)? hitEnergy: which skills can generate Energy
---@field keepExcessEnergy boolean? Energy beyond maximum counts towards the next trigger instead of being discarded
---@field allowFakeHit boolean? hitEnergy: skills that only inflict Ailments as though Hitting can generate Energy
---@field approximation boolean? Fork: modelled only with Use approximations on (an input of the configuration is the event rate)
---@field sourceEnergy (fun(env: Env, cachedData: CachedSkillData, metaData: table<string, any>, config: MetaGemConfig, maxAward: number?): number?, number?, string[]?)? hitEnergy: Energy per event and events per second for a source, defaults to Energy from hit damage. maxAward caps the base Energy of each event

-- Energy gained from our own hits scales with the share of the enemy's Ailment Threshold
-- the hit deals, so harder hits generate more
---@param env Env
---@param cachedData CachedSkillData
---@param metaData table<string, any>
---@param config MetaGemConfig
---@param maxAward number?
---@return number? energyPerHit
---@return number? hitRate
local function calcHitEnergy(env, cachedData, metaData, config, maxAward)
	local output = cachedData.Env.player.output
	local rate = (cachedData.HitSpeed or cachedData.Speed or 0) * (output.DpsMultiplier or 1)
	if config.onCrit then
		-- Critical Hit chance already accounts for missing
		rate = rate * (output.CritChance or 0) / 100
	else
		rate = rate * (output.HitChance or 100) / 100
	end
	local damage = unmitigatedDamage(output, config.onCrit and "StoredCritAvg" or "StoredCombinedAvg", cachedData.ActiveSkill.skillData)
	local power = getMonsterPower(env)
	-- Base Energy per hit is capped at Monster Power
	return m_min(metaData[config.energyStat] * power * damage / output.EnemyAilmentThreshold, power, maxAward or m_huge), rate
end

-- Sustained Freezes per second from evenly spaced hits. A Frozen target gains no buildup. Each Freeze resets
-- buildup and adds a penalty that lasts its full duration, dividing buildup by 1 + the sum of active penalties
---@param hitRate number
---@param buildup number Freeze buildup per hit against the unmodified threshold, in percent
---@param frozenTime number
---@return number
local function calcFreezeRate(hitRate, buildup, frozenTime)
	local penalty = data.gameConstants.FreezeThresholdModifier / 100
	local penaltyDuration = data.gameConstants.FreezeModifierDuration
	-- We skip the first Freezes, where fewer penalties stack so that we can measure the sustained
	-- freeze rate
	local skippedFreezes, measuredFreezes = 32, 32
	local expiries = {}
	local hit, measureStart = 0, 0
	for freeze = 1, skippedFreezes + measuredFreezes do
		if freeze == skippedFreezes + 1 then
			measureStart = hit
		end
		t_insert(expiries, hit / hitRate + penaltyDuration)
		hit = hit + m_max(m_ceil(frozenTime * hitRate - 1e-9), 1)
		local total = 0
		while true do
			while expiries[1] and expiries[1] * hitRate <= hit + 1e-9 do
				t_remove(expiries, 1)
			end
			local perHit = buildup / (1 + penalty * #expiries)
			local needed = m_ceil((100 - total) / perHit - 1e-9)
			-- Hits before the next penalty expires all use the same threshold
			local available = expiries[1] and m_ceil(expiries[1] * hitRate - hit - 1e-9) or m_huge
			if needed <= available then
				hit = hit + needed - 1
				break
			end
			total = total + available * perHit
			hit = hit + available
		end
	end
	return measuredFreezes * hitRate / (hit - measureStart)
end

-- Energy per Elemental Ailment inflicted with hits, averaged over the Ailments the skill inflicts
---@param env Env
---@param cachedData CachedSkillData
---@param metaData table<string, any>
---@param config MetaGemConfig
---@param maxAward number? Base Energy that can be stored, as an Invocation can't hold more than its maximum
---@return number? energyPerAilment
---@return number? ailmentRate
---@return string[]? breakdown
local function calcAilmentEnergy(env, cachedData, metaData, config, maxAward)
	-- TODO: fake hit Ignites only apply once Flammability reaches 50%: https://www.poe2wiki.net/wiki/Fake_hit
	local output = cachedData.Env.player.output
	local hitRate = (cachedData.HitSpeed or cachedData.Speed or 0) * (output.DpsMultiplier or 1) * (output.HitChance or 100) / 100
	if hitRate <= 0 then
		return
	end
	local power = getMonsterPower(env)
	local shockRate = hitRate * (output.ShockChance or 0) / 100
	local igniteRate = hitRate * (output.IgniteChancePerHit or 0) / 100
	local freezeRate, frozenTime = 0, 0
	if (output.FreezeBuildupAvg or 0) > 0 then
		frozenTime = data.gameConstants.FreezeDuration * (output.FreezeDurationMod or 1)
		freezeRate = calcFreezeRate(hitRate, output.FreezeBuildupAvg, frozenTime)
	end
	local rate = shockRate + igniteRate + freezeRate
	if rate <= 0 then
		return
	end
	local shockEnergy = metaData.energyPerPowerOnShock * power
	local igniteEnergy = m_min(metaData.energyPerPowerOnIgnite * power * (output.IgniteUnmitigatedDamage or 0) / output.EnemyAilmentThreshold, power)
	local freezeEnergy = metaData.energyPerPowerOnFreeze * power
	maxAward = maxAward or m_huge
	local capped = shockEnergy > maxAward or igniteEnergy > maxAward or freezeEnergy > maxAward
	shockEnergy, igniteEnergy, freezeEnergy = m_min(shockEnergy, maxAward), m_min(igniteEnergy, maxAward), m_min(freezeEnergy, maxAward)
	local breakdown
	if env.player.breakdown then
		breakdown = {}
		if shockRate > 0 then
			t_insert(breakdown, s_format("^8%.2f Shocks per second, %.2f base Energy each (Monster Power)", shockRate, shockEnergy))
		end
		if igniteRate > 0 then
			t_insert(breakdown, s_format("^8%.2f Ignites per second, %.2f base Energy each (Monster Power x unmitigated Ignite damage / enemy Ailment Threshold, up to Monster Power)", igniteRate, igniteEnergy))
		end
		if freezeRate > 0 then
			t_insert(breakdown, s_format("^8%.2f Freezes per second, %.2f base Energy each (Monster Power x %d)", freezeRate, freezeEnergy, metaData.energyPerPowerOnFreeze))
			t_insert(breakdown, s_format("^8(frozen for %.2fs, each Freeze adds %d%% to the Freeze threshold for %ds, stacking)", frozenTime, data.gameConstants.FreezeThresholdModifier, data.gameConstants.FreezeModifierDuration))
		end
		if capped then
			t_insert(breakdown, s_format("^8(each capped at %.2f base Energy, as no more can be stored)", maxAward))
		end
	end
	return (shockRate * shockEnergy + igniteRate * igniteEnergy + freezeRate * freezeEnergy) / rate, rate, breakdown
end

-- Only skills used by the player themselves, with the weapon set the triggered skill is used in, can trigger things
---@param env Env
---@param skill ActiveSkill
---@param sourceCond (fun(skill: ActiveSkill): boolean?)?
---@param allowTriggered boolean? Also accept skills that are themselves triggered
local function isUseSource(env, skill, sourceCond, allowTriggered)
	local flags = getSkillFlags(env, skill)
	local usedByPlayer = not (skill.skillTypes[SkillType.OtherThingUsesSkill] or skill.skillTypes[SkillType.UsedByProxy] or flags.totem or flags.trap or flags.mine)
	local weaponSet = skill.socketGroup and skill.socketGroup.usingSkillSet
	local inWeaponSet = not weaponSet or weaponSet == env.weaponSet
	-- Skills whose calculation is waiting on this one can't trigger it, so triggers can't feed each other forever
	local limited = env.limitedSkills and env.limitedSkills[cacheSkillUUID(skill, env)]
	return (allowTriggered or not isTriggered(skill)) and usedByPlayer and inWeaponSet and not flags.disable and not limited and (not sourceCond or sourceCond(skill))
end

---@param env Env
---@param skill ActiveSkill
---@param sourceCond (fun(skill: ActiveSkill): boolean?)?
---@param allowFakeHit boolean? Also accept skills that only inflict Ailments as though Hitting
---@param allowTriggered boolean? Also accept skills that are themselves triggered
local function isHitSource(env, skill, sourceCond, allowFakeHit, allowTriggered)
	return canHit(skill) and (allowFakeHit or not getSkillFlags(env, skill).fakeHit) and isUseSource(env, skill, sourceCond, allowTriggered)
end

-- Source skill calculations, shared by one calculator override's passes
---@param env Env
---@param skill ActiveSkill
---@return CachedSkillData?
local function getSourceData(env, skill)
	local uuid = cacheSkillUUID(skill, env)
	local sourceCache = env.triggerSourceCache
	local cachedData = sourceCache and sourceCache[uuid]
	if not cachedData then
		if not GlobalCache.cachedData[env.mode][uuid] or env.mode == "CALCULATOR" then
			calcs.buildActiveSkill(env, env.mode, skill, uuid, { [cacheSkillUUID(env.player.mainSkill, env)] = true })
		end
		cachedData = GlobalCache.cachedData[env.mode][uuid]
		if sourceCache then
			sourceCache[uuid] = cachedData
		end
	end
	return cachedData
end

-- Energy gains round down to 0.01
---@param energy number
---@param mult number
---@return number
local function roundEnergy(energy, mult)
	return m_floor(energy * mult * 100 + 1e-9) / 100
end
-- Pick the skill whose hits trigger the meta gem most often.
-- Energy beyond maximum is discarded, so sources are compared by trigger rate
---@type MetaGemEnergyFunc
local function hitEnergy(env, actor, metaData, energyMult, maxEnergy, config, capacity)
	local source, bestEnergy, bestRate, bestTriggerRate, bestBreakdown, bestSourceMult = nil, 0, 0, 0, nil, 1
	for _, skill in ipairs(env.player.activeSkillList) do
		if isHitSource(env, skill, config.sourceCond, config.allowFakeHit) then
			local cachedData = getSourceData(env, skill)
			if cachedData then
				local sourceSkill = cachedData.ActiveSkill
				local sourceMult = sourceSkill.skillModList:More(sourceSkill.skillCfg, "EnergyGeneratedFromSkill")
				local maxAward = capacity and sourceMult * energyMult > 0 and capacity / (sourceMult * energyMult) or nil
				local energy, rate, energyBreakdown = (config.sourceEnergy or calcHitEnergy)(env, cachedData, metaData, config, maxAward)
				local energyPerHit = energy and roundEnergy(energy, sourceMult * energyMult)
				local triggerRate = energyPerHit and energyPerHit > 0 and rate / m_ceil(maxEnergy / energyPerHit - 1e-9) or 0
				-- A source that never triggers, such as one that can't Critically Hit, still beats having none
				if energy and rate and (triggerRate > bestTriggerRate or not source) then
					source, bestEnergy, bestRate, bestTriggerRate, bestBreakdown, bestSourceMult = skill, energy, rate, triggerRate, energyBreakdown, sourceMult
				end
			end
		end
	end
	if source then
		return bestEnergy, bestRate, source, bestBreakdown, bestSourceMult
	end
end

-- Enemy hit types with the outputs for avoiding them. "Average" uses an equal mix of the first four
local blockHitTypes = {
	{ name = "Melee", evade = "MeleeEvadeChance", dodge = "EffectiveAttackDodgeChance", block = "EffectiveBlockChance" },
	{ name = "Projectile", evade = "ProjectileEvadeChance", dodge = "EffectiveAttackDodgeChance", block = "EffectiveProjectileBlockChance" },
	{ name = "Spell", evade = "SpellEvadeChance", dodge = "EffectiveSpellDodgeChance", block = "EffectiveSpellBlockChance" },
	{ name = "SpellProjectile", evade = "SpellProjectileEvadeChance", dodge = "EffectiveSpellDodgeChance", block = "EffectiveSpellProjectileBlockChance" },
	{ name = "Untyped", block = "EffectiveBlockChance" },
}

---@type MetaGemEnergyFunc
local function blockEnergy(env, actor, metaData)
	local output = actor.output
	local enemySkillTime = output.enemySkillTime or 0
	local damageCategory = env.configInput.enemyDamageType or "Average"
	if enemySkillTime <= 0 then
		return metaData.energyOnBlock, 0
	end
	-- Hits that are evaded or dodged can't be blocked
	local blockChance, hitTypes = 0, 0
	for _, hitType in ipairs(blockHitTypes) do
		if hitType.name == damageCategory or (damageCategory == "Average" and hitType.name ~= "Untyped") then
			local hitChance = (1 - (output[hitType.evade] or 0) / 100) * (1 - (output[hitType.dodge] or 0) / 100)
			blockChance = blockChance + hitChance * (output[hitType.block] or 0) / 100
			hitTypes = hitTypes + 1
		end
	end
	if hitTypes == 0 then
		return metaData.energyOnBlock, 0
	end
	return metaData.energyOnBlock, blockChance / hitTypes / enemySkillTime
end

---@param skill ActiveSkill
local function isMeleeAttack(skill)
	return skill.skillTypes[SkillType.Melee] and skill.skillTypes[SkillType.Attack]
end

-- Fork: Spellslinger gains Energy for each Spell you cast, per 10 ms of that Spell's base cast time. The source is the Spell that
-- gains it the most Energy per second: an Invocation keeps unspent Energy, so that one triggers most often
---@type MetaGemEnergyFunc
local function spellCastEnergy(env, actor, metaData)
	local source, bestEnergy, bestRate, bestSourceMult = nil, 0, 0, 1
	for _, skill in ipairs(env.player.activeSkillList) do
		local castTime = skill.activeEffect.grantedEffect.castTime or 0
		if castTime > 0 and skill.skillTypes[SkillType.Spell] and isUseSource(env, skill) then
			local cachedData = getSourceData(env, skill)
			if cachedData then
				local sourceSkill = cachedData.ActiveSkill
				local sourceMult = sourceSkill.skillModList:More(sourceSkill.skillCfg, "EnergyGeneratedFromSkill")
				local energy, rate = (metaData.energyPer10msCastTime or 0) * castTime * 100, cachedData.Speed or 0
				if not source or energy * sourceMult * rate > bestEnergy * bestSourceMult * bestRate then
					source, bestEnergy, bestRate, bestSourceMult = skill, energy, rate, sourceMult
				end
			end
		end
	end
	if source then
		local breakdown = { s_format("^8(%.2f Energy per 10 ms x %.2fs base cast time of %s)", metaData.energyPer10msCastTime or 0, source.activeEffect.grantedEffect.castTime, source.activeEffect.grantedEffect.name) }
		return bestEnergy, bestRate, source, breakdown, bestSourceMult
	end
end

-- Fork approximation (approximation = true): kills per second are the configured input, each a Melee kill of a Power 1 pack monster
-- once the build has a Melee Attack, which is named as the source.
-- ponytail: every kill counts as a Melee kill; upgrade path = kill rate per skill
---@type MetaGemEnergyFunc
local function meleeKillEnergy(env, actor, metaData)
	for _, skill in ipairs(env.player.activeSkillList) do
		if isHitSource(env, skill, isMeleeAttack) then
			return metaData.energyOnMeleeKill or 0, env.player.modDB:GetMultiplier("ApproxKillsPerSecond"), skill, { "^8(kills per second: the configured approximation, a Power 1 monster each)" }
		end
	end
end

-- Keyed by the hidden support each meta gem applies to its socketed skills.
-- energy returns the Energy gained per event, how often that event happens, and the skill causing it if any.
-- Defaults to Energy from the player's hits
---@type table<string, MetaGemConfig>
local metaGemConfigs = {
	["SupportMetaCastOnCritPlayer"] = { eventName = "Critical Hit", energyStat = "energyPerPowerOnCrit", onCrit = true },
	["SupportMetaCastFireSpellOnHitPlayer"] = { eventName = "melee Hit", energyStat = "energyPerPowerOnMeleeHit", sourceCond = isMeleeAttack },
	["SupportMetaCastLightningSpellOnHitPlayer"] = { eventName = "melee Hit", energyStat = "energyPerPowerOnMeleeHit", sourceCond = isMeleeAttack },
	["SupportMetaCastOnElementalAilmentPlayer"] = { eventName = "Elemental Ailment", sourceEnergy = calcAilmentEnergy, allowFakeHit = true },
	["SupportElementalInvocationPlayer"] = { eventName = "Elemental Ailment", sourceEnergy = calcAilmentEnergy, allowFakeHit = true },
	["SupportMetaCastOnBlockPlayer"] = { eventName = "Block", energy = blockEnergy },
	["SupportMetaCastCurseOnBlockPlayer"] = { eventName = "Block", energy = blockEnergy },
	["SupportMetaCastOnDodgePlayer"] = { eventName = "dodge roll metre", energy = function(env, actor, metaData)
			-- Roll distance scales with the square root of movement speed, and roll time with the inverse square root of
			-- movement and roll speed. Energy is gained at each whole metre, and metres left in a roll after a trigger count towards the next one
			local cfg = { skillCond = { DodgeRolledRecently = true } }
			local movementSpeed = actor.output.MovementSpeedMod or 1
			local rollSpeed = calcLib.mod(env.modDB, cfg, "DodgeRollSpeed") * movementSpeed
			if env.modDB:Flag(nil, "Condition:CannotDodgeRoll") or rollSpeed <= 0 then
				return metaData.energyPerMetreDodgeRolling, 0
			end
			-- Roll distance is truncated to 0.1 metres
			local distance = m_floor(calcLib.val(env.modDB, "DodgeRollDistance", cfg) * m_sqrt(movementSpeed) * 10 + 1e-9) / 10
			local metres = m_floor(distance + 1e-9)
			local actionSpeed = actor.output.ActionSpeedMod or 1
			local rollTime = calcLib.val(env.modDB, "DodgeRollTime", cfg) / m_sqrt(rollSpeed) / actionSpeed
			-- Assumes rolling continuously
			local rollsPerSecond = 1 / rollTime
			local breakdown
			if actor.breakdown then
				breakdown = {
					s_format("^8(%d whole metres of a %.2fm roll, %.2f rolls per second)", metres, distance, rollsPerSecond),
					s_format("^8(%.3fs roll time, 1s / sqrt(%.2f roll speed x movement speed) / %.2f action speed)", rollTime, rollSpeed, actionSpeed),
				}
			end
			return metaData.energyPerMetreDodgeRolling, metres * rollsPerSecond, nil, breakdown
	end },
	["SupportMetaCastOnCharmUsePlayer"] = { eventName = "Charm Charge", energy = function(env, actor, metaData)
		return metaData.energyPerCharmCharge, env.modDB:Sum("BASE", nil, "Multiplier:CharmChargesUsedPerSecond")
	end },
	-- Fork
	["SupportSpellslingerPlayer"] = { eventName = "Spell cast", energy = spellCastEnergy },
	["SupportMetaCastOnMeleeKillPlayer"] = { eventName = "Melee kill", energy = meleeKillEnergy, approximation = true },
	["SupportReapersInvocationPlayer"] = { eventName = "Melee kill", energy = meleeKillEnergy, approximation = true },
}

---@param skill ActiveSkill
---@param message string
local function assumeSelfCast(skill, message)
	skill.skillData.triggered = nil
	skill.infoMessage = message
	skill.infoMessage2 = "DPS reported assuming Self-Cast"
	skill.infoTrigger = ""
end

---@param env Env
---@param actor Actor
---@param metaSkill ActiveSkill
---@param config MetaGemConfig
local function metaGemTriggerHandler(env, actor, metaSkill, config)
	local output = actor.output
	---@class Breakdown
	local breakdown = actor.breakdown
	---@type ActiveSkill
	local skill = actor.mainSkill
	local triggerName = metaSkill.activeEffect.grantedEffect.name

	local maxEnergyBreakdown = breakdown and {}
	local maxEnergy, triggeredSkills = calcMaxEnergy(env, metaSkill, maxEnergyBreakdown)
	if maxEnergy <= 0 then
		assumeSelfCast(skill, s_format("%s has no socketed skills that use Energy", triggerName))
		return
	end
	-- Invocations keep unspent Energy and are assumed to be used as soon as they can trigger everything once
	local isInvocation = metaSkill.skillTypes[SkillType.Invocation]
	local keepExcessEnergy = config.keepExcessEnergy or isInvocation
	local energyLabel = isInvocation and "Energy per trigger" or "maximum Energy"
	local capacity = isInvocation and round((metaSkill.skillData.maxEnergy or 0) * calcLib.mod(metaSkill.skillModList, metaSkill.skillCfg, "MaximumEnergy")) or nil
	if isInvocation and maxEnergy > capacity then
		assumeSelfCast(skill, s_format("%s cannot store enough Energy to trigger its socketed skills", triggerName))
		return
	end
	local energyMult = calcLib.mod(metaSkill.skillModList, metaSkill.skillCfg, "EnergyGenerated")
	local energyPerEvent, eventRate, source, energyBreakdown, sourceMult = (config.energy or hitEnergy)(env, actor, metaSkill.skillData, energyMult, maxEnergy, config, capacity)
	if not energyPerEvent then
		assumeSelfCast(skill, s_format("No %s Triggering Skill Found", triggerName))
		return
	end
	sourceMult = sourceMult or 1

	local baseEnergyPerEvent = energyPerEvent
	energyPerEvent = roundEnergy(energyPerEvent, sourceMult * energyMult)
	if energyPerEvent * eventRate <= 0 then
		if not source then
			assumeSelfCast(skill, s_format("%s gains no Energy from %ss", triggerName, config.eventName))
			return
		end
		output.SkillTriggerRate = 0
		skill.skillData.triggered = true
		skill.skillData.triggerRate = 0
		skill.skillData.triggerSourceUUID = cacheSkillUUID(source, env)
		skill.infoMessage = triggerName .. "'s Trigger: " .. source.activeEffect.grantedEffect.name
		skill.infoTrigger = triggerName
		addTriggerSkillMods(skill, metaSkill)
		if breakdown then
			breakdown.SkillTriggerRate = { s_format("%s gains no Energy from %ss with %s", triggerName, config.eventName, source.activeEffect.grantedEffect.name) }
		end
		return
	end
	-- Each triggered skill separately rolls to refund half of the Energy it spent, and for Invocations
	-- to only consume half of its Energy cost
	local refundChance = m_min(metaSkill.skillModList:Sum("BASE", metaSkill.skillCfg, "EnergyRefundChance"), 100) / 100
	local consumeHalfChance = m_min(metaSkill.skillModList:Sum("BASE", metaSkill.skillCfg, "EnergyConsumeHalfChance"), 100) / 100
	local refunds = { [0] = 1 }
	if refundChance > 0 or consumeHalfChance > 0 then
		-- calculate all possible combinations of Energy saved and odds for them
		for _, triggeredSkill in ipairs(triggeredSkills) do
			local cost = calcSocketedSkillEnergy(triggeredSkill)
			local outcomes = {
				{ 0, (1 - consumeHalfChance) * (1 - refundChance) },
				{ cost / 2, consumeHalfChance * (1 - refundChance) + (1 - consumeHalfChance) * refundChance },
				{ cost * 3 / 4, consumeHalfChance * refundChance },
			}
			local nextRefunds = {}
			for amount, chance in pairs(refunds) do
				for _, outcome in ipairs(outcomes) do
					if outcome[2] > 0 then
						nextRefunds[amount + outcome[1]] = (nextRefunds[amount + outcome[1]] or 0) + chance * outcome[2]
					end
				end
			end
			refunds = nextRefunds
		end
	end
	-- Excess Energy is usually discarded when the meta gem triggers, so each trigger takes a whole
	-- number of events. This is correct for meta gems that don't have large variations in energy
	-- event size, but it is disabled for e.g. Cast on Elemental Ailment
	local events, averageCost = 0, 0
	for refund, chance in pairs(refunds) do
		local eventsToMax = (maxEnergy - refund) / energyPerEvent
		events += chance * (keepExcessEnergy and eventsToMax or m_ceil(eventsToMax - 1e-9))
		averageCost += chance * (maxEnergy - refund)
	end
	output.EnergyPerSecond = energyPerEvent * eventRate
	output.MaxEnergy = maxEnergy

	-- A triggered skill's own cooldown still caps how often it can go off
	local triggerRateCap = m_huge
	local cooldown, rounded = calcSkillCooldown(skill.skillModList, skill.skillCfg, skill.skillData)
	if cooldown > 0 then
		triggerRateCap = 1 / cooldown
		output.TriggerRateCap = triggerRateCap
		if breakdown then
			breakdown.TriggerRateCap = {
				s_format("1 / %.3fs ^8(cooldown%s)", cooldown, rounded and ", rounded up to nearest server tick" or ""),
				s_format("= %.2f ^8per second", triggerRateCap),
			}
		end
	end
	-- Each use of an Invocation can only trigger as many times as the Energy it can store pays for
	if isInvocation then
		local invocationCooldown, invocationRounded = calcSkillCooldown(metaSkill.skillModList, metaSkill.skillCfg, metaSkill.skillData)
		local triggersPerUse = m_floor(capacity / averageCost + 1e-9)
		if invocationCooldown > 0 and triggersPerUse / invocationCooldown < triggerRateCap then
			triggerRateCap = triggersPerUse / invocationCooldown
			output.TriggerRateCap = triggerRateCap
			if breakdown then
				breakdown.TriggerRateCap = {
					s_format("%d ^8(triggers per use, %.0f stored Energy / %.2f average Energy per trigger)", triggersPerUse, capacity, averageCost),
					s_format("/ %.3fs ^8(%s cooldown%s)", invocationCooldown, triggerName, invocationRounded and ", rounded up to nearest server tick" or ""),
					s_format("= %.2f ^8per second", triggerRateCap),
				}
			end
		end
	end

	output.SkillTriggerRate = m_min(eventRate / events, triggerRateCap)
	skill.skillData.triggered = true
	skill.skillData.triggerRate = output.SkillTriggerRate
	if source then
		skill.skillData.triggerSourceUUID = cacheSkillUUID(source, env)
		skill.infoMessage = triggerName .. "'s Trigger: " .. source.activeEffect.grantedEffect.name
	else
		skill.infoMessage = triggerName .. " Trigger"
	end
	skill.infoTrigger = triggerName
	addTriggerSkillMods(skill, metaSkill)

	if breakdown then
		breakdown.MaxEnergy = maxEnergyBreakdown
		if metaSkill.skillData.maxEnergyFromSocketedSkills or isInvocation then
			t_insert(breakdown.MaxEnergy, 1, "Energy cost of each socketed skill (100 per second of base cast time, 200 per second of added total cast time):")
		end
		t_insert(breakdown.MaxEnergy, s_format("= %.0f ^8(%s)", maxEnergy, energyLabel))
		if isInvocation then
			t_insert(breakdown.MaxEnergy, s_format("^8(%s can store up to %.0f Energy)", triggerName, capacity))
		end

		breakdown.EnergyPerSecond = {}
		if source then
			t_insert(breakdown.EnergyPerSecond, s_format("%.2f ^8(base Energy per %s from %s)", baseEnergyPerEvent, config.eventName, source.activeEffect.grantedEffect.name))
			if energyBreakdown then
				if config.sourceEnergy then
					t_insert(breakdown.EnergyPerSecond, s_format("^8(average over %ss inflicted)", config.eventName))
				end
				for _, line in ipairs(energyBreakdown) do
					t_insert(breakdown.EnergyPerSecond, line)
				end
			else
				t_insert(breakdown.EnergyPerSecond, s_format("^8(Monster Power x unmitigated %s damage / enemy Ailment Threshold, up to Monster Power)", config.eventName))
			end
			if sourceMult ~= 1 then
				t_insert(breakdown.EnergyPerSecond, s_format("x %.2f ^8(Energy generated by %s)", sourceMult, source.activeEffect.grantedEffect.name))
			end
		else
			t_insert(breakdown.EnergyPerSecond, s_format("%.2f ^8(base Energy per %s)", baseEnergyPerEvent, config.eventName))
			for _, line in ipairs(energyBreakdown or {}) do
				t_insert(breakdown.EnergyPerSecond, line)
			end
		end
		if energyMult ~= 1 then
			t_insert(breakdown.EnergyPerSecond, s_format("x %.2f ^8(increased Energy gained)", energyMult))
		end
		if sourceMult ~= 1 or energyMult ~= 1 then
			t_insert(breakdown.EnergyPerSecond, s_format("= %.2f ^8(Energy per %s, rounded down to 0.01)", energyPerEvent, config.eventName))
		end
		t_insert(breakdown.EnergyPerSecond, s_format("x %.2f ^8(%ss per second)", eventRate, config.eventName))
		t_insert(breakdown.EnergyPerSecond, s_format("= %.2f ^8(Energy per second)", output.EnergyPerSecond))
		-- Energy modifiers are on the meta gem, not the triggered skill the calcs show
		breakdown.EnergyPerSecond.modList = metaSkill.skillModList:Tabulate(nil, metaSkill.skillCfg, "EnergyGenerated")

		breakdown.SkillTriggerRate = {
			s_format("%.2f ^8(%ss per second)", eventRate, config.eventName),
		}
		if refundChance > 0 or consumeHalfChance > 0 then
			local chances = {}
			if consumeHalfChance > 0 then
				t_insert(chances, s_format("%d%% chance per skill to consume half its cost", consumeHalfChance * 100))
			end
			if refundChance > 0 then
				t_insert(chances, s_format("%d%% chance per skill to refund half of the Energy spent", refundChance * 100))
			end
			t_insert(breakdown.SkillTriggerRate, s_format("/ %.2f ^8(average %ss to reach %.0f %s, %s)", events, config.eventName, maxEnergy, energyLabel, table.concat(chances, ", ")))
		elseif keepExcessEnergy then
			t_insert(breakdown.SkillTriggerRate, s_format("/ %.2f ^8(%ss to reach %.0f %s, keeping unspent Energy)", events, config.eventName, maxEnergy, energyLabel))
		else
			t_insert(breakdown.SkillTriggerRate, s_format("/ %d ^8(%ss to reach %.0f %s)", events, config.eventName, maxEnergy, energyLabel))
		end
		t_insert(breakdown.SkillTriggerRate, s_format("= %.2f ^8per second", eventRate / events))
		if output.SkillTriggerRate < eventRate / events then
			t_insert(breakdown.SkillTriggerRate, s_format("capped at %.2f ^8(trigger rate cap)", triggerRateCap))
		end
	end
end

-- Triggers based on how often another skill is used or hits, ported from PoB1's defaultTriggerHandler.
---@param cachedData CachedSkillData
---@param sourceData CachedSkillData?
local function defaultComparer(cachedData, sourceData)
	local cachedSpeed = cachedData.HitSpeed or cachedData.Speed
	if not sourceData then
		return cachedSpeed
	end
	return cachedSpeed and cachedSpeed > (sourceData.HitSpeed or sourceData.Speed or 0)
end

---@param data CachedSkillData
local function critRate(data)
	return (data.HitSpeed or data.Speed or 0) * (data.CritChance or 0)
end

-- A fast skill that rarely crits triggers less often than a slower one that crits more
---@param cachedData CachedSkillData
---@param sourceData CachedSkillData?
local function critComparer(cachedData, sourceData)
	return not sourceData or critRate(cachedData) > critRate(sourceData)
end

-- Only Critical Hits that deal Elemental Damage can trigger
---@param cachedData CachedSkillData
---@param sourceData CachedSkillData?
local function elementalCritComparer(cachedData, sourceData)
	local output = cachedData.Env.player.output
	return (output.FireHitAverage or 0) + (output.ColdHitAverage or 0) + (output.LightningHitAverage or 0) > 0 and critComparer(cachedData, sourceData)
end

-- Identify the trigger action skill for trigger conditions, take highest Attack Per Second
---@return ActiveSkill? source
---@return CachedSkillData? sourceData
local function findTriggerSkill(env, skill, source, sourceData, comparer)
	local cachedData = getSourceData(env, skill)
	if cachedData and comparer(cachedData, sourceData) then
		return skill, cachedData
	end
	return source, sourceData
end

-- Replaces PoB1's calcMultiSpellRotationImpact for a single triggered skill.
-- Source events during the cooldown are wasted, so the cooldown rounds up to a whole number of events.
-- The chance to trigger then adds the expected wait of a geometric distribution, as in PoB1 (#7244)
---@param sourceRate number
---@param cooldown number
---@param chance number
---@param noConsumeChance number Chance for a trigger to not start the cooldown
---@return number
local function calcCooldownAlignmentImpact(sourceRate, cooldown, chance, noConsumeChance)
	local interval = 1 / sourceRate
	local eventsPerCooldown = m_max(m_ceil(cooldown / interval - 1e-9), 1)
	return 1 / ((eventsPerCooldown - 1) * interval * (1 - noConsumeChance) + interval / chance * 100)
end

---@class TriggerConfig
---@field comparer (fun(cachedData: CachedSkillData, sourceData: CachedSkillData?): any)? Picks the best source, defaults to the fastest
---@field sourceCond (fun(skill: ActiveSkill): boolean?)? Which of the player's hits can trigger
---@field triggerOnUse boolean? Triggers when the source is used, so its hit and Critical Hit chance don't matter
---@field assumingEveryHitKills boolean? On kill triggers, shown in the breakdown
---@field triggerOverlapsDuration boolean? Triggered skill keeps hitting for its duration, overlapping with earlier triggers
---@field rateMult (fun(env: Env, actor: Actor): number?, string?)? Share of the triggers that use the selected effect
---@field fromSupport boolean? Only skills supported by the gem that grants the triggered skill can trigger it
---@field allowTriggered boolean? Skills that are themselves triggered can trigger it
---@field chanceFromMods boolean? Chance to trigger comes from TriggerChance modifiers, such as ones that need an Ignited enemy
---@field sourceChanceStat string? Fork: output stat (in percent) of the source that is the chance for each of its Hits to trigger, such as ShockChance

-- Whether a skill is supported by a gem instance, such as the support gem that grants a triggered skill
---@param skill ActiveSkill
---@param srcInstance table?
local function isSupportedBy(skill, srcInstance)
	-- Skills granted by the same gem, including the triggered skill itself
	if skill.activeEffect.srcInstance == srcInstance then
		return false
	end
	for _, effect in ipairs(skill.effectList) do
		if effect.srcInstance == srcInstance then
			return true
		end
	end
	return false
end

---@param env Env
---@param actor Actor
---@param config TriggerConfig
local function defaultTriggerHandler(env, actor, config)
	local output = actor.output
	---@class Breakdown
	local breakdown = actor.breakdown
	---@type ActiveSkill
	local skill = actor.mainSkill
	local skillModList, skillCfg, skillData = skill.skillModList, skill.skillCfg, skill.skillData
	local triggerName = skill.activeEffect.grantedEffect.name

	local source, sourceData
	for _, candidate in ipairs(env.player.activeSkillList) do
		local isSource
		-- Skills that trigger on use don't need to Hit, such as Curses and Warcries
		if config.triggerOnUse then
			isSource = isUseSource(env, candidate, config.sourceCond, config.allowTriggered)
		else
			isSource = isHitSource(env, candidate, config.sourceCond, nil, config.allowTriggered)
		end
		if candidate ~= skill and isSource and (not config.fromSupport or isSupportedBy(candidate, skill.activeEffect.srcInstance)) then
			source, sourceData = findTriggerSkill(env, candidate, source, sourceData, config.comparer or defaultComparer)
		end
	end
	if not source or not sourceData then
		assumeSelfCast(skill, s_format("No %s Triggering Skill Found", triggerName))
		return
	end
	addTriggerSkillMods(skill, source)
	skillData.triggered = true
	skillData.triggerOverlapsDuration = config.triggerOverlapsDuration
	local sourceName = source.activeEffect.grantedEffect.name
	local trigRate = sourceData.HitSpeed or sourceData.Speed
	-- Once per use, not on each of its hits
	if config.triggerOnUse then
		trigRate = sourceData.Speed
	end

	local icdr = calcLib.mod(skillModList, skillCfg, "CooldownRecovery")
	local addedCooldown = skillModList:Sum("BASE", skillCfg, "CooldownRecovery")
	local temporalisCooldown = skillData.cooldown and skillModList:Sum("BASE", skillCfg, "CooldownRecoveryFromTemporalis") or 0
	local cooldownOverride = skillModList:Override(skillCfg, "CooldownRecovery")
	local baseCooldown = skillData.cooldown
	local cooldown, rounded, _, noCooldownChance, cooldownAdjusted = calcSkillCooldown(skillModList, skillCfg, skillData)
	skillData.ignoresTickRate = skillData.ignoresTickRate or not rounded
	if skillData.ignoresTickRate then
		cooldown = cooldownAdjusted
	end
	-- A chance to not consume the cooldown only matters when averaging cooldowns
	local noConsumeChance = env.configInput.cooldownMode == "AVERAGE" and noCooldownChance or 0

	output.TriggerRateCap = m_huge
	if cooldown ~= 0 then
		output.TriggerRateCap = 1 / (cooldown * (1 - noConsumeChance))
	end

	if breakdown then
		breakdown.TriggerRateCap = {}
		if cooldownOverride then
			t_insert(breakdown.TriggerRateCap, s_format("%.2f ^8(hard override of cooldown of %s)", cooldownOverride, triggerName))
		elseif cooldownAdjusted == 0 then
			t_insert(breakdown.TriggerRateCap, triggerName .. " has no base cooldown or cooldown override")
		else
			if baseCooldown then
				t_insert(breakdown.TriggerRateCap, s_format("%.2f ^8(base cooldown of triggered skill)", baseCooldown))
			else
				t_insert(breakdown.TriggerRateCap, triggerName .. " has no base cooldown or cooldown override")
			end
			if addedCooldown ~= 0 then
				t_insert(breakdown.TriggerRateCap, s_format("+ %.2f ^8(flat added cooldown)", addedCooldown))
			end
			if temporalisCooldown ~= 0 then
				t_insert(breakdown.TriggerRateCap, s_format("+ %.2f ^8(seconds to cooldown, minimum 0.1s)", temporalisCooldown))
			end
			t_insert(breakdown.TriggerRateCap, s_format("/ %.2f ^8(increased/reduced cooldown recovery)", icdr))
			t_insert(breakdown.TriggerRateCap, s_format("= %.4f ^8(final cooldown of triggered skill)", cooldownAdjusted))
		end
		t_insert(breakdown.TriggerRateCap, "")

		if not skillData.ignoresTickRate and cooldownAdjusted ~= 0 then
			t_insert(breakdown.TriggerRateCap, s_format("%.3f ^8(adjusted for server tick rate)", cooldown))
			if not cooldownOverride then
				local unmodifiedCooldown = (baseCooldown or 0) + addedCooldown + temporalisCooldown
				local timeOverBreakpoint = cooldownAdjusted - (cooldown - data.misc.ServerTickTime)
				if timeOverBreakpoint < unmodifiedCooldown then
					local divNeeded = unmodifiedCooldown / (unmodifiedCooldown - timeOverBreakpoint - (unmodifiedCooldown - cooldownAdjusted))
					local extraICDRNeeded = m_ceil((divNeeded - 1) * 100) - (icdr - 1) * 100
					t_insert(breakdown.TriggerRateCap, s_format("^8(extra ICDR of %d%% would reach next breakpoint)", extraICDRNeeded))
				end
			end
			t_insert(breakdown.TriggerRateCap, "")
		end

		if not (baseCooldown or cooldownOverride) then
			t_insert(breakdown.TriggerRateCap, "Assuming cast on every kill/attack/hit")
		else
			t_insert(breakdown.TriggerRateCap, "Trigger rate:")
			if noConsumeChance > 0 then
				t_insert(breakdown.TriggerRateCap, s_format("1 / (%.3f * %.2f) ^8(%d%% chance to not consume cooldown)", cooldown, 1 - noConsumeChance, noConsumeChance * 100))
			else
				t_insert(breakdown.TriggerRateCap, s_format("1 / %.3f", cooldown))
			end
			t_insert(breakdown.TriggerRateCap, s_format("= %.2f ^8per second", output.TriggerRateCap))
		end
	end

	output.EffectiveSourceRate = trigRate
	if breakdown then
		breakdown.EffectiveSourceRate = {}
		if config.assumingEveryHitKills then
			t_insert(breakdown.EffectiveSourceRate, config.triggerOnUse and "Assuming every use kills" or "Assuming every attack kills")
		end
		t_insert(breakdown.EffectiveSourceRate, s_format("%.2f ^8(%s %s)", trigRate, sourceName, source.skillTypes[SkillType.Spell] and "cast rate" or "attack rate"))
		t_insert(breakdown.EffectiveSourceRate, s_format("= %.2f ^8(Effective source rate)", trigRate))
	end

	if trigRate ~= 0 then
		local triggerChance = 100
		local triggerChanceBreakdown = {}
		local chanceToTrigger = skill.activeEffect.srcInstance and skill.activeEffect.srcInstance.triggerChance
		if config.chanceFromMods then
			chanceToTrigger = skillModList:Sum("BASE", skillCfg, "TriggerChance")
		end

		-- Accuracy or Critical Hit chance. Unlike PoB1, Critical Hit chance already includes the hit check,
		-- so it replaces hit chance instead of stacking with it
		local onCrit = skillData.triggerOnCrit or skillModList:Flag(skillCfg, "TriggerOnCrit")
		if (source.skillTypes[SkillType.Melee] or source.skillTypes[SkillType.Attack] or onCrit) and not config.triggerOnUse then
			if onCrit then
				chanceToTrigger = chanceToTrigger or skillData.chanceToTriggerOnCrit or sourceData.Env.player.mainSkill.skillData.chanceToTriggerOnCrit
			end
			local stat, label = onCrit and "CritChance" or "HitChance", onCrit and "crit chance" or "hit chance"
			local chance = sourceData[stat] or 0
			if chance ~= 100 then
				-- Some skills hit with both weapons at the same time. Each weapon rolls accuracy and crit independently
				if env.player.weaponData1.type and env.player.weaponData2.type and source.skillData.doubleHitsWhenDualWielding then
					local sourceOutput = sourceData.Env.player.output
					chance = 100 - (100 - sourceOutput.MainHand[stat]) * (100 - sourceOutput.OffHand[stat]) / 100
					label = "effective " .. label .. " for skills that hit with both weapons"
				end
				triggerChance = triggerChance * chance / 100
				if breakdown then
					t_insert(triggerChanceBreakdown, s_format("x %.2f%% ^8(%s %s)", chance, sourceName, label))
				end
			end
		end

		-- Fork: the share of the source's Hits that Shock
		if config.sourceChanceStat then
			local chance = sourceData.Env.player.output[config.sourceChanceStat] or 0
			triggerChance = triggerChance * chance / 100
			if breakdown then
				t_insert(triggerChanceBreakdown, s_format("x %.2f%% ^8(%s %s)", chance, sourceName, config.sourceChanceStat))
			end
		end

		if chanceToTrigger and chanceToTrigger ~= 100 then
			triggerChance = triggerChance * chanceToTrigger / 100
			if breakdown then
				t_insert(triggerChanceBreakdown, s_format("x %.2f%% ^8(chance to trigger)", chanceToTrigger))
			end
		end

		if triggerChance <= 0 then
			output.SkillTriggerRate = 0
			if breakdown then
				breakdown.SkillTriggerRate = { "100% ^8(Base chance)" }
				for _, line in ipairs(triggerChanceBreakdown) do
					t_insert(breakdown.SkillTriggerRate, line)
				end
				t_insert(breakdown.SkillTriggerRate, "= 0% ^8(Effective chance to trigger)")
			end
		-- If the current triggered skill ignores tick rate use charge based calcs
		elseif skillData.ignoresTickRate then
			-- Unlike PoB1, the chance to trigger applies here too
			output.SkillTriggerRate = m_min(output.TriggerRateCap, trigRate * triggerChance / 100)
			if breakdown then
				breakdown.SkillTriggerRate = {
					s_format("min(%.2f, %.2f * %.2f%%)", output.TriggerRateCap, trigRate, triggerChance)
				}
			end
		else
			output.SkillTriggerRate = calcCooldownAlignmentImpact(trigRate, cooldown, triggerChance, noConsumeChance)
			if breakdown then
				breakdown.SkillTriggerRate = {
					s_format("%.2f ^8(Effective source rate)", trigRate),
					s_format("/ %.2f ^8(Estimated impact of cooldown alignment and trigger chance)", m_max(trigRate / output.SkillTriggerRate, 1)),
					s_format("= %.2f ^8per second", output.SkillTriggerRate),
				}
				if triggerChance ~= 100 then
					t_insert(breakdown.SkillTriggerRate, 1, "")
					t_insert(breakdown.SkillTriggerRate, 1, s_format("= %.2f%% ^8(Effective chance to trigger)", triggerChance))
					for i = #triggerChanceBreakdown, 1, -1 do
						t_insert(breakdown.SkillTriggerRate, 1, triggerChanceBreakdown[i])
					end
					t_insert(breakdown.SkillTriggerRate, 1, "100% ^8(Base chance)")
				end
			end
		end

		local rateMult, rateMultName
		if config.rateMult then
			rateMult, rateMultName = config.rateMult(env, actor)
		end
		if rateMult and rateMult ~= 1 then
			output.SkillTriggerRate = output.SkillTriggerRate * rateMult
			if breakdown then
				t_insert(breakdown.SkillTriggerRate, s_format("x %.2f%% ^8(%s)", rateMult * 100, rateMultName))
				t_insert(breakdown.SkillTriggerRate, s_format("= %.2f ^8per second", output.SkillTriggerRate))
			end
		end
	else
		if breakdown then
			breakdown.SkillTriggerRate = {
				s_format("The trigger needs to be triggered for any skill to be triggered."),
			}
		end
		output.SkillTriggerRate = 0
	end
	skillData.triggerRate = output.SkillTriggerRate
	output.Speed = skillData.triggerRate
	skillData.triggerSourceUUID = cacheSkillUUID(source, env)
	skill.infoMessage = triggerName .. "'s Trigger: " .. sourceName
	skill.infoTrigger = triggerName
end

---@param skill ActiveSkill
local function isSpell(skill)
	return skill.skillTypes[SkillType.Spell]
end

---@param skill ActiveSkill
local function isAttack(skill)
	return skill.skillTypes[SkillType.Attack]
end

---@param skill ActiveSkill
local function isProjectileAttack(skill)
	return skill.skillTypes[SkillType.Projectile] and skill.skillTypes[SkillType.Attack]
end

local elementalExpressionAttributes = {
	["Fiery Explosion"] = "Str",
	["Icy Wave"] = "Int",
	["Arcing Bolt"] = "Dex",
}

-- Fork: Shock and Lightning-damage sources for Coursing Current, Static Shocks and Living Lightning, which 1.0 data still describes as
-- always triggering (100% chance) on Shocking an enemy / dealing Lightning damage, so upstream's handler models them without approximations
---@param data CachedSkillData
local function shockRate(data)
	return (data.HitSpeed or data.Speed or 0) * (data.Env.player.output.ShockChance or 0)
end
---@param cachedData CachedSkillData
---@param sourceData CachedSkillData?
local function shockComparer(cachedData, sourceData)
	return shockRate(cachedData) > 0 and (not sourceData or shockRate(cachedData) > shockRate(sourceData))
end
---@param cachedData CachedSkillData
---@param sourceData CachedSkillData?
local function lightningHitComparer(cachedData, sourceData)
	return (cachedData.Env.player.output.LightningHitAverage or 0) > 0 and defaultComparer(cachedData, sourceData)
end

---@type table<string, TriggerConfig>
local configTable = {
	-- Unless the wording excludes them, triggered skills can trigger these. Energy can't be gained from triggered skills
	-- Invoker
	["ElementalExpressionTriggeredPlayer"] = {
		comparer = critComparer,
		sourceCond = isMeleeAttack,
		allowTriggered = true,
		-- Each Elemental Expression effect has a chance proportional to its attribute
		rateMult = function(env, actor)
			local activeEffect = actor.mainSkill.activeEffect
			local statSet = env.mode == "CALCS" and activeEffect.statSetCalcs.statSet or activeEffect.statSet.statSet
			local attribute = statSet and elementalExpressionAttributes[statSet.label]
			if attribute then
				local output = actor.output
				local total = (output.Str or 0) + (output.Dex or 0) + (output.Int or 0)
				return total > 0 and (output[attribute] or 0) / total or 1 / 3, s_format("%s chance, %s / total attributes", statSet.label, attribute)
			end
		end,
	},
	-- Stormweaver. There is no storm limit, so storms keep hitting for their whole duration and overlap
	["ElementalStormPlayer"] = { comparer = elementalCritComparer, sourceCond = isSpell, triggerOverlapsDuration = true, allowTriggered = true },
	-- Martial Artist. Critical Hits with other Skills
	["HollowResonancePlayer"] = { comparer = critComparer, allowTriggered = true },
	-- Assumes the Buff is active
	["RainOfBladesTriggeredPlayer"] = { sourceCond = isProjectileAttack, allowTriggered = true },
	-- Unique items
	["UniqueBreachLightningBoltPlayer"] = { comparer = critComparer, allowTriggered = true },
	["UniqueDuskVigilTriggeredBlazingClusterPlayer"] = { sourceCond = isSpell, triggerOnUse = true, allowTriggered = true },
	["UniqueEarthboundTriggeredSparkPlayer"] = { assumingEveryHitKills = true, chanceFromMods = true, allowTriggered = true },
	-- Support gems
	["TriggeredManaFlarePlayer"] = { fromSupport = true, sourceCond = isSpell, comparer = critComparer },
	["TriggeredManaFlareAttackPlayer"] = { fromSupport = true, sourceCond = isAttack, comparer = critComparer },
	-- Fork: Shocking a target (the chance of the supported skill's Hits to Shock is the trigger chance); Hits that deal Lightning damage
	["TriggeredDeadlyCurrentPlayer"] = { fromSupport = true, sourceCond = isSpell, comparer = shockComparer, sourceChanceStat = "ShockChance" },
	["TriggeredDeadlyCurrentAttackPlayer"] = { fromSupport = true, sourceCond = isAttack, comparer = shockComparer, sourceChanceStat = "ShockChance" },
	["TriggeredStaticShocksPlayer"] = { fromSupport = true, sourceCond = isSpell, comparer = shockComparer, sourceChanceStat = "ShockChance" },
	["TriggeredStaticShocksAttackPlayer"] = { fromSupport = true, sourceCond = isAttack, comparer = shockComparer, sourceChanceStat = "ShockChance" },
	["TriggeredLivingLightningSpellPlayer"] = { fromSupport = true, sourceCond = isSpell, comparer = lightningHitComparer },
	["TriggeredLivingLightningAttackPlayer"] = { fromSupport = true, sourceCond = isAttack, comparer = lightningHitComparer },
	["TriggeredLivingLightningSpellPlayerTwo"] = { fromSupport = true, sourceCond = isSpell, comparer = lightningHitComparer },
	["TriggeredLivingLightningAttackPlayerTwo"] = { fromSupport = true, sourceCond = isAttack, comparer = lightningHitComparer },
	-- Impending Doom. Curses you cast yourself trigger it when the Cursed enemy is killed
	["DoomBlastPlayer"] = { fromSupport = true, triggerOnUse = true, assumingEveryHitKills = true },
	-- On each enemy Cursed or in the Warcry's area, assuming a single enemy
	["TriggeredDecayingHexPlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
	["TriggeredCorruptingCryPlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
	["TriggeredCorruptingCryTwoPlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
	["TriggeredCorruptingCryThreePlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
	-- On killing an Ignited, Frozen, Pinned or Electrocuted enemy
	["TriggeredFieryDeathPlayer"] = { fromSupport = true, assumingEveryHitKills = true, chanceFromMods = true, allowTriggered = true },
	["TriggeredLightningDetonateDeadPlayer"] = { fromSupport = true, assumingEveryHitKills = true, chanceFromMods = true, allowTriggered = true },
	["TriggeredSupportFrozenSpiteIceFragmentPlayer"] = { fromSupport = true, assumingEveryHitKills = true, chanceFromMods = true, allowTriggered = true },
	["TriggeredBoneShrapnelPlayer"] = { fromSupport = true, assumingEveryHitKills = true, chanceFromMods = true, allowTriggered = true },
	-- Melee Strike Skills you use yourself
	["TriggeredVolcanicEruptionPlayer"] = { fromSupport = true, chanceFromMods = true },
	["TriggeredFanTheFlamesPlayer"] = { fromSupport = true, sourceCond = isAttack, chanceFromMods = true, allowTriggered = true },
	["TriggeredFanTheFlamesPlayerTwo"] = { fromSupport = true, sourceCond = isAttack, chanceFromMods = true, allowTriggered = true },
	["TriggeredFanTheFlamesSpellPlayer"] = { fromSupport = true, sourceCond = isSpell, chanceFromMods = true, allowTriggered = true },
	["TriggeredFanTheFlamesSpellPlayerTwo"] = { fromSupport = true, sourceCond = isSpell, chanceFromMods = true, allowTriggered = true },
	["TriggeredBrambleslamPlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
	["TriggeredCraterPlayer"] = { fromSupport = true, triggerOnUse = true, allowTriggered = true },
}

-- ===== Fork approximations: triggers upstream doesn't model, only with Use approximations on =====
-- Upstream's handlers above (configTable, metaGemConfigs) cover the meta gems' Energy and the supports' and nodes' triggers exactly
-- and always run. What follows are the fork's approximation-only trigger families: skills of items and the tree that trigger on an
-- interval or on Glory (intervalTrigger) and on events of the configuration (Valako's Charge, Void Illusion). The triggered skill
-- carries supportTriggerChance (SkillStatMap.lua); calcs.triggers calls approxTrigger for it with Use approximations on, off PoB
-- keeps the self-cast numbers. The Glory rules (calcs.chayulaGlory, spearOfSolarisGlory, resourceSpentGlory, eclipseUptime) are
-- CalcPerform's.

-- What a trigger needs from a source skill's calculation, as plain numbers: the cache is weak-keyed by the override table, which
-- the calculation's environment references (a value referring to its key would keep the entry alive)
local function sourceRecord(cached)
	local output = cached.Env.player.output
	local passOutput = output.MainHand or output
	return {
		name = cached.ActiveSkill.activeEffect.grantedEffect.name,
		rates = calcs.approxRates(cached.Env, output),
		dealsElemental = (passOutput.FireCritAverage or 0) + (passOutput.ColdCritAverage or 0) + (passOutput.LightningCritAverage or 0) > 0,
		dealsChaos = (passOutput.ChaosCritAverage or 0) > 0,
	}
end
-- A source skill's record, calculated once per evaluation: its passes and its Full DPS pass share the override table
local sourceRecords = setmetatable({ }, { __mode = "k" })
local function cachedSourceRecord(env, skill)
	local evaluation = env.override or env
	local cache = sourceRecords[evaluation] or { }
	sourceRecords[evaluation] = cache
	local key = cacheSkillUUID(skill, env) .. env.mode
	if cache[key] == nil then
		local cached = getSourceData(env, skill)
		cache[key] = cached and cached.Env and (cached.HitSpeed or cached.Speed) and sourceRecord(cached) or false
	end
	return cache[key] or nil
end

-- Skills of the build that can cause an event: in the main skill's weapon set, not a Default Attack left out of Full DPS, never a
-- triggered skill. Anywhere in the build (a trigger from a passive node is not tied to one socket group)
local function sourceCandidates(env, cond, fullDPSOnly)
	local list = { }
	for _, skill in ipairs(env.player.activeSkillList) do
		local group = skill.socketGroup
		local flags = getSkillFlags(env, skill)
		if group and not flags.disable and not flags.minion and not flags.totem and not isTriggered(skill) and not skill.skillTypes[SkillType.Meta]
			and (group.usingSkillSet or env.weaponSet) == env.weaponSet and (group.source ~= "Default Attack" or group.includeInFullDPS)
			and (group.includeInFullDPS or not fullDPSOnly) and cond(skill, flags) then
			t_insert(list, skill)
		end
	end
	return list
end
-- The candidate with the highest `rate` of its record, Full DPS skills first: its record, then the skill
local function eventSource(env, cond, rate)
	for _, fullDPSOnly in ipairs({ true, false }) do
		local best, bestSkill
		for _, skill in ipairs(sourceCandidates(env, cond, fullDPSOnly)) do
			local record = cachedSourceRecord(env, skill)
			if record and (not best or rate(record) > rate(best)) then
				best, bestSkill = record, skill
			end
		end
		if best then
			return best, bestSkill
		end
	end
end

-- The enemy's Monster Power (poe2db Monster_Power: Normal 1, Magic 2, Rare 5, Unique 20): the boss options set 20, else "Is the enemy
-- Rare?" 5, "Is the enemy Magic?" 2, else 1. For the Glory rules below.
-- ponytail: upstream's meta gem Energy takes its Power from the "Monster Power" option instead (getMonsterPower, default 20); upgrade
-- path = one Power for both, once the two options are merged
local function enemyPower(env)
	local power = env.player.modDB:GetMultiplier("EnemyPower")
	if power <= 0 then
		power = env.enemyDB:Flag(nil, "Condition:RareOrUnique") and 5 or env.enemyDB:Flag(nil, "Condition:Magic") and 2 or 1
	end
	return power
end

-- ===== Skills from items and the tree that trigger a damage skill on an interval or on events of the build =====
-- calcs.triggers only calls this (approxTrigger) with Use approximations on (the triggered skill carries
-- supportTriggerChance, SkillStatMap.lua); off, PoB keeps the self-cast numbers. Everything here is an approximation: the interval or
-- Glory numbers are the game data's, but the events (enemies in a radius, Hits that fill Glory, Critical kills) are the build's own
-- rates or configured inputs. Rules, from the skill and stat descriptions:
-- * The Stars Answer (Starfall): a meteor every `walking_calamity_spawn_meteor_every_ms` (300 ms), +`..._per_enemy_in_..._radius`% (50%)
--   for each enemy in the radius after the first `..._ignore_first_x_enemies...` (1), at most +`..._cap`% (200%); every
--   `walking_calamity_large_meteor_every`th (15th) is a large one. The skill's two stat sets are the small and the large star: the
--   selected set gets its share of the meteors as its rate and the other set's damage per second (a calculation of its own, at its
--   share of the meteors) is added to Total DPS, so the total is the weighted average of both stars whichever set is selected. The
--   enemies in the radius are the configured count (default 1: no bonus).
-- * Apocalypse (Hailstorm, Meteor, Crash Lightning) and Archon of Chayula (Chayula's Will): Glory builds from Hits that deal Elemental
--   (Chaos) damage, `active_skill_generates_mp_%_glory_per_..._hit` % of the enemy's Power per Hit (the "mp" is read as Monster Power,
--   as for the meta skills' Energy), until `active_skill_requires_X_glory` (100). At full Glory the buff lasts its duration (Apocalypse's
--   12 s, Archon Buffs' 10 s, with increased Archon duration), then the Glory builds again: uptime = duration / (duration + time to
--   fill). During it, Apocalypse triggers one of three skills every `unleash_the_elements_base_trigger_frequency_ms` (750 ms, at
--   increased frequency), so each gets a third; Archon of Chayula spawns its tornado every `..._tornado_interval_ms` (3 s).
--   The Hits come from the build's skill with the most of them (eventSource), never a triggered skill.
--   Hits per cast (approximation, skillData.dpsMultiplier as for The Stars Answer's meteors): the shown damage of a triggered skill is
--   one Hit, so a cast that Hits several times is multiplied by that number, from the skill's own stats and all on the one enemy:
--   Hailstorm `unleash_blizzard_number_of_bolts` (9), Crash Lightning's first stat set `unleash_static_field_number_of_pluses` (3
--   pulses; its second stat set is the Final Strike, one Hit as shown), Chayula's Will the tornado's duration / its
--   `archon_of_chayula_tornado_attack_interval_ms` (8 s / 200 ms = 40 Hits, the tornado chases and Slows the enemy: it is hit for its whole
--   duration). Not multiplied: Meteor (one impact; `unleash_meteor_time_till_impact_ms`, 2 s, is a delay, not a repeat).
--   The Glory rule of Archon of Chayula is also CalcPerform's Archon Buff uptime (calcs.chayulaGlory, doActorMisc): one uptime.
-- * Midnight Zenith (Eventide Petals): Critical Hits with other skills that hit a Rare or Unique enemy give 2 to 7 Arctic Petals
--   (`midnight_star_gain_x_ice_seeds_when_you_critically_hit_a_rare_or_unique_enemy`), Critical Hits that kill give the dead enemy's
--   Power (pack monsters: 1);
--   10 Petals are consumed for 5 Ice Crystals ("Consumes {0} Arctic Petals to create {1} Ice Crystals"). Critical Hits per second
--   come from the build's skill with the most; the kills are the kills per second input x the share of Hits that are Critical.
--   Crystals made are at most the limit per Crystal duration.
-- ponytail: Glory is assumed to build only outside the buff, the enemy's Power per Hit is an unverified reading of "mp", the
-- Apocalypse picks its disaster evenly at random, the Hits of a cast (Hailstorm's 9 bolts, Crash Lightning's 3 pulses, the tornado's
-- 40 Hits) all land on the one enemy PoB calculates (a Hailstorm's bolts fall in a radius of 20 and are 8 wide: an upper bound), the
-- Final Strike's stat set shows its own Hit (both of its damage ranges add up) and is scored apart from the pulses' set; The Stars
-- Answer's other star is added at its share of the meteors (statSetAverageDamage), but the large star's 5 s duration isn't multiplied
-- (each star is one Hit of its stat set; the large star's lingering hits, if any, are missed); upgrade path = in-game measurement (plan
-- Phase 6) and a damage per cast for each of those skills.
-- The skill of the main skill's group that carries a stat's value (the parent skill, with the trigger's numbers)
local function groupSkillWith(env, mainSkill, key)
	for _, skill in ipairs(env.player.activeSkillList) do
		if skill.socketGroup == mainSkill.socketGroup and skill.skillData[key] then
			return skill
		end
	end
end
-- Average Damage of a skill's other stat set `index` (The Stars Answer's large star beside the small one), from a calculation of its own:
-- a copy of the skill with that set selected, in a new environment, as a self-cast (limited, so no trigger handler runs and nothing
-- recurses). A calculation caches itself under the skill's uuid, so the entry of the set being calculated is put back.
-- ponytail: one extra full calculation per calculation of the triggered skill (only with Use approximations on); upgrade path = share
-- the result per evaluation like cachedSourceRecord
local function statSetAverageDamage(env, skill, index)
	local effect = { }
	for key, value in pairs(skill.activeEffect) do
		effect[key] = value
	end
	effect[env.mode == "CALCS" and "statSetCalcs" or "statSet"] = { index = index }
	local newEnv = calcs.initEnv(env.build, env.mode, env.override)
	local newSkill = calcs.createActiveSkill(effect, skill.supportList, newEnv, newEnv.player, skill.socketGroup, skill.summonSkill)
	calcs.buildActiveSkillModList(newEnv, newSkill)
	newSkill.skillModList = new("ModList"):ModList(newSkill.baseSkillModList)
	local uuid = cacheSkillUUID(newSkill, newEnv)
	newEnv.limitedSkills = newEnv.limitedSkills or { }
	newEnv.limitedSkills[uuid] = true
	newEnv.player.mainSkill = newSkill
	local cache = GlobalCache.cachedData[env.mode]
	local saved = cache[uuid]
	calcs.perform(newEnv, true)
	cache[uuid] = saved
	return newEnv.player.output.AverageDamage or 0, newSkill.activeEffect.grantedEffect.statSets[index] and newSkill.activeEffect.grantedEffect.statSets[index].label
end
-- Share of time a Glory buff of `duration` seconds is up, from the Hits per second of the build's skill that deals the right damage
-- (record[dealsKey], sourceRecord): the Glory fills at Hits per second x percent of the enemy's Power per Hit. Returns the uptime
-- (0 without such Hits), the source skill and breakdown lines
local function gloryUptime(env, parent, percentKey, dealsKey, duration, damageName)
	local percent, required = parent.skillData[percentKey] or 0, parent.skillData.gloryRequired or 0
	local record, skill = eventSource(env, function(_, flags) return flags.hit end, function(record) return record[dealsKey] and record.rates.hits or 0 end)
	local hits = record and record[dealsKey] and record.rates.hits or 0
	local power = enemyPower(env)
	local glory = hits * percent / 100 * power
	-- "increased Glory generation" mods: plain mods apply always; mods tagged to Banner Skills only when the Glory-generating skill is one
	local isBannerSkill = parent.skillTypes and parent.skillTypes[SkillType.Banner]
	local gloryGenInc = isBannerSkill
		and (env.player.modDB:Sum("INC", { skillTypes = { [SkillType.Banner] = true } }, "GloryGeneration") or 0)
		or (env.player.modDB:Sum("INC", nil, "GloryGeneration") or 0)
	if gloryGenInc > 0 then
		glory = glory * (1 + gloryGenInc / 100)
	end
	if glory <= 0 or required <= 0 then
		return 0, nil, { s_format("No skill of the build Hits with %s damage to build Glory for %s", damageName, parent.activeEffect.grantedEffect.name) }
	end
	local fill = required / glory
	local uptime = duration / (duration + fill)
	return uptime, skill, {
		s_format("%.2f x %g%% x %g ^8(%s Hits per second of %s x %% of the enemy's Power as Glory per Hit x Power)", hits, percent, power, damageName, record.name),
		s_format("= %.2f ^8(Glory per second)", glory),
		s_format("%g / %.2f = %.1f s ^8(time to fill the Glory)", required, glory, fill),
		s_format("%.1f / (%.1f + %.1f) = %.3f ^8(uptime of the %.1f s buff)", duration, duration, fill, uptime, duration),
	}
end
-- Archon of Chayula's Glory rule for the main skill (Chayula's Will): the Archon skill of its group, the Archon Buff's duration and its
-- uptime, from the build's Chaos Hits. CalcPerform's Archon Buff approximation (doActorMisc) calls this too, so the buff's own and
-- "also grant" effects and the tornado's trigger rate share one uptime. Returns nothing without the Archon skill in the group
function calcs.chayulaGlory(env, mainSkill)
	local parent = groupSkillWith(env, mainSkill, "gloryPerChaosHit")
	if parent then
		local duration = data.archonBuffs.ArchonOfChayula.duration * calcLib.mod(env.player.modDB, nil, "ArchonDuration")
		local uptime, source, lines = gloryUptime(env, parent, "gloryPerChaosHit", "dealsChaos", duration, "Chaos")
		return parent, duration, uptime, source, lines
	end
end

-- SpearOfSolaris's Glory rule: Glory builds from inflicting Freeze, Shock or Ignite. Each application generates a percentage of
-- the enemy's Power as Glory (SpearOfSolaris, AncestralCry). Heavy Stun works the same way (HammerOfTheGods), with the
-- declared-event approximation below standing in for the per-hit chance. Returns Glory per second; there is no buff
-- duration to make an uptime from. Called at the end of the pass (CalcPerform.lua, after calcs.offence) because the
-- ailment/heavy-stun chance outputs it reads are offence outputs.
-- ponytail: the application rates come from the main skill's own ailment chances, not a build-wide event source like
-- gloryUptime uses; upgrade path = eventSource over ailment applications across the build's skills
function calcs.spearOfSolarisGlory(env, mainSkill, output)
	-- Find skills that generate glory from ailments (the main skill itself counts - it is in activeSkillList)
	local parent = groupSkillWith(env, mainSkill, "gloryPerFreeze")
		or groupSkillWith(env, mainSkill, "gloryPerIgnite")
		or groupSkillWith(env, mainSkill, "gloryPerShock")
		or groupSkillWith(env, mainSkill, "gloryPerHeavyStun")
	if not parent then return end

	-- The required Glory; without it there is nothing to fill
	-- (plain <=, not "not X > 0": in Lua "not" binds tighter than ">", so that form compares a boolean)
	if (parent.skillData.gloryRequired or 0) <= 0 then return end

	-- Ailment applications per second: hits per second x hit chance x ailment chance
	-- (same shape as the ShockSpread approximation in CalcPerform)
	local hitSpeed = output.HitSpeed or output.Speed or 0
	local hitChance = output.HitChance or 0
	local power = enemyPower(env)
	local glory, lines = 0, { }
	for _, ailment in ipairs({ { "Freeze", "gloryPerFreeze" }, { "Ignite", "gloryPerIgnite" }, { "Shock", "gloryPerShock" } }) do
		local rate = hitSpeed * (hitChance / 100) * m_min(output[ailment[1] .. "Chance"] or 0, 100) / 100
		local percent = parent.skillData[ailment[2]]
		if rate > 0 and percent then
			glory = glory + rate * percent / 100 * power
			t_insert(lines, s_format("%.2f x %g%% x %g ^8(%s applications per second x %% of the enemy's Power as Glory x Power)", rate, percent, power, ailment[1]))
		end
	end

	-- Heavy Stun (HammerOfTheGods): there is no per-hit Heavy Stun chance output — the rate is the declared-event
	-- approximation approxRates uses for the Enduring Impact charges (CalcPerform): a proportional share of hits
	-- closes the stun threshold, from the offence's HeavyStunBuildupAvg "Stun Buildup".
	-- ponytail: the buildup share has no accumulation/decay between hits (the same ceiling as the Enduring Impact
	-- approximation); upgrade path = a stun-event model.
	local stunPercent = parent.skillData.gloryPerHeavyStun
	local stunRate = hitSpeed * (hitChance / 100) * m_min(output.HeavyStunBuildupAvg or 0, 100) / 100
	if stunRate > 0 and stunPercent then
		glory = glory + stunRate * stunPercent / 100 * power
		t_insert(lines, s_format("%.2f x %g%% x %g ^8(Heavy Stuns per second x %% of the enemy's Power as Glory x Power)", stunRate, stunPercent, power))
	end

	-- "increased Glory generation" mods, same as the Glory rule above
	local gloryGenInc = env.player.modDB:Sum("INC", nil, "GloryGeneration") or 0
	if gloryGenInc > 0 then
		glory = glory * (1 + gloryGenInc / 100)
		t_insert(lines, s_format("x %.2f ^8(increased Glory generation)", 1 + gloryGenInc / 100))
	end
	if glory <= 0 then return end

	t_insert(lines, s_format("= %.2f ^8(Glory per second, for the %g Glory the skill needs)", glory, parent.skillData.gloryRequired))
	return parent, glory, lines
end

-- Skyfall's / Zerphi's Infamy's Glory rule: the skill spends Runic Ward (Skyfall) or Life (Zerphi's Infamy —
-- Life spends come from mana-cost-to-life-cost conversion mods) on use; "Generates X% of Runic Ward / Life spent
-- as Glory for this Skill". Glory per second = the skill's cost rate (CalcOffence's output.<Pool>PerSecondCost —
-- an exact cost rate, no event approximation needed) x the converted share. Called at the end of the pass
-- (CalcPerform.lua, after calcs.offence) because the PerSecondCost outputs are offence outputs.
-- ponytail: like the ailment Glory rule above this feeds the shared "Glory/s" display only; upgrade path = a
-- per-skill Glory display.
local spentResourceGloryPools = {
	{ key = "gloryPerWardSpent", cost = "WardPerSecondCost", label = "Runic Ward spent per second", resource = "Runic Ward" },
	{ key = "gloryPerLifeSpent", cost = "LifePerSecondCost", label = "Life spent per second", resource = "Life" },
}
function calcs.resourceSpentGlory(env, mainSkill, output)
	for _, pool in ipairs(spentResourceGloryPools) do
		local parent = groupSkillWith(env, mainSkill, pool.key)
		-- The required Glory; without it there is nothing to fill (see the <= note in spearOfSolarisGlory)
		if parent and (parent.skillData.gloryRequired or 0) > 0 then
			local percent = parent.skillData[pool.key]
			local rate = output[pool.cost] or 0
			if rate > 0 and percent then
				local glory = rate * percent / 100
				local gloryGenInc = env.player.modDB:Sum("INC", nil, "GloryGeneration") or 0
				if gloryGenInc > 0 then
					glory = glory * (1 + gloryGenInc / 100)
				end
				local lines = {
					s_format("%.2f x %g%% ^8(%s x %% of the %s spent as Glory)", rate, percent, pool.label, pool.resource),
					s_format("= %.2f ^8(Glory per second, for the %g Glory the skill needs)", glory, parent.skillData.gloryRequired),
				}
				return parent, glory, lines
			end
		end
	end
end

-- Eclipse's Glory/Darkness cycle (D-030): Eclipse is cast for its Glory cost; Glory accrues from the
-- Darkness gained (the Conceal support grants darknessPerStealthEntry per Stealth entry, scaled by
-- Eclipse's darkness_gained_+%_final_from_eclipse_to_grant); while active, Eclipse drains the Darkness
-- pool — a grace period, then a drain that escalates every second — and ends when the pool runs out.
-- Returns (uptime, lines): uptime = drainTime / (drainTime + fillTime), the share of the recast cycle
-- Eclipse is up. Returns nothing when the build has no Eclipse skill; 0 (with a line) when there is no
-- Darkness supply or no pool, so a build without the Conceal route is never credited.
-- ponytail: two approximations, both tagged for Phase-6 measurement: (1) the Stealth-entry frequency is
-- the approxStealthEntriesPerSecond config (no stealth model, D-017); (2) the cycle assumes each cast is
-- followed by a full refill at the steady-state entry rate — no Darkness accumulates during the drain
-- (Eclipse's -80% supply modifier applies while up), no Glory overfill between casts. Upgrade path =
-- an event-simulation model of the pool.
function calcs.eclipseUptime(env, mainSkill)
	-- Eclipse is a buff cast into its own slot; find it anywhere in the build (not just the main group)
	local eclipse
	for _, skill in ipairs(env.player.activeSkillList) do
		local data = skill.skillData
		if data.gloryPerDarknessGained and (data.gloryRequired or 0) > 0 and data.eclipseDrainDelay then
			eclipse = skill
			break
		end
	end
	if not eclipse then return end
	local data = eclipse.skillData

	-- Darkness supply: the Conceal support's per-entry grant on the supported (GrantsStealth) skill,
	-- scaled by Eclipse's final darkness-gain modifier; the entry frequency is the config approximation
	local perEntry = 0
	for _, skill in ipairs(env.player.activeSkillList) do
		perEntry = m_max(perEntry, skill.skillData.darknessPerStealthEntry or 0)
	end
	local entriesPerSec = env.player.modDB:GetMultiplier("ApproxStealthEntriesPerSecond") or 0
	local supplyMult = m_max(1 + (data.eclipseDarknessGainFinal or 0) / 100, 0)
	local darknessPerSec = perEntry * entriesPerSec * supplyMult

	-- Glory accrues at a percentage of the Darkness gained; "increased Glory generation" mods, same as
	-- the other Glory rules
	local gloryRate = darknessPerSec * data.gloryPerDarknessGained / 100
	local gloryGenInc = env.player.modDB:Sum("INC", nil, "GloryGeneration") or 0
	if gloryGenInc > 0 then
		gloryRate = gloryRate * (1 + gloryGenInc / 100)
	end
	if gloryRate <= 0 then
		return 0, { s_format("No Darkness supply to build Glory for %s (needs the Conceal support on a Stealth skill)", eclipse.activeEffect.grantedEffect.name) }
	end
	local fillTime = data.gloryRequired / gloryRate

	-- The pool Eclipse drains: the static pool (the default maximum Darkness, 30, plus "+N to Maximum Darkness" mods) plus what the supply
	-- accumulates during the fill phase. Darkness is its own resource in 1.0 (poe2db Darkness/Eclipse, 2026-12-18): the Nightguard keystone
	-- pool (Embrace the Night, D-069) is a separate pool Eclipse does not drain, so it is not counted here.
	local staticPool = env.data.gameConstants["BaseMaximumDarkness"] + (env.player.modDB:Sum("BASE", nil, "Darkness") or 0)
	local accumulated = darknessPerSec * fillTime
	local pool = staticPool + accumulated

	-- Drain simulation: grace, then the per-second drain escalates by the +% every update delay until the
	-- pool is empty (an escalating drain empties any realistic pool in a handful of steps; the cap only
	-- bounds the loop)
	local grace = data.eclipseDrainDelay
	local baseDrain = data.eclipseDarknessDrainPerMinute or 0
	local step = m_max(data.eclipseDrainUpdateDelay or 1, 0.001)
	local escalate = 1 + (data.eclipseDarknessDrainIncrease or 0) / 100
	local remaining, drainTime, rate, steps = pool, grace, baseDrain, 0
	while remaining > 0 and steps < 60 do
		local drain = rate * step
		if drain <= 0 then break end
		remaining = remaining - drain
		drainTime = drainTime + step
		rate = rate * escalate
		steps = steps + 1
	end
	if drainTime <= grace then
		-- no drain (empty pool, or degenerate zero-rate data): Eclipse ends the moment it is cast
		return 0, { s_format("No Darkness pool to drain for %s", eclipse.activeEffect.grantedEffect.name) }
	end

	local uptime = m_min(drainTime / (drainTime + fillTime), 1)
	local lines = {
		s_format("%.2f x %.2f x %.2f ^8(Darkness per Stealth entry x entries per second [approximation] x supply modifier)", perEntry, entriesPerSec, supplyMult),
		s_format("= %.2f ^8(Darkness per second)", darknessPerSec),
		s_format("%.2f ^8(Glory per second, %g%% of the Darkness gained)", gloryRate, data.gloryPerDarknessGained),
		s_format("%g / %.2f = %.1f s ^8(time to fill the %g Glory)", data.gloryRequired, gloryRate, fillTime, data.gloryRequired),
		s_format("%.1f ^8(Darkness pool: %.1f static + %.1f accumulated during the fill)", pool, staticPool, accumulated),
		s_format("%.1f s grace, then %.1f/s draining x%.1f every %.1f s = %.2f s up", grace, baseDrain, escalate, step, drainTime - grace),
		s_format("%.2f / (%.2f + %.2f) = %.3f ^8(uptime)", drainTime, drainTime, fillTime, uptime),
	}
	return uptime, lines
end

local function intervalTrigger(env, actor)
	local mainSkill = actor.mainSkill
	local skillData = mainSkill.skillData
	local modDB = env.player.modDB
	local source, rate, lines, parent, hits
	if skillData.intervalStarfall then
		parent = groupSkillWith(env, mainSkill, "walkingCalamityIntervalMs")
		if parent then
			local data = parent.skillData
			local enemies = m_max(modDB:GetMultiplier("ApproxEnemiesAroundYou"), 0)
			local more = m_min((data.walkingCalamityPerEnemy or 0) * m_max(enemies - (data.walkingCalamityIgnoreFirst or 0), 0), data.walkingCalamityCap or m_huge)
			local meteors = 1000 / data.walkingCalamityIntervalMs * (1 + more / 100)
			local every = m_max(data.walkingCalamityLargeEvery or 1, 1)
			-- the skill's second stat set is the large star (the first one is the small star)
			local effect = mainSkill.activeEffect
			local large = (env.mode == "CALCS" and effect.statSetCalcs or effect.statSet).index == 2
			local share = large and 1 / every or (every - 1) / every
			source, rate = parent, meteors * share
			lines = {
				s_format("1000 / %g ms x (1 + %g%%) = %.2f ^8(meteors per second; %g enemies around you, +%g%% for each after the first %g, at most +%g%%)", data.walkingCalamityIntervalMs, more, meteors, enemies, data.walkingCalamityPerEnemy or 0, data.walkingCalamityIgnoreFirst or 0, data.walkingCalamityCap or 0),
				s_format("x %.3f ^8(%s)", share, large and s_format("1 in %g meteors is a large star, this stat set", every) or "the other meteors are small stars, this stat set"),
			}
			-- Offence takes the Hit rate from the skill's own "hit time" (the meteor interval, 0.3 s, the large star's 2 s) and no mod can
			-- remove it, so the DPS multiplier turns that rate into the rate calculated here (Hit rate x hit time x rate / hit time)
			-- (from the skill's own multiplier each time: a second pass over the same skill must not compound it)
			local hitTime = skillData.hitTimeOverride
			if hitTime then
				skillData.baseDpsMultiplier = skillData.baseDpsMultiplier or skillData.dpsMultiplier or 1
				skillData.dpsMultiplier = skillData.baseDpsMultiplier * rate * hitTime
			end
			-- the other stat set's meteors (the large star's 1 in 15, or the small ones) deal their own damage: added to this skill's Total DPS
			-- (CalcOffence.lua, otherStatSetDps) at the full meteor rate, so the total is the weighted average of both sets per meteor
			local otherAverage, otherName = statSetAverageDamage(env, mainSkill, large and 1 or 2)
			skillData.otherStatSetDps = otherAverage * meteors * (1 - share)
			skillData.otherStatSetInfo = s_format("%.1f %s average damage x %.2f meteors per second x %.3f", otherAverage, otherName or "other stat set", meteors, 1 - share)
		end
	elseif skillData.intervalUnleash or skillData.intervalChayula then
		local unleash = skillData.intervalUnleash
		parent = groupSkillWith(env, mainSkill, unleash and "unleashIntervalMs" or "gloryPerChaosHit")
		if parent then
			local parentData = parent.skillData
			local duration, uptime, glorySkill, gloryLines
			local interval, count
			if unleash then
				duration = (parentData.duration or 0) * calcLib.mod(parent.skillModList, parent.skillCfg, "Duration")
				uptime, glorySkill, gloryLines = gloryUptime(env, parent, "gloryPerElementalHit", "dealsElemental", duration, "Elemental")
				interval = parentData.unleashIntervalMs / calcLib.mod(parent.skillModList, parent.skillCfg, "UnleashFrequency")
				count = 0
				for _, skill in ipairs(env.player.activeSkillList) do
					count = count + (skill.socketGroup == mainSkill.socketGroup and skill.skillData.intervalUnleash and 1 or 0)
				end
			else
				parent, duration, uptime, glorySkill, gloryLines = calcs.chayulaGlory(env, mainSkill)
				interval, count = 0, 1
				for _, stat in ipairs(parent.activeEffect.grantedEffect.statSets[1].constantStats) do
					if stat[1] == "archon_of_chayula_spawn_chaos_tornado_interval_ms" then
						interval = stat[2]
					end
				end
			end
			lines = gloryLines
			if uptime > 0 and interval > 0 then
				rate = 1000 / interval * uptime / m_max(count, 1)
				t_insert(lines, s_format("1000 / %.0f ms x %.3f%s = %.3f ^8(triggers of %s per second: every interval while the buff lasts, x uptime)", interval, uptime, count > 1 and s_format(" / %d", count) or "", rate, mainSkill.activeEffect.grantedEffect.name))
				-- Hits per cast (approximation, see the rules above): the DPS multiplier, from the skill's own multiplier each time (a
				-- second pass over the same skill must not compound it)
				local hitLine
				if unleash then
					hits = skillData.unleashHitsPerCast
					hitLine = hits and s_format("x %g ^8(approximation: Hits per cast from the skill's data, all on the one enemy)", hits)
				else
					local tornadoMs = 0
					for _, stat in ipairs(mainSkill.activeEffect.grantedEffect.statSets[1].constantStats) do
						if stat[1] == "archon_of_chayula_tornado_attack_interval_ms" then
							tornadoMs = stat[2]
						end
					end
					local tornado = (skillData.duration or 0) * calcLib.mod(mainSkill.skillModList, mainSkill.skillCfg, "Duration", "PrimaryDuration")
					hits = tornadoMs > 0 and tornado * 1000 / tornadoMs or nil
					hitLine = hits and s_format("x %.1f ^8(approximation: %.1f s tornado / %g ms attack interval = Hits per cast; it chases and Slows the enemy, assumed hit for its whole duration)", hits, tornado, tornadoMs)
				end
				if hits and hits ~= 1 then
					skillData.baseDpsMultiplier = skillData.baseDpsMultiplier or skillData.dpsMultiplier or 1
					skillData.dpsMultiplier = skillData.baseDpsMultiplier * hits
					t_insert(lines, hitLine)
				end
			end
			source = glorySkill or parent
		end
	elseif skillData.intervalMidnight then
		parent = mainSkill
		local record, skill = eventSource(env, function(skill, flags) return flags.hit and skill ~= mainSkill end, function(record) return record.rates.crits end)
		if record then
			local rare = env.enemyDB:Flag(nil, "Condition:RareOrUnique")
			local kills = modDB:GetMultiplier("ApproxKillsPerSecond")
			local critKills = m_min(kills * (record.rates.hits > 0 and record.rates.crits / record.rates.hits or 0), record.rates.crits)
			-- (the killed enemies are pack monsters of Power 1, as for the meta skills' kill Energy)
			local petals = (rare and record.rates.crits * (skillData.midnightSeedsOnRareCrit or 0) or 0) + critKills
			local perAttempt = skillData.midnightSeedsPerAttempt or 0
			local crystals = perAttempt > 0 and petals / perAttempt * (skillData.midnightCrystalsPerAttempt or 0) or 0
			local limit = (skillData.duration or 0) > 0 and (skillData.midnightMaxCrystals or m_huge) / skillData.duration or m_huge
			source, rate = skill, m_min(crystals, limit)
			lines = {
				s_format("%.2f ^8(Critical Hits per second of %s, the skill with the most)", record.rates.crits, record.name),
				s_format("%.2f x %g + %.2f = %.2f ^8(Arctic Petals per second: Critical Hits x Petals for a Rare or Unique enemy%s + Critical kills, Power 1 each)", rare and record.rates.crits or 0, skillData.midnightSeedsOnRareCrit or 0, critKills, petals, rare and "" or ", which the enemy isn't"),
				s_format("/ %g x %g = %.2f ^8(Ice Crystals per second: Petals per attempt, Crystals created per attempt)", perAttempt, skillData.midnightCrystalsPerAttempt or 0, crystals),
			}
			if crystals > limit then
				t_insert(lines, s_format("= %.2f ^8(at most %g Crystals per %.1f s Crystal duration)", limit, skillData.midnightMaxCrystals or 0, skillData.duration or 0))
			end
		end
	else
		return
	end
	if not parent then
		return
	end
	local name = parent.activeEffect.grantedEffect.name
	lines = lines or { }
	t_insert(lines, 1, "Approximation (Use approximations on): see the rules in CalcTriggers.lua, intervalTrigger")
	mainSkill.infoMessage2 = "Approximation: trigger rate from " .. (skillData.intervalMidnight and "the build's Critical Hits" or name .. "'s interval and events") .. (hits and hits ~= 1 and s_format(", %.0f Hits per cast", hits) or "")
	return { source = source or mainSkill, trigRate = rate or 0, triggerName = name, sourceRateBreakdown = lines, accumulatingSource = true }
end
-- ===== end of the interval triggers =====

local supportTriggerEvents = { }
-- Skills of items and nodes that trigger on what happens to you (rules with `build`: the rate comes from the approximation inputs,
-- not from a skill of the build; the skill is its own source). Only with Use approximations on, as above.
-- * Valako's Charge (Lightning Coil): "taking Lightning damage builds up charge ... Reaching full charge expends all charge to Trigger
--   this skill" (cast_on_damage_taken_threshold, in its first stat set: the damage that fills the charge; 100% chance). Rate = enemy
--   Hits on you per second x the share of them that deal Lightning damage x the share of the charge one such Hit fills (at most 1: all
--   charge is spent at once, so a Hit triggers at most once).
-- ponytail: a Lightning Hit deals the enemy Lightning damage of the configuration (the default enemy hit) less your Lightning
--   resistance, none of your other damage taken modifiers; upgrade path = the Lightning damage taken from the defence calculation
--   (the optimizer skips it by default).
t_insert(supportTriggerEvents, { key = "supportTriggerOnLightningDamageTaken", name = "Lightning damage taken", build = function(env, skill)
	local effect = skill.activeEffect
	local first = effect.grantedEffect.statSets[1]
	local threshold = 0
	for index, stat in ipairs(first.stats) do
		if stat == "cast_on_damage_taken_threshold" then
			threshold = first.levels[effect.level] and first.levels[effect.level][index] or 0
		end
	end
	local hits = env.player.modDB:GetMultiplier("ApproxEnemyHitsOnYouPerSecond")
	local share = env.player.modDB:GetMultiplier("ApproxEnemyLightningHitShare")
	local enemyDamage = tonumber(env.configInput.enemyLightningDamage) or tonumber(env.configPlaceholder.enemyLightningDamage) or 0
	local damage = enemyDamage * (1 - (env.player.output.LightningResist or 0) / 100)
	local filled = threshold > 0 and enemyDamage > 0 and m_min(damage / threshold, 1) or 1
	return hits * share / 100 * filled, {
		s_format("%.2f x %.0f%% ^8(enemy Hits on you per second x share of them that deal Lightning damage; an approximation)", hits, share),
		s_format("x %.2f ^8(share of the charge one Lightning Hit fills: %.0f Lightning damage taken / %.0f to fill it, at most 1)", filled, damage, threshold),
	}
end })
-- * Void Illusion (tree node): a copy of you is made on each dodge roll, and a copy an enemy destroys explodes (the explosion, the node's hidden
--   skill ExplodeVoidIllusionPlayer, one explosion per copy destroyed). Rate = the lower of dodge rolls and enemy Hits on you per
--   second (a copy has 1 Life and lasts 2 s, so an enemy Hit on it destroys it: every Hit on a copy counts as a Hit on you).
-- ponytail: every enemy Hit is taken to land on a copy while copies exist; upgrade path = copies alive (rolls x duration) x the share
--   of enemy attacks that pick a copy as target, measured in the game
t_insert(supportTriggerEvents, { key = "supportTriggerOnCopyDestroyed", name = "Illusions destroyed by enemies", build = function(env)
	local rolls = env.player.modDB:GetMultiplier("ApproxDodgeRollsPerSecond")
	local hits = env.player.modDB:GetMultiplier("ApproxEnemyHitsOnYouPerSecond")
	-- the copies are made by the node's Spawn skill, which has a cooldown (and stored uses) of its own
	local cap = m_huge
	for _, other in ipairs(env.player.activeSkillList) do
		if other.activeEffect.grantedEffect.id == "VoidIllusionSpawnPlayer" then
			local cooldown = calcSkillCooldown(other.skillModList, other.skillCfg, other.skillData)
			cap = cooldown > 0 and 1 / cooldown or m_huge
		end
	end
	return m_min(rolls, hits, cap), { s_format("min(%.2f, %.2f, %.2f) ^8(dodge rolls per second, enemy Hits on you per second, copies the cooldown of the Spawn skill allows: one copy per roll, destroyed by an enemy Hit; an approximation)", rolls, hits, cap) }
end })

-- Elemental Storm and Elemental Expression trigger through upstream's configTable; their rules stay here for the optimiser only, which
-- adds a source group for a skill marked with a rule's `key` (ModParser.lua) from the gems its `source` and `gem` filters accept
t_insert(supportTriggerEvents, { key = "supportTriggerOnSpellCrit", name = "Critical Hits with Spells that deal Elemental damage", source = function(skill, flags)
	return flags.hit and skill.skillTypes[SkillType.Spell]
end, gem = function(types)
	return types[SkillType.Fire] or types[SkillType.Cold] or types[SkillType.Lightning]
end })
t_insert(supportTriggerEvents, { key = "supportTriggerOnMeleeCrit", name = "Critical Hits with Melee Attacks", source = function(skill, flags)
	return flags.hit and skill.skillTypes[SkillType.Melee] and skill.skillTypes[SkillType.Attack]
end })
calcs.supportTriggerEvents = supportTriggerEvents
-- The interval skills (intervalTrigger) that take their Hits from the build's skills (eventSource) have their own rules above, not in
-- supportTriggerEvents; the optimiser adds a source group for them with `source`, the skill types that can cause the event.
-- The calculation picks the skill with the most events by itself, a candidate without them (no Critical Hits) leaves the rate at 0
-- and the optimiser drops it.
-- ponytail: only Midnight Zenith is listed. Apocalypse (intervalUnleash) and Archon of Chayula (intervalChayula) take their Hits
-- from the build too, but measured with this rule (quick runs, 2 rounds) they scored no better (Archon 7.35k vs 7.43k, Apocalypse
-- 0.90M vs 1.10M, search noise): the auxiliary step already finds a Hit skill for them (Essence Drain, Thunderstorm). Upgrade path =
-- add `{ key = "intervalUnleash", ... }` here, once a source that the auxiliary step can't find is shown
local function anyHit(skill, flags)
	return flags.hit and (skill.skillTypes[SkillType.Attack] or skill.skillTypes[SkillType.Damage] or skill.skillTypes[SkillType.Projectile])
end
calcs.intervalSourceRules = {
	{ key = "intervalMidnight", name = "Critical Hits", source = anyHit },
}

-- The approximation's rate for the main skill: an interval or Glory trigger, else a rule with `build`. Returns nothing for a skill
-- it doesn't model
local function approxTriggerConfig(env, actor)
	local interval = intervalTrigger(env, actor)
	if interval then
		return interval
	end
	local mainSkill = actor.mainSkill
	for _, rule in ipairs(supportTriggerEvents) do
		if rule.build and mainSkill.skillData[rule.key] then
			local srcInstance = mainSkill.activeEffect.srcInstance
			local triggeredName = srcInstance and srcInstance.gemData and srcInstance.gemData.name or mainSkill.activeEffect.grantedEffect.name
			local rate, lines = rule.build(env, mainSkill)
			if rate == 0 then
				mainSkill.infoMessage2 = s_format("No %s to trigger %s: no triggers", rule.name, triggeredName)
			end
			-- nothing to align without a cooldown: every event triggers
			return { source = mainSkill, trigRate = rate, triggerName = triggeredName, sourceRateBreakdown = lines, accumulatingSource = not mainSkill.skillData.cooldown }
		end
	end
end

-- Applies an approximation's rate (approxTriggerConfig) to the main skill like defaultTriggerHandler: capped by the triggered skill's
-- cooldown, at once for a source that accumulates (an interval, stored uses), else aligned with the cooldown (calcCooldownAlignmentImpact).
-- Returns true when it modelled the skill
---@param env Env
---@param actor Actor
local function approxTrigger(env, actor)
	-- a limited calculation (statSetAverageDamage's copy of the other stat set) stays a self-cast, so it can't recurse
	if env.limitedSkills and env.limitedSkills[cacheSkillUUID(actor.mainSkill, env)] then
		return
	end
	local config = approxTriggerConfig(env, actor)
	if not config then
		return
	end
	local output, breakdown, skill = actor.output, actor.breakdown, actor.mainSkill
	local skillData = skill.skillData
	skillData.ignoresTickRate = skillData.ignoresTickRate or (skillData.storedUses or 0) > 1
	local cooldown, rounded, _, _, cooldownAdjusted = calcSkillCooldown(skill.skillModList, skill.skillCfg, skillData)
	if skillData.ignoresTickRate then
		cooldown = cooldownAdjusted
	end
	local rate = config.trigRate
	output.TriggerRateCap = cooldown > 0 and 1 / cooldown or m_huge
	output.EffectiveSourceRate = rate
	if config.accumulatingSource or skillData.ignoresTickRate or cooldown <= 0 or rate <= 0 then
		output.SkillTriggerRate = m_min(output.TriggerRateCap, rate)
	else
		output.SkillTriggerRate = calcCooldownAlignmentImpact(rate, cooldown, 100, 0)
	end
	skillData.triggered = true
	skillData.triggerRate = output.SkillTriggerRate
	output.Speed = output.SkillTriggerRate
	local source = config.source
	local sourceName = source.activeEffect.grantedEffect.name
	-- (no addTriggerSkillMods: an interval's or Glory's source is not a skill that triggers this one)
	if source ~= skill then
		skillData.triggerSourceUUID = cacheSkillUUID(source, env)
		skill.infoMessage = (config.triggerName ~= sourceName and config.triggerName or skill.activeEffect.grantedEffect.name) .. "'s Trigger: " .. sourceName
	else
		skill.infoMessage = skill.triggeredBy and skill.triggeredBy.grantedEffect.name or config.triggerName .. " Trigger"
	end
	skill.infoTrigger = config.triggerName
	if breakdown then
		breakdown.EffectiveSourceRate = config.sourceRateBreakdown or { }
		t_insert(breakdown.EffectiveSourceRate, s_format("= %.2f ^8(Effective source rate)", rate))
		if cooldown > 0 then
			breakdown.TriggerRateCap = {
				s_format("1 / %.3fs ^8(cooldown of %s%s)", cooldown, skill.activeEffect.grantedEffect.name, rounded and not skillData.ignoresTickRate and ", rounded up to nearest server tick" or ""),
				s_format("= %.2f ^8per second", output.TriggerRateCap),
			}
		end
		breakdown.SkillTriggerRate = {
			s_format("%.2f ^8(Effective source rate)", rate),
			s_format("= %.2f ^8per second%s", output.SkillTriggerRate, output.SkillTriggerRate < rate and " (cooldown)" or ""),
		}
	end
	return true
end
-- ===== end of the fork approximations =====

-- Results of these skills depend on other skills, so they can't be cached by their own mods
---@param skill ActiveSkill
---@return boolean
function calcs.hasTriggerConfig(skill)
	return configTable[skill.activeEffect.grantedEffect.id] ~= nil
end

---@param env Env
---@param actor Actor?
function calcs.triggers(env, actor)
	if not actor or getSkillFlags(env, actor.mainSkill).disable then
		return
	end
	local triggerConfig = configTable[actor.mainSkill.activeEffect.grantedEffect.id]
	if triggerConfig then
		defaultTriggerHandler(env, actor, triggerConfig)
		return
	end
	local useApproximations = env.player.modDB:Flag(nil, "Condition:UseApproximations")
	if actor == env.player and actor.mainSkill.skillData.supportTriggerChance and useApproximations and approxTrigger(env, actor) then
		return
	end
	-- Only Energy based meta gems are handled here. Other triggers such as Blasphemy keep their own flags
	local triggeredBy = actor.mainSkill.triggeredBy
	if not (triggeredBy and actor.mainSkill.skillData.energyPerCastTimeMs) then
		return
	end
	local config = metaGemConfigs[triggeredBy.grantedEffect.id]
	local metaSkill = findMetaGemSkill(env, actor)
	local approximationOff = config and config.approximation and not useApproximations
	if config and metaSkill and not approximationOff then
		metaGemTriggerHandler(env, actor, metaSkill, config)
	else
		local triggerName = metaSkill and metaSkill.activeEffect.grantedEffect.name or triggeredBy.grantedEffect.name
		assumeSelfCast(actor.mainSkill, s_format(approximationOff and "%s is only modelled with Use approximations on" or "%s is not supported yet", triggerName))
	end
end
