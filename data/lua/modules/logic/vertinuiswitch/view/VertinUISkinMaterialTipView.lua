-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISkinMaterialTipView.lua

module("modules.logic.vertinuiswitch.view.VertinUISkinMaterialTipView", package.seeall)

local VertinUISkinMaterialTipView = class("VertinUISkinMaterialTipView", MainSceneSkinMaterialTipView)

function VertinUISkinMaterialTipView:onClickModalMask()
	self:closeThis()
end

return VertinUISkinMaterialTipView
