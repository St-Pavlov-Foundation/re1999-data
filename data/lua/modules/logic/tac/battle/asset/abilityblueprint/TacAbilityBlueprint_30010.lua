-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30010.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30010", package.seeall)

local TacAbilityBlueprint_30010 = class("TacAbilityBlueprint_30010", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30010:ctor(abilityDefine)
	TacAbilityBlueprint_30010.super.ctor(self, abilityDefine)

	self._targets = {}
end

function TacAbilityBlueprint_30010:createBlueprint()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(self, self._prepareInspired, QBPEnum.ActionMode.Context))
	sequence:addNode(self:createTimelineNode({
		[TacBattleAssetEnum.TimelineNotify.PlayCue] = self._playInspiredCue,
		[TacBattleAssetEnum.TimelineNotify.Main] = self._applyInspired
	}))
	sequence:addNode(QBPNode_EventSend_AbilityEnd.New())

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._releaseInspiredReservation, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(sequence), endNode
end

function TacAbilityBlueprint_30010:_prepareInspired(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local define = self.abilityDefine
	local query = caster.world.targetQuery
	local range = define:getRange(abilityContext.spec.level, caster)
	local target = query:getAliveActor(abilityContext.targetUid)

	if not query:matchesTarget(caster, define.targetSelection, target, range) then
		target = query:findBest(caster, define.targetSelection, range)
	end

	if not target then
		return context:requestStopAbility(false)
	end

	abilityContext.targetUid = target.data.uid

	local dataMap = context.handler.dataMap

	dataMap.inspiredX, dataMap.inspiredY, dataMap.inspiredZ = target.data:getPosition()

	local area = define:getLevelAsset(abilityContext.spec.level).targetArea
	local targets = query:collectArea(caster.data.campId, area, dataMap.inspiredX, dataMap.inspiredZ, caster:getForwardX(), define.areaSelection)
	local uids = dataMap.inspiredReservedUids

	if not uids then
		uids = {}
		dataMap.inspiredReservedUids = uids
	else
		tabletool.clear(uids)
	end

	for index = 1, #targets do
		uids[index] = targets[index].data.uid
	end

	if #uids > 0 then
		query:reserveTargets(define.reservationKey, uids)
	end
end

function TacAbilityBlueprint_30010:_playInspiredCue(context)
	local dataMap = context.handler.dataMap

	if not dataMap.inspiredX then
		return
	end

	local radius = self.abilityDefine:getLevelAsset(context.context.spec.level).targetArea.shape.radius

	context.context.caster.world.cueSystem:playCue(TacBattleAssetEnum.CueType.JjmjSkill2, dataMap.inspiredX, dataMap.inspiredY, dataMap.inspiredZ, radius)
end

function TacAbilityBlueprint_30010:_applyInspired(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local dataMap = context.handler.dataMap

	if not dataMap.inspiredX then
		return
	end

	local targetArea = abilityDefine:getLevelAsset(abilityContext.spec.level).targetArea
	local targets = self._targets or {}

	self._targets = nil

	query:collectArea(caster.data.campId, targetArea, dataMap.inspiredX, dataMap.inspiredZ, caster:getForwardX(), abilityDefine.areaSelection, targets)

	if #targets > 0 then
		local effectSpec = caster.effect:createEffectSpec(42000, abilityDefine)
		local cleanseSpec

		if caster.tag:hasTag(TacGasAssetEnum.Tag.PriestInspiredSharing) then
			cleanseSpec = caster.effect:createEffectSpec(40006, abilityDefine)

			local rate = abilityDefine:getLevelAsset(abilityContext.spec.level).attributeShareRate

			effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttackBonus, caster.attr:getValue(TacGasAssetEnum.Attribute.Attack) * rate)
			effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DefenseBonus, caster.attr:getValue(TacGasAssetEnum.Attribute.Defense) * rate)
			effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.MaxHpBonus, caster.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * rate)
		end

		for index = 1, #targets do
			local target = targets[index]

			if query:isAlive(target) then
				if cleanseSpec and target.tag:hasTag(TacGasAssetEnum.Tag.Negative) then
					caster.effect:applyEffectSpecToTarget(cleanseSpec, target)
				end

				caster.effect:applyEffectSpecToTarget(effectSpec, target)
			end
		end
	end

	tabletool.clear(targets)

	self._targets = targets

	self:_releaseInspiredReservation(context)
end

function TacAbilityBlueprint_30010:_releaseInspiredReservation(context)
	local uids = context.handler.dataMap.inspiredReservedUids

	if uids and #uids > 0 then
		context.context.caster.world.targetQuery:releaseTargets(self.abilityDefine.reservationKey, uids)
		tabletool.clear(uids)
	end
end

return TacAbilityBlueprint_30010
