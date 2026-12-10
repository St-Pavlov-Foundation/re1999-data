-- chunkname: @modules/logic/act251/model/Act251Model.lua

module("modules.logic.act251.model.Act251Model", package.seeall)

local Act251Model = class("Act251Model", BaseModel)

function Act251Model:onInit()
	self:reInit()
end

function Act251Model:reInit()
	return
end

function Act251Model:getTaskMoList(actId, typeId)
	typeId = typeId or TaskEnum.TaskType.VertinSkin

	local taskMoList = TaskModel.instance:getTaskMoList(typeId, actId)

	return taskMoList
end

function Act251Model:getTaskMo(taskId)
	return TaskModel.instance:getTaskById(taskId)
end

function Act251Model:getTaskStatus(taskId)
	local isOnline = Act251Config.instance:isTaskOnline(taskId)

	if not isOnline then
		return Act251Enum.TaskStatus.None
	end

	local nowTime = ServerTime.now()

	if nowTime < self:getTaskOnlineTime(taskId) then
		return Act251Enum.TaskStatus.Offline
	end

	local offlineTime = self:getTaskOfflineTime(taskId)

	if offlineTime > 0 and offlineTime < nowTime then
		return Act251Enum.TaskStatus.Expired
	end

	local taskMo = self:getTaskMo(taskId)
	local status = Act251Enum.TaskStatus.Lock

	if taskMo and nowTime > self:getTaskCanFinishTime(taskId) then
		status = Act251Enum.TaskStatus.Unlock

		if taskMo:isClaimed() then
			status = Act251Enum.TaskStatus.HasGet
		elseif taskMo:isClaimable() then
			status = Act251Enum.TaskStatus.CanGet
		end
	end

	return status
end

local function getActStartTimeSec(actId)
	local actMO = ActivityModel.instance:getActMO(actId)

	if not actMO then
		return 0
	end

	return ActivityModel.instance:getActStartTime(actId) / 1000
end

function Act251Model:getTaskOnlineTime(taskId)
	local startDay = Act251Config.instance:getTaskOnlineDays(taskId) or 1
	local actId = Act251Config.instance:getTaskActivityId(taskId)
	local taskStartTime = getActStartTimeSec(actId) + (startDay - 1) * TimeUtil.OneDaySecond

	return taskStartTime
end

function Act251Model:getTaskOfflineTime(taskId)
	local endDay = Act251Config.instance:getTaskOfflineDays(taskId) or 1

	if endDay <= 0 then
		return 0
	end

	local actId = Act251Config.instance:getTaskActivityId(taskId)
	local taskEndTime = getActStartTimeSec(actId) + (endDay - 1) * TimeUtil.OneDaySecond

	return taskEndTime
end

function Act251Model:getTaskCanFinishTime(taskId)
	local canFinishDay = Act251Config.instance:getTaskCanFinishTime(taskId) or 1
	local actId = Act251Config.instance:getTaskActivityId(taskId)
	local taskStartTime = getActStartTimeSec(actId) + (canFinishDay - 1) * TimeUtil.OneDaySecond

	return taskStartTime
end

Act251Model.instance = Act251Model.New()

return Act251Model
