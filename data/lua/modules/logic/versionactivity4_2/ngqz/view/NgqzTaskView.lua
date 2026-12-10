-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzTaskView.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzTaskView", package.seeall)

local NgqzTaskView = class("NgqzTaskView", BaseView)

function NgqzTaskView:onInitView()
	self._txtLimitTime = gohelper.findChildText(self.viewGO, "Left/LimitTime/image_LimitTimeBG/#txt_LimitTime")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function NgqzTaskView:addEvents()
	self:addEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._oneClaimReward, self)
	self:addEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
end

function NgqzTaskView:removeEvents()
	self:removeEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._oneClaimReward, self)
	self:removeEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
end

function NgqzTaskView:_oneClaimReward()
	Activity220TaskListModel.instance:init(self._actId)
end

function NgqzTaskView:_onFinishTask(taskId)
	if Activity220TaskListModel.instance:getById(taskId) then
		Activity220TaskListModel.instance:init(self._actId)
	end
end

function NgqzTaskView:_editableInitView()
	return
end

function NgqzTaskView:onUpdateParam()
	return
end

function NgqzTaskView:onOpen()
	self._actId = NgqzController.instance:getActId()

	AudioMgr.instance:trigger(AudioEnum.UI.Act1_6DungeonEnterTaskView)
	Activity220TaskListModel.instance:clear()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.Activity220
	}, self._oneClaimReward, self)
	self:showLeftTime()
	TaskDispatcher.cancelTask(self.showLeftTime, self)
	TaskDispatcher.runRepeat(self.showLeftTime, self, TimeUtil.OneMinuteSecond)
end

function NgqzTaskView:showLeftTime()
	self._txtLimitTime.text = ActivityHelper.getActivityRemainTimeStr(self._actId)
end

function NgqzTaskView:onClose()
	TaskDispatcher.cancelTask(self.showLeftTime, self)
end

return NgqzTaskView
