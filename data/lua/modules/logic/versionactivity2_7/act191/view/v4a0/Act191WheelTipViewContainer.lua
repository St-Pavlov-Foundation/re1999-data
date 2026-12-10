-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelTipViewContainer.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelTipViewContainer", package.seeall)

local Act191WheelTipViewContainer = class("Act191WheelTipViewContainer", BaseViewContainer)

function Act191WheelTipViewContainer:buildViews()
	local views = {}

	table.insert(views, Act191WheelTipView.New())

	return views
end

return Act191WheelTipViewContainer
