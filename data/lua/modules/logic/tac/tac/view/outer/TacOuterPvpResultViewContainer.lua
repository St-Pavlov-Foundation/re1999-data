-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterPvpResultViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterPvpResultViewContainer", package.seeall)

local TacOuterPvpResultViewContainer = class("TacOuterPvpResultViewContainer", BaseViewContainer)

function TacOuterPvpResultViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterPvpResultView.New())

	return views
end

return TacOuterPvpResultViewContainer
