-- chunkname: @modules/logic/fight/entity/comp/FightTotalDamageComp.lua

module("modules.logic.fight.entity.comp.FightTotalDamageComp", package.seeall)

local FightTotalDamageComp = class("FightTotalDamageComp", FightBaseClass)

function FightTotalDamageComp:onConstructor(entity)
	self.entity = entity
	self.entityId = entity.id
	self._damageDict = {}
	self.updateHandle = UpdateBeat:CreateListener(self.onFrame, self)

	UpdateBeat:AddListener(self.updateHandle)

	self.started = false
	self.floatList = {}
	self.floatItemPool = {}

	self:com_registFightEvent(FightEvent.OnDamageTotal, self._onDamageTotal)
	self:com_registFightEvent(FightEvent.OnSkillPlayFinish, self._onSkillPlayFinish)
	self:com_registFightEvent(FightEvent.FloatTotalDamage, self.onFloatTotalDamage)
end

function FightTotalDamageComp:_onDamageTotal(fightStepData, defender, damage, isLastHit)
	if defender == self.entity and damage and damage > 0 then
		self._damageDict[fightStepData] = self._damageDict[fightStepData] or {}

		table.insert(self._damageDict[fightStepData], damage)

		if isLastHit then
			self._damageDict[fightStepData].showTotal = true
			self._damageDict[fightStepData].fromId = fightStepData.fromId
			self.timerItem = self:com_registTimer(self._showTotalFloat, 0.6)
		end
	end
end

function FightTotalDamageComp:_onSkillPlayFinish(entity, skillId, fightStepData)
	if entity ~= self.entity and fightStepData.actType == FightEnum.ActType.SKILL then
		FightTimer.cancelTimer(self.timerItem)

		if self._damageDict[fightStepData] then
			self._damageDict[fightStepData].showTotal = true
			self._damageDict[fightStepData].fromId = fightStepData.fromId
		end

		self:_showTotalFloat()
	end
end

local DMGTypes = {
	[FightEnum.EffectType.DAMAGE] = true,
	[FightEnum.EffectType.CRIT] = true,
	[FightEnum.EffectType.ORIGINDAMAGE] = true,
	[FightEnum.EffectType.ORIGINCRIT] = true,
	[FightEnum.EffectType.ADDITIONALDAMAGE] = true,
	[FightEnum.EffectType.ADDITIONALDAMAGECRIT] = true
}
local ShieldTypes = {
	[FightEnum.EffectType.SHIELD] = true,
	[FightEnum.EffectType.SHIELDDEL] = true
}

function FightTotalDamageComp:_showTotalFloat()
	for fightStepData, data in pairs(self._damageDict) do
		local show = data.showTotal and #data > 1

		if fightStepData.forceShowDamageTotalFloat then
			show = true
		end

		if show then
			local hasOrigin = false
			local hasAssassinate = false
			local floatNum = 0
			local isRestrain = FightHelper.isRestrain(data.fromId, self.entity.id)

			for _, actEffectData in ipairs(fightStepData.actEffect) do
				if actEffectData.targetId == self.entity.id then
					local et = actEffectData.effectType

					if FightTLEventDefHit.originHitEffectType[et] then
						hasOrigin = true
					end
				end
			end

			for _, actEffectData in ipairs(fightStepData.actEffect) do
				if actEffectData.targetId == self.entity.id then
					local et = actEffectData.effectType

					if DMGTypes[et] then
						floatNum = floatNum + actEffectData.effectNum

						if actEffectData.effectNum1 == 1 then
							hasAssassinate = true
						end

						if actEffectData.hurtInfo then
							isRestrain = actEffectData.hurtInfo.careerRestraint
						end
					elseif ShieldTypes[et] then
						floatNum = 0

						for _, damage in ipairs(data) do
							floatNum = floatNum + damage
						end

						if actEffectData.effectNum1 == 1 then
							hasAssassinate = true
						end

						if actEffectData.hurtInfo then
							isRestrain = actEffectData.hurtInfo.careerRestraint
						end

						break
					end
				end
			end

			if floatNum > 0 then
				local param = {}

				param.fromId = data.fromId
				param.defenderId = self.entity.id
				param.isRestrain = isRestrain

				if self._fixedPos then
					param.pos_x = self._fixedPos[1]
					param.pos_y = self._fixedPos[2]
				end

				local floatType = hasOrigin and FightEnum.FloatType.total_origin or FightEnum.FloatType.total

				FightFloatMgr.instance:float(self.entity.id, floatType, floatNum, param, hasAssassinate)
			end
		end

		if data.showTotal then
			self._damageDict[fightStepData] = nil
		end
	end
end

function FightTotalDamageComp:getFloatItem()
	if #self.floatItemPool >= 1 then
		return table.remove(self.floatItemPool)
	end

	return {}
end

function FightTotalDamageComp:recycleFloatItem(floatItem)
	floatItem.param = nil
	floatItem.executeTime = nil

	table.insert(self.floatItemPool, floatItem)
end

function FightTotalDamageComp:onFloatTotalDamage(entityId, damage, param, isAssassinate, delay)
	if self.entityId ~= entityId then
		return
	end

	delay = delay or 0
	delay = math.max(0, delay)

	local floatItem = self:getFloatItem()

	floatItem.damage = damage
	floatItem.param = param
	floatItem.isAssassinate = isAssassinate
	floatItem.executeTime = Time.realtimeSinceStartup + delay

	table.insert(self.floatList, floatItem)

	self.started = true
end

function FightTotalDamageComp:onFrame()
	if not self.started then
		return
	end

	local curTime = Time.realtimeSinceStartup

	for i = #self.floatList, 1, -1 do
		local floatItem = self.floatList[i]

		if curTime >= floatItem.executeTime then
			FightFloatMgr.instance:float(self.entityId, FightEnum.FloatType.total, floatItem.damage, floatItem.param, floatItem.isAssassinate)
			table.remove(self.floatList, i)
			self:recycleFloatItem(floatItem)
		end
	end

	if #self.floatList < 1 then
		self.started = false
	end
end

function FightTotalDamageComp:onDestructor()
	if self.updateHandle then
		UpdateBeat:RemoveListener(self.updateHandle)

		self.updateHandle = nil
	end

	self.started = false

	tabletool.clear(self.floatList)

	self.floatList = nil

	tabletool.clear(self.floatItemPool)

	self.floatItemPool = nil
end

return FightTotalDamageComp
