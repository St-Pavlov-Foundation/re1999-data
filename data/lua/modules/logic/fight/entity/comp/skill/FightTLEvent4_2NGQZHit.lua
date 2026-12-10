-- chunkname: @modules/logic/fight/entity/comp/skill/FightTLEvent4_2NGQZHit.lua

module("modules.logic.fight.entity.comp.skill.FightTLEvent4_2NGQZHit", package.seeall)

local FightTLEvent4_2NGQZHit = class("FightTLEvent4_2NGQZHit", FightTimelineTrackItem)

function FightTLEvent4_2NGQZHit:onTrackStart(fightStepData, duration, paramsArr)
	self.index = tonumber(paramsArr[1])

	if not self.index then
		return
	end

	self.effectRes = paramsArr[2]
	self.hangPoint = paramsArr[3]

	if string.nilorempty(self.effectRes) then
		return
	end

	local actEffectList = FightHelper.getActEffectDataList(FightEnum.EffectType.RANDOMMULTISINGLEDDAMAGE, fightStepData, {})

	if #actEffectList < 1 then
		return
	end

	self.actEffect, self.maxIndex = self:getTargetIndexActEffect(actEffectList)

	if not self.actEffect then
		return
	end

	self.entity = FightHelper.getEntity(self.actEffect.targetId)

	if not self.entity then
		return
	end

	self.fightStepData = fightStepData

	self:playEffect()

	local audio = tonumber(paramsArr[5])

	if audio and audio > 0 then
		AudioMgr.instance:trigger(audio)
	end

	local delay = tonumber(paramsArr[4])

	if not delay or delay <= 0 then
		self:playActionAndDamage()
	else
		TaskDispatcher.runDelay(self.playActionAndDamage, self, delay / FightModel.instance:getSpeed())
	end
end

function FightTLEvent4_2NGQZHit:playActionAndDamage()
	self:playAction()
	self:floatDamage(self.fightStepData)
	self:showTotal()
end

function FightTLEvent4_2NGQZHit:getTargetIndexActEffect(actEffectList)
	if not actEffectList then
		return
	end

	for _, actEffect in ipairs(actEffectList) do
		local arr = FightStrUtil.instance:getSplitToNumberCache(actEffect.reserveStr, "#")

		if arr and arr[1] == self.index then
			return actEffect, arr[2]
		end
	end
end

function FightTLEvent4_2NGQZHit:floatDamage(fightStepData)
	local damage = self.actEffect.effectNum
	local effectType = self.actEffect.effectNum1
	local floatType = FightHelper.getDamageFloatType(fightStepData.fromId, self.actEffect.targetId, effectType)

	FightFloatMgr.instance:float(self.entity.id, floatType, damage, nil, false)
end

function FightTLEvent4_2NGQZHit:playEffect()
	self.effectWrap = FightTLHelper.addWorldPosEffect(self.entity, self.effectRes, self.hangPoint)

	if self.effectWrap then
		FightRenderOrderMgr.instance:onAddEffectWrap(self.entity.id, self.effectWrap)
	end
end

function FightTLEvent4_2NGQZHit:showTotal()
	if self.index < self.maxIndex then
		return
	end

	local damageType = FightEnum.EffectType.DAMAGE
	local critDamageType = FightEnum.EffectType.CRIT
	local fromId = self.fightStepData.fromId

	for _, actEffect in ipairs(self.fightStepData.actEffect) do
		if actEffect.effectType == damageType or actEffect.effectType == critDamageType then
			FightDataHelper.playEffectData(actEffect)
			actEffect:setSkipWork()

			local param = {}

			param.fromId = fromId
			param.defenderId = actEffect.targetId
			param.isRestrain = actEffect.hurtInfo.careerRestraint

			FightController.instance:dispatchEvent(FightEvent.FloatTotalDamage, actEffect.targetId, actEffect.hurtInfo.damage, param, false, 0.6 / FightModel.instance:getSpeed())
		end
	end
end

function FightTLEvent4_2NGQZHit:playAction()
	local actionName = FightHelper.processEntityActionName(self.entity, "hit")

	self.entity.spine:play(actionName, false, true, true)
	self.entity.spine:removeAnimEventCallback(self._onAnimEvent, self)
	self.entity.spine:addAnimEventCallback(self._onAnimEvent, self)
end

function FightTLEvent4_2NGQZHit:_onAnimEvent(actionName, eventName, eventArgs, param)
	if eventName == SpineAnimEvent.ActionComplete and actionName == "hit" then
		self.entity.spine:removeAnimEventCallback(self._onAnimEvent, self)
		self.entity:resetAnimState()
	end
end

function FightTLEvent4_2NGQZHit:clear()
	if not self.entity then
		return
	end

	self.entity.spine:removeAnimEventCallback(self._onAnimEvent, self)
	self.entity:resetAnimState()

	if self.effectWrap then
		self.entity.effect:removeEffect(self.effectWrap)
		FightRenderOrderMgr.instance:onRemoveEffectWrap(self.entity.id, self.effectWrap)

		self.effectWrap = nil
	end

	TaskDispatcher.cancelTask(self.playActionAndDamage, self)

	self.entity = nil
end

function FightTLEvent4_2NGQZHit:onTrackEnd()
	self:clear()
end

function FightTLEvent4_2NGQZHit:onDestructor()
	self:clear()
end

return FightTLEvent4_2NGQZHit
