-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingResultViewContainer.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingResultViewContainer", package.seeall)

local AislingResultViewContainer = class("AislingResultViewContainer", BaseViewContainer)

function AislingResultViewContainer:buildViews()
	local views = {}

	table.insert(views, AislingResultView.New())

	return views
end

return AislingResultViewContainer
