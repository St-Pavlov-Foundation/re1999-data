-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingTaskView.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingTaskView", package.seeall)

local AislingTaskView = class("AislingTaskView", BaseView)

function AislingTaskView:onInitView()
	self._txtLimitTime = gohelper.findChildText(self.viewGO, "Left/LimitTime/image_LimitTimeBG/#txt_LimitTime")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function AislingTaskView:addEvents()
	self:addEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._oneClaimReward, self)
	self:addEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
end

function AislingTaskView:removeEvents()
	self:removeEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._oneClaimReward, self)
	self:removeEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
end

function AislingTaskView:_oneClaimReward()
	Activity220TaskListModel.instance:init(self._actId)
end

function AislingTaskView:_onFinishTask(taskId)
	if Activity220TaskListModel.instance:getById(taskId) then
		Activity220TaskListModel.instance:init(self._actId)
	end
end

function AislingTaskView:_editableInitView()
	return
end

function AislingTaskView:onUpdateParam()
	return
end

function AislingTaskView:onOpen()
	self._actId = self.viewParam.actId

	Activity220TaskListModel.instance:clear()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.Activity220
	}, self._oneClaimReward, self)
	self:showLeftTime()
	TaskDispatcher.runRepeat(self.showLeftTime, self, TimeUtil.OneMinuteSecond)
end

function AislingTaskView:showLeftTime()
	self._txtLimitTime.text = ActivityHelper.getActivityRemainTimeStr(self._actId)
end

function AislingTaskView:onClose()
	TaskDispatcher.cancelTask(self.showLeftTime, self)
end

return AislingTaskView
