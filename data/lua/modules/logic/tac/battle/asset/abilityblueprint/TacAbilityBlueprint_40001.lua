-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_40001.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_40001", package.seeall)

local TacAbilityBlueprint_40001 = class("TacAbilityBlueprint_40001", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_40001:ctor(abilityDefine)
	TacAbilityBlueprint_40001.super.ctor(self, abilityDefine)

	self._targetFilter = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Ally
	}
	self._targets = {}
end

function TacAbilityBlueprint_40001:createBlueprint()
	local repeatNode = QBPNode_Repeat.New(self.abilityDefine.intervalS, nil, true, true)

	repeatNode:addRepeat(self, self._applyEffects)

	return QBPNode_Start.New(repeatNode)
end

function TacAbilityBlueprint_40001:_applyEffects(handler)
	local caster = handler.context.context.caster

	if caster.campId == TacBattleAssetEnum.CampId.Enemy then
		self._pendingEnemyAbility = handler.context

		handler.context:runDelay(self._onEnemyDelay, self, 0.05)

		return
	end

	self:_executeInspire(handler.context)
end

function TacAbilityBlueprint_40001:_onEnemyDelay()
	local ability = self._pendingEnemyAbility

	self._pendingEnemyAbility = nil

	if ability and ability.isEnable then
		self:_executeInspire(ability)
	end
end

function TacAbilityBlueprint_40001:_executeInspire(ability)
	local caster = ability.context.caster
	local effectAsset = TacBattleConfig.instance:getEffectAsset(42015)
	local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(effectAsset, nil, self.abilityDefine)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, self.abilityDefine:getLevelAsset(ability.context.spec.level).healRate)

	local query = caster.world.targetQuery
	local targets = self._targets or {}

	self._targets = nil

	query:collectAll(caster.campId, self._targetFilter, nil, targets)

	for index = 1, #targets do
		local actor = targets[index]

		if query:isAlive(actor) then
			actor.effect:applyEffectSpecToSelf(effectSpec)
		end
	end

	tabletool.clear(targets)

	self._targets = targets

	if caster.campId == TacBattleAssetEnum.CampId.Player then
		TacController.instance:dispatchEvent(TacBattleEvent.OnKphhInspire_TacBattle, effectSpec:getDuration())
	end
end

return TacAbilityBlueprint_40001
