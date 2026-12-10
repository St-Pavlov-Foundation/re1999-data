-- chunkname: @modules/logic/versionactivity4_2/vertinskin/model/V4a2_VertinSkinModel.lua

module("modules.logic.versionactivity4_2.vertinskin.model.V4a2_VertinSkinModel", package.seeall)

local V4a2_VertinSkinModel = class("V4a2_VertinSkinModel", BaseModel)

function V4a2_VertinSkinModel:onInit()
	self._taskMoDict = {}
end

function V4a2_VertinSkinModel:reInit()
	self:onInit()
end

function V4a2_VertinSkinModel:initTaskList(activityId)
	if not activityId or activityId == 0 then
		return
	end

	local taskDict = TaskModel.instance:getAllUnlockTasks(TaskEnum.TaskType.VertinSkin) or {}
	local moDict = {}

	for _, taskCfg in ipairs(V4a2_VertinSkinConfig.instance:getAllTaskConfigList(activityId)) do
		local mo = V4a2_VertinSkinTaskMo.New()

		mo:init(taskCfg, taskDict[taskCfg.id])

		moDict[taskCfg.id] = mo
	end

	self._taskMoDict[activityId] = moDict
end

function V4a2_VertinSkinModel:getTaskMo(activityId, taskId)
	local moDict = self._taskMoDict[activityId]

	return moDict and moDict[taskId]
end

function V4a2_VertinSkinModel:getListTaskMos(activityId)
	local list = {}
	local moDict = self._taskMoDict[activityId]

	if not moDict then
		return list
	end

	for _, config in ipairs(V4a2_VertinSkinConfig.instance:getListTaskConfigList(activityId)) do
		local mo = moDict[config.id]

		if mo then
			table.insert(list, mo)
		end
	end

	table.sort(list, function(a, b)
		if a:getSortId() ~= b:getSortId() then
			return a:getSortId() < b:getSortId()
		end

		return a.id < b.id
	end)

	return list
end

function V4a2_VertinSkinModel:getSkinTaskMo(activityId)
	local moDict = self._taskMoDict[activityId]

	if not moDict then
		return nil
	end

	local candidate

	for _, config in ipairs(V4a2_VertinSkinConfig.instance:getExternalTaskConfigList(activityId)) do
		local mo = moDict[config.id]

		if mo and V4a2_VertinSkinHelper.isTaskVisible(mo, activityId) and (not candidate or mo.id < candidate.id) then
			candidate = mo
		end
	end

	return candidate
end

function V4a2_VertinSkinModel:updateTaskMo(taskId)
	local config = V4a2_VertinSkinConfig.instance:getTaskConfig(taskId)

	if not config then
		return
	end

	local moDict = self._taskMoDict[config.activityId]

	if not moDict then
		return
	end

	local mo = moDict[taskId]

	if not mo then
		return
	end

	local taskDict = TaskModel.instance:getAllUnlockTasks(TaskEnum.TaskType.VertinSkin) or {}

	mo:updateMO(taskDict[taskId])
end

V4a2_VertinSkinModel.instance = V4a2_VertinSkinModel.New()

return V4a2_VertinSkinModel
