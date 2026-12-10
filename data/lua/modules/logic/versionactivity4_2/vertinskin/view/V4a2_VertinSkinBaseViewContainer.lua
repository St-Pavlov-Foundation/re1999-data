-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinBaseViewContainer.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinBaseViewContainer", package.seeall)

local V4a2_VertinSkinBaseViewContainer = class("V4a2_VertinSkinBaseViewContainer", BaseViewContainer)

function V4a2_VertinSkinBaseViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_VertinSkinBaseView.New())

	return views
end

return V4a2_VertinSkinBaseViewContainer
