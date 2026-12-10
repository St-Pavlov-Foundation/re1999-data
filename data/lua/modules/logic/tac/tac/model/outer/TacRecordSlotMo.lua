-- chunkname: @modules/logic/tac/tac/model/outer/TacRecordSlotMo.lua

module("modules.logic.tac.tac.model.outer.TacRecordSlotMo", package.seeall)

local TacRecordSlotMo = pureTable("TacRecordSlotMo")

function TacRecordSlotMo:init(slotId)
	self.slotId = slotId
	self.lineUpMo = nil
end

function TacRecordSlotMo:updateInfo(slotInfo)
	if not self.lineUpMo then
		self.lineUpMo = TacLineUpMo.New()
	end

	self.lineUpMo:updateInfo(slotInfo.snapshot)
end

function TacRecordSlotMo:getTechIdList()
	return self.lineUpMo:getTechIdList()
end

function TacRecordSlotMo:getEventEffectIdList()
	return self.lineUpMo:getEventEffectIdList()
end

function TacRecordSlotMo:getTalentData(actorId)
	return self.lineUpMo:getTalentData(actorId)
end

function TacRecordSlotMo:getRecordData()
	return self.lineUpMo:getRecordData()
end

function TacRecordSlotMo:getRecordActorList()
	return self.lineUpMo:getRecordActorList()
end

function TacRecordSlotMo:isRecordEmpty()
	return self.lineUpMo:isRecordEmpty()
end

function TacRecordSlotMo:getRecordTime(isDateFormat)
	return self.lineUpMo:getRecordTime(isDateFormat)
end

function TacRecordSlotMo:getLineUpMo()
	return self.lineUpMo
end

return TacRecordSlotMo
