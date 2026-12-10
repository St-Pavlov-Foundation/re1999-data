-- chunkname: @modules/logic/tac/tac/model/outer/TacSceneMo.lua

module("modules.logic.tac.tac.model.outer.TacSceneMo", package.seeall)

local TacSceneMo = pureTable("TacSceneMo")

function TacSceneMo:init(sceneId)
	self.sceneId = sceneId
	self.actorIdList = {}
	self.talentDataMap = {}
	self.prepareDataMo = nil
end

function TacSceneMo:updateInfo(info)
	self.sceneId = info.sceneId
	self.mode = info.mode
	self.state = info.state
	self.difficultyId = info.difficultyId
	self.commanderId = info.commanderId
	self.currentNodeId = info.currentNodeId
	self.enemyLineupId = info.enemyLineupId or 0
	self.pveCount = info.pveCount or 0

	TacOuterModel.instance:setPveCount(self.pveCount)

	self.actorIdList = {}

	for _, actorId in ipairs(info.troopIds) do
		table.insert(self.actorIdList, actorId)
	end

	self:updateTalentData(info.talentSnapshot)

	if info.prepareData then
		if not self.prepareDataMo then
			self.prepareDataMo = TacPrepareDataMo.New()

			self.prepareDataMo:init()
		end

		self.prepareDataMo:updateInfo(info.prepareData)
	end
end

function TacSceneMo:updateTalentData(talentSnapshot)
	self.talentDataMap = {}

	for _, talentInfo in ipairs(talentSnapshot) do
		local talentData = {}

		talentData.actorId = talentInfo.troopId
		talentData.slotDataMap = {}
		talentData.level = talentInfo.level or 1

		for _, slotInfo in ipairs(talentInfo.slots) do
			local slotData = {}

			slotData.slotIndex = slotInfo.slotIndex
			slotData.talentType = slotInfo.talentType
			slotData.value = slotInfo.value
			talentData.slotDataMap[slotData.slotIndex] = slotData
		end

		self.talentDataMap[talentData.actorId] = talentData
	end
end

function TacSceneMo:getActorIdList()
	return self.actorIdList
end

function TacSceneMo:getTalentData(actorId)
	return self.talentDataMap[actorId]
end

function TacSceneMo:getPrepareDataMo()
	return self.prepareDataMo
end

return TacSceneMo
