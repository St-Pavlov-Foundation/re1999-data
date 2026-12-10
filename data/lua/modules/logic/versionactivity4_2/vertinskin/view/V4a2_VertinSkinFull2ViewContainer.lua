-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinFull2ViewContainer.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinFull2ViewContainer", package.seeall)

local V4a2_VertinSkinFull2ViewContainer = class("V4a2_VertinSkinFull2ViewContainer", V4a2_VertinSkinBaseViewContainer)

function V4a2_VertinSkinFull2ViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_VertinSkinFull2View.New())
	table.insert(views, V4a2_VertinSkinTaskView.New())

	return views
end

return V4a2_VertinSkinFull2ViewContainer
