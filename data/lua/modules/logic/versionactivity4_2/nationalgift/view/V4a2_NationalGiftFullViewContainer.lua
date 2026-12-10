-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftFullViewContainer.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftFullViewContainer", package.seeall)

local V4a2_NationalGiftFullViewContainer = class("V4a2_NationalGiftFullViewContainer", NationalGiftFullViewContainer)

function V4a2_NationalGiftFullViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_NationalGiftFullView.New())

	return views
end

return V4a2_NationalGiftFullViewContainer
