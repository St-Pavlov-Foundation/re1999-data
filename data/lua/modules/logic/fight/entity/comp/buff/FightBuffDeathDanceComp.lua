-- chunkname: @modules/logic/fight/entity/comp/buff/FightBuffDeathDanceComp.lua

module("modules.logic.fight.entity.comp.buff.FightBuffDeathDanceComp", package.seeall)

local FightBuffDeathDanceComp = class("FightBuffDeathDanceComp")

FightBuffDeathDanceComp.ReleaseEffectTime = 2
FightBuffDeathDanceComp.EffectType = {
	DangerLoop = 4,
	SafeExplosion = 3,
	DangerDissolve = 5,
	DangerExplosion = 6,
	SafeDissolve = 2,
	SafeLoop = 1,
	None = 0
}

function FightBuffDeathDanceComp:ctor()
	self.threshold = 0.7
	self.buffType = FightEnum.BuffFeature.DeathDance
	self.buffActId = 1193
end

function FightBuffDeathDanceComp:onBuffStart(entity, buffMo)
	self.buffMo = buffMo
	self.buffUid = buffMo.uid
	self.entity = entity
	self.entityMo = entity:getMO()
	self.entityId = self.entityMo.id

	local fromId = buffMo.fromUid
	local fromEntityMo = FightDataHelper.entityMgr:getById(fromId)
	local skinId = fromEntityMo and fromEntityMo.skin or 0

	self.effectCoDict = lua_fight_sp_effect_ngqz.configDict[skinId]

	if not self.effectCoDict then
		self.effectCoDict = lua_fight_sp_effect_ngqz.configDict[0]
	end

	self.effectType = FightBuffDeathDanceComp.EffectType.None

	self:initEffect()
	self:addEvents()
end

function FightBuffDeathDanceComp:addEvents()
	FightController.instance:registerCallback(FightEvent.OnCurrentHpChange, self._onHpChange, self)
	FightController.instance:registerCallback(FightEvent.ChangeShield, self._onShieldChange, self)
	FightController.instance:registerCallback(FightEvent.OnBuffUpdate, self._onBuffUpdate, self)
	FightController.instance:registerCallback(FightEvent.UpdateBuffActInfo, self._onUpdateBuffActInfo, self)
	FightController.instance:registerCallback(FightEvent.OnProcessHurtInfo, self._onProcessHurtInfo, self)
end

function FightBuffDeathDanceComp:initEffect()
	local curValue = self:getCurValue()

	if curValue <= 0 then
		return
	end

	local effectType = self:checkIsSafe(curValue) and FightBuffDeathDanceComp.EffectType.SafeLoop or FightBuffDeathDanceComp.EffectType.DangerLoop

	self:addLoopEffect(effectType)
end

function FightBuffDeathDanceComp:getCurValue()
	if not self.buffMo then
		return -1
	end

	local buffActList = self.buffMo.actInfo

	for _, actInfo in ipairs(buffActList) do
		local buffActConfig = lua_buff_act.configDict[actInfo.actId]

		if buffActConfig and buffActConfig.type == self.buffType then
			return tonumber(actInfo.param[1]) or -1
		end
	end

	return -1
end

function FightBuffDeathDanceComp:checkIsSafe(value)
	local currHp = self.entityMo.currentHp
	local curShield = self.entityMo.shieldValue
	local thresholdValue = (currHp + curShield) * self.threshold

	return value < thresholdValue
end

function FightBuffDeathDanceComp:addDissolveEffect(loopEffectType)
	local dissolveEffectType

	if loopEffectType == FightBuffDeathDanceComp.EffectType.SafeLoop then
		dissolveEffectType = FightBuffDeathDanceComp.EffectType.SafeDissolve
	elseif loopEffectType == FightBuffDeathDanceComp.EffectType.DangerLoop then
		dissolveEffectType = FightBuffDeathDanceComp.EffectType.DangerDissolve
	end

	if not dissolveEffectType then
		return
	end

	local co = self.effectCoDict[dissolveEffectType]
	local dissolveEffect = self.entity.effect:addHangEffect(co.effect, co.hangPoint, nil, FightBuffDeathDanceComp.ReleaseEffectTime)

	dissolveEffect:setLocalPos(0, 0, 0)
	FightRenderOrderMgr.instance:onAddEffectWrap(self.entityId, dissolveEffect)

	if co.audio > 0 then
		AudioMgr.instance:trigger(co.audio)
	end
end

function FightBuffDeathDanceComp:addLoopEffect(effectType)
	local co = self.effectCoDict[effectType]

	self.loopEffect = self.entity.effect:addHangEffect(co.effect, co.hangPoint)

	self.entity.buff:addLoopBuff(self.loopEffect)
	FightRenderOrderMgr.instance:onAddEffectWrap(self.entityId, self.loopEffect)
	self.loopEffect:setLocalPos(0, 0, 0)

	self.effectType = effectType

	if co.audio > 0 then
		AudioMgr.instance:trigger(co.audio)
	end
end

function FightBuffDeathDanceComp:removeLoopEffect()
	if self.loopEffect then
		self.entity.effect:removeEffect(self.loopEffect)
		self.entity.buff:removeLoopBuff(self.loopEffect)
		FightRenderOrderMgr.instance:onRemoveEffectWrap(self.entityId, self.loopEffect)

		self.loopEffect = nil
	end
end

function FightBuffDeathDanceComp:refreshLoopEffect()
	local curValue = self:getCurValue()

	if curValue <= 0 then
		if self.loopEffect then
			self:removeLoopEffect()
			self:addDissolveEffect(self.effectType)

			self.effectType = FightBuffDeathDanceComp.EffectType.None
		end

		return
	end

	local effectType = self:checkIsSafe(curValue) and FightBuffDeathDanceComp.EffectType.SafeLoop or FightBuffDeathDanceComp.EffectType.DangerLoop

	if effectType == self.effectType then
		return
	end

	self:removeLoopEffect()
	self:addLoopEffect(effectType)
end

function FightBuffDeathDanceComp:_onHpChange(entityId)
	if entityId ~= self.entityId then
		return
	end

	self:refreshLoopEffect()
end

function FightBuffDeathDanceComp:_onShieldChange(entityId)
	if entityId ~= self.entityId then
		return
	end

	self:refreshLoopEffect()
end

function FightBuffDeathDanceComp:_onBuffUpdate(entityId, effectType, buffId, buffUid)
	if entityId ~= self.entityId then
		return
	end

	if buffUid ~= self.buffUid then
		return
	end

	self.buffMo = self.entityMo:getBuffMO(buffUid)

	self:refreshLoopEffect()
end

function FightBuffDeathDanceComp:_onUpdateBuffActInfo(entityId, buffUid, buffActInfo)
	if entityId ~= self.entityId then
		return
	end

	if buffUid ~= self.buffUid then
		return
	end

	self:refreshLoopEffect()
end

function FightBuffDeathDanceComp:_onProcessHurtInfo(actEffectData)
	if not actEffectData then
		return
	end

	if actEffectData.buffActId ~= self.buffActId then
		return
	end

	if actEffectData.targetId ~= self.entityId then
		return
	end

	if actEffectData.effectType ~= FightEnum.EffectType.DAMAGE then
		return
	end

	self:addDangerEffect(self.effectType)
end

function FightBuffDeathDanceComp:addDangerEffect(effectType)
	if not effectType then
		return
	end

	local dangerEffect = effectType == FightBuffDeathDanceComp.EffectType.SafeLoop and FightBuffDeathDanceComp.EffectType.SafeExplosion or FightBuffDeathDanceComp.EffectType.DangerExplosion
	local co = self.effectCoDict[dangerEffect]
	local explosionEffect = self.entity.effect:addHangEffect(co.effect, co.hangPoint, nil, FightBuffDeathDanceComp.ReleaseEffectTime)

	FightRenderOrderMgr.instance:onAddEffectWrap(self.entityId, explosionEffect)
	explosionEffect:setLocalPos(0, 0, 0)

	if co.audio > 0 then
		AudioMgr.instance:trigger(co.audio)
	end
end

function FightBuffDeathDanceComp:onBuffEnd()
	self:removeLoopEffect()
	self:addDissolveEffect(self.effectType)

	self.effectType = FightBuffDeathDanceComp.EffectType.None
end

function FightBuffDeathDanceComp:dispose()
	self:removeLoopEffect()
end

return FightBuffDeathDanceComp
