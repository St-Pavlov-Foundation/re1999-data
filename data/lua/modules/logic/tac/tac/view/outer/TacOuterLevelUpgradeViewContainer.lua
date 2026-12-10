-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterLevelUpgradeViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterLevelUpgradeViewContainer", package.seeall)

local TacOuterLevelUpgradeViewContainer = class("TacOuterLevelUpgradeViewContainer", BaseViewContainer)

function TacOuterLevelUpgradeViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterLevelUpgradeView.New())

	return views
end

return TacOuterLevelUpgradeViewContainer
