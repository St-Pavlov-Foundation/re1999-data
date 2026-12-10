-- chunkname: @modules/logic/versionactivity4_2/vertinskin/config/V4a2_VertinSkinConfig.lua

module("modules.logic.versionactivity4_2.vertinskin.config.V4a2_VertinSkinConfig", package.seeall)

local V4a2_VertinSkinConfig = class("V4a2_VertinSkinConfig", BaseConfig)

function V4a2_VertinSkinConfig:onInit()
	self._taskConfig = nil
	self._taskListByAct = nil
end

function V4a2_VertinSkinConfig:reInit()
	self:onInit()
end

function V4a2_VertinSkinConfig:reqConfigNames()
	return {
		"activity251_task"
	}
end

function V4a2_VertinSkinConfig:onConfigLoaded(configName, configTable)
	if configName == "activity251_task" then
		self._taskConfig = configTable

		self:_buildTaskList()
	end
end

function V4a2_VertinSkinConfig:_buildTaskList()
	self._taskListByAct = {}

	if not self._taskConfig then
		return
	end

	for _, config in ipairs(self._taskConfig.configList) do
		if not self._taskListByAct[config.activityId] then
			self._taskListByAct[config.activityId] = {}
		end

		table.insert(self._taskListByAct[config.activityId], config)
	end
end

function V4a2_VertinSkinConfig:getTaskConfig(taskId)
	return self._taskConfig and self._taskConfig.configDict[taskId]
end

function V4a2_VertinSkinConfig:getAllTaskConfigList(activityId)
	return self._taskListByAct and self._taskListByAct[activityId] or {}
end

function V4a2_VertinSkinConfig:getListTaskConfigList(activityId)
	local list = {}

	for _, config in ipairs(self:getAllTaskConfigList(activityId)) do
		if (tonumber(config.showSpecial) or 0) ~= V4a2_VertinSkinEnum.ShowSpecial.External then
			table.insert(list, config)
		end
	end

	return list
end

function V4a2_VertinSkinConfig:getExternalTaskConfigList(activityId)
	local list = {}

	for _, config in ipairs(self:getAllTaskConfigList(activityId)) do
		if (tonumber(config.showSpecial) or 0) == V4a2_VertinSkinEnum.ShowSpecial.External then
			table.insert(list, config)
		end
	end

	return list
end

function V4a2_VertinSkinConfig:getConstActivityId()
	return ActivityEnum.Activity.VertinSkinGift
end

V4a2_VertinSkinConfig.instance = V4a2_VertinSkinConfig.New()

return V4a2_VertinSkinConfig
