-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaPauseViewContainer.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaPauseViewContainer", package.seeall)

local V4a2_Library_SeaPauseViewContainer = class("V4a2_Library_SeaPauseViewContainer", BaseViewContainer)

function V4a2_Library_SeaPauseViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_Library_SeaPauseView.New())

	return views
end

return V4a2_Library_SeaPauseViewContainer
