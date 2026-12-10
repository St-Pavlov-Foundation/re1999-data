-- chunkname: @modules/logic/tac/tac/model/outer/TacOuterTaskModel.lua

module("modules.logic.tac.tac.model.outer.TacOuterTaskModel", package.seeall)

local TacOuterTaskModel = class("TacOuterTaskModel", ListScrollModel)

function TacOuterTaskModel:onInit()
	self.tempTaskModel = BaseModel.New()
	self.ColumnCount = 1
	self.OpenAnimTime = 0.06
	self.OpenAnimStartTime = 0
	self.AnimRowCount = 6

	self:reInit()
end

function TacOuterTaskModel:reInit()
	self.tempTaskModel:clear()
	self:clear()

	self.taskList = {}
	self.levelMap = {}
end

function TacOuterTaskModel:setTaskInfoList()
	local list = {}
	local taskMoDict = TaskModel.instance:getAllUnlockTasks(TaskEnum.TaskType.TacTask) or {}

	for taskId, taskMo in pairs(taskMoDict) do
		if not taskMo.config then
			local config = TacOuterConfig.instance:getTaskConfig(taskMo.id)

			if not config then
				logError("任务配置表id不存在,请检查: " .. tostring(taskMo.id))
			end

			taskMo:init(taskMo, config)
		end

		table.insert(list, taskMo)
	end

	self.tempTaskModel:setList(list)
	self:sortList()
end

function TacOuterTaskModel:updateTaskInfo(taskInfoList)
	local isChange = false

	if GameUtil.getTabLen(self.tempTaskModel:getList()) == 0 then
		return
	end

	for _, info in ipairs(taskInfoList) do
		if info.type == TaskEnum.TaskType.TacTask then
			local mo = self.tempTaskModel:getById(info.id)

			if not mo then
				local config = TacOuterConfig.instance:getTaskConfig(info.id)

				if config then
					mo = TaskMo.New()

					mo:init(info, config)
					self.tempTaskModel:addAtLast(mo)
				else
					logError("任务配置表id不存在: " .. tostring(info.id))
				end
			else
				mo:update(info)
			end

			isChange = true
		end
	end

	if isChange then
		self:sortList()
	end

	return isChange
end

function TacOuterTaskModel:sortList()
	if tabletool.len(self.tempTaskModel:getList()) > 0 then
		table.sort(self.tempTaskModel:getList(), TacOuterTaskModel.sortFunc)
	end
end

function TacOuterTaskModel.sortFunc(a, b)
	local aValue = a.progress >= a.config.maxProgress and a.finishCount > 0 and 3 or a.hasFinished and 1 or 2
	local bValue = b.progress >= b.config.maxProgress and b.finishCount > 0 and 3 or b.hasFinished and 1 or 2

	if aValue ~= bValue then
		return aValue < bValue
	else
		return a.config.id < b.config.id
	end
end

function TacOuterTaskModel:refreshList()
	local list = tabletool.copy(self.tempTaskModel:getList())
	local rewardCount = self:getTaskItemCanGetCount(list)

	if rewardCount > 1 then
		table.insert(list, 1, {
			id = 0,
			canGetAll = true
		})
	end

	self:setList(list)
end

function TacOuterTaskModel:getAllCanGetList()
	local idList = {}

	for _, taskMo in ipairs(self.tempTaskModel:getList()) do
		if taskMo.config and self:isTaskCanGet(taskMo) then
			table.insert(idList, taskMo.id)
		end
	end

	return idList
end

function TacOuterTaskModel:getTaskItemCanGetCount(list)
	local count = 0

	for _, taskMo in pairs(list) do
		if self:isTaskCanGet(taskMo) then
			count = count + 1
		end
	end

	return count
end

function TacOuterTaskModel:isTaskFinished(taskMo)
	return taskMo.finishCount > 0 and taskMo.progress >= taskMo.config.maxProgress
end

function TacOuterTaskModel:isTaskCanGet(taskMo)
	return taskMo.progress >= taskMo.config.maxProgress and taskMo.finishCount == 0
end

function TacOuterTaskModel:getDelayPlayTime(mo)
	if mo == nil then
		return -1
	end

	local curTime = Time.time

	if self._itemStartAnimTime == nil then
		self._itemStartAnimTime = curTime + self.OpenAnimStartTime
	end

	local index = self:getIndex(mo)

	if not index or index > self.AnimRowCount * self.ColumnCount then
		return -1
	end

	local delayTime = math.floor((index - 1) / self.ColumnCount) * self.OpenAnimTime + self.OpenAnimStartTime
	local passTime = curTime - self._itemStartAnimTime

	if passTime - delayTime > 0.1 then
		return -1
	else
		return delayTime
	end
end

function TacOuterTaskModel:updateLevelTaskMap()
	local taskMoDict = TaskModel.instance:getAllUnlockTasks(TaskEnum.TaskType.TacLevel) or {}

	for taskId, taskMo in pairs(taskMoDict) do
		if not taskMo.config then
			local config = TacOuterConfig.instance:getTaskConfig(taskMo.id)

			if not config then
				logError("任务配置表id不存在,请检查: " .. tostring(taskMo.id))
			end

			taskMo:init(taskMo, config)
		end

		self.levelMap[taskId] = taskMo
	end
end

function TacOuterTaskModel:getLevelTaskMo(taskId)
	return self.levelMap[taskId]
end

function TacOuterTaskModel:getLevelTaskList()
	local list = {}

	for _, taskMo in pairs(self.levelMap) do
		table.insert(list, taskMo)
	end

	table.sort(list, function(a, b)
		return a.config.id < b.config.id
	end)

	return list
end

function TacOuterTaskModel:updateLevelTaskInfo(taskInfoList)
	for _, info in ipairs(taskInfoList) do
		if info.type == TaskEnum.TaskType.TacLevel then
			local mo = self:getLevelTaskMo(info.id)

			if not mo then
				local config = TacOuterConfig.instance:getTaskConfig(info.id)

				if config then
					mo = TaskMo.New()

					mo:init(info, config)

					self.levelMap[info.id] = mo
				else
					logError("任务配置表id不存在: " .. tostring(info.id))
				end
			else
				mo:update(info)
			end
		end
	end
end

function TacOuterTaskModel:getCanGetLevelTaskIdList()
	local list = {}

	for _, taskMo in pairs(self.levelMap) do
		if self:isTaskCanGet(taskMo) and not string.nilorempty(taskMo.config.bonus) then
			table.insert(list, taskMo.id)
		end
	end

	return list
end

TacOuterTaskModel.instance = TacOuterTaskModel.New()

return TacOuterTaskModel
