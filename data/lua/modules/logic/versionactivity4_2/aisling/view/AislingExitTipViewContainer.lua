-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingExitTipViewContainer.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingExitTipViewContainer", package.seeall)

local AislingExitTipViewContainer = class("AislingExitTipViewContainer", BaseViewContainer)

function AislingExitTipViewContainer:buildViews()
	local views = {}

	table.insert(views, AislingExitTipView.New())

	return views
end

return AislingExitTipViewContainer
