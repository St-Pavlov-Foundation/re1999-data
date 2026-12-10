-- chunkname: @modules/logic/versionactivity4_2/vertinskin/controller/V4a2_VertinSkinController.lua

module("modules.logic.versionactivity4_2.vertinskin.controller.V4a2_VertinSkinController", package.seeall)

local V4a2_VertinSkinController = class("V4a2_VertinSkinController", BaseController)

function V4a2_VertinSkinController:onInit()
	return
end

function V4a2_VertinSkinController:reInit()
	self._prepareActId = nil
end

function V4a2_VertinSkinController:requestClaimTask(mo)
	if not mo then
		return
	end

	local state = V4a2_VertinSkinHelper.getTaskDisplayState(mo, mo.activityId)

	if state == V4a2_VertinSkinEnum.TaskState.GateBlocked then
		return
	end

	if state ~= V4a2_VertinSkinEnum.TaskState.Claimable then
		return
	end

	TaskRpc.instance:sendFinishTaskRequest(mo.id)
	UIBlockHelper.instance:startBlock(V4a2_VertinSkinEnum.UI_Block_Key, V4a2_VertinSkinEnum.DelayTime.ClaimAnimDelay)
end

function V4a2_VertinSkinController:onTaskFinish(activityId, taskId)
	if not activityId or activityId == 0 then
		return
	end

	if taskId then
		V4a2_VertinSkinModel.instance:updateTaskMo(taskId)
	else
		V4a2_VertinSkinModel.instance:initTaskList(activityId)
	end

	self:dispatchEvent(V4a2_VertinSkinEvent.TaskListUpdate)
end

function V4a2_VertinSkinController:prepareActivityData(activityId)
	if not activityId or activityId == 0 then
		return
	end

	V4a2_VertinSkinModel.instance:initTaskList(activityId)
	self:logTaskStatus(activityId)

	self._prepareActId = activityId

	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.VertinSkin
	}, self.onGetTaskInfo, self)
end

function V4a2_VertinSkinController:onGetTaskInfo()
	local activityId = self._prepareActId

	if not activityId or activityId == 0 then
		return
	end

	V4a2_VertinSkinModel.instance:initTaskList(activityId)
	self:logTaskStatus(activityId)
	self:dispatchEvent(V4a2_VertinSkinEvent.TaskListUpdate)
end

function V4a2_VertinSkinController:logTaskStatus(activityId)
	for _, taskCfg in ipairs(V4a2_VertinSkinConfig.instance:getAllTaskConfigList(activityId)) do
		local mo = V4a2_VertinSkinModel.instance:getTaskMo(activityId, taskCfg.id)

		if mo then
			local finishCount = mo.taskMO and mo.taskMO.finishCount or 0

			logNormal(string.format("V4a2VertinSkin task actId:%s taskId:%s isOnline:%s serverUnlock:%s progress:%s/%s finishCount:%s isFinished:%s", activityId, mo.id, tostring(taskCfg.isOnline), tostring(not mo:isLock()), mo:getFinishProgress(), mo:getMaxProgress(), finishCount, tostring(mo:isFinished())))
		end
	end
end

function V4a2_VertinSkinController:onDailyRefresh(activityId)
	if not activityId or activityId == 0 then
		return
	end

	V4a2_VertinSkinModel.instance:initTaskList(activityId)
	self:dispatchEvent(V4a2_VertinSkinEvent.TaskListUpdate)

	self._prepareActId = activityId

	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.VertinSkin
	}, self.onGetTaskInfo, self)
end

function V4a2_VertinSkinController:onTaskDataPush(activityId)
	if not activityId or activityId == 0 then
		return
	end

	V4a2_VertinSkinModel.instance:initTaskList(activityId)
	self:logTaskStatus(activityId)
	self:dispatchEvent(V4a2_VertinSkinEvent.TaskListUpdate)
end

function V4a2_VertinSkinController:openPanelView(activityId)
	local actId = activityId or V4a2_VertinSkinConfig.instance:getConstActivityId()

	if not actId or actId == 0 then
		return
	end

	ViewMgr.instance:openView(ViewName.V4a2_VertinSkinPanelView, {
		actId = actId
	})
end

function V4a2_VertinSkinController:openFullView(activityId, isPhase2)
	local actId = activityId or V4a2_VertinSkinConfig.instance:getConstActivityId()

	if not actId or actId == 0 then
		return
	end

	local viewName = isPhase2 and ViewName.V4a2_VertinSkinFull2View or ViewName.V4a2_VertinSkinFullView

	ViewMgr.instance:openView(viewName, {
		actId = actId
	})
end

V4a2_VertinSkinController.instance = V4a2_VertinSkinController.New()

return V4a2_VertinSkinController
