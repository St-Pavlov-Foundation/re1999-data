-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingLevelViewContainer.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingLevelViewContainer", package.seeall)

local AislingLevelViewContainer = class("AislingLevelViewContainer", BaseViewContainer)

function AislingLevelViewContainer:buildViews()
	local views = {}

	table.insert(views, AislingLevelView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function AislingLevelViewContainer:buildTabViews(tabContainerId)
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

function AislingLevelViewContainer:onContainerInit()
	local actId = AislingModel.instance:getActId()

	ActivityEnterMgr.instance:enterActivity(actId)
	ActivityRpc.instance:sendActivityNewStageReadRequest({
		actId
	})
end

return AislingLevelViewContainer
