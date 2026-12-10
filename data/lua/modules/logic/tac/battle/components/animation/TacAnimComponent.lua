-- chunkname: @modules/logic/tac/battle/components/animation/TacAnimComponent.lua

module("modules.logic.tac.battle.components.animation.TacAnimComponent", package.seeall)

local TacAnimComponent = class("TacAnimComponent", QComponent)
local AnimClipId = UnityEngine.Shader.PropertyToID("_AnimClip")
local AnimTimeId = UnityEngine.Shader.PropertyToID("_AnimTime")

function TacAnimComponent:onInitData()
	self._stateHashes = {}
	self.animationDurations = {}
	self._nextAnimationHandle = 0

	local gameObject = self.parent.gameObject

	if gameObject:isGpuAnim() then
		self._gpuPropertyValue = Vector4.New()

		self:_initGpuAnim()

		return
	end

	self._animator = gameObject:getSpriteTransform():GetComponent("Animator")

	if not self._animator then
		logError("[TacAnimComponent] 棋子 sprite 节点缺少 Animator: " .. tostring(self.parent.data.chessType))

		return
	end

	self._animator.enabled = false

	for _, animState in pairs(TacBattleAssetEnum.AnimState) do
		self.animationDurations[animState] = GameUtil.getMotionDuration(self._animator, animState)
	end
end

function TacAnimComponent:onEnable()
	self._locomotionState = TacBattleAssetEnum.AnimState.Idle
	self._playSpeed = 1
	self._isDead = false
	self._gpuStartTime = 0
	self._gpuSpeed = 1

	if not self._gpuActions and not self._animator then
		return
	end

	self:_requestState(TacBattleAssetEnum.AnimState.Idle, true)
	self:_applyDesiredState()

	local gameObject = self.parent.gameObject

	if self._animator then
		self._animator:Update(0)
	else
		gameObject:flushMaterialPropertyBlock()
	end

	gameObject:cacheHitFeedbackGeometry()
end

function TacAnimComponent:onDisable()
	self:stopRunAnimation()
	self:_cancelAnimationComplete()

	self._currentState = nil
	self._desiredState = nil
	self._restartDesiredState = nil
	self._desiredStartTimeS = nil
	self._lastAnimationTimeS = nil
	self._locomotionState = nil
	self._activeAnimationHandle = nil
	self._runAnimationHandle = nil
	self._playSpeed = nil
	self._isDead = nil
	self._gpuAction = nil
	self._gpuStartTime = nil
	self._gpuSpeed = nil
	self._gpuFlipX = nil
end

function TacAnimComponent:onRelease()
	self._animator = nil
	self._stateHashes = nil
	self.animationDurations = nil
	self._nextAnimationHandle = nil
	self._gpuActions = nil
	self._gpuPropertyValue = nil
end

function TacAnimComponent:_initGpuAnim()
	local chessRes = self.world.resMgr:getChessRes(self.parent.data.chessType)

	self._gpuActions = chessRes.actions

	for animState, duration in pairs(chessRes.durations) do
		self.animationDurations[animState] = duration
	end
end

function TacAnimComponent:nativeUpdateAnimation(dt)
	if self._gpuActions then
		self:_refreshLocomotionState()

		if self._restartDesiredState or self._currentState ~= self._desiredState then
			self:_applyDesiredState()
		end

		if self._gpuFlipX ~= self.parent.data.flipX or self._gpuSpeed ~= self._playSpeed then
			self:_syncGpuPlayback()
		end

		return
	end

	if not self._animator then
		return
	end

	self:_refreshLocomotionState()
	self:_applyDesiredState()

	local now = self:_getAnimTime()
	local elapsedS = math.max(0, now - (self._lastAnimationTimeS or now))

	self._lastAnimationTimeS = now

	self._animator:Update(elapsedS * self._playSpeed)
end

function TacAnimComponent:playAnimation(animState, completeCallback, completeObj, playSpeed, elapsedS)
	if self._isDead then
		return
	end

	self:_cancelAnimationComplete()

	self._nextAnimationHandle = self._nextAnimationHandle + 1

	local handle = self._nextAnimationHandle

	self._activeAnimationHandle = handle
	self._playSpeed = playSpeed or 1

	if animState == TacBattleAssetEnum.AnimState.Death then
		self._isDead = true
	end

	self:_requestState(animState, true)

	elapsedS = math.max(0, elapsedS or 0)

	if self._playSpeed > 0 then
		self._desiredStartTimeS = self._desiredStartTimeS - elapsedS / self._playSpeed
	end

	if completeCallback then
		self._animationCompleteCallback = completeCallback
		self._animationCompleteObj = completeObj

		local remainingS = math.max(0, self.animationDurations[animState] - elapsedS) / self._playSpeed

		self:runDelay(self._onAnimationComplete, self, remainingS)
	end

	return handle
end

function TacAnimComponent:playRunAnimation()
	self._runAnimationHandle = self:playAnimation(TacBattleAssetEnum.AnimState.Run)
end

function TacAnimComponent:stopRunAnimation()
	if not self._runAnimationHandle then
		return
	end

	local handle = self._runAnimationHandle

	self._runAnimationHandle = nil

	self:stopAnimation(handle)
end

function TacAnimComponent:stopAnimation(handle)
	if self._activeAnimationHandle ~= handle then
		return
	end

	self:_cancelAnimationComplete()

	self._activeAnimationHandle = nil
	self._playSpeed = 1

	if self._isDead then
		return
	end

	self:_refreshLocomotionState()
end

function TacAnimComponent:_onAnimationComplete()
	local completeCallback = self._animationCompleteCallback
	local completeObj = self._animationCompleteObj

	self._animationCompleteCallback = nil
	self._animationCompleteObj = nil
	self._activeAnimationHandle = nil
	self._playSpeed = 1

	if not self._isDead then
		self:_refreshLocomotionState()
	end

	completeCallback(completeObj)
end

function TacAnimComponent:_cancelAnimationComplete()
	if not self._animationCompleteCallback then
		return
	end

	self:cancelTask(self._onAnimationComplete, self)

	self._animationCompleteCallback = nil
	self._animationCompleteObj = nil
end

function TacAnimComponent:_refreshLocomotionState()
	local move = self.parent.move
	local isMoving = move._isMoving and move:isMoving()

	self._locomotionState = isMoving and TacBattleAssetEnum.AnimState.Run or TacBattleAssetEnum.AnimState.Idle

	if not self._activeAnimationHandle and not self._isDead then
		self:_requestState(self._locomotionState)
	end
end

function TacAnimComponent:_requestState(animState, restart)
	if self._desiredState ~= animState or restart then
		self._desiredState = animState
		self._restartDesiredState = restart == true
		self._desiredStartTimeS = self:_getAnimTime()
	end
end

function TacAnimComponent:_applyDesiredState()
	local animState = self._desiredState

	if not animState or not self._restartDesiredState and self._currentState == animState then
		return
	end

	if self._gpuActions then
		self:_applyGpuState(animState)

		return
	end

	local stateHash = self._stateHashes[animState]

	if not stateHash then
		stateHash = UnityEngine.Animator.StringToHash(animState)
		self._stateHashes[animState] = stateHash
	end

	if not self._animator:HasState(0, stateHash) then
		return
	end

	local now = self:_getAnimTime()
	local elapsedS = math.max(0, now - self._desiredStartTimeS) * self._playSpeed
	local durationS = self.animationDurations[animState]
	local normalizedTime = durationS and durationS > 0 and elapsedS / durationS or 0

	self._animator:Play(stateHash, 0, normalizedTime)

	self._lastAnimationTimeS = now
	self._currentState = animState
	self._restartDesiredState = false
end

function TacAnimComponent:_applyGpuState(animState)
	local action = self._gpuActions[animState]

	if not action then
		return
	end

	self._gpuAction = action
	self._gpuStartTime = self._desiredStartTimeS
	self._gpuSpeed = self._playSpeed
	self._currentState = animState
	self._restartDesiredState = false

	self:_flushGpuPropertyBlock()
end

function TacAnimComponent:_syncGpuPlayback()
	if not self._gpuAction then
		return
	end

	local dirty = false
	local flipX = self.parent.data.flipX

	if self._gpuFlipX ~= flipX then
		self._gpuFlipX = flipX
		dirty = true
	end

	if self._gpuSpeed ~= self._playSpeed then
		local now = self:_getAnimTime()
		local speed = self._playSpeed

		if speed > 0 then
			self._gpuStartTime = now - (now - self._gpuStartTime) * self._gpuSpeed / speed
		end

		self._gpuSpeed = speed
		dirty = true
	end

	if dirty then
		self:_flushGpuPropertyBlock()
	end
end

function TacAnimComponent:_flushGpuPropertyBlock()
	local action = self._gpuAction
	local gameObject = self.parent.gameObject
	local propertyBlock = gameObject.materialPropertyBlock
	local propertyValue = self._gpuPropertyValue

	self._gpuFlipX = self.parent.data.flipX

	propertyValue:Set(action.start, action.count, action.loop and 1 or 0, self._gpuFlipX and 1 or 0)
	propertyBlock:SetVector(AnimClipId, propertyValue)
	propertyValue:Set(self._gpuStartTime, self._gpuSpeed, 0, 0)
	propertyBlock:SetVector(AnimTimeId, propertyValue)
	gameObject:markMaterialPropertyBlockDirty()
end

function TacAnimComponent:_getAnimTime()
	return self.world.simulation.elapsedTime
end

return TacAnimComponent
