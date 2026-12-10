-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaGameViewContainer.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaGameViewContainer", package.seeall)

local V4a2_Library_SeaGameViewContainer = class("V4a2_Library_SeaGameViewContainer", BaseViewContainer)

function V4a2_Library_SeaGameViewContainer:buildViews()
	local views = {}

	self._gameView = V4a2_Library_SeaGameView.New()
	self._gameScene = V4a2_Library_SeaGameScene.New()

	table.insert(views, self._gameView)
	table.insert(views, self._gameScene)
	table.insert(views, TabViewGroup.New(1, "root/#go_lefttop"))

	return views
end

function V4a2_Library_SeaGameViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		self.navigateView:setOverrideClose(self._overrideCloseFunc, self)

		return {
			self.navigateView
		}
	end
end

function V4a2_Library_SeaGameViewContainer:_overrideCloseFunc()
	self._gameView:onPause()
	self._gameScene:onPause()
	V4a2_LibraryController.instance:openSeaPauseView()
end

function V4a2_Library_SeaGameViewContainer:onFrame(deltaTime, remainGameTime)
	self._gameScene:onFrame(deltaTime, remainGameTime)
end

function V4a2_Library_SeaGameViewContainer:setSceneRotate(angle, isLerp)
	self._gameScene:setSceneRotate(angle, isLerp)
end

function V4a2_Library_SeaGameViewContainer:onContinue()
	self._gameScene:onContinue()
end

function V4a2_Library_SeaGameViewContainer:onPause()
	self._gameScene:onPause()
end

return V4a2_Library_SeaGameViewContainer
