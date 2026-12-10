-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterLevelViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterLevelViewContainer", package.seeall)

local TacOuterLevelViewContainer = class("TacOuterLevelViewContainer", BaseViewContainer)

function TacOuterLevelViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterLevelView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function TacOuterLevelViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		return {
			NavigateButtonsView.New({
				true,
				true,
				false
			})
		}
	end
end

return TacOuterLevelViewContainer
