-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinFullViewContainer.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinFullViewContainer", package.seeall)

local V4a2_VertinSkinFullViewContainer = class("V4a2_VertinSkinFullViewContainer", V4a2_VertinSkinBaseViewContainer)

function V4a2_VertinSkinFullViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_VertinSkinFullView.New())
	table.insert(views, V4a2_VertinSkinTaskView.New())

	return views
end

return V4a2_VertinSkinFullViewContainer
