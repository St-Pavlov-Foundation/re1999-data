-- chunkname: @modules/logic/tac/tac/model/outer/TacPreviewMo.lua

module("modules.logic.tac.tac.model.outer.TacPreviewMo", package.seeall)

local TacPreviewMo = pureTable("TacPreviewMo")

function TacPreviewMo:init()
	self.recordData = {}
	self.recordActorList = {}
end

function TacPreviewMo:updateInfo(info)
	if info.summary then
		self:updateRecordData(info.summary)
	end

	if info.boardUnits then
		self:updateBoardActors(info.boardUnits)
	end
end

function TacPreviewMo:updateRecordData(summaryInfo)
	self.recordData = {}
	self.recordData.snapshotId = summaryInfo.snapshotId
	self.recordData.completedAt = summaryInfo.completedAt
	self.recordData.commanderId = summaryInfo.commanderId
	self.recordData.battlefieldLevel = summaryInfo.battlefieldLevel
	self.recordData.techLevel = summaryInfo.techLevel
	self.recordData.specialtyTroopId = summaryInfo.specialtyTroopId
	self.recordData.actorIdList = {}

	for _, actorId in ipairs(summaryInfo.troopIds) do
		table.insert(self.recordData.actorIdList, actorId)
	end

	self.recordData.wins = summaryInfo.wins
end

function TacPreviewMo:updateBoardActors(boardUnits)
	self.recordActorList = {}

	for index, boardUnit in ipairs(boardUnits) do
		local actorData = self.recordActorList[index]

		if not actorData then
			actorData = {}
			self.recordActorList[index] = actorData
		end

		actorData.id = boardUnit.troopId
		actorData.level = boardUnit.star
		actorData.posXIndex = boardUnit.posXIndex
		actorData.posYIndex = boardUnit.posYIndex
		actorData.width = boardUnit.width
		actorData.height = boardUnit.height
	end
end

function TacPreviewMo:getRecordData()
	return self.recordData
end

function TacPreviewMo:getRecordActorList()
	return self.recordActorList
end

function TacPreviewMo:isRecordEmpty()
	return self.recordData.completedAt == 0
end

function TacPreviewMo:getRecordTime(isDateFormat)
	local time = string.nilorempty(self.recordData.completedAt) and os.time() or tonumber(self.recordData.completedAt)

	if isDateFormat then
		return os.date("%Y/%m/%d", time / 1000)
	else
		return os.date("%H:%M:%S", time / 1000)
	end
end

return TacPreviewMo
