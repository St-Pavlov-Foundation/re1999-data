-- chunkname: @modules/logic/fight/entity/effect/FightAiSiLinDotEffect.lua

module("modules.logic.fight.entity.effect.FightAiSiLinDotEffect", package.seeall)

local FightAiSiLinDotEffect = class("FightAiSiLinDotEffect", FightBaseClass)
local AiSiLinDotDefaultConfigId = 316101
local AiSiLinDotEffectReleaseTime = 2

function FightAiSiLinDotEffect:onConstructor(entity)
	self.entity = entity
	self.entityId = entity.id
end

function FightAiSiLinDotEffect:play()
	local effectConfig = self:getEffectConfig()

	if not effectConfig or string.nilorempty(effectConfig.path) then
		return
	end

	local effectWrap

	if not string.nilorempty(effectConfig.hangPoint) then
		effectWrap = self.entity.effect:addHangEffect(effectConfig.path, effectConfig.hangPoint, nil, AiSiLinDotEffectReleaseTime)

		effectWrap:setLocalPos(0, 0, 0)
	else
		effectWrap = self.entity.effect:addGlobalEffect(effectConfig.path, nil, AiSiLinDotEffectReleaseTime)

		local posX, posY, posZ = transformhelper.getPos(self.entity.go.transform)

		effectWrap:setWorldPos(posX, posY, posZ)
	end

	FightRenderOrderMgr.instance:onAddEffectWrap(self.entityId, effectWrap)

	if effectConfig.audio and effectConfig.audio ~= 0 then
		AudioMgr.instance:trigger(effectConfig.audio)
	end
end

function FightAiSiLinDotEffect:getEffectConfig()
	local configId = AiSiLinDotDefaultConfigId
	local entityDic = FightGameMgr.entityMgr:getAllEntity()

	for _, tarEntity in pairs(entityDic) do
		local entityMO = tarEntity:getMO()

		if entityMO and entityMO.modelId == 3161 then
			configId = entityMO.skin or configId

			break
		end
	end

	return lua_fight_ai_si_lin_dot_effect.configDict[configId] or lua_fight_ai_si_lin_dot_effect.configDict[AiSiLinDotDefaultConfigId]
end

function FightAiSiLinDotEffect:onDestructor()
	self.entity = nil
end

return FightAiSiLinDotEffect
