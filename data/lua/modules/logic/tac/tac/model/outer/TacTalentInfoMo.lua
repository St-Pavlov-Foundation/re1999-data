-- chunkname: @modules/logic/tac/tac/model/outer/TacTalentInfoMo.lua

module("modules.logic.tac.tac.model.outer.TacTalentInfoMo", package.seeall)

local TacTalentInfoMo = pureTable("TacTalentInfoMo")

function TacTalentInfoMo:init(actorId)
	self.actorId = actorId
	self.talentSlotDataMap = {}
	self.lockedSlotList = {}
	self.talentCost = 0
	self.level = 1
end

function TacTalentInfoMo:updateInfo(talentInfo)
	for _, slotInfo in ipairs(talentInfo.slots) do
		local slotData = {}

		slotData.slotIndex = slotInfo.slotIndex
		slotData.talentType = slotInfo.talentType
		slotData.value = slotInfo.value
		self.talentSlotDataMap[slotData.slotIndex] = slotData
	end

	self.lockedSlotList = {}

	for _, lockedSlotIndex in ipairs(talentInfo.lockedSlotIndexes) do
		table.insert(self.lockedSlotList, lockedSlotIndex)
	end

	self.talentCost = talentInfo.refreshCost
	self.level = talentInfo.level
end

function TacTalentInfoMo:getTalentSlotData(slotIndex)
	return self.talentSlotDataMap[slotIndex]
end

function TacTalentInfoMo:isSlotEmpty()
	for slotIndex, slotData in pairs(self.talentSlotDataMap) do
		if slotData.value > 0 then
			return false
		end
	end

	return true
end

return TacTalentInfoMo
