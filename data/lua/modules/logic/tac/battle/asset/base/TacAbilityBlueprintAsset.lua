-- chunkname: @modules/logic/tac/battle/asset/base/TacAbilityBlueprintAsset.lua

module("modules.logic.tac.battle.asset.base.TacAbilityBlueprintAsset", package.seeall)

local TacAbilityBlueprintAsset = class("TacAbilityBlueprintAsset")

function TacAbilityBlueprintAsset:ctor(abilityDefine)
	self.abilityDefine = abilityDefine
end

function TacAbilityBlueprintAsset:build(abilityId)
	self._abilityId = abilityId
	self.castEntryNodes = {
		self:createBlueprint()
	}
end

function TacAbilityBlueprintAsset:createBlueprint()
	return QBPNode_Start.New(QBPNode_EventSend_AbilityEnd.New())
end

function TacAbilityBlueprintAsset:createTimelineNode(notifyHandlers, playSpeedCallback)
	local timelineClass = self.abilityDefine.timeline

	assert(timelineClass, "技能未配置Timeline资产，abilityId=" .. tostring(self._abilityId))

	local timelineAsset = TacBattleConfig.instance:getTimelineAsset(self._abilityId, timelineClass)

	self:_validateNotifyHandlers(timelineAsset, notifyHandlers)

	return QBPNode_Timeline.New(timelineAsset.timeline, playSpeedCallback, playSpeedCallback and self or nil, notifyHandlers, self)
end

function TacAbilityBlueprintAsset:createTimelineBlueprint(notifyHandlers, playSpeedCallback)
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(self:createTimelineNode(notifyHandlers, playSpeedCallback))
	sequence:addNode(QBPNode_EventSend_AbilityEnd.New())

	return QBPNode_Start.New(sequence)
end

function TacAbilityBlueprintAsset:_validateNotifyHandlers(timelineAsset, handlers)
	for notifyKey in pairs(timelineAsset.notifyKeys) do
		assert(handlers and handlers[notifyKey], "蓝图缺少Timeline关键帧回调，abilityId=" .. tostring(self._abilityId) .. ", notify=" .. tostring(notifyKey))
	end

	if handlers then
		for notifyKey in pairs(handlers) do
			assert(timelineAsset.notifyKeys[notifyKey], "蓝图绑定了Timeline未声明的关键帧，abilityId=" .. tostring(self._abilityId) .. ", notify=" .. tostring(notifyKey))
		end
	end
end

function TacAbilityBlueprintAsset:createHitExecutor(caster, damageSpec, decayFactor, sourceSpec)
	return caster.world.tacPoolMgr.abilityHitExecutorPool:get(nil, damageSpec, decayFactor, sourceSpec)
end

function TacAbilityBlueprintAsset:_getBasicAttackPlaySpeed(context)
	return 1 + context.context.caster.attr:getValue(TacGasAssetEnum.Attribute.AttackSpeed)
end

function TacAbilityBlueprintAsset:createDamageEffectSpec(effectId, caster, source, power, abilityDefine)
	local effectSpec = caster.effect:createEffectSpec(effectId, abilityDefine or self.abilityDefine)

	effectSpec:captureSourceAttributes(caster.world)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageSourceValue, caster.attr:getValue(source))
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamagePower, power)

	local abilitySystem = caster.abilitySystem

	if abilitySystem then
		abilitySystem:prepareDamageSpec(effectSpec, caster)
	end

	return effectSpec
end

return TacAbilityBlueprintAsset
