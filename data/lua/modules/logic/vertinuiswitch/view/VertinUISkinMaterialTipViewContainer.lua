-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISkinMaterialTipViewContainer.lua

module("modules.logic.vertinuiswitch.view.VertinUISkinMaterialTipViewContainer", package.seeall)

local VertinUISkinMaterialTipViewContainer = class("VertinUISkinMaterialTipViewContainer", BaseViewContainer)

function VertinUISkinMaterialTipViewContainer:buildViews()
	local views = {}

	table.insert(views, VertinUISkinMaterialTipView.New())
	table.insert(views, VertinUISkinMaterialTipViewBanner.New())

	return views
end

return VertinUISkinMaterialTipViewContainer
