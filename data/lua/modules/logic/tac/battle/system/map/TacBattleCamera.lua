-- chunkname: @modules/logic/tac/battle/system/map/TacBattleCamera.lua

module("modules.logic.tac.battle.system.map.TacBattleCamera", package.seeall)

local TacBattleCamera = class("TacBattleCamera", QComponent)

function TacBattleCamera:onInitData()
	self.battleCameraSize = 26
	self.transitionCameraSize = 30

	local mapMgr = self.world.mapMgr
	local projection = self.world.projection

	self._defaultCameraSize = mapMgr.referenceHeight * mapMgr.pixelToWorldScale / 2
	self._referenceCameraSize = self._defaultCameraSize
	self.cameraForwardX = 0
	self.cameraForwardY = -projection.projectionSin
	self.cameraForwardZ = projection.projectionCos
	self._cameraTweenId = nil
	self._cameraTrace = nil
	self._traceBasePosition = nil
	self._traceBaseRotation = nil
end

function TacBattleCamera:onRegister()
	self:addEventCb(GameGlobalMgr.instance, GameStateEvent.OnScreenResize, self._onScreenResize, self)
	self:addEventCb(self.world, TacBattleEvent.OnBattlePrepare_TacBattle, self._onBattlePrepare, self)
	self:addEventCb(self.world, TacBattleEvent.OnBattleEnd_TacBattle, self._onBattleEnd, self)

	local cameraTrace = CameraMgr.instance:getCameraTrace()
	local cameraTraceTransform = CameraMgr.instance:getCameraTraceGO().transform
	local cameraTransform = CameraMgr.instance:getMainCameraTrs()
	local camera = CameraMgr.instance:getMainCamera()

	self._cameraTrace = cameraTrace
	self._prevTraceCompEnabled = cameraTrace.enabled
	self._prevEnableTrace = cameraTrace.EnableTrace
	self._prevTraceLocalPosition = cameraTraceTransform.localPosition
	self._prevTraceLocalRotation = cameraTraceTransform.localRotation
	self._prevCameraLocalPosition = cameraTransform.localPosition
	self._prevCameraLocalRotation = cameraTransform.localRotation
	self._prevOrthographic = camera.orthographic
	self._prevOrthographicSize = camera.orthographicSize
	self._referenceCameraSize = self._defaultCameraSize

	self:_refreshCamera(UnityEngine.Screen.width, UnityEngine.Screen.height)

	self._traceBasePosition = cameraTraceTransform.position
	self._traceBaseRotation = cameraTraceTransform.rotation
	cameraTrace.enabled = true

	self:stopShake()
end

function TacBattleCamera:onUnregister()
	self:_stopCameraTween()

	local cameraTrace = self._cameraTrace

	if not cameraTrace then
		return
	end

	self._cameraTrace = nil

	cameraTrace:StopShake()

	local cameraTraceTransform = CameraMgr.instance:getCameraTraceGO().transform
	local cameraTransform = CameraMgr.instance:getMainCameraTrs()
	local camera = CameraMgr.instance:getMainCamera()

	cameraTrace.enabled = self._prevTraceCompEnabled
	cameraTrace.EnableTrace = self._prevEnableTrace
	cameraTraceTransform.localPosition = self._prevTraceLocalPosition
	cameraTraceTransform.localRotation = self._prevTraceLocalRotation

	if not self._prevEnableTrace then
		cameraTrace:DisableTraceWithCurPos()
	end

	cameraTransform.localPosition = self._prevCameraLocalPosition
	cameraTransform.localRotation = self._prevCameraLocalRotation
	camera.orthographic = self._prevOrthographic
	camera.orthographicSize = self._prevOrthographicSize
end

function TacBattleCamera:onRelease()
	self._cameraTrace = nil
	self._traceBasePosition = nil
	self._traceBaseRotation = nil
	self._prevTraceLocalPosition = nil
	self._prevTraceLocalRotation = nil
	self._prevCameraLocalPosition = nil
	self._prevCameraLocalRotation = nil
end

function TacBattleCamera:playBattleCamera()
	self:_playCameraTween(self.battleCameraSize)
end

function TacBattleCamera:playTransitionCamera()
	self:_playCameraTween(self.transitionCameraSize)
end

function TacBattleCamera:restoreCamera(playAnimation)
	local size = self._defaultCameraSize

	if playAnimation then
		self:_playCameraTween(size)
	else
		self:_stopCameraTween()
		self:_onCameraTweenUpdate(size)
	end
end

function TacBattleCamera:shake(duration, magnitude, shakeType, decreaseRate, minMagnitude, maxMagnitude)
	self._cameraTrace:Shake(duration, magnitude, shakeType or 0, decreaseRate or 0.1, minMagnitude or 0.05, maxMagnitude or 0.3)
end

function TacBattleCamera:stopShake()
	self._cameraTrace:StopShake()
	self._cameraTrace:DisableTraceWithFixedParam(self._traceBasePosition, self._traceBaseRotation)
end

function TacBattleCamera:_onScreenResize(width, height)
	if width <= 0 or height <= 0 then
		return
	end

	self:_refreshCamera(width, height)
	self.world:dispatchEvent(TacBattleEvent.OnMapCameraChange_TacBattle)
end

function TacBattleCamera:_onBattlePrepare()
	if not self._cameraTweenId then
		self:playBattleCamera()
	end
end

function TacBattleCamera:_onBattleEnd()
	self:_stopCameraTween()
end

function TacBattleCamera:_playCameraTween(size)
	self:_stopCameraTween()

	self._cameraTweenId = ZProj.TweenHelper.DOTweenFloat(self._referenceCameraSize, size, 0.5, self._onCameraTweenUpdate, self._onCameraTweenComplete, self, size, EaseType.OutQuad)
end

function TacBattleCamera:_onCameraTweenUpdate(size)
	self._referenceCameraSize = size

	self:_refreshCameraSize(UnityEngine.Screen.width, UnityEngine.Screen.height)
	self.world:dispatchEvent(TacBattleEvent.OnMapCameraChange_TacBattle)
end

function TacBattleCamera:_onCameraTweenComplete(size)
	self._cameraTweenId = nil

	self:_onCameraTweenUpdate(size)
end

function TacBattleCamera:_stopCameraTween()
	if self._cameraTweenId then
		ZProj.TweenHelper.KillById(self._cameraTweenId, false)

		self._cameraTweenId = nil
	end
end

function TacBattleCamera:_refreshCameraSize(screenWidth, screenHeight)
	local visibleHeight = math.min(screenHeight, screenWidth * ZProj.ScreenAdaption.DesignHeight / ZProj.ScreenAdaption.DesignWidth)

	CameraMgr.instance:getMainCamera().orthographicSize = self._referenceCameraSize * screenHeight / visibleHeight
end

function TacBattleCamera:_refreshCamera(screenWidth, screenHeight)
	local mapMgr = self.world.mapMgr
	local projection = self.world.projection
	local cameraDistance = mapMgr.referenceWorldWidth
	local cameraTrace = CameraMgr.instance:getCameraTrace()
	local cameraTraceTransform = CameraMgr.instance:getCameraTraceGO().transform
	local cameraTransform = CameraMgr.instance:getMainCameraTrs()
	local camera = CameraMgr.instance:getMainCamera()

	cameraTrace.EnableTrace = false
	camera.orthographic = true

	self:_refreshCameraSize(screenWidth, screenHeight)
	transformhelper.setLocalPos(cameraTraceTransform, 0, 0, 0)
	transformhelper.setLocalRotation(cameraTraceTransform, 0, 0, 0)
	transformhelper.setLocalPos(cameraTransform, mapMgr.mapCenter.x, cameraDistance * projection.projectionSin, mapMgr.mapCenter.z - cameraDistance * projection.projectionCos)
	transformhelper.setLocalRotation(cameraTransform, projection.sceneTiltAngle, 0, 0)

	self.cameraForwardX, self.cameraForwardY, self.cameraForwardZ = transformhelper.getForward(cameraTransform)
end

return TacBattleCamera
