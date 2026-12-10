-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzLevelViewContainer.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzLevelViewContainer", package.seeall)

local NgqzLevelViewContainer = class("NgqzLevelViewContainer", BaseViewContainer)

function NgqzLevelViewContainer:buildViews()
	local views = {}

	table.insert(views, NgqzLevelView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function NgqzLevelViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self._navigateButtonsView = NavigateButtonsView.New({
			true,
			true,
			false
		})

		return {
			self._navigateButtonsView
		}
	end
end

function NgqzLevelViewContainer:onContainerInit()
	local actId = NgqzController.instance:getActId()

	ActivityEnterMgr.instance:enterActivity(actId)
	ActivityRpc.instance:sendActivityNewStageReadRequest({
		actId
	})
end

return NgqzLevelViewContainer
