-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50059.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50059", package.seeall)

local TacAbilityBlueprint_50059 = class("TacAbilityBlueprint_50059", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50059:createBlueprint()
	local deadNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnNegativeActorDead_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	deadNode:next(QBPNode_Action.New(self, self._onNegativeActorDead, QBPEnum.ActionMode.Context))

	return deadNode
end

function TacAbilityBlueprint_50059:_onNegativeActorDead(context, eventParams)
	local actor = eventParams[1]

	if actor.data.campId == context.context.caster.campId or not actor.tag:hasTag(TacGasAssetEnum.Tag.Nightmare) then
		return
	end

	local nightmare = actor.effect:getEffectByGrantedTag(TacGasAssetEnum.Tag.Nightmare)

	if not nightmare then
		return
	end

	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(context.context.spec.level)
	local target = actor.world.targetQuery:findBest(actor, abilityDefine.transferTargetSelection, levelAsset.transferRange)

	if not target then
		return
	end

	target.effect:applyEffectSpecToSelf(nightmare.spec)

	local hpLossSpec = actor.world.gameplayAbilitySystem:createEffectSpec(abilityDefine.effectDefines.hpLoss, nil, abilityDefine)

	hpLossSpec:copySource(nightmare.spec)
	hpLossSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmareSourceValue, target.attr:getValue(TacGasAssetEnum.Attribute.Hp))
	hpLossSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmarePower, levelAsset.hpLossRate)
	target.effect:applyEffectSpecToSelf(hpLossSpec)
end

return TacAbilityBlueprint_50059
