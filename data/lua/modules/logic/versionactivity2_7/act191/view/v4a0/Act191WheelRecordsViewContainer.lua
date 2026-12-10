-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelRecordsViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelRecordsViewContainer", package.seeall)

local Act191WheelRecordsViewContainer = class("Act191WheelRecordsViewContainer", BaseViewContainer)

function Act191WheelRecordsViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191WheelRecordsView.New())

	return views
end

return Act191WheelRecordsViewContainer
