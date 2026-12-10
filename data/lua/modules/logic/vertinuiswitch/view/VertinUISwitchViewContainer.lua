-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISwitchViewContainer.lua

module("modules.logic.vertinuiswitch.view.VertinUISwitchViewContainer", package.seeall)

local VertinUISwitchViewContainer = class("VertinUISwitchViewContainer", BaseViewContainer)

function VertinUISwitchViewContainer:buildViews()
	local views = {}

	table.insert(views, VertinUISwitchView.New())

	return views
end

return VertinUISwitchViewContainer
