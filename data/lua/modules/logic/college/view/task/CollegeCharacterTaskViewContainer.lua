-- chunkname: @modules/logic/college/view/task/CollegeCharacterTaskViewContainer.lua

module("modules.logic.college.view.task.CollegeCharacterTaskViewContainer", package.seeall)

local CollegeCharacterTaskViewContainer = class("CollegeCharacterTaskViewContainer", BaseViewContainer)

function CollegeCharacterTaskViewContainer:buildViews()
	local views = {}
	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "#scroll_TaskList"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromRes
	scrollParam.prefabUrl = CollegeCharacterTaskItem.prefabPath
	scrollParam.cellClass = CollegeCharacterTaskItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 1
	scrollParam.cellWidth = 1160
	scrollParam.cellHeight = 165
	scrollParam.cellSpaceH = 0
	scrollParam.cellSpaceV = 0
	scrollParam.startSpace = 0

	local animationDelayTimes = {}

	for i = 1, 10 do
		local delayTime = (i - 1) * 0.06

		animationDelayTimes[i] = delayTime
	end

	table.insert(views, LuaListScrollViewWithAnimator.New(CollegeCharacterTaskListModel.instance, scrollParam, animationDelayTimes))
	table.insert(views, CollegeCharacterTaskView.New())
	table.insert(views, TabViewGroup.New(1, "#go_lefttop"))

	return views
end

function CollegeCharacterTaskViewContainer:onContainerClickModalMask()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Mail_switch)
	self:closeThis()
end

function CollegeCharacterTaskViewContainer:buildTabViews(tabContainerId)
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

return CollegeCharacterTaskViewContainer
