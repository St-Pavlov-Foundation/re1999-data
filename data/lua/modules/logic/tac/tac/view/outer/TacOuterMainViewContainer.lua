-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterMainViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterMainViewContainer", package.seeall)

local TacOuterMainViewContainer = class("TacOuterMainViewContainer", BaseViewContainer)

function TacOuterMainViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterMainView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function TacOuterMainViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			true,
			false
		})

		return {
			self.navigateView
		}
	end
end

return TacOuterMainViewContainer
