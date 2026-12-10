-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryEggViewContainer.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryEggViewContainer", package.seeall)

local V4A2_RoleStoryEggViewContainer = class("V4A2_RoleStoryEggViewContainer", BaseViewContainer)

function V4A2_RoleStoryEggViewContainer:buildViews()
	local views = {}

	table.insert(views, V4A2_RoleStoryEggView.New())

	return views
end

return V4A2_RoleStoryEggViewContainer
