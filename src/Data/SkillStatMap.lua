-- Path of Building
--
-- Stat to internal modifier mapping table for skills
-- Stat data (c) Grinding Gear Games
--
return function(mod, flag, skill)
	return {
--
-- Skill data modifiers
--
["base_skill_effect_duration"] = {
	skill("duration", nil),
	div = 1000,
},
["base_secondary_skill_effect_duration"] = {
	skill("durationSecondary", nil),
	div = 1000,
},
["base_tertiary_skill_effect_duration"] = {
	skill("durationTertiary", nil),
	div = 1000,
},
["spell_minimum_base_physical_damage"] = {
	skill("PhysicalMin", nil),
},
["secondary_minimum_base_physical_damage"] = {
	skill("PhysicalMin", nil),
},
["spell_maximum_base_physical_damage"] = {
	skill("PhysicalMax", nil),
},
["secondary_maximum_base_physical_damage"] = {
	skill("PhysicalMax", nil),
},
["spell_minimum_base_lightning_damage"] = {
	skill("LightningMin", nil),
},
["secondary_minimum_base_lightning_damage"] = {
	skill("LightningMin", nil),
},
["spell_maximum_base_lightning_damage"] = {
	skill("LightningMax", nil),
},
["secondary_maximum_base_lightning_damage"] = {
	skill("LightningMax", nil),
},
["spell_minimum_base_cold_damage"] = {
	skill("ColdMin", nil),
},
["secondary_minimum_base_cold_damage"] = {
	skill("ColdMin", nil),
},
["spell_maximum_base_cold_damage"] = {
	skill("ColdMax", nil),
},
["secondary_maximum_base_cold_damage"] = {
	skill("ColdMax", nil),
},
["spell_minimum_base_fire_damage"] = {
	skill("FireMin", nil),
},
["secondary_minimum_base_fire_damage"] = {
	skill("FireMin", nil),
},
["spell_maximum_base_fire_damage"] = {
	skill("FireMax", nil),
},
["secondary_maximum_base_fire_damage"] = {
	skill("FireMax", nil),
},
["spell_minimum_base_chaos_damage"] = {
	skill("ChaosMin", nil),
},
["secondary_minimum_base_chaos_damage"] = {
	skill("ChaosMin", nil),
},
["spell_maximum_base_chaos_damage"] = {
	skill("ChaosMax", nil),
},
["secondary_maximum_base_chaos_damage"] = {
	skill("ChaosMax", nil),
},
["spell_minimum_base_lightning_damage_per_removable_power_charge"] = {
	skill("LightningMin", nil, { type = "Multiplier", var = "RemovablePowerCharge" }),
},
["spell_maximum_base_lightning_damage_per_removable_power_charge"] = {
	skill("LightningMax", nil, { type = "Multiplier", var = "RemovablePowerCharge" }),
},
["spell_minimum_base_fire_damage_per_removable_endurance_charge"] = {
	skill("FireMin", nil, { type = "Multiplier", var = "RemovableEnduranceCharge" }),
},
["spell_maximum_base_fire_damage_per_removable_endurance_charge"] = {
	skill("FireMax", nil, { type = "Multiplier", var = "RemovableEnduranceCharge" }),
},
["spell_minimum_base_cold_damage_per_removable_frenzy_charge"] = {
	skill("ColdMin", nil, { type = "Multiplier", var = "RemovableFrenzyCharge" }),
},
["spell_maximum_base_cold_damage_per_removable_frenzy_charge"] = {
	skill("ColdMax", nil, { type = "Multiplier", var = "RemovableFrenzyCharge" }),
},
["spell_minimum_base_cold_damage_+_per_10_intelligence"] = {
	skill("ColdMin", nil, { type = "PerStat", stat = "Int", div = 10 }),
},
["spell_maximum_base_cold_damage_+_per_10_intelligence"] = {
	skill("ColdMax", nil, { type = "PerStat", stat = "Int", div = 10 }),
},
["base_cold_damage_to_deal_per_minute"] = {
	skill("ColdDot", nil),
	div = 60,
},
["base_fire_damage_to_deal_per_minute"] = {
	skill("FireDot", nil),
	div = 60,
},
["base_chaos_damage_to_deal_per_minute"] = {
	skill("ChaosDot", nil),
	div = 60,
},
["base_physical_damage_to_deal_per_minute"] = {
	skill("PhysicalDot", nil),
	div = 60,
},
-- Decay (1.0)
["base_decay_to_inflict_per_minute"] = {
	skill("decayPerSecond", nil),
	div = 60,
},
["base_decay_to_consume_per_minute"] = {
	skill("decayRemovedPerSecond", nil),
	div = 60,
},
["base_chaos_damage_to_deal_per_minute_if_target_has_decay"] = {
	skill("ChaosDotIfDecay", nil),
	div = 60,
},
["support_decay_decay_inflicted_+%_final"] = {
	mod("DecayInflicted", "MORE", nil),
},
["support_decay_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["critical_ailment_dot_multiplier_+"] = {
	mod("DotMultiplier", "BASE", nil, 0, 0, {type = "Condition", var = "CriticalStrike"})
},
["base_skill_show_average_damage_instead_of_dps"] = {
	skill("showAverage", true),
},
["skill_requires_X_ultimate_charge"] = {
	skill("showAverage", true),
},
["cast_time_overrides_attack_duration"] = {
	skill("castTimeOverridesAttackTime", true),
},
["spell_cast_time_cannot_be_modified"] = {
	skill("fixedCastTime", true),
},
["base_minimum_channel_time_ms"] = {
	skill("minChannelTime", true),
	div = 1000,
},
["global_always_hit"] = {
	skill("cannotBeEvaded", true),
},
["bleed_duration_is_skill_duration"] = {
	skill("bleedDurationIsSkillDuration", true),
},
["poison_duration_is_skill_duration"] = {
	skill("poisonDurationIsSkillDuration", true),
},
["cannot_poison_poisoned_enemies"] = {
	flag("Condition:SinglePoison"),
},
["number_of_additional_poison_stacks_while_dual_wielding"] = {
	-- D-020 (F3a): Viper Strike "while Dual Wielding, you can apply 1 additional Poison". Escalating Poison
	-- precedent (sup_dex.lua): +1 PoisonStacks BASE and enable stack handling; the mod is DualWielding-gated so
	-- a non-DW build keeps its single stack (the flag alone is harmless: maxStacks = 1 + 0).
	mod("PoisonStacks", "BASE", nil, 0, 0, { type = "Condition", var = "DualWielding" }),
	flag("PoisonCanStack"),
},
["spell_damage_modifiers_apply_to_skill_dot"] = {
	skill("dotIsSpell", true),
},
["projectile_damage_modifiers_apply_to_skill_dot"] = {
	skill("dotIsProjectile", true),
},
["additive_mine_duration_modifiers_apply_to_buff_effect_duration"] = {
	skill("mineDurationAppliesToSkill", true),
},
["perfectly_timed"] = {
	flag("Condition:PerfectTiming"),
},
["additive_arrow_speed_modifiers_apply_to_area_of_effect"] = {
	skill("arrowSpeedAppliesToAreaOfEffect", true),
},
["modifiers_to_warcry_damage_also_apply_to_this"] = {
	flag("WarcryDamageAppliesToSkill"),
},
["skill_triggered_manually_by_other_skill"] = {
	flag("Condition:Empowered"),
},
["skill_buff_effect_+%"] = {
	mod("BuffEffect", "INC", nil)
},
["base_skill_reserve_life_instead_of_mana"] = {
	flag("BloodMagicReserved"),
},
["skill_reserves_X_life_permyriad_per_spirit_instead_of_spirit"] = {
	mod("LifeReservePercentPerSpirit", "BASE", nil),
	div = 100,
},
["display_skill_reserves_in_all_weapon_sets"] = {
	skill("reservesInAllWeaponSets", true),
},
["base_skill_cost_life_instead_of_mana"] = {
	flag("CostLifeInsteadOfMana"),
},
["generic_ongoing_triggerer_is_invocation_skill"] = {
	flag("Condition:InvocationSkill"),
},
-- Meta skills that gain Energy and trigger socketed Spells (CalcTriggers.lua, metaEnergyTrigger)
-- Merge note (sync with upstream 1.0): the fork (energyOn*, triggersAtMaximumEnergy, maximumEnergy...) and upstream (energyPerPowerOn*, triggersAtMaxEnergy, maxEnergy...)
-- name the same skillData fields differently, so each stat maps to both; CalcTriggers.lua reads one set - drop the other set once that model is settled.
["triggered_by_generic_ongoing_trigger"] = {
	skill("triggeredByMeta", true),
},
["generic_ongoing_trigger_1_maximum_energy_per_Xms_total_cast_time"] = {
	skill("energyPerCastTimeMs", nil),
},
["generic_ongoing_trigger_triggers_at_maximum_energy"] = {
	skill("triggersAtMaximumEnergy", true),
	skill("triggersAtMaxEnergy", true),
},
["generic_ongoing_trigger_maximum_energy_is_total_of_socketed_skills"] = {
	skill("maximumEnergyIsTotal", true),
	skill("maxEnergyFromSocketedSkills", true),
},
["generic_ongoing_trigger_maximum_energy"] = {
	skill("maximumEnergy", nil),
	skill("maxEnergy", nil),
},
["energy_generated_+%"] = {
	mod("EnergyGenerated", "INC", nil),
},
["skill_maximum_energy_+%"] = {
	mod("MaximumEnergy", "INC", nil),
},
["trigger_skills_refund_half_energy_spent_chance_%"] = {
	mod("EnergyRefundChance", "BASE", nil),
},
-- the most objects of a triggered skill alive at once (Elemental Storm; CalcOffence.lua, triggerOverlapsDuration)
["number_of_tornados_allowed"] = {
	skill("instanceLimit", nil),
},
["trigger_meta_gem_damage_+%_final"] = {
	-- only when triggered: a meta-triggered Spell PoB calculates as self-cast (approximations off) keeps its damage
	mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "SkillIsTriggered" }),
},
-- Supports that grant a skill and trigger it on an event of the skill they support (CalcTriggers.lua, supportTrigger), only with
-- Use approximations on. The granted skill's own "triggered by" chance names the event; the support's chance goes on the supported
-- skill under "triggerChance:<granted skill's name>", which also marks it as the event source.
["chance_to_trigger_volcanic_eruption"] = {
	skill("supportTriggerChance", nil),
	skill("supportTriggerOnHitVsIgnited", nil),
	mod("TriggerChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited" }),
},
["triggered_by_fiery_death_support_%"] = {
	skill("supportTriggerChance", nil),
	skill("supportTriggerOnIgnitedKill", nil),
},
["supported_skill_triggers_living_lightning_on_dealing_lightning_damage"] = {
	skill("triggerChance:Living Lightning", nil),
	value = 100,
},
["support_trigger_mana_flare_on_crit"] = {
	skill("triggerChance:Mana Flare", nil),
	mod("TriggeredSkillMod", "LIST", { mod = flag("TriggerOnCrit", { type = "SkillName", skillName = "Mana Flare" }) }),
	value = 100,
},
["grounding_shocks_chance_%_to_create_orb_on_shocking_enemy"] = {
	skill("triggerChance:Static Shocks", nil),
},
["support_fan_the_flames_trigger_explosion_on_hit_vs_ignited_enemies"] = {
	skill("triggerChance:Fan the Flames", nil),
	mod("TriggeredSkillMod", "LIST", { mod = mod("TriggerChance", "BASE", nil, 0, 0, { type = "SkillName", skillName = "Fan the Flames" }, { type = "ActorCondition", actor = "enemy", var = "Ignited" }) }),
	value = 100,
},
["support_volcanic_eruption_%_chance_to_trigger_vs_ignited_enemies"] = {
	skill("triggerChance:Volcanic Eruption", nil),
},
["chance_to_trigger_fiery_death_on_ignited_enemy_death_%"] = {
	skill("triggerChance:Fiery Death", nil),
	mod("TriggeredSkillMod", "LIST", { mod = mod("TriggerChance", "BASE", nil, 0, 0, { type = "SkillName", skillName = "Fiery Death" }, { type = "ActorCondition", actor = "enemy", var = "Ignited" }) }),
},
["cast_on_crit_gain_X_centienergy_per_monster_power_on_crit"] = {
	skill("energyOnCrit", nil),
	skill("energyPerPowerOnCrit", nil),
	div = 100,
},
["cast_on_shock_gain_X_centienergy_per_monster_power_on_shock"] = {
	skill("energyOnShock", nil),
	skill("energyPerPowerOnShock", nil),
	div = 100,
},
["elemental_invocation_gain_X_centienergy_per_monster_power_on_shock"] = {
	skill("energyOnShock", nil),
	skill("energyPerPowerOnShock", nil),
	div = 100,
},
["cast_on_ignite_gain_X_centienergy_per_monster_power_on_ignite"] = {
	skill("energyOnIgnite", nil),
	skill("energyPerPowerOnIgnite", nil),
	div = 100,
},
["elemental_invocation_gain_X_centienergy_per_monster_power_on_ignite"] = {
	skill("energyOnIgnite", nil),
	skill("energyPerPowerOnIgnite", nil),
	div = 100,
},
["cast_fire_spell_on_hit_gain_X_centienergy_per_monster_power_on_hit"] = {
	skill("energyOnMeleeHit", nil),
	skill("energyPerPowerOnMeleeHit", nil),
	div = 100,
},
["cast_lightning_spell_on_hit_gain_X_centienergy_per_monster_power_on_hit"] = {
	skill("energyOnMeleeHit", nil),
	skill("energyPerPowerOnMeleeHit", nil),
	div = 100,
},
-- (no divisor: the stat description reads "Gains {0} Energy when you kill an enemy with a Melee Hit" with the raw 300, unlike the
-- other centienergy stats, which divide by 100; poe2db also shows 300)
["cast_on_melee_kill_gain_X_centienergy_per_monster_power_on_melee_kill"] = {
	skill("energyOnMeleeKill", nil),
},
["melee_kill_invocation_gain_X_centienergy_per_monster_power_on_melee_kill"] = {
	skill("energyOnMeleeKill", nil),
	div = 100,
},
-- Meta gem Energy
-- Applied by the hidden support to each skill socketed in the meta gem
["cast_on_dodge_dodge_roll_distance_granted_+"] = {
	mod("DodgeRollDistance", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }),
	div = 10,
},
-- Energy that meta gems gain from this skill's hits
["active_skill_energy_generated_+%_final"] = {
	mod("EnergyGeneratedFromSkill", "MORE", nil),
},
["cast_on_dodge_roll_gain_X_centienergy_per_unit_travelled_while_dodge_rolling"] = {
	skill("energyPerMetreDodgeRolling", nil),
	div = 100,
},
["cast_on_freeze_gain_X_centienergy_per_monster_power_on_freeze"] = {
	skill("energyPerPowerOnFreeze", nil),
	div = 100,
},
["elemental_invocation_gain_X_centienergy_per_monster_power_on_freeze"] = {
	skill("energyPerPowerOnFreeze", nil),
	div = 100,
},
["cast_on_block_gain_X_centienergy_on_block"] = {
	skill("energyOnBlock", nil),
	div = 100,
},
["spellslinger_invocation_gain_X_centienergy_per_10ms_base_cast_time"] = {
	skill("energyPer10msCastTime", nil),
	div = 100,
},
["cast_on_using_charm_gain_X_centienergy_per_charm_charge_used_on_using_charm"] = {
	skill("energyPerCharmCharge", nil),
	div = 100,
},
["base_skill_cost_life_instead_of_mana_%"] = {
	mod("HybridManaAndLifeCost_Life", "BASE", nil),
},
["base_active_skill_totem_level"] = {
	skill("totemLevel", nil),
},
["totem_support_gem_level"] = {
	skill("totemLevel", nil),
},
["spell_uncastable_if_triggerable"] = {
	skill("triggered", true, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["unique_mjolner_lightning_spells_triggered"] = {
	skill("triggeredByMjolner", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Lightning }),
},
["unique_cospris_malice_cold_spells_triggered"] = {
	skill("triggeredByCospris", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }, { type = "SkillType", skillType = SkillType.Cold }),
	skill("triggerOnCrit", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }, { type = "SkillType", skillType = SkillType.Cold }),
},
["skill_has_trigger_from_unique_item"] = {
	skill("triggeredByUnique", true, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["skill_triggered_when_you_focus_chance_%"] = {
	skill("chanceToTriggerOnFocus", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
	div = 100,
},
["spell_has_trigger_from_crafted_item_mod"] = {
	skill("triggeredByCraft", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
},
["support_cast_on_mana_spent"] = {
	skill("triggeredByKitavaThirst", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
},
["cast_when_cast_curse_%"] = {
	skill("chanceToTriggerCurseOnCurse", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Hex }),
},
["display_mirage_warriors_no_spirit_strikes"] = {
	skill("triggeredBySaviour", true, { type = "SkillType", skillType = SkillType.Attack } ),
},
["cast_spell_on_linked_attack_crit"] = {
	skill("triggeredByCoc", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
	skill("triggerOnCrit", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
},
["cast_linked_spells_on_attack_crit_%"] = {
	skill("chanceToTriggerOnCrit", nil, { type = "SkillType", skillType = SkillType.Attack }),
},
["chance_to_trigger_carried_spectral_bell_shockwave_on_crit_%"] = {
	skill("triggerOnCrit", true),
	skill("chanceToTriggerOnCrit", nil),
},
["triggered_on_critical_strike_%"] = {
	skill("triggerOnCrit", true),
	skill("chanceToTriggerOnCrit", nil),
},
["support_mana_flare_%_of_current_mana_consumed"] = {
	mod("FireMin", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Mana", percentVar = "CurrentManaPercentage" }),
	mod("FireMax", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Mana", percentVar = "CurrentManaPercentage" }),
	div = 100,
},
["triggered_by_frozen_spite_support_%"] = {
	mod("TriggerChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Frozen" }),
},
["triggered_by_support_electrocute_lineage_%"] = {
	mod("TriggerChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Electrocuted" }),
},
["triggered_by_bone_shrapnel_support_%"] = {
	mod("TriggerChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Pinned" }),
},
["triggered_on_killing_shocked_enemy_%_with_enemy_location_as_origin"] = {
	mod("TriggerChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked" }),
},
["cast_spell_on_linked_melee_kill"] = {
	skill("triggeredByMeleeKill", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }, { type = "Condition", var = "KilledRecently" }),
},
["cast_linked_spells_on_melee_kill_%"] = {
	skill("chanceToTriggerOnMeleeKill", nil , { type = "SkillType", skillType = SkillType.Attack }, { type = "SkillType", skillType = SkillType.Melee })
},
["cast_spell_while_linked_skill_channelling"] = {
	skill("triggeredWhileChannelling", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
},
["skill_triggered_by_snipe"] = {
	skill("triggeredBySnipe", true, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["triggered_by_spiritual_cry"] = {
	skill("triggeredByGeneralsCry", true, { type = "SkillType", skillType = SkillType.Melee }, { type = "SkillType", skillType = SkillType.Attack }),
},
["cast_on_damage_taken_threshold"] = {
	skill("triggeredByDamageTaken", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
	-- Valako's Charge (the only skill with this stat, in both of its stat sets): triggered by Lightning damage taken, with Use
	-- approximations on (CalcTriggers.lua, supportTrigger)
	{
		skill("supportTriggerChance", nil),
		skill("supportTriggerOnLightningDamageTaken", nil),
		value = 100,
	},
},
-- Void Illusion's explosion, the hidden skill of the node (CalcTriggers.lua, supportTrigger, with Use approximations on)
["triggered_by_void_illusion_death"] = {
	{
		skill("supportTriggerChance", nil),
		skill("supportTriggerOnCopyDestroyed", nil),
		value = 100,
	},
},
-- Runic Tempering (CalcOffence.lua, its backlash with Use approximations on): the time between backlashes
["runic_tempering_backlash_cooldown_ms"] = {
	skill("runicTemperingBacklashCooldown", nil),
	div = 1000,
},
["support_autocast_instant_spells"] = {
	skill("triggeredByAutomation", nil, { type = "SkillType", skillTypeList = {SkillType.Triggerable, SkillType.Spell, SkillType.Instant} }),
},
["support_autocast_warcries"] = {
	skill("triggeredByAutoCry", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Warcry }),
},
["cast_on_stunned_%"] = {
	skill("chanceToTriggerOnStun", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
},
["trigger_on_attack_hit_against_rare_or_unique"] = {
	skill("triggerMarkOnRareOrUnique", true, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Mark }),
},
["melee_counterattack_trigger_on_block_%"] = {
	skill("chanceToTriggerCounterattackOnBlock", nil, { type = "SkillType", skillType = SkillType.Attack }, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["melee_counterattack_trigger_on_hit_%"] = {
	skill("chanceToTriggerCounterAttackOnHit", nil, { type = "SkillType", skillType = SkillType.Attack }, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["holy_relic_trigger_on_parent_attack_%"] = {
	skill("chanceToTriggerOnParentAttack", true, { type = "SkillType", skillType = SkillType.Triggerable }),
},
["skill_can_own_mirage_archers"] = {
	skill("triggeredByMirageArcher", true, { type = "SkillType", skillType = SkillType.MirageArcherCanUse }),
},
["summon_sacred_wisps_on_hit"] = {
	skill("triggeredBySacredWisps", true,  { type = "SkillType", skillTypeList = {SkillType.Spell, SkillType.RangedAttack}}),
},
["skill_double_hits_when_dual_wielding"] = {
	skill("doubleHitsWhenDualWielding", true),
},
["skill_combines_hits_when_dual_wielding"] = { -- NOTE: This is before PoE2 has "combined hit" dual wield skills, so stat will have to be updated in the future
	skill("combinesHitsWhenDualWielding", true),
},
["support_spell_echo_number_of_echo_cascades"] = {
	mod("RepeatCount", "BASE", nil, 0, 0, {type = "SkillType", skillType = SkillType.Cascadable }),
},
["support_spell_echo_area_of_effect_+%"] = {
	mod("RepeatAreaOfEffect", "INC", nil),
},
["echoed_spell_area_of_effect_+%"] = {
	mod("RepeatAreaOfEffect", "INC", nil),
},
["base_melee_attack_repeat_count"] = {
	mod("RepeatCount", "BASE", nil, 0, 0, { type = "ModFlagOr", modFlags = bit.bor(ModFlag.WeaponMelee, ModFlag.Unarmed) }),
	mod("RepeatCount", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.RequiresShield }),
},
["skill_repeat_count"] = {
	mod("RepeatCount", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Multicastable }),
},
-- Echoing Cry: warcries echo extra times (the repeat machinery in CalcOffence is Warcry-gated by this tag)
["base_warcry_echo_X_times"] = {
	mod("RepeatCount", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Warcry }),
},
["warcry_echo_area_of_effect_+%_final_per_repeat"] = {
	mod("RepeatPerRepeatAreaOfEffect", "MORE", nil),
},
["disable_skill_repeats"] = {
	flag("CannotRepeat"),
},
["display_skill_minions_level_is_corpse_level"] = {
	skill("minionLevelIsEnemyLevel", true),
},
["display_minion_level_from_triggering_skill_level"] = {
	skill("minionLevelIsTriggeredSkillLevel", true),
},
["active_skill_minion_added_damage_+%_final"] = {
	skill("minionDamageEffectiveness", nil),
},
["corpse_explosion_monster_life_%"] = {
	skill("corpseExplosionLifeMultiplier", nil),
	div = 100,
},
["corpse_explosion_monster_life_permillage_physical"] = {
	skill("corpseExplosionLifeMultiplier", nil),
	div = 1000,
},
["spell_base_fire_damage_%_maximum_life"] = {
	skill("selfFireExplosionLifeMultiplier", nil),
	div = 100,
},
-- for some reason DeathWish adds another stat with same effect as above
["skill_minion_explosion_life_%"] = {
	skill("selfFireExplosionLifeMultiplier", nil),
	div = 100,
},
["deal_chaos_damage_per_second_for_10_seconds_on_hit"] = {
	mod("SkillData", "LIST", { key = "decay", value = nil, merge = "MAX" }),
},
["base_spell_cast_time_ms_override"] = {
	skill("castTimeOverride", nil),
	div = 1000,
},
["skill_cannot_gain_repeat_bonuses"] = {
	flag("NoRepeatBonuses"),
},
["hazard_rearm_%_chance"] = {
	mod("HazardRearmChance", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Hazard } ),
},
-- G4-2: "Hazards/Traps created by Supported Skills have N% Surpassing Chance to Rearm" -> same mod; consumer CalcOffence:1953
-- (DPS MORE, only on skills with the CanCreateHazards flag), so a trap without is_hazard gets no DPS credit.
["hazard_rearm_surpassing_%_chance"] = {
	mod("HazardRearmChance", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Hazard } ),
},
["trap_rearm_surpassing_%_chance"] = {
	mod("HazardRearmChance", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Hazard } ),
},
["movement_speed_+%_final_while_performing_action"] = {
	mod("SkillMovementSpeed", "MORE", nil),
},
["support_mobility_movement_speed_penalty_+%_final_while_performing_action"] = {
	mod("MovementSpeedPenalty", "MORE", nil),
},
["support_deliberation_movement_speed_penalty_+%_final_while_performing_action"] = {
	mod("MovementSpeedPenalty", "MORE", nil),
},
["movement_speed_penalty_+%_while_performing_action"] = {
	mod("MovementSpeedPenalty", "INC", nil),
},
--
-- Defensive modifiers
--
["base_physical_damage_reduction_rating"] = {
	mod("Armour", "BASE", nil),
},
["base_evasion_rating"] = {
	mod("Evasion", "BASE", nil),
},
["base_maximum_energy_shield"] = {
	mod("EnergyShield", "BASE", nil),
},
["base_fire_damage_resistance_%"] = {
	mod("FireResist", "BASE", nil),
},
["base_cold_damage_resistance_%"] = {
	mod("ColdResist", "BASE", nil),
},
["base_lightning_damage_resistance_%"] = {
	mod("LightningResist", "BASE", nil),
},
["base_chaos_damage_resistance_%"] = {
	mod("ChaosResist", "BASE", nil),
},
["base_resist_all_elements_%"] = {
	mod("ElementalResist", "BASE", nil),
},
["base_maximum_fire_damage_resistance_%"] = {
	mod("FireResistMax", "BASE", nil),
},
["base_maximum_cold_damage_resistance_%"] = {
	mod("ColdResistMax", "BASE", nil),
},
["base_maximum_lightning_damage_resistance_%"] = {
	mod("LightningResistMax", "BASE", nil),
},
["base_stun_recovery_+%"] = {
	mod("StunRecovery", "INC", nil),
},
["base_life_gain_per_target"] = {
	mod("LifeOnHit", "BASE", nil, ModFlag.Attack),
},
["base_life_regeneration_rate_per_minute"] = {
	mod("LifeRegen", "BASE", nil),
	div = 60,
},
["life_regeneration_rate_per_minute_%"] = {
	mod("LifeRegenPercent", "BASE", nil),
	div = 60,
},
["base_mana_regeneration_rate_per_minute"] = {
	mod("ManaRegen", "BASE", nil),
	div = 60,
},
["base_skill_buff_energy_shield_recharge_rate_+%_to_apply"] = {
	mod("EnergyShieldRecharge", "INC", nil),
},
["base_mana_cost_-%"] = {
	mod("ManaCost", "INC", nil),
	mult = -1,
},
["base_mana_cost_+"] = {
	mod("ManaCostNoMult", "BASE", nil),
},
["no_mana_cost"] = {
	mod("ManaCost", "MORE", nil),
	value = -100,
},
["no_cost"] = {
	mod("Cost", "MORE", nil),
	value = -100,
},
["base_mana_cost_efficiency_+%"] = {
	mod("ManaCostEfficiency", "INC", nil),
},
["base_life_cost_+%"] = {
	mod("LifeCost", "INC", nil),
},
["attack_speed_modifiers_apply_to_over_time_cost"] = {
	flag("AttackSpeedScalesCost"),
},
["flask_mana_to_recover_+%"] = {
	mod("FlaskManaRecovery", "INC", nil),
},
["flask_effect_+%"] = {
	mod("FlaskEffect", "INC", nil),
},
["base_chance_to_dodge_%"] = {
	mod("AttackDodgeChance", "BASE", nil),
},
["base_chance_to_dodge_spells_%"] = {
	mod("SpellDodgeChance", "BASE", nil),
},
["can_perform_skill_while_moving"] = {
	flag("CanPerformSkillWhileMoving")
},
["base_movement_velocity_+%"] = {
	mod("MovementSpeed", "INC", nil),
},
["monster_base_block_%"] = {
	mod("BlockChance", "BASE", nil),
},
["base_spell_block_%"] = {
	mod("SpellBlockChance", "BASE", nil),
},
["additional_maximum_block_%"] = {
	mod("BlockChanceMax", "BASE", nil),
},
["base_block_%_damage_taken"] = {
	mod("BlockEffect", "BASE", nil)
},
["life_leech_from_any_damage_permyriad"] = {
	mod("DamageLifeLeech", "BASE", nil),
	div = 100,
},
["mana_leech_from_any_damage_permyriad"] = {
	mod("DamageManaLeech", "BASE", nil),
	div = 100,
},
["attack_skill_mana_leech_from_any_damage_permyriad"] = {
	mod("DamageManaLeech", "BASE", nil, ModFlag.Attack),
	div = 100,
},
["base_mana_leech_from_elemental_damage_permyriad"] = {
	mod("ElementalDamageManaLeech", "BASE", nil),
	div = 100,
},
["base_mana_leech_from_physical_attack_damage_permyriad"] = {
	mod("PhysicalDamageManaLeech", "BASE", nil, ModFlag.Attack),
	div = 100,
},
["base_life_leech_from_attack_damage_permyriad"] = {
	mod("DamageLifeLeech", "BASE", nil, ModFlag.Attack),
	div = 100,
},
["base_life_leech_from_chaos_damage_permyriad"] = {
	mod("ChaosDamageLifeLeech", "BASE", nil),
	div = 100,
},
["energy_shield_leech_from_any_damage_permyriad"] = {
	mod("DamageEnergyShieldLeech", "BASE", nil),
	div = 100,
},
["base_life_leech_from_physical_attack_damage_permyriad"] = {
	mod("PhysicalDamageLifeLeech", "BASE", nil, ModFlag.Attack),
	div = 100,
},
["base_energy_shield_leech_from_spell_damage_permyriad"] = {
	mod("DamageEnergyShieldLeech", "BASE", nil, ModFlag.Spell),
	div = 100,
},
["mana_gain_per_target"] = {
	mod("ManaOnHit", "BASE", nil)
},
["damage_+%_while_life_leeching"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "LeechingLife" }),
},
["damage_+%_while_mana_leeching"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "LeechingMana" }),
},
["damage_+%_while_es_leeching"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "LeechingEnergyShield" }),
},
["aura_effect_+%"] = {
	mod("Magnitude", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.Aura }),
},
["elusive_effect_+%"] = {
	mod("ElusiveEffect", "MAX", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }),
},
["blind_effect_+%"] = {
	mod("BlindEffect", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
},
["global_chance_to_blind_on_hit_%"] = {
	mod("BlindChance", "BASE", nil),
},
["blind_on_hit_vs_enemies_on_full_life"] = {
	mod("BlindChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "FullLife" }),
	mult = 100,
},
["global_chance_to_daze_on_hit_%"] = {
	mod("DazeChance", "BASE", nil),
},
["cannot_be_stunned_while_leeching"] = {
	mod("AvoidStun", "BASE", 100, { type = "Condition", var = "Leeching"}),
},
["base_avoid_stun_%"] = {
	mod("AvoidStun", "BASE", nil),
},
["avoid_interruption_while_using_this_skill_%"] = {
	mod("AvoidInterruptStun", "BASE", nil)
},
["life_leech_does_not_stop_at_full_life"] = {
	flag("CanLeechLifeOnFullLife"),
},
["recover_%_maximum_life_on_cull"] = {
	mod("LifeOnKill", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Life", percent = 1 }),
},
--
-- Offensive modifiers
--
-- Speed
["attack_and_cast_speed_+%"] = {
	mod("Speed", "INC", nil),
},
["skill_speed_+%"] = {
	mod("Speed", "INC", nil),
	mod("WarcrySpeed", "INC", nil, 0, KeywordFlag.Warcry),
	mod("TotemPlacementSpeed", "INC", nil),
},
["cast_speed_+%_granted_from_skill"] = {
	mod("Speed", "INC", nil, ModFlag.Cast),
},
["attack_speed_+%_with_atleast_20_rage"] = {
	mod("Speed", "INC", nil, ModFlag.Attack, 0, { type = "MultiplierThreshold", var = "Rage", threshold = 20 })
},
["supported_skill_attack_speed_+%_per_5_rage"] = {
	mod("Speed", "INC", nil, ModFlag.Attack, 0, { type = "PerStat", stat = "Rage", div = 5 })
},
["base_cooldown_speed_+%"] = {
	mod("CooldownRecovery", "INC", nil),
},
["base_spell_cooldown_speed_+%"] = {
	mod("CooldownRecovery", "INC", nil),
},
["base_cooldown_modifier_ms"] = {
	mod("CooldownRecovery", "BASE", nil),
	div = 1000,
},
["support_hourglass_display_cooldown_time_ms"] = {
	-- handled around 700 of CalcActiveSkill, search for level.cooldown
},
["base_cooldown_modifiable_repeat_interval_ms"] = {
	mod("CooldownRecovery", "BASE", nil),
	div = 1000,
},
["base_cooldown_speed_+%_final"] = {
	mod("CooldownRecovery", "MORE", nil),
},
["support_cooldown_reduction_cooldown_recovery_+%"] = {
	mod("CooldownRecovery", "INC", nil),
},
["additional_weapon_base_attack_time_ms"] = {
	mod("Speed", "BASE", nil, ModFlag.Attack),
	div = 1000,
},
["warcry_speed_+%"] = {
	mod("WarcrySpeed", "INC", nil, 0, KeywordFlag.Warcry),
},
["warcry_empowers_per_X_monster_power_mp_cap"] = {
	mod("WarcryPowerCap", "BASE", nil),
},
["warcry_empowers_per_X_monster_power"] = {
	mod("WarcryPowerPer", "BASE", nil),
},
["display_this_skill_cooldown_does_not_recover_during_buff"] = {
	flag("NoCooldownRecoveryInDuration"),
},
["channelled_skill_do_not_go_on_cooldown_on_finishing_channel"] = {
	flag("CooldownDoesNotLimitSkillSpeed"),
},
["totem_skill_cast_speed_+%"] = {
	mod("Speed", "INC", nil, ModFlag.Cast, KeywordFlag.Totem),
},
["totem_skill_attack_speed_+%"] = {
	mod("Speed", "INC", nil, ModFlag.Attack, KeywordFlag.Totem)
},
["grenade_skill_cooldown_speed_+%"] = {
	mod("CooldownRecovery", "INC", nil),
},
["cast_speed_+%_per_num_unique_spells_cast_in_last_8_seconds"] = {
	mod("Speed", "INC", nil, ModFlag.Cast, 0, { type = "Multiplier", var = "NonInstantSpellCastRecently" }),
},
["support_cast_speed_+%_per_num_unique_spells_cast_in_last_8_seconds"] = {
	mod("Speed", "INC", nil, ModFlag.Cast, 0, { type = "Multiplier", var = "NonInstantSpellCastRecently" }),
},
-- AoE
["active_skill_base_area_of_effect_radius"] = {
	skill("radius", nil),
},
["active_skill_base_secondary_area_of_effect_radius"] = {
	skill("radiusSecondary", nil),
},
["active_skill_base_tertiary_area_of_effect_radius"] = {
	skill("radiusTertiary", nil),
},
["active_skill_base_radius_+"] = {
	skill("radiusExtra", nil),
},
["base_skill_area_of_effect_+%"] = {
	mod("AreaOfEffect", "INC", nil),
},
["base_aura_area_of_effect_+%"] = {
	mod("AreaOfEffect", "INC", nil, 0, KeywordFlag.Aura),
},
["area_of_effect_+%_while_not_dual_wielding"] = {
	mod("AreaOfEffect", "INC", nil, 0, 0, { type = "Condition", var = "DualWielding", neg = true })
},
["active_skill_area_of_effect_+%_final_when_cast_on_frostbolt"] = {
	mod("AreaOfEffect", "MORE", nil, 0, 0, { type = "Condition", var = "CastOnFrostbolt" }),
},
["active_skill_area_of_effect_radius_+%_final"] = {
	mod("AreaOfEffectRadius", "MORE", nil),
},
["active_skill_area_of_effect_+%_final"] = {
	mod("AreaOfEffect", "MORE", nil),
},
["support_area_of_effect_+%_final"] = {
	mod("AreaOfEffect", "MORE", nil),
},
["area_of_effect_+%_per_50_strength"] = {
	skill("AreaOfEffect", nil, { type = "PerStat", stat = "Str", div = 50 }),
},
["active_skill_area_of_effect_+%_final_per_endurance_charge"] = {
	mod("AreaOfEffect", "MORE", nil, 0, 0, { type = "Multiplier", var = "EnduranceCharge" }),
},
["skill_area_of_effect_+%_final_in_sand_stance"] = {
	mod("AreaOfEffect", "MORE", nil, 0, 0, { type = "Condition", var = "SandStance" }),
},
["area_of_effect_+%_final_per_removable_power_frenzy_or_endurance_charge"] = {
	mod("AreaOfEffect", "MORE", nil, ModFlag.Spell, 0, { type = "Multiplier", var = "RemovableTotalCharges" }),
},
-- Critical strikes
["additional_base_critical_strike_chance"] = {
	mod("CritChance", "BASE", nil),
	div = 100,
},
["critical_strike_chance_+%"] = {
	mod("CritChance", "INC", nil),
},
["active_skill_critical_strike_chance_+%_final"] = {
	mod("CritChance", "MORE", nil)
},
["spell_critical_strike_chance_+%"] = {
	mod("CritChance", "INC", nil, ModFlag.Spell),
},
["attack_critical_strike_chance_+%"] = {
	mod("CritChance", "INC", nil, ModFlag.Attack),
},
["always_crit"] = {
	mod("CritChance", "OVERRIDE", nil),
	value = 100,
},
["global_cannot_crit"] = {
	flag("NeverCrit"),
},
["base_critical_strike_multiplier_+"] = {
	mod("CritMultiplier", "INC", nil),
},
["critical_strike_chance_+%_vs_shocked_enemies"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked" }),
},
["critical_strike_chance_+%_vs_bleeding_enemies"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Bleeding" }),
},
["critical_strike_chance_+%_per_power_charge"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "Multiplier", var = "PowerCharge" }),
},
["critical_strike_chance_+%_per_5_rage"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "PerStat", stat = "Rage", div = 5 })
},
["critical_strike_multiplier_+_per_power_charge"] = {
	mod("CritMultiplier", "BASE", nil, 0, 0, { type = "Multiplier", var = "PowerCharge" }),
},
["critical_multiplier_+%_per_100_max_es_on_shield"] = {
	mod("CritMultiplier", "BASE", nil, 0, 0, { type = "PerStat", div = 100, stat = "EnergyShieldOnWeapon 2" }),
},
["critical_strike_multiplier_+_if_dexterity_higher_than_intelligence"] = {
	skill("CritMultiplier", nil, { type = "Condition", var = "DexHigherThanInt" }),
},
["additional_critical_strike_chance_permyriad_while_affected_by_elusive"] = {
	mod("CritChance", "BASE", nil, 0, 0, { type = "Condition", var = "Elusive" }, { type = "Condition", varList = { "UsingClaw", "UsingDagger"} }, { type = "Condition", varList = { "UsingSword", "UsingAxe", "UsingMace" }, neg = true} ),
	div = 100,
},
["nightblade_elusive_grants_critical_strike_multiplier_+_to_supported_skills"] = {
	mod("NightbladeElusiveCritMultiplier", "BASE", nil, 0, 0, { type = "Condition", varList = { "UsingClaw", "UsingDagger" } }, { type = "Condition", varList = { "UsingSword", "UsingAxe", "UsingMace" }, neg = true} ),
},
["critical_strike_chance_against_enemies_on_full_life_+%"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "FullLife" })
},
["critical_strike_chance_+%_vs_blinded_enemies"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Blinded"})
},
["critical_strike_chance_+%_vs_immobilised_enemies"] = {
	mod("CritChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Immobilised" })
},
["no_critical_strike_multiplier"] = {
	flag("NoCritMultiplier"),
},
-- Duration
["buff_effect_duration_+%_per_removable_endurance_charge"] = {
	mod("Duration", "INC", nil, 0, 0, { type = "Multiplier", var = "RemovableEnduranceCharge" }),
},
["buff_effect_duration_+%_per_removable_endurance_charge_limited_to_5"] = {
	mod("Duration", "INC", nil, 0, 0, { type = "Multiplier", var = "RemovableEnduranceCharge", limit = 5 }),
},
["skill_effect_duration_+%_per_removable_frenzy_charge"] = {
	mod("Duration", "INC", nil, 0, 0, { type = "Multiplier", var = "RemovableFrenzyCharge" }),
},
["skill_effect_duration_+%"] = {
	mod("Duration", "INC", nil),
},
-- Ground-effect duration: Lasting/Persistent Ground supports (already restricted to CreatesGroundEffect via requireSkillTypes)
["ground_effect_duration_+%"] = {
	mod("Duration", "INC", nil),
},
["secondary_skill_effect_duration_+%"] = {
	mod("SecondaryDuration", "INC", nil),
},
["offering_skill_effect_duration_per_corpse"] = {
	mod("PrimaryDuration", "BASE", nil, 0, 0, { type = "Multiplier", var = "CorpseConsumedRecently", limit = 4 }),
	div = 1000,
},
["modifiers_to_skill_effect_duration_also_affect_soul_prevention_duration"] = {
	skill("skillEffectAppliesToSoulGainPrevention", true),
},
["modifiers_to_buff_effect_duration_also_affect_soul_prevention_duration"] = {
	skill("skillEffectAppliesToSoulGainPrevention", true),
},
["active_skill_quality_duration_+%_final"] = {
	mod("Duration", "MORE", nil),
},
["fortify_duration_+%"] = {
	mod("FortifyDuration", "INC", nil),
},
["support_swift_affliction_skill_effect_and_damaging_ailment_duration_+%_final"] = {
	mod("Duration", "MORE", nil),
	mod("DamagingAilmentDuration", "MORE", nil),
},
["base_bleed_duration_+%"] = {
	mod("EnemyBleedDuration", "INC", nil),
},
["base_skill_detonation_time"] = {
	mod("DetonationTime", "BASE", nil),
	div = 1000,
},
["skill_detonation_time_+%"] = {
	mod("DetonationTime", "INC", nil),
},
-- Damage
["damage_+%"] = {
	mod("Damage", "INC", nil),
},
["chance_for_extra_damage_roll_%"] = {
	mod("LuckyHitsChance", "BASE", nil)
},
["chance_for_extra_damage_roll_with_lightning_damage_%"] = {
	mod("LightningLuckyHitsChance", "BASE", nil)
},
["chance_to_deal_double_damage_%"] = {
	mod("DoubleDamageChance", "BASE", nil)
},
["chance_to_deal_double_damage_%_vs_bleeding_enemies"] = {
	mod("DoubleDamageChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Bleeding"}),
},
["base_chance_to_deal_triple_damage_%"] = {
	mod("TripleDamageChance", "BASE", nil)
},
["damage_+%_with_hits_and_ailments"] = {
	mod("Damage", "INC", nil, 0, OR64(KeywordFlag.Hit, KeywordFlag.Ailment)),
},
["physical_damage_+%"] = {
	mod("PhysicalDamage", "INC", nil),
},
["active_skill_physical_damage_+%_final"] = {
	mod("PhysicalDamage", "MORE", nil),
},
["lightning_damage_+%"] = {
	mod("LightningDamage", "INC", nil),
},
["active_skill_lightning_damage_+%_final"] = {
	mod("LightningDamage", "MORE", nil),
},
["cold_damage_+%"] = {
	mod("ColdDamage", "INC", nil),
},
["active_skill_cold_damage_+%_final"] = {
	mod("ColdDamage", "MORE", nil),
},
["fire_damage_+%"] = {
	mod("FireDamage", "INC", nil),
},
["active_skill_fire_damage_+%_final"] = {
	mod("FireDamage", "MORE", nil),
},
["chaos_damage_+%"] = {
	mod("ChaosDamage", "INC", nil),
},
["active_skill_chaos_damage_+%_final"] = {
	mod("ChaosDamage", "MORE", nil),
},
["support_steel_infusion_elemental_damage_+%_final"] = {
	-- "Supported Skills deal 50% less Elemental Damage" (Brutality I/II 1.0, shared stat id, 6/6 occurrences in 1.0 data)
	mod("ElementalDamage", "MORE", nil),
},
["elemental_damage_+%"] = {
	mod("ElementalDamage", "INC", nil),
},
["damage_over_time_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Dot),
},
["support_rapid_decay_damage_over_time_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Dot),
},
["burn_damage_+%"] = {
	mod("FireDamage", "INC", nil, 0, KeywordFlag.FireDot),
},
["faster_burn_%"] = {
	mod("IgniteFaster", "INC", nil)
},
["faster_poison_%"] = {
	mod("PoisonFaster", "INC", nil)
},
["active_skill_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_culmination_damage_+%_final_per_combo_stack"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "Multiplier", var = "ComboStacks", limitVar = "ComboStacksMax" }),
},
["skill_maximum_number_of_combo_stacks"] = {
	mod("Multiplier:ComboStacksMax", "BASE", nil),
},
["additional_combo_gain_chance_%"] = {
	-- Practiced Combo: "chance to build additional Combo on Hit". Combo gain is not modeled; this
	-- feeds the skill-side approximation in CalcActiveSkill (see the combo gate's ponytail there).
	mod("ComboGainChanceInc", "BASE", nil),
},
["active_skill_required_number_of_combo_stacks"] = {
	mod("RequiredComboStacks", "BASE", nil),
},
["support_combo_finisher_required_number_of_combo_stacks"] = {
	mod("RequiredComboStacks", "BASE", nil),
},
["active_skill_requires_X_endurance_charges"] = {
	mod("RequiredEnduranceCharges", "BASE", nil),
},
["active_skill_requires_X_frenzy_charges"] = {
	mod("RequiredFrenzyCharges", "BASE", nil),
},
["active_skill_requires_X_power_charges"] = {
	mod("RequiredPowerCharges", "BASE", nil),
},
["active_skill_requires_X_power_or_endurance_charges"] = {
	mod("RequiredPowerOrEnduranceCharges", "BASE", nil),
},
["area_of_effect_+%_per_combo_stack"] = {
	mod("AreaOfEffect", "INC", nil, 0, 0, { type = "Multiplier", var = "ComboStacks", limitVar = "ComboStacksMax" }),
},
["support_no_fear_damage_+%_final_per_second_up_to_30%"] = {
	mod("Damage", "MORE", nil, 0, 0,
		{ type = "Condition", var = "UsingStoicism" },
		{ type = "Condition", var = "DodgeRolledRecently", neg = true },
		{ type = "Condition", var = "UsedTravelSkillRecently", neg = true },
		{ type = "Multiplier", var = "StoicismSeconds", limitVar = "StoicismCap", limitTotal = true }
	),
},
["active_skill_damage_+%_final_against_heavy_stunned_enemies"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "HeavyStunned" }),
},
["sigil_attached_target_hit_damage_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Hit, 0, { type = "Condition", var = "TargetingBrandedEnemy"}),
},
["melee_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Melee),
},
["melee_physical_damage_+%"] = {
	mod("PhysicalDamage", "INC", nil, ModFlag.Melee),
},
["area_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Area),
},
["projectile_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Projectile),
},
["active_skill_projectile_damage_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Projectile),
},
["projectile_speed_additive_modifiers_also_apply_to_projectile_damage"] = {
	flag("ProjectileSpeedAppliesToProjectileDamage"),
},
["active_skill_area_damage_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Area),
},
["physical_damage_+%_per_frenzy_charge"] = {
	mod("PhysicalDamage", "INC", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["melee_damage_vs_bleeding_enemies_+%"] = {
	mod("PhysicalDamage", "INC", nil, ModFlag.Melee, 0, { type = "ActorCondition", actor = "enemy", var = "Bleeding" }),
},
["damage_+%_vs_frozen_enemies"] = {
	mod("Damage", "INC", nil, ModFlag.Hit, 0, { type = "ActorCondition", actor = "enemy", var = "Frozen" }),
},
["active_skill_damage_+%_final_vs_chilled_enemies"] = {
	mod("Damage", "MORE", nil, ModFlag.Hit, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }),
},
["damage_+%_per_endurance_charge"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Multiplier", var = "EnduranceCharge" }),
},
["active_skill_attack_damage_+%_final_per_endurance_charge"] = {
	mod("Damage", "MORE", nil, ModFlag.Attack, 0, { type = "Multiplier", var = "EnduranceCharge" }),
},
["attack_damage_+%_per_450_physical_damage_reduction_rating"] = {
	mod("Damage", "INC", nil, ModFlag.Attack, 0, { type = "PerStat", stat = "Armour", div = 450 }),
},
["attack_damage_+%_per_450_evasion"] = {
	mod("Damage", "INC", nil, ModFlag.Attack, 0, { type = "PerStat", stat = "Evasion", div = 450 }),
},
["damage_+%_per_frenzy_charge"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["active_skill_damage_+%_final_vs_immobilised_enemies"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Immobilised" }),
},
["active_skill_damage_+%_final_vs_burning_enemies"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Burning" }),
},
["base_reduce_enemy_fire_resistance_%"] = {
	mod("FirePenetration", "BASE", nil),
},
["base_reduce_enemy_cold_resistance_%"] = {
	mod("ColdPenetration", "BASE", nil),
},
["base_reduce_enemy_lightning_resistance_%"] = {
	mod("LightningPenetration", "BASE", nil),
},
["hits_ignore_enemy_fire_resistance"] =  {
	flag("IgnoreFireResistance")
},
["hits_ignore_enemy_cold_resistance"] = {
	flag("IgnoreColdResistance")
},
["hits_ignore_enemy_lightning_resistance"] = {
	flag("IgnoreLightningResistance")
},
["reduce_enemy_chaos_resistance_%"] = {
	mod("ChaosPenetration", "BASE", nil),
},
["reduce_enemy_elemental_resistance_%"] = {
	mod("ElementalPenetration", "BASE", nil),
},
["base_penetrate_elemental_resistances_%"] = {
	mod("ElementalPenetration", "BASE", nil),
},
["treat_enemy_resistances_as_negated_on_elemental_damage_hit_%_chance"] = {
	mod("HitsInvertEleResChance", "CHANCE", nil),
	div = 100,
},
["empowered_skills_treat_enemy_resistances_as_negated_on_elemental_damage_hit_%_chance"] = {
	mod("HitsInvertEleResChance", "CHANCE", nil, 0, 0, { type = "Condition", var = "Empowered" }),
	div = 100,
},
["global_minimum_added_physical_damage_vs_bleeding_enemies"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Bleeding"}),
},
["global_maximum_added_physical_damage_vs_bleeding_enemies"] = {
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Bleeding"}),
},
["global_minimum_added_fire_damage_vs_burning_enemies"] = {
	mod("FireMin", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Burning" }),
},
["global_maximum_added_fire_damage_vs_burning_enemies"] = {
	mod("FireMax", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Burning" }),
},
["minimum_added_fire_damage_vs_ignited_enemies"] = {
	mod("FireMin", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited" }),
},
["maximum_added_fire_damage_vs_ignited_enemies"] = {
	mod("FireMax", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited" }),
},
["minimum_added_cold_damage_per_frenzy_charge"] = {
	mod("ColdMin", "BASE", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["maximum_added_cold_damage_per_frenzy_charge"] = {
	mod("ColdMax", "BASE", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["minimum_added_cold_damage_vs_chilled_enemies"] = {
	mod("ColdMin", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }),
},
["maximum_added_cold_damage_vs_chilled_enemies"] = {
	mod("ColdMax", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }),
},
["global_minimum_added_cold_damage"] = {
	mod("ColdMin", "BASE", nil),
},
["global_maximum_added_cold_damage"] = {
	mod("ColdMax", "BASE", nil),
},
["global_minimum_added_lightning_damage"] = {
	mod("LightningMin", "BASE", nil),
},
["global_maximum_added_lightning_damage"] = {
	mod("LightningMax", "BASE", nil),
},
["global_minimum_added_chaos_damage"] = {
	mod("ChaosMin", "BASE", nil),
},
["global_maximum_added_chaos_damage"] = {
	mod("ChaosMax", "BASE", nil),
},
["added_damage_+%_final"] = {
	mod("AddedDamage", "MORE", nil),
},
["active_skill_added_damage_+%_final"] = {
	mod("AddedDamage", "MORE", nil),
},
["shield_charge_damage_+%_maximum"] = {
	mod("Damage", "MORE", nil, ModFlag.Hit, 0, { type = "DistanceRamp", ramp = {{0,0},{60,1}} }),
},
["damage_+%_on_full_energy_shield"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "FullEnergyShield"})
},
["damage_+%_when_on_low_life"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "LowLife"})
},
["attack_damage_is_lucky_if_surrounded"] = {
	flag("LuckyHits", { type = "Condition", var = "Surrounded" })
},
["attacks_roll_crits_twice"] = {
	flag("BifurcateCrit", { type = "SkillType", skillType = SkillType.Attack } )
},
["damage_vs_enemies_on_low_life_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Hit, 0, { type = "ActorCondition", actor = "enemy", var = "LowLife"})
},
["damage_+%_when_on_full_life"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "FullLife"})
},
["damage_+%_vs_enemies_on_full_life"] = {
	mod("Damage", "INC", nil, 0, OR64(KeywordFlag.Hit, KeywordFlag.Ailment), {type = "ActorCondition", actor = "enemy", var = "FullLife"})
},
["hit_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Hit)
},
["active_skill_damage_+%_final_when_cast_on_frostbolt"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "CastOnFrostbolt" }),
},
["active_skill_damage_+%_final_while_dual_wielding"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "DualWielding" }),
	skill("doubleHitsWhenDualWielding", true),
},
["active_skill_additive_minion_damage_modifiers_apply_to_all_damage_at_%_value"] = {
	flag("MinionDamageAppliesToPlayer"),
	mod("ImprovedMinionDamageAppliesToPlayer", "MAX", nil)
},
["active_skill_additive_spell_damage_modifiers_apply_to_attack_damage_at_%_value"] = {
	flag("SpellDamageAppliesToAttacks"),
	mod("ImprovedSpellDamageAppliesToAttacks", "MAX", nil),
},
["additive_thorns_damage_modifiers_apply_to_attack_damage"] = {
	flag("ThornsDamageApplyToAttackDamage"),
},
["active_skill_main_hand_weapon_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "MainHandAttack" }),
},
["physical_weapon_damage_+%_per_10_str"] = {
	mod("PhysicalDamage", "INC", nil, ModFlag.Weapon, 0, { type = "PerStat", stat = "Str", div = 10 }),
},
["hits_ignore_enemy_monster_physical_damage_reduction"] = {
	mod("ChanceToIgnoreEnemyPhysicalDamageReduction", "BASE", nil),
	base = 100,
},
["hits_ignore_enemy_monster_physical_damage_reduction_%_chance"] = {
	mod("ChanceToIgnoreEnemyPhysicalDamageReduction", "BASE", nil),
},
-- PvP Damage
["support_makes_skill_mine_pvp_damage_+%_final"] = {
	mod("PvpDamageMultiplier", "MORE", nil),
},
-- Conversion
["physical_damage_%_to_add_as_lightning"] = {
	mod("PhysicalDamageGainAsLightning", "BASE", nil),
},
["active_skill_base_physical_damage_%_to_gain_as_cold"] = {
	mod("PhysicalDamageGainAsCold", "BASE", nil),
},
["active_skill_base_physical_damage_%_to_gain_as_fire"] = {
	mod("PhysicalDamageGainAsFire", "BASE", nil),
},
["physical_damage_%_to_add_as_cold"] = {
	mod("PhysicalDamageGainAsCold", "BASE", nil),
},
["physical_damage_%_to_add_as_fire"] = {
	mod("PhysicalDamageGainAsFire", "BASE", nil),
},
["physical_damage_%_to_add_as_chaos"] = {
	mod("PhysicalDamageGainAsChaos", "BASE", nil),
},
["non_skill_base_physical_damage_%_to_gain_as_chaos"] = {
	mod("PhysicalDamageGainAsChaos", "BASE", nil),
},
["cold_damage_%_to_add_as_fire"] = {
	mod("ColdDamageGainAsFire", "BASE", nil),
},
["non_skill_base_cold_damage_%_to_gain_as_chaos"] = {
	mod("ColdDamageGainAsChaos", "BASE", nil),
},
["fire_damage_%_to_add_as_chaos"] = {
	mod("FireDamageGainAsChaos", "BASE", nil),
},
["lightning_damage_%_to_add_as_chaos"] = {
	mod("LightningDamageGainAsChaos", "BASE", nil),
},
["active_skill_base_all_damage_%_to_gain_as_physical"] = {
	mod("DamageGainAsPhysical", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_physical"] = {
	-- Brutality I/II (1.0 rework): "Supported Skills Gain X% of Damage as Extra Physical Damage"
	mod("DamageGainAsPhysical", "BASE", nil),
},
["active_skill_base_all_damage_%_to_gain_as_lightning"] = {
	mod("DamageGainAsLightning", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_lightning"] = {
	mod("DamageGainAsLightning", "BASE", nil),
},
["wyvern_devour_base_all_damage_%_to_gain_as_lightning"] = {
	-- Wyvern Rend buff: "grants you extra Lightning damage"; same channel as the active/non_skill mirrors above
	mod("DamageGainAsLightning", "BASE", nil),
},
["wyvern_devour_empowered_flame_breath_base_all_damage_%_to_gain_as_lightning"] = {
	-- Wyvern empowered Flame Breath variant of the same gain-as buff
	mod("DamageGainAsLightning", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_lightning_with_spells_from_buff"] = {
	mod("DamageGainAsLightning", "BASE", nil, ModFlag.Spell, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "StatThreshold", stat = "ManaCost", threshold = 1 }),
},
["active_skill_base_all_damage_%_to_gain_as_cold"] = {
	mod("DamageGainAsCold", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_cold"] = {
	mod("DamageGainAsCold", "BASE", nil),
},
["active_skill_base_all_damage_%_to_gain_as_fire"] = {
	mod("DamageGainAsFire", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_fire"] = {
	mod("DamageGainAsFire", "BASE", nil),
},
["walking_calamity_non_skill_base_all_damage_%_to_gain_as_fire"] = {
	-- Walking Calamity (Bear form): "you Gain Fire damage"; same-name analogue as the entry above
	mod("DamageGainAsFire", "BASE", nil),
},
["active_skill_base_all_damage_%_to_gain_as_chaos"] = {
	mod("DamageGainAsChaos", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_chaos"] = {
	mod("DamageGainAsChaos", "BASE", nil),
},
["non_skill_base_fire_damage_%_to_gain_as_chaos"] = {
	mod("FireDamageGainAsChaos", "BASE", nil),
},
["non_skill_base_lightning_damage_%_to_gain_as_chaos"] = {
	mod("LightningDamageGainAsChaos", "BASE", nil),
},
["non_skill_base_all_damage_%_to_gain_as_lightning_with_attacks"] = {
	mod("DamageGainAsLightning", "BASE", nil, ModFlag.Attack),
},
["non_skill_base_all_damage_%_to_gain_as_cold_with_attacks"] = {
	mod("DamageGainAsCold", "BASE", nil, ModFlag.Attack),
},
["non_skill_base_all_damage_%_to_gain_as_fire_with_attacks"] = {
	mod("DamageGainAsFire", "BASE", nil, ModFlag.Attack),
},
["non_skill_base_all_damage_%_to_gain_as_chaos_with_attacks"] = {
	mod("DamageGainAsChaos", "BASE", nil, ModFlag.Attack),
},
["non_skill_base_all_damage_%_to_gain_as_fire_with_attacks_vs_burning_enemies"] = {
	mod("DamageGainAsFire", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Burning" }),
},
["base_physical_damage_%_to_convert_to_lightning"] = {
	mod("PhysicalDamageConvertToLightning", "BASE", nil),
},
["base_physical_damage_%_to_convert_to_cold"] = {
	mod("PhysicalDamageConvertToCold", "BASE", nil),
},
["base_physical_damage_%_to_convert_to_fire"] = {
	mod("PhysicalDamageConvertToFire", "BASE", nil),
},
["base_physical_damage_%_to_convert_to_chaos"] = {
	mod("PhysicalDamageConvertToChaos", "BASE", nil),
},
["windstorm_gain_all_damage_%_as_corresponding_element_if_empowered"] = {
	mod("DamageGainAsFire", "BASE", nil, 0, 0, { type = "Condition", var = "WhirlwindBuffFire" }),
	mod("DamageGainAsCold", "BASE", nil, 0, 0, { type = "Condition", var = "WhirlwindBuffCold" }),
	mod("DamageGainAsLightning", "BASE", nil, 0, 0, { type = "Condition", var = "WhirlwindBuffLightning" }),
},
-- Active Skill Physical
["active_skill_base_physical_damage_%_to_convert_to_lightning"] = {
	mod("SkillPhysicalDamageConvertToLightning", "BASE", nil),
},
["active_skill_base_physical_damage_%_to_convert_to_cold"] = {
	mod("SkillPhysicalDamageConvertToCold", "BASE", nil),
},
["shearing_bolts_non_skill_base_physical_damage_%_to_convert_to_cold"] = {
	-- Ice Tipped Arrows: empowered attacks "Convert Physical Damage to Cold Damage"; same channel as the mirror above
	mod("SkillPhysicalDamageConvertToCold", "BASE", nil),
},
["active_skill_base_physical_damage_%_to_convert_to_fire"] = {
	mod("SkillPhysicalDamageConvertToFire", "BASE", nil),
},
["active_skill_base_physical_damage_%_to_convert_to_chaos"] = {
	mod("SkillPhysicalDamageConvertToChaos", "BASE", nil),
},
-- Active Skill Lightning Conversion
["active_skill_base_lightning_damage_%_to_convert_to_chaos"] = {
	mod("SkillLightningDamageConvertToChaos", "BASE", nil),
},
["active_skill_base_lightning_damage_%_to_convert_to_fire"] = {
	mod("SkillLightningDamageConvertToFire", "BASE", nil),
},
["active_skill_base_lightning_damage_%_to_convert_to_cold"] = {
	mod("SkillLightningDamageConvertToCold", "BASE", nil),
},
-- Active Skill Cold Conversion
["active_skill_base_cold_damage_%_to_convert_to_fire"] = {
	mod("SkillColdDamageConvertToFire", "BASE", nil),
},
["active_skill_base_cold_damage_%_to_convert_to_lightning"] = {
	mod("SkillColdDamageConvertToLightning", "BASE", nil),
},
["active_skill_base_cold_damage_%_to_convert_to_chaos"] = {
	mod("SkillColdDamageConvertToChaos", "BASE", nil),
},
-- Active Skill Fire Conversion
["active_skill_base_fire_damage_%_to_convert_to_cold"] = {
	mod("SkillFireDamageConvertToCold", "BASE", nil),
},
["active_skill_base_fire_damage_%_to_convert_to_lightning"] = {
	mod("SkillFireDamageConvertToLightning", "BASE", nil),
},
["active_skill_base_fire_damage_%_to_convert_to_chaos"] = {
	mod("SkillFireDamageConvertToChaos", "BASE", nil),
},
-- Skill Physical
["skill_physical_damage_%_to_convert_to_lightning"] = {
	mod("SkillPhysicalDamageConvertToLightning", "BASE", nil),
},
["skill_physical_damage_%_to_convert_to_cold"] = {
	mod("SkillPhysicalDamageConvertToCold", "BASE", nil),
},
["skill_physical_damage_%_to_convert_to_fire"] = {
	mod("SkillPhysicalDamageConvertToFire", "BASE", nil),
},
["skill_physical_damage_%_to_convert_to_chaos"] = {
	mod("SkillPhysicalDamageConvertToChaos", "BASE", nil),
},
-- Skill Lightning Conversion
["skill_lightning_damage_%_to_convert_to_chaos"] = {
	mod("SkillLightningDamageConvertToChaos", "BASE", nil),
},
["skill_lightning_damage_%_to_convert_to_fire"] = {
	mod("SkillLightningDamageConvertToFire", "BASE", nil),
},
["skill_lightning_damage_%_to_convert_to_cold"] = {
	mod("SkillLightningDamageConvertToCold", "BASE", nil),
},
-- Skill Cold Conversion
["skill_cold_damage_%_to_convert_to_fire"] = {
	mod("SkillColdDamageConvertToFire", "BASE", nil),
},
["skill_cold_damage_%_to_convert_to_chaos"] = {
	mod("SkillColdDamageConvertToChaos", "BASE", nil),
},
["skill_fire_damage_%_to_convert_to_chaos"] = {
	mod("SkillFireDamageConvertToChaos", "BASE", nil),
},
["skill_convert_%_physical_damage_to_random_element"] = {
	mod("PhysicalDamageConvertToRandom", "BASE", nil)
},
-- Ailments
["skill_overwhelming_pressure_aura_enemy_ailment_threshold_+%"] = {
	mod("EnemyAilmentThreshold", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "AuraDebuff", effectName = "Overwhelming Presence" }, { type = "Limit", limit = 90, neg = true }),
},
["skill_overwhelming_pressure_aura_enemy_stun_threshold_+%"] = {
	mod("EnemyStunThreshold", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "AuraDebuff", effectName = "Overwhelming Presence" }, { type = "Limit", limit = 90, neg = true }),
},
["bleed_on_hit_with_attacks_%"] = {
	mod("BleedChance", "BASE", nil, ModFlag.Attack),
},
["base_chance_to_inflict_bleeding_%"] = {
	mod("BleedChance", "BASE", nil),
},
["global_bleed_on_hit"] = {
	mod("BleedChance", "BASE", nil),
	value = 100,
},
["attacks_inflict_bleeding_on_hit"] = {
	mod("BleedChance", "BASE", nil, ModFlag.Attack),
	value = 100,
},
["display_statset_no_hit_damage"] = {
	skillFlag = "fakeHit",
},
["display_fake_attack_hit_bleed"] = {
	mod("BleedChance", "BASE", nil, ModFlag.Attack),
	value = 100,
},
["bleed_on_melee_attack_chance_%"] = {
	mod("BleedChance", "BASE", nil, ModFlag.Melee),
},
["chance_to_bleed_on_hit_%_chance_in_blood_stance"] = {
	mod("BleedChance", "BASE", nil, ModFlag.Attack, 0, { type = "Condition", var = "BloodStance" }),
},
["chance_to_bleed_on_hit_%_vs_maimed"] = {
	mod("BleedChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Maimed" })
},
["base_poison_chance_is_bleed_chance_instead"] = {
	flag("PoisonChanceFromBleedChance"),
},
["base_bleed_chance_is_poison_chance_instead"] = {
	flag("BleedChanceFromPoisonChance"),
},
["bleed_chance_+%_vs_full_life_enemy"] = {
	mod("BleedChance", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "FullLife"}),
},
["faster_bleed_%"] = {
	mod("BleedFaster", "INC", nil),
},
["bleeding_stacks_up_to_x_times"] = {
	mod("BleedStacksMax", "OVERRIDE", nil)
},
["base_ailment_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Ailment)
},
["active_skill_ailment_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Ailment),
},
["base_chance_to_poison_on_hit_%"] = {
	mod("PoisonChance", "BASE", nil),
},
["global_poison_on_hit"] = {
	mod("PoisonChance", "BASE", nil),
	value = 100,
},
["display_fake_attack_hit_poison"] = {
	mod("PoisonChance", "BASE", nil, ModFlag.Attack),
	value = 100,
},
["base_chance_to_ignite_%"] = {
	mod("EnemyIgniteChance", "BASE", nil),
},
["ignite_chance_+%"] = {
	mod("EnemyIgniteChance", "INC", nil),
},
["active_skill_ignite_chance_+%_final"] = {
	mod("EnemyIgniteChance", "MORE", nil),
},
["always_ignite"] = {
	mod("EnemyIgniteChance", "BASE", nil),
	value = 100,
},
["display_fake_attack_hit_ignite"] = {
	mod("EnemyIgniteChance", "BASE", nil, ModFlag.Attack),
	value = 100,
},
["base_chance_to_shock_%"] = {
	mod("EnemyShockChance", "BASE", nil),
},
["shock_chance_+%"] = {
	mod("EnemyShockChance", "INC", nil),
},
["active_skill_shock_chance_+%_final"] = {
	mod("EnemyShockChance", "MORE", nil),
},
["always_shock"] = {
	mod("EnemyShockChance", "BASE", nil),
	value = 100,
},
["always_freeze"] = {
	mod("EnemyFreezeChance", "BASE", nil),
	value = 100,
},
["base_chance_to_freeze_%"] = {
	mod("EnemyFreezeChance", "BASE", nil),
},
["chance_to_freeze_shock_ignite_%"] = {
	mod("EnemyFreezeChance", "BASE", nil),
	mod("EnemyShockChance", "BASE", nil),
	mod("EnemyIgniteChance", "BASE", nil),
},
["additional_chance_to_freeze_chilled_enemies_%"] = {
	mod("EnemyFreezeChance", "BASE", nil, ModFlag.Hit, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }),
},
["chance_to_scorch_%"] = {
	mod("EnemyScorchChance", "BASE", nil)
},
["cannot_inflict_status_ailments"] = {
	flag("CannotShock"),
	flag("CannotChill"),
	flag("CannotFreeze"),
	flag("CannotIgnite"),
},
["cannot_inflict_elemental_ailments"] = {
	flag("CannotShock"),
	flag("CannotChill"),
	flag("CannotFreeze"),
	flag("CannotIgnite"),
	flag("CannotElectrocute"),
},
["support_elemental_armament_attack_damage_+%_final_per_elemental_ailment_on_target"] = {
	-- Elemental Armament III: "more Damage for each Elemental Ailment on Enemies they Hit"; mirrors the
	-- minion_damage_+%_final_per_different_elemental_ailment_on_target pattern on the player Damage channel
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Electrocuted" }),
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Frozen" }),
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }),
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited" }),
	mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked" }),
},
["active_skill_never_freeze_shock_ignite"] = {
	flag("CannotFreeze"),
	flag("CannotShock"),
	flag("CannotIgnite"),
},
["lightning_damage_cannot_shock"] = {
	flag("LightningCannotShock"),
},
["chill_effect_+%"] = {
	mod("EnemyChillMagnitude", "INC", nil),
},
["active_skill_chill_effect_+%_final"] = {
	mod("EnemyChillMagnitude", "MORE", nil),
},
["active_skill_shock_chance_+%_final"] = {
	mod("EnemyShockChance", "MORE", nil),
},
["shock_effect_+%"] = {
	mod("EnemyShockMagnitude", "INC", nil),
},
["active_skill_shock_effect_+%_final"] = {
	mod("EnemyShockMagnitude", "MORE", nil),
},
["active_skill_electrocutes_as_though_dealt_damage_+%_final"] = {
	mod("EnemyElectrocuteBuildup", "MORE", nil),
},
["non_damaging_ailment_effect_+%"] = {
	mod("EnemyChillMagnitude", "INC", nil),
	mod("EnemyShockMagnitude", "INC", nil),
	mod("EnemyFreezeBuildup", "INC", nil),
},
["lightning_ailment_effect_+%"] = {
	mod("EnemyShockMagnitude", "INC", nil),
},
["cold_ailment_duration_+%"] = {
	mod("EnemyChillDuration", "INC", nil),
	mod("EnemyFreezeDuration", "INC", nil),
},
["chill_and_freeze_duration_+%"] = {
	mod("EnemyChillDuration", "INC", nil),
	mod("EnemyFreezeDuration", "INC", nil),
},
["cold_ailment_effect_+%"] = {
	mod("EnemyChillMagnitude", "INC", nil),
	mod("EnemyFreezeBuildup", "INC", nil),
},
["hit_damage_freeze_multiplier_+%"] = {
	mod("EnemyFreezeBuildup", "INC", nil),
},
["active_skill_hit_damage_freeze_multiplier_+%_final"] = {
	mod("EnemyFreezeBuildup", "MORE", nil),
},
["support_hypothermia_hit_damage_freeze_multiplier_+%_final"] = {
	mod("EnemyFreezeBuildup", "MORE", nil),
},
["base_poison_effect_+%"] = {
	mod("AilmentEffect", "INC", nil),
},
["base_poison_duration_+%"] = {
	mod("EnemyPoisonDuration", "INC", nil),
},
["active_skill_poison_duration_+%_final"] = {
	mod("EnemyPoisonDuration", "MORE", nil),
},
["ignite_duration_+%"] = {
	mod("EnemyIgniteDuration", "INC", nil),
},
["active_skill_ignite_duration_+%_final"] = {
	mod("EnemyIgniteDuration", "MORE", nil),
},
["lightning_ailment_duration_+%"] = {
	mod("EnemyShockDuration", "INC", nil),
	mod("EnemySapDuration", "INC", nil),
},
["shock_duration_+%"] = {
	mod("EnemyShockDuration", "INC", nil),
},
["support_pure_shock_shock_duration_+%_final"] = {
	mod("EnemyShockDuration", "MORE", nil),
},
["chill_duration_+%"] = {
	mod("EnemyChillDuration", "INC", nil),
},
["freeze_duration_+%"] = {
	mod("EnemyFreezeDuration", "INC", nil),
},
["active_skill_freeze_duration_+%_final"] = {
	mod("EnemyFreezeDuration", "MORE", nil),
},
["base_elemental_status_ailment_duration_+%"] = {
	mod("EnemyElementalAilmentDuration", "INC", nil),
},
["base_all_ailment_duration_+%"] = {
	mod("EnemyAilmentDuration", "INC", nil),
},
["bleeding_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Bleed),
},
["active_skill_bleeding_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Bleed),
},
["active_skill_bleeding_effect_+%_final"] = {
	mod("AilmentMagnitude", "MORE", nil, 0, KeywordFlag.Bleed),
},
["active_skill_bleeding_damage_+%_final_in_blood_stance"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Bleed, { type = "Condition", var = "BloodStance" }),
},
["base_poison_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Poison),
},
["active_skill_poison_effect_+%_final"] = {
	mod("AilmentMagnitude", "MORE", nil, 0, KeywordFlag.Poison),
},
["critical_poison_dot_multiplier_+"] = {
	mod("DotMultiplier", "BASE", nil, 0, KeywordFlag.Poison, { type = "Condition", var = "CriticalStrike" }),
},
["poison_dot_multiplier_+"] = {
	mod("DotMultiplier", "BASE", nil, 0, KeywordFlag.Poison),
},
["dot_multiplier_+"] = {
	mod("DotMultiplier", "BASE", nil),
},
["fire_dot_multiplier_+"] = {
	mod("FireDotMultiplier", "BASE", nil),
},
["chaos_dot_multiplier_+"] = {
	mod("ChaosDotMultiplier", "BASE", nil),
},
["cold_dot_multiplier_+"] = {
	mod("ColdDotMultiplier", "BASE", nil),
},
["active_skill_ignite_damage_+%_final"] = {
	mod("AilmentMagnitude", "MORE", nil, 0, KeywordFlag.Ignite),
},
["active_skill_ignite_effect_+%_final"] = {
	mod("AilmentMagnitude", "MORE", nil, 0, KeywordFlag.Ignite),
},
["base_ignite_effect_+%"] = {
	mod("AilmentMagnitude", "INC", nil, 0, KeywordFlag.Ignite),
},
["damaging_ailments_deal_damage_+%_faster"] = {
	mod("BleedFaster", "INC", nil),
	mod("PoisonFaster", "INC", nil),
	mod("IgniteFaster", "INC", nil),
},
["active_skill_shock_as_though_damage_+%_final"] = {
	mod("ShockAsThoughDealing", "MORE", nil),
},
["active_skill_chill_as_though_damage_+%_final"] = {
	mod("ChillAsThoughDealing", "MORE", nil),
},
["ailment_damage_+%_per_frenzy_charge"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Ailment, { type = "Multiplier", var = "FrenzyCharge"})
},
["freeze_as_though_dealt_damage_+%"] = {
	mod("FreezeAsThoughDealing", "MORE", nil),
},
["shock_maximum_magnitude_+"] = {
	mod("ShockMax", "BASE", nil),
},
["shock_minimum_damage_taken_increase_%+"] = {
	mod("ShockMinimum", "BASE", nil),
},
["active_skill_pins_as_though_dealt_damage_+%_final"] = {
	mod("EnemyPinBuildup", "MORE", nil),
},
["hit_damage_immobilisation_multiplier_+%"] = {
	mod("EnemyImmobilisationBuildup", "INC", nil),
},
-- Global flags
["never_ignite"] = {
	flag("CannotIgnite"),
},
["never_shock"] = {
	flag("CannotShock"),
},
["never_freeze"] = {
	flag("CannotFreeze"),
},
["never_freeze_or_chill"] = {
	flag("CannotFreeze"),
	flag("CannotChill"),
},
["never_chill"] = {
	flag("CannotChill"),
},
["cannot_pin"] = {
	flag("CannotPin"),
},
["cannot_stun"] = {
	flag("CannotHeavyStun"),
	flag("CannotStun"),
},
["cannot_cause_bleeding"] = {
	flag("CannotBleed"),
},
["cannot_poison"] = {
	flag("CannotPoison"),
},
["cannot_break_armour"] = {
	flag("CannotArmourBreak"),
},
["base_deal_no_damage"] = {
	flag("DealNoDamage"),
},
["deal_no_elemental_damage"] = {
	flag("DealNoFire"),
	flag("DealNoCold"),
	flag("DealNoLightning"),
},
["base_deal_no_chaos_damage"] = {
	flag("DealNoChaos"),
},
["all_damage_can_ignite"] = {
	flag("PhysicalCanIgnite"),
	flag("LightningCanIgnite"),
	flag("ColdCanIgnite"),
	flag("ChaosCanIgnite"),
},
["all_damage_can_freeze"] = {
	flag("PhysicalCanFreeze"),
	flag("LightningCanFreeze"),
	flag("FireCanFreeze"),
	flag("ChaosCanFreeze"),
},
["all_damage_can_shock"] = {
	flag("PhysicalCanShock"),
	flag("ColdCanShock"),
	flag("FireCanShock"),
	flag("ChaosCanShock"),
},
["chaos_damage_can_shock"] = {
	flag("ChaosCanShock"),
},
["all_damage_can_ignite_freeze_shock"] = {
	flag("PhysicalCanIgnite"),
	flag("LightningCanIgnite"),
	flag("ColdCanIgnite"),
	flag("ChaosCanIgnite"),
	flag("PhysicalCanFreeze"),
	flag("LightningCanFreeze"),
	flag("FireCanFreeze"),
	flag("ChaosCanFreeze"),
	flag("PhysicalCanShock"),
	flag("ColdCanShock"),
	flag("FireCanShock"),
	flag("ChaosCanShock"),
},
["physical_damage_can_freeze"] = {
	flag("PhysicalCanFreeze"),
},
["chaos_damage_can_freeze"] = {
	flag("ChaosCanFreeze"),
},
["base_chaos_damage_can_ignite"] = {
	flag("ChaosCanIgnite"),
},
["base_lightning_damage_can_electrocute"] = {
	flag("LightningCanElectrocute"),
},
["base_all_damage_can_pin"] = {
	flag("CanPin"),
},
["support_pin_physical_damage_can_pin"] = {
	flag("PhysicalCanPin"),
},
["support_pin_buildup_pin_instead_of_stun"] = {
	flag("PinBuildupInsteadOfHeavyStunBuildup"),
	flag("CannotStun"),
	flag("CannotHeavyStun"),
},
["support_pin_pin_buildup_+%_final"] = {
	mod("EnemyPinBuildup", "MORE", nil),
},
["is_hazard"] = {
	flag("CanCreateHazards"),
},
-- Other effects
["enemy_phys_reduction_%_penalty_vs_hit"] = {
	mod("EnemyPhysicalDamageReduction", "BASE", nil),
	mult = -1,
},
["base_stun_threshold_reduction_+%"] = {
	mod("EnemyStunThreshold", "INC", nil),
	mult = -1,
},
["impale_phys_reduction_%_penalty"] = {
	mod("EnemyImpalePhysicalDamageReduction", "BASE", nil),
	mult = -1,
},
["support_brink_hit_damage_stun_multiplier_+%_final"] = {
	mod("EnemyHeavyStunBuildup", "MORE", nil),
},
["active_skill_hit_damage_stun_multiplier_+%_final"] = {
	mod("EnemyHeavyStunBuildup", "MORE", nil),
},
["active_skill_minion_hit_damage_stun_multiplier_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("EnemyHeavyStunBuildup", "MORE", nil) }),
},
["base_stun_duration_+%"] = {
	mod("EnemyStunDuration", "INC", nil),
},
["stun_duration_+%_vs_enemies_that_are_on_full_life"] = {
	mod("EnemyStunDuration", "INC", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "FullLife" }),
},
["chance_to_double_stun_duration_%"] = {
	mod("DoubleEnemyStunDurationChance", "BASE", nil),
},
["stun_threshold_+%"] = {
	mod("StunThreshold", "INC", nil),
},
["support_steadfast_stun_threshold_+%_final_while_channelling"] = {
	-- Steadfast support: gem text "You have {0}% more Stun Threshold while Channelling" (MORE, per the
	-- "+%_final" gem convention). GlobalEffect Buff routes the skill-scoped mod to the player modDB
	-- (CalcPerform merges env.buffs there); gated on Condition:Channelling, auto-set when the main skill
	-- is a channel skill. The sibling support_steadfast_ailment_threshold_+%_final_while_channelling
	-- (Steadfast II) is deliberately unmapped: its only consumer (output.AilmentThreshold via calcLib.val)
	-- returns 0 without a BASE mod and no BASE source exists (TODO at CalcDefence:2086) — inert today.
	mod("StunThreshold", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", effectName = "Steadfast" }, { type = "Condition", var = "Channelling" }),
},
["support_apply_daze_on_warcry"] = {
	mod("EnemyDazeChance", "BASE", nil),
	value = 100,
},
["base_killed_monster_dropped_item_quantity_+%"] = {
	mod("LootQuantity", "INC", nil),
},
["base_killed_monster_dropped_item_rarity_+%"] = {
	mod("LootRarity", "INC", nil),
},
["global_knockback"] = {
	mod("EnemyKnockbackChance", "BASE", nil),
	value = 100,
},
["base_global_chance_to_knockback_%"] = {
	mod("EnemyKnockbackChance", "BASE", nil),
},
["knockback_distance_+%"] = {
	mod("EnemyKnockbackDistance", "INC", nil),
},
["chance_to_be_knocked_back_%"] = {
	mod("SelfKnockbackChance", "BASE", nil),
},
["number_of_additional_curses_allowed"] = {
	mod("EnemyCurseLimit", "BASE", nil),
},
["curse_ignores_curse_limit"] = {
	flag("CursesIgnoreCurseLimit")
},
["consecrated_ground_enemy_damage_taken_+%"] = {
	mod("DamageTakenConsecratedGround", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }, { type = "Condition", var = "OnConsecratedGround" }),
},
["consecrated_ground_effect_+%"] = {
	mod("ConsecratedGroundEffect", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }),
},
["base_inflict_cold_exposure_on_hit_%_chance"] = {
	mod("ColdExposureChance", "BASE", nil),
},
["base_inflict_lightning_exposure_on_hit_%_chance"] = {
	mod("LightningExposureChance", "BASE", nil),
},
["inflict_lightning_exposure_for_x_ms_on_shock"] = {
	mod("LightningExposureChance", "BASE", 100, ModFlag.Hit, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked"}),
},
["base_inflict_fire_exposure_on_hit_%_chance"] = {
	mod("FireExposureChance", "BASE", nil),
},
["inflict_exposure_for_x_ms_on_shock"] = {
	mod("ExposureDuration", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked"}),
	flag("InflictExposure", { type = "ActorCondition", actor = "enemy", var = "Shocked"}),
},
["support_apply_exposure_for_X_ms_on_freeze"] = {
	mod("ExposureDuration", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Frozen"}),
	flag("InflictExposure", { type = "ActorCondition", actor = "enemy", var = "Frozen"}),
},
["inflict_exposure_for_x_ms_on_cold_crit"] = {
	mod("ExposureDuration", "BASE", nil, 0, 0, { type = "Condition", var = "CritInPast8Sec"}, { type = "Condition", var = "ColdHasDamage"}),
	flag("InflictExposure", { type = "Condition", var = "CritInPast8Sec"}, { type = "Condition", var = "ColdHasDamage"}),
},
["inflict_exposure_for_x_ms_on_ignite"] = {
	mod("ExposureDuration", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited"}),
	flag("InflictExposure", { type = "ActorCondition", actor = "enemy", var = "Ignited"}),
},
["inflict_exposure_on_hit_%_chance"] = {
	mod("LightningExposureChance", "BASE", nil),
	mod("ColdExposureChance", "BASE", nil),
	mod("FireExposureChance", "BASE", nil),
},
["all_exposure_on_hit_for_duration_ms"] = {
	mod("ExposureDuration", "BASE", nil),
	flag("InflictExposure"),
},
["inflict_all_exposure_on_hit"] = {
	flag("InflictExposure"),
},
["all_exposure_on_hit_magnitude"] = {
	mod("FireExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("ColdExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("LightningExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
},
['active_skill_all_elemental_exposure_magnitude'] = {
	mod("FireExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("ColdExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("LightningExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
},
["skill_base_oil_exposure_-_to_total_elemental_resistance"] = {
	mod("FireExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("ColdExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
	mod("LightningExposure", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }),
},
["exposure_effect_+%"] = {
	mod("FireExposureEffect", "INC", nil),
	mod("ColdExposureEffect", "INC", nil),
	mod("LightningExposureEffect", "INC", nil),
},
["offering_spells_effect_+%"] = {
	mod("BuffEffect", "INC", nil),
},
["link_buff_effect_on_self_+%"] = {
	mod("LinkEffectOnSelf", "INC", nil),
},
["gain_energy_shield_cost_equal_to_intelligence"] = {
	mod("ESCostNoMult", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Int", percent = 100 }),
},
["base_skill_gain_es_cost_%_of_mana_cost"] = {
	mod("ManaCostAsEnergyShieldCost", "BASE", nil),
},
["base_skill_ward_cost_as_%_of_life_and_mana_cost"] = {
	mod("WardCostAsPercentOfManaCost", "BASE", nil),
	mod("WardCostAsPercentOfLifeCost", "BASE", nil),
},
-- Window D9 cost carriers (calculationGapsPlan window D9): per-use "%-of-max-pool" costs.
-- Channel: <Resource>CostBase + PercentStat tag — the engine's percent-valued-stat convention
-- (recover_%_maximum_life_on_cull above uses PercentStat(stat="Life", percent=1); item mods
-- "cost an additional x% of maximum Life/ES" use the same CostBase shape, ModParser:6484-6487).
-- No floor tag on purpose: floor would zero the cost for any pool under 100 (floor(pool/100)=0).
-- lose_x%_of_life_per_5_rage_on_supported_skill_use (Medved's Felling) stays unmapped: the
-- per-5-Rage factor has no stat channel (rage is a multiplier; PercentStat reads stats).
["sacrifice_%_life_on_skill_use"] = {
	-- "Supported Skills Sacrifice {0}% of Life on use" (Extraction 10, Sacrificial Offering 15,
	-- Guatelitzi's Ablation 25) — one additive per-use %-of-max-life cost.
	mod("LifeCostBase", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Life", percent = 1 }),
},
["lose_%_of_life_es_and_mana_when_skill_is_used"] = {
	-- Atziri's Impatience: "Lose {0}% of maximum Life, Mana, and Energy Shield when you use
	-- Supported Skills" — three additive per-use %-of-max costs (gem value 25).
	mod("LifeCostBase", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Life", percent = 1 }),
	mod("ESCostBase", "BASE", nil, 0, 0, { type = "PercentStat", stat = "EnergyShield", percent = 1 }),
	mod("ManaCostBase", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Mana", percent = 1 }),
},
-- Projectiles
["skill_can_fire_arrows"] = {
	skillFlag = "arrow",
},
["base_projectile_speed_+%"] = {
	mod("ProjectileSpeed", "INC", nil),
},
["base_arrow_speed_+%"] = {
	mod("ProjectileSpeed", "INC", nil, 0, KeywordFlag.Arrow),
},
["active_skill_projectile_speed_+%_final"] = {
	mod("ProjectileSpeed", "MORE", nil),
},
-- G4 step 2 (D-076): dual-wield projectile-count modifiers (Ethereal Knives / Molten Blast)
["active_skill_projectile_count_+%_final_while_dual_wielding"] = {
	mod("ProjectileCount", "MORE", nil, 0, 0, { type = "Condition", var = "DualWielding" }),
},
["double_number_of_projectiles_from_dual_wielding"] = {
	-- string stat: "double the number of Projectiles while Dual Wielding" = +100% MORE (x2)
	mod("ProjectileCount", "MORE", 100, 0, 0, { type = "Condition", var = "DualWielding" }),
},
["cast_speed_additive_modifiers_also_apply_to_projectile_speed_at_%_value"] = {
	flag("CastSpeedAppliesToProjectileSpeed"),
	mod("ImprovedCastSpeedAppliesToProjectileSpeed", "MAX", nil)
},
["projectile_base_number_of_targets_to_pierce"] = {
	mod("PierceCount", "BASE", nil),
},
["arrow_base_number_of_targets_to_pierce"] = {
	mod("PierceCount", "BASE", nil, 0, KeywordFlag.Arrow),
},
["pierce_%"] = {
	mod("PierceChance", "BASE", nil),
},
["base_chance_to_pierce_%"] = {
	mod("PierceCount", "BASE", nil),
	div = 100,
},
["chance_to_pierce_ignited_enemy_%"] = {
	flag("PierceAllTargets", { type = "ActorCondition", actor = "enemy", var = "Ignited" }),
},
["always_pierce"] = {
	flag("PierceAllTargets"),
},
["cannot_pierce"] = {
	flag("CannotPierce"),
},
["projectile_damage_+%_if_pierced_enemy"] = {
	mod("Damage", "INC", nil, ModFlag.Projectile, 0, { type = "StatThreshold", stat = "PiercedCount", threshold = 1 }),
},
["projectile_damage_+%_final_if_pierced_enemy"] = {
	mod("Damage", "MORE", nil, ModFlag.Projectile, 0, { type = "StatThreshold", stat = "PiercedCount", threshold = 1 }),
},
["support_pierce_projectile_damage_+%_final_if_pierced_enemy"] = {
	mod("Damage", "MORE", nil, ModFlag.Projectile, 0, { type = "StatThreshold", stat = "PiercedCount", threshold = 1 }),
},
["projectiles_cannot_fork"] = {
	flag("CannotFork"),
},
["base_projectiles_cannot_chain"] = {
	flag("CannotChain"),
},
["projectile_behaviour_only_explode"] = {
	flag("CannotSplit"),
},
["projectiles_cannot_split"] = {
	flag("CannotSplit"),
},
["projectile_number_to_split"] = {
	mod("SplitCount", "BASE")
},
["modifiers_to_number_of_projectiles_instead_apply_to_splitting"] = {
	flag("NoAdditionalProjectiles"),
	flag("AdditionalProjectilesAddSplitsInstead")
},
["modifiers_to_number_of_projectiles_instead_apply_to_chaining"] = {
	flag("NoAdditionalProjectiles"),
	flag("AdditionalProjectilesAddChainsInstead")
},
["active_skill_beam_splits_instead_of_chaining"] = {
	flag("NoAdditionalChains"),
	flag("AdditionalChainsAddSplitsInstead")
},
["modifiers_to_projectile_count_do_not_apply"] = {
	flag("NoAdditionalProjectiles"),
},
["number_of_projectiles_cannot_be_modified"] = {
	flag("NoAdditionalProjectiles"),
},
["base_modifiers_to_projectile_count_do_not_apply"] = {
	flag("NoAdditionalProjectiles"),
},
["base_number_of_arrows"] = {
	mod("ProjectileCount", "BASE", nil, 0, KeywordFlag.Arrow),
	base = -1,
},
["number_of_additional_arrows"] = {
	mod("ProjectileCount", "BASE", nil, 0, KeywordFlag.Arrow),
},
["base_number_of_projectiles"] = {
	mod("ProjectileCount", "BASE", nil),
	base = -1,
},
["number_of_additional_projectiles"] = {
	mod("ProjectileCount", "BASE", nil),
},
["projectile_damage_+%_per_remaining_chain"] = {
	mod("Damage", "INC", nil, ModFlag.Projectile, 0, { type = "PerStat", stat = "ChainRemaining" }),
	mod("Damage", "INC", nil, ModFlag.Ailment, 0, { type = "PerStat", stat = "ChainRemaining" }),
},
["number_of_chains"] = {
	mod("ChainCountMax", "BASE", nil),
},
["chains_hit_X_more_times"] = {
	mod("ChainCountMax", "MORE", nil),
	mult = 100,
},
["projectile_chance_to_chain_1_extra_time_from_terrain_%"] = {
	mod("TerrainChainChance", "BASE", nil),
},
["spell_skills_fire_2_additional_projectiles_final_chance_%"] = {
	mod("TwoAdditionalProjectilesChance", "BASE", nil),
},
["spell_skill_%_chance_to_fire_8_additional_projectiles_in_nova"] = {
	-- Wildshards family: N% chance to fire 8 additional Projectiles in a circle.
	-- Expected count = N% x 8, same class as TwoAdditionalProjectilesChance (2 x chance/100),
	-- merged onto the base ProjectileCount of 1. Nova geometry doesn't change the single-target
	-- count (ponytail: the radial spread may miss the main target; the engine counts every
	-- additional projectile as a full hit for multishot today, so this keeps that convention.
	-- Upgrade path = a hit-distribution model).
	mult = 0.08,
	mod("ProjectileCount", "BASE", nil),
},
["additional_beam_only_chains"] = {
	mod("BeamChainCountMax", "BASE", nil),
},
["damage_+%_per_chain"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "PerStat", stat = "Chain" }),
},
["projectiles_always_pierce_you"] = {
	flag("AlwaysPierceSelf"),
},
["projectiles_fork"] = {
	flag("ForkOnce"),
	mod("ForkCountMax", "BASE", nil),
},
["number_of_additional_forks_base"] = {
	flag("ForkTwice"),
	mod("ForkCountMax", "BASE", nil),
},
["active_skill_returning_projectile_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "ReturningProjectile" }),
},
["returning_projectiles_always_pierce"] = {
	flag("PierceAllTargets", { type = "Condition", var = "ReturningProjectile" }),
},
["support_barrage_attack_time_+%_per_projectile_fired"] = {
	mod("SkillAttackTime", "MORE", nil, 0, 0, { type = "Condition", varList = { "UsingBow", "UsingWand" }}, { type = "PerStat", stat = "ProjectileCount" }),
},
["support_barrage_trap_and_mine_throwing_time_+%_final_per_projectile_fired"] = {
	mod("SkillMineThrowingTime", "MORE", nil, 0, 0, { type = "PerStat", stat = "ProjectileCount" }),
	mod("SkillTrapThrowingTime", "MORE", nil, 0, 0, { type = "PerStat", stat = "ProjectileCount" }),
},
-- Self modifiers
["chance_to_be_pierced_%"] = {
	mod("SelfPierceChance", "BASE", nil),
},
["projectile_damage_taken_+%"] = {
	mod("ProjectileDamageTaken", "INC", nil),
},
["physical_damage_taken_+%"] = {
	mod("PhysicalDamageTaken", "INC", nil),
},
["enemies_you_shock_take_%_increased_physical_damage"] = {
	mod("PhysicalDamageTaken", "INC", nil, 0, 0, { type = "GlobalEffect", effectType = "Debuff" }, { type = "Condition", var = "Shocked" }),
},
["fire_damage_taken_+%"] = {
	mod("FireDamageTaken", "INC", nil),
},
["cold_damage_taken_+%"] = {
	mod("ColdDamageTaken", "INC", nil),
},
["lightning_damage_taken_+%"] = {
	mod("LightningDamageTaken", "INC", nil),
},
["chaos_damage_taken_+%"] = {
	mod("ChaosDamageTaken", "INC", nil),
},
["base_physical_damage_over_time_taken_+%"] = {
	mod("PhysicalDamageTakenOverTime", "INC", nil),
},
["degen_effect_+%"] = {
	mod("DamageTakenOverTime", "INC", nil),
},
["buff_time_passed_-%"] = {
	mod("BuffExpireFaster", "MORE", nil),
	mult = -1,
},
["additional_chance_to_take_critical_strike_%"] = {
	mod("SelfExtraCritChance", "BASE", nil),
},
["base_self_critical_strike_multiplier_-%"] = {
	mod("SelfCritMultiplier", "INC", nil),
	mult = -1,
},
["chance_to_be_shocked_%"] = {
	mod("SelfShockChance", "BASE", nil),
},
["chance_to_be_ignited_%"] = {
	mod("SelfIgniteChance", "BASE", nil),
},
["chance_to_be_frozen_%"] = {
	mod("SelfFreezeChance", "BASE", nil),
},
["receive_bleeding_chance_%_when_hit_by_attack"] = {
	mod("SelfBleedChance", "BASE", nil),
},
["base_self_shock_duration_-%"] = {
	mod("SelfShockDuration", "INC", nil),
	mult = -1,
},
["base_self_ignite_duration_-%"] = {
	mod("SelfIgniteDuration", "INC", nil),
	mult = -1,
},
["base_self_freeze_duration_-%"] = {
	mod("SelfFreezeDuration", "INC", nil),
	mult = -1,
},
["life_leech_on_any_damage_when_hit_permyriad"] = {
	mod("SelfDamageLifeLeech", "BASE", nil),
},
["mana_leech_on_any_damage_when_hit_permyriad"] = {
	mod("SelfDamageManaLeech", "BASE", nil),
},
["life_granted_when_hit_by_attacks"] = {
	mod("SelfLifeOnHit", "BASE", nil, ModFlag.Attack),
},
["mana_granted_when_hit_by_attacks"] = {
	mod("SelfManaOnHit", "BASE", nil, ModFlag.Attack),
},
["life_granted_when_killed"] = {
	mod("SelfLifeOnKill", "BASE", nil),
},
["mana_granted_when_killed"] = {
	mod("SelfManaOnKill", "BASE", nil),
},
["trauma_strike_self_damage_per_trauma"] = {
	mod("TraumaSelfDamageTakenLife", "BASE", nil),
},
-- Degen
["base_physical_damage_%_of_maximum_life_to_deal_per_minute"] = {
	mod("PhysicalDegen", "BASE", nil, 0, 0, { type = "PerStat", stat = "Life", div = 1 }),
	div = 6000,
},
["base_physical_damage_%_of_maximum_energy_shield_to_deal_per_minute"] = {
	mod("PhysicalDegen", "BASE", nil, 0, 0, { type = "PerStat", stat = "EnergyShield", div = 1 }),
	div = 6000,
},
["base_nonlethal_fire_damage_%_of_maximum_life_taken_per_minute"] = {
	mod("FireDegen", "BASE", nil, 0, 0, { type = "PerStat", stat = "Life", div = 1 }),
	div = 6000,
},
["base_nonlethal_fire_damage_%_of_maximum_energy_shield_taken_per_minute"] = {
	mod("FireDegen", "BASE", nil, 0, 0, { type = "PerStat", stat = "EnergyShield", div = 1 }),
	div = 6000,
},

--
-- Attack modifiers
--
["attack_speed_+%"] = {
	mod("Speed", "INC", nil, ModFlag.Attack),
},
["active_skill_attack_speed_+%_final"] = {
	mod("Speed", "MORE", nil, ModFlag.Attack),
},
["base_attack_speed_+%_per_frenzy_charge"] = {
	mod("Speed", "INC", nil, ModFlag.Attack, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["attack_speed_+%_when_on_low_life"] = {
	mod("Speed", "INC", nil, ModFlag.Attack, 0, { type = "Condition", var = "LowLife"})
},
["active_skill_attack_speed_+%_final_while_dual_wielding"] = {
	mod("Speed", "MORE", nil, ModFlag.Attack, 0, { type = "Condition", var = "DualWielding"})
},
["supplementary_stat_container_attack_speed_+%_final"] = {
	mod("Speed", "MORE", nil, ModFlag.Attack),
},
["perfect_timing_window_ms_+%"] = {
	mod("PerfectTiming", "INC", nil),
},
["perfect_strike_timing_window_base_ms"] = {
	mod("PerfectTimingBase", "BASE", nil),
	div = 1000,
},
["damage_+%_per_power_charge"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Multiplier", var = "PowerCharge" })
},
["accuracy_rating"] = {
	mod("Accuracy", "BASE", nil),
},
["accuracy_rating_+%"] = {
	mod("Accuracy", "INC", nil),
},
["accuracy_rating_+%_when_on_low_life"] = {
	mod("Accuracy", "INC", nil, 0, 0, { type = "Condition", var = "LowLife"})
},
["accuracy_range_penalty_+%"] = {
	mod("AccuracyPenalty", "INC", nil),
},
["attack_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Attack),
},
["elemental_damage_with_attack_skills_+%"] = {
	mod("ElementalDamage", "INC", nil, 0, KeywordFlag.Attack),
},
["attack_minimum_added_physical_damage"] = {
	mod("PhysicalMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_maximum_added_physical_damage"] = {
	mod("PhysicalMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_minimum_added_physical_damage_with_weapons"] = {
	mod("PhysicalMin", "BASE", nil, ModFlag.Weapon, KeywordFlag.Attack),
},
["attack_maximum_added_physical_damage_with_weapons"] = {
	mod("PhysicalMax", "BASE", nil, ModFlag.Weapon, KeywordFlag.Attack),
},
["main_hand_weapon_minimum_physical_damage"] = {
	mod("PhysicalMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_maximum_physical_damage"] = {
	mod("PhysicalMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_base_physical_damage_from_%_dex"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Dex", percent = 1 }),
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Dex", percent = 1 }),
},
["attack_minimum_added_lightning_damage"] = {
	mod("LightningMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_maximum_added_lightning_damage"] = {
	mod("LightningMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_minimum_lightning_damage"] = {
	mod("LightningMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_maximum_lightning_damage"] = {
	mod("LightningMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_skills_have_added_lightning_damage_equal_to_%_of_maximum_mana"] = {
	mod("LightningMin", "BASE", nil, ModFlag.Attack, 0, { type = "PercentStat", stat = "Mana", percent = 1 }),
	mod("LightningMax", "BASE", nil, ModFlag.Attack, 0, { type = "PercentStat", stat = "Mana", percent = 1 }),
},
["attack_minimum_added_cold_damage"] = {
	mod("ColdMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_maximum_added_cold_damage"] = {
	mod("ColdMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_minimum_cold_damage"] = {
	mod("ColdMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_maximum_cold_damage"] = {
	mod("ColdMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_minimum_added_fire_damage"] = {
	mod("FireMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_maximum_added_fire_damage"] = {
	mod("FireMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_minimum_fire_damage"] = {
	mod("FireMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["main_hand_weapon_maximum_fire_damage"] = {
	mod("FireMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_minimum_added_chaos_damage"] = {
	mod("ChaosMin", "BASE", nil, 0, KeywordFlag.Attack),
},
["attack_maximum_added_chaos_damage"] = {
	mod("ChaosMax", "BASE", nil, 0, KeywordFlag.Attack),
},
["melee_weapon_range_+"] = {
	mod("MeleeWeaponRange", "BASE", nil),
},
["melee_range_+"] = {
	mod("MeleeWeaponRange", "BASE", nil),
	mod("UnarmedRange", "BASE", nil),
},
["override_off_hand_base_critical_strike_chance_to_5%"] = {
	skill("setOffHandBaseCritChance", nil),
	value = 5,
},
["off_hand_weapon_minimum_physical_damage"] = {
	skill("setOffHandPhysicalMin", nil),
},
["active_skill_has_%_standard_scaling_attack_damage"] = {
	skill("baseMultiplier", nil), -- FIX: Should be getting value from default attack on weapon if it exists
	div = 100,
},
["off_hand_weapon_maximum_physical_damage"] = {
	skill("setOffHandPhysicalMax", nil),
},
["off_hand_weapon_minimum_cold_damage"] = {
	skill("setOffHandColdMin", nil),
},
["off_hand_weapon_maximum_cold_damage"] = {
	skill("setOffHandColdMax", nil),
},
["off_hand_weapon_minimum_fire_damage"] = {
	skill("setOffHandFireMin", nil),
},
["off_hand_weapon_maximum_fire_damage"] = {
	skill("setOffHandFireMax", nil),
},
["off_hand_base_weapon_attack_duration_ms"] = {
	skill("setOffHandAttackTime", nil),
},
["base_skill_sources_hollow_palm_physical_damage"] = {
	flag("UseHollowPalmDamage"),
},
["off_hand_minimum_added_physical_damage_per_15_shield_armour_and_evasion_rating"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", statList = { "ArmourOnWeapon 2", "EvasionOnWeapon 2" }, div = 15, }),
},
["off_hand_maximum_added_physical_damage_per_15_shield_armour_and_evasion_rating"] = {
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", statList = { "ArmourOnWeapon 2", "EvasionOnWeapon 2" }, div = 15, }),
},
["off_hand_minimum_added_physical_damage_per_5_shield_evasion_rating"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 5, }),
},
["off_hand_maximum_added_physical_damage_per_5_shield_evasion_rating"] = {
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 5, }),
},
["off_hand_minimum_added_cold_damage_per_15_shield_evasion"] = {
	mod("ColdMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 15 }),
},
["off_hand_maximum_added_cold_damage_per_15_shield_evasion"] = {
	mod("ColdMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 15 }),
},
["off_hand_minimum_added_fire_damage_per_15_shield_armour"] = {
	mod("FireMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 15 }),
},
["off_hand_maximum_added_fire_damage_per_15_shield_armour"] = {
	mod("FireMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 15 }),
},
["off_hand_minimum_added_fire_damage_per_15_shield_evasion"] = {
	mod("FireMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 15 }),
},
["off_hand_maximum_added_fire_damage_per_15_shield_evasion"] = {
	mod("FireMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "EvasionOnWeapon 2", div = 15 }),
},
["off_hand_minimum_added_physical_damage_per_15_shield_armour"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 15 }),
},
["off_hand_maximum_added_physical_damage_per_15_shield_armour"] = {
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 15 }),
},
["off_hand_minimum_added_physical_damage_per_5_shield_armour"] = {
	mod("PhysicalMin", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 5 }),
},
["off_hand_maximum_added_physical_damage_per_5_shield_armour"] = {
	mod("PhysicalMax", "BASE", nil, 0, 0, { type = "Condition", var = "OffHandAttack" }, { type = "PerStat", stat = "ArmourOnWeapon 2", div = 5 }),
},
["additional_critical_strike_chance_per_10_shield_maximum_energy_shield_permyriad"] = {
	mod("CritChance", "BASE", nil, 0, 0, { type = "PerStat", stat = "EnergyShieldOnWeapon 2", div = 10, }),
	div = 100,
},
["total_attack_time_+_ms"] = {
	mod("TotalAttackTime", "BASE", nil),
	div = 1000,
},
-- Impale
["attacks_impale_on_hit_%_chance"] = {
	mod("ImpaleChance", "BASE", nil, 0, KeywordFlag.Attack)
},
["impale_on_hit_%_chance"] = {
	mod("ImpaleChance", "BASE", nil, 0, 0)
},
["spells_impale_on_hit_%_chance"] = {
	mod("ImpaleChance", "BASE", nil, 0, KeywordFlag.Spell)
},
["impale_debuff_effect_+%"] = {
	mod("ImpaleEffect", "INC", nil)
},
["spell_impale_on_crit_%_chance"] = {
	mod("ImpaleChance", "BASE", nil, ModFlag.Spell, 0, { type = "Condition", var = "CriticalStrike" })
},
-- ponytail: correct 1.0 flag data, but gem statList flags (e.g. BladeVortex) live in statSets[2]
-- while the calcs path consumes statSetCalcs.index (=1), so these never reach skillModList yet.
-- Application blocked on the PoE2 multi-statSet gem-data architecture. F1b follow-up (D-073).
["cannot_extract_impale"] = {
	flag("CannotExtractImpale")
},
["cannot_impale"] = {
	flag("CannotImpale")
},
--
-- Spell modifiers
--
["base_cast_speed_+%"] = {
	mod("Speed", "INC", nil, ModFlag.Cast),
},
["total_cast_time_+_ms"] = {
	mod("TotalCastTime", "BASE", nil),
	div = 1000,
},
["base_spell_cast_time_ms"] = {
	mod("Speed", "BASE", nil, ModFlag.Cast),
	div = 1000,
},
["active_skill_cast_speed_+%_final"] = {
	mod("Speed", "MORE", nil, ModFlag.Cast),
},
["spell_damage_+%"] = {
	mod("Damage", "INC", nil, ModFlag.Spell),
},
["spell_damage_+%_per_10_int"] = {
	skill("Damage", nil, ModFlag.Spell, 0, { type = "PerStat", stat = "Int", div = 10 }),
},
["spell_minimum_added_physical_damage"] = {
	mod("PhysicalMin", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_maximum_added_physical_damage"] = {
	mod("PhysicalMax", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_minimum_added_lightning_damage"] = {
	mod("LightningMin", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_maximum_added_lightning_damage"] = {
	mod("LightningMax", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_minimum_added_cold_damage"] = {
	mod("ColdMin", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_maximum_added_cold_damage"] = {
	mod("ColdMax", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_minimum_added_fire_damage"] = {
	mod("FireMin", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_maximum_added_fire_damage"] = {
	mod("FireMax", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_minimum_added_chaos_damage"] = {
	mod("ChaosMin", "BASE", nil, 0, KeywordFlag.Spell),
},
["spell_maximum_added_chaos_damage"] = {
	mod("ChaosMax", "BASE", nil, 0, KeywordFlag.Spell),
},
["support_spell_damage_+%_final_while_above_90%_maximum_mana"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Spell, { type = "Condition", var = "FullMana"}),
},
["support_anticipation_rapid_fire_count"] = {
	mod("SealCount", "BASE", nil),
},
["base_maximum_seals_for_skill"] = {
	mod("SealCount", "BASE", nil),
},
["base_skill_seal_gain_interval_ms"] = {
	-- Absolute ms interval ("Gains a Seal every {0} second(s)"), kept as ms and consumed in the seal block
	-- in CalcOffence.lua (the %-of-cast-time model is a different semantic).
	mod("SealGainIntervalMs", "BASE", nil),
},
["unleash_support_seal_gain_frequency_as_%_of_total_cast_time"] = {
	mod("SealGainFrequency", "BASE", nil),
},
["support_%_of_total_cast_time_as_base_skill_seal_gain_interval"] = {
	mod("SealGainFrequency", "BASE", nil),
},
["support_spell_rapid_fire_repeat_use_damage_+%_final"] = {
	mod("SealRepeatPenalty", "MORE", nil),
},
["base_skill_is_sealed_skill"] = {
	flag("HasSeals"),
},
["skill_rapid_fire_repeats_per_broken_seal"] = {
	-- Self-sealing repeat model (Freezing Salvo family): each broken Seal repeats the skill.
	-- Consumed in CalcOffence.lua (Repeats); DamageSeal skills use the burst path instead.
	mod("RapidFireRepeatsPerBrokenSeal", "BASE", nil),
},
["skill_echoes_per_seal_broken"] = {
	-- Seal-echo model (Tul's Avalanche family): each broken Seal makes the supported Spell echo.
	-- Same consumer as the rapid-fire per-seal repeats in CalcOffence.lua (Repeats).
	mod("RapidFireRepeatsPerBrokenSeal", "BASE", nil),
},
["skill_additional_projectiles_per_seal_broken"] = {
	-- Seal-based projectiles (Salvo family): seals broken on use fire extra projectiles.
	-- Consumed in CalcOffence.lua (ProjectileCount).
	mod("AdditionalProjectilesPerBrokenSeal", "BASE", nil),
},
["base_modifiers_to_number_of_projectiles_instead_apply_to_repeats"] = {
	flag("NoAdditionalProjectiles"),
	flag("AdditionalProjectilesAddRepeatsInstead"),
},

--
-- Skill type modifier
--
-- MeleeSingleTarget
["melee_attack_number_of_spirit_strikes"] = {
	mod("AdditionalStrikeTarget", "BASE", nil)
},
-- Trap
["support_trap_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Trap),
},
["trap_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Trap),
},
["number_of_additional_traps_allowed"] = {
	mod("ActiveTrapLimit", "BASE", nil),
},
["trap_throwing_speed_+%"] = {
	mod("TrapThrowingSpeed", "INC", nil),
},
["trap_throwing_speed_+%_per_frenzy_charge"] = {
	mod("TrapThrowingSpeed", "INC", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["active_skill_trap_throwing_speed_+%_final"] = {
	mod("TrapThrowingSpeed", "MORE", nil),
},
["trap_critical_strike_multiplier_+_per_power_charge"] = {
	mod("CritMultiplier", "BASE", nil, 0, KeywordFlag.Trap, { type = "Multiplier", var = "PowerCharge" }),
},
["placing_traps_cooldown_recovery_+%"] = {
	mod("CooldownRecovery", "INC", nil, 0, KeywordFlag.Trap),
},
["trap_trigger_radius_+%"] = {
	mod("TrapTriggerAreaOfEffect", "INC", nil),
},
["number_of_additional_traps_to_throw"] = {
	mod("TrapThrowCount", "BASE", nil)
},
-- Contingency Plan is a Buff skill: its +1 trap throw / +4 active-trap cap apply to your trap skills via the buff,
-- not to Contingency Plan itself. ponytail: treated as a permanent buff (PoB buff convention); the real buff lasts
-- 6s and spends a cooldown use per trap thrown. Upgrade path: uptime config.
["contingency_plan_additional_traps_to_attempt_to_throw"] = {
	mod("TrapThrowCount", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", effectName = "Contingency Plan", unscalable = true }),
},
["contingency_plan_additional_max_number_of_active_traps"] = {
	mod("ActiveTrapLimit", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", effectName = "Contingency Plan", unscalable = true }),
},
-- Mine
["number_of_additional_remote_mines_allowed"] = {
	mod("ActiveMineLimit", "BASE", nil),
},
["mine_laying_speed_+%"] = {
	mod("MineLayingSpeed", "INC", nil),
},
["mine_throwing_speed_+%_per_frenzy_charge"] = {
	mod("MineLayingSpeed", "INC", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["mine_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Mine),
},
["mine_detonation_radius_+%"] = {
	mod("MineDetonationAreaOfEffect", "INC", nil),
},
["mine_throwing_speed_+%_per_frenzy_charge"] = {
	mod("MineLayingSpeed", "INC", nil, 0, 0, { type = "Multiplier", var = "FrenzyCharge" }),
},
["remote_mined_by_support"] = {
	flag("ManaCostGainAsReservation"),
	flag("LifeCostGainAsReservation"),
},
["mine_critical_strike_chance_+%_per_power_charge"] = {
	mod("CritChance", "INC", nil, 0, KeywordFlag.Mine, { type = "Multiplier", var = "PowerCharge" }),
},
["mine_projectile_speed_+%_per_frenzy_charge"] = {
	mod("ProjectileSpeed", "INC", nil, 0, KeywordFlag.Mine, { type = "Multiplier", var = "FrenzyCharge" })
},
["number_of_additional_mines_to_place"] = {
	mod("MineThrowCount", "BASE", nil)
},
-- Swift Assembly (mine & trap)
["support_additional_trap_mine_%_chance_for_1_additional_trap_mine"] = {
	mod("MineThrowCount", "BASE", nil),
	mod("TrapThrowCount", "BASE", nil),
	div = 100
},
["support_additional_trap_mine_%_chance_for_2_additional_trap_mine"] = {
	mod("MineThrowCount", "BASE", nil),
	mod("TrapThrowCount", "BASE", nil),
	div = 100 / 2
},
["support_additional_trap_mine_%_chance_for_3_additional_trap_mine"] = {
	mod("MineThrowCount", "BASE", nil),
	mod("TrapThrowCount", "BASE", nil),
	div = 100 / 3
},
-- Totem
["totem_damage_+%"] = {
	mod("Damage", "INC", nil, 0, KeywordFlag.Totem),
},
["totem_life_+%"] = {
	mod("TotemLife", "INC", nil),
},
["totem_life_+%_final"] = {
	mod("TotemLife", "MORE", nil),
},
["number_of_additional_totems_allowed"] = {
	mod("ActiveTotemLimit", "BASE", nil),
},
["attack_skills_additional_ballista_totems_allowed"] = {
	mod("ActiveTotemLimit", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.TotemsAreBallistae }),
},
["base_number_of_totems_allowed"] = {
	mod("ActiveTotemLimit", "BASE", nil),
},
["non_modifiable_totem_limit"] = {
	mod("ActiveTotemLimit", "OVERRIDE", nil),
},
-- Fissure count channel (1.0.0 [NEEDS OFFICIAL CONFIRMATION] — count/branch data is gem-local; the
-- count->output mapping is a Phase 6 calibration target, see docs/archive/calculationGapsPlan.md window D7 + D12 addendum 2).
-- Fissure-creating skills leave fissure zones that deal damage again; counts/caps/branch mods feed the
-- FissureDPS term in CalcOffence (gated on SkillType.CreatesFissure + the FissureDamageShare config).
["base_number_of_fissures"] = {
	mod("FissureCount", "BASE", nil),
},
["base_number_of_additional_fissures"] = {
	mod("FissureCount", "BASE", nil),
},
["molten_crash_number_of_additional_fissures_from_rage_consumption"] = {
	mod("FissureCount", "BASE", nil),
},
["support_fissure_on_landing_create_X_fissures_on_impact"] = {
	mod("FissureCount", "BASE", nil),
},
["number_of_branching_fissures"] = {
	mod("FissureCount", "BASE", nil),
},
["forge_hammer_base_maximum_number_of_fissures"] = {
	mod("FissureCountCap", "BASE", nil),
},
["fury_of_the_mountain_base_maximum_number_of_fissures"] = {
	mod("FissureCountCap", "BASE", nil),
},
["volcanic_fissure_base_maximum_number_of_fissures"] = {
	mod("FissureCountCap", "BASE", nil),
},
["molten_crash_max_number_of_fissures"] = {
	mod("FissureCountCap", "BASE", nil),
},
["branching_fissure_damage_+%_final"] = {
	mod("FissureBranchingDamage", "MORE", nil),
},
["branching_fissure_area_of_effect_+%_final"] = {
	mod("FissureBranchingAoe", "MORE", nil),
},
-- Supports (Cirel's Cultivation / Splinter Totem I-II) cap the supported totem skill to one active totem
["number_of_totems_allowed_is_1"] = {
	mod("ActiveTotemLimit", "OVERRIDE", nil),
},
["summon_totem_cast_speed_+%"] = {
	mod("TotemPlacementSpeed", "INC", nil),
},
["totems_regenerate_%_life_per_minute"] = {
	mod("LifeRegenPercent", "BASE", nil, 0, KeywordFlag.Totem),
	div = 60,
},
["totem_duration_+%"] = {
	mod("TotemDuration", "INC", nil),
},
["base_totem_duration"] = {
	mod("TotemDuration", "BASE", nil),
	div = 1000
},
-- Cirel's Cultivation (Greatwood): caps the supported totem skill to one active totem and scales the
-- supported totem's benefits by the allied totems in radius, capped by the gem's own maximum. The
-- per-totem scaling follows the engine's PerStat-on-TotemsSummoned convention (Hierophant's regen,
-- "+Armour per Summoned Totem"), capped via limitVar; the per-minute regen folds to per-second with
-- div = 60 like the sibling totems_regenerate_%_life_per_minute.
-- The mods carry no KeywordFlag.Totem: they live on the supported (totem-only) skill's own mod list,
-- so every read of this skill's damage/AoE/regen is already a totem use — the keyword would only hide
-- the mods from standard reads without narrowing the applied scope (cf. ModParser's Hierophant regen,
-- which needs the keyword because it sits on the player modDB alongside non-totem regen).
-- ponytail: "allied totems in radius" is approximated by all summoned totems (no radius geometry, and
-- the supported totem counts as one ally); upgrade path = a totem-position/radius count model.
-- ponytail (regen): the per-totem LifeRegenPercent lands on the supported skill's list; whether the
-- engine routes it to totem sustain or player recovery is unverified — upgrade path = the regen-path
-- audit (mirror ModParser:3309's player-modDB placement if player recovery is the intent).
-- deferred: supported_by_greatwood is a SkillStatNoCalc marker (like supported_by_inevitable_criticals)
-- with no consumer — left unmapped on purpose. support_greatwood_number_of_active_totems_in_base_
-- radius_to_track (=40) is a radius-tracking limit with no engine consumer (radius geometry not
-- modelled) — see docs/phase-decisions.md.
["support_greatwood_maximum_number_of_active_totems_in_radius_for_effects"] = {
	mod("Multiplier:GreatwoodTotemCap", "BASE", nil),
},
["damage_+%_final_per_totem_in_radius_from_support_greatwood"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "PerStat", stat = "TotemsSummoned", limitVar = "GreatwoodTotemCap" }),
},
["area_of_effect_+%_per_totem_in_radius_from_support_greatwood"] = {
	mod("AreaOfEffect", "INC", nil, 0, 0, { type = "PerStat", stat = "TotemsSummoned", limitVar = "GreatwoodTotemCap" }),
},
["support_greatwood_life_regeneration_rate_per_minute_%_per_totem_in_radius"] = {
	mod("LifeRegenPercent", "BASE", nil, 0, 0, { type = "PerStat", stat = "TotemsSummoned", limitVar = "GreatwoodTotemCap" }),
	div = 60,
},
["spell_totem_damage_+%_final_per_power_charge_consumed"] = {
	mod("Damage", "MORE", nil, 0, KeywordFlag.Totem, { type = "Multiplier", var = "RemovablePowerCharge" }),
},
["spell_totem_maximum_life_+%_final_per_endurance_charge_consumed"] = {
	mod("TotemLife", "MORE", nil, 0, KeywordFlag.Totem, { type = "Multiplier", var = "RemovableEnduranceCharge" }),
},
["spell_totem_totem_duration_+%_final_per_endurance_charge_consumed"] = {
	mod("TotemDuration", "MORE", nil, 0, KeywordFlag.Totem, { type = "Multiplier", var = "RemovableEnduranceCharge" }),
},
["totem_elemental_resistance_%"] = {
	mod("TotemElementalResist", "BASE", nil)
},
["totem_maximum_all_elemental_resistances_%"] = {
	mod("TotemElementalResistMax", "BASE", nil)
},
["totem_chaos_resistance_%"] = {
	mod("TotemChaosResist", "BASE", nil)
},
["base_skill_is_ballistified"] = {
	flag("Condition:BallistaSkill"),
},
-- Minion
["minion_damage_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "INC", nil) }),
},
["minion_melee_damage_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "INC", nil, ModFlag.Melee) }),
},
["minion_damage_+%_on_full_life"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "INC", nil, 0, 0, {type = "Condition", var = "FullLife"}) }),
},
["support_crazed_minions_minion_damage_+%_final_if_revived_recently"] = {
	-- Crazed Minions gem: "deal significantly more Damage if they have Revived Recently"; the engine models this via the config-driven MinionsRevivedRecently condition
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "MinionsRevivedRecently" }) }),
},
["active_skill_minion_bleeding_damage_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, KeywordFlag.Bleed) }),
},
["minion_base_physical_damage_%_to_convert_to_lightning"] = {
	mod("MinionModifier", "LIST", { mod = mod("PhysicalDamageConvertToLightning", "BASE", nil) }),
},
["minion_critical_strike_chance_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("CritChance", "INC", nil) }),
},
["minion_critical_strike_multiplier_+"] = {
	mod("MinionModifier", "LIST", { mod = mod("CritMultiplier", "BASE", nil) }),
},
["minion_accuracy_rating_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Accuracy", "INC", nil) }),
},
-- Essence Harvest (D-014 inc 18.6): a supported minion dying recoups a share of your maximum Mana.
-- The support stat lands on the supported minion skill's mod list; the recovery is to the player, so
-- it is a plain BASE value read by CalcPerform's minion-death recovery term (not a MinionModifier).
["recoup_mana_%_on_minion_death"] = {
	mod("RecoupManaOnMinionDeath", "BASE", nil),
},
-- Deathmarch (D-014 inc 18.8, expose-only): a supported persistent minion dying heals nearby
-- allied minions for a share of their life (and removes their ailments). The heal share and the
-- radius are plain BASE stats; the expose-only drain-style term in CalcPerform turns the heal
-- share into an event-rate number. The ailment removal is not modelled.
["minion_on_death_heal_nearby_minions_for_%_of_life_and_remove_ailments"] = {
	mod("MinionOnDeathHealLifePct", "BASE", nil),
},
["minion_on_death_heal_radius"] = {
	mod("MinionOnDeathHealRadius", "BASE", nil),
},
["minion_maximum_life_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Life", "INC", nil) }),
},
["minion_movement_speed_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("MovementSpeed", "INC", nil) }),
},
["minion_attack_speed_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Speed", "INC", nil, ModFlag.Attack) }),
},
["minion_cast_speed_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Speed", "INC", nil, ModFlag.Cast) }),
},
["minion_elemental_resistance_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("ElementalResist", "BASE", nil) }),
},
["base_minion_duration_+%"] = {
	mod("Duration", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.CreatesMinion }),
},
["minion_skill_area_of_effect_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("AreaOfEffect", "INC", nil) }),
},
["minion_additional_physical_damage_reduction_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("PhysicalDamageReduction", "BASE", nil) }),
},
["summon_fire_resistance_+"] = {
	mod("MinionModifier", "LIST", { mod = mod("FireResist", "BASE", nil) }),
},
["minion_fire_damage_resistance_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("FireResist", "BASE", nil) }),
},
["summon_cold_resistance_+"] = {
	mod("MinionModifier", "LIST", { mod = mod("ColdResist", "BASE", nil) }),
},
["summon_lightning_resistance_+"] = {
	mod("MinionModifier", "LIST", { mod = mod("LightningResist", "BASE", nil) }),
},
["minion_maximum_all_elemental_resistances_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("ElementalResistMax", "BASE", nil) }),
},
["minion_cooldown_recovery_+%"] = {
	mod("MinionModifier", "LIST", {mod = mod("CooldownRecovery", "INC", nil)}),
},
["minion_life_regeneration_rate_per_minute_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("LifeRegenPercent", "BASE", nil) }),
	div = 60,
},
["minion_chance_to_deal_double_damage_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("DoubleDamageChance", "BASE", nil) }),
},
["minion_ailment_damage_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "INC", nil, 0, KeywordFlag.Ailment) }),
},
["minion_block_%"] = {
	mod("MinionModifier", "LIST", { mod = mod("BlockChance", "BASE", nil) }),
},
["minions_are_gigantic"] = {
	mod("MinionModifier", "LIST", { mod = flag("Gigantic") }),
},
["companions_are_gigantic"] = {
	mod("MinionModifier", "LIST", { mod = flag("Gigantic") }),
},
["support_loyalty_parent_damage_takes_%_from_companion_life"] = {
	mod("TakenFromCompanionBeforeYou", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", unscalable = true }),
},
["minion_damage_+%_final_per_different_elemental_ailment_on_target"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Electrocuted" }) }),
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Frozen" }) }),
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Chilled" }) }),
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Ignited" }) }),
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Shocked" }) }),
},
["base_number_of_zombies_allowed"] = {
	mod("ActiveZombieLimit", "BASE", nil),
},
["base_number_of_skeletons_allowed"] = {
	mod("ActiveSkeletonLimit", "BASE", nil),
},
["base_number_of_animated_weapons_allowed"] = {
	mod("ActiveAnimatedWeaponLimit", "BASE", nil),
},
["base_number_of_support_ghosts_allowed"] = {
	mod("ActivePhantasmLimit", "BASE", nil),
},
["base_number_of_raging_spirits_allowed"] = {
	mod("ActiveRagingSpiritLimit", "BASE", nil),
},
["base_number_of_golems_allowed"] = {
	mod("ActiveGolemLimit", "BASE", nil),
},
["base_number_of_arbalists"] = {
	mod("ActiveArbalistLimit", "BASE", nil),
},
["base_number_of_living_lightning_allowed"] = {
	mod("ActiveLivingLightningLimit", "BASE", nil),
},
["base_number_of_skeletal_constructs_allowed"] = {
	mod("ActiveUnearthBoneConstructLimit", "BASE", nil),
},
["maximum_hatching_elementals_allowed"] = {
	mod("ActiveSkitteringStoneLimit", "BASE", nil),
},
["base_number_of_champions_of_light_allowed"] = {
	mod("ActiveSentinelOfPurityLimit", "BASE", nil),
},
["base_number_of_spectres_allowed"] = {
	mod("ActiveSpectreLimit", "BASE", nil),
},
["number_of_wolves_allowed"] = {
	mod("ActiveWolfLimit", "BASE", nil),
},
["number_of_spider_minions_allowed"] = {
	mod("ActiveSpiderLimit", "BASE", nil),
},
["skill_hyena_cackle_size"] = {
	mod("HyenaLimit", "BASE", nil),
},
["maximum_corpse_beetles_allowed"] = {
	mod("BeetleLimit", "BASE", nil),
},
["max_azmerian_swarms"] = {
	mod("AzmerianSwarmLimit", "BASE", nil),
},
["base_number_of_wardbound_minions_allowed"] = {
	mod("WardboundLimit", "BASE", nil),
},
["active_skill_minion_damage_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil) }),
},
["active_skill_minion_attack_speed_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Speed", "MORE", nil, ModFlag.Attack) }),
},
["active_skill_minion_physical_damage_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("PhysicalDamage", "MORE", nil) }),
},
["active_skill_minion_life_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Life", "MORE", nil) }),
},
["minion_maximum_life_%_to_gain_as_maximum_energy_shield"] = {
	mod("MinionModifier", "LIST", { mod = mod("EnergyShield", "BASE", nil, 0, 0, { type = "PercentStat", stat = "Life", percent = 1 } ) } ),
},
["support_minion_damage_minion_life_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Life", "MORE", nil) }),
},
["minion_life_leech_from_elemental_damage_permyriad"] = {
	mod("MinionModifier", "LIST", { mod = mod("FireDamageLeech", "BASE", nil) }),
	mod("MinionModifier", "LIST", { mod = mod("LightningDamageLeech", "BASE", nil) }),
	mod("MinionModifier", "LIST", { mod = mod("ColdDamageLeech", "BASE", nil) }),
	div = 100
},
["active_skill_minion_energy_shield_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("EnergyShield", "MORE", nil) }),
},
["active_skill_minion_movement_velocity_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("MovementSpeed", "MORE", nil) }),
},
["minions_deal_%_of_physical_damage_as_additional_chaos_damage"] = {
	mod("MinionModifier", "LIST", { mod = mod("PhysicalDamageGainAsChaos", "BASE", nil) }),
},
["maximum_life_+%_for_corpses_you_create"] = {
	mod("CorpseLife", "INC", nil),
},
["number_of_melee_skeletons_to_summon"] = {
	mod("MinionPerCastCount", "BASE", nil)
},
["number_of_archer_skeletons_to_summon"] = {
	mod("MinionPerCastCount", "BASE", nil)
},
["number_of_mage_skeletons_to_summon"] = {
	mod("MinionPerCastCount", "BASE", nil)
},
["first_X_minions_have_0_base_spirit_reservation"] = {
	mod("MinionFreeSpiritCount", "BASE", nil)
},
["minion_always_crit"] = {
	mod("MinionModifier", "LIST", { mod = mod("CritChance", "OVERRIDE", nil) }),
	value = 100,
},
["minion_skill_physical_damage_%_to_convert_to_fire"] = {
	mod("MinionModifier", "LIST", { mod = mod("SkillPhysicalDamageConvertToFire", "BASE", nil) })
},
["is_commandable_skill"] = {
	flag("Condition:CommandableSkill")
},
["support_command_skill_damage_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil, 0, 0, {type = "Condition", var = "CommandableSkill"}) }),
},
["minion_command_skill_cooldown_speed_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("CooldownRecovery", "INC", nil, 0, 0, {type = "Condition", var = "CommandableSkill"}) }),
},
["is_resummoning_minion"] = {
	flag("RevivingMinion")
},
["minion_base_resummon_time_ms"] = {
	mod("BaseReviveTime", "OVERRIDE", nil),
	div = 1000,
},
--Golem
["golem_buff_effect_+%"] = {
	mod("BuffEffect", "INC", nil, 0, 0)
},
["golem_cooldown_recovery_+%"] = {
	mod("MinionModifier", "LIST", {mod = mod("CooldownRecovery", "INC", nil)})
},
-- Slam
["warcry_grant_damage_+%_to_exerted_attacks"] = {
	mod("ExertIncrease", "INC", nil, ModFlag.Attack, 0)
},
["slam_aftershock_chance_%"] = {
	mod("AftershockChance", "BASE", nil)
},
-- Final Strike
["final_strike_is_ancestrally_boosted"] = {
	flag("Condition:AncestrallyBoosted", { type = "Condition", var = "FinalStrike" }),
	flag("MaxBoostedUptimeRatio", { type = "Condition", var = "FinalStrike"}),
},
["is_final_strike"] = {
	flag("Condition:FinalStrike"),
},
["ancestral_slam_interval_duration"] = {
	{
		mod("FistOfWarCooldown", "BASE", nil),
		div = 1000,
	},
	flag("Condition:AncestrallyBoosted"),
},
["ancestral_call_spirit_strike_interval_ms"] = {
	{
		mod("AncestralCallCooldown", "BASE", nil),
		div = 1000,
	},
	flag("Condition:AncestrallyBoosted"),
},
["double_ancestral_boost_effect"] = {
	mod("Multiplier:AncestralBoostEffect", "BASE", nil),
	value = 1,
},
-- Curse
["curse_effect_+%"] = {
	mod("CurseEffect", "INC", nil),
},
["curse_effect_+%_vs_players"] = {
	mod("CurseEffectAgainstPlayer", "INC", nil),
},
["mark_skills_curse_effect_+%"] = {
	mod("CurseEffect", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.Mark }),
},
["mark_effect_+%"] = {
	mod("CurseEffect", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.Mark }),
},
["curse_area_of_effect_+%"] = {
	mod("AreaOfEffect", "INC", nil, 0, KeywordFlag.Curse),
},
["base_curse_duration_+%"] = {
	mod("Duration", "INC", nil, 0, KeywordFlag.Curse),
},
["curse_skill_effect_duration_+%"] = {
	mod("Duration", "INC", nil, 0, KeywordFlag.Curse),
},
["curse_cast_speed_+%"] = {
	mod("Speed", "INC", nil, ModFlag.Cast),
},
["curse_delay_duration_ms"] = {
	skill("curseDelay", nil),
	div = 1000,
},
["base_curse_delay_+%"] = {
	mod("CurseDelay", "INC", nil),
},
-- Hex
["curse_maximum_doom"] = {
	mod("MaxDoom", "BASE", nil),
},
["triggered_vicious_hex_explosion"] = {
	skill("triggeredWhenHexEnds", nil, { type = "SkillType", skillType = SkillType.Triggerable }, { type = "SkillType", skillType = SkillType.Spell }),
	-- Impending Doom's Doom Blast (CalcTriggers.lua, supportTrigger)
	skill("supportTriggerChance", nil),
	skill("supportTriggerOnCurseExpiry", nil),
	value = 100,
},
-- Aura
["non_curse_aura_effect_+%"] = {
	mod("AuraEffect", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.AppliesCurse, neg = true }),
},
["base_mana_reservation_+%"] = {
	mod("ManaReserved", "INC", nil)
},
["base_life_reservation_+%"] = {
	mod("LifeReserved", "INC", nil)
},
["base_reservation_+%"] = {
	mod("Reserved", "INC", nil)
},
["base_mana_reservation_efficiency_+%"] = {
	mod("ManaReservationEfficiency", "INC", nil)
},
["base_life_reservation_efficiency_+%"] = {
	mod("LifeReservationEfficiency", "INC", nil)
},
["base_reservation_efficiency_+%"] = {
	mod("ReservationEfficiency", "INC", nil)
},
["base_spirit_reservation_efficiency_+%"] = {
	mod("SpiritReservationEfficiency", "INC", nil)
},
-- Brand
["sigil_attached_target_damage_+%_final"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "MultiplierThreshold", var = "BrandsAttachedToEnemy", threshold = 1 }),
},
["base_number_of_sigils_allowed_per_target"] = {
	mod("BrandsAttachedLimit", "BASE", nil)
},
["active_skill_brands_allowed_on_enemy_+"] = {
	mod("BrandsAttachedLimit", "BASE", nil)
},
["base_sigil_repeat_frequency_ms"] = {
	skill("repeatFrequency", nil),
	div = 1000,
},
["sigil_repeat_frequency_+%"] = {
	mod("BrandActivationFrequency", "INC", nil)
},
["additive_cast_speed_modifiers_apply_to_sigil_repeat_frequency"] = {
},
["brand_atttached_duration_is_infinite"] = {
	flag("UnlimitedBrandDuration"),
},
["brand_cannot_be_recalled"] = {
	flag("Condition:CannotRecallBrand"),
},
-- Banner
["banner_aura_magnitude_+%_final_per_resource"] = {
	mod("AuraEffect", "MORE", nil, 0, 0, { type = "Multiplier", var = "BannerValour" }, { type = "Condition", var = "BannerPlanted" }),
},

-- Crossbow
["reload_speed_+%"] = {
	mod("ReloadSpeed", "INC", nil),
},
["base_number_of_crossbow_bolts"] = {
	mod("CrossbowBoltCount", "BASE", nil)
},
["projectiles_crossbow_barrage"] = {
	flag("SequentialProjectiles"),
},
["projectiles_barrage"] = {
	flag("SequentialProjectiles"),
},
["crossbow_barrage_attack_time_ratio_%"] = {
	mod("BarrageAttackTimePenalty", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.CrossbowSkill}), -- actual handling of effect is done in CalcOffence because we need "ProjectileCount" - 1
},
["active_skill_reload_speed_+%_final"] = {
	mod("ReloadSpeed", "MORE", nil),
},
-- Grenade
["grenade_skill_%_chance_to_explode_twice"] = {
	mod("GrenadeActivateTwice", "BASE", nil),
},
["support_grenade_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
-- Ice Crystal
["frost_wall_maximum_life"] = {
	mod("IceCrystalLifeBase", "BASE", nil),
},
["ice_crystal_maximum_life_+%"] = {
	mod("IceCrystalLife", "INC", nil),
},
-- Parry
["base_skill_applies_parry"] = {
	{
		mod("DamageTaken", "MORE", 50, ModFlag.Attack, 0, { type = "GlobalEffect", effectType = "Debuff", effectName = "Parry Debuff", effectCond = "ParryActive" }, { type = "Condition", var = "Effective" }),
		value = 50,
	},
	{
		skill("parryDebuffBaseMagnitude", 50),
		value = 50,
	},
	{
		flag("CanParry"),
		value = true,
	},
},
["base_parry_buff_damage_taken_+%_final_to_apply"] = {
	mod("DamageTaken", "MORE", nil, ModFlag.Attack, 0, { type = "GlobalEffect", effectType = "Debuff", effectName = "Parry Debuff", effectCond = "ParryActive" }, { type = "Condition", var = "Effective" }),
	skill("parryDebuffBaseMagnitude", nil),
	flag("CanParry"),
},
["base_parry_duration_ms"] = {
	skill("parryDebuffDuration", nil),
	div = 1000,
	},
["base_cannot_apply_parried"] = {
	flag("CannotParry"),
},
-- Disengage and Frenzied Riposte: a fixed Frenzy Charge yield per hit that consumes the Parried Debuff (CalcPerform approxCharges)
["consume_parry_debuff_on_hit_to_gain_X_frenzy_charges"] = {
	mod("FrenzyChargesPerHit", "BASE", nil, 0, 0, { type = "Condition", var = "ParryActive" }),
},
-- Other
["triggered_skill_damage_+%"] = {
	mod("Damage", "INC", nil),
},
["channelled_skill_damage_+%"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.Channel }),
},
["channel_end_duration_as_%_of_attack_time"] = {
	skill("channelPercentOfAttackTime", nil),
	div = 100,
},
["snipe_triggered_skill_ailment_damage_+%_final_per_stage"] = {
	mod("snipeAilmentMulti", "BASE", nil),
},
["snipe_triggered_skill_hit_damage_+%_final_per_stage"] = {
	mod("snipeHitMulti", "BASE", nil),
},
["snipe_triggered_skill_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["damage_+%_if_you_have_consumed_a_corpse_recently"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Condition", var = "ConsumedCorpseRecently" }),
},
["withered_on_hit_chance_%"] = {
	flag("Condition:CanWither"),
},
["apply_x_wither_on_hit"] = {
	flag("Condition:CanWither"),
},
["minions_have_%_chance_to_inflict_wither_on_hit"] = {
	mod("MinionModifier", "LIST", { mod = flag("Condition:CanWither") }),
},
["withered_on_hit_for_2_seconds_%_chance"] = {
	flag("Condition:CanWither"),
},
["withered_on_chaos_damage_hit_chance_%"] = {
	flag("Condition:CanWither"),
},
["withered_on_hit_chance_%_for_every_100%_target_ailment_threshold_dealt_as_chaos_damage"] = {
	flag("Condition:CanWither"),
},
["wither_on_hit_chance_rollovercapped"] = {
	flag("Condition:CanWither"),
},
["discharge_damage_+%_if_3_charge_types_removed"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "Multiplier", var = "RemovableEnduranceCharge", limit = 1 }, { type = "Multiplier", var = "RemovableFrenzyCharge", limit = 1 }, { type = "Multiplier", var = "RemovablePowerCharge", limit = 1 }),
},
["support_added_cooldown_count_if_not_instant"] = {
	mod("AdditionalCooldownUses", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Instant, neg = true })
},
["base_added_cooldown_count"] = {
	mod("AdditionalCooldownUses", "BASE", nil)
},
["base_limit_+"] = {
	mod("AdditionalCooldownUses", "BASE", nil),
},
["support_storm_skill_limit_+"] = {
	mod("AdditionalCooldownUses", "BASE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Storm }),
},
["support_double_number_of_cooldown_uses"] = {
	-- Second Wind gem text: "giving them extra uses"; cooldown skills have a single use, so double = +1
	mod("AdditionalCooldownUses", "BASE", nil),
},
["kill_enemy_on_hit_if_under_10%_life"] = {
	flag("CanCull"), -- none of the skills with this stat say anything about a 10% threshold
},
["spells_have_culling_strike"] = {
	flag("CanCull"), -- none of the skills with this stat say anything about a 10% threshold
},
["spell_cast_time_added_to_cooldown_if_triggered"] = {
	flag("SpellCastTimeAddedToCooldownIfTriggered"),
},
["gain_x_rage_on_attack_hit"] = {
	flag("Condition:CanGainRage", { type = "GlobalEffect", effectType = "Buff", effectName = "Rage" } ),
},
["gain_x_rage_on_melee_hit"] = {
	flag("Condition:CanGainRage", { type = "GlobalEffect", effectType = "Buff", effectName = "Rage" } ),
	mod("MinionModifier", "LIST", { mod = flag("Condition:CanGainRage") }),
},
["gain_x%_of_maximum_rage_on_melee_hit"] = {
	flag("Condition:CanGainRage", { type = "GlobalEffect", effectType = "Buff", effectName = "Rage" } ),
},
["warcry_grant_X_rage_per_5_power"] = {
	flag("Condition:CanGainRage", { type = "GlobalEffect", effectType = "Buff", effectName = "Rage" } ),
},
["warcry_count_power_from_enemies"] = {
	flag("UsesWarcryPower", { type = "GlobalEffect", effectType = "Warcry" })
},
["chance_to_gain_1_more_charge_%"] = {
	mod("AdditionalChargeChance", "BASE", nil)
},
-- Charge Profusion II's random variant and Perpetual Charge's skip-consume chance. Skill-sourced:
-- the charge approximation reads these from the skill's list (its parent carries the player modDB,
-- so one read counts each term once - see approxCharges' bonusDB).
["chance_to_gain_1_more_random_charge_%"] = {
	mod("AdditionalChargeChance", "BASE", nil),
},
["charge_skip_consume_chance_%"] = {
	mod("ChargeNotRemovedChance", "BASE", nil),
},
-- Periodic charge spends (D-014 inc 18.5, expose-only): the interval in ms between automatic charge
-- removals while the skill is active. The steady drain rate is exposed by the CalcPerform approx
-- block; integration into the charge-economy average is branch B (not built).
["consume_frenzy_power_and_endurance_charge_every_x_ms"] = {
	mod("ChargeRegulationSpendInterval", "BASE", nil),
},
["electric_spit_empowered_channel_consume_power_charge_per_X_ms"] = {
	mod("EmpoweredChannelPowerSpendInterval", "BASE", nil),
},
["apply_X_armour_break_on_hit"] = {
	flag("Condition:CanArmourBreak", { type = "GlobalEffect", effectType = "Buff", effectName = "ArmourBreak" }),
	mod("ArmourBreakPerHit", "BASE", nil),
},
["apply_X_incision_on_hit"] = {
	flag("Condition:CanInflictIncision", { type = "GlobalEffect", effectType = "Buff", effectName = "Incision" }),
},
["%_chance_to_apply_hounded_by_wisps_on_hit"] = {
	flag("Condition:CanInflictFaerieFire", { type = "GlobalEffect", effectType = "Buff", effectName = "FaerieFire" }),
},
["armour_break_physical_damage_%_dealt_as_armour_break"] = {
	flag("Condition:CanArmourBreak", { type = "GlobalEffect", effectType = "Buff", effectName = "ArmourBreak" }),
},
-- 1.0 Corrupted Blood (Corrupting Cry): a flat AMOUNT added to each target (not a DoT); CalcOffence reads these three into the
-- informational output CorruptedBloodApplied (Monster Power, Unique -50% final, 50% enemy Life cap), never into DPS (D-079h)
["skill_corrupted_blood_amount_to_apply"] = {
	skill("CorruptedBloodAmount", nil),
},
["corrupted_blood_is_multiplied_by_monster_power"] = {
	skill("CorruptedBloodMultipliedByPower", true),
},
["support_corrupting_cry_corrupted_blood_inflicted_on_uniques_+%_final"] = {
	skill("CorruptedBloodUniqueMore", nil),
},
-- Armour Break supports: a chance per hit to gain an Endurance Charge when the hit Fully Breaks Armour
-- (CalcPerform approxCharges reads it from the skill's merged view under the enemy ArmourFullyBroken condition)
["surpassing_chance_%_to_gain_endurance_charge_per_monster_power_on_full_armour_break"] = { -- 1.0 stat: X% per Monster Power (CalcPerform approxCharges)
	mod("EnduranceChargeOnArmourBreakChance", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "ArmourFullyBroken" }),
},
-- Enduring Impact supports: a chance per Heavy Stun caused by the skill's own hits to gain an Endurance Charge
-- (CalcPerform approxCharges reads it from the skill's merged view; the stun rate is the proportional share of
-- hits that close the stun threshold). The stat's "non-unique enemy" qualifier has no enemy-type condition yet:
-- the approximation assumes a normal enemy.
-- Enduring Impact: grants Endurance Charges on Heavy Stun against NON-UNIQUE enemies — the stat's own qualifier,
-- gated by the Unique flag the configuration declares (boss/pinnacle/uber set it; rare and normal/magic pass).
["surpassing_chance_x%_to_gain_endurance_charge_per_monster_power_on_heavy_stun"] = { -- 1.0 stat: X% per Monster Power, any enemy (the non-unique qualifier and the flat unique count are gone)
	mod("EnduranceChargeOnHeavyStunChancePerPower", "BASE", nil),
},
-- Enduring Impact I/II: gain X (flat count, not a chance) Endurance Charges per Heavy Stun caused on UNIQUE
-- enemies — the unique-enemy counterpart of the non-unique chance channel above. The stat name hard-codes
-- Endurance, so the channel is endurance-only (CalcPerform approxCharges gates the read on the Endurance kind);
-- the enemy condition is the mirror of the non-unique channel's: active only when the configuration declares a
-- Unique enemy (boss/pinnacle/uber). Ponytail: every stun is assumed to land on the declared enemy type — the
-- two channels are mutually exclusive through the condition, so a mixed encounter shares have no model; the
-- non-unique channel makes the same assumption in reverse. Upgrade path = a mixed enemy-type stun distribution.
["gain_x_endurance_charges_on_heavy_stunning_unique_enemy"] = {
	mod("EnduranceChargeOnHeavyStunUniqueCount", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Unique" }),
},
-- Wing Blast (Wyvern shapeshift): a chance to gain a Power Charge when the skill stuns an enemy Primed for
-- Heavy Stun (CalcPerform approxCharges reads it from the skill's merged view). PoE2's stun system is Heavy Stun
-- buildup, so the stat rides the same rates.stuns channel as Enduring Impact; the stat name's "on stun" is the
-- game's Heavy Stun. Unlike Enduring Impact's stat it carries no "non-unique enemy" qualifier, so it has no
-- enemy-type condition.
-- ponytail: Wing Blast's own hits build no stun — the gem's -100% "hit damage stun multiplier" constant maps to
-- EnemyHeavyStunBuildup MORE (SkillStatMap, above) and zeroes the buildup share, so rates.stuns is 0 for a
-- Wing Blast build and this term is structurally zero; in game the charge comes from stunning an enemy Primed
-- for Heavy Stun, which the engine does not model. Upgrade path = the primed-enemy event model (D-014 event loop).
["wing_blast_chance_to_gain_power_charge_on_stun_%"] = {
	mod("PowerChargeOnHeavyStunChance", "BASE", nil),
},
-- Magma Barrier's Ignores the Shield: a flag stat — an Endurance Charge on every Block (the gem carries no %
-- variant). A valueless stat carries statValue 1, so the group mult turns it into the 100 = every-block-event
-- channel value (mergeStatSet computes statValue x map.mult for named mods); the "N% chance to gain an
-- Endurance Charge when you Block" unique affixes (ModParser) feed the same channel with their own %. (CalcPerform
-- approxCharges reads it off the block rate: configured enemy hits on you x block chance.)
["igneous_shield_gain_endurance_charge_on_block"] = {
	mod("EnduranceChargeOnBlockChance", "BASE", nil),
	mult = 100,
},
-- Ailith's Chimes lineage support: a chance per Combo stack expended when the supported skill expends Combo
-- to gain a Power Charge (CalcPerform approxCharges reads kind.."ChargeOnComboSpentChance" from the skill's
-- merged view off the use rate x the Combo stacks expended per use).
["chance_%_to_gain_a_power_charge_per_combo_spent"] = { -- 1.0 name
	mod("PowerChargeOnComboSpentChance", "BASE", nil),
},
-- Perfected Endurance support: a chance to gain an Endurance Charge when the supported skill hits an enemy
-- with Perfect Timing (CalcPerform approxCharges reads kind.."ChargeOnPerfectTimingHitChance" from the skill's
-- merged view off the hit rate x the perfect-timing-hit share).
["chance_to_gain_endurance_charge_on_perfect_timing_hit_%"] = {
	mod("EnduranceChargeOnPerfectTimingHitChance", "BASE", nil),
},
-- Cull the Weak / Killing Palm: a fixed yield of Frenzy / Power Charges per enemy killed, scaled by enemy rarity
-- (CalcPerform approxCharges reads kind.."ChargesPerKill" from the skill's merged view off the kill rate). The
-- tiers are exclusive through the rarity conditions the configuration declares: Unique alone (a boss),
-- RareOrUnique without Unique (rare), or neither (normal and magic — a Magic enemy sets no RareOrUnique/Unique flag).
["skill_grant_X_frenzy_charges_against_normal_and_magic_monsters"] = {
	mod("FrenzyChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "RareOrUnique", neg = true }, { type = "ActorCondition", actor = "enemy", var = "Unique", neg = true }),
},
["skill_grant_X_frenzy_charges_against_rare_monsters"] = {
	mod("FrenzyChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "RareOrUnique" }, { type = "ActorCondition", actor = "enemy", var = "Unique", neg = true }),
},
["skill_grant_X_frenzy_charges_against_unique_monsters"] = {
	mod("FrenzyChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Unique" }),
},
["skill_grant_X_power_charges_against_normal_and_magic_monsters"] = {
	mod("PowerChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "RareOrUnique", neg = true }, { type = "ActorCondition", actor = "enemy", var = "Unique", neg = true }),
},
["skill_grant_X_power_charges_against_rare_monsters"] = {
	mod("PowerChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "RareOrUnique" }, { type = "ActorCondition", actor = "enemy", var = "Unique", neg = true }),
},
["skill_grant_X_power_charges_against_unique_monsters"] = {
	mod("PowerChargesPerKill", "BASE", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "Unique" }),
},
["chaos_damage_%_dealt_as_armour_break"] = {
	flag("Condition:CanArmourBreak", { type = "GlobalEffect", effectType = "Buff", effectName = "ArmourBreak" }),
},
["crushed_target_%_physical_damage_taken_as_armour_break"] = {
	flag("Condition:CanArmourBreak", { type = "GlobalEffect", effectType = "Buff", effectName = "ArmourBreak" }, { type = "ActorCondition", actor = "enemy", var = "Crushed" }),
},
["armour_break_fire_damage_%_dealt_as_armour_break"] = {
	flag("Condition:CanArmourBreak", { type = "GlobalEffect", effectType = "Buff", effectName = "ArmourBreak" }),
},
--
-- Spectre or Minion-specific stats
--
["skeletal_graft_buff_effect_magnitude"] = {
	mod("UmbralWellBuffValue", "BASE", nil),
},
["physical_damage_reduction_rating_+%"] = {
	mod("Armour", "INC", nil),
},
["base_cannot_be_damaged"] = {
	mod("Condition:CannotBeDamaged", "FLAG", nil)
},
["minions_cannot_be_damaged"] = {
	mod("MinionModifier", "LIST", { mod = mod("DamageTaken", "MORE", nil) }),
	value = -100,
},
["minions_deal_no_damage"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil) }),
	value = -100,
},
["minion_damage_taken_+%"] = {
	mod("MinionModifier", "LIST", { mod = mod("DamageTaken", "INC", nil) }),
},
["base_cannot_be_stunned"] = {
	flag("StunImmune"),
},
["cannot_be_knocked_back"] = {
	flag("KnockbackImmune"),
},
["immune_to_curses"] = {
	flag("CurseImmune"),
},
["base_cannot_be_frozen"] = {
	flag("FreezeImmune"),
},
["base_chaos_damage_does_not_damage_energy_shield_extra_hard"] = {
	flag("ChaosNotDoubleESDamage"),
},
["cannot_recharge_energy_shield"] = {
	flag("NoEnergyShieldRecharge"),
},
["is_hidden_monster"] = {
	flag("HiddenMonster"),
},
["set_base_maximum_life_is_one"] = {
	mod("Life", "OVERRIDE", nil),
},
["base_maximum_life_is_one"] = {
	mod("Life", "OVERRIDE", nil),
},
["set_max_frenzy_charges"] = {
	mod("FrenzyChargesMax", "OVERRIDE", nil),
},
["set_max_endurance_charges"] = {
	mod("EnduranceChargesMax", "OVERRIDE", nil),
},
["set_max_power_charges"] = {
	mod("PowerChargesMax", "OVERRIDE", nil),
},
["chance_%_to_double_effect_of_removing_charges"] = {
	mod("Multiplier:ConsumedEnduranceChargeEffect", "BASE", nil),
	mod("Multiplier:ConsumedFrenzyChargeEffect", "BASE", nil),
	mod("Multiplier:ConsumedPowerChargeEffect", "BASE", nil),
},
["cannot_consume_power_frenzy_endurance_charges"] = {
	flag("Condition:CannotConsumeCharges"),
},
["cannot_consume_infusions"] = {
	flag("Condition:CannotConsumeInfusion"),
},
-- fork: Infusion Inhibitor (the generated statMap has none): more Damage while you have an Infusion of any type
["support_infusion_inhibitor_damage_+%_final_if_you_have_infusion"] = {
	mod("Damage", "MORE", nil, 0, 0, { type = "MultiplierThreshold", varList = { "FireInfusion", "ColdInfusion", "LightningInfusion" }, threshold = 1 }),
},
["set_base_heavy_stun_duration_ms"] = {
	mod("StunDuration", "OVERRIDE", nil),
	div = 1000,
},
["stun_duration_on_self_+%"] = {
	mod("StunDuration", "INC", nil),
},
["set_base_cannot_be_damaged"] = {
	mod("DamageTaken", "MORE", nil),
	value = -100,
},
["set_base_damage_taken_+%"] = {
	mod("DamageTaken", "INC", nil),
},
--
-- Gem Levels / quality
--
--Fire
["supported_fire_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Fire" }),
},
--Cold
["supported_cold_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Cold" }),
},
--Lightning
["supported_lightning_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Lightning" }),
},
--Chaos
["supported_chaos_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Chaos" }),
},
--Physical
["supported_physical_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Physical" }),
},
--Active
["supported_active_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }),
},
["supported_active_skill_gem_quality_%"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "quality", value = nil }),
},
--Aura
["supported_aura_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Aura" }),
},
--Curse
["supported_curse_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Curse" }),
},
--Strike
["supported_strike_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Strike" }),
},
--Elemental
["supported_elemental_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTagList = { "Lightning", "Cold", "Fire" } }),
},
--Minion
["supported_minion_skill_gem_level_+"] = {
	mod("SupportedGemProperty", "LIST", { keyword = "grants_active_skill", key = "level", value = nil }, 0, 0, { type = "GemTag", gemTag = "Minion" }),
},
-- Remnant stats
["remnants_affect_allies_in_presence_instead"] = {
	flag("RemnantsAffectAllies"),
},
["sanguine_revelry_rage_gain_per_pickup"] = {
	flag("Condition:CanGainRage", { type = "GlobalEffect", effectType = "Buff", remnant = true }),
},
["remnant_effect_+%"] = {
	mod("RemnantEffect", "INC", nil),
},
["life_remnants_gain_per_globe"] = {
	mod("LifeGainPerRemnant", "BASE", nil),
},
["mana_remnants_mana_gain_per_globe"] = {
	mod("ManaGainPerRemnant", "BASE", nil),
},
["ward_remnants_gain_per_globe"] = {
	mod("WardGainPerRemnant", "BASE", nil),
},
-- Remnant orb spawn events (D-014 entity-lifecycle foundation, recovery side): Remnants of Kalguur
-- spawns Runic Ward Remnants on kill / stun, Life Remnants on kill / hit, Mana Remnants on kill / crit
-- vs an elementally-ailed enemy; the orb-recovery term in CalcPerform (doActorMisc) reads
-- these channels x the event rates (approxRates) x the configured pickup share. A cooldown stat caps
-- its spawn rate (min(rate, 1/cooldown)); base_remnant_duration_ms is the entity timer behind the
-- pickup-share approximation.
["ward_remnants_chance_to_spawn_orb_on_killing_enemy_%"] = {
	mod("WardRemnantSpawnOnKillChance", "BASE", nil),
},
["ward_remnants_chance_to_spawn_remnant_on_stun_%"] = {
	mod("WardRemnantSpawnOnStunChance", "BASE", nil),
},
["ward_remnants_spawn_remnant_on_stun_cooldown_ms"] = {
	mod("WardRemnantSpawnOnStunCooldown", "BASE", nil),
},
-- fork: 1.0 renamed the Kalguur on-stun spawn to on-immobilise; the engine models only the Heavy Stun source
-- of Immobilise (ponytail: freeze/pin/electrocute add more events; upgrade path = an immobilise-rate in approxRates).
["ward_remnants_chance_to_spawn_remnant_on_immobilise_%"] = {
	mod("WardRemnantSpawnOnStunChance", "BASE", nil),
},
["ward_remnants_spawn_remnant_on_immobilise_cooldown_ms"] = {
	mod("WardRemnantSpawnOnStunCooldown", "BASE", nil),
},
["life_remnants_chance_to_spawn_orb_on_killing_enemy_%"] = {
	mod("LifeRemnantSpawnOnKillChance", "BASE", nil),
},
["life_remnants_spawn_remnant_on_hit_vs_enemy_every_X_ms"] = {
	mod("LifeRemnantSpawnOnHitCooldown", "BASE", nil),
},
["mana_remnants_chance_to_spawn_orb_on_killing_enemy_with_elemental_ailment_%"] = {
	mod("ManaRemnantSpawnOnKillChance", "BASE", nil),
},
["mana_remnants_spawn_remnant_on_crit_vs_elemental_ailment_enemy_every_X_ms"] = {
	mod("ManaRemnantSpawnOnCritCooldown", "BASE", nil),
},
-- D-014 inc 18.7: Fleeting/Harmonic Remnants grant a chance to create an additional remnant; the
-- remnant orb-recovery term in CalcPerform multiplies the expected spawn count by (1 + this / 100).
["chance_%_to_create_additional_remnant"] = {
	mod("AdditionalRemnantChance", "BASE", nil),
},
["breach_flame_life_leech_%"] = {
	mod("BreachFlameLifeLeech", "BASE", nil),
},
["breach_flame_mana_leech_%"] = {
	mod("BreachFlameManaLeech", "BASE", nil),
},
["breach_flame_chaos_addition_%"] = {
	mod("BreachFlameChaosGain", "BASE", nil),
},
-- Support gem multipliers
["support_echoing_cry_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_echoing_cry_area_of_effect_+%_final"] = {
	mod("AreaOfEffect", "MORE", nil),
},
["support_combo_finisher_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_long_fuse_detonation_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
-- G4-2: "Supported Skills deal N% more/less Damage" (1.0 supports sharing the plain Damage MORE shape)
["support_ancestral_call_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_meginord_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_clustertrap_damage_+%_final"] = {
	mod("Damage", "MORE", nil),
},
["support_chain_reaction_damage_+%_final"] = {
	-- "Supported Skills deal N% less Trap Damage"
	mod("Damage", "MORE", nil, 0, KeywordFlag.Trap),
},
-- Covenant of Beidat / Ghorr buffs: "Covenant Buff grants N% more Spell Damage / Damage over Time"
["skill_buff_grants_spell_damage_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Spell, 0, { type = "GlobalEffect", effectType = "Buff" }),
},
["skill_buff_grants_damage_over_time_+%_final"] = {
	mod("Damage", "MORE", nil, ModFlag.Dot, 0, { type = "GlobalEffect", effectType = "Buff" }),
},
["support_increased_armour_break_armour_break_amount_+%_final"] = {
	mod("ArmourBreakPerHit", "MORE", nil),
},
["active_skill_impale_magnitude_+%_final"] = {
	mod("ImpaleEffect", "MORE", nil),
},
["attacks_chance_to_blind_on_hit_%"] = {
	mod("BlindChance", "BASE", nil, ModFlag.Attack),
},
["base_chance_to_daze_%"] = {
	mod("DazeChance", "BASE", nil),
},
-- Elemental Infusion (CalcPerform doInfusions): Siphon Elements' remnant chances, and the infusions a skill consumes
["infusion_remnants_%_chance_to_spawn_fire_infusion_on_igniting_an_enemy"] = {
	mod("FireInfusionRemnantChance", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", unscalable = true }),
},
["infusion_remnants_%_chance_to_spawn_cold_infusion_on_freezing_an_enemy"] = {
	mod("ColdInfusionRemnantChance", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", unscalable = true }),
},
["infusion_remnants_%_chance_to_spawn_lightning_infusion_on_shocking_an_enemy"] = {
	mod("LightningInfusionRemnantChance", "BASE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff", unscalable = true }),
},
["active_skill_consumes_a_fire_infusion"] = {
	flag("ConsumesFireInfusion"),
},
["active_skill_consumes_a_cold_infusion"] = {
	flag("ConsumesColdInfusion"),
},
["active_skill_consumes_a_lightning_infusion"] = {
	flag("ConsumesLightningInfusion"),
},
["chance_to_not_consume_infusion_%"] = {
	mod("InfusionNotConsumedChance", "BASE", nil),
},
-- Arbiter's Ignition: an Elemental Archon source on the supported skill, gained on Ignite (CalcPerform doActorMisc, approximations)
["gain_archon_elemental_when_you_ignite_enemy_chance_%"] = {
	{ mod("ArchonSource", "LIST", "ArchonElemental"), value = "ArchonElemental" },
	mod("ArchonOnIgniteChance", "BASE", nil),
},
-- Skills from items and the tree that trigger a damage skill on an interval or an event of the build, calculated only with Use approximations
-- on (CalcTriggers.lua, intervalTrigger). The parent skill's numbers go to its skillData, the triggered skill carries the marker
-- (supportTriggerChance as for the supports' skills, and its own key). A mapped list gets one value, so the markers share the value 100.
["walking_calamity_spawn_meteor_every_ms"] = {
	skill("walkingCalamityIntervalMs", nil),
},
["walking_calamity_large_meteor_every"] = {
	skill("walkingCalamityLargeEvery", nil),
},
["walking_calamity_meteor_frequency_+%_per_enemy_in_walking_calamity_radius"] = {
	skill("walkingCalamityPerEnemy", nil),
},
["walking_calamity_meteor_frequency_+%_cap"] = {
	skill("walkingCalamityCap", nil),
},
["walking_calamity_ignore_first_x_enemies_for_frequency_increase"] = {
	skill("walkingCalamityIgnoreFirst", nil),
},
-- Mist Raven's Mad Flight: the flock Hits every this many ms while an enemy stands between the mirrors (CalcOffence.lua, Hits per use)
["tangmazu_mad_flight_damage_tick_delay_ms"] = {
	skill("madFlightTickMs", nil),
},
["triggered_by_walking_calamity"] = {
	skill("supportTriggerChance", nil),
	skill("intervalStarfall", nil),
	value = 100,
},
-- Shadow companions (D-016 increment 1, docs/phase-decisions.md): the trigger-frequency event loop scores the
-- orphaned trigger skills of the Shadow gems off these markers (CalcSetup adds the companion, CalcOffence rates it)
-- Viper Strike: "Ambushing an enemy Empowers your next 3 Melee Attacks to Trigger Virulent Burst on Hit" (X = 3)
["viper_strike_on_first_hit_from_stealth_empower_the_next_X_melee_attacks_to_trigger_poison_nova"] = {
	skill("viperStrikeEmpowerNovaHits", nil),
},
-- The only shade-creation marker in the data (the GGG type CreatesShades has no enum slot, D-017)
["skill_shade_base_maximum_life"] = {
	skill("shadeBaseMaximumLife", nil),
},
-- Volatile Shades support (constantStat): merges onto the socketed skill's skillData (supportTriggerChance precedent)
["trigger_volatile_shades_explosion_on_shade_death"] = {
	skill("volatileShadesExplosion", nil),
},
["active_skill_requires_X_glory"] = {
	skill("gloryRequired", nil),
},
-- Eclipse's Glory/Darkness cycle (D-030, calcs.eclipseUptime in CalcTriggers.lua): Glory accrues from
-- Darkness gained; casting Eclipse spends the Glory cost and while active it drains the Darkness pool
-- (grace, then an escalating drain) until it runs out.
["active_skill_generates_%_of_darkness_gained_as_glory"] = {
	skill("gloryPerDarknessGained", nil),
},
["eclipse_duration_until_darkness_drain_starts_ms"] = {
	skill("eclipseDrainDelay", nil),
	div = 1000,
},
["eclipse_base_darkness_drain_per_minute"] = {
	skill("eclipseDarknessDrainPerMinute", nil),
	div = 60,
},
["eclipse_darkness_drain_+%"] = {
	skill("eclipseDarknessDrainIncrease", nil),
},
["eclipse_darkness_drain_update_delay_ms"] = {
	skill("eclipseDrainUpdateDelay", nil),
	div = 1000,
},
-- ponytail: the stat id reads "darkness gained, +% final, from Eclipse to grant"; the engine applies it
-- as a final multiplier on the Eclipse supply (darkness per stealth entry). Exact in-game semantics
-- unverified; upgrade path = in-game check (Phase 6).
["darkness_gained_+%_final_from_eclipse_to_grant"] = {
	skill("eclipseDarknessGainFinal", nil),
},
-- Conceal support: "Gain 10 Darkness when you enter Stealth with Supported Skills" — the Darkness supply
-- for the Eclipse cycle. The support constantStat lands on the supported (GrantsStealth) skill's skillData
-- (the Volatile Shades precedent); eclipseUptime reads it off any skill in the build carrying the key.
["support_enter_shadow_gain_darkness_on_entering_stealth"] = {
	skill("darknessPerStealthEntry", nil),
},
["active_skill_generates_mp_%_glory_per_elemental_hit"] = {
	skill("gloryPerElementalHit", nil),
},
["active_skill_generates_mp_%_glory_per_chaos_hit"] = {
	skill("gloryPerChaosHit", nil),
},
["active_skill_generates_mp_%_glory_per_freeze"] = {
	skill("gloryPerFreeze", nil),
},
["active_skill_generates_mp_%_glory_per_ignite"] = {
	skill("gloryPerIgnite", nil),
},
["active_skill_hundred_times_generates_glory_per_ignite"] = {
	skill("gloryPerIgnite", nil),
},
["active_skill_hundred_times_generates_glory_per_shock"] = {
	skill("gloryPerShock", nil),
},
-- HammerOfTheGods: Glory per Heavy Stun. The rate is the declared-event approximation of spearOfSolarisGlory
-- (stun-buildup share); un-wired 2026-12-04 for a missing HeavyStunChance output, re-wired 2026-12-08 off
-- HeavyStunBuildupAvg (the Enduring Impact pattern, CalcPerform approxRates).
["active_skill_generates_mp_%_glory_per_heavy_stun"] = {
	skill("gloryPerHeavyStun", nil),
},
-- Skyfall / Zerphi's Infamy: "Generates X% of Runic Ward / Life spent as Glory for this Skill" — the cost-rate
-- conversions, consumed by calcs.resourceSpentGlory (CalcTriggers.lua) off output.WardPerSecondCost /
-- output.LifePerSecondCost. Life spends come from mana-cost-to-life-cost conversion (tree/jewel/rune mods).
["active_skill_generates_%_of_ward_spent_as_glory"] = {
	skill("gloryPerWardSpent", nil),
},
["active_skill_generates_%_of_life_spent_as_glory"] = {
	skill("gloryPerLifeSpent", nil),
},
["unleash_the_elements_base_trigger_frequency_ms"] = {
	skill("unleashIntervalMs", nil),
},
["unleash_the_elements_trigger_frequency_+%"] = {
	mod("UnleashFrequency", "INC", nil),
},
-- Hits per cast of the triggered skills: Hailstorm's bolts, Crash Lightning's pulses (CalcTriggers.lua, intervalTrigger: a DPS multiplier)
["unleash_blizzard_number_of_bolts"] = {
	skill("unleashHitsPerCast", nil),
},
["unleash_static_field_number_of_pluses"] = {
	skill("unleashHitsPerCast", nil),
},
["triggered_by_unleash_the_elements"] = {
	skill("supportTriggerChance", nil),
	skill("intervalUnleash", nil),
	value = 100,
},
-- (the tornado's own stat: "secondary_skill_triggered_by_primary_skill_of_gem" is shared by other skills. Archon of Chayula's own
-- "archon_of_chayula_spawn_chaos_tornado_interval_ms" is not mapped: CalcPerform applies every mapped "archon_of_chayula_" stat of that skill
-- as the Archon Buff's own stat, so CalcTriggers.lua reads that one from the skill's data)
["archon_of_chayula_tornado_attack_interval_ms"] = {
	skill("supportTriggerChance", nil),
	skill("intervalChayula", nil),
	value = 100,
},
-- Midnight Zenith (Eventide Petals): the skill itself creates the Ice Crystals, so the skill is the triggered one
["midnight_star_gain_x_ice_seeds_when_you_critically_hit_a_rare_or_unique_enemy"] = {
	skill("midnightSeedsOnRareCrit", nil),
},
["midnight_star_attempt_to_consume_x_ice_seeds_to_create_an_ice_crystal_each_time_you_gain_ice_seeds"] = {
	skill("midnightSeedsPerAttempt", nil),
},
["unique_nattblom_crystals_per_trigger"] = {
	skill("midnightCrystalsPerAttempt", nil),
},
["midnight_star_max_ice_crystals"] = {
	skill("midnightMaxCrystals", nil),
},
["midnight_star_gain_ice_seeds_equal_to_enemy_power_on_kill_with_critical_hit"] = {
	skill("supportTriggerChance", nil),
	skill("intervalMidnight", nil),
	value = 100,
},
-- Inevitable Agony: the debuff records this share of the Hits the enemy takes and deals it when it ends. With Use approximations on, a
-- MORE multiplier of that share x the share of the debuff's duration the enemy survives (Multiplier:ApproxDebuffSurvival, in percent,
-- so the mapped value is per 1%: div 100). Hits only (the multiplier is on the enemy, evaluated in the player's approximations state)
["curse_pain_synchronisation_base_recorded_damage_%_to_apply"] = {
	mod("DamageTaken", "MORE", nil, ModFlag.Hit, 0, { type = "GlobalEffect", effectType = "Debuff" }, { type = "ActorCondition", actor = "player", var = "UseApproximations" }, { type = "Multiplier", var = "ApproxDebuffSurvival", actor = "player" }),
	div = 100,
},
-- Unbound Avatar (Invoker node): the Buff's stats apply while Unbound ("Are you Unbound?" in the Configuration tab, Condition:Unbound).
-- "% more Elemental Damage", "% more chance to inflict Elemental Ailments" (Ignite and Shock, which have a chance) and "% more Elemental
-- Ailment Buildup" (Freeze and Electrocute, which have buildup).
-- ponytail: how long the player is Unbound isn't modelled (it is Unbound after 100 Fury, one per Elemental Ailment inflicted, for the buff
-- duration); the option is the share of time as all or nothing. Upgrade path = an uptime like the Glory skills' (CalcTriggers.lua, gloryUptime)
["ailment_bearer_elemental_damage_+%_final"] = {
	mod("ElementalDamage", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Unbound" }),
},
["unbound_ailment_elemental_ailment_chance_+%_final"] = {
	mod("EnemyIgniteChance", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Unbound" }),
	mod("EnemyShockChance", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Unbound" }),
},
["unbound_ailment_hit_damage_elemental_immobilisation_multiplier_+%_final"] = {
	mod("EnemyFreezeBuildup", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Unbound" }),
	mod("EnemyElectrocuteBuildup", "MORE", nil, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Unbound" }),
},
-- Archon Buffs' own stats (data.archonBuffs, Archon of Chayula's from its skill), applied by CalcPerform doActorMisc
["elemental_damage_with_spell_skills_+%_final_from_archon_buff"] = {
	mod("ElementalDamage", "MORE", nil, 0, KeywordFlag.Spell),
},
["fire_damage_with_spell_skills_+%_final_from_archon_buff"] = {
	mod("FireDamage", "MORE", nil, 0, KeywordFlag.Spell),
},
["cold_damage_with_spell_skills_+%_final_from_archon_buff"] = {
	mod("ColdDamage", "MORE", nil, 0, KeywordFlag.Spell),
},
["lightning_damage_with_spell_skills_+%_final_from_archon_buff"] = {
	mod("LightningDamage", "MORE", nil, 0, KeywordFlag.Spell),
},
["archon_elemental_damage_with_spells_%_to_convert_to_fire"] = {
	mod("ColdDamageConvertToFire", "BASE", nil, 0, KeywordFlag.Spell),
	mod("LightningDamageConvertToFire", "BASE", nil, 0, KeywordFlag.Spell),
},
["archon_elemental_damage_with_spells_%_to_convert_to_cold"] = {
	mod("FireDamageConvertToCold", "BASE", nil, 0, KeywordFlag.Spell),
	mod("LightningDamageConvertToCold", "BASE", nil, 0, KeywordFlag.Spell),
},
["archon_elemental_damage_with_spells_%_to_convert_to_lightning"] = {
	mod("FireDamageConvertToLightning", "BASE", nil, 0, KeywordFlag.Spell),
	mod("ColdDamageConvertToLightning", "BASE", nil, 0, KeywordFlag.Spell),
},
["archon_spells_ignite_chance_+%_final"] = {
	mod("EnemyIgniteChance", "MORE", nil, 0, KeywordFlag.Spell),
},
["archon_spells_shock_chance_+%_final"] = {
	mod("EnemyShockChance", "MORE", nil, 0, KeywordFlag.Spell),
},
["archon_spells_hit_damage_freeze_multiplier_+%_final"] = {
	mod("EnemyFreezeBuildup", "MORE", nil, 0, KeywordFlag.Spell),
},
["archon_of_undeath_minion_damage_+%_final"] = {
	mod("MinionModifier", "LIST", { mod = mod("Damage", "MORE", nil) }),
},
["minion_command_skill_cooldown_speed_+%_final_from_archon_of_undeath"] = {
	mod("MinionModifier", "LIST", { mod = mod("CooldownRecovery", "MORE", nil, 0, 0, { type = "Condition", var = "CommandableSkill" }) }),
},
["plant_skill_damage_+%"] = {
	mod("Damage", "INC", nil, 0, 0, { type = "SkillType", skillType = SkillType.Plant }),
},
["plant_skill_effect_duration_+%_final_from_archon_of_nature"] = {
	mod("Duration", "MORE", nil, 0, 0, { type = "SkillType", skillType = SkillType.Plant }),
},
["archon_of_chayula_physical_and_chaos_damage_+%_final"] = {
	mod("PhysicalDamage", "MORE", nil),
	mod("ChaosDamage", "MORE", nil),
},
["archon_of_chayula_withered_on_hit_for_4_seconds_%_chance"] = {
	flag("Condition:CanWither"),
},
-- Skill-resource conditions. The gem declares that it spends a resource on use, so its "if <resource> is
-- consumed" lines are live whenever the gem is socketed. ponytail: PoB models neither the resource stack nor
-- its cap, so availability is assumed; upgrade path = a generation/consumption model per resource, as
-- doInfusionApprox (CalcPerform.lua) already has for Elemental Infusions.
-- Briarpatch stores a share of Physical Attack damage and casts it as a thorny-ground spell, so thorns damage
-- modifiers re-flag onto the spell instead of the attack (CalcOffence.lua, ThornsDamageApplyToSpellDamage).
["thorns_damage_modifiers_apply_to_spell_damage"] = {
	flag("ThornsDamageApplyToSpellDamage"),
},
-- Firestorm: storm damage and secondary radius while a Fire Infusion is consumed on use
["firestorm_damage_+%_final_if_consumed_fire_infusion"] = { -- 1.0 renamed the stat: a final (more) multiplier
	mod("Damage", "MORE", nil, 0, 0, { type = "Condition", var = "ConsumedFireInfusion" }),
},
["firestorm_secondary_radius_+_if_consumed_fire_infusion"] = {
	-- L11: secondary-radius bonus; AreaOfEffect BASE grew the primary storm radius instead
	mod("AreaOfEffectSecondary", "BASE", nil, 0, 0, { type = "Condition", var = "ConsumedFireInfusion" }),
},
-- Cluster Grenade: consumes Crossbow Heat on use, converting the skill's damage to Fire while it does
["consume_X_heat_on_skill_use"] = {
	flag("ConsumesHeat"),
},
["active_skill_all_damage_%_as_fire_if_heat_is_consumed"] = {
	mod("DamageGainAsFire", "BASE", nil, 0, 0, { type = "Condition", var = "ConsumedHeat" }),
},
-- Profanity: the supported skill consumes a Corpse on use and deals more Chaos Damage if it does.
-- "up to X corpses" is Profanity's own declaration that a corpse is spent, so it doubles as the condition flag;
-- and its value caps the per-corpse scaling below (Multiplier:CorpseConsumedMax, mirrors ComboStacksMax).
["skill_consume_up_to_X_corpses_on_use"] = {
	flag("ConsumesCorpse"),
	mod("Multiplier:CorpseConsumedMax", "BASE", nil),
},
["support_chaos_damage_+%_final_if_corpse_consumed_on_use"] = {
	mod("ChaosDamage", "MORE", nil, 0, 0, { type = "Condition", var = "CorpseConsumed" }),
},
-- Profanity II: +X% final Chaos Damage per Corpse consumed on use. Scales by the CorpseConsumedRecently
-- config count (the "# of Corpses Consumed Recently" setting, the same counter Offering duration uses),
-- capped by the gem's consume limit. ponytail: the count is a user-config approximation, not a per-cast
-- corpse simulation; upgrade path = a corpse generation/consumption model tracking corpses available.
["support_chaos_damage_+%_final_per_corpse_consumed_on_use"] = {
	mod("ChaosDamage", "MORE", nil, 0, 0, { type = "Multiplier", var = "CorpseConsumedRecently", limitVar = "CorpseConsumedMax" }),
},
-- Gorge Support: consuming a corpse with the supported skill grants flask charges, per corpse consumed.
-- The per-second conversion (use rate x corpse availability share) is the corpse lifecycle term in
-- CalcPerform (doActorMisc), which joins the flask Charges/s channels.
["gain_X_life_flask_charges_on_using_corpse"] = {
	mod("LifeFlaskChargesOnCorpseUse", "BASE", nil),
},
["gain_X_mana_flask_charges_on_using_corpse"] = {
	mod("ManaFlaskChargesOnCorpseUse", "BASE", nil),
},
-- fork: Find Weakness (1.0, ex-Ambush) inflicts Critical Weakness on Hit vs Full Life enemies; the upstream export carries the stat but no mapping.
-- ponytail: the stack count (5) is not consumed; ApplyCriticalWeakness is a flag channel (stacks come from the enemy config).
["apply_X_stacks_of_critical_weakness_on_hit_vs_enemies_on_full_life"] = {
	mod("ApplyCriticalWeakness", "FLAG", nil, 0, 0, { type = "ActorCondition", actor = "enemy", var = "FullLife" }),
},
-- Killing blow (the Bounty family): enemies killed by the supported skill grant flask/charm
-- charges; the gem's "+% increased charges gained from killing blow" scales the grant. The base
-- grant per killing blow is not in the PoB data, so CalcPerform reads it from the configured
-- ApproxKillingBlowCharges approximation (D-014 inc 18.2).
["support_life_flask_charges_gained_+%_final_from_killing_blow"] = {
	mod("LifeFlaskChargesGainedFromKillingBlow", "INC", nil),
},
["support_mana_flask_charges_gained_+%_final_from_killing_blow"] = {
	mod("ManaFlaskChargesGainedFromKillingBlow", "INC", nil),
},
["support_charm_charges_gained_+%_final_from_killing_blow"] = {
	mod("CharmFlaskChargesGainedFromKillingBlow", "INC", nil),
},
-- Feast of Flesh (D-014 inc 18.3): consume corpses near you to recover Life/Mana over a short
-- time per corpse consumed. The per-corpse amounts and the corpse count are the skill's own
-- stats; CalcPerform's corpse block turns them into a steady recovery rate (the 3 s window is
-- flattened and tagged). The skill is granted by an item (fromItem), so the optimizer's socket
-- pool never offers it; the term scores whenever the skill is active from any source.
["feast_of_flesh_recover_X_life_per_corpse_consumed"] = {
	mod("FeastOfFleshLifePerCorpse", "BASE", nil),
},
["feast_of_flesh_recover_X_mana_per_corpse_consumed"] = {
	mod("FeastOfFleshManaPerCorpse", "BASE", nil),
},
["feast_of_flesh_number_of_corpses"] = {
	mod("FeastOfFleshCorpsesPerUse", "BASE", nil),
},
-- Bitter Dead (D-014 inc 18.4): consumes up to N corpses per use; each becomes a core that
-- explodes, so damage scales with cores consumed. The consume count is the gem's own stat;
-- CalcPerform turns it (x corpse supply per use) into a "Damage" MORE multiplier on the skill.
-- ponytail: supply is the kill flow, not a stock/lifetime model.
["volatile_dead_base_number_of_corpses_to_consume"] = {
	mod("VolatileDeadCorpsesToConsume", "BASE", nil),
},
-- Fist of Kalguur: Runically Boosted Slams gain extra Physical damage. The support only ever applies to Slams it
-- Runically Boosts, so a socketed support is read as "boosted". ponytail: no ward-spend tracking, so the boost
-- threshold is not checked; upgrade path = gate on the ward spent reaching the boost cost.
["runic_boosted_attack_damage_%_gained_as_physical"] = {
	mod("DamageGainAsPhysical", "BASE", nil),
},
-- Display only
["quality_display_base_additional_arrows_is_gem"] = {
	-- Display only
},
["quality_display_base_duration_is_quality"] = {
	-- Display only
},
["quality_display_base_number_of_projectiles_is_gem"] = {
	-- Display only
},
["quality_display_animate_weapon_is_gem"] = {
	-- Display only
},
["quality_display_sigil_attached_target_damage_is_gem"] = {
	-- Display only
},
["quality_display_shock_chance_from_skill_is_gem"] = {
	-- Display only
},
["quality_display_trap_duration_is_gem"] = {
	-- Display only
},
["quality_display_active_skill_area_damage_is_gem"] = {
	-- Display only
},
["quality_display_active_skill_bleed_damage_final_is_gem"] = {
	-- Display only
},
["quality_display_spell_damage_to_attack_damage_is_gem"] = {
	-- Display only
},
["retaliation_base_use_window_duration_ms"] = {
	-- Display only
},
["nova_skills_cast_at_target_location"] = {
	-- Display only
},
["quality_display_banner_buff_effect_+%_final_per_resource_is_gem"] = {
	-- Display Only
},
["quality_display_siege_cascade_damage_+%_final_vs_immobilised_enemies_is_gem"] = {
	-- Display Only
},
["quality_display_active_skill_base_area_of_effect_radius_is_gem"] = {
	-- Display Only
},
["quality_display_lightning_arrow_is_gem"] = {
	-- Display Only
},
["quality_display_active_skill_base_area_of_effect_radius_is_gem"] = {
	-- Display Only
},
["quality_display_base_skill_effect_duration_is_gem"] = {
	-- Display Only
},
["quality_display_mana_tempest_is_gem"] = {
	-- Display Only
},
["quality_display_active_skill_base_secondary_area_of_effect_radius_is_gem"] = {
	-- Display Only
},
["quality_display_active_skill_damage_+%_final_vs_immobilised_enemies_is_gem"] = {
	-- Display Only
},
["quality_display_base_number_of_projectiles_is_gem"] = {
	-- Display Only
},
["quality_display_sandstorm_swipe_is_gem"] = {
	-- Display Only
},
["cast_speed_modifiers_apply_to_over_time_cost"] = {
	-- Display Only
},
["quality_display_base_totem_duration_is_gem"] = {
	-- Display Only
},
["quality_display_base_number_of_crossbow_bolts_is_gem"] = {
	-- Display Only
},
["skill_specific_stat_description_mode"] = {
	-- Display Only
},
["quality_display_supercharged_slam_is_gem"] = {
	-- Display Only
},
["quality_display_active_skill_pins_as_though_dealt_damage_+%_final_is_gem"] = {
	-- Display Only
},
["quality_display_freezing_mark_is_gem"] = {
	-- Display Only
},
}
end
