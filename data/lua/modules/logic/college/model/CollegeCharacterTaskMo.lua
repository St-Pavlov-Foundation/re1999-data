-- chunkname: @modules/logic/college/model/CollegeCharacterTaskMo.lua

module("modules.logic.college.model.CollegeCharacterTaskMo", package.seeall)

local CollegeCharacterTaskMo = pureTable("CollegeCharacterTaskMo")

function CollegeCharacterTaskMo:init(taskCfg, taskMO)
	self.id = taskCfg.id
	self.config = taskCfg
	self.taskMO = taskMO
	self.preFinish = false
end

function CollegeCharacterTaskMo:updateMO(taskMO)
	self.taskMO = taskMO
end

function CollegeCharacterTaskMo:isLock()
	return self.taskMO == nil
end

function CollegeCharacterTaskMo:isFinished()
	if self.preFinish then
		return true
	end

	if self.taskMO then
		return self.taskMO.finishCount > 0
	end

	return false
end

function CollegeCharacterTaskMo:getMaxProgress()
	return self.config and self.config.maxProgress or 0
end

function CollegeCharacterTaskMo:getFinishProgress()
	return self.taskMO and self.taskMO.progress or 0
end

function CollegeCharacterTaskMo:alreadyGotReward()
	if self.id == -99999 then
		return true
	end

	local maxProgress = self:getMaxProgress()

	if maxProgress > 0 and self.taskMO then
		return maxProgress <= self.taskMO.progress and self.taskMO.finishCount == 0
	end

	return false
end

return CollegeCharacterTaskMo
