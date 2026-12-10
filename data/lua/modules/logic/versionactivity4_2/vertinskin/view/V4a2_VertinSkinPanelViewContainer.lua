-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinPanelViewContainer.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinPanelViewContainer", package.seeall)

local V4a2_VertinSkinPanelViewContainer = class("V4a2_VertinSkinPanelViewContainer", V4a2_VertinSkinBaseViewContainer)

function V4a2_VertinSkinPanelViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_VertinSkinPanelView.New())
	table.insert(views, V4a2_VertinSkinClaimView.New())

	return views
end

return V4a2_VertinSkinPanelViewContainer
