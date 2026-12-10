-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzGameViewContainer.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzGameViewContainer", package.seeall)

local NgqzGameViewContainer = class("NgqzGameViewContainer", BaseViewContainer)

function NgqzGameViewContainer:buildViews()
	return {
		NgqzGameView.New(),
		TabViewGroup.New(1, "#go_Root/#go_topleft")
	}
end

function NgqzGameViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self._navigateButtonsView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		self._navigateButtonsView:setOverrideClose(self._overrideClose, self)

		return {
			self._navigateButtonsView
		}
	end
end

function NgqzGameViewContainer:_overrideClose()
	NgqzController.instance:lockMoveInput(true)
	GameFacade.showMessageBox(MessageBoxIdDefine.Act176PuzzleMazeQuitGame, MsgBoxEnum.BoxType.Yes_No, self._endYesCallback, self._endNoCallback, nil, self, self, nil)
end

function NgqzGameViewContainer:_endYesCallback()
	NgqzController.instance:lockMoveInput(false)
	NgqzController.instance:reportGameEnd(StatEnum.Result.Exit)
	self:closeThis()
end

function NgqzGameViewContainer:_endNoCallback()
	NgqzController.instance:lockMoveInput(false)
end

return NgqzGameViewContainer
