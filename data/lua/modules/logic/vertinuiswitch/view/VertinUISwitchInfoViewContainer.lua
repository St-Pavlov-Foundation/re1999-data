-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISwitchInfoViewContainer.lua

module("modules.logic.vertinuiswitch.view.VertinUISwitchInfoViewContainer", package.seeall)

local VertinUISwitchInfoViewContainer = class("VertinUISwitchInfoViewContainer", BaseViewContainer)

function VertinUISwitchInfoViewContainer:buildViews()
	local views = {}

	table.insert(views, VertinUISwitchInfoView.New())
	table.insert(views, VertinPlayerPreView.New())

	return views
end

return VertinUISwitchInfoViewContainer
