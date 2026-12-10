-- chunkname: @modules/logic/tac/tac/model/outer/TacLineUpMo.lua

module("modules.logic.tac.tac.model.outer.TacLineUpMo", package.seeall)

local TacLineUpMo = pureTable("TacLineUpMo")

function TacLineUpMo:init()
	self.tacPreviewMo = nil
	self.techIdList = {}
	self.talentDataMap = {}
	self.eventEffectIdList = {}
end

function TacLineUpMo:updateInfo(snapshotInfo)
	if snapshotInfo.preview then
		if not self.tacPreviewMo then
			self.tacPreviewMo = TacPreviewMo.New()

			self.tacPreviewMo:init()
		end

		self.tacPreviewMo:updateInfo(snapshotInfo.preview)
	end

	if snapshotInfo.detail then
		self:updateDetailData(snapshotInfo.detail)
	end
end

function TacLineUpMo:makeBattleLineup(campId)
	local recordData = self.tacPreviewMo.recordData
	local data = {
		commanderId = recordData.commanderId,
		battlefieldLevel = recordData.battlefieldLevel,
		techLevel = recordData.techLevel,
		boardUnits = {},
		talents = {}
	}

	for _, chess in ipairs(self.tacPreviewMo.recordActorList) do
		table.insert(data.boardUnits, {
			troopId = chess.id,
			star = chess.level,
			posXIndex = chess.posXIndex,
			posYIndex = chess.posYIndex
		})
	end

	for _, talent in pairs(self.talentDataMap) do
		local slots = {}

		for _, slot in pairs(talent.slotDataMap) do
			table.insert(slots, slot)
		end

		table.insert(data.talents, {
			troopId = talent.actorId,
			slots = slots
		})
	end

	local lineup = TacBattleLineup.New()

	lineup:initPlayerLineup(data, campId)

	for _, eventId in ipairs(self.eventEffectIdList) do
		TacPveConfig.instance:appendEncounterBattleData(lineup.bridgeDataList, eventId, campId)
	end

	for _, techId in ipairs(self.techIdList) do
		TacPveConfig.instance:appendTechnologyBattleData(lineup.bridgeDataList, techId, campId)
	end

	TacPveConfig.instance:appendLeaderBattleData(lineup.bridgeDataList, lineup, campId, self.eventEffectIdList)

	return lineup
end

function TacLineUpMo:getPreviewMo()
	return self.tacPreviewMo
end

function TacLineUpMo:updateDetailData(detailInfo)
	self.techIdList = {}

	for index, techId in ipairs(detailInfo.techIds) do
		table.insert(self.techIdList, techId)
	end

	self.eventEffectIdList = {}

	for index, eventEffectId in ipairs(detailInfo.eventEffectIds) do
		table.insert(self.eventEffectIdList, eventEffectId)
	end

	self.talentDataMap = {}

	for _, talentInfo in ipairs(detailInfo.talentSnapshot) do
		local talentData = {}

		talentData.actorId = talentInfo.troopId
		talentData.slotDataMap = {}

		for _, slotInfo in ipairs(talentInfo.slots) do
			local slotData = {}

			slotData.slotIndex = slotInfo.slotIndex
			slotData.talentType = slotInfo.talentType
			slotData.value = slotInfo.value
			talentData.slotDataMap[slotData.slotIndex] = slotData
		end

		talentData.level = talentInfo.level
		self.talentDataMap[talentInfo.troopId] = talentData
	end
end

function TacLineUpMo:getTechIdList()
	return self.techIdList
end

function TacLineUpMo:getEventEffectIdList()
	return self.eventEffectIdList
end

function TacLineUpMo:getTalentData(actorId)
	return self.talentDataMap[actorId]
end

function TacLineUpMo:getRecordData()
	if not self.tacPreviewMo then
		return {}
	end

	local recordData = self.tacPreviewMo:getRecordData()

	return recordData
end

function TacLineUpMo:getRecordActorList()
	if not self.tacPreviewMo then
		return {}
	end

	local recordActorList = self.tacPreviewMo:getRecordActorList()

	return recordActorList
end

function TacLineUpMo:isRecordEmpty()
	local recordData = self:getRecordData()

	return recordData.completedAt == 0
end

function TacLineUpMo:getRecordTime(isDateFormat)
	return self.tacPreviewMo:getRecordTime(isDateFormat)
end

return TacLineUpMo
