-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaResultViewContainer.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaResultViewContainer", package.seeall)

local V4a2_Library_SeaResultViewContainer = class("V4a2_Library_SeaResultViewContainer", BaseViewContainer)

function V4a2_Library_SeaResultViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_Library_SeaResultView.New())

	return views
end

return V4a2_Library_SeaResultViewContainer
