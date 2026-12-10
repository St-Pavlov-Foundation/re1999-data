-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191BallEquipViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191BallEquipViewContainer", package.seeall)

local Act191BallEquipViewContainer = class("Act191BallEquipViewContainer", BaseViewContainer)

function Act191BallEquipViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191BallEquipView.New())

	return views
end

return Act191BallEquipViewContainer
