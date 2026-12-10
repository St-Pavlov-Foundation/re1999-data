-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_60022.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_60022", package.seeall)

local TacAbilityBlueprint_60022 = class("TacAbilityBlueprint_60022", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_60022:ctor(abilityDefine)
	TacAbilityBlueprint_60022.super.ctor(self, abilityDefine)

	self._targetFilter = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Ally
	}
	self._targets = {}
end

function TacAbilityBlueprint_60022:createBlueprint()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_WaitDelay.New(self.abilityDefine.delayS))
	sequence:addNode(QBPNode_Action.New(self, self._applyEffects, QBPEnum.ActionMode.Context))
	sequence:addNode(QBPNode_EventSend_AbilityEnd.New())

	return QBPNode_Start.New(sequence)
end

function TacAbilityBlueprint_60022:_applyEffects(context)
	local caster = context.context.caster
	local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.damageBonus, nil, self.abilityDefine)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageBonus, self.abilityDefine:getLevelAsset(context.context.spec.level).damageBonus)

	local query = caster.world.targetQuery
	local targets = query:collectAll(caster.campId, self._targetFilter, nil, self._targets)

	for index = 1, #targets do
		local actor = targets[index]

		if query:isAlive(actor) then
			actor.effect:applyEffectSpecToSelf(effectSpec)
		end
	end

	tabletool.clear(targets)
end

return TacAbilityBlueprint_60022
