-- chunkname: @modules/logic/fight/entity/effect/FightBuffAiSiLinWingsEffect.lua

module("modules.logic.fight.entity.effect.FightBuffAiSiLinWingsEffect", package.seeall)

local FightBuffAiSiLinWingsEffect = class("FightBuffAiSiLinWingsEffect", FightBaseClass)
local CloseEffectRemoveDelay = 2

function FightBuffAiSiLinWingsEffect:onConstructor(entity)
	self.entity = entity
	self.entityId = entity.id
	self.entityData = entity.entityData
	self.skin = self.entityData.skin
	self._effectWrap = nil
	self._effectConfig = nil
	self._refCount = 0
	self._matchedUidDict = {}
	self._buffLayerDict = {}
	self._buffIdDict = {}
	self._wasHidden = false
	self._animatorPlayerDict = {}
	self._pendingAniList = {}

	self:com_registMsg(FightMsgId.OnAddBuff, self.onAddBuff)
	self:com_registMsg(FightMsgId.OnRemoveBuff, self.onRemoveBuff)
	self:com_registMsg(FightMsgId.OnUpdateBuff, self.onUpdateBuff)
	self:com_registFightEvent(FightEvent.SetBuffEffectVisible, self.onSetBuffEffectVisible)
	self:com_registFightEvent(FightEvent.EntityEffectLoaded, self.onEntityEffectLoaded)
	self:com_registMsg(FightMsgId.GetAddBuffShowWork, self.onGetAddBuffShowWork)
end

function FightBuffAiSiLinWingsEffect:onGetAddBuffShowWork(entityId, buffUid, buffId)
	local config = lua_fight_ai_si_lin_qiyue_delay.configDict[buffId]

	if config then
		local work = self:com_registWork(FightWorkDelayTimer, config.time / FightModel.instance:getSpeed())

		FightMsgMgr.replyMsg(FightMsgId.GetAddBuffShowWork, work)
	end
end

function FightBuffAiSiLinWingsEffect:_getBgConfig()
	return lua_fight_ai_si_lin_bg_effect.configDict[self.skin]
end

function FightBuffAiSiLinWingsEffect:_getBuffConfig(buffId)
	local skinConfig = lua_fight_ai_si_lin_wings_effect.configDict[self.skin]

	if not skinConfig then
		return nil
	end

	return skinConfig[buffId]
end

function FightBuffAiSiLinWingsEffect:_getRangeConfigs(buffId, minLayer, maxLayer)
	local buffConfig = self:_getBuffConfig(buffId)
	local result = {}

	if not buffConfig then
		return result
	end

	for cfgLayer, config in pairs(buffConfig) do
		if minLayer < cfgLayer and cfgLayer <= maxLayer then
			table.insert(result, config)
		end
	end

	table.sort(result, function(a, b)
		return a.layer < b.layer
	end)

	return result
end

function FightBuffAiSiLinWingsEffect:_hasActiveConfig(buffId, layer)
	local buffConfig = self:_getBuffConfig(buffId)

	if not buffConfig then
		return false
	end

	for cfgLayer, _ in pairs(buffConfig) do
		if cfgLayer <= layer then
			return true
		end
	end

	return false
end

function FightBuffAiSiLinWingsEffect:onAddBuff(buffData)
	if buffData.entityId ~= self.entityId then
		return
	end

	self:_addBuff(buffData)
end

function FightBuffAiSiLinWingsEffect:onUpdateBuff(buffData)
	if buffData.entityId ~= self.entityId then
		return
	end

	self:_updateBuff(buffData)
end

function FightBuffAiSiLinWingsEffect:onRemoveBuff(buffData)
	if buffData.entityId ~= self.entityId then
		return
	end

	self:_removeBuff(buffData)
end

function FightBuffAiSiLinWingsEffect:_addBuff(buffData)
	local uid = buffData.uid
	local buffId = buffData.buffId

	if not self:_getBuffConfig(buffId) then
		return
	end

	self._buffIdDict[uid] = buffId

	local newLayer = buffData.layer or 0

	self._buffLayerDict[uid] = newLayer

	local configs = self:_getRangeConfigs(buffId, -1, newLayer)

	if self:_hasActiveConfig(buffId, newLayer) then
		self:_acquireMatched(uid, configs[1])
	end

	for _, config in ipairs(configs) do
		self:_playAniAndAudio(config)
	end
end

function FightBuffAiSiLinWingsEffect:_updateBuff(buffData)
	local uid = buffData.uid
	local buffId = buffData.buffId

	if not self:_getBuffConfig(buffId) then
		return
	end

	self._buffIdDict[uid] = buffId

	local oldLayer = self._buffLayerDict[uid] or 0
	local newLayer = buffData.layer or 0

	if oldLayer > 0 and newLayer == 0 then
		self:_removeBuff(buffData)

		return
	end

	if oldLayer == newLayer then
		self._buffLayerDict[uid] = newLayer

		return
	end

	if oldLayer < newLayer then
		local configs = self:_getRangeConfigs(buffId, oldLayer, newLayer)

		self._buffLayerDict[uid] = newLayer

		if self:_hasActiveConfig(buffId, newLayer) then
			self:_acquireMatched(uid, configs[1])
		end

		for _, config in ipairs(configs) do
			self:_playAniAndAudio(config)
		end
	else
		local configs = self:_getRangeConfigs(buffId, newLayer, oldLayer)

		self._buffLayerDict[uid] = newLayer

		local stillMatched = self:_hasActiveConfig(buffId, newLayer)

		if stillMatched then
			for _, config in ipairs(configs) do
				self:_playCloseAniAndAudio(config)
			end
		else
			self:_releaseMatched(uid, configs)
		end
	end
end

function FightBuffAiSiLinWingsEffect:_removeBuff(buffData)
	local uid = buffData.uid
	local buffId = buffData.buffId

	if not self:_getBuffConfig(buffId) then
		return
	end

	self._buffIdDict[uid] = buffId

	local oldLayer = self._buffLayerDict[uid] or -1

	self._buffLayerDict[uid] = nil

	if oldLayer < 0 then
		return
	end

	local configs = self:_getRangeConfigs(buffId, -1, oldLayer)

	self:_releaseMatched(uid, configs)
end

function FightBuffAiSiLinWingsEffect:_acquireMatched(uid, createConfig)
	if not self._matchedUidDict[uid] then
		self._matchedUidDict[uid] = true
		self._refCount = self._refCount + 1
	end

	if self._refCount == 1 and not self._effectWrap then
		self:_createEffect(createConfig)
	end
end

function FightBuffAiSiLinWingsEffect:_releaseMatched(uid, closeConfigs)
	if self._matchedUidDict[uid] then
		self._matchedUidDict[uid] = nil
		self._refCount = self._refCount - 1

		if self._refCount < 0 then
			self._refCount = 0
		end
	end

	if self._refCount == 0 then
		self:_removeEffect(closeConfigs)
	else
		for _, config in ipairs(closeConfigs) do
			self:_playCloseAniAndAudio(config)
		end
	end
end

function FightBuffAiSiLinWingsEffect:_createEffect(config)
	if not config then
		return
	end

	self._effectConfig = config

	local path = config.path
	local effectWrap

	if not string.nilorempty(config.hangPoint) then
		effectWrap = self.entity.effect:addHangEffect(path, config.hangPoint)

		effectWrap:setLocalPos(0, 0, 0)
	else
		effectWrap = self.entity.effect:addGlobalEffect(path)

		local posX, posY, posZ = transformhelper.getPos(self.entity.go.transform)

		effectWrap:setWorldPos(posX, posY, posZ)
	end

	FightRenderOrderMgr.instance:onAddEffectWrap(self.entityId, effectWrap)
	self.entity.buff:addLoopBuff(effectWrap)

	self._effectWrap = effectWrap
	self._wasHidden = false
	self._animatorPlayerDict = {}
	self._pendingAniList = {}
end

function FightBuffAiSiLinWingsEffect:_removeEffect(closeConfigs)
	local effectWrap = self._effectWrap

	if not effectWrap then
		return
	end

	self._effectWrap = nil
	self._effectConfig = nil
	self._animatorPlayerDict = {}
	self._wasHidden = false
	self._pendingAniList = {}

	if closeConfigs then
		for _, config in ipairs(closeConfigs) do
			self:_playCloseAni(config.closeAniName, config.aniPath, effectWrap)

			if config.closeAudio and config.closeAudio ~= 0 then
				AudioMgr.instance:trigger(config.closeAudio)
			end
		end
	end

	local bgConfig = self:_getBgConfig()

	if bgConfig and not string.nilorempty(bgConfig.aniName) then
		self:_playCloseAni(bgConfig.aniName, bgConfig.aniPath, effectWrap)
	end

	self:com_registTimer(self._delayRemoveEffect, CloseEffectRemoveDelay, effectWrap)
end

function FightBuffAiSiLinWingsEffect:_delayRemoveEffect(effectWrap)
	self:_doRemoveEffect(effectWrap)
end

function FightBuffAiSiLinWingsEffect:_doRemoveEffect(effectWrap)
	if not effectWrap then
		return
	end

	self.entity.buff:removeLoopBuff(effectWrap)
	self.entity.effect:removeEffect(effectWrap)
	FightRenderOrderMgr.instance:onRemoveEffectWrap(self.entityId, effectWrap)
end

function FightBuffAiSiLinWingsEffect:_playAniAndAudio(config)
	if config.audio and config.audio ~= 0 then
		AudioMgr.instance:trigger(config.audio)
	end

	self:_playAni(config.aniName, config.aniPath, self._effectWrap)
end

function FightBuffAiSiLinWingsEffect:_playCloseAniAndAudio(config)
	if config.closeAudio and config.closeAudio ~= 0 then
		AudioMgr.instance:trigger(config.closeAudio)
	end

	self:_playCloseAni(config.closeAniName, config.aniPath, self._effectWrap)
end

function FightBuffAiSiLinWingsEffect:_getAniGO(aniPath, effectWrap)
	if not effectWrap or gohelper.isNil(effectWrap.effectGO) then
		return nil
	end

	if string.nilorempty(aniPath) then
		return effectWrap.effectGO
	end

	return gohelper.findChild(effectWrap.effectGO, aniPath)
end

function FightBuffAiSiLinWingsEffect:_getAnimatorPlayer(aniPath, effectWrap)
	local key = aniPath or ""
	local cached = self._animatorPlayerDict[key]

	if cached then
		return cached
	end

	local aniGO = self:_getAniGO(aniPath, effectWrap)

	if not aniGO then
		return nil
	end

	local animatorPlayer = gohelper.onceAddComponent(aniGO, gohelper.Type_Animator)

	if animatorPlayer then
		self._animatorPlayerDict[key] = animatorPlayer
	end

	return animatorPlayer
end

function FightBuffAiSiLinWingsEffect:_playAni(aniName, aniPath, effectWrap)
	if string.nilorempty(aniName) then
		return
	end

	effectWrap = effectWrap or self._effectWrap

	if not effectWrap then
		return
	end

	if gohelper.isNil(effectWrap.effectGO) then
		table.insert(self._pendingAniList, {
			aniName = aniName,
			aniPath = aniPath
		})

		return
	end

	self:com_registTimer(self._doPlayAni, 0, {
		aniName = aniName,
		aniPath = aniPath,
		effectWrap = effectWrap
	})
end

function FightBuffAiSiLinWingsEffect:_doPlayAni(param)
	local effectWrap = param.effectWrap

	if not effectWrap or gohelper.isNil(effectWrap.effectGO) then
		return
	end

	if self._effectWrap ~= effectWrap then
		return
	end

	local animatorPlayer = self:_getAnimatorPlayer(param.aniPath, effectWrap)

	if animatorPlayer then
		animatorPlayer:Play(param.aniName, 0, 0)
	end
end

function FightBuffAiSiLinWingsEffect:_playCloseAni(aniName, aniPath, effectWrap)
	if string.nilorempty(aniName) then
		return
	end

	if not effectWrap or gohelper.isNil(effectWrap.effectGO) then
		return
	end

	self:com_registTimer(self._doPlayCloseAni, 0, {
		aniName = aniName,
		aniPath = aniPath,
		effectWrap = effectWrap
	})
end

function FightBuffAiSiLinWingsEffect:_doPlayCloseAni(param)
	local effectWrap = param.effectWrap

	if not effectWrap or gohelper.isNil(effectWrap.effectGO) then
		return
	end

	local aniGO = self:_getAniGO(param.aniPath, effectWrap)

	if not aniGO then
		return
	end

	local animatorPlayer = gohelper.onceAddComponent(aniGO, gohelper.Type_Animator)

	if animatorPlayer then
		animatorPlayer:Play(param.aniName, 0, 0)
	end
end

function FightBuffAiSiLinWingsEffect:onEntityEffectLoaded(entityId, effectWrap)
	if entityId ~= self.entityId then
		return
	end

	if self._effectWrap ~= effectWrap then
		return
	end

	if #self._pendingAniList > 0 then
		local pending = self._pendingAniList

		self._pendingAniList = {}

		for _, entry in ipairs(pending) do
			self:_playAni(entry.aniName, entry.aniPath, effectWrap)
		end
	end
end

function FightBuffAiSiLinWingsEffect:onSetBuffEffectVisible(entityId, visible, sign)
	if entityId ~= self.entityId then
		return
	end

	if not self._effectWrap then
		return
	end

	if visible then
		if self._wasHidden then
			for uid, _ in pairs(self._matchedUidDict) do
				local layer = self._buffLayerDict[uid]
				local buffId = self._buffIdDict[uid]

				if buffId and layer then
					local configs = self:_getRangeConfigs(buffId, 0, layer)

					for _, config in ipairs(configs) do
						if not string.nilorempty(config.loopAniName) then
							self:_playAni(config.loopAniName, config.aniPath)
						end
					end
				end
			end

			local bgConfig = self:_getBgConfig()

			if bgConfig and not string.nilorempty(bgConfig.loopAniName) then
				self:_playAni(bgConfig.loopAniName, bgConfig.aniPath)
			end

			self._wasHidden = false
		end
	else
		self._wasHidden = true
	end
end

function FightBuffAiSiLinWingsEffect:onDestructor()
	if self._effectWrap then
		self:_doRemoveEffect(self._effectWrap)
	end

	self._effectWrap = nil
	self._effectConfig = nil
	self._animatorPlayerDict = {}
	self._pendingAniList = {}
	self._matchedUidDict = {}
	self._buffLayerDict = {}
	self._buffIdDict = {}
	self._refCount = 0
	self._wasHidden = false
end

return FightBuffAiSiLinWingsEffect
