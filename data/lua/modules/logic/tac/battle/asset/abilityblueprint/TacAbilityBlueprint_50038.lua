-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50038.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50038", package.seeall)

local TacStationaryBonus = class("TacStationaryBonus")

function TacStationaryBonus:ctor(ability)
	self._ability = ability
	self._deadline = nil
	self._timer = nil
	self._effectId = nil
end

local TacAbilityBlueprint_50038 = class("TacAbilityBlueprint_50038", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50038:createBlueprint()
	local resetNode = QBPNode_Action.New(self, self._resetStationary, QBPEnum.ActionMode.Context)
	local moveNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnActorPositionChange_TacBattle, false)

	moveNode:next(resetNode)

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._clearStationary, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(resetNode), moveNode, endNode
end

function TacAbilityBlueprint_50038:_resetStationary(context)
	local data = context.handler.dataMap

	if not data.stationaryBonus then
		data.stationaryBonus = TacStationaryBonus.New(context)
	end

	data.stationaryBonus:reset()
end

function TacAbilityBlueprint_50038:_clearStationary(context)
	local bonus = context.handler.dataMap.stationaryBonus

	if bonus then
		bonus:stop()
	end
end

function TacStationaryBonus:reset()
	local ability = self._ability
	local durationS = ability.abilityDefine:getLevelAsset(ability.context.spec.level).stationaryDurationS

	self._deadline = ability.world.simulation.elapsedTime + durationS
	self._timer = self._timer or ability:runDelay(self._applyEffect, self, durationS)

	self:_removeEffect()
end

function TacStationaryBonus:_applyEffect()
	local ability = self._ability

	ability:cancelTask(self._applyEffect, self)

	self._timer = nil

	local deadline = self._deadline
	local remainingS = deadline - ability.world.simulation.elapsedTime

	if remainingS > 0 then
		self._timer = ability:runDelay(self._applyEffect, self, remainingS)

		return
	end

	local caster = ability.context.caster
	local define = ability.abilityDefine
	local levelAsset = define:getLevelAsset(ability.context.spec.level)
	local effectSpec = ability.world.gameplayAbilitySystem:createEffectSpec(define.effectDefines.stationary, caster, define)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageBonus, levelAsset.damageBonus)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ReductionRate, levelAsset.damageReduction)

	local effectId = caster.effect:applyEffectSpecToSelf(effectSpec)

	if self._deadline ~= deadline then
		caster.effect:removeEffect(effectId)

		return
	end

	self._effectId = effectId
end

function TacStationaryBonus:stop()
	self._ability:cancelTask(self._applyEffect, self)

	self._timer = nil
	self._deadline = nil

	self:_removeEffect()
end

function TacStationaryBonus:_removeEffect()
	local effectId = self._effectId

	self._effectId = nil

	if effectId then
		self._ability.context.caster.effect:removeEffect(effectId)
	end
end

return TacAbilityBlueprint_50038
