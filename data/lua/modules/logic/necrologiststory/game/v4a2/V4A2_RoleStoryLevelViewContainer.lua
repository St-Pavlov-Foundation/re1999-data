-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryLevelViewContainer.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryLevelViewContainer", package.seeall)

local V4A2_RoleStoryLevelViewContainer = class("V4A2_RoleStoryLevelViewContainer", BaseViewContainer)

function V4A2_RoleStoryLevelViewContainer:buildViews()
	local views = {}

	table.insert(views, V4A2_RoleStoryLevelView.New())

	return views
end

return V4A2_RoleStoryLevelViewContainer
