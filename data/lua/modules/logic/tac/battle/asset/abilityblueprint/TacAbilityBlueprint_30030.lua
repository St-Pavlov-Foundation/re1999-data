-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30030.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30030", package.seeall)

local TacAbilityBlueprint_30030 = class("TacAbilityBlueprint_30030", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30030:ctor(abilityDefine)
	TacAbilityBlueprint_30030.super.ctor(self, abilityDefine)

	self._targetFilter = {
		overlap = true,
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
end

function TacAbilityBlueprint_30030:createBlueprint()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(self, self._captureTargetPosition, QBPEnum.ActionMode.Context))
	sequence:addNode(self:createTimelineNode({
		[TacBattleAssetEnum.TimelineNotify.Hit] = self._applyEffects
	}))
	sequence:addNode(QBPNode_EventSend_AbilityEnd.New())

	return QBPNode_Start.New(sequence)
end

function TacAbilityBlueprint_30030:_captureTargetPosition(context)
	local abilityContext = context.context
	local target = abilityContext.caster.world.targetQuery:getAliveActor(abilityContext.targetUid)

	if not target then
		return context:requestStopAbility(false)
	end

	local dataMap = context.handler.dataMap

	dataMap.targetX, dataMap.targetY, dataMap.targetZ = target.data:getPosition()
end

function TacAbilityBlueprint_30030:_applyEffects(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local dataMap = context.handler.dataMap

	if not caster.health:isAlive() or not dataMap.targetX then
		return
	end

	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local radius = levelAsset.targetArea.shape.radius * caster.data.scale

	caster.world.cueSystem:playCue(TacBattleAssetEnum.CueType.TpdsSkill2, dataMap.targetX, dataMap.targetY, dataMap.targetZ, radius)

	local targets = dataMap.damageTargets or {}

	dataMap.damageTargets = nil

	query:collectCircle(caster.data.campId, dataMap.targetX, dataMap.targetZ, radius, self._targetFilter, nil, targets)

	if #targets > 0 then
		local effectSpec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower)

		for index = 1, #targets do
			local target = targets[index]

			if query:isAlive(target) then
				caster.effect:applyEffectSpecToTarget(effectSpec, target)
			end
		end
	end

	tabletool.clear(targets)

	dataMap.damageTargets = targets
end

return TacAbilityBlueprint_30030
