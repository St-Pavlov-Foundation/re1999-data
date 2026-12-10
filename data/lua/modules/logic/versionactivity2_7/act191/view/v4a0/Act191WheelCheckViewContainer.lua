-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelCheckViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelCheckViewContainer", package.seeall)

local Act191WheelCheckViewContainer = class("Act191WheelCheckViewContainer", BaseViewContainer)

function Act191WheelCheckViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191WheelCheckView.New())

	return views
end

return Act191WheelCheckViewContainer
