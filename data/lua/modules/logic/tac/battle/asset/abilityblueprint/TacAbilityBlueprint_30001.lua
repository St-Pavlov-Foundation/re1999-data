-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30001.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30001", package.seeall)

local TacAbilityBlueprint_30001 = class("TacAbilityBlueprint_30001", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30001:createBlueprint()
	local repeatNode = QBPNode_Repeat.New(self.abilityDefine.updateIntervalS, nil, true, true)

	repeatNode:addRepeat(self, self._updateFormation)

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._removeEffects, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(repeatNode), endNode
end

function TacAbilityBlueprint_30001:_syncStacks(actor, handle, wanted, effectAsset)
	local current = actor.effect:getEffectStackCount(handle)

	if current < wanted then
		local spec = actor.world.gameplayAbilitySystem:createEffectSpec(effectAsset, actor)

		return actor.effect:applyEffectSpecToSelf(spec, wanted - current)
	elseif wanted < current then
		actor.effect:removeEffectStacks(handle, current - wanted)

		if wanted == 0 then
			return nil
		end
	end

	return handle
end

function TacAbilityBlueprint_30001:_updateFormation(handler)
	local context = handler.context.context
	local actor = context.caster
	local dataMap = handler.dataMap
	local define = self.abilityDefine
	local levelAsset = define:getLevelAsset(context.spec.level)
	local count = actor.world.targetQuery:getSameTypeNeighborCount(actor, levelAsset.range, define.updateIntervalS)

	if actor.effect:getEffectStackCount(dataMap.formationEffectId) ~= count then
		dataMap.formationEffectId = self:_syncStacks(actor, dataMap.formationEffectId, count, TacBattleConfig.instance:getEffectAsset(41006))
	end

	local trained = actor.tag:hasTag(TacGasAssetEnum.Tag.FormationBlockTraining)

	if trained or dataMap.formationBlockId then
		local block = trained and math.min(count, actor.data.level) or 0

		dataMap.formationBlockId = self:_syncStacks(actor, dataMap.formationBlockId, block, define.effectDefines.formationBlock)
	end
end

function TacAbilityBlueprint_30001:_removeEffects(context)
	local dataMap = context.handler.dataMap

	context.context.caster.effect:removeEffect(dataMap.formationEffectId)
	context.context.caster.effect:removeEffect(dataMap.formationBlockId)

	dataMap.formationEffectId = nil
	dataMap.formationBlockId = nil
end

return TacAbilityBlueprint_30001
