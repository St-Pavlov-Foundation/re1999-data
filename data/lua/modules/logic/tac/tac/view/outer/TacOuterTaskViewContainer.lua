-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTaskViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterTaskViewContainer", package.seeall)

local TacOuterTaskViewContainer = class("TacOuterTaskViewContainer", BaseViewContainer)

function TacOuterTaskViewContainer:buildViews()
	local views = {}

	self:buildScrollViews()
	table.insert(views, self.scrollView)
	table.insert(views, TacOuterTaskView.New())
	table.insert(views, TabViewGroup.New(1, "#go_lefttop"))

	return views
end

function TacOuterTaskViewContainer:buildScrollViews()
	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "#scroll_TaskList"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromRes
	scrollParam.prefabUrl = self._viewSetting.otherRes[1]
	scrollParam.cellClass = TacOuterTaskItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 1
	scrollParam.cellWidth = 1152
	scrollParam.cellHeight = 166
	scrollParam.cellSpaceH = 0
	scrollParam.cellSpaceV = 0
	scrollParam.startSpace = 0
	scrollParam.frameUpdateMs = 100

	local animationDelayTimes = {}

	for i = 1, 6 do
		local delayTime = (i - 1) * 0.06

		animationDelayTimes[i] = delayTime
	end

	self.scrollView = LuaListScrollViewWithAnimator.New(TacOuterTaskModel.instance, scrollParam, animationDelayTimes)
end

function TacOuterTaskViewContainer:buildTabViews(tabContainerId)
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

return TacOuterTaskViewContainer
