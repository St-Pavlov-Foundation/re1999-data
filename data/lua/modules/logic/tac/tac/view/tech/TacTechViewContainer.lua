-- chunkname: @modules/logic/tac/tac/view/tech/TacTechViewContainer.lua

module("modules.logic.tac.tac.view.tech.TacTechViewContainer", package.seeall)

local TacTechViewContainer = class("TacTechViewContainer", BaseViewContainer)

function TacTechViewContainer:buildViews()
	local views = {}

	self:buildScrollViews()
	table.insert(views, TacTechView.New())
	table.insert(views, TabViewGroup.New(1, "root/#go_topleft"))
	table.insert(views, self.scrollView)

	return views
end

function TacTechViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		return {
			self.navigateView
		}
	end
end

function TacTechViewContainer:buildScrollViews()
	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "root/#scroll_list"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam.prefabUrl = "root/#scroll_list/Viewport/#go_content/#go_skillItem"
	scrollParam.cellClass = TacOuterTechPropItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 4
	scrollParam.cellWidth = 460
	scrollParam.cellHeight = 680
	scrollParam.cellSpaceH = 0
	scrollParam.cellSpaceV = 0
	scrollParam.startSpace = 0
	scrollParam.frameUpdateMs = 100

	local animationDelayTimes = {}

	for i = 1, 8 do
		local delayTime = (i - 1) * 0.06

		animationDelayTimes[i] = delayTime
	end

	self.scrollView = LuaListScrollViewWithAnimator.New(TacOuterTechModel.instance, scrollParam, animationDelayTimes)
end

function TacTechViewContainer:setSetting(viewName, viewSetting)
	TacTechViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacTechViewContainer
