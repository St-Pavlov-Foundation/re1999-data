-- chunkname: @modules/logic/tac/battle/components/cue/TacActiveCue.lua

module("modules.logic.tac.battle.components.cue.TacActiveCue", package.seeall)

local TacActiveCue = class("TacActiveCue", QObject)

TacActiveCue.Type_EffectOrderContainer = typeof(ZProj.EffectOrderContainer)

function TacActiveCue:onInitData(resPath, removeCallback)
	self._resPath = resPath
	self._removeCallback = removeCallback

	local worldTransform = self.world.tacPoolMgr.cueWorldTransform

	self._go = gohelper.clone(self.world.resMgr:getCuePrefabByPath(resPath), self.world.tacPoolMgr.cueWorldGo)

	gohelper.setActive(self._go, false)

	self._transform = self._go.transform
	self._currentParent = worldTransform
	self._scale = nil
	self._flipped = false
	self._flipMode = nil
	self._playSpeed = 1
	self._particleMains = nil
	self._particleBaseSpeeds = nil

	local effectOrderContainer = self._go:GetComponent(TacActiveCue.Type_EffectOrderContainer)

	if effectOrderContainer then
		effectOrderContainer:SetBaseOrder(TacBattleEnum.SpriteSortingOrder.Default)
	end
end

function TacActiveCue:onSetData(cueType, actor, removeObj, cueId, radius, offsetX, position, playSpeed)
	local config = TacCueAsset[cueType]
	local gameObject = actor.gameObject
	local parentTransform = config.isFollowActorScale ~= false and gameObject.scaleEffectTransform or gameObject.noScaleEffectTransform

	self.cueType = cueType
	self._config = config
	self._id = cueId
	self._actor = actor
	self._parentTransform = parentTransform
	self._offsetX = offsetX or config.offsetX or 0
	self._removeObj = removeObj

	self:_syncParticleSpeed(math.max(0, playSpeed or 1))

	local isWorldAttached = config.durationPolicy == TacBattleAssetEnum.CueDurationPolicy.Duration and not config.isFollowFacing and (config.effectCueType == TacBattleAssetEnum.EffectCueType.Executed or gameObject.scaleEffectTransform == gameObject.transform)

	self._isWorldAttached = isWorldAttached

	local targetParent = isWorldAttached and self.world.tacPoolMgr.cueWorldTransform or parentTransform

	if self._currentParent ~= targetParent then
		self._transform:SetParent(targetParent, false)

		self._currentParent = targetParent
	end

	local scale = (radius or 1) / (config.baseRadius or 1)

	if config.isApplyHangScale then
		scale = scale * actor.data.config.hangScale
	end

	if isWorldAttached and config.isFollowActorScale ~= false then
		scale = scale * (actor.data.scale or 1)
	end

	self:_syncTransform(scale, self:_isFlipped())

	if position then
		transformhelper.setPos(self._transform, position.x, position.y, position.z)
	else
		self:_refreshPosition()
	end
end

function TacActiveCue:onRegister()
	if self._config.isFollowFacing then
		self.world.cueSystem:registerPresentationCue(self)
	end

	if self._config.durationPolicy == TacBattleAssetEnum.CueDurationPolicy.Duration then
		local duration = self._config.duration

		if self._playSpeed > 0 then
			duration = duration / self._playSpeed
		end

		self.world.cueSystem:registerDurationCue(self, self.world.simulation.elapsedTime + duration)
	end
end

function TacActiveCue:onEnable()
	gohelper.setActive(self._go, true)
end

function TacActiveCue:tickPresentation()
	local flipped = self:_isFlipped()

	if self._flipped ~= flipped then
		self:_syncTransform(self._scale, flipped)

		if self._offsetX ~= 0 or self._config.attachType == TacBattleAssetEnum.CueAttachType.Center then
			self:_refreshPosition()
		end
	end
end

function TacActiveCue:onUnregister()
	if self._presentationIndex then
		self.world.cueSystem:unregisterPresentationCue(self)
	end

	if self._durationIndex then
		self.world.cueSystem:unregisterDurationCue(self)
	end
end

function TacActiveCue:onDisable()
	gohelper.setActive(self._go, false)

	local worldTransform = self.world.tacPoolMgr.cueWorldTransform

	if self._currentParent ~= worldTransform then
		self._transform:SetParent(worldTransform, false)

		self._currentParent = worldTransform
	end

	self.cueType = nil
	self._config = nil
	self._id = nil
	self._actor = nil
	self._parentTransform = nil
	self._offsetX = nil
	self._removeObj = nil
	self._isWorldAttached = nil
	self._expireTimeS = nil
end

function TacActiveCue:onRelease()
	gohelper.destroy(self._go)

	self._go = nil
	self._transform = nil
	self._currentParent = nil
	self._scale = nil
	self._flipped = nil
	self._flipMode = nil
	self._playSpeed = nil
	self._particleMains = nil
	self._particleBaseSpeeds = nil
	self._resPath = nil
	self._config = nil
	self._removeCallback = nil
end

function TacActiveCue:_syncParticleSpeed(playSpeed)
	if self._playSpeed == playSpeed then
		return
	end

	local mains = self._particleMains
	local baseSpeeds = self._particleBaseSpeeds

	if not mains then
		mains = {}
		baseSpeeds = {}

		local particles = self._go:GetComponentsInChildren(gohelper.Type_ParticleSystem, true)

		if particles then
			for index = 0, particles.Length - 1 do
				local main = particles[index].main
				local luaIndex = index + 1

				mains[luaIndex] = main
				baseSpeeds[luaIndex] = main.simulationSpeed
			end
		end

		self._particleMains = mains
		self._particleBaseSpeeds = baseSpeeds
	end

	for index = 1, #mains do
		mains[index].simulationSpeed = baseSpeeds[index] * playSpeed
	end

	self._playSpeed = playSpeed
end

function TacActiveCue:_isFlipped()
	local config = self._config

	return config.flipMode ~= nil and self._actor:getForwardX() ~= (config.defaultForwardX or 1)
end

function TacActiveCue:_syncTransform(scale, flipped)
	local transform = self._transform
	local flipMode = self._config.flipMode
	local isMirrorX = flipMode == TacBattleAssetEnum.CueFlipMode.MirrorX
	local modeChanged = self._flipMode ~= flipMode
	local scaleChanged = self._scale ~= scale
	local flippedChanged = self._flipped ~= flipped

	if scaleChanged or modeChanged or flippedChanged and isMirrorX then
		local scaleX = isMirrorX and flipped and -scale or scale

		transformhelper.setLocalScale(transform, scaleX, scale, scale)
	end

	if modeChanged or flippedChanged and flipMode == TacBattleAssetEnum.CueFlipMode.RotateY then
		local rotY = flipMode == TacBattleAssetEnum.CueFlipMode.RotateY and flipped and 180 or 0

		transformhelper.setLocalRotation(transform, 0, rotY, 0)
	end

	self._scale = scale
	self._flipped = flipped
	self._flipMode = flipMode
end

function TacActiveCue:_refreshPosition()
	local transform = self._transform
	local config = self._config
	local offsetX = self._offsetX
	local depthOffset = config.cameraDepthOffset or 0
	local parentTransform = self._parentTransform
	local x, y, z

	if config.attachType == TacBattleAssetEnum.CueAttachType.Center then
		x, y, z = self._actor.gameObject:getSpriteCenterPositionXYZ()
	elseif not self._isWorldAttached and offsetX == 0 and depthOffset == 0 then
		transformhelper.setLocalPos(transform, 0, 0, 0)

		return
	elseif self._isWorldAttached then
		x, y, z = self._actor.data:getPosition()
	else
		x, y, z = transformhelper.getPos(parentTransform)
	end

	if offsetX ~= 0 then
		local scale = config.isFollowActorScale ~= false and (self._actor.data.scale or 1) or 1

		x = x + (self._flipped and -offsetX or offsetX) * scale
	end

	if depthOffset ~= 0 then
		local camera = self.world.camera

		x, y, z = x - camera.cameraForwardX * depthOffset, y - camera.cameraForwardY * depthOffset, z - camera.cameraForwardZ * depthOffset
	end

	transformhelper.setPos(transform, x, y, z)
end

function TacActiveCue:_onExpired()
	self._removeCallback(self._removeObj, self._id)
end

return TacActiveCue
