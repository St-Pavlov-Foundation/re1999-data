-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaGameScene.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaGameScene", package.seeall)

local V4a2_Library_SeaGameScene = class("V4a2_Library_SeaGameScene", BaseView)

function V4a2_Library_SeaGameScene:onInitView()
	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaGameScene:addEvents()
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnQuitGame, self._onQuitGame, self)
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.onStartGame, self._onStartGame, self)
end

function V4a2_Library_SeaGameScene:removeEvents()
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnQuitGame, self._onQuitGame, self)
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.onStartGame, self._onStartGame, self)
end

function V4a2_Library_SeaGameScene:_editableInitView()
	self._lastGameTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.LastGameTime, true)
	self._lastGameSpeedMul = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.LastGameSpeedMul, true)
	self._actId = V4a2_LibrarySeaModel.instance:getActId()
end

function V4a2_Library_SeaGameScene:onOpen()
	local level = self.viewParam.level

	self._levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(level)

	local levelCo = self._levelMo:getConfig()

	self._levelSceneName = ResUrl.getV4a2LibrarySeaSceneRes(levelCo.res_video)
	self._levelSpeed = levelCo.speed
	self._gameSpeed = 0

	self:showSeaScene()
end

local IgnoreView = {
	[ViewName.GMToolView] = true,
	[ViewName.GMToolView2] = true
}

function V4a2_Library_SeaGameScene:_onStartGame()
	if self._animation then
		self._animation:Play()
	end

	if self._childAnimations then
		for _, ani in ipairs(self._childAnimations) do
			ani:Play()
		end
	end
end

function V4a2_Library_SeaGameScene:_onQuitGame()
	local actId = V4a1_LibraryController.instance:actId()

	if not ActivityHelper.isOpen(actId) then
		NavigateButtonsView.homeClick()

		return
	end

	for _, v in ipairs(self._openViewList) do
		if not IgnoreView[v.viewName] and v.viewName ~= self.viewName then
			if v.viewName == ViewName.V4a2_Library_SeaLevelView then
				if ActivityHelper.isOpen(self._actId) then
					if not v.viewParam then
						v.viewParam = {}
					end

					v.viewParam.quitGame = true

					ViewMgr.instance:openView(v.viewName, v.viewParam)
				end
			else
				ViewMgr.instance:openView(v.viewName, v.viewParam)
			end
		end
	end
end

function V4a2_Library_SeaGameScene:onPause()
	self:_setSpeed(0)
end

function V4a2_Library_SeaGameScene:onContinue()
	self:_setSpeed(self._gameSpeed)
end

function V4a2_Library_SeaGameScene:_setSpeed(speed)
	if self._curSpeed and self._curSpeed == speed then
		return
	end

	self._curSpeed = speed

	local aniClip = self._animation and self._animation.this:get(self._animation.clip.name)

	if not aniClip then
		return
	end

	aniClip.speed = speed or 1
end

function V4a2_Library_SeaGameScene:setSceneRotate(angle, isLerp)
	self._targetAngle = angle

	if not isLerp and self._seaSceneRotateRoot then
		transformhelper.setEulerAngles(self._seaSceneRotateRoot.transform, 0, 0, angle)
	end
end

function V4a2_Library_SeaGameScene:onFrame(deltaTime, remainGameTime)
	if self._seaSceneRotateRoot then
		transformhelper.setRotationLerp(self._seaSceneRotateRoot.transform, 0, 0, self._targetAngle or 0, deltaTime * 10)
	end

	self._remainGameTime = remainGameTime

	local speed

	if self._remainGameTime > self._lastGameTime then
		speed = self._levelSpeed
	else
		speed = self._levelSpeed * self._lastGameSpeedMul
	end

	if speed ~= self._gameSpeed then
		self._gameSpeed = speed

		self:_setSpeed(self._gameSpeed)
	end
end

function V4a2_Library_SeaGameScene:showSeaScene()
	local sceneObj = V4a1_LibraryController.instance:getSceneObj()
	local res = sceneObj.loader:getResource(self._levelSceneName)

	if res then
		self:_loadSceneFinish()
	else
		sceneObj.loader:makeSureLoaded({
			self._levelSceneName
		}, self._loadSceneFinish, self)
	end

	self:onPause()
end

local IgnoreViewName = {
	[ViewName.GuideView] = true,
	[ViewName.GuideView2] = true
}

function V4a2_Library_SeaGameScene:_loadSceneFinish()
	local sceneObj = V4a1_LibraryController.instance:getSceneObj()
	local root = sceneObj.go:getSeaRootGo()
	local res = sceneObj.loader:getResource(self._levelSceneName)

	self._seaSceneGO = gohelper.clone(res, root, "seaScene")

	gohelper.setActive(self._seaSceneGO, true)

	self._seaSceneRotateRoot = gohelper.findChild(self._seaSceneGO, "p")
	self._animation = self._seaSceneGO:GetComponent(gohelper.Type_Animation)
	self._childAnimations = self:getUserDataTb_()

	local childAnimations = self._seaSceneGO:GetComponentsInChildren(gohelper.Type_Animation, true)

	for i = 0, childAnimations.Length - 1 do
		self._childAnimations[i + 1] = childAnimations[i]

		childAnimations[i]:Stop()
	end

	self._animation:Stop()

	local viewList = JumpController.instance:getCurrentOpenedView()

	self._openViewList = {}

	for _, v in ipairs(viewList) do
		if v.viewName ~= self.viewName and not IgnoreViewName[v.viewName] then
			ViewMgr.instance:closeView(v.viewName)
			table.insert(self._openViewList, v)
		end
	end

	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.onEnterGame)
end

function V4a2_Library_SeaGameScene:onClose()
	gohelper.setActive(self._seaSceneGO, false)

	if self._seaSceneGO then
		gohelper.destroy(self._seaSceneGO)

		self._seaSceneGO = nil
	end
end

function V4a2_Library_SeaGameScene:onDestroyView()
	return
end

return V4a2_Library_SeaGameScene
