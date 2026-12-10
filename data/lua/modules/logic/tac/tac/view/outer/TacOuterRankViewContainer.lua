-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRankViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterRankViewContainer", package.seeall)

local TacOuterRankViewContainer = class("TacOuterRankViewContainer", BaseViewContainer)

function TacOuterRankViewContainer:buildViews()
	local views = {}

	self:buildScrollViews()
	table.insert(views, self.scrollView)
	table.insert(views, TacOuterRankView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function TacOuterRankViewContainer:buildScrollViews()
	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "root/#scroll_playerRank"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam.prefabUrl = "root/#go_rankItem"
	scrollParam.cellClass = TacOuterRankItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 1
	scrollParam.cellWidth = 1660
	scrollParam.cellHeight = 142
	scrollParam.cellSpaceH = 0
	scrollParam.cellSpaceV = 14
	scrollParam.startSpace = 0
	scrollParam.frameUpdateMs = 100

	local animationDelayTimes = {}

	for i = 1, 6 do
		local delayTime = (i - 1) * 0.06

		animationDelayTimes[i] = delayTime
	end

	self.scrollView = LuaListScrollViewWithAnimator.New(TacOuterRankModel.instance, scrollParam, animationDelayTimes)
end

function TacOuterRankViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		return {
			NavigateButtonsView.New({
				true,
				true,
				false
			})
		}
	end
end

return TacOuterRankViewContainer
