-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryTipViewContainer.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryTipViewContainer", package.seeall)

local V4A2_RoleStoryTipViewContainer = class("V4A2_RoleStoryTipViewContainer", BaseViewContainer)

function V4A2_RoleStoryTipViewContainer:buildViews()
	local views = {}

	table.insert(views, V4A2_RoleStoryTipView.New())

	return views
end

return V4A2_RoleStoryTipViewContainer
