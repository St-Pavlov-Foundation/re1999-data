-- chunkname: @modules/logic/act251/config/Act251Config.lua

module("modules.logic.act251.config.Act251Config", package.seeall)

local Act251Config = class("Act251Config", BaseConfig)

function Act251Config:reqConfigNames()
	return {
		"activity251_task"
	}
end

function Act251Config:onInit()
	return
end

function Act251Config:onConfigLoaded(configName, configTable)
	if configName == "activity251_task" then
		self:process_activity251_task(configTable)
	end
end

function Act251Config:process_activity251_task(configTable)
	self._actAllTaskList = {}
	self._actOnlineTaskList = {}
	self._taskRewardMap = {}

	for _, taskCo in ipairs(configTable.configList) do
		local actId = taskCo.activityId

		self._actAllTaskList[actId] = self._actAllTaskList[actId] or {}

		table.insert(self._actAllTaskList[actId], taskCo)

		if taskCo.isOnline ~= 0 then
			self._actOnlineTaskList[actId] = self._actOnlineTaskList[actId] or {}

			table.insert(self._actOnlineTaskList[actId], taskCo)
		end

		local bonus = taskCo.bonus

		self._taskRewardMap[taskCo.id] = GameUtil.splitString2(bonus, true)
	end
end

function Act251Config:getAllTaskListByActId(actId)
	return self._actAllTaskList and self._actAllTaskList[actId]
end

function Act251Config:getOnlineTaskListByActId(actId)
	return self._actOnlineTaskList and self._actOnlineTaskList[actId]
end

function Act251Config:getTaskConfig(taskId)
	local taskCo = lua_activity251_task.configDict[taskId]

	return taskCo
end

function Act251Config:getTaskActivityId(taskId)
	local taskCo = self:getTaskConfig(taskId)

	return taskCo and taskCo.activityId
end

function Act251Config:getTaskRewardList(taskId)
	return self._taskRewardMap and self._taskRewardMap[taskId]
end

function Act251Config:isTaskOnline(taskId)
	local taskCo = self:getTaskConfig(taskId)

	return taskCo and taskCo.isOnline ~= 0
end

function Act251Config:getTaskOnlineDays(taskId)
	local taskCo = self:getTaskConfig(taskId)
	local startDay = taskCo and taskCo.startDay

	return startDay
end

function Act251Config:getTaskOfflineDays(taskId)
	local taskCo = self:getTaskConfig(taskId)
	local endDay = taskCo and taskCo.endDay

	return endDay
end

function Act251Config:getTaskCanFinishTime(taskId)
	local taskCo = self:getTaskConfig(taskId)
	local canFinishDay = taskCo and taskCo.canFinishDay

	return canFinishDay
end

Act251Config.instance = Act251Config.New()

return Act251Config
