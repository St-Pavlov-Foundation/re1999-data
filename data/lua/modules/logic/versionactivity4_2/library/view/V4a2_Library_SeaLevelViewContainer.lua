-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaLevelViewContainer.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaLevelViewContainer", package.seeall)

local V4a2_Library_SeaLevelViewContainer = class("V4a2_Library_SeaLevelViewContainer", BaseViewContainer)

function V4a2_Library_SeaLevelViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_Library_SeaLevelView.New())
	table.insert(views, TabViewGroup.New(1, "root/#go_lefttop"))

	return views
end

function V4a2_Library_SeaLevelViewContainer:buildTabViews(tabContainerId)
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

return V4a2_Library_SeaLevelViewContainer
