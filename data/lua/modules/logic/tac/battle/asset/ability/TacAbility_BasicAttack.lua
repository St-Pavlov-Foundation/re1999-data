-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_BasicAttack.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_BasicAttack", package.seeall)

local TacAbility_BasicAttack = class("TacAbility_BasicAttack", TacAbility_Active)

function TacAbility_BasicAttack:ctor(...)
	TacAbility_BasicAttack.super.ctor(self, ...)

	self.priority = 0
	self.includeTargetRadius = true
	self.timeline = TacTimeline_Attack

	table.insert(self.assetTags, TacGasAssetEnum.Tag.BasicAttack)

	self.activationBlockedTags = {
		TacGasAssetEnum.Tag.Stun,
		TacGasAssetEnum.Tag.CombatAIBlocked
	}
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
end

function TacAbility_BasicAttack:getRange(level, caster)
	return caster.attr:getValue(TacGasAssetEnum.Attribute.AttackRange) + caster.shape.radius
end

function TacAbility_BasicAttack:getCooldown(level, caster)
	local baseAttackInterval = caster.attr:getValue(TacGasAssetEnum.Attribute.BaseAttackInterval)
	local attackSpeed = caster.attr:getValue(TacGasAssetEnum.Attribute.AttackSpeed)
	local attackInterval = baseAttackInterval / (1 + attackSpeed)

	assert(attackInterval > 0, "普攻间隔必须大于 0")

	return attackInterval
end

return TacAbility_BasicAttack
