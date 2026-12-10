-- chunkname: @modules/logic/versionactivity4_2/vertinskin/model/V4a2_VertinSkinTaskMo.lua

module("modules.logic.versionactivity4_2.vertinskin.model.V4a2_VertinSkinTaskMo", package.seeall)

local V4a2_VertinSkinTaskMo = pureTable("V4a2_VertinSkinTaskMo")

function V4a2_VertinSkinTaskMo:init(taskCfg, taskMO)
	self.id = taskCfg.id
	self.activityId = taskCfg.activityId
	self.config = taskCfg
	self.taskMO = taskMO
	self.preFinish = false
end

function V4a2_VertinSkinTaskMo:updateMO(taskMO)
	self.taskMO = taskMO
end

function V4a2_VertinSkinTaskMo:isLock()
	return self.taskMO == nil
end

function V4a2_VertinSkinTaskMo:getExpiryTime()
	return self.taskMO and self.taskMO.expiryTime or 0
end

function V4a2_VertinSkinTaskMo:isExpired()
	if not ActivityModel.instance:getActMO(self.activityId) then
		return false
	end

	local offlineTime = Act251Model.instance:getTaskOfflineTime(self.id)

	return offlineTime > 0 and offlineTime <= ServerTime.now()
end

function V4a2_VertinSkinTaskMo:isFinished()
	if self.preFinish then
		return true
	end

	if self.taskMO then
		return self.taskMO.finishCount > 0
	end

	return false
end

function V4a2_VertinSkinTaskMo:getMaxProgress()
	return self.config and tonumber(self.config.maxProgress) or 0
end

function V4a2_VertinSkinTaskMo:getFinishProgress()
	return self.taskMO and self.taskMO.progress or 0
end

function V4a2_VertinSkinTaskMo:alreadyGotReward()
	local maxProgress = self:getMaxProgress()

	if maxProgress > 0 and self.taskMO then
		return maxProgress <= self.taskMO.progress and self.taskMO.finishCount == 0
	end

	return false
end

function V4a2_VertinSkinTaskMo:getSortId()
	return self.config and tonumber(self.config.sortId) or 0
end

return V4a2_VertinSkinTaskMo
