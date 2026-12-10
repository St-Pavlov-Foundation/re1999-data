-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryGameViewContainer.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryGameViewContainer", package.seeall)

local V4A2_RoleStoryGameViewContainer = class("V4A2_RoleStoryGameViewContainer", BaseViewContainer)

function V4A2_RoleStoryGameViewContainer:buildViews()
	local views = {}

	self.gameView = V4A2_RoleStoryGameView.New()

	table.insert(views, self.gameView)
	table.insert(views, NecrologistStoryCommonView.New("root/#go_topright"))
	table.insert(views, TabViewGroup.New(1, "root/#go_topleft"))

	return views
end

function V4A2_RoleStoryGameViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		local navView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		return {
			navView
		}
	end
end

return V4A2_RoleStoryGameViewContainer
