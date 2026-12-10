-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelViewContainer", package.seeall)

local Act191WheelViewContainer = class("Act191WheelViewContainer", BaseViewContainer)

function Act191WheelViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191WheelView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function Act191WheelViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		return {
			self.navigateView
		}
	end
end

return Act191WheelViewContainer
