-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelGetViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelGetViewContainer", package.seeall)

local Act191WheelGetViewContainer = class("Act191WheelGetViewContainer", BaseViewContainer)

function Act191WheelGetViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191WheelGetView.New())

	return views
end

return Act191WheelGetViewContainer
