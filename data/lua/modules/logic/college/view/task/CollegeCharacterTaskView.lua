-- chunkname: @modules/logic/college/view/task/CollegeCharacterTaskView.lua

module("modules.logic.college.view.task.CollegeCharacterTaskView", package.seeall)

local CollegeCharacterTaskView = class("CollegeCharacterTaskView", BaseView)

function CollegeCharacterTaskView:onInitView()
	if self._editableInitView then
		self:_editableInitView()
	end
end

function CollegeCharacterTaskView:onOpen()
	AudioMgr.instance:trigger(AudioEnum.UI.Act1_6DungeonEnterTaskView)
	self:addEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._oneClaimReward, self)
	self:addEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
	CollegeCharacterTaskListModel.instance:clear()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.CollegeCharacter
	}, self._oneClaimReward, self)
end

function CollegeCharacterTaskView:_oneClaimReward()
	CollegeCharacterTaskListModel.instance:init()
end

function CollegeCharacterTaskView:_onFinishTask(taskId)
	if CollegeCharacterTaskListModel.instance:getById(taskId) then
		CollegeCharacterTaskListModel.instance:init()
	end
end

return CollegeCharacterTaskView
